import Foundation

/// A small, fast, seedable random number generator (SplitMix64).
/// Used by tests so random behaviour can be reproduced exactly.
struct SeededRandomNumberGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

enum StableID {
    /// A UUID derived from text, identical across launches (unlike `Hasher`).
    static func uuid(for text: String) -> UUID {
        let bytes = Array(text.utf8)
        let first = fnv1a(bytes, seed: 0xCBF2_9CE4_8422_2325)
        let second = fnv1a(bytes, seed: 0x8422_2325_CBF2_9CE4)
        var raw = [UInt8](repeating: 0, count: 16)
        for index in 0..<8 {
            raw[index] = UInt8(truncatingIfNeeded: first >> (UInt64(index) * 8))
            raw[index + 8] = UInt8(truncatingIfNeeded: second >> (UInt64(index) * 8))
        }
        raw[6] = (raw[6] & 0x0F) | 0x50 // version 5 style
        raw[8] = (raw[8] & 0x3F) | 0x80 // RFC 4122 variant
        return UUID(uuid: (
            raw[0], raw[1], raw[2], raw[3], raw[4], raw[5], raw[6], raw[7],
            raw[8], raw[9], raw[10], raw[11], raw[12], raw[13], raw[14], raw[15]
        ))
    }

    private static func fnv1a(_ bytes: [UInt8], seed: UInt64) -> UInt64 {
        var hash = seed
        for byte in bytes {
            hash ^= UInt64(byte)
            hash = hash &* 0x0000_0100_0000_01B3
        }
        return hash
    }
}
