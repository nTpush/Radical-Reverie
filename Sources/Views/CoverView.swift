import SwiftUI

struct CoverView: View {
    let onOpen: (MainTab) -> Void
    let onAbout: () -> Void

    var body: some View {
        ZStack {
            AppBackground()
            Deco("assets/decor/el_04_green_wave.png", width: 220, opacity: 0.45)
                .offset(x: 120, y: -290)
            Deco("assets/decor/el_05_gold_target.png", width: 250, opacity: 0.22)
                .offset(x: -70, y: -210)

            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    Button { onAbout() } label: { IconBox(name: "ui_info") }
                        .buttonStyle(.plain)
                    Text("字根旧梦").font(.system(size: 14)).tracking(2).foregroundColor(Theme.ink)
                    Spacer()
                    Text("1986 —").font(.system(size: 11, design: .monospaced)).foregroundColor(Theme.inkMuted)
                }

                VStack(spacing: 4) {
                    Deco("assets/decor/el_01_reticle.png", width: 118, opacity: 0.9)
                    Text("W U B I · 8 6")
                        .font(.system(size: 12))
                        .tracking(6)
                        .foregroundColor(Theme.gold)
                    Text("字根旧梦")
                        .font(.system(size: 48, weight: .semibold))
                        .tracking(12)
                        .foregroundColor(Theme.ink)
                        .padding(.top, 6)
                    Text("一键一字 · 旧时光")
                        .font(.system(size: 12))
                        .tracking(3)
                        .foregroundColor(Theme.inkMuted)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                VStack(spacing: 10) {
                    CoverEntry(icon: "assets/icons/ui/ui_splits.png",
                               title: "拆字陈列",
                               subtitle: "看看这个字是怎么拆开的",
                               action: { onOpen(.exhibit) })
                    CoverEntry(icon: "assets/icons/ui/ui_quiz.png",
                               title: "四选一辨认",
                               subtitle: "随机出题 · 不计分",
                               action: { onOpen(.quiz) })
                    CoverEntry(icon: "assets/decor/el_06_floppy.png",
                               title: "老物件陈列",
                               subtitle: "贴纸、软盘、绿屏与打字通",
                               action: { onOpen(.objects) })
                }
                Text("纯本地 · 不联网 · 无账号 · 无广告")
                    .font(.system(size: 10))
                    .tracking(1)
                    .foregroundColor(Theme.inkMuted)
                    .padding(.top, 14)
            }
            .padding(.horizontal, 22)
            .padding(.top, 44)
            .padding(.bottom, 28)
        }
    }
}

private struct Deco: View {
    let path: String
    let width: CGFloat
    var opacity: Double = 1

    init(_ path: String, width: CGFloat, opacity: Double = 1) {
        self.path = path
        self.width = width
        self.opacity = opacity
    }

    var body: some View {
        Group {
            if let img = bundledImage(path) {
                Image(uiImage: img).resizable().scaledToFit().frame(width: width)
            }
        }
        .opacity(opacity)
        .allowsHitTesting(false)
    }
}

private struct CoverEntry: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void
    @Environment(\.keycapPressed) private var pressed

    var body: some View {
        Button {
            lightTapFeedback()
            action()
        } label: {
            HStack(spacing: 12) {
                if let img = bundledImage(icon) {
                    Image(uiImage: img).resizable().scaledToFit().frame(width: 26, height: 26)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.system(size: 15, weight: .semibold)).foregroundColor(Theme.ink)
                    Text(subtitle).font(.system(size: 11)).foregroundColor(Theme.inkMuted)
                        .lineLimit(1)
                }
                Spacer()
                Text("›").font(.system(size: 16)).foregroundColor(Theme.gold)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(Theme.surface.opacity(0.88))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.line, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: Color(hex: 0x090807).opacity(0.65), radius: 0, x: 0, y: pressed ? 1 : 4)
            .animation(.easeOut(duration: 0.10), value: pressed)
        }
        .buttonStyle(KeycapPressStyle())
    }
}
