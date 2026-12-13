import XCTest
@testable import PickForMe

final class DurationTextTests: XCTestCase {
    func testShortFormat() {
        XCTAssertEqual(DurationText.short(20), "20 Min")
        XCTAssertEqual(DurationText.short(60), "1 Hour")
        XCTAssertEqual(DurationText.short(90), "1h 30m")
        XCTAssertEqual(DurationText.short(120), "2 Hours")
    }

    func testLongFormat() {
        XCTAssertEqual(DurationText.long(45), "45 Minutes")
        XCTAssertEqual(DurationText.long(120), "2 Hours")
        XCTAssertEqual(DurationText.long(75), "1 Hour 15 Minutes")
    }
}
