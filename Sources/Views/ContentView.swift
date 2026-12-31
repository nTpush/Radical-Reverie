import SwiftUI

struct ContentView: View {
    @State private var tab: MainTab? = nil
    @State private var showAbout = false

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
