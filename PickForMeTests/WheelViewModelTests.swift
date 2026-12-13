import XCTest
@testable import PickForMe

@MainActor
final class WheelViewModelTests: XCTestCase {
    private func library(_ count: Int, _ category: ActivityCategory) -> [ActivityItem] {
        (0..<count).map {
            let id = UUID()
            return ActivityItem(id: id, title: "\(category.rawValue) \($0)", emoji: "⭐️", details: "", category: category, duration: 10, source: .library(id))
        }
    }

    func testDeckUsesOnlyTheModeCategory() {
        let viewModel = WheelViewModel(mode: .atHome)
        viewModel.update(library: library(20, .atHome) + library(20, .goOut), recentKeys: [], endlessIdeas: false)
        XCTAssertEqual(viewModel.deck.count, 8)
        XCTAssertTrue(viewModel.deck.allSatisfy { $0.category == .atHome })
        XCTAssertTrue(viewModel.canSpin)
    }

    func testCannotSpinWithOneActivity() {
        let viewModel = WheelViewModel(mode: .goOut)
        viewModel.update(library: library(1, .goOut), recentKeys: [], endlessIdeas: false)
        XCTAssertFalse(viewModel.hasEnoughActivities)
        XCTAssertFalse(viewModel.canSpin)
    }

    func testEndlessIdeasRescueAnEmptyLibrary() {
        let viewModel = WheelViewModel(mode: .goOut)
        viewModel.update(library: [], recentKeys: [], endlessIdeas: true)
        XCTAssertEqual(viewModel.deck.count, 8)
        XCTAssertTrue(viewModel.canSpin)
    }

    func testDisabledActivityLeavesTheWheel() {
        let viewModel = WheelViewModel(mode: .atHome)
        let items = library(8, .atHome)
        viewModel.update(library: items, recentKeys: [], endlessIdeas: false)
        XCTAssertEqual(viewModel.deck.count, 8)

        let removed = viewModel.deck[0]
        viewModel.update(library: items.filter { $0.id != removed.id }, recentKeys: [], endlessIdeas: false)
        XCTAssertEqual(viewModel.deck.count, 7)
        XCTAssertFalse(viewModel.deck.contains { $0.id == removed.id })
    }

    func testEditedActivityUpdatesInPlace() {
        let viewModel = WheelViewModel(mode: .atHome)
        var items = library(8, .atHome)
        viewModel.update(library: items, recentKeys: [], endlessIdeas: false)
        let position = 3
        let target = viewModel.deck[position]
        let index = items.firstIndex { $0.id == target.id }!
        items[index].title = "Renamed Activity"
        viewModel.update(library: items, recentKeys: [], endlessIdeas: false)
        XCTAssertEqual(viewModel.deck[position].title, "Renamed Activity")
    }

    func testShuffleKeepsDeckValid() {
        let viewModel = WheelViewModel(mode: .surprise)
        viewModel.update(library: library(20, .atHome) + library(20, .goOut), recentKeys: [], endlessIdeas: false)
        viewModel.shuffle()
        XCTAssertEqual(viewModel.deck.count, 8)
        XCTAssertEqual(viewModel.deck.filter { $0.category == .atHome }.count, 4)
    }
}
