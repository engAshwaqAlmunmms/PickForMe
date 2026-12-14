import Foundation

/// Editable form state for adding or editing an activity, with validation.
struct ActivityDraft: Equatable {
    static let titleLimit = 40
    static let durationRange = 5...600

    var title = ""
    var details = ""
    var category: ActivityCategory = .atHome
    var duration = 30
    var difficulty: Difficulty = .easy
    var emoji = "✨"
    var instructions: [String] = [""]
    var requiredItemsText = ""

    init() {}

    /// Starts from the activity as the user sees it (in the current language).
    init(activity: Activity) {
        let item = activity.item
        title = item.title
        details = item.details
        category = item.category
        duration = item.duration
        difficulty = item.difficulty
        emoji = item.emoji
        instructions = item.instructions.isEmpty ? [""] : item.instructions
        requiredItemsText = item.requiredItems.joined(separator: ", ")
    }

    var trimmedTitle: String { title.trimmingCharacters(in: .whitespacesAndNewlines) }

    var cleanInstructions: [String] {
        instructions
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    var cleanRequiredItems: [String] {
        requiredItemsText
            .split(whereSeparator: { $0 == "," || $0 == "\n" || $0 == "،" })
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    /// Problems that block saving. Empty means the draft can be saved.
    func validationErrors(existingTitles: Set<String> = []) -> [String] {
        var errors: [String] = []
        if trimmedTitle.isEmpty {
            errors.append(String(localized: "Give your activity a name."))
        } else if trimmedTitle.count > Self.titleLimit {
            errors.append(String(localized: "Keep the name under \(Self.titleLimit) characters."))
        } else if existingTitles.contains(trimmedTitle.lowercased()) {
            errors.append(String(localized: "You already have an activity with this name."))
        }
        if !Self.isSingleEmoji(emoji) {
            errors.append(String(localized: "Pick one emoji."))
        }
        if !Self.durationRange.contains(duration) {
            errors.append(String(localized: "Duration must be between \(Self.durationRange.lowerBound) and \(Self.durationRange.upperBound) minutes."))
        }
        if cleanInstructions.isEmpty {
            errors.append(String(localized: "Add at least one step."))
        }
        return errors
    }

    func isValid(existingTitles: Set<String> = []) -> Bool {
        validationErrors(existingTitles: existingTitles).isEmpty
    }

    func apply(to activity: Activity) {
        activity.title = trimmedTitle
        activity.details = details.trimmingCharacters(in: .whitespacesAndNewlines)
        activity.category = category
        activity.duration = duration
        activity.difficulty = difficulty
        activity.emoji = emoji
        activity.instructions = cleanInstructions
        activity.requiredItems = cleanRequiredItems
        activity.isUserEdited = true
    }

    func makeActivity() -> Activity {
        let activity = Activity(title: "", details: "", category: category, duration: duration, emoji: emoji)
        apply(to: activity)
        return activity
    }

    /// True for exactly one emoji character (including ones built from several scalars, like 👩‍🍳).
    static func isSingleEmoji(_ text: String) -> Bool {
        guard text.count == 1, let character = text.first else { return false }
        return character.unicodeScalars.contains { scalar in
            scalar.properties.isEmojiPresentation
                || (scalar.properties.isEmoji && scalar.value > 0x238C)
        }
    }
}
