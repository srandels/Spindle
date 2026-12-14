import QuartzCore

/// Calls back once for every frame the screen draws.
final class FrameDriver: NSObject {
    private var link: CADisplayLink?
    private var onFrame: ((TimeInterval) -> Void)?

    func start(_ onFrame: @escaping (TimeInterval) -> Void) {
        stop()
        self.onFrame = onFrame
        let link = CADisplayLink(target: self, selector: #selector(frame))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func stop() {
        link?.invalidate()
        link = nil
        onFrame = nil
    }

    @objc private func frame() {
        onFrame?(CACurrentMediaTime())
    }
}
