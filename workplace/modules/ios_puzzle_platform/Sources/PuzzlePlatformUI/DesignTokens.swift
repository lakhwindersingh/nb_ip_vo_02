import SwiftUI

/// Signature Neutron Binary — Dokus palette: Obsidian, Prussian Sapphire & Solar Gold.
public enum PuzzleDesignTokens {
    public static let minTapTarget: CGFloat = 48
    public static let cardCornerRadius: CGFloat = 16
    public static let sheetCornerRadius: CGFloat = 24
    public static let pillCornerRadius: CGFloat = 999

    public static let surfacePrimaryLight = Color(red: 0.969, green: 0.961, blue: 0.941) // #F7F5F0 Alabaster Vellum
    public static let surfacePrimaryDark = Color(red: 0.043, green: 0.055, blue: 0.078)  // #0B0E14 Deep Obsidian
    public static let accentBrandLight = Color(red: 0.059, green: 0.298, blue: 0.506)    // #0F4C81 Prussian Sapphire
    public static let accentBrandDark = Color(red: 0.220, green: 0.741, blue: 0.973)     // #38BDF8 Sky Sapphire
    public static let accentGold = Color(red: 0.851, green: 0.467, blue: 0.024)          // #D97706 Solar Gold
    public static let accentGoldBright = Color(red: 0.984, green: 0.749, blue: 0.141)    // #FBBF24 Bright Gold
    public static let voiceListeningPulse = Color(red: 0.310, green: 0.275, blue: 0.898) // #4F46E5 Electric Indigo

    public enum AccessibilityMode: Sendable {
        case standardAA
        case highContrastAAA
    }
}
