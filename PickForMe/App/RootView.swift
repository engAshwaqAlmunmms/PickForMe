import SwiftUI
import SwiftData

/// Temporary root used while the feature screens are being built.
struct RootView: View {
    @Query private var activities: [Activity]

    var body: some View {
        VStack(spacing: AppSpacing.l) {
            AppLogo()
            Text("Less Thinking. More Living!")
                .font(AppTypography.headline)
                .foregroundStyle(AppColors.secondary)
            Text("\(activities.count) activities ready")
                .font(AppTypography.body)
                .foregroundStyle(AppColors.textMuted)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .appBackground()
    }
}
