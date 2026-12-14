import XCTest
@testable import PickForMe

final class DurationTextTests: XCTestCase {
    private let english = Locale(identifier: "en_US")
    private let arabic = Locale(identifier: "ar_SA")

    func testEnglishShortFormat() {
        XCTAssertTrue(DurationText.short(20, locale: english).contains("20"))
        XCTAssertTrue(DurationText.short(20, locale: english).lowercased().contains("min"))
        XCTAssertTrue(DurationText.short(120, locale: english).contains("2"))
        XCTAssertTrue(DurationText.short(120, locale: english).lowercased().contains("hr"))
    }

    func testEnglishLongFormat() {
        XCTAssertEqual(DurationText.long(45, locale: english), "45 minutes")
        XCTAssertEqual(DurationText.long(120, locale: english), "2 hours")
        XCTAssertTrue(DurationText.long(75, locale: english).contains("1 hour"))
        XCTAssertTrue(DurationText.long(75, locale: english).contains("15 minutes"))
    }

    func testArabicIsWrittenInArabic() {
        let text = DurationText.long(45, locale: arabic)
        XCTAssertTrue(text.unicodeScalars.contains { (0x0600...0x06FF).contains($0.value) }, text)
    }

    func testNeverEmpty() {
        XCTAssertFalse(DurationText.short(0, locale: english).isEmpty)
    }
}
