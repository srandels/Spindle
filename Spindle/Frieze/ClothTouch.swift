import CoreGraphics
import LoomKit

/// One actor's place in the cloth: which scene, and which of its regions.
struct RegionID: Hashable {
    let scene: Int
    let region: Int
}

enum TouchEvent: Equatable {
    case enteredRegion(RegionID)
    case crossedRegionEdge(RegionID)
}

/// One ripple in the weave: where it began, how strong it is (0…1) and how far
/// from its centre it has travelled, in points.
struct Ripple: Equatable {
    var point: CGPoint
    var strength: Double
    var reach: Double
}

/// What touching the cloth does: figures glow under a finger, the weave
/// ripples, and a drag along the cloth looks back at what was woven. It never
/// changes what is woven and knows nothing of the narration.
struct ClothTouchModel {
    /// What the cloth is doing along its length.
    private enum Motion: Equatable {
        /// At the growing edge, following it.
        case home
        /// Under a finger.
        case held
        /// Let go while moving: picks a second.
        case gliding(Double)
        /// Still, for a moment, so that there is time to look.
        case resting(Double)
        case returning(from: Double, elapsed: Double)
    }

    /// Picks dragged back; 0 at rest.
    var lookBack: Double = 0
    private(set) var glow: [RegionID: Double] = [:]
    /// The glow as drawn: it follows `glow` softly, so no figure flashes on.
    private(set) var shownGlow: [RegionID: Double] = [:]
    /// Fingers down now, in view coordinates.
    private(set) var touches: [CGPoint] = []
    /// False where touching only moves the cloth (the Gallery): no glow, no
    /// ripple, no haptics.
    var answers = true
    /// False where there is no growing edge to go home to (the Gallery).
    var returnsHome = true

    private var inside: Set<RegionID> = []
    private var ages: [Double] = []
    private var fading: [(point: CGPoint, age: Double, sinceLift: Double)] = []
    private var motion = Motion.home
    private var limit: Double = 0
    /// Picks that fit in the view before the cloth has to move.
    private var room = Double.infinity
    /// 1 for a finger at rest, less while it draws the cloth along.
    private var press = 1.0

    static let glowSeconds = 2.0
    static let restSeconds = 2.5
    static let returnSeconds = 3.0
    static let rippleSeconds = 0.9
    static let rippleReach = 180.0
    static let rippleSpreadSeconds = 0.8
    static let glideSeconds = 0.5
    static let fastestGlide = 1_500.0

    /// True while anything here is changing from frame to frame.
    var isMoving: Bool {
        motion != .home || !touches.isEmpty || !fading.isEmpty || !shownGlow.isEmpty
    }

    /// Fingers moved, landed or lifted. Returns what a haptic might answer.
    mutating func touchesChanged(_ points: [CGPoint], geometry: ClothGeometry, scenes: [WovenScene]) -> [TouchEvent] {
        room = Double(geometry.length * 0.9 / geometry.threadSize)
        // A finger laid on moving cloth stops it.
        if !points.isEmpty, motion != .held {
            motion = .held
            press = 1
        }
        var newAges: [Double] = []
        for point in points {
            let same = touches.indices.min { distance(touches[$0], point) < distance(touches[$1], point) }
            if let same, distance(touches[same], point) < 44 { newAges.append(ages[same]) } else { newAges.append(0) }
        }
        if answers {
            // A finger that lifted leaves a ripple that dies away.
            for (old, age) in zip(touches, ages) where !points.contains(where: { distance($0, old) < 44 }) {
                fading.append((point: old, age: age, sinceLift: 0))
            }
            if fading.count > 4 { fading.removeFirst(fading.count - 4) }
        }
        touches = points
        ages = newAges
        guard answers else {
            inside = []
            return []
        }
        var now: Set<RegionID> = []
        for point in points {
            let p = geometry.clothPoint(point)
            for scene in scenes {
                for (i, r) in scene.regions.enumerated()
                where p.x >= CGFloat(r.x) && p.x < CGFloat(r.x + r.width) && p.y >= CGFloat(r.y) && p.y < CGFloat(r.y + r.height) {
                    now.insert(RegionID(scene: scene.index, region: i))
                }
            }
        }
        var events: [TouchEvent] = []
        for id in now.subtracting(inside).sorted(by: { ($0.scene, $0.region) < ($1.scene, $1.region) }) {
            events.append(.enteredRegion(id))
        }
        // Lifting a finger is not crossing an edge; sliding off is.
        if !points.isEmpty {
            for id in inside.subtracting(now).sorted(by: { ($0.scene, $0.region) < ($1.scene, $1.region) }) {
                events.append(.crossedRegionEdge(id))
            }
        }
        for id in now { glow[id] = 1 }
        inside = now
        return events
    }

    mutating func dragged(byPicks picks: Double, maxLookBack: Double) {
        motion = .held
        press = 0.35
        limit = max(maxLookBack, 0)
        lookBack = min(max(lookBack + picks, 0), limit)
    }

    /// Let go, perhaps still moving, at `velocity` picks a second.
    mutating func released(velocity: Double = 0) {
        press = 1
        if lookBack <= 0, velocity <= 0 {
            lookBack = 0
            motion = .home
        } else if abs(velocity) > 30 {
            motion = .gliding(min(max(velocity, -ClothTouchModel.fastestGlide), ClothTouchModel.fastestGlide))
        } else {
            motion = .resting(0)
        }
    }

    /// The cloth has been laid the other way, `scale` times as many picks to a
    /// scene. Stay at the same place in the story; let everything else go.
    mutating func turned(scale: Double) {
        touches = []
        ages = []
        fading = []
        inside = []
        glow = [:]
        shownGlow = [:]
        press = 1
        room = .infinity
        lookBack *= scale
        motion = lookBack > 0 ? .resting(0) : .home
    }

    /// How many picks lie beyond the view's leading edge when the cloth is at rest.
    func hiddenPicks(edge: Double) -> Double { max(edge - room, 0) }

    /// The cloth grew while someone was looking back. What they are looking at
    /// stays where it is: the new picks are added out of sight.
    mutating func clothGrew(from old: Double, to new: Double, firstPick: Int) {
        limit = max(hiddenPicks(edge: new) - Double(firstPick), 0)
        guard lookBack > 0 else { return }
        if case .returning = motion {} else { lookBack += hiddenPicks(edge: new) - hiddenPicks(edge: old) }
        lookBack = min(max(lookBack, 0), limit)
    }

    /// Moves time on: glow fades over two seconds, a lifted finger's ripple
    /// over nine tenths of one, and the cloth glides, rests and eases home.
    mutating func step(dt: Double) {
        guard dt > 0 else { return }
        for (id, value) in glow where !inside.contains(id) {
            let next = value - dt / ClothTouchModel.glowSeconds
            glow[id] = next > 0 ? next : nil
        }
        let follow = 1 - exp(-dt / 0.12)
        for id in Set(glow.keys).union(shownGlow.keys) {
            let target = glow[id] ?? 0, shown = shownGlow[id] ?? 0
            let next = shown + (target - shown) * follow
            shownGlow[id] = target == 0 && next < 0.01 ? nil : next
        }
        for i in ages.indices { ages[i] += dt }
        fading = fading.compactMap { ripple in
            let sinceLift = ripple.sinceLift + dt
            return sinceLift < ClothTouchModel.rippleSeconds ? (point: ripple.point, age: ripple.age + dt, sinceLift: sinceLift) : nil
        }
        move(dt: dt)
    }

    private mutating func move(dt: Double) {
        switch motion {
        case .home, .held:
            break
        case .gliding(let velocity):
            let tau = ClothTouchModel.glideSeconds
            let left = exp(-dt / tau)
            let next = lookBack + velocity * tau * (1 - left)
            lookBack = min(max(next, 0), limit)
            if lookBack <= 0 {
                motion = .home
            } else if lookBack != next || abs(velocity * left) < 6 {
                motion = .resting(0)
            } else {
                motion = .gliding(velocity * left)
            }
        case .resting(let waited):
            guard lookBack > 0 else {
                motion = .home
                return
            }
            guard returnsHome else { return }
            motion = waited + dt >= ClothTouchModel.restSeconds ? .returning(from: lookBack, elapsed: 0) : .resting(waited + dt)
        case .returning(let from, let elapsed):
            // A long way home takes longer, so the cloth never rushes past.
            let seconds = min(max(ClothTouchModel.returnSeconds, from / 300), 6)
            let t = min((elapsed + dt) / seconds, 1)
            lookBack = t >= 1 ? 0 : from * (1 - t * t * (3 - 2 * t))
            motion = t >= 1 ? .home : .returning(from: from, elapsed: elapsed + dt)
        }
    }

    /// Up to four ripples.
    var ripples: [Ripple] {
        guard answers else { return [] }
        func reach(_ age: Double) -> Double {
            let t = min(age / ClothTouchModel.rippleSpreadSeconds, 1)
            return ClothTouchModel.rippleReach * (1 - (1 - t) * (1 - t))
        }
        var all = zip(touches, ages).map { Ripple(point: $0, strength: press, reach: reach($1)) }
        all += fading.map { Ripple(point: $0.point, strength: 1 - $0.sinceLift / ClothTouchModel.rippleSeconds, reach: reach($0.age)) }
        return Array(all.prefix(4))
    }

    private func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat { hypot(a.x - b.x, a.y - b.y) }
}
