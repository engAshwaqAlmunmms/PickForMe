import Foundation

/// The language the app is currently shown in. It follows the phone, or the
/// per-app language the user picked in iOS Settings.
enum AppLanguage {
    static let arabic = "ar"
    static let english = "en"

    static var current: String {
        let preferred = Bundle.main.preferredLocalizations.first ?? english
        return preferred.hasPrefix(arabic) ? arabic : english
    }

    static var isArabic: Bool { current == arabic }

    /// The name of the current language, written in that language.
    static var displayName: String {
        isArabic ? "العربية" : "English"
    }
}
