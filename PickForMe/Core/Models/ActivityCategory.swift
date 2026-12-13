import Foundation

/// The two kinds of activity the wheel can pick from.
enum ActivityCategory: String, Codable, CaseIterable, Identifiable, Hashable {
    case atHome
    case goOut

    var id: String { rawValue }

    var title: String {
        switch self {
        case .atHome: String(localized: "At Home")
        case .goOut: String(localized: "Go Out")
        }
    }

    var emoji: String {
        switch self {
        case .atHome: "🏠"
        case .goOut: "🌎"
        }
    }

    var subtitle: String {
        switch self {
        case .atHome: String(localized: "Activities to enjoy at home")
        case .goOut: String(localized: "Outdoor activities and places")
        }
    }
}
