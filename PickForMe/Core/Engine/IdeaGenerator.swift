import Foundation

/// One recipe for endless ideas, e.g. "Cook a {x} Dish" × [Italian, Korean, …].
struct IdeaTemplate {
    let category: ActivityCategory
    let emoji: String
    let title: String
    let details: String
    let steps: [String]
    let requiredItems: [String]
    let duration: Int
    let difficulty: Difficulty
    /// Values for `{x}`. Optionally `"Value|🙂"` to use a specific emoji for that value.
    let options: [String]

    /// Builds one idea. The ID comes from the English title, so the same idea keeps
    /// the same identity in every language.
    func makeIdea(optionIndex: Int, twistIndex: Int? = nil, language: String = AppLanguage.english) -> ActivityItem {
        let parts = options[optionIndex].split(separator: "|", maxSplits: 1).map(String.init)
        let englishValue = parts[0]
        let emoji = parts.count > 1 ? parts[1] : self.emoji
        let englishTitle = title.replacingOccurrences(of: "{x}", with: englishValue)

        var text = (title: title, details: details, steps: steps, items: requiredItems, value: englishValue)
        var twists = IdeaLibrary.twists
        var bonusPrefix = "Bonus twist: "
        if language == AppLanguage.arabic,
           let arabic = IdeaLibrary.arabic[title],
           arabic.options.indices.contains(optionIndex) {
            text = (arabic.title, arabic.details, arabic.steps, arabic.requiredItems, arabic.options[optionIndex])
            twists = IdeaLibrary.arabicTwists
            bonusPrefix = "تحدٍّ إضافي: "
        }

        let fill = { (pattern: String) in pattern.replacingOccurrences(of: "{x}", with: text.value) }
        var instructions = text.steps.map(fill)
        if let twistIndex, twists.indices.contains(twistIndex) {
            instructions.append(bonusPrefix + twists[twistIndex])
        }
        return ActivityItem(
            id: StableID.uuid(for: "idea:\(englishTitle.lowercased())"),
            title: fill(text.title),
            emoji: emoji,
            details: fill(text.details),
            category: category,
            duration: duration,
            difficulty: difficulty,
            instructions: instructions,
            requiredItems: text.items.map(fill),
            source: .generated
        )
    }
}

/// Creates fresh activity ideas by combining templates and values, so the wheel never runs dry.
struct IdeaGenerator {
    var templates: [IdeaTemplate] = IdeaLibrary.templates
    /// Language of the generated text.
    var language: String = AppLanguage.current

    /// Number of distinct ideas this generator can make for a category.
    func combinationCount(for category: ActivityCategory) -> Int {
        templates.filter { $0.category == category }.reduce(0) { $0 + $1.options.count }
    }

    /// Up to `count` new ideas whose titles are not in `excluding`.
    func ideas<R: RandomNumberGenerator>(
        count: Int,
        category: ActivityCategory,
        excluding: Set<String> = [],
        using rng: inout R
    ) -> [ActivityItem] {
        let pool = templates.filter { $0.category == category }
        guard count > 0, !pool.isEmpty else { return [] }
        var results: [ActivityItem] = []
        var seen = excluding
        var attempts = 0
        while results.count < count && attempts < count * 40 {
            attempts += 1
            guard let template = pool.randomElement(using: &rng), !template.options.isEmpty else { continue }
            let optionIndex = Int.random(in: template.options.indices, using: &rng)
            let twistIndex = Bool.random(using: &rng) ? Int.random(in: IdeaLibrary.twists.indices, using: &rng) : nil
            let idea = template.makeIdea(optionIndex: optionIndex, twistIndex: twistIndex, language: language)
            if seen.insert(idea.dedupeKey).inserted {
                results.append(idea)
            }
        }
        return results
    }
}
