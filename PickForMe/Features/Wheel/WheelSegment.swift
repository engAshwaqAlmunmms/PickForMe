import SwiftUI

/// The emoji and title printed on one slice.
struct WheelSegmentLabel: View {
    let item: ActivityItem
    let index: Int
    let count: Int
    let radius: CGFloat
    let foreground: Color

    private var labelWidth: CGFloat {
        // Roughly the arc length available at 60% of the radius, capped for few slices.
        let arc = 2 * .pi * radius * 0.6 / CGFloat(max(count, 1))
        return min(arc * 0.85, radius * 0.55)
    }

    private var fontSize: CGFloat {
        max(9, min(radius * 0.075, 15))
    }

    var body: some View {
        VStack(spacing: 2) {
            Text(item.emoji)
                .font(.system(size: fontSize * 1.9))
            Text(item.title)
                .font(.system(size: fontSize, weight: .heavy, design: .rounded))
                .foregroundStyle(foreground)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.5)
                .fixedSize(horizontal: false, vertical: false)
        }
        // A fixed box keeps long names inside their slice; the text shrinks to fit.
        .frame(width: labelWidth, height: radius * 0.42)
        .offset(y: -radius * 0.58)
        .rotationEffect(.degrees(WheelGeometry.centerAngle(of: index, count: count)))
        .accessibilityHidden(true)
    }
}
