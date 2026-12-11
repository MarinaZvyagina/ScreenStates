import ScreenStates
import SwiftUI

/// The SwiftUI half of the demo: a list screen driven entirely by
/// `ScreenStateStore` + `ScreenStateView`. `autoCycle()` repeatedly calls
/// `loadCollection(_:)`, so opening this tab walks through Loading, Empty,
/// Data, and Error on its own — the same call the Retry button makes.
///
/// Also the one screen with a realistic conditional-UI spot for
/// `isData`/`isError`: a toolbar status dot that only cares about *which*
/// case `store.state` is in, never the facts themselves -- exactly what
/// those two properties read more directly than `value != nil`/
/// `error != nil` for. It stays visible across every state because the
/// toolbar sits on `NavigationStack`, a sibling of `ScreenStateView`, not
/// inside the view it swaps between placeholders and content.
struct ReyScreen: View {
    @State private var store = ScreenStateStore<[CharacterFact]>()
    private let service = ReyFactsService()

    var body: some View {
        NavigationStack {
            ScreenStateView(store.state, onRetry: reload) { facts in
                List(facts) { fact in
                    Label {
                        Text(fact.text)
                    } icon: {
                        Image(systemName: fact.icon)
                            .foregroundStyle(.yellow)
                    }
                    .padding(.vertical, 4)
                }
                .listStyle(.plain)
            }
            .navigationTitle("Rey Skywalker")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    statusIndicator
                }
            }
        }
        .task { await autoCycle() }
    }

    @ViewBuilder
    private var statusIndicator: some View {
        if store.state.isData {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
                .accessibilityIdentifier("rey.status.data")
                .accessibilityLabel("Facts loaded")
        } else if store.state.isError {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.red)
                .accessibilityIdentifier("rey.status.error")
                .accessibilityLabel("Facts failed to load")
        }
    }

    private func reload() {
        Task { await store.loadCollection { try await service.fetchFacts() } }
    }

    private func autoCycle() async {
        while !Task.isCancelled {
            await store.loadCollection { try await service.fetchFacts() }
            try? await Task.sleep(for: .seconds(2))
        }
    }
}

#Preview {
    ReyScreen()
}
