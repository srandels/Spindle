/// A small, fast, repeatable random number generator (SplitMix64).
///
/// Everything random in a tapestry comes from one of these, so the same seed
/// always weaves the same cloth.
public struct SeededRandom: RandomNumberGenerator, Sendable {
    private var state: UInt64

    public init(seed: UInt64) {
        state = seed
    }

    public mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        return mix(state)
    }
}

@inline(__always)
private func mix(_ value: UInt64) -> UInt64 {
    var z = value
    z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
    z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
    return z ^ (z >> 31)
}

/// A stateless hash of two integers and a seed, for values that must not
/// depend on the order in which they are asked for (per-thread jitter, the
/// ragged edge).
public func hash2(_ a: Int, _ b: Int, seed: UInt64) -> UInt64 {
    var h = seed &+ 0x9E37_79B9_7F4A_7C15
    h = mix(h ^ UInt64(bitPattern: Int64(a)))
    h = mix(h &+ 0x9E37_79B9_7F4A_7C15 ^ UInt64(bitPattern: Int64(b)) &* 0xD6E8_FEB8_6659_FD93)
    return h
}

extension SeededRandom {
    /// A whole number in `range`, which must not be empty.
    public mutating func int(in range: ClosedRange<Int>) -> Int {
        // Not `Int.random(in:using:)`: its algorithm may change between Swift
        // versions, and tapestries must weave the same everywhere.
        range.lowerBound + Int(next() % UInt64(range.count))
    }

    /// A number in 0..<1.
    public mutating func unit() -> Double {
        Double(next() >> 11) * (1.0 / 9_007_199_254_740_992.0)
    }

    /// A number in `range`.
    public mutating func double(in range: ClosedRange<Double>) -> Double {
        range.lowerBound + unit() * (range.upperBound - range.lowerBound)
    }
}
