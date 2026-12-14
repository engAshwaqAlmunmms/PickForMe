import Foundation

enum Difficulty: String, Codable, CaseIterable, Identifiable, Hashable {
    case easy
    case medium
    case challenging

    var id: String { rawValue }

    var title: String {
        switch self {
        case .easy: "Easy"
        case .medium: "Medium"
        case .challenging: "Challenging"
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
