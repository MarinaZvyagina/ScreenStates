# ScreenStates Demo

<p align="center">
  <img src="Media/demo.gif" alt="ScreenStates demo: five screens (Rey, Kylo Ren, Finn, Poe, and a Languages settings screen) cycling through Loading, Empty, Data, and Error, with the Poe screen themed in a solid indigo tint" width="340">
</p>

A runnable iOS app showing the library on five screens, built with two
different paradigms — and, since a plain "Articles" list is a bit dry,
themed around *Star Wars* characters instead:

- **Rey Skywalker** — SwiftUI, using `ScreenStateStore` + `ScreenStateView`,
  listing facts about her with a golden-lightsaber accent. Its toolbar also
  shows a realistic conditional-UI spot for `isData`/`isError`: a status
  dot (green checkmark while `store.state.isData`, red warning while
  `store.state.isError`, hidden otherwise) that stays visible across every
  state, since it sits on the surrounding `NavigationStack` rather than
  inside the content `ScreenStateView` swaps.
- **Kylo Ren** — UIKit, using `ScreenStateStore` + `ScreenStateContainerView`,
  wrapped for the tab bar with `UIViewControllerRepresentable`, with a
  red-lightsaber accent. Its Error placeholder also wires up
  `secondaryAction`: a "Use Cached Data" button that shows sample facts
  directly instead of retrying the network. Its content view is a
  `UIScrollView`, so it also exercises `pullToRefresh`, calling
  `refreshCollection(_:)` to keep the existing facts on screen while
  refetching.
- **Finn** — SwiftUI, same as Rey but driven by `loadNextPage(_:)` instead
  of a single `loadCollection(_:)`: it fetches one page of facts at a
  time, showing a spinner at the bottom of the list (`isLoadingNextPage`)
  while the next page is in flight.
- **Poe Dameron** — UIKit, like Kylo Ren, but built on the
  `ScreenStateViewController` base class instead of wiring
  `ScreenStateContainerView` by hand — the boilerplate that class exists to
  remove. Also the one screen exercising `ScreenStatesThemeTrait`: a solid
  indigo tint (`view.traitOverrides.screenStatesTheme = ScreenStatesTheme(tint:
  .indigo)`) replaces the default gradient on all three of its placeholders.
- **Languages** — SwiftUI, a settings-style screen with no character and
  nothing to auto-cycle: a `Picker` over all eight languages
  `Localizable.xcstrings` ships, with a live preview of the Empty
  placeholder's built-in title in the selected language. Demonstrates (and
  honestly documents in its own UI) a real constraint from the
  Localization DocC article: `.environment(\.locale, _:)` has no effect on
  any built-in placeholder string, so the preview instead loads the
  chosen language's `.lproj` sub-bundle directly, the same technique the
  package's own test suite uses — only the Empty placeholder's `title:`
  is actually overridable this way; Loading has no visible text, and
  Error's title/Retry text have no override point.

No character artwork is used anywhere on any screen — just SF Symbols and
text, to stay clear of Lucasfilm/Disney-owned imagery.

Rey, Kylo Ren, and Poe call a simulated, flaky `ReyFactsService` /
`KyloRenFactsService` / `PoeFactsService` through the library's real
`loadCollection(_:)` API every couple of seconds, so opening any of those
tabs cycles through **Loading → Empty → Data → Error → Data** entirely on
its own — no backend required. The Retry button on the Error placeholder
calls the exact same reload path. Finn's `FinnFactsService` instead serves
one page at a time; its tab auto-paginates through all of them, then
starts over. The app also switches between all five tabs on its own every
6 seconds, so the whole thing is watchable hands-off — which is how the
GIF above was recorded, one full tab rotation captured via
`xcrun simctl io <udid> recordVideo` and converted with `ffmpeg`.

## Running it

Open `ScreenStatesDemo.xcodeproj` in Xcode and run the `ScreenStatesDemo`
scheme on any iOS 17+ simulator or device. It depends on the `ScreenStates`
package one directory up via a local Swift Package reference — no external
dependencies to fetch.

## UI tests

`ScreenStatesDemoUITests` drives the real, built app through all four
`ScreenState` cases — an integration-level check the package's own unit
suite can't give you, since that suite never assembles `ScreenStateStore`
and the default placeholders into a real screen inside a real app. It
rides the Rey tab's real auto-cycle rather than forcing a state, polling
for all four to occur at least once within one generous window instead of
assuming a strict order (launch/warm-up time before the test starts
polling is real but unpredictable) — the same test also confirms the
toolbar's `isData`/`isError` status indicator appears at the right points
in that cycle; the Poe tab's test rides the same polling strategy, since
`PoeFactsService` cycles the same way. A third test drives the Kylo Ren
tab's deterministic first-call error and taps its "Use Cached Data"
button, asserting the sample data it shows. A fourth switches the
Languages tab's picker to Russian and asserts the real Cyrillic
translation appears in the live preview -- proving the resource bundle
lookup actually resolves a translation, not silently falling back to the
English literal (which would look identical to a correct English
selection). Run all four as part of the `ScreenStatesDemo` scheme's test
action:

```sh
UDID=$(xcrun simctl list devices available -j | jq -r '[.devices[][] | select(.name | test("iPhone"))][0].udid')
xcodebuild test -project ScreenStatesDemo.xcodeproj -scheme ScreenStatesDemo -destination "platform=iOS Simulator,id=$UDID"
```

Launching with the `-UITesting` argument (which the test does for you)
disables the app's own hands-off auto-tab-switching, so the test isn't
carried away from the tab it's watching mid-cycle.

## Regenerating the project

The `.xcodeproj` is checked in for convenience, but it's generated from
[`project.yml`](project.yml) with [XcodeGen](https://github.com/yonaskolb/XcodeGen):

```sh
brew install xcodegen   # if you don't have it
cd Demo/ScreenStatesDemo
xcodegen generate
```
