import SwiftUI

/// A button as a potter would paint one: a brushed outline in slip, or a
/// brushed patch of slip with dark lettering. No capsule, no material.
struct PaintedButtonStyle: ButtonStyle {
    var filled = false
    var seed: UInt64 = 1
    var firelight = false

    init(filled: Bool = false, seed: UInt64 = 1, firelight: Bool = false) {
        self.filled = filled
        self.seed = seed
        self.firelight = firelight
    }

    func makeBody(configuration: Configuration) -> some View {
        let ink = Theme.ink(firelight: firelight)
        return configuration.label
            .font(.fell(FellSize.control))
            .foregroundStyle(filled ? Theme.kiln : ink)
            .padding(.horizontal, 22)
            .padding(.vertical, 12)
            .frame(minWidth: 48, minHeight: 48)
            .background {
                if filled {
                    RoughRectangle(seed: seed).fill(ink)
                } else {
                    RoughRectangle(seed: seed).stroke(ink, lineWidth: 1.5)
                }
            }
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// A round painted button holding one icon, with a 48 pt target at least.
struct IconButton: View {
    let icon: LoomIcon
    let label: String
    var size: CGFloat = 26
    var firelight = false
    /// Puts a dark ground behind the icon, for use straight on a cloth.
    var grounded = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            icon.view(size: size, color: Theme.ink(firelight: firelight))
                .frame(width: 56, height: 56)
                .background {
                    if grounded { RoughCircle(seed: 5).fill(Theme.kiln.opacity(0.78)).frame(width: 48, height: 48) }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(PressFade())
        .accessibilityLabel(label)
    }
}

/// How everything that is not a painted button answers a finger.
struct PressFade: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.6 : 1)
    }
}

#Preview("Buttons") {
    VStack(spacing: 24) {
        Button("Begin") {}.buttonStyle(PaintedButtonStyle(filled: true, seed: 3))
        Button("The Endless Loom") {}.buttonStyle(PaintedButtonStyle(seed: 4))
        HStack {
            ForEach(LoomIcon.allCases, id: \.self) { icon in
                icon.view(size: 28, color: Theme.slip).frame(width: 40, height: 40)
            }
        }
    }
    .padding(40)
    .background(ClayGrain())
}
