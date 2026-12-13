import XCTest
@testable import PickForMe

final class HistoryViewModelTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Riyadh")!
        return calendar
    }

    func testGroupsByDayNewestFirst() {
        let now = Date(timeIntervalSince1970: 1_765_000_000)
        let dates = [now, now.addingTimeInterval(-3600), now.addingTimeInterval(-86_400 * 2)]
        let groups = HistoryViewModel.groupByDay(dates, date: { $0 }, calendar: calendar)
        XCTAssertEqual(groups.count, 2)
        XCTAssertEqual(groups[0].items, [now, now.addingTimeInterval(-3600)])
        XCTAssertGreaterThan(groups[0].day, groups[1].day)
    }

    func testDayTitles() {
        let now = Date()
        XCTAssertEqual(HistoryViewModel.title(for: now, now: now), "Today")
        XCTAssertEqual(HistoryViewModel.title(for: now.addingTimeInterval(-86_400), now: now), "Yesterday")
    }

    func testFilter() {
        XCTAssertTrue(HistoryViewModel.Filter.all.includes(isCompleted: false))
        XCTAssertTrue(HistoryViewModel.Filter.completed.includes(isCompleted: true))
        XCTAssertFalse(HistoryViewModel.Filter.completed.includes(isCompleted: false))
        XCTAssertTrue(HistoryViewModel.Filter.notCompleted.includes(isCompleted: false))
    }
}
