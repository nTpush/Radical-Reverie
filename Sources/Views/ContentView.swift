import SwiftUI

struct ContentView: View {
    @State private var tab: MainTab? = nil
    @State private var showAbout = false

    init() {
        // 仅用于截图准备：launch 启动时通过 SHOT_TAB 环境变量直达指定页
        if let shot = ProcessInfo.processInfo.environment["SHOT_TAB"],
           let t = ["exhibit", "quiz", "objects"].firstIndex(of: shot),
           let tab = MainTab(rawValue: t) {
            _tab = State(initialValue: tab)
        }
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            if let tab {
                currentView(tab)
                BottomTabBar(selected: tab) { self.tab = $0 }
            } else {
                CoverView(
                    onOpen: { self.tab = $0 },
                    onAbout: { showAbout = true }
                )
            }
        }
        .sheet(isPresented: $showAbout) {
            AboutView(onBack: { showAbout = false })
        }
    }

    @ViewBuilder
    private func currentView(_ tab: MainTab) -> some View {
        switch tab {
        case .exhibit:
            ExhibitView(onBack: { self.tab = nil }, onAbout: { showAbout = true })
        case .quiz:
            QuizView(onBack: { self.tab = nil })
        case .objects:
            ObjectsView(onBack: { self.tab = nil })
        }
    }
}
