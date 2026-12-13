import Foundation

/// A plain value snapshot of an activity.
///
/// The wheel, result and details screens all work with `ActivityItem` so they behave the same
/// whether the activity comes from the user's library or from the endless idea generator,
/// and so a history entry can still show its details after the original activity is deleted.
struct ActivityItem: Identifiable, Hashable, Codable {
    enum Source: Hashable, Codable {
        case library(UUID)
        case generated
    }

    var id: UUID
    var title: String
    var emoji: String
    var details: String
    var category: ActivityCategory
    var duration: Int
    var difficulty: Difficulty
    var instructions: [String]
    var requiredItems: [String]
    var source: Source

    init(
        id: UUID = UUID(),
        title: String,
        emoji: String,
        details: String,
        category: ActivityCategory,
        duration: Int,
        difficulty: Difficulty = .easy,
        instructions: [String] = [],
        requiredItems: [String] = [],
        source: Source = .generated
    ) {
        self.id = id
        self.title = title
        self.emoji = emoji
        self.details = details
        self.category = category
        self.duration = duration
        self.difficulty = difficulty
        self.instructions = instructions
        self.requiredItems = requiredItems
        self.source = source
    }

    /// "Movie Night 🍿"
    var displayTitle: String { emoji.isEmpty ? title : "\(title) \(emoji)" }

    /// Lower-cased title used to avoid showing the same idea twice.
    var dedupeKey: String { title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }

    var isGenerated: Bool {
        if case .generated = source { return true }
        return false
    }
}
