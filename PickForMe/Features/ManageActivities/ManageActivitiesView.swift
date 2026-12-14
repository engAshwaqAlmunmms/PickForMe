import SwiftUI
import SwiftData

struct ManageActivitiesView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Query(sort: \Activity.title) private var activities: [Activity]
    @AppStorage(SpinFeedback.soundEnabledKey) private var soundEnabled = true
    @AppStorage(AppSettings.endlessIdeasKey) private var endlessIdeas = true
    @AppStorage(AppAppearance.storageKey) private var appearance: AppAppearance = .system

    @State private var viewModel: ManageActivitiesViewModel
    @State private var showRestoreConfirmation = false
    private let presentedAsSheet: Bool

    init(presentedAsSheet: Bool = false, initialCategory: ActivityCategory? = nil) {
        self.presentedAsSheet = presentedAsSheet
        _viewModel = State(initialValue: ManageActivitiesViewModel(filter: .init(category: initialCategory)))
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Manage")
                .searchable(text: $viewModel.searchText, prompt: "Search activities")
                .toolbar { toolbarItems }
                .sheet(isPresented: $viewModel.isAdding) {
                    AddActivityView(activity: nil, defaultCategory: defaultCategory)
                }
                .sheet(item: $viewModel.editing) { activity in
                    AddActivityView(activity: activity)
                }
                .alert(
                    String(localized: "Delete \(viewModel.pendingDeletion?.item.title ?? "")?"),
                    isPresented: deletionBinding
                ) {
                    Button("Delete", role: .destructive) { viewModel.confirmDeletion(context: modelContext) }
                    Button("Cancel", role: .cancel) { viewModel.pendingDeletion = nil }
                } message: {
                    Text("It will be removed from the wheel. Your history stays.")
                }
                .confirmationDialog("Restore default activities?", isPresented: $showRestoreConfirmation, titleVisibility: .visible) {
                    Button("Restore") { viewModel.restoreDefaults(context: modelContext) }
                } message: {
                    Text("Default activities you deleted will come back. Your own activities are not changed.")
                }
                .alert(viewModel.message ?? "", isPresented: messageBinding) {
                    Button("OK", role: .cancel) { viewModel.message = nil }
                }
                .appBackground()
        }
    }

    private var defaultCategory: ActivityCategory {
        viewModel.filter == .goOut ? .goOut : .atHome
    }

    @ViewBuilder
    private var content: some View {
        if activities.isEmpty {
            EmptyStateView(
                emoji: "📝",
                title: "Your activity list is empty.",
                message: "Add some activities to get started!",
                actionTitle: "Add Activity"
            ) {
                viewModel.isAdding = true
            }
            .frame(maxHeight: .infinity)
        } else {
            let visible = viewModel.visible(activities)
            List {
                Section {
                    Picker("Category", selection: $viewModel.filter) {
                        ForEach(ManageActivitiesViewModel.Filter.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                    Button {
                        viewModel.isAdding = true
                    } label: {
                        Label("Add Your Own Activity", systemImage: "plus.circle.fill")
                    }
                    .buttonStyle(BigButtonStyle(color: AppColors.primary))
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 12, leading: 0, bottom: 4, trailing: 0))
                }

                Section {
                    if visible.isEmpty {
                        Text("No activities match. Try another search or add a new one! ✨")
                            .font(AppTypography.body)
                            .foregroundStyle(AppColors.textMuted)
                            .frame(maxWidth: .infinity)
                            .listRowBackground(Color.clear)
                    }
                    ForEach(visible) { activity in
                        ManageActivityRow(activity: activity) {
                            viewModel.editing = activity
                        }
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 5, leading: 0, bottom: 5, trailing: 0))
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                viewModel.pendingDeletion = activity
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                            Button {
                                viewModel.editing = activity
                            } label: {
                                Label("Edit", systemImage: "pencil")
                            }
                            .tint(AppColors.secondary)
                        }
                    }
                } header: {
                    Text("\(visible.count) activities")
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.textMuted)
                        .textCase(nil)
                }

                settings
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .padding(.horizontal, AppSpacing.screenPadding)
        }
    }

    private var settings: some View {
        Section {
            Toggle(isOn: $endlessIdeas) {
                VStack(alignment: .leading, spacing: 2) {
                    Label("Endless ideas ♾️", systemImage: "sparkles")
                    Text("Mix fresh generated ideas into the wheel so it never runs out.")
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.textMuted)
                }
            }
            .tint(AppColors.primary)
            Toggle(isOn: $soundEnabled) {
                Label("Spin sounds", systemImage: soundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
            }
            .tint(AppColors.primary)
            Button {
                openAppSettings()
            } label: {
                HStack {
                    Label("Language", systemImage: "globe")
                    Spacer()
                    Text(AppLanguage.displayName)
                        .foregroundStyle(AppColors.textMuted)
                    Image(systemName: "arrow.up.forward.app")
                        .foregroundStyle(AppColors.textMuted)
                }
            }
            .accessibilityHint("Opens Settings, where you can choose the app language")
            Picker(selection: $appearance) {
                ForEach(AppAppearance.allCases) { option in
                    Label(option.title, systemImage: option.symbol).tag(option)
                }
            } label: {
                Label("Appearance", systemImage: "paintpalette.fill")
            }
            Button {
                showRestoreConfirmation = true
            } label: {
                Label("Restore default activities", systemImage: "arrow.counterclockwise")
            }
        } header: {
            Text("Settings")
                .font(AppTypography.headline)
                .foregroundStyle(AppColors.secondary)
                .textCase(nil)
        }
        .font(AppTypography.body)
        .listRowBackground(AppColors.card)
    }

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        if presentedAsSheet {
            ToolbarItem(placement: .cancellationAction) {
                Button("Done") { dismiss() }
                    .font(AppTypography.headline)
            }
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                viewModel.isAdding = true
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.title3)
            }
            .accessibilityLabel("Add activity")
        }
    }

    private func openAppSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            openURL(url)
        }
    }

    private var deletionBinding: Binding<Bool> {
        Binding(
            get: { viewModel.pendingDeletion != nil },
            set: { if !$0 { viewModel.pendingDeletion = nil } }
        )
    }

    private var messageBinding: Binding<Bool> {
        Binding(
            get: { viewModel.message != nil },
            set: { if !$0 { viewModel.message = nil } }
        )
    }
}

/// One activity in the Manage list. Tap to edit; swipe to delete.
struct ManageActivityRow: View {
    let activity: Activity
    let onEdit: () -> Void

    var body: some View {
        let item = activity.item
        HStack(spacing: AppSpacing.m) {
            Button(action: onEdit) {
                HStack(spacing: AppSpacing.m) {
                    EmojiBadge(emoji: item.emoji, color: AppColors.color(for: item.category), size: 46)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.title)
                            .font(AppTypography.headline)
                            .foregroundStyle(AppColors.text)
                            .lineLimit(2)
                        HStack(spacing: 6) {
                            Text("\(activity.category.emoji) \(DurationText.short(activity.duration))")
                            if activity.isCustom {
                                Text("Custom")
                                    .foregroundStyle(AppColors.purple)
                            }
                        }
                        .font(AppTypography.caption)
                        .foregroundStyle(AppColors.textMuted)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.forward")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(AppColors.textMuted)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint("Edit activity")
        }
        .padding(AppSpacing.m)
        .card(cornerRadius: AppSpacing.cornerSmall)
    }
}
