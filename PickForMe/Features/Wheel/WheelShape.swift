import SwiftUI

/// A pie slice. Angles are measured clockwise from 12 o'clock, like `WheelGeometry`.
struct WheelSliceShape: Shape {
    var startDegrees: Double
    var endDegrees: Double

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        var path = Path()
        path.move(to: center)
        // SwiftUI's 0° points to 3 o'clock, so shift by -90°.
        // With SwiftUI's flipped y axis, `clockwise: false` draws visually clockwise.
        path.addArc(
            center: center,
            radius: radius,
            startAngle: .degrees(startDegrees - 90),
            endAngle: .degrees(endDegrees - 90),
            clockwise: false
        )
        path.closeSubpath()
        return path
    }
}

/// The spinning part of the wheel: slices, labels and rim lights.
struct WheelFace: View {
    let items: [ActivityItem]
    let highlightedIndex: Int?

    var body: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)
            let radius = size / 2
            ZStack {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    let start = WheelGeometry.startAngle(of: index, count: items.count)
                    let end = start + WheelGeometry.segmentAngle(count: items.count)
                    WheelSliceShape(startDegrees: start, endDegrees: end)
                        .fill(AppColors.wheelColor(at: colorIndex(index)))
                        .overlay(
                            WheelSliceShape(startDegrees: start, endDegrees: end)
                                .stroke(Color.white.opacity(0.9), lineWidth: 2)
                        )
                        .opacity(dimmed(index) ? 0.45 : 1)
                    WheelSegmentLabel(
                        item: item,
                        index: index,
                        count: items.count,
                        radius: radius,
                        foreground: AppColors.onWheelColor(at: colorIndex(index))
                    )
                    .opacity(dimmed(index) ? 0.5 : 1)
                }
                if let highlightedIndex, items.indices.contains(highlightedIndex) {
                    let start = WheelGeometry.startAngle(of: highlightedIndex, count: items.count)
                    WheelSliceShape(startDegrees: start, endDegrees: start + WheelGeometry.segmentAngle(count: items.count))
                        .stroke(Color.white, lineWidth: 6)
                }
                rimLights(count: max(items.count * 2, 12), radius: radius)
            }
            .frame(width: size, height: size)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    /// With an odd number of slices the first and last would share a color; nudge the last one.
    private func colorIndex(_ index: Int) -> Int {
        let palette = AppColors.wheel.count
        if index == items.count - 1, items.count > 1, index % palette == 0 {
            return index + 1
        }
        return index
    }

    private func dimmed(_ index: Int) -> Bool {
        guard let highlightedIndex else { return false }
        return highlightedIndex != index
    }

    private func rimLights(count: Int, radius: CGFloat) -> some View {
        ForEach(0..<count, id: \.self) { light in
            Circle()
                .fill(light.isMultiple(of: 2) ? Color.white : AppColors.yellow)
                .frame(width: radius * 0.05, height: radius * 0.05)
                .offset(y: -radius * 0.93)
                .rotationEffect(.degrees(Double(light) * 360 / Double(count)))
        }
    }
}
