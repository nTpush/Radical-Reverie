import SwiftUI
import UIKit

/// 极轻触感：不发声、不计分，仅真机可感
func lightTapFeedback() {
    let generator = UIImpactFeedbackGenerator(style: .light)
    generator.prepare()
    generator.impactOccurred()
}

private struct KeycapPressedKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var keycapPressed: Bool {
        get { self[KeycapPressedKey.self] }
        set { self[KeycapPressedKey.self] = newValue }
    }
}

/// 实体键帽按压：整体下沉 3px，配合 KeycapView / CoverEntry 将 4px 硬投影收成 1px
struct KeycapPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        return configuration.label
            .environment(\.keycapPressed, pressed)
            .offset(y: pressed ? 3 : 0)
            .animation(.easeOut(duration: 0.10), value: pressed)
    }
}

/// Bundle 图片缓存：同一张图只读盘解码一次，滚动与翻页更顺
private let imageCache = NSCache<NSString, UIImage>()

/// 从 App Bundle 读取图片；找不到时返回 nil（不产生破图）。
func bundledImage(_ path: String) -> UIImage? {
    if let cached = imageCache.object(forKey: path as NSString) { return cached }
    guard let url = Bundle.main.url(forResource: path, withExtension: nil),
          let data = try? Data(contentsOf: url),
          let image = UIImage(data: data) else { return nil }
    imageCache.setObject(image, forKey: path as NSString)
    return image
}

struct AppBackground: View {
    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            if let img = bundledImage("assets/images/app_background.jpg") {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .opacity(0.85)
            }
        }
    }
}

/// 统一字根渲染：OTF 字形 + 3 张 PNG 补缺（黑字透明底 → template 着色）。
struct RootGlyphView: View {
    let text: String
    var size: CGFloat = 30
    var color: Color = Theme.inkOnPaper

    var body: some View {
        if let scalar = text.unicodeScalars.only,
           let path = DataStore.shared.glyphImages[scalar.value],
           let img = bundledImage(path) {
            Image(uiImage: img)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
                .foregroundColor(color)
        } else {
            Text(text)
                .font(isPrivateUse ? .custom(DataStore.shared.rootFontName, size: size) : .system(size: size))
                .foregroundColor(color)
        }
    }

    private var isPrivateUse: Bool {
        guard let v = text.unicodeScalars.only?.value else { return false }
        return (0xE000...0xF8FF).contains(v)
            || (0xF0000...0xFFFFD).contains(v)
            || (0x100000...0x10FFFD).contains(v)
    }
}

private extension String.UnicodeScalarView {
    var only: Unicode.Scalar? { count == 1 ? first : nil }
}

struct KeycapView: View {
    let root: String
    let key: String
    let zone: String
    var width: CGFloat = 76
    @Environment(\.keycapPressed) private var pressed

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                // 4px 硬投影；按下时收成 1px
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(hex: 0x6E5837))
                    .frame(width: width, height: 60)
                    .offset(y: pressed ? 1 : 4)
                    .animation(.easeOut(duration: 0.10), value: pressed)
                ZStack {
                    LinearGradient(colors: [Color(hex: 0xD8C2A0), Theme.accent],
                                   startPoint: .top, endPoint: .bottom)
                    Theme.zoneColor(zone).opacity(0.35)
                }
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.gold, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .frame(width: width, height: 60)
                RootGlyphView(text: root, size: 30, color: Theme.inkOnPaper)
            }
            Text("\(key.uppercased()) 键")
                .font(.system(size: 11, design: .monospaced))
                .foregroundColor(Theme.inkMuted)
        }
    }
}

struct TopBar: View {
    let title: String
    var right: String? = nil
    var rightAction: (() -> Void)? = nil
    var searchAction: (() -> Void)? = nil
    var back: (() -> Void)? = nil
    var trailingText: String? = nil

    var body: some View {
        HStack(spacing: 10) {
            Button {
                back?()
            } label: {
                IconBox(name: "ui_back")
            }
            .buttonStyle(.plain)
            .opacity(back == nil ? 0 : 1)
            .accessibilityLabel("返回")
            .accessibilityHidden(back == nil)

            Text(title)
                .font(.system(size: 14))
                .tracking(2)
                .foregroundColor(Theme.ink)
            Spacer()
            if let trailingText {
                Text(trailingText)
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(Theme.inkMuted)
            }
            if let searchAction {
                Button { searchAction() } label: {
                    IconBox(name: "", symbol: "magnifyingglass")
                }
                .buttonStyle(SoftPressStyle(scale: 0.94, opacity: 0.8))
                .accessibilityLabel("查一个字")
            }
            if let right {
                Button { rightAction?() } label: { IconBox(name: right) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Self.rightLabel(for: right))
            }
        }
        .padding(.bottom, 10)
    }

    private static func rightLabel(for name: String) -> String {
        switch name {
        case "ui_info": return "关于与隐私"
        case "ui_shuffle": return "换一个"
        default: return "操作"
        }
    }
}

struct IconBox: View {
    let name: String
    var symbol: String? = nil
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Theme.surface.opacity(0.7))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.line, lineWidth: 1))
            if let symbol {
                Image(systemName: symbol)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Theme.accent)
            } else if let img = bundledImage("assets/icons/ui/\(name).png") {
                Image(uiImage: img)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundColor(Theme.accent)
            }
        }
        .frame(width: 30, height: 30)
    }
}

/// 轻量按压态：无弹跳，只做轻微缩小与压暗，匹配安静的陈列气质
struct SoftPressStyle: ButtonStyle {
    var scale: CGFloat = 0.97
    var opacity: Double = 0.86

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? scale : 1)
            .opacity(configuration.isPressed ? opacity : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

enum MainTab: Int, CaseIterable {
    case exhibit, quiz, objects

    var title: String {
        switch self {
        case .exhibit: return "拆字"
        case .quiz: return "辨认"
        case .objects: return "旧物"
        }
    }
    var icon: String {
        switch self {
        case .exhibit: return "ui_splits"
        case .quiz: return "ui_quiz"
        case .objects: return "ui_objects"
        }
    }
}

struct BottomTabBar: View {
    let selected: MainTab
    let onSelect: (MainTab) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(MainTab.allCases, id: \.self) { tab in
                Button { onSelect(tab) } label: {
                    VStack(spacing: 3) {
                        ZStack {
                            if selected == tab {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Theme.accent.opacity(0.18))
                            }
                            if let img = bundledImage("assets/icons/ui/\(tab.icon).png") {
                                Image(uiImage: img)
                                    .renderingMode(.template)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 22, height: 22)
                                    .foregroundColor(selected == tab ? Theme.accent : Theme.inkMuted)
                            }
                        }
                        .frame(width: 38, height: 30)
                        Text(tab.title)
                            .font(.system(size: 10))
                            .tracking(1)
                            .foregroundColor(selected == tab ? Theme.ink : Theme.inkMuted)
                    }
                    .frame(maxWidth: .infinity)
                    .opacity(selected == tab ? 1 : 0.48)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title)
                .accessibilityAddTraits(selected == tab ? .isSelected : [])
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 8)
        .padding(.bottom, 22)
        .frame(height: Theme.tabBarHeight)
        .background(Theme.tabBar)
        .overlay(Rectangle().fill(Theme.line).frame(height: 1), alignment: .top)
    }
}
