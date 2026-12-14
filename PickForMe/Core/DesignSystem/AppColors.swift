import SwiftUI

/// Bold, saturated brand palette. No pastels.
enum AppColors {
    static let hotPink = Color(hex: 0xFF4385)
    static let purple = Color(hex: 0x793DE8)
    static let yellow = Color(hex: 0xFFD52E)
    static let cyan = Color(hex: 0x20C5E8)
    static let orange = Color(hex: 0xFF713D)
    static let green = Color(hex: 0x42C982)

    static let background = Color(hex: 0xFFF8F0)
    static let primary = hotPink
    static let secondary = purple
    static let text = Color(hex: 0x252033)
    static let textMuted = Color(hex: 0x252033).opacity(0.62)
    static let card = Color.white

    /// Wheel segments cycle through these.
    static let wheel: [Color] = [hotPink, yellow, purple, cyan, orange, green]

    static func wheelColor(at index: Int) -> Color {
        wheel[((index % wheel.count) + wheel.count) % wheel.count]
    }

    /// Text that stays readable on top of a wheel color.
    static func onWheelColor(at index: Int) -> Color {
        let color = wheelColor(at: index)
        return color == yellow ? text : .white
    }

    static func color(for category: ActivityCategory) -> Color {
        switch category {
        case .atHome: hotPink
        case .goOut: cyan
        }
    }

    static func color(for mode: SpinMode) -> Color {
        switch mode {
        case .atHome: hotPink
        case .goOut: cyan
        case .surprise: purple
        }
    }

    static func color(for difficulty: Difficulty) -> Color {
        switch difficulty {
        case .easy: green
        case .medium: orange
        case .challenging: hotPink
        }
    }
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}
