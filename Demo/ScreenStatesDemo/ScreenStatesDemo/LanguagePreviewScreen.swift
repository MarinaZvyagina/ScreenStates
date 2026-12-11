import ScreenStates
import SwiftUI

/// A fifth, settings-style demo screen: lets a person pick any of the
/// eight languages `Localizable.xcstrings` ships, and shows what the
/// Empty placeholder's built-in title actually looks like in that
/// language.
///
/// This exists to demonstrate a real constraint documented in the
/// Localization DocC article, not paper over it: SwiftUI's
/// `.environment(\.locale, _:)` has no effect on any of ScreenStates'
/// built-in placeholder strings, since each resolves once -- from the
/// process's actual current locale -- as an eagerly-evaluated
/// default-argument value at init time, before any environment modifier
/// further down the view tree can apply. The only real workaround (the
/// package's own test suite uses it too, see
/// `PlaceholderVisualTests.localizedNothingHereTitle(for:)`) is loading
/// the chosen language's `.lproj` sub-bundle directly and passing the
/// resolved string in explicitly. That only works for the Empty
/// placeholder's `title:` parameter, though -- the one override point
/// among the three default placeholders. `ScreenStateDefaultLoadingView`
/// has no visible text at all, and `ScreenStateDefaultErrorView` has no
/// title/Retry-text override point, only its message (and only via
/// `ScreenStateDisplayableError`). So this screen previews the Empty
/// title specifically, and says so, rather than overclaiming it can
/// retranslate every default placeholder live.
struct LanguagePreviewScreen: View {
    private static let languages: [(code: String, name: String)] = [
        ("en", "English"),
        ("ru", "Russian"),
        ("es", "Spanish"),
        ("fr", "French"),
        ("de", "German"),
        ("ja", "Japanese"),
        ("zh-Hans", "Simplified Chinese"),
        ("ar", "Arabic")
    ]

    @State private var selectedCode = "en"

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Language", selection: $selectedCode) {
                        ForEach(Self.languages, id: \.code) { language in
                            Text(language.name).tag(language.code)
                        }
                    }
                } footer: {
                    Text("Only the Empty placeholder's title is shown here, since it's the only one of the three default placeholders whose text can be overridden per-call -- Loading has no visible text, and Error's title/Retry text have no override point.")
                }

                Section("Live preview") {
                    ScreenStateDefaultEmptyView(title: Self.localizedNothingHereTitle(for: selectedCode))
                        .frame(maxWidth: .infinity)
                        .listRowBackground(Color.clear)
                }
            }
            .navigationTitle("Languages")
        }
    }

    /// Mirrors the package's own test suite's technique, adapted for an
    /// external app target: `Bundle.module` isn't accessible outside the
    /// package, so this locates the SPM-generated resource bundle at
    /// runtime instead, falling back to the English literal if it can't
    /// be found.
    private static func localizedNothingHereTitle(for languageCode: String) -> String {
        guard
            let resourceBundle = screenStatesResourceBundle(),
            let lprojURL = resourceBundle.url(forResource: languageCode, withExtension: "lproj"),
            let languageBundle = Bundle(url: lprojURL)
        else {
            return "Nothing Here"
        }
        return languageBundle.localizedString(forKey: "Nothing Here", value: nil, table: "Localizable")
    }

    /// SwiftPM names a resource-bearing target's generated bundle
    /// `<packageName>_<targetName>.bundle` -- `ScreenStates_ScreenStates`
    /// here. An app consuming the package as an external dependency
    /// (unlike the package's own test target, which gets `Bundle.module`
    /// for free) has to locate it itself. It usually lands directly in
    /// `Bundle.main`, but checking every loaded bundle/framework first
    /// for a nested copy is cheap insurance against a build configuration
    /// where it doesn't.
    private static func screenStatesResourceBundle() -> Bundle? {
        let bundleName = "ScreenStates_ScreenStates.bundle"
        if
            let url = Bundle.main.url(forResource: "ScreenStates_ScreenStates", withExtension: "bundle"),
            let bundle = Bundle(url: url)
        {
            return bundle
        }
        for candidate in Bundle.allBundles + Bundle.allFrameworks {
            if candidate.bundleURL.lastPathComponent == bundleName {
                return candidate
            }
            if
                let url = candidate.url(forResource: "ScreenStates_ScreenStates", withExtension: "bundle"),
                let nested = Bundle(url: url)
            {
                return nested
            }
        }
        return nil
    }
}

#Preview {
    LanguagePreviewScreen()
}
