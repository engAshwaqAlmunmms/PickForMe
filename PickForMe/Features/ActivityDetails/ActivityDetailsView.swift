import SwiftUI
import SwiftData

struct ActivityDetailsView: View {
    @Environment(AppCoordinator.self) private var coordinator
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let item: ActivityItem
    let historyID: UUID?
    let context: RouteDestination.Context

    @Query private var entries: [ActivityHistory]

    init(item: ActivityItem, historyID: UUID?, context: RouteDestination.Context) {
        self.item = item
        self.historyID = historyID
        self.context = context
        let id = historyID ?? UUID()
        _entries = Query(filter: #Predicate<ActivityHistory> { $0.id == id })
    }

    private var entry: ActivityHistory? { entries.first }
    private var color: Color { AppColors.color(for: item.category) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.xl) {
                header
                facts
                if !item.requiredItems.isEmpty { requiredItems }
                steps
                doneSection
            }
            .padding(AppSpacing.screenPadding)
        }
        .scrollIndicators(.hidden)
        .appBackground()
        .navigationTitle(item.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        VStack(spacing: AppSpacing.m) {
            ZStack {
                StickerDecor(seed: 9)
                    .frame(height: 150)
                Text(item.emoji)
                    .font(.system(size: 70))
                    .frame(width: 130, height: 130)
                    .background(
                        RoundedRectangle(cornerRadius: 36, style: .continuous)
                            .fill(color.opacity(0.18))
                    )
                    .rotationEffect(.degrees(-4))
            }
            Text(item.displayTitle)
                .font(AppTypography.title)
                .foregroundStyle(AppColors.text)
                .multilineTextAlignment(.center)
            if !item.details.isEmpty {
                Text(item.details)
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.textMuted)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var facts: some View {
        HStack(spacing: AppSpacing.m) {
            fact(title: "Duration", value: DurationText.long(item.duration), emoji: "⏱️", color: AppColors.orange)
            fact(title: "Difficulty", value: item.difficulty.title, emoji: item.difficulty.emoji, color: AppColors.color(for: item.difficulty))
            fact(title: "Category", value: item.category.title, emoji: item.category.emoji, color: color)
        }
    }

    private func fact(title: LocalizedStringKey, value: String, emoji: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(emoji).font(.title2)
            Text(title)
                .font(AppTypography.caption)
                .foregroundStyle(AppColors.textMuted)
            Text(value)
                .font(AppTypography.callout)
                .foregroundStyle(AppColors.text)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.7)
                .lineLimit(2)
        }
        .padding(.vertical, AppSpacing.m)
        .padding(.horizontal, AppSpacing.s)
        .frame(maxWidth: .infinity, minHeight: 110)
        .card(cornerRadius: AppSpacing.cornerSmall)
        .overlay(
            RoundedRectangle(cornerRadius: AppSpacing.cornerSmall, style: .continuous)
                .stroke(color, lineWidth: 2.5)
        )
        .accessibilityElement(children: .combine)
    }

    private var requiredItems: some View {
        VStack(alignment: .leading, spacing: AppSpacing.m) {
            Text("Required Items")
                .font(AppTypography.title2)
                .foregroundStyle(AppColors.text)
            FlowChips(items: item.requiredItems)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: AppSpacing.m) {
            Text("Steps")
                .font(AppTypography.title2)
                .foregroundStyle(AppColors.text)
            if item.instructions.isEmpty {
                Text("No steps needed. Just go for it! 🚀")
                    .font(AppTypography.body)
                    .foregroundStyle(AppColors.textMuted)
            }
            ForEach(Array(item.instructions.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .top, spacing: AppSpacing.m) {
                    Text("\(index + 1)")
                        .font(AppTypography.headline)
                        .foregroundStyle(AppColors.onWheelColor(at: index))
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(AppColors.wheelColor(at: index)))
                    Text(step)
                        .font(AppTypography.body)
                        .foregroundStyle(AppColors.text)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(AppSpacing.m)
                .card(cornerRadius: AppSpacing.cornerSmall)
            }
        }
    }

    @ViewBuilder
    private var doneSection: some View {
        if let entry, entry.isCompleted {
            HStack(spacing: AppSpacing.s) {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(AppColors.green)
                if let completedAt = entry.completedAt {
                    Text("Completed \(completedAt.formatted(date: .abbreviated, time: .shortened))")
                } else {
                    Text("Completed")
                }
            }
            .font(AppTypography.headline)
            .foregroundStyle(AppColors.text)
            .frame(maxWidth: .infinity)
            .padding(AppSpacing.l)
            .card()
        } else {
            Button {
                markDone()
            } label: {
                Label("DONE!", systemImage: "checkmark")
            }
            .buttonStyle(BigButtonStyle(color: AppColors.green))
            .accessibilityHint("Marks this activity as completed")
        }
    }

    private func markDone() {
        entry?.markCompleted()
        try? modelContext.save()
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        switch context {
        case .home:
            coordinator.finishActivity()
        case .history:
            dismiss()
        }
    }
}

/// Wrapping row of chips.
struct FlowChips: View {
    let items: [String]

    var body: some View {
        FlowLayout(spacing: AppSpacing.s) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, text in
                Chip(text: text, color: AppColors.wheelColor(at: index + 1))
            }
        }
    }
}

/// Minimal flow layout that wraps children onto new lines.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var widest: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0, x + size.width > maxWidth + 0.5 {
                y += rowHeight + spacing
                x = 0
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            widest = max(widest, x - spacing)
        }
        return CGSize(width: min(widest, maxWidth), height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > bounds.minX, x + size.width > bounds.maxX + 0.5 {
                y += rowHeight + spacing
                x = bounds.minX
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
