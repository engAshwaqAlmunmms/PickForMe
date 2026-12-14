import Foundation
import SwiftData

/// Creates the SwiftData container and seeds the default activities exactly once.
@MainActor
enum PersistenceManager {
    static let schema = Schema([Activity.self, ActivityHistory.self])
    static let didSeedKey = "PickForMe.didSeedDefaultActivities.v1"

    static func makeContainer(inMemory: Bool = false) -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        do {
            let container = try ModelContainer(for: schema, configurations: [configuration])
            seedIfNeeded(context: container.mainContext)
            return container
        } catch {
            fatalError("Could not create the SwiftData container: \(error)")
        }
    }

    /// Inserts the default activities on first launch only.
    ///
    /// A flag in `UserDefaults` remembers that seeding happened, so activities the user
    /// deletes on purpose do not come back on the next launch.
    static func seedIfNeeded(
        context: ModelContext,
        defaults: UserDefaults = .standard,
        bundle: Bundle = .main
    ) {
        guard !defaults.bool(forKey: didSeedKey) else { return }
        // Safety net: if the store already has activities (e.g. restored from a backup),
        // do not insert duplicates.
        let existing = (try? context.fetchCount(FetchDescriptor<Activity>())) ?? 0
        if existing == 0 {
            do {
                let seeds = try SeedLibrary.load(from: bundle)
                insert(seeds, into: context)
                try context.save()
            } catch {
                assertionFailure("Seeding failed: \(error)")
                return
            }
        }
        defaults.set(true, forKey: didSeedKey)
    }

    /// Re-adds any default activity that is missing (matched by `seedKey`).
    /// Returns how many activities were restored.
    @discardableResult
    static func restoreMissingDefaults(context: ModelContext, bundle: Bundle = .main) throws -> Int {
        let seeds = try SeedLibrary.load(from: bundle)
        let current = try context.fetch(FetchDescriptor<Activity>())
        let existingKeys = Set(current.compactMap(\.seedKey))
        let missing = seeds.filter { !existingKeys.contains($0.seedKey) }
        insert(missing, into: context)
        try context.save()
        return missing.count
    }

    static func insert(_ seeds: [SeedActivity], into context: ModelContext) {
        for seed in seeds {
            context.insert(Activity(
                title: seed.title,
                details: seed.description,
                category: seed.category,
                duration: seed.duration,
                emoji: seed.emoji,
                instructions: seed.instructions,
                requiredItems: seed.requiredItems,
                difficulty: seed.difficulty,
                seedKey: seed.seedKey
            ))
        }
    }
}
