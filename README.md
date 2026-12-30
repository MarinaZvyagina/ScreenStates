# ScreenStates

[![Tests](https://github.com/MarinaZvyagina/ScreenStates/actions/workflows/tests.yml/badge.svg)](https://github.com/MarinaZvyagina/ScreenStates/actions/workflows/tests.yml)
[![Coverage](https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/MarinaZvyagina/ScreenStates/main/.github/badges/coverage.json)](https://github.com/MarinaZvyagina/ScreenStates/actions/workflows/tests.yml)
[![Swift](https://img.shields.io/badge/Swift-6.0-orange.svg)](https://swift.org)
[![Platforms](https://img.shields.io/badge/platforms-iOS%20%7C%20macOS%20%7C%20tvOS%20%7C%20watchOS%20%7C%20visionOS-blue.svg)](#requirements)
[![SPM](https://img.shields.io/badge/SPM-compatible-brightgreen.svg)](https://swift.org/package-manager/)
[![Swift Package Index](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FMarinaZvyagina%2FScreenStates%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/MarinaZvyagina/ScreenStates)
[![Swift Package Index](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FMarinaZvyagina%2FScreenStates%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/MarinaZvyagina/ScreenStates)
[![License](https://img.shields.io/badge/license-MIT-lightgrey.svg)](LICENSE)
[![Documentation](https://img.shields.io/badge/documentation-DocC-blue.svg)](https://marinazvyagina.github.io/ScreenStates/documentation/screenstates/)

Every screen that loads data has the same four states: **Empty**, **Loading**, **Data**, and **Error**. ScreenStates gives you one small, dependency-free type — `ScreenState<Value>` — to model that, plus ready-to-use SwiftUI and UIKit views that render it, so you stop rebuilding the same `if/else` ladder in every screen.

- 🔹 One generic enum for all four states, usable in any screen, any paradigm
- 🔹 Built on the **Observation** framework (`@Observable`) — no Combine, no third-party dependencies
- 🔹 Works with **SwiftUI** (`ScreenStateView`) and **UIKit** (`ScreenStateContainerView`) from the same store
- 🔹 Vibrant, ready-made Empty/Loading/Error placeholders (built on `ContentUnavailableView` and custom gradient views) that you can fully replace
- 🔹 Default placeholders announce every state change to VoiceOver, respect Reduce Motion and Increase Contrast, scale with Dynamic Type, and expose stable accessibility identifiers for XCUITest
- 🔹 Default placeholder text is localized (English, Spanish, French, Russian, German, Japanese, Simplified Chinese, Arabic) via a String Catalog
- 🔹 Tested with **Swift Testing**, built with **Swift 6** strict concurrency

<p align="center">
  <img src="Demo/ScreenStatesDemo/Media/demo.gif" alt="ScreenStates demo: five screens (Rey, Kylo Ren, Finn, Poe, and a Languages settings screen) cycling through Loading, Empty, Data, and Error, with the Poe screen themed in a solid indigo tint" width="340">
</p>

<p align="center"><em>The <a href="Demo/ScreenStatesDemo">demo app</a> — four screens auto-cycling through all four states (two SwiftUI, two UIKit), plus a settings-style Languages screen.</em></p>

## Requirements

- iOS 17.0+, macOS 14.0+, tvOS 17.0+, watchOS 10.0+, or visionOS 1.0+
- Swift 6.0 / Xcode 16+

`ScreenState`, `ScreenStateStore`, the SwiftUI views, and the Analytics module work on all five platforms. `ScreenStateContainerView` and `ScreenStateViewController` are UIKit, so they're available on iOS, tvOS, and visionOS — not macOS (no UIKit there) or watchOS (UIKit exists but isn't a good fit for the platform, so ScreenStates doesn't build it there either); use the SwiftUI views on those two instead.

On tvOS, the default placeholders are tuned for the focus engine: the Error placeholder sends focus straight to its Retry button, and the container re-evaluates focus after every state change so the Siri Remote never seems stuck on a view that just got swapped out.

On watchOS, the default placeholders' icon and loading spinner are sized down (28pt/24pt instead of 56pt/44pt) so they don't dominate a compact watch screen the way an iPhone-sized icon would.

On Mac Catalyst, the default placeholders' icon and loading spinner are sized down a bit too (48pt/36pt), since a Mac window is driven by a precise pointer rather than a touch target that needs to stay comfortably tappable, and the Retry button shows a deliberate pointer hover highlight (`.hoverEffect(.highlight)` in SwiftUI; UIKit's `UIButton` gets this automatically).

On visionOS, the SwiftUI default placeholders (`.standard` style only) get visionOS's native floating-glass depth material (`.glassBackgroundEffect()`) instead of rendering flat the way they'd otherwise inherit from the shared iOS layout. `.compact`-style placeholders skip this, since they're meant to sit inside a card/section the caller already supplies. UIKit has no public per-view equivalent of this material on visionOS — a UIKit window there already gets the system's glass background automatically — so `ScreenStateContainerView`/`ScreenStateViewController`'s placeholders are unaffected.

In a compact-height (landscape iPhone) layout, the default Empty/Error placeholders lay their icon beside the title/message/Retry column instead of above it, so the content doesn't need to compete for height with a full-size icon stacked on top — driven by SwiftUI's `verticalSizeClass` environment value (UIKit's `traitCollection.verticalSizeClass`), available on iOS/iPadOS/Mac Catalyst only, so it's a no-op everywhere else.

When the wrapped error is a `URLError` indicating no connectivity (`.notConnectedToInternet`, `.networkConnectionLost`) or a timed-out request (`.timedOut`), the default Error placeholders swap their icon for a Wi-Fi-specific one and (SwiftUI only, since UIKit's Error placeholder has no separate title slot) their title for "Connection Issue" instead of "Something Went Wrong" — every other error, including other `URLError` codes, keeps the generic treatment. `ScreenState.isConnectivityError(_:)` exposes the same check for a fully custom placeholder.

`ScreenState.isServerError(_:)` recognizes a distinct kind of failure: a 5xx-style server error. `URLError` has no HTTP status code of its own (a non-2xx response completes successfully at the `URLSession` level), so this checks whether the wrapped error conforms to `ScreenStateServerError` — a one-property protocol your own API error type adopts to expose `statusCode` — with a code in the 500-599 range. When it qualifies, the default Error placeholders swap their icon for a server-rack one and (SwiftUI only) their title for "Service Unavailable" instead of "Something Went Wrong" — the same pattern as the connectivity-aware treatment above, just for a different failure kind.

The default Error placeholders also take an optional `secondaryAction: (title: String, action: () -> Void)?`, shown as a second button alongside Retry — e.g. a "Go Back" that's more appropriate than retrying when the failure isn't transient:

```swift
ScreenStateDefaultErrorView(error: error, onRetry: reload, secondaryAction: (title: "Go Back", action: goBack))
ScreenStateDefaultErrorUIView(error: error, onRetry: reload, secondaryAction: (title: "Go Back", action: goBack))
```

It's `nil` by default, so existing call sites are unaffected. `ScreenStateView`, `ScreenStateContainerView`, and `ScreenStateViewController` all take the same `secondaryAction` parameter too, wiring it to their built-in Error placeholder the same way they already do for `onRetry`:

```swift
ScreenStateView(store.state, onRetry: reload, secondaryAction: (title: "Go Back", action: goBack)) { articles in
    List(articles) { article in Text(article.title) }
}
```

The default Error placeholders show `ScreenState.displayMessage(for:)` instead of `error.localizedDescription` directly — which is `localizedDescription` for most errors, but lets your own error types supply a message actually meant for the person using the app by conforming to `ScreenStateDisplayableError`:

```swift
struct APIError: ScreenStateDisplayableError {
    let displayMessage: String
}

store.setError(APIError(displayMessage: "That article was removed."))
```

See [`Error Presentation`](https://marinazvyagina.github.io/ScreenStates/documentation/screenstates/errorpresentation) for the full rundown of all three.

Every default placeholder also takes a `style: ScreenStatePlaceholderStyle`, defaulting to `.standard` (the full-screen treatment described above). Pass `.compact` to embed the same placeholder in a card or section instead of a whole screen: a smaller icon, smaller text, and — for the Loading spinner — no more forcing itself to fill all available space. `.compact` always keeps a vertical icon-above-text layout, since a card's size is dictated by the card, not the device's orientation.

```swift
ScreenStateDefaultEmptyView(style: .compact)
ScreenStateDefaultLoadingUIView(style: .compact)
```

For an alternative to the spinner, `ScreenStateShimmerLoadingView`/`ScreenStateShimmerLoadingUIView` render a pulsing skeleton (a circular avatar plus two text-line placeholders) instead — opt-in, since `ScreenStateDefaultLoadingView`/`UIView` are still what every default-wired container shows:

```swift
ScreenStateShimmerLoadingView()
ScreenStateShimmerLoadingUIView()
```

For a Loading placeholder that mirrors the exact shape of the real content instead of a generic spinner or skeleton, `ScreenStateRedactedLoadingView` renders whatever view you give it through SwiftUI's `.redacted(reason: .placeholder)`:

```swift
ScreenStateRedactedLoadingView {
    ArticleRow(article: .placeholder)
}
```

No UIKit equivalent — `redacted(reason:)` is a SwiftUI-only modifier.

The default Loading placeholder's spin animation respects Reduce Motion (SwiftUI's `accessibilityReduceMotion` environment value, UIKit's `UIAccessibility.isReduceMotionEnabled`) — the ring stays static instead of spinning, and the UIKit version responds immediately if Reduce Motion is toggled while it's already on screen. The shimmer Loading placeholder respects it the same way — its pulse stops instead of animating.

All three default placeholders' gradient icons/ring also respect Increase Contrast (SwiftUI's `colorSchemeContrast` environment value, UIKit's `UIAccessibility.isDarkerSystemColorsEnabled`) — they fall back to a solid `.label`/`.primary` tint instead of a gradient, and the UIKit versions respond immediately if Increase Contrast is toggled while already on screen. The shimmer Loading placeholder swaps its low-contrast skeleton fill for a more visible gray the same way.

To theme every default SwiftUI placeholder at once instead of passing a custom view at every call site, set a `ScreenStatesTheme` via `.screenStatesTheme(_:)` on a container view — every default placeholder beneath it in the hierarchy (including the shimmer Loading placeholder) picks it up:

```swift
MyScreenView()
    .screenStatesTheme(ScreenStatesTheme(tint: .indigo, titleFont: .title2, messageFont: .callout))
```

`tint` replaces the built-in gradient with a solid color; `titleFont`/`messageFont` replace the title and message/description text's font. Any property left `nil` (the default) keeps the built-in look. Increase Contrast still wins over `tint` — it's an accessibility need, not a branding preference.

UIKit's equivalent is `ScreenStatesThemeTrait`, using UIKit's trait system in place of an `Environment`: set it once via `traitOverrides` on a container view or view controller, and every default UIKit placeholder beneath it picks it up through `traitCollection` — `someContainerView.traitOverrides.screenStatesTheme = ScreenStatesTheme(tint: .indigo)`. Only `tint` carries over on the UIKit side, since there's no public `Font` → `UIFont` bridging API. A custom trait like this one isn't automatically bridged to/from SwiftUI's `Environment`, so a screen mixing both paradigms (e.g. a `UIHostingController` in a UIKit stack) needs to set the theme explicitly at the embedding point — see `ScreenStatesThemeTrait`'s documentation for the pattern.

The default Empty/Error placeholders' text scales with Dynamic Type — SwiftUI's via `ContentUnavailableView`'s own text styles, UIKit's via `UIFont.preferredFont(forTextStyle: .body, compatibleWith:)` — covered up to the largest accessibility size by snapshot tests.

## Installation — Swift Package Manager

**In Xcode:** File → Add Package Dependencies… → enter the repository URL → select the `ScreenStates` product → Add Package. Also listed on the [Swift Package Index](https://swiftpackageindex.com/MarinaZvyagina/ScreenStates).

**In `Package.swift`:**

```swift
dependencies: [
    .package(url: "https://github.com/<your-account>/ScreenStates.git", from: "1.0.0")
],
targets: [
    .target(
        name: "YourApp",
        dependencies: ["ScreenStates"]
    )
]
```

Then, in any file:

```swift
import ScreenStates
```

## The core type

```swift
public enum ScreenState<Value> {
    case empty
    case loading
    case data(Value)
    case error(Error)
}
```

Drive it with `ScreenStateStore`, an `@Observable` class that owns the state and knows how to run an async load:

```swift
let store = ScreenStateStore<[Article]>()

await store.load {
    try await api.fetchArticles()
}
// store.state is now .data([...]) or .error(...)
```

If `Value` is a `Collection` (an array, for example), use `loadCollection(_:)` instead — an empty result is mapped to `.empty` automatically:

```swift
await store.loadCollection {
    try await api.fetchArticles() // [] → .empty, otherwise → .data
}
```

You can also drive the state manually with `setLoading()`, `setEmpty()`, `setData(_:)`, and `setError(_:)`. When `Value: Equatable`, `setData(_:)` skips reassigning `state` entirely if the new value equals the current `.data` payload — `@Observable` invalidates observers on every write to a tracked property regardless of whether anything actually changed, so this avoids an unnecessary re-render when, say, a duplicate notification hands you data you already have.

### Transforming the wrapped value

`map(_:)` and `flatMap(_:)` transform a `.data` payload without manually switching over every other case first — the same idea as `Optional.map`/`Optional.flatMap`:

```swift
let titles: ScreenState<[String]> = state.map { articles in articles.map(\.title) }

let unread: ScreenState<[Article]> = state.flatMap { articles in
    let unread = articles.filter { !$0.isRead }
    return unread.isEmpty ? .empty : .data(unread) // flatMap can produce .empty itself
}
```

Use `map(_:)` when the transform always succeeds and never changes the "shape" of the result; reach for `flatMap(_:)` when it might, like filtering a collection down to nothing.

### Announcing transitions from a custom placeholder

The default placeholders announce every state transition to VoiceOver. `accessibilityAnnouncement` exposes that same wording per case, so a fully custom placeholder (passed to `ScreenStateView`'s `empty`/`loading`/`error` builders, for example) can announce transitions consistently with the rest of the app instead of inventing its own text:

```swift
.onAppear {
    if let announcement = state.accessibilityAnnouncement {
        AccessibilityNotification.Announcement(announcement).post() // SwiftUI
        // or: UIAccessibility.post(notification: .announcement, argument: announcement) // UIKit
    }
}
```

It's `nil` for `.data` (your own content is what VoiceOver should read at that point) and, for `.empty`, it's the default "Nothing Here" text — if your placeholder shows its own custom title instead, announce that title directly rather than this property, so VoiceOver matches what's actually on screen.

### Refreshing without losing data

`load(_:)`/`loadCollection(_:)` always show `.loading` first, which is right for an initial fetch but wrong for pull-to-refresh — the existing list shouldn't vanish behind a spinner just because it's being refetched. Use `refresh(_:)`/`refreshCollection(_:)` instead: they keep whatever is currently in `state` on screen while `operation` runs, and leave it there if `operation` fails instead of switching to `.error`:

```swift
List(articles) { ... }
    .refreshable {
        await store.refreshCollection { try await api.fetchArticles() }
    }
```

While a refresh is in flight, `store.isRefreshing` is `true`; if it fails, `store.state` is untouched and the error is reported via `store.refreshError` instead (so you can show a toast without discarding the list). Both fall back to `load(_:)`/`loadCollection(_:)` automatically when there's no data yet to preserve.

### Loading more pages

When `Value: RangeReplaceableCollection`, `loadNextPage(_:)` fetches another page and appends it to the existing `.data` collection instead of replacing `state` — the pagination counterpart of `refresh(_:)` keeping the list on screen:

```swift
List(articles) { ... }
    .task {
        if articles.last?.id == article.id {
            await store.loadNextPage { try await api.fetchArticles(page: nextPage) }
        }
    }
```

`store.isLoadingNextPage` is `true` while a page fetch is in flight; if it fails, `state` is untouched (the pages already loaded stay on screen) and the error is reported via `store.loadNextPageError` instead, the same shape as `refresh(_:)`/`refreshError`. It requires `state` to already be `.data` — call `loadCollection(_:)` first for the initial page — and does nothing otherwise.

### Retrying on failure

Some failures are worth retrying automatically before giving up — a flaky network call, for example. `loadWithRetry(maxAttempts:backoff:_:)` behaves like `load(_:)`, but retries a failing `operation` instead of settling into `.error` after the first failure:

```swift
await store.loadWithRetry(maxAttempts: 3) {
    try await api.fetchArticles()
}
```

`state` stays `.loading` across every attempt. `backoff` is called with the attempt number that just failed (`1`, `2`, …) and returns how long to wait before trying again; it defaults to doubling from one second. Only the final failure, once `maxAttempts` is reached, switches `state` to `.error`.

### Overlapping calls are safe

If a screen fires off a second `load`/`loadCollection`/`refresh`/`refreshCollection`/`loadWithRetry` call before an earlier one has finished — a fast double-tap on Retry, or a new search query arriving before the previous one resolved — only the most recently started call's result is ever applied. An earlier, now-stale response landing late is silently dropped instead of overwriting state a newer call already produced, and `isRefreshing` stays `true` until the newest in-flight refresh actually finishes, not whichever one happens to resolve first. You don't need to cancel anything yourself for this to hold.

### Cancelling an in-flight call

Call `store.cancel()` to stop whatever `load`/`loadCollection`/`refresh`/`refreshCollection`/`loadWithRetry` call is currently running — useful when a screen is torn down, or a search query is abandoned, before its fetch finished:

```swift
store.cancel() // e.g. from onDisappear, or right before firing off a newer query
```

Cancelling leaves `state` (and `isRefreshing`/`refreshError`) exactly as they were — it never surfaces a `CancellationError` through `state` the way letting `operation` itself fail would. If nothing is in flight, `cancel()` does nothing. You don't need to call it from `deinit` yourself, either — a deallocated store cancels whatever it was still tracking as a last-resort safety net.

### Resetting a store

`reset(to:)` snaps a store back to `.loading` (or any state you give it) outside of a `load`/`refresh` call — useful for a full sign-out/reset flow, where whatever the store was showing or fetching no longer applies:

```swift
store.reset() // back to .loading, as if freshly created
store.reset(to: .empty) // or straight to a specific state
```

It cancels whatever operation is currently in flight (as `cancel()` does) and clears `isRefreshing`/`refreshError`, so nothing stale can land and overwrite `state` after the reset.

### Previewing a screen in a specific state

Driving a store through a real `load(_:)` call just to see what the Empty or Error placeholder looks like is annoying in a `#Preview`. Give a preview-friendly screen its store via `init` instead of owning it in `@State`, and use the `preview`-prefixed factories to pin that store to one state:

```swift
struct ArticlesScreen: View {
    let store: ScreenStateStore<[Article]>

    var body: some View {
        ScreenStateView(store.state) { articles in
            List(articles) { Text($0.title) }
        }
    }
}

#Preview("Empty") {
    ArticlesScreen(store: .previewEmpty)
}
#Preview("Error") {
    ArticlesScreen(store: .previewError("Couldn't reach the server"))
}
#Preview("Data") {
    ArticlesScreen(store: .previewData([.sample]))
}
```

`previewError(_:)` uses a built-in `ScreenStatePreviewError` so you don't need a placeholder `Error` type of your own. `preview(_:)` accepts any `ScreenState` directly for anything the named helpers don't cover.

## How a screen was opened

`ScreenState` only models what a screen is showing right now. `ScreenOpenSource` is a separate, independent type for *how the screen came to be visible* — freshly pushed, popped back to, presented modally, deep-linked, or opened from a Home Screen shortcut — so a screen can change its behavior accordingly (e.g. skip a reload when merely returning to it):

```swift
public enum ScreenOpenSource<Screen> {
    case push(from: Screen)
    case pop(from: Screen)
    case presented(from: Screen)
    case deepLink(URL)
    case shortcut(id: String)
    case tabSelection
    case unknown
}
```

ScreenStates can't detect this on its own — pass it in wherever your app already knows the answer (a coordinator, a router, a `NavigationStack` path change, `onOpenURL`, a shortcut-item handler):

```swift
func onAppear(source: ScreenOpenSource<AppScreen>) {
    if source.isPop {
        return // already have data from before — nothing to do
    }
    Task { await store.loadCollection { try await api.fetchArticles() } }
}
```

## Analytics

ScreenStates can turn screen opens and `ScreenState` transitions into analytics events, without depending on any specific analytics SDK. Implement `ScreenAnalyticsTracker` once per backend you use — Firebase, Mixpanel, Amplitude, your own logging endpoint, a debug console print, whatever — converting the event's backend-agnostic `AnalyticsValue` parameters to that SDK's own format:

```swift
struct ConsoleScreenTracker: ScreenAnalyticsTracker {
    func track(_ event: ScreenAnalyticsEvent) {
        print(event.name, event.parameters)
    }
}
```

Then hand as many trackers as you like to a `ScreenAnalyticsService`, and wire it to a screen:

```swift
let analytics = ScreenAnalyticsService(trackers: [PrintScreenAnalyticsTracker(), FirebaseScreenTracker()])

analytics.trackScreenOpened("Articles", source: openSource?.analyticsKind)
analytics.observeStateChanges(of: store, screen: "Articles")
```

ScreenStates ships two ready-made trackers so you don't have to write `ConsoleScreenTracker` yourself: `PrintScreenAnalyticsTracker` logs every event to the console (handy for confirming events fire at the right moments during development), and `NoOpScreenAnalyticsTracker` silently discards everything (a harmless placeholder for tests, Previews, or a build where you don't want a real backend wired up yet).

`trackScreenOpened(_:source:)` sends one `screen_opened` event. `observeStateChanges(of:screen:)` uses the same `withObservationTracking` mechanism as `ScreenStateContainerView` to watch a `ScreenStateStore` and sends a `screen_state_changed` event (with the error's description, when transitioning to `.error`) for every subsequent transition — call it once, e.g. right where you create the store. It also times every `.loading` span: when the state leaves `.loading` for `.data`, `.empty`, or `.error`, it sends a `screen_load_duration` event carrying that outcome and the elapsed `duration_ms`, so you can chart load times and failure rates without wiring up your own stopwatch. Every tracker registered with the service receives every event, so you can fan the same screen out to multiple analytics backends at once.

## Quick start — SwiftUI

```swift
import SwiftUI
import ScreenStates

struct ArticlesScreen: View {
    @State private var store = ScreenStateStore<[Article]>()

    var body: some View {
        ScreenStateView(store.state, onRetry: reload) { articles in
            List(articles) { article in
                Text(article.title)
            }
        }
        .task { await reload() }
    }

    private func reload() async {
        await store.loadCollection { try await api.fetchArticles() }
    }
}
```

That's it: `ScreenStateView` shows the default Loading spinner, Empty placeholder, or Error view (with a working Retry button) automatically, and your `content` closure only ever runs for the `.data` case.

When `Value: Equatable`, `ScreenStateView` conforms to `Equatable` too (comparing by `state` alone, ignoring the placeholder/content closures) — append `.equatable()` to skip re-rendering it entirely whenever the previous and new `state` compare equal, the SwiftUI-idiomatic counterpart to `ScreenStateStore.setData(_:)`'s own `Value: Equatable` guard against a redundant `@Observable` invalidation:

```swift
ScreenStateView(store.state, onRetry: reload) { articles in
    List(articles) { article in Text(article.title) }
}
.equatable()
```

If you'd rather not wrap the whole call site in an initializer, `.screenState(_:onRetry:content:)` is the same thing as a modifier:

```swift
EmptyView()
    .screenState(store.state, onRetry: reload) { articles in
        List(articles) { article in Text(article.title) }
    }
```

### Custom Empty / Loading / Error views

```swift
ScreenStateView(store.state) { articles in
    ArticleList(articles)
} empty: {
    ContentUnavailableView("No Articles Yet", systemImage: "newspaper")
} loading: {
    ProgressView("Loading articles…")
} error: { error in
    MyErrorBanner(error: error, retry: reload)
}
```

A fully custom placeholder like `MyErrorBanner` can still announce transitions to VoiceOver with the exact same wording the default placeholders use, via `ScreenState.accessibilityAnnouncement` — see [Announcing transitions from a custom placeholder](#announcing-transitions-from-a-custom-placeholder) below.

## Quick start — UIKit

```swift
import UIKit
import ScreenStates

final class ArticlesViewController: UIViewController {
    private let store = ScreenStateStore<[Article]>()
    private lazy var container = ScreenStateContainerView<[Article]>(onRetry: { [weak self] in
        Task { await self?.reload() }
    }) { articles in
        let list = ArticleListView(articles: articles) // any UIView you build from `articles`
        return list
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        container.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(container)
        NSLayoutConstraint.activate([
            container.topAnchor.constraint(equalTo: view.topAnchor),
            container.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            container.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        container.bind(to: store) // keeps container.state in sync with store.state

        Task { await reload() }
    }

    private func reload() async {
        await store.loadCollection { try await api.fetchArticles() }
    }
}
```

`bind(to:)` uses `withObservationTracking` under the hood — the same Observation framework mechanism SwiftUI itself relies on — so `ScreenStateContainerView` re-renders automatically whenever `store.state` changes, with no Combine or NotificationCenter involved. Calling `bind(to:)` again with a different store (e.g. reusing a container across cells) immediately reflects the new store and stops reacting to the previous one.

A SwiftUI view can just read `store.isRefreshing`/`store.refreshError` directly — any property access inside its `body` is tracked automatically. `ScreenStateContainerView` has no `body` to do that in, so it reports both through `ScreenStateContainerViewDelegate` instead:

```swift
container.delegate = self // conform to ScreenStateContainerViewDelegate

func screenStateContainerViewDidUpdateIsRefreshing(_ isRefreshing: Bool) {
    refreshSpinner.isHidden = !isRefreshing
}

func screenStateContainerViewDidUpdateRefreshError(_ error: Error?) {
    guard let error else { return }
    showToast(error.localizedDescription)
}
```

Both methods have empty default implementations, so a conformer only needs whichever one it actually cares about.

Pass `pullToRefresh` to wire up a `UIRefreshControl` automatically — it only takes effect when the `.data` content view is a `UIScrollView` (or subclass, e.g. `UITableView`/`UICollectionView`), since pull-to-refresh has nothing to attach to otherwise:

```swift
private lazy var container = ScreenStateContainerView<[Article]>(
    onRetry: { [weak self] in Task { await self?.reload() } },
    pullToRefresh: { [weak self] in
        await self?.store.refreshCollection { try await api.fetchArticles() }
    }
) { articles in
    ArticlesTableView(articles: articles) // a UITableView subclass
}
```

The refresh control's spinning state stays in sync with `store.isRefreshing` regardless of what triggered a refresh — the pull gesture itself, or something else (e.g. a toolbar button) calling `refresh(_:)`/`refreshCollection(_:)` directly — so it can't get stuck showing or hiding incorrectly. `UIRefreshControl` is unavailable on tvOS, so `pullToRefresh` is accepted there too (for a uniform API across platforms) but never takes effect.

### Skipping the boilerplate with ScreenStateViewController

Every screen above repeats the same `viewDidLoad()` boilerplate: pin the container to the view's edges, then bind it to the store. Subclass `ScreenStateViewController<Value>` instead and it's handled for you:

```swift
final class ArticlesViewController: ScreenStateViewController<[Article]> {
    private let articleStore: ScreenStateStore<[Article]>

    init() {
        let store = ScreenStateStore<[Article]>()
        articleStore = store
        super.init(store: store, onRetry: { Task { await store.loadCollection { try await api.fetchArticles() } } }) { articles in
            ArticleListView(articles: articles)
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        Task { await articleStore.loadCollection { try await api.fetchArticles() } }
    }
}
```

`store` is exposed as a public property; the fully-customized-placeholders initializer is available too, mirroring `ScreenStateContainerView`'s own two initializers.

`ScreenStateViewController` already conforms to `ScreenStateContainerViewDelegate` for you — override its `isRefreshingDidChange(_:)`/`refreshErrorDidChange(_:)` (both `open`, empty by default) instead of setting a delegate yourself.

### Custom Empty / Loading / Error views

```swift
ScreenStateContainerView<[Article]>(
    emptyView: MyEmptyView(),
    loadingView: MyLoadingView(),
    errorView: { error in MyErrorView(error: error) },
    content: { articles in ArticleListView(articles: articles) }
)
```

## Demo app

[`Demo/ScreenStatesDemo`](Demo/ScreenStatesDemo) is a runnable five-screen app —
two SwiftUI screens (Rey Skywalker, Finn) and two UIKit screens (Kylo Ren, Poe
Dameron) — that auto-cycles through all four states every couple of seconds
using the library's real API. Finn's screen instead auto-cycles through
`loadNextPage(_:)`'s pagination, one page at a time. Poe's screen is built on
`ScreenStateViewController` instead of wiring `ScreenStateContainerView` by
hand like Kylo Ren's does, and applies `ScreenStatesThemeTrait` for a solid
indigo tint. A fifth, settings-style screen lets you preview the Empty
placeholder's built-in title in any of the eight shipped languages. Open
`Demo/ScreenStatesDemo/ScreenStatesDemo.xcodeproj` and run it.

## Documentation

Full API reference and getting-started guides for both paradigms — plus a Recipes article covering common multi-screen patterns (list + detail, one store per tab, master-detail), a Concurrency & Cancellation article covering overlapping calls, `cancel()`, and `reset(to:)`, a Pagination article covering `loadNextPage(_:)`, `isLoadingNextPage`, and `loadNextPageError`, an Accessibility article rounding up VoiceOver, Reduce Motion, Increase Contrast, Dynamic Type, and identifiers, a Localization article covering how to add a language and override individual default strings per-app, a Styling article covering the `.compact` style, the shimmer/redacted alternative Loading placeholders, and `ScreenStatesTheme`, an Error Presentation article covering the offline-aware variant, the secondary action slot, and `ScreenStateDisplayableError`, a Performance article covering the binary-size, DocC-archive-size, and build-time budgets, the `Task` lifecycle guarantee, and the default placeholders' re-render characteristics, and a SwiftUI & UIKit Equivalents article matching every SwiftUI type to its UIKit counterpart in one table — are published at
**[marinazvyagina.github.io/ScreenStates](https://marinazvyagina.github.io/ScreenStates/documentation/screenstates/)**,
generated with DocC. CI regenerates and commits it automatically on every push to `main`; [`Scripts/generate-docs.sh`](Scripts/generate-docs.sh) runs the same process locally, for a preview before pushing.

## API reference

| Type | Purpose |
|---|---|
| `ScreenState<Value>` | `.empty`, `.loading`, `.data(Value)`, `.error(Error)`, plus `value`, `error`, `isLoading`, `isEmpty`, `isData`, `isError`, `analyticsKind`, `accessibilityAnnouncement`, `map(_:)`, `flatMap(_:)`, `isConnectivityError(_:)`, `isServerError(_:)`, `displayMessage(for:)` helpers; conforms to `Equatable`/`Hashable` when `Value` does (the `.error` case compares/hashes via the `NSError` bridge); `CustomDebugStringConvertible` gives `po state`/print a concise one-line description (e.g. `.data(3 items)` for a `Collection` payload) |
| `ScreenStateDisplayableError` | Protocol: `displayMessage: String`, a user-facing message distinct from `localizedDescription`; `ScreenState.displayMessage(for:)` uses it when the wrapped error conforms |
| `ScreenStateServerError` | Protocol: `statusCode: Int`; `ScreenState.isServerError(_:)` is `true` when the wrapped error conforms with a code in 500-599 — the default Error placeholders show a server-rack icon and (SwiftUI only) a "Service Unavailable" title for it |
| `ScreenStateStore<Value>` | `@Observable` container: `state`, `load(_:)`, `loadCollection(_:)` (when `Value: Collection`), `loadNextPage(_:)` (when `Value: RangeReplaceableCollection`, appends to existing `.data`), `loadWithRetry(maxAttempts:backoff:_:)`, `refresh(_:)`, `refreshCollection(_:)` (when `Value: Collection`), `cancel()`, `reset(to:)`, `isRefreshing`, `refreshError`, `isLoadingNextPage`, `loadNextPageError`, `setLoading()`, `setEmpty()`, `setData(_:)` (skips a redundant `@Observable` invalidation when `Value: Equatable` and the value is unchanged), `setError(_:)`, plus `preview(_:)`, `previewLoading`, `previewEmpty`, `previewData(_:)`, `previewError(_:)` factories for `#Preview` |
| `ScreenStatePreviewError` | Generic `LocalizedError` used by `previewError(_:)` |
| `ScreenStateView<Value, Content>` | SwiftUI container that switches on a `ScreenState`, with `onRetry`/`secondaryAction` wired to the default Error placeholder; conforms to `Equatable` (by `state` alone) when `Value: Equatable`, enabling `.equatable()`'s render-skipping fast path |
| `View.screenState(_:onRetry:secondaryAction:content:)` | View-modifier sugar for `ScreenStateView(_:onRetry:secondaryAction:content:)` |
| `ScreenStateContainerView<Value>` | UIKit `UIView` container that switches on a `ScreenState`, with `onRetry`/`secondaryAction` wired to the default Error placeholder; `bind(to:)` syncs it to a store; `delegate: ScreenStateContainerViewDelegate?` reports `isRefreshing`/`refreshError`; `pullToRefresh: (() async -> Void)?` wires a `UIRefreshControl` when the `.data` content view is a `UIScrollView` (iOS/visionOS only — a no-op on tvOS) |
| `ScreenStateContainerViewDelegate` | `screenStateContainerViewDidUpdateIsRefreshing(_:)`/`screenStateContainerViewDidUpdateRefreshError(_:)`, both with empty default implementations |
| `ScreenStateViewController<Value>` | `UIViewController` base class wrapping a full-bounds `ScreenStateContainerView` (with the same `onRetry`/`secondaryAction`/`pullToRefresh`) bound to `store`; subclass it to skip the `viewDidLoad()` boilerplate; override `isRefreshingDidChange(_:)`/`refreshErrorDidChange(_:)` for the same two callbacks |
| `ScreenStateDefault{Empty,Loading,Error}View` | Default SwiftUI placeholders; take a `style: ScreenStatePlaceholderStyle`; the Error one also takes a `secondaryAction: (title: String, action: () -> Void)?` |
| `ScreenStateDefault{Empty,Loading,Error}UIView` | Default UIKit placeholders; take a `style: ScreenStatePlaceholderStyle`; the Error one also takes a `secondaryAction: (title: String, action: () -> Void)?` |
| `ScreenStatePlaceholderStyle` | `.standard` (fills a whole screen) or `.compact` (smaller icon/text, sized to fit a card or section) |
| `ScreenStateShimmerLoadingView` / `ScreenStateShimmerLoadingUIView` | Opt-in pulsing-skeleton alternative to the default spinner Loading placeholder |
| `ScreenStatesTheme` | `tint`/`titleFont`/`messageFont` overrides for every default SwiftUI placeholder; set via `View.screenStatesTheme(_:)` |
| `ScreenStatesThemeTrait` | Bridges `ScreenStatesTheme` into UIKit's trait system; read via `UITraitCollection.screenStatesTheme`, set via `UITraitOverrides.screenStatesTheme` (e.g. `someView.traitOverrides.screenStatesTheme = theme`); the default UIKit placeholders apply its `tint` the same way the SwiftUI ones do (`titleFont`/`messageFont` are SwiftUI-only — no public `Font` → `UIFont` bridging API exists) |
| `ScreenStateRedactedLoadingView` | Opt-in Loading placeholder that redacts your real content view (`.redacted(reason: .placeholder)`) instead of showing a generic spinner/skeleton |
| `ScreenOpenSource<Screen>` | `.push`/`.pop`/`.presented(from:)`, `.deepLink(URL)`, `.shortcut(id:)`, `.tabSelection`, `.unknown`, plus `isPop`, `originatingScreen`, `analyticsKind` helpers |
| `ScreenAnalyticsEvent` | Backend-agnostic event: `name`, `parameters: [String: AnalyticsValue]`, plus `.screenOpened(screen:source:)`, `.screenStateChanged(screen:from:to:errorDescription:)`, `.screenLoadDuration(screen:outcome:milliseconds:)`, `.screenRetryTapped(screen:)`, `.screenNextPageLoaded(screen:)`, and `.screenNextPageFailed(screen:errorDescription:)` factories |
| `AnalyticsValue` | `.string`/`.int`/`.double`/`.bool` — the primitive parameter values every analytics SDK accepts |
| `ScreenAnalyticsTracker` | Protocol you implement per analytics backend: `track(_ event: ScreenAnalyticsEvent)` |
| `ScreenAnalyticsService` | Fans events out to every registered `ScreenAnalyticsTracker`: `track(_:)`, `trackScreenOpened(_:source:)`, `trackRetryTapped(_:)`, `trackNextPageLoaded(_:)`, `trackNextPageFailed(_:errorDescription:)`, `observeStateChanges(of:screen:)` |
| `PrintScreenAnalyticsTracker` | Ready-made `ScreenAnalyticsTracker` that logs every event to the console |
| `NoOpScreenAnalyticsTracker` | Ready-made `ScreenAnalyticsTracker` that silently discards every event |

## FAQ

**What's the minimum platform version?** iOS 17, macOS 14, tvOS 17, watchOS 10, or visionOS 1 — set by the Observation framework's own minimums (`@Observable` isn't available any earlier), not by anything ScreenStates itself does. See [Requirements](#requirements) above for what's available on each.

**SwiftUI or UIKit?** Whichever your screen is already built with — `ScreenStateStore` is paradigm-agnostic, so the same store works with either. Use `ScreenStateView` (or `.screenState(_:onRetry:secondaryAction:content:)`) for a SwiftUI screen, and `ScreenStateContainerView`/`ScreenStateViewController` for a UIKit one. A screen never needs both; see the [SwiftUI & UIKit Equivalents](https://marinazvyagina.github.io/ScreenStates/documentation/screenstates/swiftuianduikitequivalents) DocC article if you're porting one screen's pattern to the other paradigm.

**When should I reach for the Analytics module?** Only once you actually want to track screen opens, retries, or load durations for a `ScreenStateStore` — it's a separate, opt-in layer (`ScreenAnalyticsService`/`ScreenAnalyticsTracker`) that nothing else in the package depends on. Skip it entirely if you don't have an analytics backend to send events to; `ScreenState`/`ScreenStateStore`/the views all work the same without it.

## Used By

Using ScreenStates in your app? Add yourself here via PR — just your app/company name, optionally linked to your App Store page or website.

- *(be the first!)*

## Contributing

Bug reports, feature requests, and PRs are welcome — see [`CONTRIBUTING.md`](CONTRIBUTING.md) for build/test commands and conventions. Not sure something's a bug, or just stuck on an API? [**Q&A Discussions**](https://github.com/MarinaZvyagina/ScreenStates/discussions/categories/q-a) is a lighter-weight alternative to opening an issue.

## License

Released under the [MIT License](LICENSE).
