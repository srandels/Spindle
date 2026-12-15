/// How a tradition's music sounds: the notes it uses, and how its strings are
/// played. The melody itself is made up as it goes.
public struct Tuning: Equatable, Sendable {
    /// The lowest note, in hertz. The drone is an octave below it.
    public let tonic: Double
    /// The notes of one octave as multiples of the tonic, rising from 1.
    public let ratios: [Double]
    /// How long to wait between notes: 1 is usual, more is slower.
    public let pace: Double
    /// How long a note rings: 1 is usual, more is longer.
    public let ring: Double
    /// How sharply a string is plucked: near 0 is dull, near 1 is bright.
    public let brightness: Double
    /// How loud the low drone is: 1 is usual, 0 is none.
    public let drone: Double

    public init(tonic: Double, ratios: [Double], pace: Double, ring: Double, brightness: Double, drone: Double) {
        self.tonic = tonic
        self.ratios = ratios
        self.pace = pace
        self.ring = ring
        self.brightness = brightness
        self.drone = drone
    }

    /// The Dorian mode in just intonation over D3. It is minor but not
    /// mournful, and every note sits well over a drone of the tonic and its
    /// fifth. What a tradition plays unless it names its own.
    public static let dorian = Tuning(tonic: 146.83, ratios: [1, 9.0 / 8, 6.0 / 5, 4.0 / 3, 3.0 / 2, 5.0 / 3, 9.0 / 5],
                                      pace: 1, ring: 1, brightness: 0.4, drone: 1)

    /// Two octaves, and the tonic above.
    public var scale: [Double] {
        [1.0, 2].flatMap { octave in ratios.map { tonic * $0 * octave } } + [tonic * 4]
    }
}
