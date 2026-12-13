import SwiftUI

/// White rounded card with a soft shadow.
struct CardBackground: ViewModifier {
    var cornerRadius: CGFloat = AppSpacing.corner
    var fill: Color = AppColors.card

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(fill)
                    .shadow(color: AppColors.shadow.opacity(0.08), radius: 12, y: 6)
            )
    }
}

extension View {
    func card(cornerRadius: CGFloat = AppSpacing.corner, fill: Color = AppColors.card) -> some View {
        modifier(CardBackground(cornerRadius: cornerRadius, fill: fill))
    }

    /// Cream background that fills the whole screen.
    func appBackground() -> some View {
        background(AppColors.background.ignoresSafeArea())
    }
}

/// Small colored pill, e.g. "At Home" or "45 Min".
struct Chip: View {
    let text: String
    var emoji: String? = nil
    var color: Color = AppColors.secondary

    var body: some View {
        HStack(spacing: 4) {
            if let emoji { Text(emoji) }
            Text(text)
        }
        .font(AppTypography.caption)
        .foregroundStyle(color == AppColors.yellow ? AppColors.ink : .white)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Capsule().fill(color))
    }
}

/// Big emoji inside a colored circle.
struct EmojiBadge: View {
    let emoji: String
    var color: Color = AppColors.yellow
    var size: CGFloat = 56

    var body: some View {
        Text(emoji)
            .font(.system(size: size * 0.52))
            .frame(width: size, height: size)
            .background(Circle().fill(color.opacity(0.22)))
            .overlay(Circle().stroke(color, lineWidth: 3))
            .accessibilityHidden(true)
    }
}
