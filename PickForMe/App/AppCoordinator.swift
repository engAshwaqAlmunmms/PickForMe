import SwiftUI

/// Owns app-wide navigation state: the selected tab and each tab's navigation path.
@MainActor
@Observable
final class AppCoordinator {
    enum Tab: Hashable {
        case home
        case history
        case manage
    }

    enum Route: Hashable {
        case wheel(SpinMode)
        case result(ActivityItem, historyID: UUID)
        case details(ActivityItem, historyID: UUID?)
    }

    var selectedTab: Tab = .home
    var homePath: [Route] = []
    var historyPath: [Route] = []

    func openWheel(_ mode: SpinMode) {
        homePath = [.wheel(mode)]
    }

    func showResult(_ item: ActivityItem, historyID: UUID) {
        homePath.append(.result(item, historyID: historyID))
    }

    func showDetails(_ item: ActivityItem, historyID: UUID?) {
        homePath.append(.details(item, historyID: historyID))
    }

    /// From the result screen, go back to the wheel.
    func spinAgain() {
        if case .result = homePath.last {
            homePath.removeLast()
        }
    }

    /// After finishing an activity, return to Home.
    func finishActivity() {
        homePath.removeAll()
        selectedTab = .home
    }

    func showHistory() {
        selectedTab = .history
    }

    func showHistoryDetails(_ item: ActivityItem, historyID: UUID) {
        historyPath.append(.details(item, historyID: historyID))
    }
}
