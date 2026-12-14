import SwiftUI

/// The fixed pin at 12 o'clock. It never rotates.
struct WheelPointer: View {
    var body: some View {
        PointerShape()
            .fill(AppColors.text)
            .overlay(PointerShape().stroke(Color.white, lineWidth: 4))
            .frame(width: 38, height: 46)
            .shadow(color: AppColors.shadow.opacity(0.3), radius: 4, y: 3)
            .overlay(
                Circle()
                    .fill(AppColors.yellow)
                    .frame(width: 12, height: 12)
                    .offset(y: -8)
            )
            .accessibilityHidden(true)
    }
}

/// A rounded drop pointing down.
struct PointerShape: Shape {
    func path(in rect: CGRect) -> Path {
        let radius = rect.width / 2
        let circleCenter = CGPoint(x: rect.midX, y: rect.minY + radius)
        var path = Path()
        path.addArc(center: circleCenter, radius: radius, startAngle: .degrees(150), endAngle: .degrees(30), clockwise: false)
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
