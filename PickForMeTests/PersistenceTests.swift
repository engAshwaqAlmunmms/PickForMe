import XCTest
import SwiftData
@testable import PickForMe

@MainActor
final class PersistenceTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suiteName: String!
    private var container: ModelContainer?

    override func setUp() {
        super.setUp()
        suiteName = "PickForMeTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        container = nil
        super.tearDown()
    }

    private func makeContext() throws -> ModelContext {
        let configuration = ModelConfiguration(schema: PersistenceManager.schema, isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: PersistenceManager.schema, configurations: [configuration])
        self.container = container // keep the container alive for the whole test
        return ModelContext(container)
    }

    func testSeedsOnlyOnce() throws {
        let context = try makeContext()
        PersistenceManager.seedIfNeeded(context: context, defaults: defaults)
        let firstCount = try context.fetchCount(FetchDescriptor<Activity>())
        XCTAssertGreaterThanOrEqual(firstCount, 300)

        PersistenceManager.seedIfNeeded(context: context, defaults: defaults)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Activity>()), firstCount)
    }

    func testDeletedDefaultsDoNotComeBackOnRelaunch() throws {
        let context = try makeContext()
        PersistenceManager.seedIfNeeded(context: context, defaults: defaults)
        let all = try context.fetch(FetchDescriptor<Activity>())
        context.delete(all[0])
        try context.save()

        PersistenceManager.seedIfNeeded(context: context, defaults: defaults)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Activity>()), all.count - 1)
    }

    func testRestoreMissingDefaults() throws {
        let context = try makeContext()
        PersistenceManager.seedIfNeeded(context: context, defaults: defaults)
        let all = try context.fetch(FetchDescriptor<Activity>())
        context.delete(all[0])
        context.delete(all[1])
        try context.save()

        let restored = try PersistenceManager.restoreMissingDefaults(context: context)
        XCTAssertEqual(restored, 2)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Activity>()), all.count)
    }

    func testHistoryKeepsSnapshotAfterActivityIsDeleted() throws {
        let context = try makeContext()
        let activity = Activity(title: "Paint a Rock", details: "Tiny art", category: .atHome, duration: 20, emoji: "🪨", instructions: ["Find a rock"])
        context.insert(activity)
        let entry = ActivityHistory(item: activity.item)
        context.insert(entry)
        try context.save()

        context.delete(activity)
        try context.save()

        let history = try context.fetch(FetchDescriptor<ActivityHistory>())
        XCTAssertEqual(history.count, 1)
        XCTAssertEqual(history[0].activityTitle, "Paint a Rock")
        XCTAssertEqual(history[0].category, .atHome)
        XCTAssertEqual(history[0].item.instructions, ["Find a rock"])
    }

    func testCompletingHistorySavesDate() {
        let item = ActivityItem(title: "Walk", emoji: "🚶", details: "", category: .goOut, duration: 30)
        let entry = ActivityHistory(item: item)
        XCTAssertFalse(entry.isCompleted)
        entry.markCompleted()
        XCTAssertTrue(entry.isCompleted)
        XCTAssertNotNil(entry.completedAt)
    }
}
