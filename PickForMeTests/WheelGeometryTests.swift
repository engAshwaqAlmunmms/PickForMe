import XCTest
@testable import PickForMe

final class WheelGeometryTests: XCTestCase {
    func testNormalizedWrapsIntoRange() {
        XCTAssertEqual(WheelGeometry.normalized(370), 10, accuracy: 0.0001)
        XCTAssertEqual(WheelGeometry.normalized(-10), 350, accuracy: 0.0001)
        XCTAssertEqual(WheelGeometry.normalized(720), 0, accuracy: 0.0001)
    }

    func testPointerIndexWithoutRotation() {
        // Pointer at 0°: segment 0 starts there.
        XCTAssertEqual(WheelGeometry.index(underPointerForRotation: 0.0001, count: 8), 7)
        XCTAssertEqual(WheelGeometry.index(underPointerForRotation: -10, count: 8), 0)
    }

    /// The most important guarantee: wherever the wheel starts, it stops on the chosen slice.
    func testTargetRotationAlwaysLandsOnChosenIndex() {
        var rng = SeededRandomNumberGenerator(seed: 42)
        for count in 2...12 {
            for _ in 0..<300 {
                let current = Double.random(in: -5000...5000, using: &rng)
                let index = Int.random(in: 0..<count, using: &rng)
                let jitter = Double.random(in: -0.5...0.5, using: &rng)
                let spins = Int.random(in: 0...8, using: &rng)
                let target = WheelGeometry.targetRotation(current: current, index: index, count: count, fullSpins: spins, jitter: jitter)
                XCTAssertEqual(WheelGeometry.index(underPointerForRotation: target, count: count), index,
                               "count \(count), index \(index), current \(current)")
                XCTAssertGreaterThanOrEqual(target - current, Double(spins) * 360 - 0.0001, "Wheel must only turn forward")
                XCTAssertLessThan(target - current, Double(spins + 1) * 360)
            }
        }
    }

    func testLandingStaysAwayFromBorders() {
        let count = 8
        let segment = WheelGeometry.segmentAngle(count: count)
        for jitter in [-1.0, -0.5, 0.5, 1.0] {
            let target = WheelGeometry.targetRotation(current: 0, index: 3, count: count, fullSpins: 5, jitter: jitter)
            let local = WheelGeometry.normalized(-target)
            let offsetInSlice = local - WheelGeometry.startAngle(of: 3, count: count)
            XCTAssertGreaterThan(offsetInSlice, segment * 0.05)
            XCTAssertLessThan(offsetInSlice, segment * 0.95)
        }
    }
}
