import AppKit
import SwiftTerm

/// Soft colours for the terminal in light and dark mode, in place of SwiftTerm's pure black default.
struct TerminalTheme {
    let background: NSColor
    let foreground: NSColor
    /// The 16 ANSI colours, normal then bright, that htop and other programs choose from.
    let palette: [SwiftTerm.Color]

    static func matching(_ appearance: NSAppearance) -> TerminalTheme {
        appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
    }

    func apply(to view: TerminalView) {
        view.installColors(palette)
        view.nativeBackgroundColor = background
        view.nativeForegroundColor = foreground
        view.caretColor = foreground
    }

    static let dark = TerminalTheme(
        background: rgb(0x2A2B30),
        foreground: rgb(0xDCDDE0),
        palette: [
            0x45474F, 0xE5737A, 0x8FCB86, 0xE6C07B, 0x6FA8E8, 0xC99BE0, 0x6CC5CF, 0xC8CACF,
            0x6A6D77, 0xF08C92, 0xA6DB9C, 0xF0D195, 0x8EBDF0, 0xD8B2EC, 0x8AD5DD, 0xEDEEF0,
        ].map(color)
    )

    static let light = TerminalTheme(
        background: rgb(0xF7F7F5),
        foreground: rgb(0x2A2B2F),
        palette: [
            0x2A2B2F, 0xC8323B, 0x3E8A2E, 0x9A6B00, 0x2E64C2, 0x9139A8, 0x1F7F8A, 0x6E7178,
            0x5A5D64, 0xDB4A52, 0x4FA23C, 0xB88300, 0x3F7BE0, 0xA84EC0, 0x2696A3, 0x868990,
        ].map(color)
    )

    private nonisolated static func rgb(_ hex: Int) -> NSColor {
        NSColor(
            srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }

    private nonisolated static func color(_ hex: Int) -> SwiftTerm.Color {
        SwiftTerm.Color(red8: UInt16((hex >> 16) & 0xFF), green8: UInt16((hex >> 8) & 0xFF), blue8: UInt16(hex & 0xFF))
    }
}
