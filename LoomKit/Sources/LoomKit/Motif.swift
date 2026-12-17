import Foundation

public enum MotifError: Error, Equatable {
    /// The chart has no rows.
    case empty
    /// The chart's rows are not all the same length.
    case ragged
    /// The chart has a character other than `#` or `.`.
    case badCharacter
    /// The folder is not there, or has no charts in it.
    case missingResources
}

/// A woven figure, stored as a chart of thread crossings like a cross-stitch
/// pattern: `#` is a crossing in the figure's colour, `.` shows the ground.
public struct Motif: Equatable, Sendable {
    public let name: String
    public let width: Int
    public let height: Int
    private let cells: [Bool]

    public init(name: String, chart: String) throws {
        var lines = chart.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
        while let last = lines.last, last.isEmpty { lines.removeLast() }
        guard let first = lines.first, !first.isEmpty else { throw MotifError.empty }
        var cells = [Bool]()
        cells.reserveCapacity(lines.count * first.count)
        for line in lines {
            guard line.count == first.count else { throw MotifError.ragged }
            for character in line {
                switch character {
                case "#": cells.append(true)
                case ".": cells.append(false)
                default: throw MotifError.badCharacter
                }
            }
        }
        self.name = name
        self.width = first.count
        self.height = lines.count
        self.cells = cells
    }

    /// Whether the crossing at (`x`, `y`) belongs to the figure. Anything
    /// outside the chart does not.
    public func isSet(x: Int, y: Int) -> Bool {
        guard x >= 0, x < width, y >= 0, y < height else { return false }
        return cells[y * width + x]
    }
}

/// The set of motifs a style can weave, by name.
public struct MotifLibrary: Sendable {
    private let motifs: [String: Motif]

    public init(charts: [String: String]) throws {
        var motifs = [String: Motif]()
        for (name, chart) in charts {
            motifs[name] = try Motif(name: name, chart: chart)
        }
        self.motifs = motifs
    }

    /// Every `.motif` file in a folder, each named for its file.
    public init(folder: URL) throws {
        guard let files = try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
        else { throw MotifError.missingResources }
        var charts = [String: String]()
        for file in files where file.pathExtension == "motif" {
            charts[file.deletingPathExtension().lastPathComponent] = try String(contentsOf: file, encoding: .utf8)
        }
        guard !charts.isEmpty else { throw MotifError.missingResources }
        try self.init(charts: charts)
    }

    private init(motifs: [String: Motif]) { self.motifs = motifs }

    /// The same charts but for those named.
    func without(_ names: [String]) -> MotifLibrary {
        MotifLibrary(motifs: motifs.filter { !names.contains($0.key) })
    }

    public subscript(name: String) -> Motif? {
        motifs[name]
    }

    public var names: [String] {
        motifs.keys.sorted()
    }
}
