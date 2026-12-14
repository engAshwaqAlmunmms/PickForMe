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
    /// Kept so existing stores still open. The app no longer turns activities off:
    /// every activity in the library is on the wheel.
    var isEnabled: Bool
    var instructions: [String]
    var requiredItems: [String]
    var difficultyRaw: String
    /// Stable key for default activities (nil for user-created ones).
    var seedKey: String?
    /// True once the user edits the activity. Edited text is shown as written,
    /// instead of the built-in translation.
    var isUserEdited: Bool = false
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

    /// The activity in the app's current language.
    var item: ActivityItem { item(language: AppLanguage.current) }

    func item(language: String) -> ActivityItem {
        var result = ActivityItem(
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
        if !isUserEdited, let seedKey, let translation = SeedLibrary.translation(for: seedKey, language: language) {
            result.title = translation.title
            result.details = translation.description
            result.instructions = translation.instructions
            result.requiredItems = translation.requiredItems
        }
        return result
    }
}
