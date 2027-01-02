# Changelog

All notable changes to this project are documented in this file.
Versioning follows [Semantic Versioning](https://semver.org/) (`major.minor.patch`).

## [1.140.0]

- Add a new `tag-message.yml` workflow, triggered on `v*` tag pushes (separate from `tests.yml`, so it doesn't also fire every other job on a tag push): fails if the pushed tag's annotated message is missing a `Highlights:` section or an explicit breaking-change statement, per the format `RELEASING.md` already documents. Only checks the tag that triggered the run, not every historical tag — several predate this format (`v1.0.0` has no breaking-change statement since there was nothing yet to break; `v1.0.1` has no literal `Highlights:` line). Verified both the pass case (against the real `v1.95.0` message) and the fail case (against a deliberately malformed message) locally before committing. Cross-referenced from `RELEASING.md`'s tagging steps. Completes another of Week 28's ROADMAP.md items. CI-only; no source changes.

## [1.139.0]

- Add a "Warn if CHANGELOG.md has drifted far past the latest tag" CI job: counts `## [x.y.z]` entries above the one matching `git describe --tags --abbrev=0` and posts a `::warning::` annotation (non-blocking, doesn't fail the build) if there are more than 15. Directly motivated by the 91-version gap between `v1.4.0` and `v1.95.0` going unnoticed for months. Verified the exact counting logic locally against the real repo state first — currently 43 untagged entries since `v1.95.0`, confirming the job would actually fire a warning today, not just pass vacuously. Completes the first of Week 28's ROADMAP.md items. CI-only; no source changes.

## [1.138.0]

- Add "The DocC archive size budget" and "The build-time budget" sections to the Performance DocC article, and update its overview from "three ways" to "five ways" (now three CI-enforced budgets, not one). Updated README's Performance article summary to match. Completes the last of Week 27's ROADMAP.md items. Docs-only; no source changes.

## [1.137.0]

- Add a "Build time budget" CI job: times a clean `swift build` from scratch and fails if it exceeds the budget committed in the new `.github/build-time-budget.json` (300 seconds; measured 44-67s locally across a few clean runs, leaving generous headroom for runner-to-runner variance). Mirrors the `binary-size` job's pattern. Documented in `CONTRIBUTING.md` alongside the binary-size and DocC-archive-size budgets. Completes another of Week 27's ROADMAP.md items. CI/docs-only; no source changes.

## [1.136.0]

- Fix `loadNextPage(_:)` copying the entire existing collection on every single page fetch, regardless of reserved capacity: `var combined = existing; combined.append(contentsOf:)` forced a copy-on-write copy because `self.state` itself still held its own reference to `existing` for the whole duration of the append. Momentarily dropping that reference (`self = .empty`, mutate the now-uniquely-referenced local binding, reassign) makes the append genuinely in place, confirmed via buffer-pointer identity -- and confirmed the fix still fires `@Observable`'s `state` exactly once per call, not twice, so `ScreenAnalyticsService.observeStateChanges(of:screen:)` and every other state observer are unaffected. New `loadNextPageAppendsInPlaceWithoutCopyingExistingData` regression test, checked against both the old (fails) and new (passes) implementation before committing. Completes another of Week 27's ROADMAP.md items. Behavior-preserving; no public API changes.

## [1.135.0]

- Add `trackFanOutStaysLinearWithManyTrackers`, a deterministic regression test for `ScreenAnalyticsService.track(_:)`'s fan-out loop: registers 1,000 counting trackers, calls `track(_:)` 3 times, and asserts exactly `trackerCount * callCount` total invocations with every tracker seeing exactly `callCount` of them. Catches an accidental O(n²) fan-out (e.g. a future change that re-iterates `trackers` per tracker) without a flaky wall-clock `measure` benchmark. New `CountingTracker` test double alongside the existing `SpyTracker`. Completes another of Week 27's ROADMAP.md items. Test-only; no source changes.

## [1.134.0]

- Add a "Check DocC archive size budget" CI step to the `docs` job: sums every file's exact byte size inside the `.doccarchive` `xcodebuild docbuild` already produces for that job, failing if it exceeds the budget committed in the new `.github/docc-archive-size-budget.json` (65,000,000 bytes; measured ~48-52MB locally across a few runs, leaving real headroom). Mirrors the existing `binary-size` job's pattern exactly — a deliberate, reviewed growth bumps `maxBytes` as part of the same PR, the job never bumps it on its own. Runs on every push and PR, not just main, unlike the docs-regeneration step it sits next to in the same job. Documented in `CONTRIBUTING.md` alongside the binary-size budget's own paragraph. Completes the first of Week 27's ROADMAP.md items. CI/docs-only; no source changes.

## [1.133.0]

- Add a "The server-error variant" section to the Error Presentation DocC article documenting `ScreenState.isServerError(_:)`/`ScreenStateServerError`, the SwiftUI-only "Service Unavailable" title change (UIKit's Error placeholder has no separate title slot), the shared `server.rack` icon, and the three-way `accessibilityAnnouncement` distinction. Cross-referenced `ScreenStateServerError` from the article's "See Also" list and updated the overview paragraph's "three pieces" count to four. Completes the last of Week 26's ROADMAP.md items. Docs-only; no source changes.

## [1.132.0]

- Add regression + snapshot tests for the server-error treatment across both placeholder flavors, mirroring the existing connectivity-error coverage exactly: a colorful-icon snapshot test at both standard and largest Dynamic Type sizes for each of `ScreenStateDefaultErrorView`/`ScreenStateDefaultErrorUIView`, plus a Core-level regression test confirming `accessibilityAnnouncement` uses the new "Service Unavailable" title for a `ScreenStateServerError`. Completes another of Week 26's ROADMAP.md items. Test-only; no source changes.

## [1.131.0]

- Thread `ScreenState.isServerError(_:)`'s 5xx-style server-error treatment through both default Error placeholders, matching the existing connectivity-aware pattern: a `server.rack` icon (verified as a real SF Symbol before relying on it) and, SwiftUI only — UIKit's Error placeholder has no separate title slot — a new "Service Unavailable" title (localized across all 8 shipped languages) instead of "Something Went Wrong". `accessibilityAnnouncement` reflects the same three-way distinction (connectivity/server/generic), so VoiceOver matches what's on screen. Verified by rendering the new treatment via `ImageRenderer` before committing, not just by code review. Additive API; no source changes needed at existing call sites.

## [1.130.0]

- Add `ScreenState.isServerError(_:)`, recognizing a 5xx-style server error distinct from `isConnectivityError(_:)`'s transport-level check. `URLError` has no HTTP status code of its own (a non-2xx response completes successfully at the `URLSession` level), so this checks a new `ScreenStateServerError` protocol (`statusCode: Int`) your own API error type can adopt, mirroring `ScreenStateDisplayableError`'s pattern. Detection-only for now -- the default Error placeholders don't yet show a distinct icon/title for it; that's a separate, already-planned follow-up (`ROADMAP.md`'s next Week 26 item) rather than a half-finished treatment shipped alongside this. Additive API; no source changes needed at existing call sites.

## [1.129.0]

- Add a localized `ScreenStateDisplayableError` example to the Error Presentation DocC article and `ScreenStateDisplayableError`'s own doc comment, alongside the existing hardcoded-English one. Clarifies a non-obvious distinction: `displayMessage` is a computed property read fresh on every access, not a value captured once at `init` time the way the package's own built-in placeholder strings are (see the Localization article's "Dynamic Type across languages" section) — so it's free to resolve via `String(localized:)` without hitting that same gotcha. Completes the first of Week 26's ROADMAP.md items. Docs-only; no behavior changes.

## [1.128.0]

- Re-record `Demo/ScreenStatesDemo/Media/demo.gif`: the old GIF predated the Finn, Poe, and Languages tabs entirely (only Rey and Kylo Ren were shown). Captured one full five-tab auto-rotation via `xcrun simctl io <udid> recordVideo`, converted with `ffmpeg` (8fps, 340px wide, palette-based dithering) to match the previous GIF's size/style. Updated both READMEs' alt text and the Demo README's description of how it was recorded. Completes the last of Week 25's Demo app items. Docs/media-only; no source changes.

## [1.127.0]

- Add a realistic conditional-UI spot for `isData`/`isError` to the Rey Skywalker Demo app screen: a toolbar status dot (green checkmark while `store.state.isData`, red warning while `store.state.isError`, hidden otherwise) that stays visible across every state, since it sits on the surrounding `NavigationStack` rather than inside the content `ScreenStateView` swaps between placeholders and data. Extended the existing `testReyScreenCyclesThroughAllFourStates` XCUITest to also assert both indicator states appear during the cycle, rather than adding a separate app launch. Completes another of Week 25's Demo app items. Demo-only; no package source changes.

## [1.126.0]

- Add a fifth Demo app screen, "Languages": a settings-style SwiftUI screen with a `Picker` over all eight languages `Localizable.xcstrings` ships, showing a live preview of the Empty placeholder's built-in title in the selected language. Works around the same `.environment(\.locale, _:)` limitation the Localization DocC article documents by loading the chosen language's `.lproj` sub-bundle directly -- the package's own test suite's technique, adapted for an external app target where `Bundle.module` isn't accessible (locates the SPM-generated `ScreenStates_ScreenStates.bundle` via `Bundle.main`, with a scan over `Bundle.allBundles`/`allFrameworks` as a fallback). Honestly scoped to the Empty placeholder's title specifically, the only one of the three default placeholders whose text is overridable per-call. New `testLanguagePreviewScreenShowsLocalizedTitleForSelectedLanguage` XCUITest switches to Russian and asserts the real Cyrillic translation appears, proving the bundle lookup actually resolves a translation rather than silently falling back to English. Completes another of Week 25's Demo app items.

## [1.125.0]

- Add a fourth Demo app screen, Poe Dameron: UIKit, built on `ScreenStateViewController` instead of wiring `ScreenStateContainerView` by hand (the first Demo coverage of that base class), and the first screen applying `ScreenStatesThemeTrait` — `view.traitOverrides.screenStatesTheme = ScreenStatesTheme(tint: .indigo)`, the exact example from the Styling DocC article. Confirmed the indigo tint actually reaches the default Loading placeholder in the running app (not just the package's own unit test) via a real simulator screenshot. New `PoeFactsService`/`CharacterFact.poeSamples` mirror `ReyFactsService`'s deterministic empty/data/error/partial-data cycle, since this screen's new angle is the theme, not a different error-handling shape. New `testPoeScreenCyclesThroughAllFourStates` XCUITest, matching existing precedent of asserting on visible text, not tint color. Completes one of Week 25's Demo app items.

## [1.124.0]

- Add a "Dynamic Type across languages" section to the Localization DocC article: documents the previous entry's largest-Dynamic-Type clipping guarantee (Spanish/Japanese measure tallest today, comfortably within budget), and the `.environment(\.locale, _:)` gotcha that investigation surfaced — it has no effect on any built-in placeholder string, since each resolves as an eagerly-evaluated default-argument value before any environment modifier applies. Completes Week 24 of `ROADMAP.md`. Docs-only; no source changes.

## [1.123.0]

- Add `emptyViewTranslatedTitleDoesNotClipAtLargestDynamicTypeSize`, a regression test parameterized over all 8 shipped languages confirming the Empty view's real translated title fits within the existing largest-Dynamic-Type snapshot test's canvas (measured Spanish/Japanese as tallest at 285pt against a 600pt budget). Found and worked around a real testability gap along the way: `.environment(\.locale, _:)` has no effect on any `ScreenStatesStrings.swift` string, since each resolves via `String(localized:bundle:)` as an eagerly-evaluated default-argument value, not inside a view's `body` — meaning every existing RTL test in this file only ever exercised the icon's mirrored position, never actual non-English text. The new test loads each language's `.lproj` sub-bundle directly instead. Test-only; no source changes.

## [1.122.0]

- Document that none of the five default placeholder strings need a String Catalog plural variation — each is a fixed title/label/announcement with no interpolated count, confirmed by auditing every string in `Sources/ScreenStates/`. Added to the Localization DocC article so the conclusion (and reasoning) doesn't need re-deriving later. Docs-only; no source changes.

## [1.121.0]

- Add Simplified Chinese (`zh-Hans`) and Arabic (`ar`) localizations for all five default placeholder strings in `Localizable.xcstrings`, alongside the existing English/Spanish/French/Russian/German/Japanese. Verified against the exact CI `localization-check` query locally before committing. The existing Arabic RTL layout snapshot tests only assert gradient-icon pixel position, not text content, so they're unaffected. Updates README and the Localization DocC article's language list, and swaps that article's "Adding a language" example from `zh-Hans` to `it` since `zh-Hans` is no longer hypothetical.

## [1.120.0]

- Add German (`de`) and Japanese (`ja`) localizations for all five default placeholder strings in `Localizable.xcstrings`, alongside the existing English/Spanish/French/Russian. Verified against the exact CI `localization-check` query locally before committing. Updates README and the Localization DocC article's language list, and swaps that article's "Adding a language" example from `de` to `zh-Hans` since `de` is no longer hypothetical.

## [1.119.0]

- Add a regression test (`placeholderTextMeetsWCAGAAContrast`) guaranteeing the default Empty/Error placeholders' title/message text meets WCAG AA contrast (4.5:1) against `.systemBackground`, in both light and dark mode, computed from real resolved `UIColor` components. Scoped to text only, not the decorative gradient icons (formally exempt under WCAG 1.4.11) — measuring the icon gradient anyway found `.systemYellow`/`.systemOrange` fail even the lenient 3:1 non-text threshold in light mode, filed as a new `ROADMAP.md` item pending a branding decision rather than fixed or ignored silently. Documented in a new "Contrast" section of the Accessibility DocC article. Test-only; no behavior changes.

## [1.118.0]

- Add a regression test (`accessibilityIdentifierNeverLeaksIntoLabel`) confirming `accessibilityIdentifier` never leaks into `accessibilityLabel` across the default UIKit placeholder views and the Retry/secondary action buttons. `ScreenStateDefaultErrorUIView.retryButton` is now internal, not `private`, so the test can reach it. UIKit-only — no equivalent unit-testable accessibility tree for the SwiftUI side in this test target; documented as a code-review-only guarantee there instead of silently assumed covered. Test-only; no behavior changes.

## [1.117.0]

- Mark every default placeholder's title as a VoiceOver heading: `.accessibilityHeading(.unspecified)` on the SwiftUI side (Empty's three layouts, Error's `.standard` one — Error's compact layouts show no title), `UIAccessibilityTraits.header` on `ScreenStateDefaultEmptyUIView.titleLabel` (UIKit's Error view has no separate title slot). `.unspecified` rather than a concrete level, since a reusable component shouldn't impose a heading level that might clash with the surrounding screen's own hierarchy. Documented in the Accessibility DocC article.

## [1.116.0]

- Add a CI job (`api-surface-diff-comment`) that posts a human-readable ADDED/REMOVED/CHANGED summary of the public API diff as a PR comment, via a new `Scripts/api-surface-diff.py`. Line-diff-based, not symbol-graph-based — a lighter-weight companion to the existing `diagnose-api-breaking-changes` gate, not a replacement. Updates one comment across repeated pushes (`gh pr comment --edit-last --create-if-none`) and skips posting when there's no public API diff. CI-only; no source changes. This completes Week 22 of `ROADMAP.md`.

## [1.115.0]

- Add a "Regression report" GitHub issue template (`.github/ISSUE_TEMPLATE/regression_report.yml`), distinct from the general bug report: asks for both the first broken version and the last known-good one, narrowing the search to the range between two tags now that releases are being cut again. Cross-referenced from `CONTRIBUTING.md`. Repo-only; no source changes.

## [1.114.0]

- Add a CI check (`api-reference-check`) that fails if a public top-level type in `Sources/` has no mention in README's API reference table — a static grep-based check on the current state of both, not a diff. Catches a whole new undocumented type; can't see a missing *parameter* on an already-documented initializer (the actual shape of the historical `secondaryAction` gap this was motivated by) — documented as a known scoping limit, not silently overclaimed. CI-only; no source changes.

## [1.113.0]

- Add a lightweight CI check (`dependency-free-check`) that fails if `Package.swift` declares an external dependency (`.package(`) while README still uses the "dependency-free" framing — a static consistency check on both files' current state, not a diff against the PR's base branch. CI-only; no source changes.

## [1.112.0]

- Add a CI job (`test-tsan`) running the full test suite with Thread Sanitizer enabled, to catch a data race the Swift 6 compiler's static isolation checks can't see — relevant around a `nonisolated(unsafe)` property like `ScreenState`'s `currentTask` or `ScreenStateView`'s `state`. `continue-on-error`, like `test-xcode-beta`/`build-visionos` started out; ran clean locally before adding. CI-only; no source changes.

## [1.111.0]

- Update the "Styling" DocC article's "Theming" section to cover `ScreenStatesThemeTrait` (the UIKit trait-based path) alongside the existing SwiftUI `Environment`-based one, split into SwiftUI/UIKit/"Mixing both paradigms" subsections. Also fixes a now-stale claim this surfaced: both `Styling.md` and the main README's usage section still said "there's no UIKit equivalent," left over from before `ScreenStatesThemeTrait` shipped two entries ago. Docs-only; no source changes.

## [1.110.0]

- Add regression tests for the trait-based theme override added in the previous two entries: `containerViewPropagatesThemeToItsCurrentPlaceholder` covers the direct case through the real `ScreenStateContainerView` public API; `themeTraitDoesNotAutoBridgeIntoEmbeddedSwiftUIContent`/`themeEnvironmentDoesNotAutoBridgeIntoEmbeddedUIKitContent` cover both directions of the mixed SwiftUI/UIKit hierarchy gap, using a live `UIHostingController`/`UIViewRepresentable` round trip rather than asserting the behavior. Test-only; no source changes.

## [1.109.0]

- Document (in `ScreenStatesThemeTrait`'s doc comment) the explicit pattern for bridging `ScreenStatesTheme` across a mixed SwiftUI/UIKit hierarchy, now confirmed empirically rather than just asserted: a theme set via `traitOverrides` reaches every UIKit descendant, including a `UIHostingController`'s own view, but never crosses into that `UIHostingController`'s SwiftUI content's `Environment`; the same gap exists in reverse for a UIKit view embedded via `UIViewRepresentable` inside a themed SwiftUI environment. Since there's no automatic bridge for a custom trait/environment key pair, bridge explicitly at the embedding point — apply `.screenStatesTheme(_:)` to a hosted root view, or copy `context.environment.screenStatesTheme` into `traitOverrides` inside `updateUIView(_:context:)`. Docs-only; no source behavior changes.

## [1.108.0]

- Wire `ScreenStatesThemeTrait` into the three default UIKit placeholder views (`ScreenStateDefaultLoadingUIView`, `ScreenStateDefaultEmptyUIView`, `ScreenStateDefaultErrorUIView`): each now reads `traitCollection.screenStatesTheme` and, when a `tint` is set, paints its icon/ring with that solid color instead of its usual gradient — the same precedence the SwiftUI views already have, with Increase Contrast still overriding a custom tint. Live trait changes (e.g. a `traitOverrides` update elsewhere in the hierarchy) are picked up via `traitCollectionDidChange(_:)`. `theme.titleFont`/`theme.messageFont` are **not** applied on the UIKit side — there's no public `Font` → `UIFont` bridging API, so only `tint` carries over. Along the way, replaced `UIImage.withTintColor(_:renderingMode:)` for the tint case with the existing `gradientTintedImage(_:colors:startPoint:endPoint:)` helper (passing the same color twice): the regression tests added for this caught that `withTintColor`'s result doesn't reliably expose the tinted color through `cgImage` outside a real drawing pass, so the baked-bitmap approach the gradient case already used for a different reason turned out to be necessary here too.

## [1.107.0]

- Add `ScreenStatesThemeTrait`, bridging `ScreenStatesTheme` into UIKit's trait system: read via `UITraitCollection.screenStatesTheme`, set via `UITraitOverrides.screenStatesTheme` (e.g. `someView.traitOverrides.screenStatesTheme = theme`), inherited by descendant views the same way any other UIKit trait is. Not yet wired to any default UIKit placeholder view — that's a separate, upcoming change. Corrects an assumption from when this was originally planned: there's no public `UITraitBridgedEnvironmentKey`-style API (that name doesn't exist in UIKit) to bridge a *custom* trait like this one automatically to/from SwiftUI's `Environment` — a few built-in traits get that treatment privately, but a custom one doesn't. Set both separately on a screen that mixes paradigms.

## [1.106.0]

- Add a "Getting Started with UIKit" DocC article section + README paragraph documenting `pullToRefresh`. Docs-only; no source changes (the parameter itself shipped in the previous two entries).

## [1.105.0]

- Make the Kylo Ren Demo screen's content view a `UIScrollView` and wire up `pullToRefresh`, calling `refreshCollection(_:)` to keep the existing facts on screen while refetching — a runnable example of `ScreenStateContainerView`'s new `pullToRefresh` parameter. Also fixes a latent race in `useCachedData()`: it used `setData(_:)` (not generation-token-guarded) instead of `reset(to:)`, so a cancelled-but-still-in-flight `loadCollection(_:)` call could still land moments later and silently overwrite the cached data. Demo-only; no package source or API changes beyond what shipped in the previous two entries.

## [1.104.0]

- Thread `pullToRefresh` through `ScreenStateViewController`'s built-in-placeholders initializer, matching `ScreenStateContainerView`'s own parameter it passes straight through to.

## [1.103.0]

- Add a `pullToRefresh: (() async -> Void)?` parameter to `ScreenStateContainerView`'s built-in-placeholders initializer, wiring a `UIRefreshControl` to the `.data` content view when it's a `UIScrollView` (or subclass, e.g. `UITableView`/`UICollectionView`) — a no-op otherwise, since pull-to-refresh has nothing to attach to. The refresh control's spinning state stays in sync with the bound store's `isRefreshing` (via `bind(to:)`) regardless of what triggered a refresh — the pull gesture itself or something else calling `refresh(_:)` directly. iOS/visionOS only: `UIRefreshControl` is unavailable on tvOS, so `pullToRefresh` is accepted there too (for a uniform API) but never takes effect.

## [1.102.0]

- Fix `ScreenStateShimmerLoadingUIView`'s low-contrast fill color, which used `.tertiarySystemFill` — part of a tiered system-fill color family that's iOS/Mac Catalyst/visionOS-only and unavailable on tvOS, breaking the tvOS build entirely. Found while verifying an unrelated change actually compiles for tvOS: there's no tvOS CI job, so this had shipped unnoticed. Now uses `.systemGray.withAlphaComponent(0.3)`, matching the SwiftUI sibling's `Color.secondary.opacity(0.3)` pattern (same base color, just a different opacity for Increase Contrast) instead of two unrelated colors.

## [1.101.0]

- Add `isData`/`isError` boolean convenience properties to `ScreenState`, completing the `isEmpty`/`isLoading` family. Equivalent to `value != nil`/`error != nil`, but reads more directly at a call site that only cares about the case.

## [1.100.0]

- Audit `cancel()`'s idempotency: confirmed it's already safe to call repeatedly with nothing in flight and twice in a row mid-flight, since it just delegates to `Task.cancel()`, which is itself idempotent — no code change needed. Regression tests lock in the double-cancel-mid-flight case and the already-finished-operation case, complementing the existing nothing-ever-started coverage.

## [1.99.0]

- Audit `ScreenStateStore.setData(_:)`'s redundant-invalidation guard against a reference-type `Value` whose `==` is property-based rather than identity-based: confirmed it already follows `Value`'s own `==` correctly (Swift dispatches `==` the same way regardless of `Value` being a class or struct), so no code change was needed. Regression tests lock in both the skip and the invalidate path for a reference-type `Value`.

## [1.98.0]

- Add `CustomDebugStringConvertible` to `ScreenState`, giving `po state`/print output a concise one-line description (e.g. `.data(3 items)` for a `Collection` payload, `.data(42)` otherwise) instead of the verbose default enum dump.

## [1.97.0]

- Add `Hashable` conformance to `ScreenState` when `Value: Hashable`, mirroring the existing conditional `Equatable` conformance, so it can be used as a `Set`/`Dictionary` key. The `.error` case hashes the same `NSError` bridge `==` already compares against, keeping the two consistent.

## [1.96.0]

- Add a CI job running `swift package diagnose-api-breaking-changes` against the latest git tag, to catch an accidental breaking change before it merges. Verified locally against the newly-cut `v1.95.0` tag ("No breaking changes detected"). Unblocked by cutting that tag: the job was previously untestable since comparing against the last usable tag (`v1.4.0`) failed to even compile — that tag's `Package.swift` predates multiplatform support (iOS-only, no macOS 14+/`@Observable`).

## [1.95.0]

- Tune the SwiftUI default placeholders for visionOS: `.standard`-style `ScreenStateDefaultEmptyView`/`LoadingView`/`ErrorView` now get visionOS's native floating-glass depth material (`.glassBackgroundEffect()`) instead of inheriting the flat iOS layout as-is. `.compact` style is unaffected (it's meant to nest inside a caller-supplied card). No UIKit-side equivalent: visionOS UIKit has no public per-view glass-material API, and a UIKit window there already gets the system's glass background automatically. Verified against a real local visionOS Simulator build/test run (the visionOS platform SDK wasn't previously installed on this machine) in addition to CI's existing `build-visionos` job; not covered by a pixel-snapshot regression test, since `.glassBackgroundEffect()` was confirmed not to rasterize into an `ImageRenderer` snapshot (same class of limitation as `hoverEffect`, which also has no snapshot test).

## [1.94.0]

- Add a README FAQ section answering the most likely setup questions: minimum platform versions, SwiftUI vs. UIKit choice, and when the opt-in Analytics module is worth reaching for. Docs-only; no source changes.

## [1.93.0]

- Add a CONTRIBUTING.md section on adding a new default-placeholder style variant, distinguishing a new `ScreenStatePlaceholderStyle` case (a layout tweak shared by every default placeholder) from a standalone opt-in alternative view like `ScreenStateShimmerLoadingView` (a full drop-in replacement for one placeholder slot). Docs-only; no source changes.

## [1.92.0]

- Add an XCUITest covering the Kylo Ren screen's `secondaryAction` ("Use Cached Data") button end-to-end in the Demo app: taps it after the deterministic first-call error, then asserts `CharacterFact.kyloRenSamples` content appears. `KyloRenViewController` gains the `secondaryAction`/`useCachedData()` wiring this test needed, since the screen didn't previously use the API it was meant to exercise.

## [1.91.0]

- Fix `ScreenStateView`, `View.screenState(_:onRetry:content:)`, `ScreenStateContainerView`, and `ScreenStateViewController`'s built-in-placeholders initializers to accept and pass through `secondaryAction`, matching `onRetry` — found while wiring up a Demo app screen to exercise it: `secondaryAction` was added to `ScreenStateDefaultErrorView`/`UIView` directly in Week 13, but none of these four convenience APIs were updated to pass it through, leaving the fully-customized initializer as the only way to use it together with the default placeholders. Additive and non-breaking (`secondaryAction` defaults to `nil`).

## [1.90.0]

- Add `FinnServiceError` to the Demo app, conforming to `ScreenStateDisplayableError` — a runnable example of the Error Presentation article's recipe, giving the default Error placeholder a custom `displayMessage` instead of the generic `DemoError`'s. Demo-only; no package source or API changes.

## [1.89.0]

- Add a third Demo app screen ("Finn," SwiftUI) exercising `loadNextPage(_:)`/`isLoadingNextPage` end-to-end, auto-paginating through a simulated multi-page backend. Demo-only; no package source or API changes.

## [1.88.0]

- Audit every public type for an explicit `Sendable` annotation: everything was already implicitly `Sendable` (global-actor isolation for `ScreenStateStore`/`ScreenAnalyticsService`, automatic struct synthesis for `ScreenStatePreviewError`), so this adds explicit conformances to document the guarantee and guard against a future silent regression, rather than fixing an actual gap. A compile-time regression test locks in all three.

## [1.87.0]

- Add a CI job enforcing a minimum code-coverage floor (90%, committed in `.github/coverage-floor.json`) — a failing gate, unlike the existing informational coverage badge.

## [1.86.0]

- Automate `docs/` regeneration into CI: the `docs` job now commits the regenerated static site back on every push to `main` (skipping when unchanged), replacing the previously-manual `Scripts/generate-docs.sh` step.

## [1.85.0]

- Add a CI job building the package for visionOS (`continue-on-error` initially), since GitHub's hosted runners carry the visionOS SDK even though local dev doesn't — the only place visionOS-specific code gets compiled today.

## [1.84.0]

- Add a CI job that fails if `Localizable.xcstrings` has a string present in one configured language but missing a translation in any other, to catch a new string that only got an English entry before merge.

## [1.83.0]

- Add a DocC "Localization" article documenting how to add a language to `Localizable.xcstrings` and override individual default strings per-app.

## [1.82.0]

- Audit the default placeholders' Dynamic Type + RTL combination at the largest accessibility size: no clipping or mirroring issue found. Add regression tests locking in that combination alongside the existing Dynamic-Type-only and RTL-only coverage.

## [1.81.0]

- Add RTL snapshot tests for the default Empty/Error placeholders' compact-height layout, verifying the icon/text order mirrors under a right-to-left layout direction.

## [1.80.0]

- Add Spanish and French localizations to `Localizable.xcstrings` (previously English + Russian only).

## [1.79.0]

- Add a DocC "Pagination" article documenting `loadNextPage(_:)`, `isLoadingNextPage`, and `loadNextPageError`, with a List-plus-"Load More" example.

## [1.78.0]

- Add `ScreenAnalyticsEvent.screenNextPageLoaded(screen:)`/`.screenNextPageFailed(screen:errorDescription:)` and `ScreenAnalyticsService.trackNextPageLoaded(_:)`/`.trackNextPageFailed(_:errorDescription:)`, mirroring the existing retry/load-duration events for `loadNextPage(_:)`.

## [1.77.0]

- Guard `loadNextPage(_:)` against the same overlapping/stale-result race already guarded for `load`/`refresh`/`loadWithRetry`/`loadCollection`/`refreshCollection`: a stale page fetch resolving after a newer call has already started is now silently dropped instead of applied.

## [1.76.0]

- Add `ScreenStateStore.loadNextPageError`, mirroring `refreshError`: `loadNextPage(_:)` now leaves `state` untouched on failure (instead of replacing it with `.error`, discarding the pages already loaded) and reports the failure through this property instead.

## [1.75.0]

- Add `ScreenStateStore.loadNextPage(_:)` for `Value: RangeReplaceableCollection`, appending a new page to the existing `.data` collection instead of replacing `state`, plus a new `isLoadingNextPage` flag.

## [1.74.0]

- Enable GitHub Discussions, with a Q&A discussion template (`.github/DISCUSSION_TEMPLATE/q-a.yml`) and a link from README/CONTRIBUTING, as a lighter-weight alternative to opening an issue.

## [1.73.0]

- Add a conditional `Equatable` conformance to `ScreenStateView` (comparing by `state` alone) when `Value: Equatable`, enabling SwiftUI's `.equatable()` fast path to skip re-rendering it — including re-invoking `content` for `.data` — whenever `state` is unchanged. Mirrors `ScreenStateStore.setData(_:)`'s own `Value: Equatable` guard.

## [1.72.0]

- Add a DocC "Performance" article documenting the binary-size budget, the `Task` lifecycle guarantee, and the re-render characteristics of the default placeholders.

## [1.71.0]

- Audit the default placeholder views for unnecessary SwiftUI body re-evaluations on unrelated `ScreenStateStore` property changes: confirmed `isRefreshing`/`refreshError` can only ever be active while `state` is `.data`, so none of the three default placeholders can ever be mid-refresh. Documented on `isRefreshing`, with regression tests covering `refresh(_:)`/`refreshCollection(_:)`'s fallback-to-load from every placeholder state.

## [1.70.0]

- Add regression tests locking in that `ScreenState.map(_:)`/`flatMap(_:)` call `transform` exactly once, deterministically rather than via a wall-clock benchmark, guarding against a future O(n²) regression under a large collection payload.

## [1.69.0]

- Audit `ScreenStateStore`'s `Task` lifecycle for an avoidable retain cycle: confirmed `currentTask`'s closures already capture `[weak self]` consistently, with no actionable change needed. Add a regression test locking in that there's no leftover retention once an operation finishes and the store's last external reference is dropped.

## [1.68.0]

- Add a CI job that builds `swift build -c release` and fails if the compiled `.o` size total exceeds a budget committed in `.github/binary-size-budget.json`, to keep the "dependency-free, lightweight" promise measurable rather than assumed.

## [1.67.0]

- Add a DocC "Error Presentation" article documenting the offline-aware variant, the secondary action slot, and `ScreenStateDisplayableError`.

## [1.66.0]

- Add snapshot tests covering the offline/timeout (connectivity) variant of `ScreenStateDefaultErrorView`/`ErrorUIView` at the largest accessibility Dynamic Type size, alongside the existing standard-size coverage.

## [1.65.0]

- Add `ScreenStateDisplayableError`: a protocol letting your own error types supply a `displayMessage` distinct from `localizedDescription`. Add `ScreenState.displayMessage(for:)`, which uses it when the wrapped error conforms and falls back to `localizedDescription` otherwise. `ScreenStateDefaultErrorView`/`ErrorUIView` and `accessibilityAnnouncement` now show this instead of `error.localizedDescription` directly.

## [1.64.0]

- Add an optional `secondaryAction: (title: String, action: () -> Void)?` to `ScreenStateDefaultErrorView` and `ScreenStateDefaultErrorUIView`: a second button (e.g. "Go Back") alongside Retry. Hidden by default, so existing call sites are unaffected.

## [1.63.0]

- Add `ScreenState.isConnectivityError(_:)`: `true` for a `URLError`
  indicating no connectivity (`.notConnectedToInternet`,
  `.networkConnectionLost`) or a timed-out request (`.timedOut`).
  When the wrapped error qualifies, the default Error placeholders
  swap their icon for a Wi-Fi-specific one and (SwiftUI only — UIKit's
  Error placeholder has no separate title slot) their title for
  "Connection Issue" (localized English + Russian) instead of
  "Something Went Wrong". Every other error, including other
  `URLError` codes, keeps the generic treatment.
  `ScreenState.accessibilityAnnouncement` reflects the same
  distinction. Additive API; no source changes needed at existing
  call sites.

## [1.62.0]

- Add a "SwiftUI & UIKit Equivalents" DocC article matching every
  SwiftUI type to its UIKit counterpart in one table, including the
  handful with no equivalent (and why). Linked from the module's
  Topics page, both Getting Started articles, and README's
  Documentation section. No source or API changes.

## [1.61.0]

- Add `ScreenStateContainerViewDelegate`, reporting a bound store's
  `isRefreshing`/`refreshError` changes — the UIKit counterpart to a
  SwiftUI view reading them directly in its `body`. Set
  `ScreenStateContainerView.delegate`, or, for `ScreenStateViewController`
  subclasses, just override the new `open` `isRefreshingDidChange(_:)`/
  `refreshErrorDidChange(_:)` hooks (it already conforms to the
  delegate for you). Additive API; no source changes needed at
  existing call sites.

## [1.60.0]

- Fix `ScreenStateContainerView.bind(to:)`: calling it a second time
  with a different store left the previous store's observation
  subscription alive, so a later change on the *old* store could
  overwrite `state` with stale data even after rebinding — e.g.
  reusing a container across cells. Rebinding now immediately
  reflects the new store and stops reacting to the previous one. No
  API changes.

## [1.59.0]

- Add a regression test locking in that `observeStateChanges(of:screen:)`
  already tracks `loadCollection(_:)`/`refreshCollection(_:)` transitions
  the same way as `load(_:)`/`refresh(_:)`. No source or API changes —
  it watches `state` generically, not which method changed it.

## [1.58.0]

- Add `ScreenAnalyticsEvent.screenRetryTapped(screen:)` and
  `ScreenAnalyticsService.trackRetryTapped(_:)`, so analytics can
  distinguish a user tapping Retry from a screen's initial open —
  call it from the same `onRetry` closure passed to the Error
  placeholder. Additive API; no source changes needed at existing
  call sites.

## [1.57.0]

- Add a regression test locking in that `refresh(_:)`'s success path
  clears a stale `refreshError` left by a previous failed `refresh(_:)`
  call. No source or API changes — `refresh(_:)` already cleared
  `refreshError` unconditionally at the start of every call.

## [1.56.0]

- Add `.github/RELEASING.md` documenting the tag/publish process —
  matches the existing tag history's style (annotated `vX.Y.Z` tags
  with a `Highlights:` summary), and clarifies that a `CHANGELOG.md`
  version bump doesn't itself cut a release. Linked from
  `CONTRIBUTING.md`. No source or API changes.

## [1.55.0]

- Add a "Used By" section to README inviting adopters to add
  themselves via PR. No source or API changes.

## [1.54.0]

- Add `SECURITY.md` with a responsible-disclosure contact (GitHub
  private vulnerability reporting, with an email fallback), linked
  from `CONTRIBUTING.md`. No source or API changes.

## [1.53.0]

- Add `CODE_OF_CONDUCT.md` (Contributor Covenant v2.1), linked from
  `CONTRIBUTING.md`. No source or API changes.

## [1.52.0]

- Add `ScreenStatesDemoUITests`, an XCUITest driving the Demo app's
  Rey tab through its real auto-cycle, asserting all four `ScreenState`
  cases occur — an integration-level check the package's own unit
  suite can't give, since it never assembles `ScreenStateStore` and
  the default placeholders into a real screen inside a real app.
  `ScreenStatesDemoApp` gained a `-UITesting` launch-argument check
  that disables its own hands-off auto-tab-switching, so the test
  isn't carried away from the tab it's watching. Demo-only; no
  package source or API changes. See `Demo/ScreenStatesDemo/README.md`.

## [1.51.0]

- Add tests locking in `ScreenState.map`/`flatMap`'s functor/monad
  composition laws (identity, associativity) across all four cases,
  so a future change can't quietly break their semantics. No source
  or API changes — `map`/`flatMap` already satisfied these laws.

## [1.50.0]

- `ScreenStateStore.setData(_:)` now skips reassigning `state` when
  `Value: Equatable` and the new value equals the current `.data`
  payload, avoiding a redundant `@Observable` invalidation (and the
  unnecessary re-render that comes with it). Additive, conditional
  overload — existing `setData(_:)` call sites where `Value` isn't
  `Equatable` are unaffected.

## [1.49.0]

- Add a `.swift-format` config and a blocking CI lint step
  (`swift format lint`, bundled with the Swift 6 toolchain — no new
  dependency) to keep style consistent across contributions. Reformat
  the existing source/tests to match (trailing commas, line-break
  placement, spacing — no semantic changes). See `CONTRIBUTING.md`. No
  API changes.

## [1.48.0]

- Add a CI job matrix testing against the last two GA Xcode versions
  installed on the runner, alongside the existing default-Xcode `test`
  job — a real, blocking check, unlike the `continue-on-error` Xcode
  beta canary. Catches a regression that only shows up on an older
  still-supported Xcode before a new major Xcode ships. See
  `CONTRIBUTING.md`. No source or API changes.

## [1.47.0]

- Add a "Styling" DocC article covering the `.compact` placeholder
  style, the shimmer and redacted alternative Loading placeholders,
  and `ScreenStatesTheme` in one place. Linked from the module's
  Topics page and README's Documentation section. No source or API
  changes.

## [1.46.0]

- Add `ScreenStateRedactedLoadingView`, an opt-in Loading placeholder
  that renders your real content view through SwiftUI's
  `.redacted(reason: .placeholder)` instead of a generic spinner or
  skeleton — so the placeholder mirrors the exact shape of the content
  it's standing in for. No UIKit equivalent: `redacted(reason:)` is a
  SwiftUI-only modifier. Additive, opt-in API.

## [1.45.0]

- Add `ScreenStatesTheme` and `View.screenStatesTheme(_:)`, an
  environment-based configuration point for the default SwiftUI
  placeholders (including `ScreenStateShimmerLoadingView`): `tint`
  replaces the built-in gradient with a solid color, and
  `titleFont`/`messageFont` replace the title and message/description
  text's font, so an app can theme every default placeholder at once
  instead of passing a custom view at every call site. Increase
  Contrast still wins over `tint`. No UIKit equivalent — UIKit has no
  inherited environment, so the UIKit default placeholders keep taking
  configuration directly through their initializers. Additive API; no
  source changes needed at existing call sites.

## [1.44.0]

- Add `ScreenStateShimmerLoadingView`/`ScreenStateShimmerLoadingUIView`,
  an opt-in alternative Loading placeholder: a pulsing skeleton of a
  circular avatar plus two text-line placeholders, instead of the
  default spinner. Respects Reduce Motion (the pulse stops instead of
  animating) and Increase Contrast (a more visible gray fill), the same
  way the default placeholders do.
  `ScreenStateDefaultLoadingView`/`ScreenStateDefaultLoadingUIView`
  remain the default shown by every default-wired container; this is
  additive, opt-in API only.

## [1.43.0]

- Add `ScreenStatePlaceholderStyle` (`.standard`/`.compact`) and a
  `style:` parameter to every default placeholder (SwiftUI and UIKit).
  `.compact` sizes the icon and text down and — for the Loading
  spinner — stops forcing itself to fill all available space, so the
  same placeholder fits inside a card or section instead of taking over
  the whole screen. `.compact` always keeps a vertical icon-above-text
  layout regardless of device orientation. Additive API: every existing
  initializer keeps its old default (`style: .standard`), so no source
  changes needed.

## [1.42.0]

- Add a `continue-on-error` CI job that runs the test suite against the
  newest Xcode already on the runner image — the beta, once one ships
  ahead of the next GA release — as an early warning for upcoming
  toolchain breakage. Never blocks a PR; see `CONTRIBUTING.md`. No source
  or API changes.

## [1.41.0]

- Tune the default Empty/Error placeholders for a compact-height
  (landscape iPhone) layout: the icon now lays out beside the
  title/message/Retry column instead of above it, so large Dynamic Type
  sizes no longer risk clipping content that used to assume a
  portrait-sized column. UIKit's `UIStackView` switches `axis` between
  `.vertical` and `.horizontal` based on `traitCollection.verticalSizeClass`
  (including live updates via `traitCollectionDidChange(_:)`); SwiftUI
  builds an analogous horizontal layout directly, since
  `ContentUnavailableView` has no configuration point for this, driven by
  the `verticalSizeClass` environment value (iOS/iPadOS/Mac Catalyst
  only). No API changes.

## [1.40.0]

- Tune the default placeholders for Mac Catalyst: the icon and loading
  spinner are sized down a bit (48pt/36pt instead of 56pt/44pt), since a
  Mac window is driven by a precise pointer rather than a touch target
  that needs to stay comfortably tappable, and the SwiftUI Retry button
  now shows a deliberate `.hoverEffect(.highlight)` instead of leaving
  it to whatever `.automatic` resolves to (UIKit's `UIButton` already
  gets pointer hover for free). No API changes.

## [1.39.0]

- Add an "Accessibility" DocC article rounding up VoiceOver, Reduce
  Motion, Increase Contrast, Dynamic Type, and the default placeholders'
  stable identifiers in one place. Linked from the module's Topics page
  and README's Documentation section. No source or API changes.

## [1.38.0]

- Add `ScreenState.accessibilityAnnouncement`, exposing the same text the
  default placeholders announce to VoiceOver per case — `nil` for
  `.data`, the default "Nothing Here" title for `.empty`, `"Loading"`
  for `.loading`, and the error's localized description (prefixed with
  "Something Went Wrong") for `.error` — so a fully custom placeholder
  can announce transitions with the same wording instead of inventing
  its own. The default Error placeholders (SwiftUI and UIKit) now
  compute their own announcement through this property instead of
  duplicating the format string.

## [1.37.0]

- Add Dynamic Type snapshot tests at the largest accessibility text size
  for all six default placeholders. Along the way,
  `ScreenStateDefaultEmptyUIView`/`ErrorUIView` now compute their label's
  font via the explicit `UIFont.preferredFont(forTextStyle:compatibleWith:)`
  overload instead of the no-argument one, so it's driven by the view's
  own trait collection rather than only the ambient app-wide setting —
  the no-argument overload doesn't vary with a view-specific trait
  collection, which is what made this untestable in isolation to begin
  with. No public API changes.

## [1.36.0]

- The three default placeholders' gradient icons/ring now respect
  Increase Contrast: `ScreenStateDefaultEmptyView`/`ErrorView`/`LoadingView`
  read SwiftUI's `colorSchemeContrast` environment value, and
  `ScreenStateDefaultEmptyUIView`/`ErrorUIView`/`LoadingUIView` read
  `UIAccessibility.isDarkerSystemColorsEnabled` (and observe it live, so
  an already-visible placeholder responds immediately if the setting
  changes while on screen) — they fall back to a solid `.label`/`.primary`
  tint instead of a gradient. No API changes.

## [1.35.0]

- The default Loading placeholder now respects Reduce Motion:
  `ScreenStateDefaultLoadingView` reads SwiftUI's `accessibilityReduceMotion`
  environment value, and `ScreenStateDefaultLoadingUIView` reads
  `UIAccessibility.isReduceMotionEnabled` (and observes it live, so an
  already-visible spinner responds immediately if the setting changes
  while on screen) — the ring stays static instead of spinning. No API
  changes.

## [1.34.0]

- Add a "Concurrency & Cancellation" DocC article consolidating
  `ScreenStateStore`'s overlapping-call, `cancel()`, deinit, and
  `reset(to:)` guarantees in one place. Linked from the module's Topics
  page and README's Documentation section. No source or API changes.

## [1.33.0]

- Add `ScreenStateStore.reset(to:)`, to snap a store back to `.loading`
  (or any given state) outside of a `load`/`refresh` call — useful for a
  full sign-out/reset flow. Cancels whatever operation is currently in
  flight (as `cancel()` does) and clears `isRefreshing`/`refreshError`,
  so nothing stale can land and overwrite `state` after the reset.

## [1.32.0]

- `ScreenStateStore` now cancels its own in-flight task from `deinit`,
  mirroring `cancel()`, as a last-resort safety net in case one is ever
  still tracked by the time the store is deallocated. In practice
  `load`/`refresh`/etc. already await their own task to completion
  before returning, so this normally has nothing left to do by the time
  `deinit` runs — it guards against that assumption changing later, for
  free. No API changes.

## [1.31.0]

- Add `ScreenStateStore.cancel()`, to explicitly stop whatever `load`/
  `loadCollection`/`refresh`/`refreshCollection`/`loadWithRetry` call is
  currently in flight — useful from `onDisappear`, or right before
  firing off a newer query. `state` (and `isRefreshing`/`refreshError`)
  are left exactly as they were; cancelling never surfaces a
  `CancellationError` through `state`. As part of this, `operation` is
  now run in a `ScreenStateStore`-owned `Task` that `cancel()` can
  target, rather than directly in the caller's own task. Also: a
  behavior change for `loadWithRetry(_:)` — cancelling it while it's
  waiting between retries now leaves `state` untouched instead of
  settling into `.error` with a `CancellationError`, matching every
  other call's cancellation behavior.

## [1.30.0]

- Fix a race in `ScreenStateStore`: if `load(_:)`/`loadCollection(_:)`/
  `refresh(_:)`/`refreshCollection(_:)`/`loadWithRetry(_:)` overlap — a
  second call starting before an earlier one has finished — a slow, now-
  stale response landing late could previously overwrite state a newer
  call already produced. Each call now tracks a generation token and
  drops its own result if a newer call has since started, instead of
  applying it. `refresh(_:)`/`refreshCollection(_:)`'s `isRefreshing`
  also now stays `true` until the newest in-flight refresh finishes,
  rather than being cleared by whichever overlapping refresh happens to
  resolve first. No API changes — purely a correctness fix.

## [1.29.0]

- Add `.spi.yml`, telling the [Swift Package Index](https://swiftpackageindex.com/MarinaZvyagina/ScreenStates)
  to build the `ScreenStates` target's documentation, and add Swift-versions
  and platform-compatibility SPI badges plus an "also listed on the Swift
  Package Index" link to README. Submitting the repository URL at
  [swiftpackageindex.com/add-a-package](https://swiftpackageindex.com/add-a-package)
  is a one-time manual step outside this repo — the badges above will read
  as "not yet indexed" until that's done. No source changes.

## [1.28.0]

- Add a "Recipes" DocC article covering three common multi-screen
  patterns built on `ScreenStateStore`: list + detail (a pushed detail
  screen with its own store, using `.task(id:)` so it's reusable where
  the same instance's ID can change instead of being recreated), one
  store per tab (relying on `TabView`'s view-identity preservation to
  avoid reloading on every switch), and master-detail with
  `NavigationSplitView` (reusing the same detail screen from list +
  detail, since its `.task(id:)` handles a changing selection on the
  same instance). Linked from the module's Topics page and README's
  Documentation section. No source or API changes.

## [1.27.0]

- Add `CONTRIBUTING.md` (build/test commands, commit conventions, what a
  feature-level PR needs to update) plus GitHub issue templates (bug
  report, feature request) and a pull request template, so a contributor
  gets the same checklist a maintainer already follows. No source
  changes.

## [1.26.0]

- Add `loadWithRetry(maxAttempts:backoff:_:)` to `ScreenStateStore`, for
  operations worth retrying automatically before giving up — a flaky
  network call, for example. Like `load(_:)`, but retries a failing
  `operation` up to `maxAttempts` times, keeping `state` at `.loading`
  across every attempt; only the final failure switches it to `.error`.
  `backoff` is called with the attempt number that just failed (`1`, `2`,
  …) and returns how long to wait before the next try, defaulting to
  doubling from one second. If the wait itself is cancelled, `state`
  becomes `.error` with the cancellation error instead of retrying
  further. Purely additive alongside `load(_:)`.

## [1.25.0]

- Add `ScreenAnalyticsEvent.screenLoadDuration(screen:outcome:milliseconds:)`
  and have `ScreenAnalyticsService.observeStateChanges(of:screen:)` send one
  automatically every time a store's `.loading` span ends — `outcome` is the
  resulting state's `analyticsKind` (`"data"`, `"empty"`, or `"error"`) and
  `duration_ms` the elapsed time, measured with `ContinuousClock` so it's
  unaffected by wall-clock adjustments. If a store is already `.loading`
  when `observeStateChanges(of:screen:)` is called (the common case, since
  `ScreenStateStore()` defaults to `.loading`), the clock starts then rather
  than waiting for a transition *into* `.loading` that will never come.
  Purely additive — existing `screen_state_changed` events are unchanged,
  this is a new event alongside them.

## [1.24.0]

- Add a `docs` job to `.github/workflows/tests.yml` that runs `xcodebuild
  docbuild` with `OTHER_DOCC_FLAGS="--warnings-as-errors"`, so a broken doc
  comment or symbol link fails CI instead of only showing up as a build
  warning the next time someone happens to run `Scripts/generate-docs.sh`
  locally. Turning this on surfaced three existing gaps — `store`/
  `contentProvider` on `ScreenStateViewController.init(store:onRetry:content:)`,
  `contentProvider` on `ScreenStateContainerView.init(onRetry:content:)`,
  and `state`/`content` on `ScreenStateView.init(_:onRetry:content:)` were
  undocumented once any other parameter on the same initializer was (DocC
  only enforces completeness once you've started) — now fixed. No API or
  behavior changes.

## [1.23.0]

- Fix the UIKit Empty/Error placeholders' icon rendering, which could clip
  the icon against its 56x56 box or, for the Error placeholder specifically,
  render no icon at all. The icon was previously painted by masking a
  `CAGradientLayer` with a `UIImageView` that was never added to the view
  hierarchy, so it only got a real `frame` once `layoutSubviews()` happened
  to run — a mask view with no frame yet renders nothing, and a fresh
  `ScreenStateDefaultErrorUIView` (recreated on every `.error` transition,
  unlike the reused Empty/Loading placeholders) could be composited for the
  first time before that ever happened, losing a Core Animation first-commit
  race and staying permanently blank. Both placeholders now bake the
  gradient directly into a `UIImage` up front (`sourceIn`-blended over the
  SF Symbol) and display it with a plain `UIImageView`, removing the masking
  race entirely. No API changes — `iconGradient`/`iconMask` (both internal)
  are replaced by a single internal `iconView: UIImageView`, and the
  UIKit gradient-stop regression tests now check the baked image's pixels
  instead, the same way the SwiftUI tests already did.

## [1.22.0]

- Add code coverage reporting to CI: `tests.yml` now runs with
  `-enableCodeCoverage YES` and, on pushes to `main`, updates a
  self-hosted shields.io "endpoint" badge (`.github/badges/coverage.json`,
  no external coverage service or secret needed) with the `ScreenStates`
  target's line coverage percentage, committing with `[skip ci]` to avoid
  re-triggering itself. New Coverage badge in the README. The library
  itself is unchanged.

## [1.21.0]

- Tune the default SwiftUI placeholders' sizing for watchOS's compact
  screens: the Empty/Error icon shrinks from 56pt to 28pt, and the
  Loading spinner from 44pt (4pt stroke) to 24pt (3pt stroke) — an
  iPhone-sized icon would otherwise dominate a watch display. iOS/macOS/
  tvOS/visionOS sizing is unchanged. No new public API.

## [1.20.0]

- Tune the default placeholders for tvOS's focus engine. Swapping content
  programmatically (as `ScreenStateContainerView` does on every state
  change) doesn't automatically nudge the focus engine, so the Siri
  Remote could appear stuck on a view that was just removed —
  `ScreenStateContainerView` now calls `setNeedsFocusUpdate()`/
  `updateFocusIfNeeded()` after swapping, and it, `ScreenStateViewController`,
  and the default Error placeholder (SwiftUI and UIKit) all declare a
  `preferredFocusEnvironments`/`prefersDefaultFocus` chain that sends
  focus straight to the Retry button when it's showing. No new public
  API — these are tvOS-only overrides of existing UIKit/SwiftUI focus
  hooks, guarded with `#if os(tvOS)`. The tvOS SDK isn't installed on
  this machine (see `CLAUDE.md`), so this change is based on careful API
  review rather than a real tvOS build — worth a first real run on tvOS
  hardware/simulator when the SDK is available.

## [1.19.0]

- Broaden `Package.swift`'s `platforms` from iOS-only to iOS 17+, macOS
  14+, tvOS 17+, watchOS 10+, and visionOS 1+ (matching the Observation
  framework's own minimums). `ScreenState`, `ScreenStateStore`, the
  SwiftUI views, and the Analytics module now work on all five;
  `ScreenStateContainerView`/`ScreenStateViewController` stay iOS/tvOS/
  visionOS-only, since their existing `#if canImport(UIKit) && !os(watchOS)`
  guard already correctly excludes both watchOS and macOS. The library
  sources needed no other changes — but this surfaced two test files
  (`PlaceholderVisualTests.swift`, `ScreenStateViewControllerTests.swift`)
  with an unconditional `import UIKit` (and, for the former, SwiftUI
  helpers using `UIImage`/`ImageRenderer.uiImage`, unavailable on macOS),
  now fixed with the same guard. `swift build`/`swift test` work directly
  on macOS as of this change; tvOS/watchOS/visionOS SDKs aren't installed
  on this machine, so those three weren't independently compiled — a good
  candidate for CI to verify going forward.

## [1.18.0]

- Add `ScreenState.map(_:)` and `flatMap(_:)` to transform a `.data`
  payload without manually switching over every other case first — the
  same idea as `Optional.map`/`Optional.flatMap`. Every other case
  (`.empty`, `.loading`, `.error`) passes through untouched; `flatMap(_:)`
  lets the transform itself produce a different case, e.g. `.empty` after
  filtering a collection down to nothing.

## [1.17.0]

- Add `ScreenStateViewController<Value>`, a `UIViewController` base class
  that owns a `ScreenStateContainerView` pinned to the view's edges and
  bound to a `ScreenStateStore`, wrapping the `viewDidLoad()` boilerplate
  every UIKit screen using ScreenStates otherwise repeats. Mirrors
  `ScreenStateContainerView`'s own two initializers (default placeholders,
  or fully customized).

## [1.16.0]

- Add `View.screenState(_:onRetry:content:)`, a view-modifier alternative
  to constructing `ScreenStateView` directly, plus a matching overload for
  the fully-customized empty/loading/error initializer. Pure sugar — both
  just build a `ScreenStateView` under the hood.

## [1.15.0]

- Add `ScreenStateStore` factories for SwiftUI Previews: `preview(_:)`
  pins a store to any `ScreenState`, and `previewLoading`, `previewEmpty`,
  `previewData(_:)`, `previewError(_:)` cover the four cases by name.
  `previewError(_:)` uses a new `ScreenStatePreviewError` so a preview
  doesn't need a placeholder `Error` type of its own.

## [1.14.0]

- Add `PrintScreenAnalyticsTracker` (logs every event to the console) and
  `NoOpScreenAnalyticsTracker` (silently discards every event) as
  ready-made `ScreenAnalyticsTracker`s for quick debugging, tests, and
  Previews, so you don't have to hand-roll a console logger yourself. Also
  add `AnalyticsValue: CustomStringConvertible` for readable console
  output.

## [1.13.0]

- Add regression tests protecting all six default placeholders' gradient
  treatment: the SwiftUI ones render to a `UIImage` via `ImageRenderer`
  and assert at least one pixel is clearly colorful (avoiding the
  cross-Xcode-version flakiness of exact pixel-for-pixel snapshot
  comparison); the UIKit ones check the underlying `CAGradientLayer`
  stops directly, since this package's test target has no live
  window/scene to render a `UIView` hierarchy into. Two UIKit internals
  (`GradientUIView` and the placeholders' `iconGradient`/`gradientRing`
  properties) moved from `private` to internal so `@testable import`
  tests can reach them — no public API changes.

## [1.12.0]

- Localize the default placeholders' text (English + Russian) via a String
  Catalog (`Resources/Localizable.xcstrings`), resolved from the package's
  own `Bundle.module` so a custom `title` an app passes in is never run
  back through localization. The resolved strings are exposed as public
  `String` statics (`screenStatesLoading`, `screenStatesNothingHere`,
  `screenStatesSomethingWentWrong`, `screenStatesRetry`) since they're used
  as default argument values in the placeholders' public initializers.

## [1.11.0]

- Announce every state transition to VoiceOver from the default Empty,
  Loading, and Error placeholders — an `AccessibilityNotification.Announcement`
  in SwiftUI, `UIAccessibility.post(notification: .announcement, ...)` in
  UIKit — so a screen reader user learns the screen went from Loading to
  Data/Empty/Error without having to explore the screen first. No API
  changes.

## [1.10.0]

- Give the default Error placeholder (`ScreenStateDefaultErrorView` in
  SwiftUI, `ScreenStateDefaultErrorUIView` in UIKit) a bigger triangle icon
  rendered with a warm red/orange gradient, replacing the plain gray
  system-image tint (SwiftUI) and the icon-less layout (UIKit) — matching
  the gradient treatment the Empty and Loading placeholders already have.
  No API changes.

## [1.9.0]

- Give the default Loading placeholder (`ScreenStateDefaultLoadingView` in
  SwiftUI, `ScreenStateDefaultLoadingUIView` in UIKit) the same vibrant
  gradient treatment as the Empty placeholder: a spinning ring stroked with
  a pink/orange/yellow angular gradient, replacing the plain gray
  `ProgressView`/`UIActivityIndicatorView`. No API changes — both still
  have a parameterless `init()`.

## [1.8.0]

- Give the default Empty placeholder (`ScreenStateDefaultEmptyView` in
  SwiftUI, `ScreenStateDefaultEmptyUIView` in UIKit) a bigger icon rendered
  with a vibrant pink/orange/yellow gradient, replacing the plain gray
  system-image tint (SwiftUI) and the icon-less text-only layout (UIKit).
  Both still accept the same `title`/`systemImage` parameters as before.

## [1.7.0]

- Add a GitHub Actions workflow (`.github/workflows/tests.yml`) that runs
  `xcodebuild test` against an iOS Simulator on every push to `main` and
  every pull request, plus a Tests badge in the README. The library itself
  is unchanged.

## [1.6.0]

- Add an analytics layer: `ScreenAnalyticsTracker`, a protocol you implement
  once per analytics backend (Firebase, Mixpanel, Amplitude, your own
  endpoint, ...) to convert a backend-agnostic `ScreenAnalyticsEvent` (name +
  `[String: AnalyticsValue]` parameters) into that SDK's own format;
  `ScreenAnalyticsService`, which fans events out to every registered
  tracker via `track(_:)`, sends a `screen_opened` event via
  `trackScreenOpened(_:source:)`, and can automatically send a
  `screen_state_changed` event for every subsequent `ScreenState` transition
  on a store via `observeStateChanges(of:screen:)` (using the same
  `withObservationTracking` mechanism as `ScreenStateContainerView`). Also
  adds `ScreenState.analyticsKind` and `ScreenOpenSource.analyticsKind`
  helpers. ScreenStates ships no concrete tracker implementations, so the
  library stays dependency-free.

## [1.5.0]

- Add `refresh(_:)` and `refreshCollection(_:)` to `ScreenStateStore`, for
  the pull-to-refresh case: unlike `load(_:)`/`loadCollection(_:)`, they
  keep whatever is currently in `state` on screen while the operation runs
  (`isRefreshing` reports the in-flight status) and leave it there on
  failure instead of switching to `.error`, reporting the failure via the
  new `refreshError` property instead. Both fall back to
  `load(_:)`/`loadCollection(_:)` when there's no data yet to preserve. No
  changes to `ScreenState` itself — purely additive on the store.

## [1.4.0]

- Rework the demo app's content: the SwiftUI screen now shows Rey Skywalker
  facts, the UIKit screen shows Kylo Ren facts (each with a lightsaber-color
  accent), replacing the generic Articles/Tasks placeholders. No character
  artwork is used — SF Symbols and text only. The library itself is
  unchanged.

## [1.3.0]

- Add `ScreenOpenSource<Screen>`, an independent type modeling how a screen
  came to be visible (`.push`/`.pop`/`.presented(from:)`, `.deepLink(URL)`,
  `.shortcut(id:)`, `.tabSelection`, `.unknown`), with `isPop` and
  `originatingScreen` helpers, so a screen can change its behavior (e.g.
  skip a reload on `.pop`) based on it. Apps supply the value themselves —
  the library can't detect navigation on its own.

## [1.2.0]

- Add a DocC documentation site (module landing page + Getting Started
  articles for SwiftUI and UIKit), published via GitHub Pages at
  https://marinazvyagina.github.io/ScreenStates/documentation/screenstates/.
  Regenerate it with `Scripts/generate-docs.sh`. The library itself is
  unchanged.

## [1.1.0]

- Add `Demo/ScreenStatesDemo`, a runnable two-screen app (SwiftUI + UIKit)
  that cycles through all four states via the library's real
  `loadCollection(_:)` API, with a recorded GIF embedded in the README.
  The library itself is unchanged.

## [1.0.1]

- Add stable `accessibilityIdentifier`s (`screenStates.loading`, `screenStates.empty`,
  `screenStates.error`, `screenStates.error.retryButton`) to every default SwiftUI and
  UIKit placeholder view, so consuming apps can reliably target them from XCUITest.

## [1.0.0]

- Initial release: `ScreenState<Value>`, `ScreenStateStore<Value>`, SwiftUI's
  `ScreenStateView`, and UIKit's `ScreenStateContainerView`, with default
  Empty / Loading / Error placeholders for both paradigms.
