import XCTest
@testable import LoomKit

final class SeededRandomTests: XCTestCase {
    func testSameSeedSameSequence() {
        var a = SeededRandom(seed: 42), b = SeededRandom(seed: 42)
        for _ in 0..<100 { XCTAssertEqual(a.next(), b.next()) }
    }

    func testDifferentSeedsDiffer() {
        var a = SeededRandom(seed: 1), b = SeededRandom(seed: 2)
        let xs = (0..<8).map { _ in a.next() }, ys = (0..<8).map { _ in b.next() }
        XCTAssertNotEqual(xs, ys)
    }

    /// The published SplitMix64 reference value for seed 0.
    func testKnownVector() {
        var r = SeededRandom(seed: 0)
        XCTAssertEqual(r.next(), 0xE220_A839_7B1D_CDAF)
    }

    func testHash2IsStableAndSpreads() {
        XCTAssertEqual(hash2(3, 7, seed: 9), hash2(3, 7, seed: 9))
        XCTAssertNotEqual(hash2(3, 7, seed: 9), hash2(7, 3, seed: 9))
        XCTAssertNotEqual(hash2(3, 7, seed: 9), hash2(3, 7, seed: 10))
        var seen = Set<UInt64>()
        for i in 0..<1000 { seen.insert(hash2(i, i * 31 % 17, seed: 5)) }
        XCTAssertGreaterThanOrEqual(seen.count, 990)
    }
}
