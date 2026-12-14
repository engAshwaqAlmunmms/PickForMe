import SwiftUI

/// Playful scattered stars, hearts and sparkles used as background decoration.
struct StickerDecor: View {
    var seed: Int = 0

    private struct Sticker: Identifiable {
        let id: Int
        let symbol: String
        let color: Color
        let x: CGFloat
        let y: CGFloat
        let size: CGFloat
        let angle: Double
    }

    private var stickers: [Sticker] {
        let symbols = ["star.fill", "heart.fill", "sparkle", "circle.fill", "star.fill", "heart.fill"]
        var rng = SeededRandomNumberGenerator(seed: UInt64(seed) &+ 7)
        return (0..<7).map { index in
            Sticker(
                id: index,
                symbol: symbols[index % symbols.count],
                color: AppColors.wheelColor(at: index + seed),
                x: CGFloat.random(in: 0.05...0.95, using: &rng),
                y: CGFloat.random(in: 0.05...0.95, using: &rng),
                size: CGFloat.random(in: 10...22, using: &rng),
                angle: Double.random(in: -25...25, using: &rng)
            )
        }
    }

    var body: some View {
        GeometryReader { proxy in
            ForEach(stickers) { sticker in
                Image(systemName: sticker.symbol)
                    .font(.system(size: sticker.size, weight: .bold))
                    .foregroundStyle(sticker.color)
                    .rotationEffect(.degrees(sticker.angle))
                    .position(x: sticker.x * proxy.size.width, y: sticker.y * proxy.size.height)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
