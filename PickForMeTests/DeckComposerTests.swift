import XCTest
@testable import PickForMe

final class DeckComposerTests: XCTestCase {
    private func items(_ count: Int, _ category: ActivityCategory, prefix: String) -> [ActivityItem] {
        (0..<count).map {
            let id = UUID()
            return ActivityItem(id: id, title: "\(prefix) \($0)", emoji: "⭐️", details: "", category: category, duration: 10, source: .library(id))
        }
    }

    func testAtHomeOnlyUsesHomeActivities() {
        var rng = SeededRandomNumberGenerator(seed: 1)
        let library = items(20, .atHome, prefix: "Home") + items(20, .goOut, prefix: "Out")
        let deck = DeckComposer().compose(mode: .atHome, library: library, using: &rng)
        XCTAssertEqual(deck.count, 8)
        XCTAssertTrue(deck.allSatisfy { $0.category == .atHome })
    }

    func testGoOutOnlyUsesGoOutActivities() {
        var rng = SeededRandomNumberGenerator(seed: 2)
        let library = items(20, .atHome, prefix: "Home") + items(20, .goOut, prefix: "Out")
        let deck = DeckComposer().compose(mode: .goOut, library: library, using: &rng)
        XCTAssertTrue(deck.allSatisfy { $0.category == .goOut })
    }

    func testSurpriseIsBalanced() {
        var rng = SeededRandomNumberGenerator(seed: 3)
        let library = items(30, .atHome, prefix: "Home") + items(30, .goOut, prefix: "Out")
        for _ in 0..<50 {
            let deck = DeckComposer().compose(mode: .surprise, library: library, using: &rng)
            XCTAssertEqual(deck.filter { $0.category == .atHome }.count, 4)
            XCTAssertEqual(deck.filter { $0.category == .goOut }.count, 4)
        }
    }

    func testSurpriseFillsFromOtherCategoryWhenOneIsShort() {
        var rng = SeededRandomNumberGenerator(seed: 4)
        let library = items(20, .atHome, prefix: "Home") + items(1, .goOut, prefix: "Out")
        let deck = DeckComposer().compose(mode: .surprise, library: library, using: &rng)
        XCTAssertEqual(deck.count, 8)
        XCTAssertEqual(deck.filter { $0.category == .goOut }.count, 1)
    }

    func testNoDuplicatesInOneRound() {
        var rng = SeededRandomNumberGenerator(seed: 5)
        var library = items(10, .atHome, prefix: "Home")
        library.append(ActivityItem(title: "home 1", emoji: "⭐️", details: "", category: .atHome, duration: 5)) // same title, other case
        for _ in 0..<100 {
            let deck = DeckComposer().compose(mode: .atHome, library: library, using: &rng)
            XCTAssertEqual(Set(deck.map(\.dedupeKey)).count, deck.count)
        }
    }

    func testSmallLibrariesProduceSmallDecks() {
        var rng = SeededRandomNumberGenerator(seed: 6)
        XCTAssertEqual(DeckComposer().compose(mode: .atHome, library: items(3, .atHome, prefix: "H"), using: &rng).count, 3)
        XCTAssertEqual(DeckComposer().compose(mode: .atHome, library: items(1, .atHome, prefix: "H"), using: &rng).count, 1)
        XCTAssertEqual(DeckComposer().compose(mode: .atHome, library: [], using: &rng).count, 0)
    }

    func testRecentlyPickedGoLast() {
        var rng = SeededRandomNumberGenerator(seed: 7)
        let library = items(12, .atHome, prefix: "Home")
        let recent = Set(library.prefix(4).map(\.dedupeKey))
        for _ in 0..<50 {
            let deck = DeckComposer().compose(mode: .atHome, library: library, recentKeys: recent, using: &rng)
            XCTAssertTrue(deck.allSatisfy { !recent.contains($0.dedupeKey) }, "8 fresh activities exist, so no recent one should appear")
        }
    }

    func testKeepingPreservesOrderAndFillsGaps() {
        var rng = SeededRandomNumberGenerator(seed: 8)
        let library = items(20, .atHome, prefix: "Home")
        let kept = Array(library.prefix(3))
        let deck = DeckComposer().compose(mode: .atHome, library: library, keeping: kept, using: &rng)
        XCTAssertEqual(Array(deck.prefix(3)), kept)
        XCTAssertEqual(deck.count, 8)
    }

    func testQuotas() {
        XCTAssertEqual(DeckComposer.quotas(total: 8, parts: 1), [8])
        XCTAssertEqual(DeckComposer.quotas(total: 8, parts: 2), [4, 4])
        XCTAssertEqual(DeckComposer.quotas(total: 7, parts: 2), [4, 3])
    }
}
