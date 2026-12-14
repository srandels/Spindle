import Foundation

public enum FriezeError: Error, Equatable {
    case corrupt
}

/// The woven cloth: a grid of thread colours, 130 threads tall and as long
/// as the story.
///
/// Columns are numbered from the start of the weaving and keep their numbers
/// when old columns are dropped, so a column index always means the same
/// place in the cloth.
public struct Frieze: Equatable, Sendable {
    public static let rows = 130

    /// Column-major: all 130 threads of the oldest held column, then the next.
    private var threads: [UInt8] = []
    public private(set) var firstColumn = 0

    public init() {}

    /// One past the newest column.
    public var endColumn: Int {
        firstColumn + threads.count / Frieze.rows
    }

    public mutating func append(column: [ThreadColor]) {
        precondition(column.count == Frieze.rows, "a column has \(Frieze.rows) threads")
        threads.reserveCapacity(threads.count + Frieze.rows)
        for thread in column { threads.append(thread.rawValue) }
    }

    public func color(column: Int, row: Int) -> ThreadColor {
        precondition(column >= firstColumn && column < endColumn, "column \(column) is not held")
        precondition(row >= 0 && row < Frieze.rows, "row \(row) is out of range")
        return ThreadColor(rawValue: threads[(column - firstColumn) * Frieze.rows + row]) ?? .clay
    }

    /// Forgets every column before `column`. Later columns keep their indices.
    public mutating func dropColumns(before column: Int) {
        let target = min(column, endColumn)
        guard target > firstColumn else { return }
        threads.removeFirst((target - firstColumn) * Frieze.rows)
        firstColumn = target
    }

    // MARK: Storage

    private static let magic: [UInt8] = Array("TEDF".utf8)
    private static let version: UInt8 = 1
    private static let headerSize = 13

    /// A compact form for saving: a 13-byte header, then two bits per thread.
    public func encoded() -> Data {
        var bytes = Frieze.magic
        bytes.append(Frieze.version)
        appendUInt32(UInt32(firstColumn), to: &bytes)
        appendUInt32(UInt32(threads.count / Frieze.rows), to: &bytes)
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
        guard bytes.count >= Frieze.headerSize,
              Array(bytes[0..<4]) == Frieze.magic,
              bytes[4] == Frieze.version
        else { throw FriezeError.corrupt }
        let first = Int(readUInt32(bytes, at: 5))
        let count = Int(readUInt32(bytes, at: 9))
        let threadCount = count * Frieze.rows
        guard bytes.count == Frieze.headerSize + (threadCount + 3) / 4 else { throw FriezeError.corrupt }
        var unpacked = [UInt8]()
        unpacked.reserveCapacity(threadCount)
        for index in 0..<threadCount {
            let packed = bytes[Frieze.headerSize + index / 4]
            unpacked.append((packed >> UInt8((index % 4) * 2)) & 0b11)
        }
        threads = unpacked
        firstColumn = first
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
