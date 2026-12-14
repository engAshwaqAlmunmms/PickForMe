import SwiftUI

/// Big tappable card for At Home / Go Out / Surprise Me.
struct CategoryCard: View {
    let mode: SpinMode
    let isSelected: Bool
    let action: () -> Void

    private var color: Color { AppColors.color(for: mode) }

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.l) {
                Text(mode.emoji)
                    .font(.system(size: 34))
                    .frame(width: 64, height: 64)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(isSelected ? Color.white.opacity(0.25) : color.opacity(0.15))
                    )
                VStack(alignment: .leading, spacing: 4) {
                    Text(mode.title)
                        .font(AppTypography.title2)
                    Text(mode.subtitle)
                        .font(AppTypography.callout)
                        .opacity(0.85)
                }
                .foregroundStyle(isSelected ? .white : AppColors.text)
                Spacer(minLength: 0)
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(isSelected ? .white : color)
            }
            .padding(AppSpacing.l)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: AppSpacing.cornerLarge, style: .continuous)
                    .fill(isSelected ? color : AppColors.card)
                    .shadow(color: (isSelected ? color : AppColors.shadow).opacity(isSelected ? 0.35 : 0.08), radius: 12, y: 6)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppSpacing.cornerLarge, style: .continuous)
                    .stroke(color, lineWidth: isSelected ? 0 : 2.5)
            )
            .scaleEffect(isSelected ? 1.02 : 1)
            .animation(.spring(response: 0.35, dampingFraction: 0.65), value: isSelected)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(mode.title). \(mode.subtitle)")
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}
