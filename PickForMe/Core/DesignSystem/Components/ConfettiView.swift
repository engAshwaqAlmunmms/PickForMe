import SwiftUI

/// A one-shot confetti burst that falls from the top of its frame.
struct ConfettiView: View {
    var pieceCount = 70

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pieces: [Piece] = []
    @State private var hasFallen = false

    struct Piece: Identifiable {
        let id: Int
        let x: CGFloat
        let drift: CGFloat
        let size: CGFloat
        let color: Color
        let spin: Double
        let delay: Double
        let duration: Double
        let isCircle: Bool
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                ForEach(pieces) { piece in
                    shape(for: piece)
                        .frame(width: piece.size, height: piece.isCircle ? piece.size : piece.size * 0.5)
                        .rotationEffect(.degrees(hasFallen ? piece.spin : 0))
                        .position(
                            x: piece.x * proxy.size.width + (hasFallen ? piece.drift : 0),
                            y: hasFallen ? proxy.size.height + 40 : -20
                        )
                        .opacity(hasFallen ? 0 : 1)
                        .animation(.easeIn(duration: piece.duration).delay(piece.delay), value: hasFallen)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onAppear {
            guard !reduceMotion, pieces.isEmpty else { return }
            pieces = (0..<pieceCount).map { index in
                Piece(
                    id: index,
                    x: .random(in: 0...1),
                    drift: .random(in: -60...60),
                    size: .random(in: 8...14),
                    color: AppColors.wheelColor(at: index),
                    spin: .random(in: 180...720),
                    delay: .random(in: 0...0.5),
                    duration: .random(in: 1.6...2.8),
                    isCircle: index.isMultiple(of: 3)
                )
            }
            DispatchQueue.main.async { hasFallen = true }
        }
    }

    @ViewBuilder
    private func shape(for piece: Piece) -> some View {
        if piece.isCircle {
            Circle().fill(piece.color)
        } else {
            RoundedRectangle(cornerRadius: 2).fill(piece.color)
        }
    }
}
