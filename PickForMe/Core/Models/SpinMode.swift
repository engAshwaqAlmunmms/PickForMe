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
        case .atHome: "At Home"
        case .goOut: "Go Out"
        case .surprise: "Surprise Me"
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
        case .atHome: "Activities to enjoy at home"
        case .goOut: "Outdoor activities and places"
        case .surprise: "Mix of both categories"
        }
    }
}
