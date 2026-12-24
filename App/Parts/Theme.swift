import AlmirahCore
import SwiftUI
import UIKit

/// The app's colours, based on a painted steel almirah with a brass rail.
enum Theme {
    static let green = adaptive(light: 0x1F5A4C, dark: 0x7CC4AE)
    static let onGreen = adaptive(light: 0xFFFFFF, dark: 0x0C1F1A)
    static let brass = adaptive(light: 0xB8893B, dark: 0xD0A65A)
    static let background = adaptive(light: 0xEAF0ED, dark: 0x0F1614)
    static let inside = adaptive(light: 0xFFFFFF, dark: 0x1A2421)
    static let pictureBack = adaptive(light: 0xDCE6E1, dark: 0x2B3834)

    private static func adaptive(light: Int, dark: Int) -> Color {
        Color(uiColor: UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

extension UIColor {
    convenience init(hex: Int) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1)
    }
}

extension ItemColour {
    /// The colour to draw on screen.
    var color: Color { Color(uiColor: UIColor(hex: hex)) }

    private var hex: Int {
        switch self {
        case .black: return 0x26282B
        case .white: return 0xFAFAF7
        case .grey: return 0x8D9499
        case .beige: return 0xD3BE98
        case .brown: return 0x7A4F32
        case .navy: return 0x263A63
        case .blue: return 0x4E84BF
        case .green: return 0x4C8A57
        case .yellow: return 0xDDA52C
        case .orange: return 0xD9722E
        case .red: return 0xB93A3A
        case .pink: return 0xDD8FA6
        case .purple: return 0x74549B
        }
    }

    /// A tick that stays readable on top of the colour.
    var tickColor: Color {
        switch self {
        case .white, .beige, .yellow, .pink: return .black
        default: return .white
        }
    }
}
