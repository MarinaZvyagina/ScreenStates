# Roadmap

Small, incremental improvements to ScreenStates, one item per day, planned in batches of about a month. See `CLAUDE.md` for how these get picked up and shipped.

## Week 1 — Visual consistency

- [x] Give `ScreenStateDefaultLoadingView`/`ScreenStateDefaultLoadingUIView` the same vibrant gradient treatment the Empty placeholder got, instead of a plain gray spinner.
- [x] Give `ScreenStateDefaultErrorView`/`ScreenStateDefaultErrorUIView` a warm red/orange gradient icon, consistent with the Empty and Loading placeholders.
- [x] Announce state transitions to VoiceOver (`UIAccessibility.post` in UIKit, an `AccessibilityNotification` in SwiftUI) from the default placeholders.
- [x] Localize the three default placeholder texts via a String Catalog (`Localizable.xcstrings`), starting with English + Russian.
- [x] Add snapshot/regression tests for all six default placeholder views (SwiftUI + UIKit) to protect the new visuals going forward.

## Week 2 — Developer ergonomics

- [x] Ship `PrintScreenAnalyticsTracker` and `NoOpScreenAnalyticsTracker` as ready-made `ScreenAnalyticsTracker`s for quick debugging and tests.
- [x] Add `ScreenStateStore` factory helpers for SwiftUI Previews (e.g. a store pinned to a fixed `ScreenState`).
- [x] Add a SwiftUI `.screenState(_:onRetry:content:)` view modifier as sugar alongside `ScreenStateView`.
- [x] Add a UIKit `ScreenStateViewController` base class wrapping the `ScreenStateContainerView` + `bind(to:)` boilerplate.
- [x] Add `ScreenState.map`/`flatMap` to transform the wrapped value without manually unwrapping `.data`.

## Week 3 — Platform reach & infrastructure

- [x] Broaden `Package.swift`'s `platforms` to macOS/tvOS/watchOS/visionOS, auditing every `#if canImport` guard.
- [x] Tune the default Loading/Empty placeholders for tvOS's focus engine.
- [x] Tune default placeholder sizing/typography for watchOS's compact screens.
- [x] Add code coverage reporting to CI, plus a coverage badge in the README.
- [x] Add a CI check that builds the DocC catalog, so broken doc comments/links fail the build.

## Week 4 — Analytics depth & community health

- [x] Track screen load duration (`.loading` → `.data`/`.error` elapsed time) as a new `ScreenAnalyticsEvent`.
- [x] Add `loadWithRetry(maxAttempts:backoff:)` to `ScreenStateStore` for automatic retry with backoff.
- [x] Add `CONTRIBUTING.md` plus issue/PR templates.
- [x] Add a DocC "Recipes" article covering common patterns (list + detail, one store per tab, master-detail).
- [x] Publish to the Swift Package Index (`.spi.yml`) and add an SPI badge to the README.

## Week 5 — Resilience & concurrency safety

- [x] Guard `load(_:)`/`loadCollection(_:)`/`refresh(_:)`/`refreshCollection(_:)`/`loadWithRetry(_:)` against a stale operation resolving after a newer one already started — check for that race and drop the stale result instead of letting it overwrite fresher state.
- [x] Add `ScreenStateStore.cancel()` to explicitly cancel whatever `load`/`refresh` operation is currently in flight, keeping `state` as-is.
- [x] Cancel a `ScreenStateStore`'s in-flight operation automatically on `deinit`, so a torn-down screen's stale response can never run after the store it would have mutated is already gone.
- [x] Add `ScreenStateStore.reset(to:)` to snap a store back to `.loading` (or any given state) outside of a `load` call — useful for a full sign-out/reset flow.
- [x] Add a DocC "Concurrency & Cancellation" article documenting the guarantees above.

## Week 6 — Accessibility depth

- [x] Respect Reduce Motion for the default Loading spinner's animation (`accessibilityReduceMotion` in SwiftUI, `UIAccessibility.isReduceMotionEnabled` in UIKit).
- [x] Respect Increase Contrast for the gradient Empty/Loading/Error icons, falling back to a solid high-contrast tint.
- [x] Add Dynamic Type snapshot tests at the largest accessibility text sizes for all six default placeholders.
- [x] Expose a stable, reusable VoiceOver announcement string per `ScreenState` case (not just baked into the default placeholders), so fully custom placeholders can announce transitions with the same wording.
- [x] Add a DocC "Accessibility" article rounding up VoiceOver, Reduce Motion, Increase Contrast, Dynamic Type, and identifiers in one place.

## Week 7 — Platform & environment polish

- [x] Tune the default placeholders for Mac Catalyst (pointer/hover states, typography sized for a mouse-driven window rather than touch).
- [x] Tune the default placeholders for landscape / compact-height iPhone layouts, which currently assume a portrait-sized column.
- [x] Tune the default placeholders for visionOS (ornaments/depth), which currently just inherit the iOS layout as-is.
- [x] Add a CI job that builds against the latest Xcode beta with `continue-on-error`, to catch upcoming toolchain breakage before it ships.
- [x] Fix the default placeholders' inset handling inside a `NavigationSplitView` detail column so they don't visually collide with the sidebar divider on iPad. (Verified, 2026-11-17: no defect found. Built a real `NavigationSplitView` into a universal (iPhone+iPad) build of the Demo app and screenshotted it via `xcrun simctl io screenshot` at genuine iPad width — 1032×1319pt, confirmed via an on-screen `GeometryReader` readout, after discovering the Demo app's `TARGETED_DEVICE_FAMILY: "1"` makes it run iPhone-compat-sized by default on iPad, which a naive test would have mistaken for a collision. At real width, the Error placeholder's existing `.padding(.horizontal, 24)` + centered `.frame` already sits with generous clearance from the sidebar divider. No code change needed.)

## Week 8 — Visual variety & theming

- [x] Add a "compact" style variant of the default placeholders (smaller icon/text) for embedding in a card or section rather than a whole screen.
- [x] Add a skeleton/shimmer-style Loading placeholder as an alternative opt-in built-in style.
- [x] Add an environment-based configuration point (tint/typography) so an app can theme the built-in placeholders globally instead of passing custom views at every call site.
- [x] Add a `redacted(reason: .placeholder)`-based Loading content option as an alternative to the spinner, mirroring the shape of the real content.
- [x] Add a DocC "Styling" article documenting the built-in style variants and the theming configuration point.

## Week 9 — Testing & tooling maturity

- [x] Add a CI matrix running the test suite against the last two Xcode versions, to catch regressions before a new major Xcode ships.
- [x] Add a `swift-format` (or SwiftLint) config plus a CI lint step, to keep style consistent across contributions.
- [x] Add a regression test asserting `ScreenStateStore.setData(_:)` with an unchanged, `Equatable` payload doesn't trigger a redundant `@Observable` invalidation.
- [x] Add an XCUITest that drives the Demo app through all four states end-to-end, catching integration regressions the unit suite can't.
- [x] Add tests locking in `ScreenState.map`/`flatMap`'s composition laws (identity, associativity) so future changes can't quietly break their semantics.

## Week 10 — Ecosystem & community growth

- [x] Add `CODE_OF_CONDUCT.md`.
- [x] Add `SECURITY.md` with a responsible-disclosure contact.
- [x] Add a GitHub Discussions Q&A category/template, linked from README, as a lighter-weight alternative to opening an issue.
- [x] Add a "Used By" section to README inviting adopters to add themselves via PR.
- [x] Add `.github/RELEASING.md` documenting the tag/publish process, matching the version-bump convention already used in `CHANGELOG.md`.

## Week 11 — Store ergonomics & analytics completeness

- [x] Add a `ScreenStateStore.refreshError`-clearing path so a successful `refresh(_:)` after a failed one doesn't leave the stale error dangling once `isRefreshing` flips back to `false`.
- [x] Add a `ScreenAnalyticsEvent` for retry taps specifically (distinct from a generic load event), so analytics can distinguish "user hit retry" from the initial load.
- [x] Add `ScreenStateStore.loadCollection(_:)`/`refreshCollection(_:)` analytics events mirroring the ones already tracked for `load(_:)`/`refresh(_:)`.
- [x] Add a `ScreenOpenSource`-aware convenience initializer on `ScreenStateStore` so call sites that already know their open source don't need a separate `track(openSource:)` call. (Decided against, 2026-11-03: would give the core, analytics-agnostic `ScreenStateStore` a direct dependency on `ScreenAnalyticsService` and a side effect in `init`, conflicting with `CONTRIBUTING.md`'s own API bar — "does every screen need this," not "could a screen use this" — and duplicating the already-established `observeStateChanges(of:screen:)` onboarding path. User decision: skip entirely, no code added.)
- [ ] Add a DocC code snippet (via `@Snippet`) for the retry-with-backoff recipe, replacing the current prose-only `loadWithRetry` example in the Recipes article. **Skipped this run (2026-12-30), needs a human call:** the example actually lives in `GettingStartedWithSwiftUI.md`, not Recipes.md, but that's a minor premise correction, not the blocker. The real finding: `Snippets/` is a native SwiftPM feature (a snippet file compiles standalone via plain `swift build`, no dependency needed), but this package's doc pipeline deliberately builds with `xcodebuild docbuild` rather than `swift package generate-documentation` (see `Scripts/generate-docs.sh`'s own comment — the latter drops UIKit symbols on a host-Mac build), and confirmed empirically that `xcodebuild docbuild` does not auto-discover/render `Snippets/` the way the `swift-docc-plugin`-driven path does (`@Snippet(path:)` emits "couldn't be found," and `-showBuildSettings` has no matching flag). A working, still-dependency-free path exists — extract the snippet's symbol graph via the toolchain's own `snippet-extract` binary, then replace `generate-docs.sh`'s `xcodebuild docbuild` with a manual `docc convert --additional-symbol-graph-dir` pass fed both that snippet graph and the real iOS symbol graph pulled from `xcodebuild`'s intermediate build output — but that means replacing the core command of a CI-critical, currently-reliable script with a new, unproven one for the sake of a single code example. That tradeoff (script complexity/maintenance risk vs. one nicer DocC example) is a judgment call, not a small fix, so left unchecked rather than rewriting `generate-docs.sh` unilaterally.

## Week 12 — SwiftUI & UIKit parity

- [x] Audit `ScreenStateView`/`ScreenStateContainerView` for a parity gap: add whichever of `.screenState(_:onRetry:content:)`'s SwiftUI conveniences (e.g. a no-retry overload) is still missing from the UIKit `ScreenStateViewController` side. (Audited 2026-10-21: no gap found — `ScreenStateViewController` already has a matching default-placeholder init with `onRetry` defaulting to `nil`, already exercised by an existing test; `.screenState(_:)`'s modifier-chain sugar has no UIKit equivalent to begin with, since UIKit has no modifier-chain paradigm.)
- [x] Add a `ScreenStateView` initializer overload that takes an `EquatableValue` fast-path check (mirroring the `Equatable`-payload redundant-invalidation guard planned for `ScreenStateStore` in Week 9) to skip re-rendering identical `.data` content.
- [x] Add a UIKit `ScreenStateContainerView` snapshot test suite covering programmatic `bind(to:)` rebinding to a different store mid-lifecycle, which only has SwiftUI coverage today.
- [x] Expose `ScreenStateStore`'s `isRefreshing`/`refreshError` to UIKit consumers via a small delegate callback, mirroring how SwiftUI observes them through `@Observable`.
- [x] Add a DocC article cross-referencing equivalent SwiftUI/UIKit API pairs in a single table, so a reader working in one framework can find the other's equivalent at a glance.

## Week 13 — Error presentation depth

- [x] Add a `ScreenStateDefaultErrorView`/`ErrorUIView` variant that distinguishes a `URLError` (offline/timeout) from a generic error with a tailored icon and message, falling back to today's generic treatment for other error types.
- [x] Add an optional secondary action slot (e.g. "Go Back" alongside "Retry") to the default Error placeholders, defaulting to hidden so existing call sites are unaffected.
- [x] Add a `ScreenState.Error`-side helper to surface a user-facing message distinct from `localizedDescription` when the wrapped error conforms to a new `ScreenStateDisplayableError` protocol.
- [x] Add snapshot tests for the new offline/timeout error variant across both SwiftUI and UIKit, at both standard and largest Dynamic Type sizes.
- [x] Add a DocC "Error Presentation" article documenting the offline-aware variant, the secondary action slot, and `ScreenStateDisplayableError`.

## Week 14 — Performance & footprint

- [x] Add a CI job that tracks `ScreenStates`' compiled binary size per release, failing if it regresses past a threshold, to keep the "dependency-free, lightweight" promise measurable rather than assumed.
- [x] Audit `ScreenStateStore`'s `Task` lifecycle for an avoidable retain cycle between the stored in-flight `Task` and `self`, adding a regression test if one is found.
- [x] Add a benchmark test (via `XCTest`'s `measure`) for `ScreenState.map`/`flatMap` under a large collection payload, to catch an accidental O(n²) regression in future changes.
- [x] Audit the default placeholder views for unnecessary SwiftUI body re-evaluations on unrelated `ScreenStateStore` property changes (e.g. `isRefreshing` toggling shouldn't re-render an unrelated Error placeholder).
- [x] Add a DocC "Performance" article documenting the binary-size budget, the `Task` lifecycle guarantee, and the re-render characteristics of the default placeholders.

## Week 15 — Pagination ergonomics

- [x] Add `ScreenStateStore.loadNextPage(_:)` for `Value: RangeReplaceableCollection`, appending a new page to existing `.data` instead of replacing it, with its own `isLoadingNextPage` flag.
- [x] Add `loadNextPageError`, mirroring `refreshError`, so a failed page fetch doesn't discard already-loaded pages.
- [x] Guard `loadNextPage(_:)` against the same overlapping/stale-result race already guarded for `load`/`refresh`, with a regression test.
- [x] Add a `ScreenAnalyticsEvent` for pagination (`screen_next_page_loaded`/`screen_next_page_failed`), mirroring the existing retry/load-duration events.
- [x] Add a DocC "Pagination" article documenting `loadNextPage(_:)`, `isLoadingNextPage`, and `loadNextPageError`, with a List-plus-"Load More" example.

## Week 16 — Internationalization reach

- [x] Add Spanish and French localizations to `Localizable.xcstrings` (currently English + Russian only).
- [x] Add RTL snapshot tests (Arabic locale) for the default Empty/Error placeholders, verifying icon/text ordering flips correctly.
- [x] Audit the default placeholders' Dynamic Type + RTL combination at the largest accessibility size, fixing any clipping/mirroring issue found.
- [x] Add a DocC "Localization" article documenting how to add a language to `Localizable.xcstrings` and override individual default strings per-app.
- [x] Add a CI check that fails if `Localizable.xcstrings` has a string present in English but missing a translation in any other configured language.

## Week 17 — Developer experience & CI maturity

- [x] Add a CI job running `swift package diagnose-api-breaking-changes` against the latest git tag, to catch an accidental breaking change before merge.
- [x] Add a CI job building the package for visionOS (`continue-on-error` initially) — GitHub's hosted runners carry the visionOS SDK even though local dev doesn't, unblocking visionOS verification without a local SDK install.
- [x] Automate `Scripts/generate-docs.sh` into a CI job that regenerates and commits `docs/` on every push to `main`, mirroring the self-committing coverage-badge job, instead of a manual step.
- [x] Add a CI job enforcing a minimum code-coverage floor (a failing gate, not just the existing informational badge), mirroring the binary-size-budget's "bump the committed threshold for an intentional change" pattern.
- [x] Audit every public type for an explicit `Sendable` annotation where Swift 6's inferred conformance is non-obvious, adding one where missing.

## Week 18 — Demo app depth & polish

- [x] Add a paginated list screen to the Demo app exercising `loadNextPage(_:)` (Week 15's feature) end-to-end.
- [x] Add a Demo app screen exercising a custom `ScreenStateDisplayableError`-conforming error type, as a runnable example of the Error Presentation article's recipe.
- [x] Add an XCUITest covering the secondary-action button (already shipped) end-to-end in the Demo app.
- [x] Add a CONTRIBUTING.md section on how to add a new default-placeholder style variant, as a short internal-contributor guide.
- [x] Add a FAQ section to README answering the most likely setup questions (platform minimums, UIKit vs SwiftUI choice, when to reach for analytics).

## Week 19 — Store & state Swift-idiom polish

- [x] Add `Hashable` conformance to `ScreenState` when `Value: Hashable`, mirroring the existing conditional `Equatable` conformance, so it can be used as a `Set`/`Dictionary` key.
- [x] Add `CustomDebugStringConvertible` to `ScreenState`, giving `po state`/print output a concise one-line description instead of the verbose default enum dump.
- [x] Audit `ScreenStateStore.setData(_:)`'s `Value: Equatable` redundant-invalidation guard against a reference-type (class) `Value`, confirming it behaves correctly when `==` isn't identity-based, with a regression test.
- [x] Audit whether `cancel()` is safely idempotent when called repeatedly with nothing in flight, and when called twice in a row mid-flight; add a regression test locking in the current behavior.
- [x] Add `isData`/`isError` boolean convenience properties to `ScreenState`, completing the `isEmpty`/`isLoading` family (today only `value != nil`/`error != nil` serve as workarounds).

## Week 20 — UIKit pull-to-refresh parity

- [x] Add a `pullToRefresh: (() async -> Void)?` parameter to `ScreenStateContainerView`'s built-in-placeholders initializer, wiring a `UIRefreshControl` that calls it and ends spinning when it completes.
- [x] Thread `pullToRefresh` through `ScreenStateViewController`'s matching built-in-placeholders initializer.
- [x] Sync the `UIRefreshControl`'s spinning state with the bound store's `isRefreshing` even when refresh is triggered programmatically elsewhere, so the control can't get stuck. (Shipped as part of the previous item's commit — `observeIsRefreshing(_:generation:)`'s existing observation bridge already needed to drive this, since it's the only mechanism that can detect `isRefreshing` changing for *any* reason, not just the pull gesture. No separate commit, since there was no additional code left to write.)
- [x] Add a Demo app screen (or extend an existing one) exercising UIKit pull-to-refresh end-to-end.
- [x] Add a "Getting Started with UIKit" DocC update + README API table row documenting `pullToRefresh` as UIKit's equivalent of SwiftUI's `.refreshable { }`.

## Week 21 — UIKit theming parity

- [x] Add a `UITraitDefinition` for `ScreenStatesTheme` (tint/titleFont/messageFont), bridging to/from SwiftUI's environment-based theme via `UITraitBridgedEnvironmentKey`. (Corrected while implementing, 2026-11-23: `UITraitBridgedEnvironmentKey` isn't a real API — checked the installed SDK headers directly; no public mechanism bridges a *custom* UIKit trait to/from SwiftUI's `Environment` automatically. Shipped `ScreenStatesThemeTrait` as a real, working UIKit-side trait instead — inherited through a UIKit view hierarchy via `traitOverrides`, same as any built-in trait — without the cross-paradigm auto-bridging claim.)
- [x] Wire the default UIKit placeholder views to read this trait and apply it the same way the SwiftUI views already do. (2026-11-23: only `tint` carries over — there's no public `Font` → `UIFont` bridging API, so `titleFont`/`messageFont` stay SwiftUI-only. Also replaced `withTintColor(_:renderingMode:)` with the existing gradient-baking helper for the tint case — the new regression tests caught that `withTintColor`'s result doesn't reliably expose its color through `cgImage` outside a real drawing pass.)
- [x] Confirm (and document) that `traitOverrides` on `ScreenStateContainerView`/`ScreenStateViewController` propagates the theme correctly through a mixed SwiftUI-in-UIKit or UIKit-in-SwiftUI hierarchy. (2026-11-24: confirmed empirically with a live `UIHostingController`/`UIViewRepresentable` round trip — a theme reaches every plain UIKit descendant, including a `UIHostingController`'s own view, but never crosses into its SwiftUI content's `Environment`, and the same gap exists in reverse for a UIKit view embedded via `UIViewRepresentable`. `ScreenStatesThemeTrait`'s doc comment now shows the explicit bridging pattern for both directions.)
- [x] Add regression tests covering the trait-based theme override, both directly and through a mixed hierarchy. (2026-11-24: `containerViewPropagatesThemeToItsCurrentPlaceholder` covers the direct case through the real `ScreenStateContainerView` public API, not just a bare `UIView`; `themeTraitDoesNotAutoBridgeIntoEmbeddedSwiftUIContent`/`themeEnvironmentDoesNotAutoBridgeIntoEmbeddedUIKitContent` cover both mixed-hierarchy directions, backing the previous item's findings with a permanent regression test rather than a one-off experiment.)
- [x] Add a "Styling" DocC article update covering the UIKit trait-based theming path alongside the existing SwiftUI environment-based one. (2026-11-25: split the "Theming" section into SwiftUI/UIKit/"Mixing both paradigms" subsections; also fixed a now-stale claim this surfaced — both `Styling.md` and the main README's usage section still said "there's no UIKit equivalent," left over from before `ScreenStatesThemeTrait` shipped.)

## Week 22 — Testing & tooling maturity round 2

- [x] Add a CI job running the test suite with Thread Sanitizer enabled, to catch a data race the Swift 6 compiler's static checks might miss around a `nonisolated(unsafe)` property. (2026-11-26: `test-tsan`, `continue-on-error` like `test-xcode-beta`/`build-visionos` started out. Ran the full suite locally with `-enableThreadSanitizer YES` first — clean, no race reported — before adding it as a CI job.)
- [x] Add a lightweight CI check that fails if `Package.swift` gains a `dependencies:` entry without the same PR updating README's "dependency-free" framing. (2026-11-26: implemented as a static consistency check — fails if `Package.swift` contains `.package(` (an actual external dependency declaration, not a target's own internal `dependencies:` list) while README still contains the literal "dependency-free" phrase — rather than a diff against the PR's base branch, so it stays correct however a dependency is later removed again. Verified both directions locally: passes on the current repo, and a throwaway `.package(` line added to `Package.swift` correctly triggers it.)
- [x] Add a CI check (grep-based) that fails if a new `public` declaration is added without a corresponding row in README's API reference table — catching the kind of gap the `secondaryAction` convenience-init miss slipped through. (2026-11-27: `api-reference-check`, a static check on the current state of `Sources/` and `README.md` rather than a diff. Honest scoping note: the actual `secondaryAction` gap was a missing *parameter* on an already-documented type's existing initializer, which a grep-based check structurally can't see — this catches the checkable subset, a whole new top-level type with zero mention in README. Handles the table's `Default{Empty,Loading,Error}View`-style combined rows via a braced-name fallback. Verified both directions locally, including against the exact script string extracted from the committed YAML, not just a hand-copied approximation.)
- [x] Add a "regression report" issue template distinct from the general bug template, prompting for the last-known-good version — easier to correlate against a tag now that releases are being cut again. (2026-11-27: `.github/ISSUE_TEMPLATE/regression_report.yml`, `labels: [bug, regression]`; asks for both the first broken version and the last known-good one. Cross-referenced from `CONTRIBUTING.md`'s "Reporting bugs and requesting features" section.)
- [x] Add a CI job that diffs the public API surface and posts a human-readable ADDED/REMOVED/CHANGED summary as a PR comment, making review faster without needing the full breaking-changes tool. (2026-11-27: `api-surface-diff-comment` + `Scripts/api-surface-diff.py` — a line-diff-based summary, not symbol-graph-based, that pairs an added/removed line sharing the same declared symbol name into a CHANGED entry rather than reporting them as unrelated. Posts via `gh pr comment --edit-last --create-if-none` so repeated pushes update one comment instead of spamming new ones; skips posting entirely when there's no public API diff. Verified all three categories (and the no-diff case) against a real scratch-branch commit sequence before writing the CI job, not just reasoned about.)

## Week 23 — Accessibility depth round 2

- [x] Audit default placeholder titles for an appropriate `accessibilityHeading` trait where relevant, fixing any gap found. (2026-11-28: found the gap — no title anywhere had a heading trait. Added `.accessibilityHeading(.unspecified)` to every SwiftUI title `Text` (Empty's `.standard`/`compactContent`/`compactStyleContent`, Error's `.standard` — Error's compact layouts don't show a title at all, so there's nothing to mark there) and `UIAccessibilityTraits.header` to UIKit's `ScreenStateDefaultEmptyUIView.titleLabel` (UIKit's Error view has no separate title slot, per `SwiftUIAndUIKitEquivalents.md`). `.unspecified` deliberately over a concrete level like `.h1`, since a reusable component shouldn't impose a heading level that might clash with the surrounding screen's own hierarchy. Verified both APIs are real against the installed SDK interfaces before using them.)
- [x] Add a regression test confirming `accessibilityIdentifier` values never leak into VoiceOver's spoken label (should already be separate, but unverified explicitly). (2026-11-28: confirmed — `accessibilityIdentifierNeverLeaksIntoLabel` checks the Loading/Empty/Error UIKit views plus the Retry/secondary action buttons; made `ScreenStateDefaultErrorUIView.retryButton` internal, not `private`, so the test can reach it, matching the existing pattern for `iconView`/`messageLabel`/etc. Scoped to UIKit only — this package's test target has no live window/scene to inspect a real SwiftUI accessibility tree, so the SwiftUI side stays a code-review-only guarantee, documented honestly as such in the Accessibility DocC article rather than silently assumed covered.)
- [ ] Audit the default placeholders against Reduce Transparency (`accessibilityReduceTransparency`) — the visionOS glass-depth material is explicitly a transparency effect; add a solid-background fallback when Reduce Transparency is on, mirroring the existing Reduce Motion/Increase Contrast pattern. **Skipped this run (2026-11-29), genuinely ambiguous, needs a human call:** checked the real `GlassBackgroundDisplayMode` API (`.always`/`.implicit`/`.never` — controls whether the panel shows at all, not its opacity) and found no SwiftUI API for an "opaque glass" variant. System materials (Material, UIBlurEffect) are documented to respond to Reduce Transparency automatically at the compositor level on other platforms, so there's a real chance `glassBackgroundEffect()` already does the same and this isn't a gap at all — but I can't confirm that (no visionOS device, and `UIAccessibility.isReduceTransparencyEnabled`-style settings can't be toggled in this test/CI environment, same limitation already hit for Increase Contrast). Any solid-color fallback I pick without being able to see it rendered with Reduce Transparency actually on is a guess, not a verified fix — left unchecked rather than shipping an unreviewed visual choice to a published package.
- [x] Add a CI job enforcing a minimum WCAG "AA" contrast ratio on the default placeholders' text/icon colors against their backgrounds, even when Increase Contrast is off. (2026-11-29: implemented as a Swift Testing test — `placeholderTextMeetsWCAGAAContrast`, computing real WCAG relative-luminance/contrast-ratio math from actually-resolved `UIColor` components in both light and dark mode — rather than a separate bash/grep CI job, since it needs real `UIColor` resolution a shell script can't do; it already runs in CI via the existing `test` job's `xcodebuild test` step. Scoped to text (`secondaryLabel`/`label` vs `systemBackground`, both ≥4.5:1) only, not the decorative gradient icons: WCAG 1.4.11 exempts a purely decorative graphic, and measuring the real gradient stops found a genuine gap there anyway — filed separately under "Open findings awaiting a decision" below rather than silently fixed or silently ignored, since changing the signature gradient colors is a branding call.)
- [ ] Add an "Accessibility" DocC article update covering Reduce Transparency and the new contrast-ratio guarantee. (2026-11-29: the contrast-ratio half shipped as part of the previous item's commit — see Accessibility.md's new "Contrast" section. The Reduce Transparency half stays unchecked, blocked on the same item above.)

## Week 24 — Localization reach round 2

- [x] Add German and Japanese localizations to `Localizable.xcstrings` (currently English/Russian/Spanish/French). (2026-11-29: added `de`/`ja` for all five existing keys, verified against the exact CI `localization-check` query locally before committing. Updated the Localization DocC article's "Adding a language" example to use `zh-Hans` instead of `de`, since `de` is no longer a hypothetical not-yet-added language.)
- [x] Add Simplified Chinese and Arabic localizations (Arabic already has RTL layout tests but no actual translated strings yet). (2026-12-02: added `zh-Hans`/`ar` for all five existing keys, same pattern as the German/Japanese addition — verified against the exact CI `localization-check` query locally before committing. Confirmed the existing RTL layout tests only assert gradient-icon pixel position via `containsSaturatedColor`, not text content, so adding real Arabic translations doesn't affect them. Swapped the Localization DocC article's "Adding a language" example to `it`, since `zh-Hans` is no longer hypothetical.)
- [x] Audit whether any current string would benefit from `.xcstrings` plural variation; add one if justified, or document why none is needed. (2026-12-02: audited all five — "Nothing Here," "Loading," "Retry," "Something Went Wrong," "Connection Issue" — and confirmed via `grep` that none of them, or anything else in `Sources/ScreenStates/`, interpolates a count anywhere; every one is a fixed title/label/announcement. None needs a plural variation. Documented the conclusion (and the reasoning, so it doesn't need re-auditing from scratch) in the Localization DocC article rather than silently closing the item with no trace.)
- [x] Extend the existing Dynamic Type snapshot tests with a locale axis, confirming the longest-translated string (often German) doesn't clip. (2026-12-03: found a real, previously-undocumented gap before even getting to the test — `.environment(\.locale, _:)` has zero effect on any `ScreenStatesStrings.swift` string, since each resolves via a bare `String(localized:bundle:)` used as an *eagerly evaluated default argument value* in a `public init`, not inside a view's `body`; it's resolved once from the process's current locale at init time, before any `.environment` modifier further down the chain applies. This means every existing RTL test in `PlaceholderVisualTests.swift` only ever exercised the *icon's* mirrored position, never actual Arabic text. Worked around it for the new test by loading each language's `.lproj` sub-bundle directly via `Bundle(url:)` + `localizedString(forKey:value:table:)` — the standard reliable technique for this. New test `emptyViewTranslatedTitleDoesNotClipAtLargestDynamicTypeSize` (parameterized over all 8 shipped languages) measures each real translated title via `UIHostingController.sizeThatFits(in:)` at `.accessibility5` and confirms it fits the existing 600pt test canvas — measured Spanish/Japanese as the tallest at 285pt, comfortably under. "Often German" turned out not to hold empirically either — the actual longest-per-string varies by key (Russian/French/Arabic/Spanish are each longest for at least one of the five strings; German is never the single longest). Scoped to the Empty view specifically, since it's the only one with a directly-overridable `title:` parameter; the Error view's title isn't user-settable at all, and its own largest-Dynamic-Type test already sidesteps clipping risk by design — see its own comment — so there was nothing further to add there.)
- [x] Add a "Localization" DocC article update documenting the two new languages and the longest-string Dynamic Type guarantee. (2026-12-03: the "new languages" half had already landed as part of items 1/2's own commits (the Overview paragraph's language list). Added the remaining, genuinely new piece — a "Dynamic Type across languages" section documenting the previous item's test guarantee, *and* the `.environment(\.locale, _:)` gotcha that test's investigation surfaced, since that's directly actionable for anyone writing their own preview/test code against these default views in a different language.)

## Week 25 — Demo app depth round 2

- [ ] Add a Demo app screen demonstrating UIKit pull-to-refresh (Week 20) end-to-end. **Skipped this run (2026-12-08), already done:** `KyloRenViewController.swift` (commit `6ce9caaa2`) already wires `pullToRefresh:` into its `ScreenStateContainerView`, backed by `CharacterFactsListView` being a `UIScrollView` — exactly this, end-to-end, confirmed by re-reading the file. Genuinely ambiguous whether this line means something *more* (a second, dedicated pull-to-refresh-only screen) rather than a stale duplicate of the already-checked Week 20 Demo item — building a second screen that exercises the identical API path with no new angle felt like duplication for duplication's sake rather than a real gap, so left unchecked rather than unilaterally deciding that call.
- [x] Add a Demo app screen demonstrating the UIKit theming trait (Week 21). (2026-12-10: new "Poe Dameron" tab, UIKit, built on `ScreenStateViewController` instead of wiring `ScreenStateContainerView` by hand like Kylo Ren does — the first Demo coverage of that base class as a bonus. Applies `view.traitOverrides.screenStatesTheme = ScreenStatesTheme(tint: .indigo)`, the exact Styling DocC example. Confirmed the indigo tint actually reaches the default Loading placeholder in the real running app via a simulator screenshot, not just code review. New `testPoeScreenCyclesThroughAllFourStates` XCUITest, matching existing precedent of asserting visible text rather than tint color.)
- [x] Add a settings-style Demo app screen letting a person toggle between all six supported languages at runtime. (2026-12-11: "six" was a stale miscount -- the package actually ships 8, en/ru/es/fr/de/ja/zh-Hans/ar, confirmed by reading `Localizable.xcstrings` directly; the new "Languages" tab lists all 8. Scoped honestly to what's actually achievable: `.environment(\.locale, _:)` has no effect on any built-in placeholder string per the Localization article, so the screen loads the selected language's `.lproj` bundle directly and previews it through the Empty placeholder's `title:` override -- the only one of the three default placeholders whose text can be overridden per-call. New `testLanguagePreviewScreenShowsLocalizedTitleForSelectedLanguage` XCUITest switches to Russian and asserts the real Cyrillic translation appears, confirming the resource-bundle lookup actually works end-to-end rather than silently falling back to English.)
- [x] Add a Demo app screen demonstrating `isData`/`isError` (Week 19) in a realistic conditional-UI spot. (2026-12-11: didn't add a sixth tab for this -- a toolbar status dot on the existing Rey screen instead, since that's the realistic spot the item asks for: a UI element that only cares which `ScreenState` case is current, not the payload, which is exactly what `isData`/`isError` read more directly than `value != nil`/`error != nil` for. Green checkmark while `.isData`, red warning while `.isError`, hidden otherwise; stays visible across every state since the toolbar sits on `NavigationStack`, a sibling of `ScreenStateView`. Extended the existing Rey XCUITest rather than adding a new app launch. While verifying, found `testKyloRenScreenSecondaryActionShowsCachedData` flakes roughly 1 run in 3 (in isolation, unrelated to this change) -- filed below under "Open findings.")
- [x] Re-record the Demo app GIF/README screenshot now that the app has grown past what's currently shown. (2026-12-11: the old GIF only ever showed Rey and Kylo Ren -- predated Finn, Poe, and Languages entirely. Captured a real one full five-tab auto-rotation via `xcrun simctl io <udid> recordVideo`, converted with `ffmpeg` (8fps, 340px wide, palette-based dithering) to match the old GIF's size/style, not a mockup. Spot-checked extracted frames to confirm all five tabs -- including Poe's indigo tint and the Languages screen -- actually appear before replacing the file. Updated both READMEs' alt text and the Demo README's description of how it's recorded. Completes the last of Week 25's items.)

## Week 26 — Error presentation depth round 2

- [x] Add a `ScreenStateDisplayableError` example with a localized `displayMessage` (today's example is a single hardcoded English string), documented in the Error Presentation article. (2026-12-11: added alongside the existing hardcoded-English example rather than replacing it -- the original stays as the simplest possible case. The new one clarifies a non-obvious point: `displayMessage` is a computed property read fresh on every access, not captured once at `init` time the way the package's own built-in placeholder strings are, so it's free to use `String(localized:)` without hitting the gotcha documented in the Localization article. Updated `ScreenStateDisplayableError`'s own doc comment to match, so the two don't drift out of sync. Left the Demo app's `FinnServiceError` (the existing runnable recipe example) untouched -- it has no actual String Catalog behind it, so making its string nominally "localized" with nothing to translate into would be more misleading than the current honest hardcoded English.)
- [x] Add `ScreenState.isServerError(_:)`, recognizing a 5xx-style server error distinct from a connectivity error, with its own icon/title treatment. (2026-12-13: the detection half only -- `URLError` has no HTTP status code of its own, so this checks a new `ScreenStateServerError` protocol (`statusCode: Int`) your own API error type adopts, mirroring `ScreenStateDisplayableError`'s established pattern, with a 500-599 range check. Deliberately left the icon/title treatment and `accessibilityAnnouncement` wiring for the next item below -- landing a new announcement string with no matching visual treatment yet would make VoiceOver describe something the screen doesn't actually show, a real inconsistency, not just an incomplete feature.)
- [x] Thread the new server-error treatment through both SwiftUI and UIKit default Error placeholders, matching the connectivity-error pattern. (2026-12-13: a `server.rack` icon (verified real via `NSImage(systemSymbolName:)` before relying on it, same diligence as the original "wifi.exclamationmark" check) and, SwiftUI only, a new "Service Unavailable" title localized across all 8 shipped languages. `accessibilityAnnouncement` now picks between three treatments (connectivity/server/generic) instead of two. Matched the existing duplicated-ternary style across Core/SwiftUI/UIKit rather than introducing a new shared helper, since that's the established pattern for this exact kind of distinction. Rendered the new treatment via `ImageRenderer` before committing to confirm it actually looks right, not just that it compiles.)
- [x] Add regression + snapshot tests for the new server-error treatment across both placeholder flavors. (2026-12-13: mirrored the existing connectivity-error coverage exactly -- a colorful-icon snapshot test at both standard and largest Dynamic Type sizes for each of `ScreenStateDefaultErrorView`/`ScreenStateDefaultErrorUIView`, plus a Core-level `accessibilityAnnouncement` regression test. 219 tests passing on the iOS Simulator suite, up from 214 before this item.)
- [x] Add an "Error Presentation" DocC article update covering the new category.

## Week 27 — Performance & footprint round 2

- [x] Add a CI job tracking the DocC archive's output size against a budget, alongside the existing compiled-binary-size budget.
- [x] Add a deterministic (not wall-clock) benchmark test for `ScreenAnalyticsService.track(_:)`'s fan-out loop with many registered trackers.
- [x] Add a deterministic regression test confirming `loadNextPage(_:)`'s page-append isn't accidentally O(n²) for a large existing collection. (2026-12-30: it actually *was* -- confirmed empirically via buffer-pointer identity that `var combined = existing; combined.append(contentsOf:)` forced a full copy of the entire existing collection on every single call, no matter how much spare capacity was already reserved, because `self.state` itself still held its own reference to `existing` for the whole duration of the append (classic copy-on-write, not algorithmic per se, but O(total elements so far) of wasted copying per page regardless). Fixed by momentarily dropping `self`'s reference (`self = .empty`) before mutating the local binding, then reassigning -- verified this still fires the store's `@Observable` `state` exactly once per call (no phantom intermediate `.empty` observed by `ScreenAnalyticsService.observeStateChanges`), so existing analytics/observation behavior is unaffected. New regression test confirmed failing against the old implementation and passing against the fix, not just passing by construction.)
- [x] Add a CI job tracking `swift build` wall-clock time against a budget, to catch an accidental compile-time regression.
- [ ] Add a "Performance" DocC article update covering the new doc-archive-size and build-time budgets.

## Week 28 — Release-cadence tooling

- [ ] Add a script + CI job (non-blocking initially) warning if more than 15 un-tagged `CHANGELOG.md` entries have accumulated since the last git tag — directly motivated by the 91-version gap between `v1.4.0` and `v1.95.0` going unnoticed for months.
- [ ] Add a CI check verifying the newest git tag's annotated message includes a `Highlights:` section and an explicit breaking-change statement.
- [ ] Add a "when to tag" cadence guideline to `RELEASING.md`, informed by the previous item's threshold.
- [ ] Audit README's SPM installation instructions for exact-version vs. up-to-next-major guidance, filling any gap found.
- [ ] Cross-reference `RELEASING.md`'s new cadence guideline from `CONTRIBUTING.md`.

## Week 29 — Community & docs round 2

- [ ] Add a "Project Status" section to README linking to `ROADMAP.md`, which currently isn't linked from anywhere.
- [ ] Add a visual distinction in `CHANGELOG.md` between tagged and untagged versions.
- [ ] Add a GitHub issue template for "add a language," prompting for the language code and a translation-review commitment.
- [ ] Add an "Adopting ScreenStates incrementally" article covering how to introduce it screen-by-screen alongside an existing pattern, without a big-bang rewrite.
- [ ] Add `contact_links` entries to `.github/ISSUE_TEMPLATE/config.yml` for Q&A Discussions and SECURITY.md's contact — today neither is surfaced in GitHub's issue-creation picker, only in README prose.

## Week 30 — Platform & environment polish round 2

- [ ] Audit the default placeholders under Mac Catalyst's "Optimized for Mac" (non-scaled) idiom mode specifically, confirming Week 7's sizing still applies or needs adjustment.
- [ ] Audit the default placeholders in a narrow Stage-Manager-windowed iPad layout — a narrow floating window isn't always short, so `verticalSizeClass` compact-height alone doesn't cover it.
- [ ] Add `horizontalSizeClass == .compact` layout tuning for the default Empty/Error placeholders (today only vertical compact-height is handled) — relevant for Slide Over, a narrow Stage Manager window, or Split View.
- [ ] Add regression snapshot tests for the new horizontal-compact layout, mirroring the existing compact-height test structure.
- [ ] Extend README/DocC's "compact-height (landscape iPhone)" paragraph to also cover compact-width scenarios.

## Week 31 — Privacy & compliance tooling

- [ ] Add a `PrivacyInfo.xcprivacy` privacy manifest declaring ScreenStates' (lack of) required-reason API usage and data collection, matching Apple's SDK privacy manifest policy.
- [ ] Add a CI check that fails if a new required-reason API (e.g. `UserDefaults`, file timestamps) is introduced without a matching `PrivacyInfo.xcprivacy` entry.
- [ ] Add a "Privacy" section to README summarizing the manifest and the package's no-data-collection stance.
- [ ] Add a DocC article documenting the privacy manifest for integrators rolling it into their own app's aggregate manifest.
- [ ] Audit `PrintScreenAnalyticsTracker` to confirm it never logs anything that could be construed as user data, documenting the guarantee explicitly.

## Week 32 — Swift 6 strict concurrency & language mode

- [ ] Audit the package for Swift 6 language mode readiness; set `swiftLanguageMode` explicitly in `Package.swift` rather than relying on the toolchain default.
- [ ] Add a CI job building with complete strict-concurrency checking as a dedicated matrix leg, separate from the default build.
- [ ] Resolve any new warnings/errors the previous item surfaces, with a regression test for each `nonisolated(unsafe)` case touched.
- [ ] Audit `ScreenAnalyticsService`'s tracker fan-out for correct actor isolation when a tracker is registered from a background context.
- [ ] Add a DocC note documenting the package's concurrency/isolation guarantees — what's `@MainActor`, what's `Sendable`, what's safe to call from a background task.

## Week 33 — Store persistence & offline-first

- [ ] Add an opt-in `ScreenStateStore` initializer that restores its last successful `.data` value from a caller-supplied persistence hook on launch, instead of always starting at `.loading`.
- [ ] Add a `ScreenStateStore.persist(using:)` hook called on every successful `load`/`refresh`, so an app can snapshot the latest good value for next launch.
- [ ] Add a regression test covering the restore-then-refresh sequence — restored data shown immediately, then replaced/confirmed by a fresh load.
- [ ] Add a Demo app screen demonstrating offline-first restore with a simple on-disk JSON cache.
- [ ] Add a DocC "Offline-First Persistence" article documenting the pattern and its limits (a hook, not a built-in cache implementation).

## Week 34 — Observability & signposts

- [ ] Add `OSSignposter` begin/end intervals around `load`/`refresh`/`loadNextPage`, visible in Instruments' point-of-interest timeline.
- [ ] Add a regression test confirming the signpost calls don't crash or misbehave when run on the package's oldest supported OS version.
- [ ] Add a DocC "Instruments & Signposts" article showing how to find ScreenStates' intervals in a trace.
- [ ] Document the intended division of labor between `ScreenAnalyticsEvent` tracking and the new signposts (product metrics vs. local performance debugging), auditing for confusing overlap.
- [ ] Add a lightweight internal benchmark comparing load-to-render latency with and without the signposts enabled, confirming no measurable overhead.

## Week 35 — Rate-limit & maintenance-mode error depth

- [ ] Add a `ScreenStateRateLimitedError` protocol (mirroring `ScreenStateServerError`) recognizing a 429-style response, with its own icon/title treatment and a `retryAfter` hint.
- [ ] Add a maintenance-mode treatment (503 + `Retry-After`) distinct from a generic server error, reusing the rate-limit protocol's `retryAfter` plumbing.
- [ ] Thread both new categories through the SwiftUI and UIKit default Error placeholders, matching the existing connectivity/server-error pattern.
- [ ] Add regression + snapshot tests for both new categories across both placeholder flavors.
- [ ] Add an "Error Presentation" DocC article update covering rate-limit and maintenance-mode handling.

## Week 36 — Testing framework modernization

- [ ] Migrate the Core (non-UIKit/SwiftUI-dependent) test target from XCTest to Swift Testing, starting with the `ScreenState`/`ScreenStateStore` logic tests.
- [ ] Migrate the Analytics test target to Swift Testing.
- [ ] Audit which snapshot/XCUITest files must stay on XCTest (UIKit snapshot infra, `XCUIApplication`) and document that boundary explicitly rather than attempting a blanket migration.
- [ ] Reduce the multi-language Dynamic Type test's manual loop (Week 24) to a single parameterized `@Test(arguments:)` case.
- [ ] Add a CONTRIBUTING.md note on which test style to use for new tests going forward.

## Week 37 — Combine interop (opt-in, zero-cost when unused)

- [ ] Add an optional `ScreenStateStore.statePublisher` under `#if canImport(Combine)`, bridging `@Observable` state changes to a Combine publisher for apps not yet on `Observation`.
- [ ] Add a regression test confirming the Combine bridge doesn't change the package's "dependency-free" framing — Combine is a system framework, not an external dependency — and document that distinction explicitly.
- [ ] Add a Demo app code snippet (or screen, if warranted) showing the Combine bridge consumed by an `ObservableObject`-based legacy screen.
- [ ] Add a DocC "Combine Interop" article documenting when to reach for the bridge vs. `@Observable` directly.
- [ ] Audit tvOS/watchOS/visionOS to confirm Combine's availability floor doesn't regress the package's existing platform minimums.

## Week 38 — Internationalization reach round 3

- [ ] Add Korean and Brazilian Portuguese localizations to `Localizable.xcstrings`.
- [ ] Add Italian and Turkish localizations.
- [ ] Add Hindi and Vietnamese localizations, auditing whether either needs a non-Latin font fallback consideration documented.
- [ ] Extend the multi-language Dynamic Type test (Week 24) to cover all newly added languages.
- [ ] Add a "Localization" DocC article update listing the now 14 shipped languages and reconfirming the longest-string guarantee still holds.

## Week 39 — Demo app depth round 3

- [ ] Add a Demo tab demonstrating the offline-first persistence hook (Week 33) with a visible "Restored from cache" indicator.
- [ ] Add a Demo app screen demonstrating the rate-limit/maintenance-mode error treatments (Week 35) via a toggle that simulates each status code.
- [ ] Add an XCUITest covering the new rate-limit/maintenance-mode Demo screen end-to-end.
- [ ] Confirm the existing Demo tabs actually run (not just build) under Mac Catalyst, fixing anything found.
- [ ] Re-record the Demo app GIF/README screenshot again now that the tab count has grown past the current recording.

## Week 40 — Release & supply-chain tooling

- [ ] Add a CI job that drafts a GitHub Release's notes from the `CHANGELOG.md` section matching the pushed tag, instead of writing release notes by hand.
- [ ] Add Sigstore/`cosign`-based signing of tagged release artifacts, documenting verification steps in `RELEASING.md`.
- [ ] Add a `.github/FUNDING.yml`, or document explicitly why one is being skipped if declined.
- [ ] Add a CI check confirming every annotated tag's message follows the `Highlights:`/breaking-change format established in Week 28.
- [ ] Add a "Supply Chain" section to `RELEASING.md` documenting the signing step and how a consumer verifies a release.

## Week 41 — Store composition for multi-source screens

- [ ] Add a store that merges two `ScreenStateStore`s into one derived `ScreenState<(A, B)>`, for screens needing two independent data sources to both succeed before showing content.
- [ ] Define its Empty/Loading/Error precedence rules explicitly (e.g. any source erroring wins over any source still loading) and document them.
- [ ] Add regression tests covering every combination of the two sources' states.
- [ ] Add a Demo app screen combining two stores (e.g. a profile + its settings) through the new composition helper.
- [ ] Add a DocC "Composing Multiple Stores" article documenting the precedence rules and when to reach for this vs. a single combined endpoint.

## Week 42 — Accessibility depth round 3

- [ ] Audit the default placeholders under Voice Control, confirming interactive elements (Retry, secondary action) have stable, speakable names.
- [ ] Audit the default placeholders under Assistive Access (iOS's simplified mode), fixing any icon/text scaling issue found.
- [ ] Document an Accessibility Inspector-driven manual audit process in CONTRIBUTING.md for contributors, even where it can't be fully automated in CI.
- [ ] Add a regression test confirming the Retry button's minimum hit-target size meets the 44×44pt guideline at every supported Dynamic Type size.
- [ ] Add an "Accessibility" DocC article update covering Voice Control and Assistive Access findings.

## Week 43 — Performance & footprint round 3

- [ ] Audit `ScreenStateStore`'s `Task` lifecycle for a memory leak under rapid repeated `load`/`cancel` cycles via Instruments, fixing anything found.
- [ ] Add a deterministic regression test for the multi-store composition helper's (Week 41) overhead versus manually observing both stores.
- [ ] Add a CI job tracking the Demo app's cold-launch time against a budget, as a proxy for the package's startup cost in a real app.
- [ ] Audit `ScreenAnalyticsService`'s event fan-out for an avoidable array copy per `track(_:)` call, fixing if found.
- [ ] Add a "Performance" DocC article update covering the new memory-leak audit process and the Demo app launch-time budget.

## Week 44 — Developer experience round 3

- [ ] Add a Swift macro generating the `ScreenStateStore` boilerplate for a given load function, reducing call-site ceremony for the common case.
- [ ] Add macro-expansion tests confirming the generated code matches what a hand-written store would produce.
- [ ] Add a DocC article introducing the macro, explicitly framed as sugar over the existing manual pattern, not a replacement for understanding it.
- [ ] Convert (or add) a Demo app screen to use the macro, as a real side-by-side comparison point.
- [ ] Audit the macro's diagnostics for a clear, actionable error message when misapplied (e.g. to a non-async function).

## Week 45 — Theming & visual depth round 3

- [ ] Audit whether the light-mode gradient contrast gap (filed under "Open findings") has a dark-mode equivalent worth fixing proactively.
- [ ] Add a Liquid Glass-aware material treatment for the default placeholders on OS versions that support it, falling back to the existing material elsewhere.
- [ ] Add a regression test confirming the fallback path still renders correctly below the new material's availability floor.
- [ ] Add a "Styling" DocC article update covering the new material treatment and its availability floor.
- [ ] Add a Demo app screen (or extend Poe Dameron's) previewing the new material treatment live.

## Week 46 — Community & docs round 3

- [ ] Add a "Comparison with hand-rolled state enums" DocC article, framed around migration ergonomics, cross-linked from "Adopting Incrementally."
- [ ] Add a glossary article defining Empty/Loading/Data/Error precisely, for contributors who find the terminology ambiguous at a glance.
- [ ] Seed a few "good first issue"-labeled starter issues reflecting genuinely small, well-scoped gaps from this roadmap's open findings.
- [ ] Add a `CITATION.cff` file, for academic or documentation contexts that want to cite the package formally.
- [ ] Cross-reference the new macro (Week 44) and store-composition (Week 41) articles from README's API reference table.

## Week 47 — Analytics depth round 2

- [ ] Add a sampling-rate parameter to `ScreenAnalyticsService` so a high-volume app can downsample tracked events without writing its own throttling tracker.
- [ ] Add a built-in `OSLogScreenAnalyticsTracker` using `os.Logger`, as a ready-made production-friendly alternative to `PrintScreenAnalyticsTracker`.
- [ ] Add a regression test confirming the sampling-rate parameter is deterministic and testable (seedable), not flaky.
- [ ] Add a DocC "Analytics" article update covering sampling and the new logger-based tracker.
- [ ] Add Demo app wiring showing `OSLogScreenAnalyticsTracker` attached alongside the existing print tracker.

## Week 48 — Platform & environment polish round 3

- [ ] Audit the default placeholders under an iPadOS external-display/AirPlay-mirrored scene, confirming layout doesn't assume the device's own screen size.
- [ ] Audit the default placeholders when a SwiftUI scene is resized live (iPadOS multitasking drag, macOS window resize), confirming no layout glitch during the transition itself.
- [ ] Add regression snapshot tests at a few additional intermediate widths between the existing compact/regular breakpoints, to catch a gap between them.
- [ ] Add a DocC note on the new intermediate-breakpoint guarantee.
- [ ] Audit `ROADMAP.md` itself for any "round N" item whose numbering has drifted out of sync with reality, and open a fresh planning batch once this backlog is running low again.

## Open findings awaiting a decision

Not a themed batch — standalone findings surfaced while implementing another item, each needing a call only the user can make before any code changes.

- [ ] (Found 2026-11-29, while adding a WCAG contrast CI check for Week 23) The default Empty/Loading gradient's `.systemYellow` stop measures a 1.51:1 contrast ratio against `.systemBackground` in light mode, and `.systemOrange` measures 2.31:1 — both fail even the lenient 3:1 WCAG "non-text" threshold for UI graphics, let alone the 4.5:1 text threshold. (`.systemPink`/the Error gradient's `.systemRed` are borderline: ~3.6:1, clears 3:1 but not 4.5:1.) These are formally exempt from WCAG 1.4.11 as purely decorative graphics (the title/message text already conveys the same information), and dark mode is comfortably fine across the board (5.96–14.87:1) — but it's a real, previously-undocumented gap in light mode specifically. Changing the product's signature pink/orange/yellow gradient is a branding decision, not something to decide unilaterally while adding an unrelated CI check — needs the user to choose: accept as formally-exempt-and-fine, darken the yellow/orange stops, or something else.
- [ ] (Found 2026-12-11, while adding the `isData`/`isError` Demo item for Week 25) `ScreenStatesDemoUITests.testKyloRenScreenSecondaryActionShowsCachedData` flakes roughly 1 run in 3 in isolation (confirmed across 5 standalone runs, unrelated to that session's Rey-only change — Kylo Ren's own files weren't touched), failing on "Expected a fact from CharacterFact.kyloRenSamples to appear after tapping \"Use Cached Data\"" — the UI doesn't always update within the test's 5s timeout after the tap. `useCachedData()`'s `reset(to:)` call is supposed to close exactly this kind of race (see its doc comment), so either the timeout is too tight under real device/CI load, or there's a narrower race the existing fix doesn't cover. Needs actual investigation (not a guess at a longer timeout) before a fix — filed here rather than silently patched over or ignored.
