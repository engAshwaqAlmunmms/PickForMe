import SwiftUI

/// Rounded, bold, friendly type. Built on text styles so Dynamic Type still works.
enum AppTypography {
    static let hero = Font.system(.largeTitle, design: .rounded).weight(.black)
    static let title = Font.system(.title, design: .rounded).weight(.heavy)
    static let title2 = Font.system(.title2, design: .rounded).weight(.heavy)
    static let headline = Font.system(.headline, design: .rounded).weight(.bold)
    static let body = Font.system(.body, design: .rounded).weight(.medium)
    static let callout = Font.system(.callout, design: .rounded).weight(.semibold)
    static let caption = Font.system(.caption, design: .rounded).weight(.bold)
    static let button = Font.system(.title3, design: .rounded).weight(.black)
}
