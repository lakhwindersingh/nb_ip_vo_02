import SpatialPackingKit
import SwiftUI

/// Neutron Binary look-and-feel tokens matching Knotas, MazeShift, Ganjifa, LexiconForge, and Udokus.
public enum SpatialDesignTokens {
    public static let minTapTarget: CGFloat = 48
    public static let cardCornerRadius: CGFloat = 14
    public static let surfacePrimaryLight = Color(red: 0.969, green: 0.961, blue: 0.941) // #F7F5F0 Alabaster Vellum
    public static let surfacePrimaryDark = Color(red: 0.043, green: 0.055, blue: 0.078)  // #0B0E14 Deep Obsidian
    public static let surfaceElevatedDark = Color(red: 0.082, green: 0.102, blue: 0.141) // #151A24 Graphite Slate
    public static let accentBrandLight = Color(red: 0.059, green: 0.298, blue: 0.506)    // #0F4C81 Prussian Sapphire
    public static let accentBrandDark = Color(red: 0.220, green: 0.741, blue: 0.973)     // #38BDF8 Sky Sapphire
    public static let accentGold = Color(red: 0.851, green: 0.467, blue: 0.024)          // #D97706 Solar Gold
    public static let accentGoldBright = Color(red: 0.984, green: 0.749, blue: 0.141)    // #FBBF24 Bright Gold

    /// 9-way high-contrast distinct tile palette for multi-piece packing & dissections.
    public static let piecePalette: [Color] = [
        Color(red: 0.059, green: 0.298, blue: 0.506), // Prussian Sapphire
        Color(red: 0.851, green: 0.467, blue: 0.024), // Solar Gold
        Color(red: 0.055, green: 0.565, blue: 0.510), // Teal Jade
        Color(red: 0.745, green: 0.180, blue: 0.298), // Crimson Ruby
        Color(red: 0.310, green: 0.275, blue: 0.790), // Indigo
        Color(red: 0.145, green: 0.525, blue: 0.235), // Forest Emerald
        Color(red: 0.678, green: 0.345, blue: 0.060), // Burnished Bronze
        Color(red: 0.125, green: 0.545, blue: 0.785), // Cerulean
        Color(red: 0.510, green: 0.215, blue: 0.565), // Amethyst
    ]

    public static func color(for pieceID: String) -> Color {
        var hash: UInt64 = 14_695_981_039_346_656_037
        for byte in pieceID.utf8 {
            hash ^= UInt64(byte)
            hash &*= 1_099_511_628_211
        }
        return piecePalette[Int(hash % UInt64(piecePalette.count))]
    }

    public static func edgeColor(for edge: MacMahonEdgeColor) -> Color {
        switch edge {
        case .red: Color(red: 0.780, green: 0.160, blue: 0.220)
        case .blue: Color(red: 0.059, green: 0.360, blue: 0.680)
        case .yellow: Color(red: 0.870, green: 0.590, blue: 0.040)
        case .green: Color(red: 0.110, green: 0.560, blue: 0.330)
        }
    }

    /// Mandatory non-color symbol encoding for MacMahon edges (accessibility & AAA mode).
    public static func edgeSymbol(for edge: MacMahonEdgeColor) -> String {
        switch edge {
        case .red: "circle.fill"
        case .blue: "diamond.fill"
        case .yellow: "triangle.fill"
        case .green: "square.fill"
        }
    }

    public static func edgeLabel(for edge: MacMahonEdgeColor) -> String {
        switch edge {
        case .red: "Crimson Dot"
        case .blue: "Sapphire Diamond"
        case .yellow: "Gold Triangle"
        case .green: "Jade Square"
        }
    }
}

public struct SpatialGlassSurface: ViewModifier {
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    public let tint: Color
    public let cornerRadius: CGFloat
    public let isFilled: Bool
    public let isPressed: Bool

    public init(tint: Color, cornerRadius: CGFloat, isFilled: Bool, isPressed: Bool) {
        self.tint = tint
        self.cornerRadius = cornerRadius
        self.isFilled = isFilled
        self.isPressed = isPressed
    }

    public func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let highContrast = accessibilityContrast == .increased
        content
            .background {
                ZStack {
                    shape.fill(.ultraThinMaterial)
                    shape.fill(
                        LinearGradient(
                            colors: isFilled
                                ? [tint.opacity(isPressed ? 0.80 : 0.94), tint.opacity(isPressed ? 0.90 : 0.76)]
                                : [
                                    tint.opacity(isPressed ? 0.30 : (highContrast ? 0.24 : 0.14)),
                                    tint.opacity(isPressed ? 0.22 : (highContrast ? 0.16 : 0.06)),
                                ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing,
                        ),
                    )
                    shape.fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(isFilled ? 0.36 : 0.44),
                                Color.white.opacity(0.06),
                                Color.clear,
                                Color.white.opacity(0.10),
                            ],
                            startPoint: .top,
                            endPoint: .bottom,
                        ),
                    )
                }
            }
            .overlay {
                ZStack {
                    shape.strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(isFilled ? 0.62 : 0.74), Color.white.opacity(0.14)],
                            startPoint: .top,
                            endPoint: .bottom,
                        ),
                        lineWidth: highContrast ? 2 : 1.5,
                    )
                    shape.strokeBorder(
                        isFilled ? tint.opacity(0.95) : tint.opacity(highContrast ? 0.94 : 0.50),
                        lineWidth: highContrast ? 1.8 : 1,
                    )
                }
                .allowsHitTesting(false)
            }
            .clipShape(shape)
            .background(
                shape
                    .fill(isFilled ? tint.opacity(0.95) : tint.opacity(0.32))
                    .overlay(shape.strokeBorder(Color.black.opacity(isFilled ? 0.28 : 0.18), lineWidth: 1).allowsHitTesting(false))
                    .offset(y: isPressed ? 1 : 3.5),
            )
            .offset(y: isPressed ? 2.5 : 0)
            .padding(.bottom, 3.5)
            .shadow(color: isFilled ? tint.opacity(0.28) : Color.black.opacity(0.12), radius: isPressed ? 2 : 6, x: 0, y: isPressed ? 1 : 4)
            .scaleEffect(isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.20, dampingFraction: 0.76), value: isPressed)
    }
}

public struct SpatialPrimaryButtonStyle: ButtonStyle {
    public var tint: Color
    public init(tint: Color = SpatialDesignTokens.accentBrandLight) { self.tint = tint }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.footnote.weight(.semibold))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .frame(minWidth: SpatialDesignTokens.minTapTarget, minHeight: SpatialDesignTokens.minTapTarget)
            .foregroundStyle(.white)
            .modifier(SpatialGlassSurface(tint: tint, cornerRadius: 10, isFilled: true, isPressed: configuration.isPressed))
    }
}

public struct SpatialSecondaryButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) private var colorScheme
    public var tint: Color
    public var isActive: Bool

    public init(tint: Color = SpatialDesignTokens.accentBrandLight, isActive: Bool = false) {
        self.tint = tint
        self.isActive = isActive
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.caption.weight(.semibold))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .frame(minWidth: SpatialDesignTokens.minTapTarget, minHeight: SpatialDesignTokens.minTapTarget)
            .foregroundStyle(isActive ? Color.white : (colorScheme == .dark ? Color.white : Color.primary))
            .modifier(SpatialGlassSurface(tint: tint, cornerRadius: 9, isFilled: isActive, isPressed: configuration.isPressed))
    }
}

/// Striped 3D card chrome alternating Prussian Sapphire and Solar Gold accent stripes.
public struct SpatialStripedCardChrome: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    public let index: Int

    public init(index: Int) { self.index = index }

    public func body(content: Content) -> some View {
        let isGold = index % 2 == 1
        let isDark = colorScheme == .dark
        let highContrast = accessibilityContrast == .increased
        let stripe = isGold
            ? (isDark ? SpatialDesignTokens.accentGoldBright : SpatialDesignTokens.accentGold)
            : (isDark ? SpatialDesignTokens.accentBrandDark : SpatialDesignTokens.accentBrandLight)
        let shape = RoundedRectangle(cornerRadius: SpatialDesignTokens.cardCornerRadius, style: .continuous)

        content
            .padding(.vertical, 10)
            .padding(.leading, 14)
            .padding(.trailing, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                ZStack(alignment: .leading) {
                    shape.fill(isDark ? SpatialDesignTokens.surfaceElevatedDark : Color.white)
                    shape.fill(
                        LinearGradient(
                            colors: [stripe.opacity(isDark ? 0.14 : 0.08), Color.clear],
                            startPoint: .leading,
                            endPoint: .trailing,
                        ),
                    )
                    Rectangle()
                        .fill(stripe)
                        .frame(width: 4.5)
                        .clipShape(RoundedRectangle(cornerRadius: 2))
                }
            }
            .overlay {
                shape.strokeBorder(
                    stripe.opacity(highContrast ? 0.90 : (isDark ? 0.42 : 0.28)),
                    lineWidth: highContrast ? 1.8 : 1,
                )
                .allowsHitTesting(false)
            }
            .clipShape(shape)
            .background(
                shape
                    .fill(stripe.opacity(isDark ? 0.34 : 0.20))
                    .offset(y: 1.5),
            )
            .padding(.bottom, 1.5)
    }
}

/// 54pt banner-integrated root tab header matching Knotas, MazeShift, Ganjifa, and Udokus.
public struct SpatialTabBanner: View {
    public let title: String
    public let subtitle: String

    public init(title: String, subtitle: String) {
        self.title = title
        self.subtitle = subtitle
    }

    public var body: some View {
        ZStack(alignment: .leading) {
            GeometryReader { geo in
                Image("SpatialHeroBanner")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
            }
            .allowsHitTesting(false)
            LinearGradient(
                colors: [
                    SpatialDesignTokens.surfacePrimaryDark.opacity(0.92),
                    SpatialDesignTokens.surfacePrimaryDark.opacity(0.66),
                    SpatialDesignTokens.surfacePrimaryDark.opacity(0.30),
                ],
                startPoint: .leading,
                endPoint: .trailing,
            )
            .allowsHitTesting(false)
            HStack(spacing: 10) {
                Image("NeutronBinaryIcon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 30, height: 30)
                    .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).stroke(Color.white.opacity(0.35), lineWidth: 0.8))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(subtitle)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(SpatialDesignTokens.accentGoldBright)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
        }
        .frame(minHeight: 58, maxHeight: 74)
        .fixedSize(horizontal: false, vertical: true)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(SpatialDesignTokens.accentBrandDark.opacity(0.32), lineWidth: 1)
                .allowsHitTesting(false),
        )
        .padding(.horizontal, 12)
        .padding(.top, 4)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

public struct SpatialBadgePill: View {
    @Environment(\.colorScheme) private var colorScheme
    public let text: String
    public let tint: Color

    public init(_ text: String, tint: Color = SpatialDesignTokens.accentGold) {
        self.text = text
        self.tint = tint
    }

    private var adaptiveTint: Color {
        guard colorScheme == .dark else { return tint }
        if tint == SpatialDesignTokens.accentBrandLight { return SpatialDesignTokens.accentBrandDark }
        if tint == SpatialDesignTokens.accentGold { return SpatialDesignTokens.accentGoldBright }
        return tint
    }

    public var body: some View {
        Text(text)
            .font(.caption2.weight(.bold))
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(adaptiveTint.opacity(colorScheme == .dark ? 0.22 : 0.16), in: Capsule())
            .foregroundStyle(adaptiveTint)
            .overlay(Capsule().stroke(adaptiveTint.opacity(0.55), lineWidth: 0.9).allowsHitTesting(false))
    }
}
