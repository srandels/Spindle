import SwiftUI

/// Screens arrive the way cloth is unrolled: revealed from the leading edge.
private struct ClothReveal: ViewModifier {
    let progress: CGFloat

    func body(content: Content) -> some View {
        content.mask(alignment: .leading) {
            GeometryReader { proxy in
                // Reaches past the view on every side: the cloth runs on under
                // the edges of the screen, which this view knows nothing of.
                let spill: CGFloat = 200
                Rectangle()
                    .frame(width: (proxy.size.width + spill * 2) * progress, height: proxy.size.height + spill * 2)
                    .offset(x: -spill, y: -spill)
            }
        }
    }
}

extension AnyTransition {
    /// Unrolls from the leading edge over 0.6 s.
    static var cloth: AnyTransition {
        .modifier(active: ClothReveal(progress: 0), identity: ClothReveal(progress: 1))
    }

    /// With Reduce Motion, a plain fade instead.
    static func cloth(reduceMotion: Bool) -> AnyTransition {
        reduceMotion ? .opacity : .cloth
    }
}

extension Animation {
    static func cloth(reduceMotion: Bool) -> Animation {
        reduceMotion ? .linear(duration: 0.2) : .easeInOut(duration: 0.6)
    }
}
