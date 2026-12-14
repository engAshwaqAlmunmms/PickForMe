import SwiftUI

/// Bold, saturated brand palette. No pastels.
enum AppColors {
    static let hotPink = Color(hex: 0xFF4385)
    static let purple = Color(hex: 0x793DE8)
    static let yellow = Color(hex: 0xFFD52E)
    static let cyan = Color(hex: 0x20C5E8)
    static let orange = Color(hex: 0xFF713D)
    static let green = Color(hex: 0x42C982)

    // Surfaces and text adapt to light and dark mode. Brand colors stay bold in both.
    static let background = Color(light: 0xFFF8F0, dark: 0x16121F)
    static let primary = hotPink
    static let secondary = purple
    static let text = Color(light: 0x252033, dark: 0xFFF8F0)
    static let textMuted = Color(light: 0x252033, lightOpacity: 0.62, dark: 0xFFF8F0, darkOpacity: 0.68)
    static let card = Color(light: 0xFFFFFF, dark: 0x251E33)
    /// Always-dark ink for text on yellow, in both modes.
    static let ink = Color(hex: 0x252033)
    /// Soft shadow color: tinted ink in light mode, pure black in dark mode.
    static let shadow = Color(light: 0x252033, dark: 0x000000)

    /// Wheel segments cycle through these.
    static let wheel: [Color] = [hotPink, yellow, purple, cyan, orange, green]

    static func wheelColor(at index: Int) -> Color {
        wheel[((index % wheel.count) + wheel.count) % wheel.count]
    }

    /// Text that stays readable on top of a wheel color.
    static func onWheelColor(at index: Int) -> Color {
        let color = wheelColor(at: index)
        return color == yellow ? ink : .white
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
    /// A color that switches between two hex values for light and dark mode.
    init(light: UInt32, lightOpacity: Double = 1, dark: UInt32, darkOpacity: Double = 1) {
        self.init(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(hex: dark, alpha: darkOpacity)
                : UIColor(hex: light, alpha: lightOpacity)
        })
    }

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

extension UIColor {
    convenience init(hex: UInt32, alpha: Double = 1) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: CGFloat(alpha)
        )
    }
}
