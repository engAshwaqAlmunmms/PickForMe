import Foundation
import Observation

@MainActor
@Observable
final class HistoryViewModel {
    enum Filter: String, CaseIterable, Identifiable {
        case all = "All"
        case completed = "Completed"
        case notCompleted = "Not Completed"

        var id: String { rawValue }

        var title: String {
            switch self {
            case .all: String(localized: "All")
            case .completed: String(localized: "Completed")
            case .notCompleted: String(localized: "Not Completed")
            }
        }

        func includes(isCompleted: Bool) -> Bool {
            switch self {
            case .all: true
            case .completed: isCompleted
            case .notCompleted: !isCompleted
            }
        }
    }

    struct DaySection: Identifiable {
        let day: Date
        let entries: [ActivityHistory]
        var id: Date { day }
    }

    var filter: Filter = .all

    func sections(from entries: [ActivityHistory], calendar: Calendar = .current) -> [DaySection] {
        let filtered = entries.filter { filter.includes(isCompleted: $0.isCompleted) }
        return Self.groupByDay(filtered, date: \.selectedAt, calendar: calendar)
            .map { DaySection(day: $0.day, entries: $0.items) }
    }

    /// Groups items by calendar day, newest day first, keeping each day's items newest first.
    nonisolated static func groupByDay<T>(_ items: [T], date: (T) -> Date, calendar: Calendar = .current) -> [(day: Date, items: [T])] {
        let grouped = Dictionary(grouping: items) { calendar.startOfDay(for: date($0)) }
        return grouped
            .map { (day: $0.key, items: $0.value.sorted { date($0) > date($1) }) }
            .sorted { $0.day > $1.day }
    }

    nonisolated static func title(for day: Date, now: Date = .now, calendar: Calendar = .current) -> String {
        if calendar.isDate(day, inSameDayAs: now) { return String(localized: "Today") }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now), calendar.isDate(day, inSameDayAs: yesterday) {
            return String(localized: "Yesterday")
        }
        return day.formatted(.dateTime.weekday(.wide).day().month(.wide))
    }
}
