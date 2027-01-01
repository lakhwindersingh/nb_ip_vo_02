import SpatialPackingKit
import SwiftUI

/// Neutron Binary look-and-feel tokens matching Knotas, MazeShift, Ganjifa, LexiconForge, and Udokus.
public enum SpatialDesignTokens {
    public static let minTapTarget: CGFloat = 48
    public static let cardCornerRadius: CGFloat = 14
    public static let compactBoardMaxSide: CGFloat = 340
    public static let regularBoardMaxSide: CGFloat = 460
    public static let compact3DViewportHeight: CGFloat = 160
    public static let regular3DViewportHeight: CGFloat = 220
    public static let gameTitleFont = Font.headline.weight(.bold)
    public static let surfacePrimaryLight = Color(red: 0.976, green: 0.969, blue: 0.949) // LexiconForge editorial ivory
    public static let surfacePrimaryDark = Color(red: 0.055, green: 0.067, blue: 0.090)  // LexiconForge midnight ink
    public static let surfaceElevatedDark = Color(red: 0.082, green: 0.102, blue: 0.141) // #151A24 Graphite Slate
    public static let accentBrandLight = Color(red: 0.078, green: 0.282, blue: 0.510)    // LexiconForge sapphire
    public static let accentBrandDark = Color(red: 0.220, green: 0.741, blue: 0.973)     // #38BDF8 Sky Sapphire
    public static let accentGold = Color(red: 0.722, green: 0.392, blue: 0.020)          // LexiconForge editorial gold
    public static let accentGoldBright = Color(red: 0.957, green: 0.690, blue: 0.118)   // LexiconForge dark-mode gold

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

    public static func readableGold(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? accentGoldBright : accentGold
    }

    public static func readableBrand(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? accentBrandDark : accentBrandLight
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
        let fill = tint.opacity(isFilled ? (isPressed ? 0.82 : 0.96) : (isPressed ? 0.20 : 0.12))
        content
            .background(shape.fill(fill))
            .overlay {
                shape.strokeBorder(
                    tint.opacity(highContrast ? 0.95 : (isFilled ? 0.72 : 0.55)),
                    lineWidth: highContrast ? 1.8 : 1.2,
                )
                .allowsHitTesting(false)
            }
            .clipShape(shape)
            .contentShape(shape)
            .shadow(color: Color.black.opacity(isPressed ? 0.03 : 0.06), radius: isPressed ? 1 : 3, x: 0, y: isPressed ? 1 : 2)
            .scaleEffect(isPressed ? 0.98 : 1.0)
            .animation(.easeOut(duration: 0.12), value: isPressed)
    }
}

public struct SpatialPrimaryButtonStyle: ButtonStyle {
    public var tint: Color
    public init(tint: Color = SpatialDesignTokens.accentBrandLight) { self.tint = tint }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.bold))
            .lineLimit(1)
            .minimumScaleFactor(0.85)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .frame(minWidth: SpatialDesignTokens.minTapTarget, minHeight: SpatialDesignTokens.minTapTarget)
            .foregroundStyle(.white)
            .modifier(SpatialGlassSurface(tint: tint, cornerRadius: 12, isFilled: true, isPressed: configuration.isPressed))
    }
}

public struct SpatialSecondaryButtonStyle: ButtonStyle {
    public var tint: Color
    public var isActive: Bool

    private var activeForeground: Color {
        tint == SpatialDesignTokens.accentGold || tint == SpatialDesignTokens.accentGoldBright ? .black : .white
    }

    public init(tint: Color = SpatialDesignTokens.accentBrandLight, isActive: Bool = false) {
        self.tint = tint
        self.isActive = isActive
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(minWidth: SpatialDesignTokens.minTapTarget, minHeight: SpatialDesignTokens.minTapTarget)
            .foregroundStyle(isActive ? activeForeground : Color.primary)
            .modifier(SpatialGlassSurface(tint: tint, cornerRadius: 12, isFilled: isActive, isPressed: configuration.isPressed))
    }
}

/// Restrained, appearance-aware editorial card surface used across the spatial app.
public struct SpatialEditorialCardChrome: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast

    public init() {}

    public func body(content: Content) -> some View {
        let isDark = colorScheme == .dark
        let highContrast = accessibilityContrast == .increased
        let shape = RoundedRectangle(cornerRadius: SpatialDesignTokens.cardCornerRadius, style: .continuous)

        content
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(shape.fill(Color.secondary.opacity(isDark ? 0.16 : 0.08)))
            .overlay {
                shape.strokeBorder(
                    Color.primary.opacity(highContrast ? 0.42 : 0.08),
                    lineWidth: highContrast ? 1.8 : 1,
                )
                .allowsHitTesting(false)
            }
            .clipShape(shape)
            .contentShape(shape)
    }
}

@available(*, deprecated, message: "Use SpatialEditorialCardChrome.")
public struct SpatialStripedCardChrome: ViewModifier {
    public let index: Int

    public init(index: Int) { self.index = index }

    public func body(content: Content) -> some View {
        content.modifier(SpatialEditorialCardChrome())
    }
}

/// Flat, theme-aware board surface that preserves the user's existing board theme.
public struct SpatialBoardSurfaceModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    @AppStorage("dokus_board_theme") private var themeRaw = "Marble"
    public let tint: Color
    public let cornerRadius: CGFloat

    public init(tint: Color = SpatialDesignTokens.accentBrandLight, cornerRadius: CGFloat = 14) {
        self.tint = tint
        self.cornerRadius = cornerRadius
    }

    private var textureName: String {
        switch themeRaw {
        case "Sandalwood": "BoardTex_Sandalwood"
        case "Jade": "BoardTex_Jade"
        default: "BoardTex_Marble"
        }
    }

    private var baseSurface: Color {
        let isDark = colorScheme == .dark
        switch themeRaw {
        case "Sandalwood":
            return isDark ? Color(red: 0.20, green: 0.15, blue: 0.11) : Color(red: 0.93, green: 0.87, blue: 0.77)
        case "Jade":
            return isDark ? Color(red: 0.08, green: 0.18, blue: 0.15) : Color(red: 0.86, green: 0.93, blue: 0.89)
        default:
            return isDark ? Color(red: 0.13, green: 0.14, blue: 0.16) : Color(red: 0.97, green: 0.95, blue: 0.90)
        }
    }

    public func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let isDark = colorScheme == .dark
        let highContrast = accessibilityContrast == .increased

        content
            .background {
                ZStack {
                    baseSurface
                    Image(textureName)
                        .resizable()
                        .scaledToFill()
                        .opacity(isDark ? 0.18 : 0.34)
                        .clipped()
                    baseSurface.opacity(isDark ? 0.78 : 0.50)
                    tint.opacity(highContrast ? 0.04 : 0.025)
                }
                .clipShape(shape)
                .allowsHitTesting(false)
            }
            .overlay {
                shape.strokeBorder(
                    tint.opacity(highContrast ? 0.92 : (isDark ? 0.42 : 0.28)),
                    lineWidth: highContrast ? 2 : 1,
                )
                .allowsHitTesting(false)
            }
            .clipShape(shape)
            .shadow(color: Color.black.opacity(isDark ? 0.18 : 0.06), radius: 4, x: 0, y: 2)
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
