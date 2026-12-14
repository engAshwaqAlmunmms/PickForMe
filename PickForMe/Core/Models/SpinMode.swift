import Foundation

/// What the user picked on Home: one category, or a fair mix of both.
enum SpinMode: String, Codable, CaseIterable, Identifiable, Hashable {
    case atHome
    case goOut
    case surprise

    var id: String { rawValue }

    var categories: [ActivityCategory] {
        switch self {
        case .atHome: [.atHome]
        case .goOut: [.goOut]
        case .surprise: [.atHome, .goOut]
        }
    }

    var title: String {
        switch self {
        case .atHome: String(localized: "At Home")
        case .goOut: String(localized: "Go Out")
        case .surprise: String(localized: "Surprise Me")
        }
    }

    var emoji: String {
        switch self {
        case .atHome: "🏠"
        case .goOut: "🌎"
        case .surprise: "✨"
        }
    }

    var subtitle: String {
        switch self {
        case .atHome: String(localized: "Activities to enjoy at home")
        case .goOut: String(localized: "Outdoor activities and places")
        case .surprise: String(localized: "Mix of both categories")
        }
    }
}
