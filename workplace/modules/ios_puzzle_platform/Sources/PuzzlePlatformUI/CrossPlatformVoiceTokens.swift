// Generated from the canonical design-token contract; do not edit.
// Contract version: 1.2.0
// Source SHA-256: 3cd38e62c59c8d823b4e5558de990bb03eb49ec9d2f4f48ddc376037d362a64f
import SwiftUI

public struct CrossPlatformVoicePalette: Sendable {
    public let surfacePrimary: Color
    public let surfaceElevated: Color
    public let textPrimary: Color
    public let textSecondary: Color
    public let accentBrand: Color
    public let onAccentBrand: Color
    public let statusPositive: Color
    public let statusAttention: Color
    public let statusNegative: Color
    public let voiceActive: Color

    public init(
        surfacePrimary: Color,
        surfaceElevated: Color,
        textPrimary: Color,
        textSecondary: Color,
        accentBrand: Color,
        onAccentBrand: Color,
        statusPositive: Color,
        statusAttention: Color,
        statusNegative: Color,
        voiceActive: Color
    ) {
        self.surfacePrimary = surfacePrimary
        self.surfaceElevated = surfaceElevated
        self.textPrimary = textPrimary
        self.textSecondary = textSecondary
        self.accentBrand = accentBrand
        self.onAccentBrand = onAccentBrand
        self.statusPositive = statusPositive
        self.statusAttention = statusAttention
        self.statusNegative = statusNegative
        self.voiceActive = voiceActive
    }
}

public enum CrossPlatformVoiceTokens {
    public static let minimumTapTarget: CGFloat = 48
    public static let defaultTransitionDuration: Double = 0.220
    public static let reducedMotionTransitionDuration: Double = 0.000

    public static let standardLight = CrossPlatformVoicePalette(
        surfacePrimary: Color(red: 0.980392, green: 0.976471, blue: 0.964706),
        surfaceElevated: Color(red: 1.000000, green: 1.000000, blue: 1.000000),
        textPrimary: Color(red: 0.086275, green: 0.094118, blue: 0.113725),
        textSecondary: Color(red: 0.321569, green: 0.345098, blue: 0.400000),
        accentBrand: Color(red: 0.058824, green: 0.462745, blue: 0.431373),
        onAccentBrand: Color(red: 1.000000, green: 1.000000, blue: 1.000000),
        statusPositive: Color(red: 0.082353, green: 0.501961, blue: 0.239216),
        statusAttention: Color(red: 0.603922, green: 0.301961, blue: 0.000000),
        statusNegative: Color(red: 0.725490, green: 0.109804, blue: 0.109804),
        voiceActive: Color(red: 0.113725, green: 0.305882, blue: 0.847059)
    )

    public static let standardDark = CrossPlatformVoicePalette(
        surfacePrimary: Color(red: 0.070588, green: 0.074510, blue: 0.086275),
        surfaceElevated: Color(red: 0.109804, green: 0.117647, blue: 0.141176),
        textPrimary: Color(red: 0.956863, green: 0.960784, blue: 0.968627),
        textSecondary: Color(red: 0.627451, green: 0.658824, blue: 0.721569),
        accentBrand: Color(red: 0.176471, green: 0.831373, blue: 0.749020),
        onAccentBrand: Color(red: 0.070588, green: 0.074510, blue: 0.086275),
        statusPositive: Color(red: 0.290196, green: 0.870588, blue: 0.501961),
        statusAttention: Color(red: 0.984314, green: 0.749020, blue: 0.141176),
        statusNegative: Color(red: 0.972549, green: 0.443137, blue: 0.443137),
        voiceActive: Color(red: 0.376471, green: 0.647059, blue: 0.980392)
    )

    public static let increasedContrastLight = CrossPlatformVoicePalette(
        surfacePrimary: Color(red: 1.000000, green: 1.000000, blue: 1.000000),
        surfaceElevated: Color(red: 1.000000, green: 1.000000, blue: 1.000000),
        textPrimary: Color(red: 0.000000, green: 0.000000, blue: 0.000000),
        textSecondary: Color(red: 0.101961, green: 0.101961, blue: 0.101961),
        accentBrand: Color(red: 0.000000, green: 0.298039, blue: 0.270588),
        onAccentBrand: Color(red: 1.000000, green: 1.000000, blue: 1.000000),
        statusPositive: Color(red: 0.000000, green: 0.298039, blue: 0.098039),
        statusAttention: Color(red: 0.388235, green: 0.243137, blue: 0.000000),
        statusNegative: Color(red: 0.498039, green: 0.000000, blue: 0.082353),
        voiceActive: Color(red: 0.000000, green: 0.203922, blue: 0.607843)
    )

    public static let increasedContrastDark = CrossPlatformVoicePalette(
        surfacePrimary: Color(red: 0.000000, green: 0.000000, blue: 0.000000),
        surfaceElevated: Color(red: 0.000000, green: 0.000000, blue: 0.000000),
        textPrimary: Color(red: 1.000000, green: 1.000000, blue: 1.000000),
        textSecondary: Color(red: 0.949020, green: 0.949020, blue: 0.949020),
        accentBrand: Color(red: 0.400000, green: 0.890196, blue: 0.815686),
        onAccentBrand: Color(red: 0.000000, green: 0.000000, blue: 0.000000),
        statusPositive: Color(red: 0.556863, green: 0.941176, blue: 0.631373),
        statusAttention: Color(red: 1.000000, green: 0.823529, blue: 0.478431),
        statusNegative: Color(red: 1.000000, green: 0.698039, blue: 0.752941),
        voiceActive: Color(red: 0.607843, green: 0.721569, blue: 1.000000)
    )

    public static func palette(isDark: Bool, increasedContrast: Bool) -> CrossPlatformVoicePalette {
        if increasedContrast {
            return isDark ? increasedContrastDark : increasedContrastLight
        }
        return isDark ? standardDark : standardLight
    }
}
