import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(AppCoordinator.self) private var coordinator
    @Environment(\.openURL) private var openURL
    @State private var viewModel = HomeViewModel()
    @Query(sort: \ActivityHistory.selectedAt, order: .reverse) private var history: [ActivityHistory]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xl) {
                header
                categories
                Button {
                    viewModel.spin(using: coordinator)
                } label: {
                    Label("LET'S SPIN!", systemImage: "arrow.triangle.2.circlepath")
                }
                .buttonStyle(BigButtonStyle(color: AppColors.color(for: viewModel.selectedMode)))
                .accessibilityHint("Opens the wheel for \(viewModel.selectedMode.title)")
                recentlyPicked
            }
            .padding(AppSpacing.screenPadding)
        }
        .scrollIndicators(.hidden)
        .appBackground()
        .toolbar(.hidden, for: .navigationBar)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s) {
            HStack {
                AppLogo()
                Spacer()
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                } label: {
                    Label(AppLanguage.isArabic ? "English" : "العربية", systemImage: "globe")
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.secondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(AppColors.card))
                        .overlay(Capsule().stroke(AppColors.secondary, lineWidth: 2))
                }
                .accessibilityLabel("Language")
                .accessibilityHint("Opens Settings, where you can choose the app language")
            }
            ZStack(alignment: .leading) {
                StickerDecor(seed: 1)
                    .frame(height: 110)
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text("What should we do today?")
                        .font(AppTypography.hero)
                        .foregroundStyle(AppColors.text)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Let the wheel decide for you!")
                        .font(AppTypography.headline)
                        .foregroundStyle(AppColors.secondary)
                }
            }
        }
        .padding(.top, AppSpacing.s)
    }

    private var categories: some View {
        VStack(spacing: AppSpacing.m) {
            ForEach(SpinMode.allCases) { mode in
                CategoryCard(mode: mode, isSelected: viewModel.selectedMode == mode) {
                    viewModel.select(mode)
                }
            }
        }
    }

    private var recentlyPicked: some View {
        VStack(alignment: .leading, spacing: AppSpacing.m) {
            HStack {
                Text("Recently Picked")
                    .font(AppTypography.title2)
                    .foregroundStyle(AppColors.text)
                Spacer()
                if !history.isEmpty {
                    Button("See all") { coordinator.showHistory() }
                        .font(AppTypography.headline)
                        .foregroundStyle(AppColors.primary)
                }
            }
            if history.isEmpty {
                Text("Your picks will show up here. Spin the wheel to start! 🎉")
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.textMuted)
                    .padding(AppSpacing.l)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .card(cornerRadius: AppSpacing.cornerSmall)
            } else {
                ForEach(history.prefix(3)) { entry in
                    Button {
                        coordinator.showHistory()
                        coordinator.showHistoryDetails(entry.item, historyID: entry.id)
                    } label: {
                        HistoryRow(entry: entry)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
