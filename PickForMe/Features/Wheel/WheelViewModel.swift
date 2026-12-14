import SwiftUI

@MainActor
@Observable
final class WheelViewModel {
    let mode: SpinMode

    /// The activities currently printed on the wheel.
    private(set) var deck: [ActivityItem] = []
    /// Total rotation in degrees (clockwise). Animated by the view.
    var rotation: Double = 0
    private(set) var isSpinning = false
    /// The slice that won the last spin, highlighted until the next change.
    private(set) var highlightedIndex: Int?

    @ObservationIgnored var composer = DeckComposer()
    @ObservationIgnored private var library: [ActivityItem] = []
    @ObservationIgnored private var recentKeys: Set<String> = []
    @ObservationIgnored private var needsRefreshAfterSpin = false
    @ObservationIgnored private let feedback = SpinFeedback()

    init(mode: SpinMode) {
        self.mode = mode
    }

    var hasEnoughActivities: Bool { deck.count >= SpinEngine.minimumActivities }
    var canSpin: Bool { !isSpinning && hasEnoughActivities }

    /// Called whenever the enabled activities or the history change.
    /// Keeps slices that still exist (with their latest edits) and fills the gaps.
    func update(library: [ActivityItem], recentKeys: Set<String>, endlessIdeas: Bool) {
        self.library = library
        self.recentKeys = recentKeys
        composer.ideas = endlessIdeas ? IdeaGenerator() : nil
        guard !isSpinning else {
            needsRefreshAfterSpin = true
            return
        }
        rebuildDeck(keepingCurrent: true)
    }

    /// New random set of activities on the wheel.
    func shuffle() {
        guard !isSpinning else { return }
        withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
            rebuildDeck(keepingCurrent: false)
        }
    }

    func spin(reduceMotion: Bool, onFinish: @escaping (ActivityItem) -> Void) {
        guard canSpin else { return }
        var rng = SystemRandomNumberGenerator()
        // 1. Decide the winner. 2. Animate to it.
        guard let outcome = SpinEngine.spin(deck: deck, currentRotation: rotation, using: &rng) else { return }

        isSpinning = true
        highlightedIndex = nil
        feedback.prepare()
        feedback.spinStarted()

        let duration = reduceMotion ? SpinEngine.reducedMotionDuration : SpinEngine.duration
        withAnimation(.timingCurve(0.12, 0.72, 0.18, 1, duration: duration)) {
            rotation = outcome.targetRotation
        } completion: { [weak self] in
            Task { @MainActor in
                self?.finishSpin(outcome, onFinish: onFinish)
            }
        }
    }

    private func finishSpin(_ outcome: SpinOutcome, onFinish: (ActivityItem) -> Void) {
        // Keep the angle small without any visible jump (same angle modulo 360°).
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            rotation = WheelGeometry.normalized(rotation)
        }
        isSpinning = false
        highlightedIndex = outcome.index
        feedback.spinEnded()
        onFinish(outcome.item)

        if needsRefreshAfterSpin {
            needsRefreshAfterSpin = false
            rebuildDeck(keepingCurrent: true)
        }
    }

    private func rebuildDeck(keepingCurrent: Bool) {
        var rng = SystemRandomNumberGenerator()
        var keeping: [ActivityItem] = []
        if keepingCurrent {
            let latest = Dictionary(library.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            keeping = deck.compactMap { item -> ActivityItem? in
                switch item.source {
                case .library(let id):
                    return latest[id] // nil if deleted or disabled
                case .generated:
                    return item
                }
            }
        }
        let newDeck = composer.compose(
            mode: mode,
            library: library,
            recentKeys: recentKeys,
            keeping: keeping,
            using: &rng
        )
        if newDeck != deck {
            deck = newDeck
            highlightedIndex = nil
        }
    }
}
