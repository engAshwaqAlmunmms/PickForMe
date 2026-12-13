import Foundation

/// Pure angle math for the wheel.
///
/// Conventions:
/// - Angles are in degrees, measured clockwise from 12 o'clock (where the pointer sits).
/// - Segment `i` covers `[i * a, (i + 1) * a)` in the wheel's own coordinates, where `a = 360 / count`.
/// - `rotation` is how far the whole wheel has been turned clockwise.
///   After a rotation `R`, the wheel angle under the fixed pointer is `(-R) mod 360`.
enum WheelGeometry {
    static func segmentAngle(count: Int) -> Double {
        precondition(count > 0, "A wheel needs at least one segment")
        return 360 / Double(count)
    }

    static func startAngle(of index: Int, count: Int) -> Double {
        Double(index) * segmentAngle(count: count)
    }

    static func centerAngle(of index: Int, count: Int) -> Double {
        startAngle(of: index, count: count) + segmentAngle(count: count) / 2
    }

    /// Wraps any angle into `0..<360`.
    static func normalized(_ angle: Double) -> Double {
        let remainder = angle.truncatingRemainder(dividingBy: 360)
        let positive = remainder < 0 ? remainder + 360 : remainder
        return positive >= 360 ? 0 : positive
    }

    /// The segment currently under the pointer for a given wheel rotation.
    static func index(underPointerForRotation rotation: Double, count: Int) -> Int {
        let local = normalized(-rotation)
        let index = Int(local / segmentAngle(count: count))
        return min(max(index, 0), count - 1)
    }

    /// The final rotation that makes the wheel stop with the pointer on `index`.
    ///
    /// - Parameters:
    ///   - current: The wheel's rotation before spinning.
    ///   - fullSpins: Extra full turns, for drama.
    ///   - jitter: Where inside the segment to land, as a fraction of the segment
    ///     (`-0.5...0.5`, clamped to stay safely away from the borders).
    /// - Returns: A rotation that is always greater than `current`, so the wheel only turns clockwise.
    static func targetRotation(current: Double, index: Int, count: Int, fullSpins: Int, jitter: Double = 0) -> Double {
        let segment = segmentAngle(count: count)
        let safeJitter = min(max(jitter, -0.4), 0.4)
        let landingAngle = centerAngle(of: index, count: count) + safeJitter * segment
        let targetRemainder = normalized(-landingAngle)
        let delta = normalized(targetRemainder - normalized(current))
        return current + Double(max(fullSpins, 0)) * 360 + delta
    }
}
