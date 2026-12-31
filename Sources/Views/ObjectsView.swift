import SwiftUI

struct ObjectsView: View {
    let onBack: () -> Void
    @State private var detail: ObjectItem? = nil

    private let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    var body: some View {
        ZStack {
            AppBackground()
            VStack(spacing: 0) {
                TopBar(title: "老物件陈列", back: onBack,
                       trailingText: "已配图 \(DataStore.shared.objects.count) / 14")
                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(DataStore.shared.objects) { obj in
                            Button { detail = obj } label: {
                                VStack(alignment: .leading, spacing: 0) {
                                    if let img = bundledImage(obj.imagePath) {
                                        Image(uiImage: img)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(maxWidth: .infinity)
                                            .aspectRatio(1, contentMode: .fit)
                                            .background(Theme.bg)
                                            .clipShape(RoundedRectangle(cornerRadius: 6))
                                    } else {
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(Theme.bg)
                                            .overlay(Text("待配图").font(.system(size: 11)).foregroundColor(Theme.gold))
                                            .aspectRatio(1, contentMode: .fit)
                                    }
                                    Text(obj.name)
                                        .font(.system(size: 11))
                                        .foregroundColor(Theme.ink)
                                        .lineLimit(1)
                                        .padding(.top, 6)
                                    Text("m5 · \(obj.no)" + (obj.year.isEmpty ? "" : " · \(obj.year)"))
                                        .font(.system(size: 10, design: .monospaced))
                                        .foregroundColor(Theme.gold)
                                        .lineLimit(1)
                                }
                                .padding(8)
                                .background(Theme.surface.opacity(0.9))
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.line, lineWidth: 1))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                            .buttonStyle(SoftPressStyle())
                            .contextMenu {
                                Button { detail = obj } label: {
                                    Label("看大图与全文", systemImage: "photo")
                                }
                            }
                        }
                    }
                    .padding(.top, 8)
                    Text("老照片与旧物件 · 只作陈列与纪念")
                        .font(.system(size: 11))
                        .foregroundColor(Theme.inkMuted)
                        .padding(.vertical, 16)
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 44)
            .padding(.bottom, 96)
        }
        .sheet(item: $detail) { obj in ObjectDetailView(obj: obj) }
    }
}

private struct ObjectDetailView: View {
    let obj: ObjectItem
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Button { dismiss() } label: { IconBox(name: "ui_back") }
                            .buttonStyle(.plain)
                            .accessibilityLabel("返回")
                        Text(obj.name).font(.system(size: 17, weight: .semibold)).foregroundColor(Theme.ink)
                        Spacer()
                        Text("m5 · \(obj.no)").font(.system(size: 10, design: .monospaced)).foregroundColor(Theme.gold)
                    }
                    ZoomableObjectImage(path: obj.imagePath)
                    if !obj.year.isEmpty {
                        Text(obj.year).font(.system(size: 12, design: .monospaced)).foregroundColor(Theme.gold)
                    }
                    Text(obj.text)
                        .font(.system(size: 15))
                        .foregroundColor(Theme.ink)
                        .lineSpacing(6)
                    Text("只作陈列与纪念 · 纯本地")
                        .font(.system(size: 11))
                        .foregroundColor(Theme.inkMuted)
                        .padding(.top, 10)
                }
                .padding(22)
            }
        }
    }
}

/// 老物件大图：双击切换 1x / 2x，捏合缩放 1x–3x，放大后可拖动查看
private struct ZoomableObjectImage: View {
    let path: String
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var zoom: CGFloat = 1
    @State private var pan: CGSize = .zero
    @State private var panBase: CGSize = .zero

    var body: some View {
        ZStack {
            if let img = bundledImage(path) {
                Image(uiImage: img)
                    .resizable().scaledToFit()
                    .scaleEffect(zoom)
                    .offset(pan)
                    .gesture(
                        MagnifyGesture()
                            .onChanged { value in
                                zoom = min(3, max(1, value.magnification))
                                if zoom <= 1.01 { pan = .zero; panBase = .zero }
                            }
                            .onEnded { _ in
                                if zoom < 1.05 {
                                    withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) {
                                        zoom = 1; pan = .zero; panBase = .zero
                                    }
                                }
                            }
                            .simultaneously(with: DragGesture().onChanged { g in
                                guard zoom > 1.01 else { return }
                                pan = CGSize(
                                    width: min(140, max(-140, panBase.width + g.translation.width)),
                                    height: min(140, max(-140, panBase.height + g.translation.height))
                                )
                            }.onEnded { _ in
                                panBase = pan
                            })
                    )
                    .onTapGesture(count: 2) {
                        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.20)) {
                            zoom = zoom > 1.01 ? 1 : 2
                            if zoom <= 1.01 { pan = .zero; panBase = .zero }
                        }
                    }
            }
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(1, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .contentShape(RoundedRectangle(cornerRadius: 10))
    }
}
