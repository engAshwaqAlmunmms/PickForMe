import Foundation

/// Durations written the way the user's language writes them
/// (e.g. "1 hr, 30 min" in English, "ساعة واحدة و٣٠ دقيقة" in Arabic).
enum DurationText {
    /// Compact form for chips: "20 min", "2 hr".
    static func short(_ minutes: Int, locale: Locale = .autoupdatingCurrent) -> String {
        format(minutes, style: .short, locale: locale)
    }

    /// Full form for details: "45 minutes", "2 hours".
    static func long(_ minutes: Int, locale: Locale = .autoupdatingCurrent) -> String {
        format(minutes, style: .full, locale: locale)
    }

    private static func format(_ minutes: Int, style: DateComponentsFormatter.UnitsStyle, locale: Locale) -> String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.hour, .minute]
        formatter.unitsStyle = style
        formatter.zeroFormattingBehavior = .dropAll
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        formatter.calendar = calendar
        let safeMinutes = max(minutes, 1)
        return formatter.string(from: TimeInterval(safeMinutes * 60)) ?? "\(safeMinutes)"
    }
}
