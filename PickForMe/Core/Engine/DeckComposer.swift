import Foundation

/// Builds the set of activities shown on the wheel for one round.
///
/// Rules:
/// - At most `maxSegments` segments, and never the same activity twice.
/// - Activities that were picked recently go to the back of the line.
/// - Surprise Me gives both categories the same number of slots.
/// - Activities that are already on the wheel (`keeping`) stay where they are, so editing
///   an activity updates the wheel without reshuffling it.
/// - With an `IdeaGenerator`, about a quarter of the slots are brand-new generated ideas,
///   and generated ideas also fill in whenever the library is too small.
struct DeckComposer {
    var maxSegments: Int = 8
    /// When set, generated ideas are mixed in and fill any gaps, so the wheel never runs dry.
    var ideas: IdeaGenerator?
    /// Share of each category's slots reserved for generated ideas when `ideas` is set.
    var ideaShare: Double = 0.25

    func compose<R: RandomNumberGenerator>(
        mode: SpinMode,
        library: [ActivityItem],
        recentKeys: Set<String> = [],
        keeping: [ActivityItem] = [],
        using rng: inout R
    ) -> [ActivityItem] {
        let categories = mode.categories
        var used = Set<String>()
        var kept: [ActivityItem] = []
        for item in keeping where categories.contains(item.category) && kept.count < maxSegments {
            if used.insert(item.dedupeKey).inserted { kept.append(item) }
        }

        var added: [ActivityItem] = []
        var leftovers: [ActivityItem] = []
        let quotas = Self.quotas(total: maxSegments, parts: categories.count)

        for (category, quota) in zip(categories, quotas) {
            let alreadyThere = kept.filter { $0.category == category }.count
            let open = max(quota - alreadyThere, 0)
            let ideaSlots = ideas == nil ? 0 : min(Int((Double(quota) * ideaShare).rounded()), open)
            var remaining = open - ideaSlots
            let pool = library.filter { $0.category == category }
            for item in Self.prioritized(pool, recentKeys: recentKeys, using: &rng) {
                guard !used.contains(item.dedupeKey) else { continue }
                if remaining > 0 {
                    used.insert(item.dedupeKey)
                    added.append(item)
                    remaining -= 1
                } else {
                    leftovers.append(item)
                }
            }
            if let ideas {
                // Reserved idea slots, plus any slots the library could not fill.
                let fresh = ideas.ideas(count: ideaSlots + remaining, category: category, excluding: used.union(recentKeys), using: &rng)
                for idea in fresh where used.insert(idea.dedupeKey).inserted {
                    added.append(idea)
                }
            }
        }

        // If one category ran short (e.g. Surprise Me with few Go Out activities), fill from the other.
        leftovers.shuffle(using: &rng)
        for item in leftovers where kept.count + added.count < maxSegments {
            if used.insert(item.dedupeKey).inserted { added.append(item) }
        }

        added.shuffle(using: &rng)
        return Array((kept + added).prefix(maxSegments))
    }

    /// Splits `total` slots as evenly as possible, e.g. 8 into 2 parts → [4, 4].
    static func quotas(total: Int, parts: Int) -> [Int] {
        guard parts > 0 else { return [] }
        let base = total / parts
        let extra = total % parts
        return (0..<parts).map { base + ($0 < extra ? 1 : 0) }
    }

    /// Fresh activities first (shuffled), then recently picked ones (shuffled).
    static func prioritized<R: RandomNumberGenerator>(
        _ pool: [ActivityItem],
        recentKeys: Set<String>,
        using rng: inout R
    ) -> [ActivityItem] {
        var fresh = pool.filter { !recentKeys.contains($0.dedupeKey) }
        var recent = pool.filter { recentKeys.contains($0.dedupeKey) }
        fresh.shuffle(using: &rng)
        recent.shuffle(using: &rng)
        return fresh + recent
    }
}
