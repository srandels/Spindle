import Foundation

public enum MotifError: Error, Equatable {
    /// The chart has no rows.
    case empty
    /// The chart's rows are not all the same length.
    case ragged
    /// The chart has a character other than `#` or `.`.
    case badCharacter
    /// The bundled motif charts could not be found.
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

    /// The motif charts shipped with LoomKit.
    public static func bundled() throws -> MotifLibrary {
        guard let folder = LoomResources.url(for: "Motifs"),
              let files = try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
        else { throw MotifError.missingResources }
        var charts = [String: String]()
        for file in files where file.pathExtension == "motif" {
            charts[file.deletingPathExtension().lastPathComponent] = try String(contentsOf: file, encoding: .utf8)
        }
        guard !charts.isEmpty else { throw MotifError.missingResources }
        return try MotifLibrary(charts: charts)
    }

    public subscript(name: String) -> Motif? {
        motifs[name]
    }

    public var names: [String] {
        motifs.keys.sorted()
    }
}

/// Where LoomKit's bundled files live.
enum LoomResources {
    static func url(for folder: String) -> URL? {
        // The bundle's layout differs between Apple platforms and Linux, so
        // look in each place the copied Resources folder can end up.
        let bundle = Bundle.module
        let roots = [bundle.resourceURL, bundle.bundleURL].compactMap { $0 }
        for root in roots {
            for candidate in [
                root.appendingPathComponent("Resources", isDirectory: true).appendingPathComponent(folder, isDirectory: true),
                root.appendingPathComponent(folder, isDirectory: true),
            ] where FileManager.default.fileExists(atPath: candidate.path) {
                return candidate
            }
        }
        return nil
    }
}
