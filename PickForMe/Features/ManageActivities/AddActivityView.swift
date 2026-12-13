import SwiftUI
import SwiftData

/// Form to add a new activity or edit an existing one.
struct AddActivityView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var allActivities: [Activity]

    private let activity: Activity?
    @State private var draft: ActivityDraft
    @State private var showErrors = false

    init(activity: Activity?, defaultCategory: ActivityCategory = .atHome) {
        self.activity = activity
        var draft = activity.map(ActivityDraft.init(activity:)) ?? ActivityDraft()
        if activity == nil { draft.category = defaultCategory }
        _draft = State(initialValue: draft)
    }

    private var isEditing: Bool { activity != nil }

    private var existingTitles: Set<String> {
        Set(allActivities.filter { $0.id != activity?.id }.flatMap { [$0.title.lowercased(), $0.item.title.lowercased()] })
    }

    private var errors: [String] { draft.validationErrors(existingTitles: existingTitles) }

    var body: some View {
        NavigationStack {
            Form {
                preview
                if showErrors && !errors.isEmpty { errorSection }
                basics
                emojiSection
                stepsSection
                Section {
                    TextField("e.g. Flour, Butter, Sugar", text: $draft.requiredItemsText, axis: .vertical)
                        .font(AppTypography.body)
                } header: {
                    Text("Required Items (optional)")
                } footer: {
                    Text("Separate items with commas.")
                }
            }
            .scrollContentBackground(.hidden)
            .appBackground()
            .navigationTitle(isEditing ? Text("Edit Activity") : Text("New Activity"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .font(AppTypography.headline)
                }
            }
        }
    }

    private var preview: some View {
        Section {
            HStack(spacing: AppSpacing.m) {
                EmojiBadge(emoji: draft.emoji.isEmpty ? "❔" : draft.emoji, color: AppColors.color(for: draft.category), size: 60)
                VStack(alignment: .leading, spacing: 4) {
                    Text(draft.trimmedTitle.isEmpty ? String(localized: "Your activity") : draft.trimmedTitle)
                        .font(AppTypography.title2)
                        .foregroundStyle(AppColors.text)
                    Text("\(draft.category.emoji) \(draft.category.title) · \(DurationText.short(draft.duration))")
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.textMuted)
                }
            }
            .padding(.vertical, AppSpacing.xs)
        }
    }

    private var errorSection: some View {
        Section {
            ForEach(errors, id: \.self) { error in
                Label(error, systemImage: "exclamationmark.circle.fill")
                    .font(AppTypography.callout)
                    .foregroundStyle(AppColors.primary)
            }
        }
    }

    private var basics: some View {
        Section("Details") {
            TextField("Activity name", text: $draft.title)
                .font(AppTypography.headline)
                .textInputAutocapitalization(.words)
            TextField("Description", text: $draft.details, axis: .vertical)
                .font(AppTypography.body)
                .lineLimit(2...4)
            Picker("Category", selection: $draft.category) {
                ForEach(ActivityCategory.allCases) { category in
                    Text("\(category.emoji) \(category.title)").tag(category)
                }
            }
            .pickerStyle(.segmented)
            Stepper(value: $draft.duration, in: ActivityDraft.durationRange, step: 5) {
                HStack {
                    Text("Duration")
                    Spacer()
                    Text(DurationText.short(draft.duration))
                        .foregroundStyle(AppColors.secondary)
                        .font(AppTypography.headline)
                }
            }
            Picker("Difficulty", selection: $draft.difficulty) {
                ForEach(Difficulty.allCases) { difficulty in
                    Text(difficulty.title).tag(difficulty)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private var emojiSection: some View {
        Section("Emoji") {
            EmojiPickerView(selection: $draft.emoji)
        }
    }

    private var stepsSection: some View {
        Section {
            ForEach(Array(draft.instructions.enumerated()), id: \.offset) { index, _ in
                HStack(alignment: .firstTextBaseline) {
                    Text("\(index + 1).")
                        .font(AppTypography.headline)
                        .foregroundStyle(AppColors.secondary)
                    TextField("Step \(index + 1)", text: stepBinding(index), axis: .vertical)
                        .font(AppTypography.body)
                }
            }
            .onDelete { offsets in
                draft.instructions.remove(atOffsets: offsets)
                if draft.instructions.isEmpty { draft.instructions = [""] }
            }
            Button {
                draft.instructions.append("")
            } label: {
                Label("Add step", systemImage: "plus.circle.fill")
                    .font(AppTypography.headline)
            }
            .disabled(draft.instructions.count >= 10)
        } header: {
            Text("Instructions")
        } footer: {
            Text("Swipe a step to delete it.")
        }
    }

    private func stepBinding(_ index: Int) -> Binding<String> {
        Binding(
            get: { draft.instructions.indices.contains(index) ? draft.instructions[index] : "" },
            set: { newValue in
                if draft.instructions.indices.contains(index) { draft.instructions[index] = newValue }
            }
        )
    }

    private func save() {
        guard errors.isEmpty else {
            withAnimation { showErrors = true }
            UINotificationFeedbackGenerator().notificationOccurred(.error)
            return
        }
        if let activity {
            draft.apply(to: activity)
        } else {
            modelContext.insert(draft.makeActivity())
        }
        try? modelContext.save()
        dismiss()
    }
}
