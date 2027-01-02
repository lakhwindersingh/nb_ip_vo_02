import PuzzlePlatformUI
import SpatialPackingKit
import SwiftUI

/// Neutron Binary design tokens reconciled identically with Knotas, Udokus, Ganjifa, LexiconForge, and PasaCowrie.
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
    public static let compactBoardMaxSide: CGFloat = 300
    public static let regularBoardMaxSide: CGFloat = 420
    public static let compact3DViewportHeight: CGFloat = 140
    public static let regular3DViewportHeight: CGFloat = 190
    public static let gameTitleFont: Font = .system(.subheadline, design: .rounded).weight(.bold)

    public static let tileTextures: [String] = [
        "TileTex_Sapphire",
        "TileTex_Gold",
        "TileTex_Jade",
        "TileTex_Ruby",
        "TileTex_Indigo",
        "TileTex_Bronze",
    ]

    public static func tileTextureName(for pieceID: String) -> String {
        var hash: UInt64 = 14_695_981_039_346_656_037
        for byte in pieceID.utf8 {
            hash ^= UInt64(byte)
            hash &*= 1_099_511_628_211
        }
        return tileTextures[Int(hash % UInt64(tileTextures.count))]
    }

    public static func boardCellSide(rows: Int, columns: Int, maxSide: CGFloat, showsCoordinateLabels: Bool = false) -> CGFloat {
        guard rows > 0, columns > 0, maxSide.isFinite, maxSide > 0 else { return 0 }
        let labelWidth: CGFloat = showsCoordinateLabels ? 18 : 0
        let labelHeight: CGFloat = showsCoordinateLabels ? 20 : 0
        let headerSpacing: CGFloat = showsCoordinateLabels ? 3 : 0
        let verticalHeaderSpacing: CGFloat = showsCoordinateLabels ? 4 : 0
        let horizontalOverhead = 16 + labelWidth + headerSpacing + CGFloat(max(columns - 1, 0)) * 3
        let verticalOverhead = 16 + labelHeight + verticalHeaderSpacing + CGFloat(max(rows - 1, 0)) * 4
        let widthBound = (maxSide - horizontalOverhead) / CGFloat(columns)
        let heightBound = (maxSide - verticalOverhead) / CGFloat(rows)
        return max(1, min(minTapTarget, widthBound, heightBound))
    }

    public static func readableBrand(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? accentBrandDark : accentBrandLight
    }

    /// 9-way high-contrast distinct tile palette for multi-piece packing & dissections.
    public static let piecePalette: [Color] = [
        Color(red: 0.059, green: 0.298, blue: 0.506),
        Color(red: 0.851, green: 0.467, blue: 0.024),
        Color(red: 0.055, green: 0.565, blue: 0.510),
        Color(red: 0.745, green: 0.180, blue: 0.298),
        Color(red: 0.310, green: 0.275, blue: 0.790),
        Color(red: 0.145, green: 0.525, blue: 0.235),
        Color(red: 0.678, green: 0.345, blue: 0.060),
        Color(red: 0.125, green: 0.545, blue: 0.785),
        Color(red: 0.510, green: 0.215, blue: 0.565),
    ]

    public static func color(for pieceID: String) -> Color {
        var hash: UInt64 = 14_695_981_039_346_656_037
        for byte in pieceID.utf8 {
            hash ^= UInt64(byte)
            hash &*= 1_099_511_628_211
        }
        return piecePalette[Int(hash % UInt64(piecePalette.count))]
    }

    public static func thumbnailName(for puzzleID: String, fallbackAsset: String) -> String {
        switch puzzleID {
        case "tetromino_4x4": "Game_tetromino_4x4"
        case "pentomino_6x10", "pentomino_5x12", "pentomino_4x15", "pentomino_5x6",
             "pentomino_4x5", "pentomino_3x5", "pentomino_onesided_4x5", "pentomino_onesided_9x10":
            "Game_pentomino_6x10"
        case "pentomino_8x8_dudeney": "Game_pentomino_8x8_dudeney"
        case "polyomino_orders_1_5", "polyomino_orders_1_4": "Game_polyomino_orders_1_5"
        case "hexomino_6x6": "Game_hexomino_6x6"
        case "slothouber_graatsma_3x3x3": "Game_slothouber_graatsma_3x3x3"
        case "conway_cube_4x4x4", "pentacube_box_5x4x3", "pentacube_box_6x5x2": "Game_conway_cube_4x4x4"
        case "tangram_4x4": "Game_tangram_4x4"
        case "stomachion_12x12": "Game_stomachion_12x12"
        case "greek_cross_square_10x10", "four_piece_square_8x8": "Game_greek_cross_square_10x10"
        default: fallbackAsset
        }
    }

    public static func edgeColor(for edge: MacMahonEdgeColor) -> Color {
        switch edge {
        case .red: Color(red: 0.780, green: 0.160, blue: 0.220)
        case .blue: Color(red: 0.059, green: 0.360, blue: 0.680)
        case .yellow: Color(red: 0.870, green: 0.590, blue: 0.040)
        case .green: Color(red: 0.110, green: 0.560, blue: 0.330)
        }
    }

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

public struct SpatialAssetThemeModifier: ViewModifier {
    @AppStorage("dokus_board_theme") private var themeRaw: String = "Marble"
    public init() {}

    public func body(content: Content) -> some View {
        switch themeRaw {
        case "Sandalwood":
            content.hueRotation(.degrees(-14)).saturation(0.92).colorMultiply(Color(red: 1.0, green: 0.93, blue: 0.84))
        case "Jade":
            content.hueRotation(.degrees(95)).saturation(1.08).contrast(1.06)
        default:
            content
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
                                ? [tint.opacity(isPressed ? 0.78 : 0.92), tint.opacity(isPressed ? 0.88 : 0.74)]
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
                            colors: [Color.white.opacity(isFilled ? 0.36 : 0.46), Color.white.opacity(0.06), Color.clear, Color.white.opacity(0.10)],
                            startPoint: .top,
                            endPoint: .bottom,
                        ),
                    )
                }
            }
            .overlay {
                ZStack {
                    shape.strokeBorder(
                        LinearGradient(colors: [Color.white.opacity(isFilled ? 0.62 : 0.75), Color.white.opacity(0.14)], startPoint: .top, endPoint: .bottom),
                        lineWidth: highContrast ? 2 : 1.5,
                    )
                    shape.strokeBorder(isFilled ? tint.opacity(0.95) : tint.opacity(highContrast ? 0.94 : 0.48), lineWidth: highContrast ? 1.8 : 1)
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
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .frame(minWidth: SpatialDesignTokens.minTapTarget, minHeight: SpatialDesignTokens.minTapTarget)
            .foregroundStyle(isActive ? Color.white : (colorScheme == .dark ? Color.white : Color.primary))
            .modifier(SpatialGlassSurface(tint: tint, cornerRadius: 9, isFilled: isActive, isPressed: configuration.isPressed))
    }
}

/// Exact match to KnotasStripedCardChrome: frosted .ultraThinMaterial glass with alternating White / Platinum stripes.
public struct SpatialStripedCardChrome: ViewModifier {
    public let index: Int
    public init(index: Int) { self.index = index }

    private var stripeColor: Color {
        index.isMultiple(of: 2) ? Color.white : Color(white: 0.56)
    }

    public func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 14)
            .padding(.trailing, 12)
            .padding(.vertical, 10)
            .background {
                ZStack {
                    shape.fill(.ultraThinMaterial)
                    shape.fill(
                        LinearGradient(
                            colors: [
                                stripeColor.opacity(index.isMultiple(of: 2) ? 0.20 : 0.16),
                                stripeColor.opacity(0.05),
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing,
                        ),
                    )
                }
            }
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(LinearGradient(colors: [stripeColor, stripeColor.opacity(0.75)], startPoint: .top, endPoint: .bottom))
                    .frame(width: 4.5)
                    .allowsHitTesting(false)
            }
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(stripeColor.opacity(0.22))
                    .frame(height: 1.5)
                    .allowsHitTesting(false)
            }
            .overlay {
                shape.strokeBorder(
                    LinearGradient(colors: [Color.white.opacity(0.55), stripeColor.opacity(0.25)], startPoint: .top, endPoint: .bottom),
                    lineWidth: 1,
                )
                .allowsHitTesting(false)
            }
            .clipShape(shape)
            .shadow(color: Color.black.opacity(0.07), radius: 3, x: 0, y: 2)
    }
}

/// Exact match to KnotasTabBanner: title & subtitle LEFT, bare NeutronBinaryIcon RIGHT, dark gradient 0.86 -> 0.45.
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
                    SpatialDesignTokens.surfacePrimaryDark.opacity(0.86),
                    SpatialDesignTokens.surfacePrimaryDark.opacity(0.45),
                ],
                startPoint: .leading,
                endPoint: .trailing,
            )
            .allowsHitTesting(false)
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.80))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                }
                Spacer()
                Image("NeutronBinaryIcon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 26, height: 26)
                    .opacity(0.90)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
        }
        .frame(minHeight: 54, maxHeight: 68)
        .fixedSize(horizontal: false, vertical: true)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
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
            .font(.system(size: 10, weight: .bold))
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(adaptiveTint.opacity(0.16), in: Capsule())
            .foregroundStyle(adaptiveTint)
    }
}

public struct SpatialMistakeCounterPill: View {
    public let mistakes: Int
    public let maxMistakes: Int

    public init(mistakes: Int, maxMistakes: Int = 5) {
        self.mistakes = mistakes
        self.maxMistakes = maxMistakes
    }

    public var body: some View {
        HStack(spacing: 6) {
            Image(systemName: mistakes >= maxMistakes ? "xmark.octagon.fill" : "exclamationmark.triangle.fill")
                .font(.caption)
                .foregroundStyle(mistakes >= maxMistakes ? .red : (mistakes > 0 ? SpatialDesignTokens.accentGold : .secondary))
            Text("Mistakes: \(mistakes) / \(maxMistakes)")
                .font(.caption.monospacedDigit().weight(.semibold))
                .foregroundStyle(mistakes >= maxMistakes ? .red : .primary)
            Spacer()
            if mistakes >= maxMistakes {
                Text("Game Over")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(.red, in: Capsule())
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background((mistakes >= maxMistakes ? Color.red : SpatialDesignTokens.accentBrandLight).opacity(0.08), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

public struct SpatialEditorialCardChrome: ViewModifier {
    public var index: Int
    public init(index: Int = 0) { self.index = index }

    public func body(content: Content) -> some View {
        content.modifier(SpatialStripedCardChrome(index: index))
    }
}

public struct SpatialBoardSurfaceModifier: ViewModifier {
    public var tint: Color
    public var cornerRadius: CGFloat

    public init(tint: Color = SpatialDesignTokens.accentBrandLight, cornerRadius: CGFloat = 14) {
        self.tint = tint
        self.cornerRadius = cornerRadius
    }

    public func body(content: Content) -> some View {
        content.modifier(Dokus3DBoardModifier(tint: tint, cornerRadius: cornerRadius))
    }
}

/// Reusable tactile beveled tile view backed by Comfy Cloud machined textures.
public struct SpatialLuxuryTileView: View {
    @Environment(\.colorScheme) private var colorScheme
    public let pieceID: String?
    public let isHole: Bool
    public let isSuggested: Bool
    public let isLocked: Bool
    public let labelText: String?
    public let cornerRadius: CGFloat

    public init(
        pieceID: String?,
        isHole: Bool = false,
        isSuggested: Bool = false,
        isLocked: Bool = false,
        labelText: String? = nil,
        cornerRadius: CGFloat = 6,
    ) {
        self.pieceID = pieceID
        self.isHole = isHole
        self.isSuggested = isSuggested
        self.isLocked = isLocked
        self.labelText = labelText
        self.cornerRadius = cornerRadius
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        ZStack {
            if isHole {
                Image("TileTex_Recessed")
                    .resizable()
                    .scaledToFill()
                    .opacity(0.95)
                    .allowsHitTesting(false)
                shape.fill(Color.black.opacity(0.45))
                Image(systemName: "xmark")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.white.opacity(0.42))
            } else if let pieceID {
                let tint = SpatialDesignTokens.color(for: pieceID)
                let tex = SpatialDesignTokens.tileTextureName(for: pieceID)
                Image(tex)
                    .resizable()
                    .scaledToFill()
                    .allowsHitTesting(false)
                shape.fill(
                    LinearGradient(
                        colors: [tint.opacity(0.18), Color.clear, Color.black.opacity(0.18)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing,
                    ),
                )
                // Glossy top bevel highlight
                shape.fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.32), Color.clear, Color.black.opacity(0.14)],
                        startPoint: .top,
                        endPoint: .bottom,
                    ),
                )
                if let labelText, !labelText.isEmpty {
                    Text(labelText)
                        .font(.system(.caption2, design: .rounded).weight(.bold))
                        .foregroundStyle(.white)
                        .shadow(color: Color.black.opacity(0.75), radius: 1.2, x: 0, y: 1)
                        .minimumScaleFactor(0.55)
                        .lineLimit(1)
                }
            } else {
                Image("TileTex_Recessed")
                    .resizable()
                    .scaledToFill()
                    .opacity(colorScheme == .dark ? 0.52 : 0.16)
                    .allowsHitTesting(false)
                shape.fill(colorScheme == .dark ? Color.black.opacity(0.28) : Color.black.opacity(0.05))
                shape.strokeBorder(
                    LinearGradient(
                        colors: [Color.black.opacity(colorScheme == .dark ? 0.45 : 0.14), Color.white.opacity(colorScheme == .dark ? 0.08 : 0.45)],
                        startPoint: .top,
                        endPoint: .bottom,
                    ),
                    lineWidth: 1,
                )
            }
        }
        .clipShape(shape)
        .overlay {
            if pieceID != nil {
                shape.strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(isLocked ? 0.85 : 0.62), Color.black.opacity(0.35)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing,
                    ),
                    lineWidth: isLocked ? 1.8 : 1.1,
                )
                .allowsHitTesting(false)
            }
            if isSuggested {
                shape.strokeBorder(SpatialDesignTokens.accentGoldBright, lineWidth: 2.5)
                    .allowsHitTesting(false)
            }
        }
        .shadow(
            color: pieceID != nil ? Color.black.opacity(0.28) : .clear,
            radius: pieceID != nil ? 2.5 : 0,
            x: 0,
            y: pieceID != nil ? 1.5 : 0,
        )
    }
}
