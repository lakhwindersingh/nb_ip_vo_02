import SwiftUI

/// Signature Neutron Binary — Dokus palette: Obsidian, Prussian Sapphire & Solar Gold.
public enum PuzzleDesignTokens {
    public static let minTapTarget: CGFloat = 44
    public static let cardCornerRadius: CGFloat = 14
    public static let sheetCornerRadius: CGFloat = 22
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

/// Shared frosted-glass chrome with specular top sheen, rim border, and tactile press feedback.
private struct DokusGlassSurface: ViewModifier {
    let tint: Color
    let cornerRadius: CGFloat
    let isFilled: Bool
    let isPressed: Bool

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background {
                ZStack {
                    shape.fill(.ultraThinMaterial)
                    shape.fill(
                        LinearGradient(
                            colors: isFilled
                                ? [tint.opacity(isPressed ? 0.72 : 0.88), tint.opacity(isPressed ? 0.84 : 0.72)]
                                : [tint.opacity(isPressed ? 0.22 : 0.14), tint.opacity(isPressed ? 0.14 : 0.06)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    // Specular glass highlight across the upper edge
                    shape.fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(isFilled ? 0.34 : 0.42),
                                Color.white.opacity(0.06),
                                Color.clear,
                                Color.white.opacity(isFilled ? 0.10 : 0.14),
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
            }
            .overlay {
                shape.strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(isFilled ? 0.58 : 0.65),
                            tint.opacity(isFilled ? 0.30 : 0.28),
                            Color.white.opacity(0.22),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
            }
            .clipShape(shape)
            .shadow(
                color: (isFilled ? tint.opacity(0.26) : Color.black.opacity(0.09)),
                radius: isPressed ? 2 : 6,
                x: 0,
                y: isPressed ? 1 : 3
            )
            .scaleEffect(isPressed ? 0.96 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.75), value: isPressed)
    }
}

/// Editorial compact glassy button styles for Dokus.
public struct DokusPrimaryButtonStyle: ButtonStyle {
    public var tint: Color
    public init(tint: Color = PuzzleDesignTokens.accentBrandLight) { self.tint = tint }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.footnote.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.85)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .frame(minHeight: 36)
            .foregroundStyle(.white)
            .modifier(DokusGlassSurface(tint: tint, cornerRadius: 10, isFilled: true, isPressed: configuration.isPressed))
    }
}

public struct DokusSecondaryButtonStyle: ButtonStyle {
    public var tint: Color
    public var isActive: Bool
    public init(tint: Color = PuzzleDesignTokens.accentBrandLight, isActive: Bool = false) {
        self.tint = tint
        self.isActive = isActive
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.caption.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.85)
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .frame(minHeight: 32)
            .foregroundStyle(isActive ? .white : tint)
            .modifier(DokusGlassSurface(tint: tint, cornerRadius: 9, isFilled: isActive, isPressed: configuration.isPressed))
    }
}

public struct DokusKeypadButtonStyle: ButtonStyle {
    public var tint: Color
    public init(tint: Color = PuzzleDesignTokens.accentBrandLight) { self.tint = tint }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.monospacedDigit().weight(.semibold))
            .padding(.horizontal, 4)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, minHeight: 36, maxHeight: 38)
            .foregroundStyle(.white)
            .modifier(DokusGlassSurface(tint: tint, cornerRadius: 9, isFilled: true, isPressed: configuration.isPressed))
    }
}
