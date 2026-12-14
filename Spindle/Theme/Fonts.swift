import SwiftUI

/// IM Fell DW Pica: a revival of a seventeenth-century printing type, uneven
/// the way hand-cut letters are. All text in the app is set in it.
enum Fell {
    static let roman = "IM_FELL_DW_Pica_Roman"
    static let italic = "IM_FELL_DW_Pica_Italic"
}

enum FellSize {
    static let screenTitle: CGFloat = 32
    static let tonight: CGFloat = 28
    static let mythName: CGFloat = 22
    static let control: CGFloat = 17
    static let caption: CGFloat = 16
}

extension Font {
    /// Sized through Dynamic Type, relative to the given text style.
    static func fell(_ size: CGFloat, italic: Bool = false, relativeTo style: Font.TextStyle = .body) -> Font {
        .custom(italic ? Fell.italic : Fell.roman, size: size, relativeTo: style)
    }
}

/// Numbers as a storyteller says them.
enum Spoken {
    private static let small = ["no", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven",
                                "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"]
    private static let tens = ["", "", "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety"]

    static func number(_ n: Int) -> String {
        guard n >= 0, n <= 99 else { return String(n) }
        if n < 20 { return small[n] }
        let unit = n % 10
        return unit == 0 ? tens[n / 10] : "\(tens[n / 10])-\(small[unit])"
    }

    static func minutes(_ n: Int) -> String {
        n == 1 ? "one minute" : "\(number(n)) minutes"
    }
}
