import SwiftUI

struct EmptyStateView: View {
    let emoji: String
    let title: LocalizedStringKey
    let message: LocalizedStringKey
    var actionTitle: LocalizedStringKey? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: AppSpacing.l) {
            ZStack {
                StickerDecor(seed: 3)
                    .frame(width: 180, height: 120)
                Text(emoji).font(.system(size: 64))
            }
            Text(title)
                .font(AppTypography.title2)
                .foregroundStyle(AppColors.text)
                .multilineTextAlignment(.center)
            Text(message)
                .font(AppTypography.body)
                .foregroundStyle(AppColors.textMuted)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(BigButtonStyle())
                    .frame(maxWidth: 260)
                    .padding(.top, AppSpacing.s)
            }
        }
        .padding(AppSpacing.xl)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
