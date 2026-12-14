import Foundation

public enum ClothError: Error, Equatable {
    case corrupt
}

/// The woven cloth: a grid of thread colours with a fixed number of threads
/// across and a growing number of picks.
///
/// A pick is one pass of the weft. In a hanging cloth a pick is a row and
/// positions count from the left; in a frieze a pick is a column and
/// positions count from the top. `Cloth` does not know which.
///
/// Picks are numbered from the start of the weaving and keep their numbers
/// when old picks are dropped.
public struct Cloth: Equatable, Sendable {
    public let across: Int

    /// Pick-major: every thread of the oldest held pick, then the next.
    private var threads: [UInt8] = []
    public private(set) var firstPick = 0

    public init(across: Int) {
        precondition(across > 0 && across <= Int(UInt16.max))
        self.across = across
    }

    /// One past the newest pick.
    public var endPick: Int {
        firstPick + threads.count / across
    }

    public mutating func append(pick: [ThreadColor]) {
        precondition(pick.count == across, "a pick has \(across) threads")
        threads.reserveCapacity(threads.count + across)
        for thread in pick { threads.append(thread.rawValue) }
    }

    public func color(pick: Int, at index: Int) -> ThreadColor {
        precondition(pick >= firstPick && pick < endPick, "pick \(pick) is not held")
        precondition(index >= 0 && index < across, "position \(index) is out of range")
        return ThreadColor(rawValue: threads[(pick - firstPick) * across + index]) ?? .clay
    }

    /// Forgets every pick before `pick`. Later picks keep their numbers.
    public mutating func dropPicks(before pick: Int) {
        let target = min(pick, endPick)
        guard target > firstPick else { return }
        threads.removeFirst((target - firstPick) * across)
        firstPick = target
    }

    // MARK: Storage

    private static let magic: [UInt8] = Array("TEDC".utf8)
    private static let version: UInt8 = 1
    private static let headerSize = 15

    /// A compact form for saving: a 15-byte header, then two bits per thread.
    public func encoded() -> Data {
        var bytes = Cloth.magic
        bytes.append(Cloth.version)
        bytes.append(UInt8(across & 0xFF))
        bytes.append(UInt8((across >> 8) & 0xFF))
        appendUInt32(UInt32(firstPick), to: &bytes)
        appendUInt32(UInt32(threads.count / across), to: &bytes)
        bytes.reserveCapacity(bytes.count + (threads.count + 3) / 4)
        var index = 0
        while index < threads.count {
            var packed: UInt8 = 0
            for slot in 0..<4 where index + slot < threads.count {
                packed |= (threads[index + slot] & 0b11) << UInt8(slot * 2)
            }
            bytes.append(packed)
            index += 4
        }
        return Data(bytes)
    }

    public init(decoding data: Data) throws {
        let bytes = [UInt8](data)
        guard bytes.count >= Cloth.headerSize,
              Array(bytes[0..<4]) == Cloth.magic,
              bytes[4] == Cloth.version
        else { throw ClothError.corrupt }
        let across = Int(bytes[5]) | Int(bytes[6]) << 8
        guard across > 0 else { throw ClothError.corrupt }
        let first = Int(readUInt32(bytes, at: 7))
        let count = Int(readUInt32(bytes, at: 11))
        let threadCount = count * across
        guard bytes.count == Cloth.headerSize + (threadCount + 3) / 4 else { throw ClothError.corrupt }
        var unpacked = [UInt8]()
        unpacked.reserveCapacity(threadCount)
        for index in 0..<threadCount {
            let packed = bytes[Cloth.headerSize + index / 4]
            unpacked.append((packed >> UInt8((index % 4) * 2)) & 0b11)
        }
        self.across = across
        threads = unpacked
        firstPick = first
    }
}

private func appendUInt32(_ value: UInt32, to bytes: inout [UInt8]) {
    for shift in stride(from: 0, to: 32, by: 8) {
        bytes.append(UInt8((value >> UInt32(shift)) & 0xFF))
    }
}

private func readUInt32(_ bytes: [UInt8], at offset: Int) -> UInt32 {
    var value: UInt32 = 0
    for index in 0..<4 {
        value |= UInt32(bytes[offset + index]) << UInt32(index * 8)
    }
    return value
}
