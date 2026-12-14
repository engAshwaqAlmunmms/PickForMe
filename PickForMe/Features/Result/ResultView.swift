import SwiftUI

struct ResultView: View {
    @Environment(AppCoordinator.self) private var coordinator
    let viewModel: ResultViewModel

    @State private var appeared = false

    init(item: ActivityItem, historyID: UUID) {
        viewModel = ResultViewModel(item: item, historyID: historyID)
    }

    private var item: ActivityItem { viewModel.item }
    private var color: Color { AppColors.color(for: item.category) }

    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: AppSpacing.xl) {
                    hero
                    mission
                    buttons
                }
                .padding(AppSpacing.screenPadding)
            }
            .scrollIndicators(.hidden)
            ConfettiView()
                .ignoresSafeArea()
        }
        .appBackground()
        .navigationBarBackButtonHidden()
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) { appeared = true }
        }
    }

    private var hero: some View {
        VStack(spacing: AppSpacing.m) {
            Text("YOUR PICK IS…")
                .font(AppTypography.headline)
                // Letter spacing breaks Arabic letters apart, so only use it for Latin text.
                .tracking(AppLanguage.isArabic ? 0 : 2)
                .foregroundStyle(AppColors.secondary)
            ZStack {
                StickerDecor(seed: 5)
                    .frame(width: 240, height: 170)
                Text(item.emoji)
                    .font(.system(size: 76))
                    .frame(width: 140, height: 140)
                    .background(Circle().fill(color.opacity(0.18)))
                    .overlay(Circle().stroke(color, lineWidth: 5))
                    .scaleEffect(appeared ? 1 : 0.3)
                    .rotationEffect(.degrees(appeared ? 0 : -30))
            }
            Text("\(item.title)!")
                .font(AppTypography.hero)
                .foregroundStyle(AppColors.text)
                .multilineTextAlignment(.center)
            if !item.details.isEmpty {
                Text(item.details)
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.textMuted)
                    .multilineTextAlignment(.center)
            }
            HStack(spacing: AppSpacing.s) {
                Chip(text: item.category.title, emoji: item.category.emoji, color: color)
                Chip(text: viewModel.durationText, emoji: "⏱️", color: AppColors.orange)
                Chip(text: item.difficulty.title, color: AppColors.color(for: item.difficulty))
            }
            if item.isGenerated {
                Chip(text: String(localized: "Fresh idea"), emoji: "✨", color: AppColors.purple)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var mission: some View {
        VStack(alignment: .leading, spacing: AppSpacing.m) {
            Text("Your mini mission")
                .font(AppTypography.title2)
                .foregroundStyle(AppColors.text)
            ForEach(Array(viewModel.miniMission.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .top, spacing: AppSpacing.m) {
                    Text("\(index + 1)")
                        .font(AppTypography.headline)
                        .foregroundStyle(.white)
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(AppColors.wheelColor(at: index)))
                    Text(step)
                        .font(AppTypography.body)
                        .foregroundStyle(AppColors.text)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .padding(AppSpacing.l)
        .card()
    }

    private var buttons: some View {
        VStack(spacing: AppSpacing.m) {
            Button("LET'S DO IT!") {
                coordinator.showDetails(item, historyID: viewModel.historyID)
            }
            .buttonStyle(BigButtonStyle(color: AppColors.primary))

            Button {
                coordinator.spinAgain()
            } label: {
                Label("SPIN AGAIN", systemImage: "arrow.clockwise")
            }
            .buttonStyle(OutlineButtonStyle(color: AppColors.secondary))
        }
    }
}
