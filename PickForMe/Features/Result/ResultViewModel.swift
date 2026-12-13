import Foundation

struct ResultViewModel {
    let item: ActivityItem
    let historyID: UUID

    /// Up to three steps shown as the "mini mission".
    var miniMission: [String] {
        let steps = Array(item.instructions.prefix(3))
        return steps.isEmpty
            ? [String(localized: "Get ready"), String(localized: "Have fun"), String(localized: "Tell someone how it went!")]
            : steps
    }

    var durationText: String { DurationText.short(item.duration) }
}
