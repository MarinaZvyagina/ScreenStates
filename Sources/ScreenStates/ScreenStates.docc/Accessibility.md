# Accessibility

Everything the default placeholders — and your own custom ones — get for free: VoiceOver, Reduce Motion, Increase Contrast, Dynamic Type, and stable identifiers for XCUITest.

## Overview

A placeholder is often the *only* thing on screen for a few hundred milliseconds, or the only thing a user with a slow connection sees for much longer than that — so it's worth it being as accessible as the real content it stands in for. The default `ScreenStateDefault{Empty,Loading,Error}View`/`UIView`s handle all of this out of the box; this article rounds up what they do and how a fully custom placeholder can match them.

## VoiceOver announcements

Each default placeholder announces its own appearance — `AccessibilityNotification.Announcement(_:).post()` in SwiftUI, `UIAccessibility.post(notification:.announcement, argument:)` in UIKit — so a screen settling into `.empty`, `.loading`, or `.error` is heard, not just seen.

``ScreenState/accessibilityAnnouncement`` exposes that same wording for any case, so a fully custom placeholder can announce transitions consistently instead of inventing its own text:

```swift
.onAppear {
    if let announcement = state.accessibilityAnnouncement {
        AccessibilityNotification.Announcement(announcement).post()
    }
}
```

It's `nil` for `.data` — your own content is what VoiceOver should read at that point — and, for `.empty`, it's the default "Nothing Here" text; announce your own custom title directly instead if your placeholder shows one, so VoiceOver matches what's on screen. See <doc:GettingStartedWithSwiftUI> and <doc:GettingStartedWithUIKit> for the full examples.

The Empty/Error placeholders' title also carries a heading trait — SwiftUI's `.accessibilityHeading(.unspecified)`, UIKit's `UIAccessibilityTraits.header` — so VoiceOver's rotor can jump straight to it the same way it would a section heading in your own content, without this reusable component forcing a specific level (`.h1`, `.h2`, …) that might clash with the surrounding screen's own heading hierarchy.

## Reduce Motion

The default Loading placeholder's ring spins via a repeating rotation animation — purely decorative, and exactly the kind of large, continuous motion Reduce Motion exists to suppress. `ScreenStateDefaultLoadingView` reads SwiftUI's `accessibilityReduceMotion` environment value; `ScreenStateDefaultLoadingUIView` reads `UIAccessibility.isReduceMotionEnabled` and also observes `UIAccessibility.reduceMotionStatusDidChangeNotification`, so an already-visible spinner responds immediately if the setting changes while on screen, not just on the next appearance. Either way, the ring stays static — still colorful, just not spinning — instead of disabling itself entirely, since a static ring still communicates "loading" on its own.

## Increase Contrast

All three default placeholders' gradient icons/ring respect Increase Contrast — SwiftUI's `colorSchemeContrast` environment value, UIKit's `UIAccessibility.isDarkerSystemColorsEnabled` (observed live the same way Reduce Motion is). A multi-stop gradient can dip below an acceptable contrast ratio in places a single flat color never does, so when Increase Contrast is on, every gradient is swapped for a solid `.label`/`.primary` tint instead.

## Contrast

Independent of whether Increase Contrast is on, the Empty/Error placeholders' title/message text (`.secondaryLabel` in UIKit, the SwiftUI equivalent) meets WCAG 2.1's AA text contrast ratio (4.5:1) against `.systemBackground`, in both light and dark mode — a regression test (`placeholderTextMeetsWCAGAAContrast`) computes the real ratio from resolved color components rather than hand-copied hex values, so a future change that swaps either color for something less accessible would be caught.

The decorative gradient icons are deliberately out of scope for that guarantee — WCAG 1.4.11 exempts a purely decorative graphic that doesn't convey information the surrounding text doesn't already, which is the case here (the icon illustrates "empty"/"error"; the title/message text already says so). Measuring the real gradient stops anyway surfaced a genuine gap worth knowing about: `.systemYellow` measures only a 1.51:1 ratio against `.systemBackground` in light mode, and `.systemOrange` 2.31:1 — both fail even the lenient 3:1 non-text threshold. Dark mode is comfortably fine throughout. Tracked in `ROADMAP.md`'s "Open findings awaiting a decision" section pending a call on whether to adjust those colors.

## Dynamic Type

The default Empty/Error placeholders' text scales with Dynamic Type: SwiftUI's `ScreenStateDefaultEmptyView`/`ErrorView` get this for free from `ContentUnavailableView`'s own text styles, and `ScreenStateDefaultEmptyUIView`/`ErrorUIView`'s labels use `UIFont.preferredFont(forTextStyle: .body, compatibleWith:)`. Both are covered up to the largest accessibility size by snapshot tests, so a regression that silently pins the text to a fixed size would be caught. The default Loading placeholder has no text at all — its ring is a fixed-size shape, unaffected by Dynamic Type by design.

## Identifiers for XCUITest

Every default placeholder exposes a stable `accessibilityIdentifier`, independent of any localized or custom text, so a UI test can assert which state is showing without string-matching:

| Identifier | Shown on |
|---|---|
| `screenStates.loading` | ``ScreenStateDefaultLoadingView``/``ScreenStateDefaultLoadingUIView`` |
| `screenStates.empty` | ``ScreenStateDefaultEmptyView``/``ScreenStateDefaultEmptyUIView`` |
| `screenStates.error` | ``ScreenStateDefaultErrorView``/``ScreenStateDefaultErrorUIView`` |
| `screenStates.error.retryButton` | The Retry button, when `onRetry` is given |
| `screenStates.error.secondaryActionButton` | The secondary action button, when `secondaryAction` is given |

These identifiers never leak into what VoiceOver actually speaks — `accessibilityIdentifier` and `accessibilityLabel` are deliberately separate on every default placeholder and button, confirmed by a regression test on the UIKit side (the SwiftUI side has no equivalent unit-testable accessibility tree in this package's test target, so it's covered by code review instead).

## See Also

- ``ScreenState``
- <doc:GettingStartedWithSwiftUI>
- <doc:GettingStartedWithUIKit>
