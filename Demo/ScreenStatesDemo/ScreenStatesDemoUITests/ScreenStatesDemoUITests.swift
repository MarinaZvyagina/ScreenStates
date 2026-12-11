import XCTest

/// Drives the real app through all four `ScreenState` cases end-to-end,
/// catching an integration regression (wrong view wired up, a state
/// transition that never fires, an identifier that silently stops being
/// applied) the package's own unit suite can't: that suite exercises
/// `ScreenStateStore` and the default placeholders in isolation, never the
/// two actually assembled into a real screen inside a real app.
///
/// The Rey tab's `ReyFactsService` cycles deterministically by call count
/// (`callCount % 4`): empty, then a full data set, then an error, then a
/// smaller data set, then repeats — see `DemoServices.swift`. This test
/// rides that real cycle rather than taking any shortcut to force a
/// state, but doesn't assume which point in the cycle it happens to catch
/// first: app launch/warm-up time before the test starts polling is real
/// but unpredictable, and the cycle has already been running since
/// `ReyScreen` appeared regardless. So this polls for all four states to
/// each occur at least once within one generous window, instead of
/// asserting a strict order tied to assuming it's seeing callCount == 1.
///
/// `-UITesting` disables the app's own hands-off auto-tab-switching (see
/// `ScreenStatesDemoApp.autoSwitchTabs()`), which would otherwise carry
/// the test away from the Rey tab mid-cycle.
///
/// Also confirms the toolbar status indicator (`ReyScreen.statusIndicator`,
/// the demo's conditional-UI spot for `isData`/`isError`): the green
/// checkmark (`rey.status.data`) should appear at some point during the
/// data states, and the red warning (`rey.status.error`) during the error
/// state, riding the same generous polling window as the four placeholder
/// states above rather than a separate app launch.
final class ScreenStatesDemoUITests: XCTestCase {
    func testReyScreenCyclesThroughAllFourStates() {
        let app = XCUIApplication()
        app.launchArguments = ["UITesting"]
        app.launch()

        app.tabBars.buttons["Rey"].tap()

        var seenLoading = false
        var seenEmpty = false
        var seenError = false
        var seenData = false
        var seenStatusData = false
        var seenStatusError = false

        // One full cycle (loading + empty/data/error, four times over) is
        // well under 15 seconds; this covers more than one full cycle so
        // a slow start before the test begins polling can't cost a state.
        let deadline = Date().addingTimeInterval(20)
        while Date() < deadline, !(seenLoading && seenEmpty && seenError && seenData && seenStatusData && seenStatusError) {
            if app.descendants(matching: .any)["screenStates.loading"].exists {
                seenLoading = true
            }
            if app.descendants(matching: .any)["screenStates.empty"].exists {
                seenEmpty = true
            }
            if app.descendants(matching: .any)["screenStates.error"].exists {
                seenError = true
            }
            if app.staticTexts["Grew up scavenging starship wreckage on the desert world of Jakku."].exists {
                seenData = true
            }
            if app.descendants(matching: .any)["rey.status.data"].exists {
                seenStatusData = true
            }
            if app.descendants(matching: .any)["rey.status.error"].exists {
                seenStatusError = true
            }
            Thread.sleep(forTimeInterval: 0.2)
        }

        XCTAssertTrue(seenLoading, "Expected the Loading placeholder to appear at some point in the cycle")
        XCTAssertTrue(seenEmpty, "Expected the Empty placeholder to appear at some point in the cycle")
        XCTAssertTrue(seenError, "Expected the Error placeholder to appear at some point in the cycle")
        XCTAssertTrue(seenData, "Expected a fact from the sample set to appear at some point in the cycle")
        XCTAssertTrue(seenStatusData, "Expected the toolbar's green isData status indicator to appear at some point in the cycle")
        XCTAssertTrue(seenStatusError, "Expected the toolbar's red isError status indicator to appear at some point in the cycle")
    }

    /// The Kylo Ren tab's `KyloRenFactsService.fetchFacts()` throws on every
    /// `callCount % 4 == 1` call — including the very first, right after
    /// the tab appears — so the Error placeholder with its
    /// `secondaryAction` ("Use Cached Data") button is reliably the first
    /// thing this test sees, with no need to ride out a longer cycle like
    /// `testReyScreenCyclesThroughAllFourStates` does.
    ///
    /// Tapping that button is `KyloRenViewController.useCachedData()`'s
    /// job: it calls `store.reset(to: .data(CharacterFact.kyloRenSamples))`
    /// directly, bypassing the network entirely, which this test confirms
    /// end-to-end by asserting a known sample fact appears.
    func testKyloRenScreenSecondaryActionShowsCachedData() {
        let app = XCUIApplication()
        app.launchArguments = ["UITesting"]
        app.launch()

        app.tabBars.buttons["Kylo Ren"].tap()

        let secondaryActionButton = app.descendants(matching: .any)["screenStates.error.secondaryActionButton"]
        XCTAssertTrue(secondaryActionButton.waitForExistence(timeout: 10), "Expected the Error placeholder's secondary action button to appear")

        secondaryActionButton.tap()

        let cachedFact = app.staticTexts["Born Ben Solo, son of Han Solo and Leia Organa."]
        XCTAssertTrue(cachedFact.waitForExistence(timeout: 5), "Expected a fact from CharacterFact.kyloRenSamples to appear after tapping \"Use Cached Data\"")
    }

    /// The Poe tab (`PoeViewController`, built on ``ScreenStateViewController``
    /// instead of wiring `ScreenStateContainerView` by hand like Kylo Ren
    /// does) exists mainly to exercise `ScreenStatesThemeTrait` -- that
    /// part is a solid-indigo tint on the default placeholders, confirmed
    /// visually, not something this text-only XCUITest suite can assert on
    /// (same limitation as the tint colors Rey/Kylo Ren already have,
    /// neither of which is asserted on here either). What this test does
    /// confirm end-to-end is that the screen itself is wired correctly:
    /// `PoeFactsService.fetchFacts()` cycles deterministically by call
    /// count exactly like `ReyFactsService` does, so the same
    /// generous-window polling strategy applies.
    func testPoeScreenCyclesThroughAllFourStates() {
        let app = XCUIApplication()
        app.launchArguments = ["UITesting"]
        app.launch()

        app.tabBars.buttons["Poe"].tap()

        var seenLoading = false
        var seenEmpty = false
        var seenError = false
        var seenData = false

        let deadline = Date().addingTimeInterval(20)
        while Date() < deadline, !(seenLoading && seenEmpty && seenError && seenData) {
            if app.descendants(matching: .any)["screenStates.loading"].exists {
                seenLoading = true
            }
            if app.descendants(matching: .any)["screenStates.empty"].exists {
                seenEmpty = true
            }
            if app.descendants(matching: .any)["screenStates.error"].exists {
                seenError = true
            }
            if app.staticTexts["A daring X-wing pilot and decorated Resistance officer."].exists {
                seenData = true
            }
            Thread.sleep(forTimeInterval: 0.2)
        }

        XCTAssertTrue(seenLoading, "Expected the Loading placeholder to appear at some point in the cycle")
        XCTAssertTrue(seenEmpty, "Expected the Empty placeholder to appear at some point in the cycle")
        XCTAssertTrue(seenError, "Expected the Error placeholder to appear at some point in the cycle")
        XCTAssertTrue(seenData, "Expected a fact from the sample set to appear at some point in the cycle")
    }

    /// `LanguagePreviewScreen` locates the `ScreenStates` resource bundle
    /// at runtime (`Bundle.module` isn't accessible from an external app
    /// target) to resolve a translated title for its live preview. This
    /// is the one piece of that screen that can silently fail without
    /// looking broken -- a bad bundle lookup falls back to the English
    /// literal, which looks identical to a correctly-resolved English
    /// selection. Switching to Russian and asserting the real Cyrillic
    /// translation appears is what actually proves the lookup works,
    /// rather than quietly always showing the English fallback.
    func testLanguagePreviewScreenShowsLocalizedTitleForSelectedLanguage() {
        let app = XCUIApplication()
        app.launchArguments = ["UITesting"]
        app.launch()

        app.tabBars.buttons["Languages"].tap()

        XCTAssertTrue(app.staticTexts["Nothing Here"].waitForExistence(timeout: 5), "Expected the English title by default")

        app.buttons["Language, English"].tap()
        app.buttons["Russian"].tap()

        let russianTitle = app.staticTexts["Ничего нет"]
        XCTAssertTrue(russianTitle.waitForExistence(timeout: 5), "Expected the live preview to show the real Russian translation after selecting Russian, not a silently-failed English fallback")
    }
}
