import Foundation

struct SpinOutcome: Equatable {
    let index: Int
    let item: ActivityItem
    let targetRotation: Double
    let fullSpins: Int
}

/// Chooses the winner first, then works out the rotation that shows it.
/// The animation only replays a decision that has already been made.
enum SpinEngine {
    static let minimumActivities = 2
    static let duration: Double = 4.6
    static let reducedMotionDuration: Double = 1.2
    static let spinRange = 5...7

    static func spin<R: RandomNumberGenerator>(
        deck: [ActivityItem],
        currentRotation: Double,
        using rng: inout R
    ) -> SpinOutcome? {
        guard deck.count >= minimumActivities else { return nil }
        let index = Int.random(in: deck.indices, using: &rng)
        let spins = Int.random(in: spinRange, using: &rng)
        let jitter = Double.random(in: -0.35...0.35, using: &rng)
        let target = WheelGeometry.targetRotation(
            current: currentRotation,
            index: index,
            count: deck.count,
            fullSpins: spins,
            jitter: jitter
        )
        return SpinOutcome(index: index, item: deck[index], targetRotation: target, fullSpins: spins)
    }
}
