import Foundation
import SwiftData

/// An activity stored in the user's library (default or user-created).
@Model
final class Activity {
    @Attribute(.unique) var id: UUID
    var title: String
    /// Named `details` because `description` clashes with `CustomStringConvertible`.
    var details: String
    var categoryRaw: String
    var duration: Int
    var emoji: String
    var isEnabled: Bool
    var instructions: [String]
    var requiredItems: [String]
    var difficultyRaw: String
    /// Stable key for default activities (nil for user-created ones).
    var seedKey: String?
    var createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        details: String,
        category: ActivityCategory,
        duration: Int,
        emoji: String,
        isEnabled: Bool = true,
        instructions: [String] = [],
        requiredItems: [String] = [],
        difficulty: Difficulty = .easy,
        seedKey: String? = nil,
        createdAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.details = details
        self.categoryRaw = category.rawValue
        self.duration = duration
        self.emoji = emoji
        self.isEnabled = isEnabled
        self.instructions = instructions
        self.requiredItems = requiredItems
        self.difficultyRaw = difficulty.rawValue
        self.seedKey = seedKey
        self.createdAt = createdAt
    }

    var category: ActivityCategory {
        get { ActivityCategory(rawValue: categoryRaw) ?? .atHome }
        set { categoryRaw = newValue.rawValue }
    }

    var difficulty: Difficulty {
        get { Difficulty(rawValue: difficultyRaw) ?? .easy }
        set { difficultyRaw = newValue.rawValue }
    }

    var isCustom: Bool { seedKey == nil }

    var item: ActivityItem {
        ActivityItem(
            id: id,
            title: title,
            emoji: emoji,
            details: details,
            category: category,
            duration: duration,
            difficulty: difficulty,
            instructions: instructions,
            requiredItems: requiredItems,
            source: .library(id)
        )
    }
}
