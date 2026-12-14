import Foundation

enum DurationText {
    /// 20 → "20 Min", 60 → "1 Hour", 90 → "1h 30m", 120 → "2 Hours"
    static func short(_ minutes: Int) -> String {
        guard minutes >= 60 else { return "\(max(minutes, 0)) Min" }
        let hours = minutes / 60
        let rest = minutes % 60
        if rest == 0 { return hours == 1 ? "1 Hour" : "\(hours) Hours" }
        return "\(hours)h \(rest)m"
    }

    /// 45 → "45 Minutes", 120 → "2 Hours"
    static func long(_ minutes: Int) -> String {
        guard minutes >= 60 else { return minutes == 1 ? "1 Minute" : "\(max(minutes, 0)) Minutes" }
        let hours = minutes / 60
        let rest = minutes % 60
        let hourText = hours == 1 ? "1 Hour" : "\(hours) Hours"
        return rest == 0 ? hourText : "\(hourText) \(rest) Minutes"
    }
}
