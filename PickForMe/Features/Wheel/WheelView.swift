import SwiftUI
import SwiftData

struct WheelView: View {
    @Environment(AppCoordinator.self) private var coordinator
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(SpinFeedback.soundEnabledKey) private var soundEnabled = true
    @AppStorage(AppSettings.endlessIdeasKey) private var endlessIdeas = true

    /// Every activity in the library goes on the wheel.
    @Query(sort: \Activity.title) private var activities: [Activity]
    @Query(sort: \ActivityHistory.selectedAt, order: .reverse) private var history: [ActivityHistory]

    @State private var viewModel: WheelViewModel
    @State private var showEditor = false

    init(mode: SpinMode) {
        _viewModel = State(initialValue: WheelViewModel(mode: mode))
    }

    var body: some View {
        VStack(spacing: AppSpacing.l) {
            header
            wheel
            controls
        }
        .padding(AppSpacing.screenPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .appBackground()
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    soundEnabled.toggle()
                } label: {
                    Image(systemName: soundEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                        .foregroundStyle(AppColors.secondary)
                }
                .accessibilityLabel(soundEnabled ? Text("Mute sounds") : Text("Unmute sounds"))
            }
        }
        .navigationBarBackButtonHidden(viewModel.isSpinning)
        .sheet(isPresented: $showEditor) {
            ManageActivitiesView(presentedAsSheet: true, initialCategory: editorCategory)
        }
        .onAppear(perform: refreshDeck)
        .onChange(of: librarySignature) { refreshDeck() }
        .onChange(of: history.count) { refreshDeck() }
        .onChange(of: endlessIdeas) { refreshDeck() }
    }

    // MARK: Sections

    private var header: some View {
        VStack(spacing: AppSpacing.s) {
            Text("Ready? Let's Spin!")
                .font(AppTypography.title)
                .foregroundStyle(AppColors.text)
            Chip(text: viewModel.mode.title, emoji: viewModel.mode.emoji, color: AppColors.color(for: viewModel.mode))
        }
    }

    private var wheel: some View {
        ZStack {
            Circle()
                .fill(AppColors.card)
                .shadow(color: AppColors.secondary.opacity(0.25), radius: 18, y: 10)
                .padding(-10)

            if viewModel.hasEnoughActivities {
                WheelFace(items: viewModel.deck, highlightedIndex: viewModel.highlightedIndex)
                    .rotationEffect(.degrees(viewModel.rotation))
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(wheelAccessibilityLabel)
            } else {
                notEnoughActivities
            }

            spinButton
        }
        .overlay(alignment: .top) {
            WheelPointer()
                .offset(y: -26)
        }
        .aspectRatio(1, contentMode: .fit)
        .padding(.horizontal, AppSpacing.s)
        .padding(.top, AppSpacing.l)
        .frame(maxWidth: 420)
    }

    private var spinButton: some View {
        Button {
            viewModel.spin(reduceMotion: reduceMotion) { item in
                recordAndShowResult(item)
            }
        } label: {
            Text("SPIN")
                .font(.system(size: 20, weight: .black, design: .rounded))
                .foregroundStyle(AppColors.hotPink)
                .frame(width: 84, height: 84)
                .background(Circle().fill(Color.white))
                .overlay(Circle().stroke(AppColors.yellow, lineWidth: 6))
                .shadow(color: AppColors.shadow.opacity(0.25), radius: 8, y: 4)
        }
        .buttonStyle(.plain)
        .disabled(!viewModel.canSpin)
        .opacity(viewModel.hasEnoughActivities ? 1 : 0)
        .accessibilityLabel("Spin the wheel")
        .accessibilityHint(viewModel.isSpinning ? Text("The wheel is spinning") : Text("Picks a random activity"))
    }

    private var notEnoughActivities: some View {
        VStack(spacing: AppSpacing.s) {
            Text("🎡").font(.system(size: 48))
            Text("Add at least 2 activities to spin the wheel.")
                .font(AppTypography.headline)
                .foregroundStyle(AppColors.text)
                .multilineTextAlignment(.center)
            Button("Edit Activities") { showEditor = true }
                .buttonStyle(BigButtonStyle(color: AppColors.secondary))
                .frame(maxWidth: 220)
        }
        .padding(AppSpacing.xxl)
    }

    private var controls: some View {
        HStack(spacing: AppSpacing.m) {
            Button {
                viewModel.shuffle()
            } label: {
                Label("Shuffle", systemImage: "shuffle")
            }
            .buttonStyle(OutlineButtonStyle(color: AppColors.secondary))
            .disabled(viewModel.isSpinning)
            .accessibilityHint("Puts a new set of activities on the wheel")

            Button {
                showEditor = true
            } label: {
                Label("Edit Activities", systemImage: "pencil")
            }
            .buttonStyle(OutlineButtonStyle(color: AppColors.primary))
            .disabled(viewModel.isSpinning)
        }
        .padding(.top, AppSpacing.l)
    }

    // MARK: Data

    private var editorCategory: ActivityCategory? {
        switch viewModel.mode {
        case .atHome: .atHome
        case .goOut: .goOut
        case .surprise: nil
        }
    }

    private var librarySignature: [String] {
        activities.map {
            "\($0.id)|\($0.title)|\($0.emoji)|\($0.categoryRaw)|\($0.duration)|\($0.details.count)|\($0.instructions.count)|\($0.requiredItems.count)|\($0.difficultyRaw)"
        }
    }

    private var recentKeys: Set<String> {
        Set(history.prefix(20).map { $0.item.dedupeKey })
    }

    private var wheelAccessibilityLabel: String {
        let names = viewModel.deck.map(\.title).joined(separator: ", ")
        return String(localized: "Wheel with \(viewModel.deck.count) activities: \(names)")
    }

    private func refreshDeck() {
        viewModel.update(library: activities.map(\.item), recentKeys: recentKeys, endlessIdeas: endlessIdeas)
    }

    private func recordAndShowResult(_ item: ActivityItem) {
        let entry = ActivityHistory(item: item)
        modelContext.insert(entry)
        try? modelContext.save()
        coordinator.showResult(item, historyID: entry.id)
    }
}
