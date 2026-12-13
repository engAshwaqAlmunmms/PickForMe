import XCTest
@testable import PickForMe

final class SpinEngineTests: XCTestCase {
    private func makeDeck(_ count: Int, category: ActivityCategory = .atHome) -> [ActivityItem] {
        (0..<count).map { ActivityItem(title: "Activity \($0)", emoji: "⭐️", details: "", category: category, duration: 10) }
    }

    func testRefusesToSpinWithFewerThanTwoActivities() {
        var rng = SeededRandomNumberGenerator(seed: 1)
        XCTAssertNil(SpinEngine.spin(deck: [], currentRotation: 0, using: &rng))
        XCTAssertNil(SpinEngine.spin(deck: makeDeck(1), currentRotation: 0, using: &rng))
        XCTAssertNotNil(SpinEngine.spin(deck: makeDeck(2), currentRotation: 0, using: &rng))
    }

    func testOutcomeMatchesPointerPosition() {
        var rng = SeededRandomNumberGenerator(seed: 7)
        var rotation = 0.0
        for count in [2, 3, 5, 8] {
            let deck = makeDeck(count)
            for _ in 0..<200 {
                let outcome = try! XCTUnwrap(SpinEngine.spin(deck: deck, currentRotation: rotation, using: &rng))
                XCTAssertEqual(outcome.item, deck[outcome.index])
                XCTAssertEqual(WheelGeometry.index(underPointerForRotation: outcome.targetRotation, count: count), outcome.index)
                XCTAssertTrue(SpinEngine.spinRange.contains(outcome.fullSpins))
                rotation = WheelGeometry.normalized(outcome.targetRotation)
            }
        }
    }

    func testEverySliceCanWin() {
        var rng = SeededRandomNumberGenerator(seed: 99)
        let deck = makeDeck(8)
        var winners = Set<Int>()
        for _ in 0..<500 {
            winners.insert(SpinEngine.spin(deck: deck, currentRotation: 0, using: &rng)!.index)
        }
        XCTAssertEqual(winners, Set(0..<8))
    }
}
