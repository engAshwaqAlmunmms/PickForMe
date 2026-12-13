#if DEBUG
import SwiftUI
import SwiftData

/// In-memory data for SwiftUI previews.
@MainActor
enum PreviewSupport {
    static let container: ModelContainer = {
        let container = PersistenceManager.makeContainer(inMemory: true)
        let context = container.mainContext
        if (try? context.fetchCount(FetchDescriptor<Activity>())) == 0 {
            if let seeds = try? SeedLibrary.load() {
                PersistenceManager.insert(seeds, into: context)
            }
        }
        if let activities = try? context.fetch(FetchDescriptor<Activity>()) {
            for (offset, activity) in activities.prefix(4).enumerated() {
                let entry = ActivityHistory(item: activity.item, selectedAt: .now.addingTimeInterval(Double(-offset) * 50_000))
                if offset.isMultiple(of: 2) { entry.markCompleted() }
                context.insert(entry)
            }
        }
        try? context.save()
        return container
    }()

    static let sampleItem = ActivityItem(
        title: "Movie Night",
        emoji: "🍿",
        details: "Tonight is for popcorn and a good movie.",
        category: .atHome,
        duration: 120,
        instructions: ["Choose your movie.", "Prepare your favorite snacks.", "Get comfortable and enjoy!"],
        requiredItems: ["Popcorn", "Blanket"]
    )
}

#Preview("App") {
    RootView()
        .environment(AppCoordinator())
        .modelContainer(PreviewSupport.container)
}

#Preview("Wheel") {
    NavigationStack {
        WheelView(mode: .surprise)
    }
    .environment(AppCoordinator())
    .modelContainer(PreviewSupport.container)
}

#Preview("Result") {
    NavigationStack {
        ResultView(item: PreviewSupport.sampleItem, historyID: UUID())
    }
    .environment(AppCoordinator())
    .modelContainer(PreviewSupport.container)
}

#Preview("Add Activity") {
    AddActivityView(activity: nil)
        .modelContainer(PreviewSupport.container)
}
#endif
