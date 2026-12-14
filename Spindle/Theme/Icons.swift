import SwiftUI

/// The app's few icons, drawn as brush strokes rather than taken from a set.
enum LoomIcon: CaseIterable {
    case close, pause, play, moon, back, flame, sun, backThirty, settings

    func view(size: CGFloat, color: Color = Theme.slip) -> some View {
        IconShape(icon: self)
            .stroke(color, style: StrokeStyle(lineWidth: self == .close ? 3 : 2.4, lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size)
    }
}

private struct IconShape: Shape {
    let icon: LoomIcon

    func path(in rect: CGRect) -> Path {
        // Drawn in a unit square, slightly off true on purpose.
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height) }
        var path = Path()
        switch icon {
        case .close:
            path.move(to: p(0.16, 0.14))
            path.addQuadCurve(to: p(0.86, 0.84), control: p(0.47, 0.53))
            path.move(to: p(0.85, 0.15))
            path.addQuadCurve(to: p(0.14, 0.86), control: p(0.53, 0.47))
        case .pause:
            path.move(to: p(0.33, 0.14))
            path.addQuadCurve(to: p(0.32, 0.86), control: p(0.35, 0.5))
            path.move(to: p(0.67, 0.15))
            path.addQuadCurve(to: p(0.68, 0.85), control: p(0.65, 0.5))
        case .play:
            path.move(to: p(0.26, 0.14))
            path.addQuadCurve(to: p(0.84, 0.5), control: p(0.58, 0.29))
            path.addQuadCurve(to: p(0.27, 0.86), control: p(0.57, 0.71))
            path.addQuadCurve(to: p(0.26, 0.14), control: p(0.23, 0.5))
        case .moon:
            path.move(to: p(0.66, 0.1))
            path.addQuadCurve(to: p(0.7, 0.9), control: p(-0.12, 0.46))
            path.addQuadCurve(to: p(0.66, 0.1), control: p(0.36, 0.5))
        case .back:
            path.move(to: p(0.62, 0.14))
            path.addQuadCurve(to: p(0.24, 0.5), control: p(0.44, 0.3))
            path.addQuadCurve(to: p(0.63, 0.86), control: p(0.42, 0.72))
        case .flame:
            path.move(to: p(0.5, 0.08))
            path.addQuadCurve(to: p(0.78, 0.62), control: p(0.86, 0.34))
            path.addQuadCurve(to: p(0.5, 0.92), control: p(0.76, 0.9))
            path.addQuadCurve(to: p(0.22, 0.6), control: p(0.22, 0.9))
            path.addQuadCurve(to: p(0.5, 0.08), control: p(0.24, 0.36))
            path.move(to: p(0.5, 0.52))
            path.addQuadCurve(to: p(0.5, 0.8), control: p(0.64, 0.68))
        case .sun:
            path.addEllipse(in: CGRect(x: rect.minX + rect.width * 0.34, y: rect.minY + rect.height * 0.34,
                                       width: rect.width * 0.32, height: rect.height * 0.32))
            for i in 0..<8 {
                let a = CGFloat(i) * .pi / 4 + 0.1
                path.move(to: p(0.5 + cos(a) * 0.3, 0.5 + sin(a) * 0.3))
                path.addLine(to: p(0.5 + cos(a) * 0.44, 0.5 + sin(a) * 0.44))
            }
        case .backThirty:
            // Most of a circle, turning backwards, with an arrowhead at its tip.
            path.addArc(center: p(0.5, 0.54), radius: rect.width * 0.36, startAngle: .degrees(-60), endAngle: .degrees(210), clockwise: false)
            path.move(to: p(0.19, 0.36))
            path.addLine(to: p(0.17, 0.12))
            path.move(to: p(0.19, 0.36))
            path.addLine(to: p(0.42, 0.31))
        case .settings:
            // Three threads, each with a bead to slide along it.
            for (y, bead) in [(0.2, 0.68), (0.5, 0.3), (0.8, 0.58)] as [(CGFloat, CGFloat)] {
                path.move(to: p(0.06, y + 0.01))
                path.addLine(to: p(bead - 0.1, y))
                path.move(to: p(bead + 0.1, y))
                path.addLine(to: p(0.94, y - 0.01))
                path.addEllipse(in: CGRect(x: rect.minX + (bead - 0.1) * rect.width, y: rect.minY + (y - 0.1) * rect.height,
                                           width: rect.width * 0.2, height: rect.height * 0.2))
            }
        }
        return path
    }
}
