#if DEBUG
import SwiftData
import SwiftUI

/// Debug-only launch modes used to take screenshots of each screen.
///
/// Launch with `-demoScreen <home|wheel|result|details|history|manage>`.
/// Demo launches use an in-memory store with sample history, so real data is never touched.
@MainActor
enum DemoMode {
    static var screen: String? {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: "-demoScreen"), arguments.indices.contains(index + 1) else { return nil }
        return arguments[index + 1]
    }

    static func prepare(container: ModelContainer, coordinator: AppCoordinator) {
        guard let screen else { return }
        let context = container.mainContext
        if (try? context.fetchCount(FetchDescriptor<Activity>())) == 0, let seeds = try? SeedLibrary.load() {
            PersistenceManager.insert(seeds, into: context)
        }
        let activities = (try? context.fetch(FetchDescriptor<Activity>(sortBy: [SortDescriptor(\.title)]))) ?? []
        let byKey = Dictionary(activities.compactMap { a in a.seedKey.map { ($0, a) } }, uniquingKeysWith: { first, _ in first })

        // Sample history across the last few days.
        let samples = ["goOut.visit-a-new-cafe", "atHome.bake-something", "goOut.watch-the-sunset", "atHome.do-a-puzzle", "goOut.try-bowling"]
        for (offset, key) in samples.enumerated() {
            guard let activity = byKey[key] else { continue }
            let entry = ActivityHistory(item: activity.item, selectedAt: .now.addingTimeInterval(Double(-offset) * 40_000 - 3_600))
            if offset != 1 { entry.markCompleted(at: entry.selectedAt.addingTimeInterval(5_400)) }
            context.insert(entry)
        }
        try? context.save()

        guard let featured = byKey["atHome.movie-night"]?.item else { return }
        let entry = ActivityHistory(item: featured)
        context.insert(entry)
        try? context.save()

        switch screen {
        case "wheel":
            coordinator.homePath = [.wheel(.surprise)]
        case "result":
            coordinator.homePath = [.wheel(.atHome), .result(featured, historyID: entry.id)]
        case "details":
            coordinator.homePath = [.wheel(.atHome), .result(featured, historyID: entry.id), .details(featured, historyID: entry.id)]
        case "history":
            coordinator.selectedTab = .history
        case "manage":
            coordinator.selectedTab = .manage
        default:
            break
        }
    }
}
#endif
