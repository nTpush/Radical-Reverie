import SwiftUI

struct AboutView: View {
    let onBack: () -> Void
    private let store = DataStore.shared

    var body: some View {
        ZStack {
            AppBackground()
            VStack(spacing: 0) {
                TopBar(title: "关于与隐私", back: onBack)
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 16) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("字根旧梦")
                                .font(.system(size: 28, weight: .semibold))
                                .tracking(4)
                                .foregroundColor(Theme.ink)
                            Text("五笔字型 86 版 · 本地纪念册")
                                .font(.system(size: 12))
                                .foregroundColor(Theme.gold)
                            Text(store.text("m7_about"))
                                .font(.system(size: 14))
                                .foregroundColor(Theme.ink)
                                .lineSpacing(6)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.surface.opacity(0.9))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.line, lineWidth: 1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                        SectionBlock(title: "隐私说明", content: store.text("m7_privacy"))
                        SectionBlock(title: "致谢", content: store.text("m7_credits"))
                        VStack(alignment: .leading, spacing: 6) {
                            Text("联系与审核邮箱")
                                .font(.system(size: 12))
                                .foregroundColor(Theme.gold)
                            Text("1095950397@qq.com")
                                .font(.system(size: 14, design: .monospaced))
                                .foregroundColor(Theme.ink)
                            Text("所有编码、拆字、文案与图片均随包内置，不发起任何网络请求。")
                                .font(.system(size: 11))
                                .foregroundColor(Theme.inkMuted)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.surface.opacity(0.9))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.line, lineWidth: 1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .padding(.top, 8)
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 44)
            .padding(.bottom, 28)
        }
    }
}

private struct SectionBlock: View {
    let title: String
    let content: String
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 12))
                .tracking(2)
                .foregroundColor(Theme.accent)
            Text(content)
                .font(.system(size: 13))
                .foregroundColor(Theme.ink)
                .lineSpacing(6)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface.opacity(0.9))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.line, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
