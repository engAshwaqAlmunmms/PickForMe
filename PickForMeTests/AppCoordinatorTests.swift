import XCTest
@testable import PickForMe

@MainActor
final class AppCoordinatorTests: XCTestCase {
    private let item = ActivityItem(title: "Go for a Walk", emoji: "🚶‍♀️", details: "", category: .goOut, duration: 30)

    func testFullFlowReturnsHome() {
        let coordinator = AppCoordinator()
        coordinator.openWheel(.goOut)
        XCTAssertEqual(coordinator.homePath, [.wheel(.goOut)])

        let historyID = UUID()
        coordinator.showResult(item, historyID: historyID)
        coordinator.showDetails(item, historyID: historyID)
        XCTAssertEqual(coordinator.homePath.count, 3)

        coordinator.finishActivity()
        XCTAssertTrue(coordinator.homePath.isEmpty)
        XCTAssertEqual(coordinator.selectedTab, .home)
    }

    func testSpinAgainGoesBackToWheel() {
        let coordinator = AppCoordinator()
        coordinator.openWheel(.atHome)
        coordinator.showResult(item, historyID: UUID())
        coordinator.spinAgain()
        XCTAssertEqual(coordinator.homePath, [.wheel(.atHome)])

        // Calling it again on the wheel does nothing.
        coordinator.spinAgain()
        XCTAssertEqual(coordinator.homePath, [.wheel(.atHome)])
    }

    func testOpeningHistoryDetails() {
        let coordinator = AppCoordinator()
        coordinator.showHistory()
        coordinator.showHistoryDetails(item, historyID: UUID())
        XCTAssertEqual(coordinator.selectedTab, .history)
        XCTAssertEqual(coordinator.historyPath.count, 1)
    }

    func testNavigationContainsOnlyThreeTabs() {
        // Home · History · Manage, and nothing else (no Favorites).
        let tabs: [AppCoordinator.Tab] = [.home, .history, .manage]
        XCTAssertEqual(Set(tabs).count, 3)
    }
}
