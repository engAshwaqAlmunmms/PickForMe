import SwiftUI

/// One past pick: emoji, title, category, date and status.
struct HistoryRow: View {
    let entry: ActivityHistory
    var showsDate = true

    var body: some View {
        HStack(spacing: AppSpacing.m) {
            EmojiBadge(emoji: entry.activityEmoji, color: AppColors.color(for: entry.category), size: 48)
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.activityTitle)
                    .font(AppTypography.headline)
                    .foregroundStyle(AppColors.text)
                    .lineLimit(2)
                HStack(spacing: 6) {
                    Text("\(entry.category.emoji) \(entry.category.title)")
                    if showsDate {
                        Text("·")
                        Text(entry.selectedAt, format: .dateTime.day().month(.abbreviated).hour().minute())
                    }
                }
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.textMuted)
            }
            Spacer(minLength: 0)
            StatusBadge(isCompleted: entry.isCompleted)
        }
        .padding(AppSpacing.m)
        .card(cornerRadius: AppSpacing.cornerSmall)
        .accessibilityElement(children: .combine)
    }
}

struct StatusBadge: View {
    let isCompleted: Bool

    var body: some View {
        Text(isCompleted ? LocalizedStringKey("Completed") : LocalizedStringKey("Not Completed"))
            .font(AppTypography.caption)
            .foregroundStyle(isCompleted ? .white : AppColors.ink)
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(Capsule().fill(isCompleted ? AppColors.green : AppColors.yellow))
            .fixedSize()
    }
}
