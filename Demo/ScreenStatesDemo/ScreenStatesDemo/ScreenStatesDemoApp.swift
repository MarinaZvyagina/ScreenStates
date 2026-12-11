import Foundation
import SwiftUI

/// Five screens, two paradigms: "Rey Skywalker" and "Finn" are built with
/// SwiftUI's `ScreenStateView`, "Kylo Ren" and "Poe" with UIKit's
/// `ScreenStateContainerView` (Kylo Ren wires it by hand; Poe uses the
/// `ScreenStateViewController` base class instead, and applies
/// `ScreenStatesThemeTrait`). Rey, Kylo Ren, and Poe auto-cycle through
/// Loading, Empty, Data, and Error every couple of seconds; Finn instead
/// auto-cycles through `loadNextPage(_:)`'s pagination, one page at a
/// time — see `FinnScreen`. "Languages" is the odd one out: a static,
/// settings-style screen (``LanguagePreviewScreen``) with nothing to
/// auto-cycle. The other four run without any manual interaction, and the
/// app hops between all five tabs on its own, so the whole thing is
/// watchable hands-off.
@main
struct ScreenStatesDemoApp: App {
    @State private var selection = 0

    var body: some Scene {
        WindowGroup {
            TabView(selection: $selection) {
                ReyScreen()
                    .tabItem { Label("Rey", systemImage: "sun.max.fill") }
                    .tag(0)

                KyloRenScreenRepresentable()
                    .tabItem { Label("Kylo Ren", systemImage: "flame.fill") }
                    .tag(1)
                    .ignoresSafeArea(edges: .bottom)

                FinnScreen()
                    .tabItem { Label("Finn", systemImage: "shield.lefthalf.filled") }
                    .tag(2)

                PoeScreenRepresentable()
                    .tabItem { Label("Poe", systemImage: "airplane") }
                    .tag(3)
                    .ignoresSafeArea(edges: .bottom)

                LanguagePreviewScreen()
                    .tabItem { Label("Languages", systemImage: "globe") }
                    .tag(4)
            }
            .task { await autoSwitchTabs() }
        }
    }

    private func autoSwitchTabs() async {
        // Off under ScreenStatesDemoUITests (`-UITesting` launch argument):
        // it would otherwise switch away from whichever tab the test is
        // watching every 6 seconds, fighting the test rather than the
        // state cycle it's actually trying to observe.
        guard !ProcessInfo.processInfo.arguments.contains("UITesting") else { return }
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(6))
            selection = (selection + 1) % 5
        }
    }
}
