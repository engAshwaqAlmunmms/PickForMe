import SwiftUI

/// "🎡 Pick for Me" wordmark.
struct AppLogo: View {
    var compact = false

    var body: some View {
        HStack(spacing: AppSpacing.s) {
            Text("🎡")
                .font(.system(size: compact ? 26 : 36))
            (Text("Pick ").foregroundColor(AppColors.hotPink)
             + Text("for ").foregroundColor(AppColors.purple)
             + Text("Me").foregroundColor(AppColors.orange))
                .font(compact ? AppTypography.title2 : AppTypography.title)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Pick for Me")
    }
}
