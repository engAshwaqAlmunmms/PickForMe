import Foundation
import SwiftData

/// One spin result. It stores a full snapshot of the activity, so the history
/// stays correct even if the original activity is edited or deleted later.
@Model
final class ActivityHistory {
    @Attribute(.unique) var id: UUID
    /// The library activity's id (or the generated idea's id).
    var activityID: UUID
    var activityTitle: String
    var activityEmoji: String
    var activityDetails: String
    var categoryRaw: String
    var duration: Int
    var difficultyRaw: String
    var instructions: [String]
    var requiredItems: [String]
    var wasGenerated: Bool
    var selectedAt: Date
    var isCompleted: Bool
    var completedAt: Date?

    init(item: ActivityItem, selectedAt: Date = .now) {
        self.id = UUID()
        self.activityID = item.id
        self.activityTitle = item.title
        self.activityEmoji = item.emoji
        self.activityDetails = item.details
        self.categoryRaw = item.category.rawValue
        self.duration = item.duration
        self.difficultyRaw = item.difficulty.rawValue
        self.instructions = item.instructions
        self.requiredItems = item.requiredItems
        self.wasGenerated = item.isGenerated
        self.selectedAt = selectedAt
        self.isCompleted = false
        self.completedAt = nil
    }

    var category: ActivityCategory { ActivityCategory(rawValue: categoryRaw) ?? .atHome }

    func markCompleted(at date: Date = .now) {
        isCompleted = true
        completedAt = date
    }

    var item: ActivityItem {
        ActivityItem(
            id: activityID,
            title: activityTitle,
            emoji: activityEmoji,
            details: activityDetails,
            category: category,
            duration: duration,
            difficulty: Difficulty(rawValue: difficultyRaw) ?? .easy,
            instructions: instructions,
            requiredItems: requiredItems,
            source: wasGenerated ? .generated : .library(activityID)
        )
    }
}
