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
                    Text("哪一组是它的拆字？")
                        .font(.system(size: 11))
                        .tracking(2)
                        .foregroundColor(Theme.inkMuted)
                }
                .padding(.top, 18)
                .padding(.bottom, 16)
                .opacity(contentOpacity)

                VStack(spacing: 8) {
                    ForEach(card.options, id: \.label) { option in
                        Button {
                            withAnimation(.easeOut(duration: reduceMotion ? 0 : 0.20)) {
                                chosen = option.label
                            }
                        } label: {
                            HStack(spacing: 10) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(chosen == option.label ? Theme.green : Theme.surface2)
                                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Theme.line, lineWidth: 1))
                                    Text(option.label)
                                        .font(.system(size: 11, design: .monospaced))
                                        .foregroundColor(chosen == option.label ? Color(hex: 0x0E1C14) : Theme.accent)
                                }
                                .frame(width: 24, height: 24)
                                HStack(spacing: 5) {
                                    ForEach(Array(option.steps.enumerated()), id: \.offset) { _, step in
                                        HStack(spacing: 2) {
                                            Text(step.text)
                                                .font(.system(size: step.text.count > 2 ? 10 : 15))
                                                .foregroundColor(Theme.ink)
                                            Text(step.key.uppercased())
                                                .font(.system(size: 9, design: .monospaced))
                                                .foregroundColor(Theme.inkMuted)
                                        }
                                        .padding(.horizontal, 5)
                                        .frame(height: 30)
                                        .background(Theme.surface2)
                                        .overlay(RoundedRectangle(cornerRadius: 5).stroke(Theme.line, lineWidth: 1))
                                        .clipShape(RoundedRectangle(cornerRadius: 5))
                                    }
                                }
                                Spacer(minLength: 0)
                            }
                            .padding(.horizontal, 11)
                            .padding(.vertical, 9)
                            .background(chosen == option.label
                                        ? Color(hex: 0x132A1F).opacity(0.9)
                                        : Theme.surface.opacity(0.92))
                            .overlay(RoundedRectangle(cornerRadius: 10)
                                .stroke(chosen == option.label ? Theme.green : Theme.line, lineWidth: 1))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .animation(.easeOut(duration: reduceMotion ? 0 : 0.20), value: chosen)
                        }
                        .buttonStyle(.plain)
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
