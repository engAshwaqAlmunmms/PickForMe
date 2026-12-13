import SwiftUI
import SwiftData

struct HistoryView: View {
    @Environment(AppCoordinator.self) private var coordinator
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ActivityHistory.selectedAt, order: .reverse) private var history: [ActivityHistory]

    @State private var viewModel = HistoryViewModel()
    @State private var showClearConfirmation = false

    var body: some View {
        @Bindable var coordinator = coordinator
        NavigationStack(path: $coordinator.historyPath) {
            content
                .navigationTitle("History")
                .toolbar {
                    if !history.isEmpty {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Clear", role: .destructive) { showClearConfirmation = true }
                                .foregroundStyle(AppColors.primary)
                        }
                    }
                }
                .confirmationDialog("Clear all history?", isPresented: $showClearConfirmation, titleVisibility: .visible) {
                    Button("Clear History", role: .destructive, action: clearAll)
                } message: {
                    Text("This removes every past pick. Your activities stay as they are.")
                }
                .navigationDestination(for: AppCoordinator.Route.self) { route in
                    RouteDestination(route: route, context: .history)
                }
                .appBackground()
        }
    }

    @ViewBuilder
    private var content: some View {
        if history.isEmpty {
            EmptyStateView(
                emoji: "🗺️",
                title: "No activities yet!",
                message: "Your adventures will appear here.",
                actionTitle: "Spin the wheel"
            ) {
                coordinator.selectedTab = .home
            }
            .frame(maxHeight: .infinity)
        } else {
            let sections = viewModel.sections(from: history)
            List {
                Section {
                    Picker("Filter", selection: $viewModel.filter) {
                        ForEach(HistoryViewModel.Filter.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                }
                if sections.isEmpty {
                    Text(viewModel.filter == .completed
                         ? LocalizedStringKey("Nothing completed yet. You've got this! 💪")
                         : LocalizedStringKey("Everything is done. Amazing! 🎉"))
                        .font(AppTypography.body)
                        .foregroundStyle(AppColors.textMuted)
                        .frame(maxWidth: .infinity)
                        .listRowBackground(Color.clear)
                }
                ForEach(sections) { section in
                    Section {
                        ForEach(section.entries) { entry in
                            Button {
                                coordinator.showHistoryDetails(entry.item, historyID: entry.id)
                            } label: {
                                HistoryRow(entry: entry, showsDate: false)
                            }
                            .buttonStyle(.plain)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    delete(entry)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                            .contextMenu {
                                Button(role: .destructive) { delete(entry) } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    } header: {
                        Text(HistoryViewModel.title(for: section.day))
                            .font(AppTypography.headline)
                            .foregroundStyle(AppColors.secondary)
                            .textCase(nil)
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .padding(.horizontal, AppSpacing.screenPadding)
        }
    }

    private func delete(_ entry: ActivityHistory) {
        withAnimation {
            modelContext.delete(entry)
            try? modelContext.save()
        }
    }

    private func clearAll() {
        withAnimation {
            for entry in history { modelContext.delete(entry) }
            try? modelContext.save()
        }
    }
}
