import ScreenStates
import SwiftUI
import UIKit

/// The fourth demo screen, and the first to use ``ScreenStateViewController``
/// instead of wiring ``ScreenStateContainerView`` by hand the way
/// `KyloRenViewController` does -- the boilerplate that base class exists
/// to remove. Also the first screen to apply `ScreenStatesThemeTrait`:
/// `view.traitOverrides.screenStatesTheme` replaces the default
/// pink/orange/yellow gradient with a solid indigo tint, the exact
/// example from the Styling DocC article.
final class PoeViewController: ScreenStateViewController<[CharacterFact]> {
    private let service: PoeFactsService
    private var cycleTask: Task<Void, Never>?

    init() {
        let service = PoeFactsService()
        self.service = service
        let store = ScreenStateStore<[CharacterFact]>()
        super.init(
            store: store,
            onRetry: { Task { await store.loadCollection { try await service.fetchFacts() } } }
        ) { facts in
            CharacterFactsListView(facts: facts, tintColor: .systemIndigo)
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is unavailable")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Poe Dameron"
        view.backgroundColor = .systemBackground
        // ScreenStatesTheme requires `Color`, so it (and ScreenStatesThemeTrait)
        // require `import SwiftUI` even in this otherwise pure-UIKit file.
        view.traitOverrides.screenStatesTheme = ScreenStatesTheme(tint: .indigo)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        guard cycleTask == nil else { return }
        cycleTask = Self.makeCycleTask(store: store, service: service)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        cycleTask?.cancel()
        cycleTask = nil
    }

    /// Free of any reference to `self`, so restarting it on retry never
    /// risks retaining the view controller.
    private static func makeCycleTask(
        store: ScreenStateStore<[CharacterFact]>,
        service: PoeFactsService
    ) -> Task<Void, Never> {
        Task {
            while !Task.isCancelled {
                await store.loadCollection { try await service.fetchFacts() }
                try? await Task.sleep(for: .seconds(2))
            }
        }
    }
}
