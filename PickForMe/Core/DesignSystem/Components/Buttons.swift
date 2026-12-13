import SwiftUI

/// Big, chunky, colorful button with a soft shadow and a squish on press.
struct BigButtonStyle: ButtonStyle {
    var color: Color = AppColors.primary
    var foreground: Color = .white

    func makeBody(configuration: Configuration) -> some View {
        BigButtonBody(configuration: configuration, color: color, foreground: foreground)
    }

    private struct BigButtonBody: View {
        let configuration: ButtonStyleConfiguration
        let color: Color
        let foreground: Color
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            configuration.label
                .font(AppTypography.button)
                .foregroundStyle(foreground)
                .frame(maxWidth: .infinity, minHeight: 58)
                .padding(.horizontal, AppSpacing.l)
                .background(
                    RoundedRectangle(cornerRadius: AppSpacing.corner, style: .continuous)
                        .fill(isEnabled ? color : Color.gray.opacity(0.45))
                )
                .shadow(color: (isEnabled ? color : .gray).opacity(0.35), radius: configuration.isPressed ? 4 : 10, y: configuration.isPressed ? 2 : 6)
                .scaleEffect(configuration.isPressed ? 0.96 : 1)
                .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
        }
    }
}

/// White button with a colored outline, for secondary actions.
struct OutlineButtonStyle: ButtonStyle {
    var color: Color = AppColors.secondary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppTypography.headline)
            .foregroundStyle(color)
            .frame(maxWidth: .infinity, minHeight: 52)
            .padding(.horizontal, AppSpacing.l)
            .background(
                RoundedRectangle(cornerRadius: AppSpacing.corner, style: .continuous)
                    .fill(AppColors.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: AppSpacing.corner, style: .continuous)
                    .stroke(color, lineWidth: 3)
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

/// Small round icon button used in toolbars and next to the wheel.
struct CircleIconButtonStyle: ButtonStyle {
    var color: Color = AppColors.secondary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .frame(width: 48, height: 48)
            .background(Circle().fill(color))
            .shadow(color: color.opacity(0.35), radius: 6, y: 3)
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
