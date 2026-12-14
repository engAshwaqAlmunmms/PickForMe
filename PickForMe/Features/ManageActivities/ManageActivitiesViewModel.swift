import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class ManageActivitiesViewModel {
    enum Filter: String, CaseIterable, Identifiable {
        case all = "All"
        case atHome = "At Home"
        case goOut = "Go Out"

        var id: String { rawValue }

        var title: String {
            switch self {
            case .all: String(localized: "All")
            case .atHome: String(localized: "At Home")
            case .goOut: String(localized: "Go Out")
            }
        }

        init(category: ActivityCategory?) {
            switch category {
            case .atHome: self = .atHome
            case .goOut: self = .goOut
            case nil: self = .all
            }
        }

        func includes(_ category: ActivityCategory) -> Bool {
            switch self {
            case .all: true
            case .atHome: category == .atHome
            case .goOut: category == .goOut
            }
        }
    }

    var filter: Filter
    var searchText = ""
    var pendingDeletion: Activity?
    var editing: Activity?
    var isAdding = false
    var message: String?

    init(filter: Filter = .all) {
        self.filter = filter
    }

    /// Activities matching the filter and search, sorted by their name in the current language.
    func visible(_ activities: [Activity]) -> [Activity] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return activities
            .map { (activity: $0, title: $0.item.title) }
            .filter { entry in
                filter.includes(entry.activity.category)
                    && (query.isEmpty
                        || entry.title.lowercased().contains(query)
                        || entry.activity.title.lowercased().contains(query)
                        || entry.activity.emoji == query)
            }
            .sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
            .map(\.activity)
    }

    func enabledCount(_ activities: [Activity], category: ActivityCategory) -> Int {
        activities.filter { $0.category == category && $0.isEnabled }.count
    }

    func confirmDeletion(context: ModelContext) {
        guard let activity = pendingDeletion else { return }
        context.delete(activity)
        try? context.save()
        pendingDeletion = nil
    }

    func setAll(_ activities: [Activity], enabled: Bool, context: ModelContext) {
        for activity in visible(activities) { activity.isEnabled = enabled }
        try? context.save()
    }

    func restoreDefaults(context: ModelContext) {
        do {
            let restored = try PersistenceManager.restoreMissingDefaults(context: context)
            message = restored == 0
                ? String(localized: "All default activities are already here.")
                : String(localized: "Restored \(restored) activities.")
        } catch {
            message = String(localized: "Could not restore the default activities.")
        }
    }
}
