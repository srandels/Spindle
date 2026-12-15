import QuartzCore

/// Calls back once for every frame the screen draws.
final class FrameDriver: NSObject {
    private var link: CADisplayLink?
    private var onFrame: ((TimeInterval) -> Void)?

    /// True while something moves under a finger: up to 120 frames a second on
    /// screens that can. The loom alone needs no more than 60, which spares the battery.
    var quick = false {
        didSet { if quick != oldValue { setRate() } }
    }

    /// At most 30 frames a second, for what moves so slowly that more would not be seen.
    var calm = false {
        didSet { if calm != oldValue { setRate() } }
    }

    var isRunning: Bool { link != nil }

    func start(_ onFrame: @escaping (TimeInterval) -> Void) {
        stop()
        self.onFrame = onFrame
        let link = CADisplayLink(target: self, selector: #selector(frame))
        self.link = link
        setRate()
        link.add(to: .main, forMode: .common)
    }

    func stop() {
        link?.invalidate()
        link = nil
        onFrame = nil
    }

    private func setRate() {
        link?.preferredFrameRateRange = quick ? CAFrameRateRange(minimum: 80, maximum: 120, preferred: 120)
            : calm ? CAFrameRateRange(minimum: 15, maximum: 30, preferred: 30)
            : CAFrameRateRange(minimum: 30, maximum: 60, preferred: 60)
    }

    @objc private func frame() {
        onFrame?(CACurrentMediaTime())
    }
}
