import SwiftUI
import LoomKit

/// The app's background: kiln-dark, with the grain of fired clay.
struct ClayGrain: View {
    private static let grain: CGImage? = {
        let side = 128
        var bytes = [UInt8](repeating: 0, count: side * side * 4)
        for y in 0..<side {
            for x in 0..<side {
                let h = hash2(x, y, seed: 0xC1A7)
                let i = (y * side + x) * 4
                // Mostly nothing; now and then a pale or a dark fleck.
                let fleck = h % 9
                let level: UInt8 = fleck == 0 ? 235 : fleck == 1 ? 20 : 128
                let alpha: UInt8 = fleck < 2 ? UInt8(60 + (h >> 8) % 120) : UInt8((h >> 16) % 46)
                bytes[i] = UInt8(UInt16(level) * UInt16(alpha) / 255)
                bytes[i + 1] = UInt8(UInt16(level) * UInt16(alpha) / 255)
                bytes[i + 2] = UInt8(UInt16(level) * UInt16(alpha) / 255)
                bytes[i + 3] = alpha
            }
        }
        guard let provider = CGDataProvider(data: Data(bytes) as CFData) else { return nil }
        return CGImage(width: side, height: side, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: side * 4,
                       space: CGColorSpaceCreateDeviceRGB(),
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    }()

    init() {}

    var body: some View {
        ZStack {
            Theme.kiln
            if let grain = ClayGrain.grain {
                Image(decorative: grain, scale: 2)
                    .resizable(resizingMode: .tile)
                    .opacity(0.16)
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
