import SwiftUI

struct QuizView: View {
    let onBack: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var cardIndex = 0
    @State private var chosen: String? = nil
    @State private var contentOpacity: Double = 1

    private var cards: [QuizCard] { DataStore.shared.quiz.cards }

    var body: some View {
        let card = cards[cardIndex]
        ZStack {
            AppBackground()
            if let img = bundledImage("assets/decor/el_05_gold_target.png") {
                Image(uiImage: img).resizable().scaledToFit().frame(width: 220)
                    .opacity(0.18).offset(x: -30, y: -230).allowsHitTesting(false)
            }

            VStack(spacing: 0) {
                TopBar(title: "四选一辨认", right: "ui_shuffle", rightAction: nextCard, back: onBack)

                VStack(spacing: 6) {
                    Text(card.char)
                        .font(.system(size: 82))
                        .foregroundColor(Theme.ink)
                        .shadow(color: Color(hex: 0x000000).opacity(0.45), radius: 10, x: 0, y: 4)
                    Text("哪一组是它的拆字？")
                        .font(.system(size: 11))
                        .tracking(2)
                        .foregroundColor(Theme.inkMuted)
                }
                .padding(.top, 18)
                .padding(.bottom, 16)
                .opacity(contentOpacity)

                VStack(spacing: 12) {
                    ForEach(card.options, id: \.label) { option in
                        Button {
                            withAnimation(.easeOut(duration: reduceMotion ? 0 : 0.20)) {
                                chosen = option.label
                            }
                        } label: {
                            QuizOptionRow(option: option, selected: chosen == option.label)
                                .animation(.easeOut(duration: reduceMotion ? 0 : 0.20), value: chosen)
                        }
                        .buttonStyle(SoftPressStyle(scale: 0.98, opacity: 0.92))
                        .accessibilityLabel("选项\(option.label)")
                    }
                }
                .opacity(contentOpacity)

                if chosen != nil {
                    HStack(spacing: 8) {
                        if let streak = bundledImage("assets/decor/el_08_green_streak.png") {
                            Image(uiImage: streak).resizable().scaledToFit().frame(width: 44, height: 26)
                        }
                        Text(feedbackText(for: card))
                            .font(.system(size: 11))
                            .foregroundColor(Theme.green)
                        Spacer(minLength: 0)
                        Button {
                            lightTapFeedback()
                            nextCard()
                        } label: {
                            Text("下一题")
                                .font(.system(size: 11))
                                .foregroundColor(Theme.accent)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Theme.line, lineWidth: 1))
                        }
                        .buttonStyle(SoftPressStyle())
                        .accessibilityLabel("下一题")
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(Color(hex: 0x0E2218).opacity(0.88))
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color(hex: 0x335B48), lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .padding(.top, 12)
                    .transition(.opacity)
                }

                Spacer()
                Text("随机出题 · 不计分 · 无错题本")
                    .font(.system(size: 11))
                    .foregroundColor(Theme.inkMuted)
                    .padding(.top, 12)
                    .frame(maxWidth: .infinity)
                    .overlay(Rectangle().fill(Theme.line).frame(height: 1), alignment: .top)
            }
            .padding(.horizontal, 22)
            .padding(.top, 44)
            .padding(.bottom, 96)
        }
        .onAppear {
            if cardIndex == 0 && cards.count > 1 {
                cardIndex = Int.random(in: 0..<cards.count)
            }
        }
    }

    private func feedbackText(for card: QuizCard) -> String {
        let isCorrect = card.options.first(where: { $0.label == chosen })?.correct ?? false
        if isCorrect {
            return "对了，不加分 · 只是一起认认字"
        }
        let answer = card.options.first(where: { $0.correct })?.label ?? ""
        return "再看看 · 答案是 \(answer) 组，不记错也不扣分"
    }

    private func nextCard() {
        guard cards.count > 1 else { return }
        var next = Int.random(in: 0..<cards.count)
        if next == cardIndex { next = (next + 1) % cards.count }
        if reduceMotion {
            cardIndex = next
            chosen = nil
            return
        }
        // 反馈条先淡出，再换题，整体淡入；不闪烁、不出现红叉
        withAnimation(.easeOut(duration: 0.12)) {
            contentOpacity = 0.35
            chosen = nil
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            cardIndex = next
            withAnimation(.easeOut(duration: 0.22)) { contentOpacity = 1 }
        }
    }
}

/// 辨认页单个选项行：字根用统一 RootGlyphView，键位字母按分区着色
private struct QuizOptionRow: View {
    let option: QuizOption
    let selected: Bool

    var body: some View {
        HStack(spacing: 12) {
            letterBadge
            HStack(spacing: 6) {
                ForEach(Array(option.steps.enumerated()), id: \.offset) { _, step in
                    stepChip(step)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 13)
        .padding(.vertical, 11)
        .background(rowBackground)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(borderColor, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var letterBadge: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 7)
                .fill(selected ? Theme.green : Theme.surface2)
                .overlay(RoundedRectangle(cornerRadius: 7).stroke(Theme.line, lineWidth: 1))
            Text(option.label)
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .foregroundColor(selected ? Color(hex: 0x0E1C14) : Theme.accent)
        }
        .frame(width: 28, height: 28)
    }

    private func stepChip(_ step: QuizStep) -> some View {
        HStack(spacing: 5) {
            if step.text.count > 2 {
                // 长步骤说明（如「末笔识别码」）：小号文字，避免挤压截断
                Text(step.text)
                    .font(.system(size: 12))
                    .foregroundColor(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            } else {
                RootGlyphView(text: step.text, size: 16, color: Theme.ink)
            }
            Text(step.key.uppercased())
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundColor(Theme.zoneColor(DataStore.shared.zone(for: step.key)))
        }
        .padding(.horizontal, 9)
        .frame(height: 34)
        .background(Theme.surface2)
        .overlay(RoundedRectangle(cornerRadius: 7).stroke(Theme.line, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 7))
    }

    private var rowBackground: Color {
        selected ? Color(hex: 0x132A1F).opacity(0.9) : Theme.surface.opacity(0.92)
    }

    private var borderColor: Color {
        selected ? Theme.green : Theme.line
    }
}
