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

    func makeIdea(option: String, twist: String?) -> ActivityItem {
        let parts = option.split(separator: "|", maxSplits: 1).map(String.init)
        let value = parts[0]
        let emoji = parts.count > 1 ? parts[1] : self.emoji
        let fill = { (text: String) in text.replacingOccurrences(of: "{x}", with: value) }
        let title = fill(self.title)
        var steps = self.steps.map(fill)
        if let twist { steps.append("Bonus twist: \(twist)") }
        return ActivityItem(
            id: StableID.uuid(for: "idea:\(title.lowercased())"),
            title: title,
            emoji: emoji,
            details: fill(details),
            category: category,
            duration: duration,
            difficulty: difficulty,
            instructions: steps,
            requiredItems: requiredItems.map(fill),
            source: .generated
        )
    }
}

/// Creates fresh activity ideas by combining templates and values, so the wheel never runs dry.
struct IdeaGenerator {
    var templates: [IdeaTemplate] = IdeaLibrary.templates
    var twists: [String] = IdeaLibrary.twists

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
            guard let template = pool.randomElement(using: &rng),
                  let option = template.options.randomElement(using: &rng) else { continue }
            let twist = Bool.random(using: &rng) ? twists.randomElement(using: &rng) : nil
            let idea = template.makeIdea(option: option, twist: twist)
            if seen.insert(idea.dedupeKey).inserted {
                results.append(idea)
            }
        }
        return results
    }
}
