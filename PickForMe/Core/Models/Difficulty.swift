import Foundation

enum Difficulty: String, Codable, CaseIterable, Identifiable, Hashable {
    case easy
    case medium
    case challenging

    var id: String { rawValue }

    var title: String {
        switch self {
        case .easy: String(localized: "Easy")
        case .medium: String(localized: "Medium")
        case .challenging: String(localized: "Challenging")
        }
    }

    var emoji: String {
        switch self {
        case .easy: "🟢"
        case .medium: "🟡"
        case .challenging: "🔥"
        }
    }
}
