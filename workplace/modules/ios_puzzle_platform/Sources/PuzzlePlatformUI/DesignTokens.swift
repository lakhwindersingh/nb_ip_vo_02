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

/// Shared 3D frosted-glass chrome with extruded base, specular top sheen, crisp dual outlines, and tactile press depression.
private struct DokusGlassSurface: ViewModifier {
    let tint: Color
    let cornerRadius: CGFloat
    let isFilled: Bool
    let isPressed: Bool

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let pressOffset: CGFloat = isPressed ? 2.5 : 0
        content
            .background {
                ZStack {
                    shape.fill(.ultraThinMaterial)
                    shape.fill(
                        LinearGradient(
                            colors: isFilled
                                ? [tint.opacity(isPressed ? 0.78 : 0.92), tint.opacity(isPressed ? 0.88 : 0.74)]
                                : [tint.opacity(isPressed ? 0.22 : 0.14), tint.opacity(isPressed ? 0.14 : 0.06)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    // Specular glass highlight across the upper edge
                    shape.fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(isFilled ? 0.36 : 0.46),
                                Color.white.opacity(0.06),
                                Color.clear,
                                Color.white.opacity(isFilled ? 0.08 : 0.14),
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
            }
            .overlay {
                // Inner bright glass rim + crisp outer outline
                ZStack {
                    shape.strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(isFilled ? 0.62 : 0.75),
                                Color.white.opacity(0.14),
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1.5
                    )
                    shape.strokeBorder(
                        isFilled ? tint.opacity(0.95) : tint.opacity(0.48),
                        lineWidth: 1
                    )
                }
                .allowsHitTesting(false)
            }
            .clipShape(shape)
            .background(
                // 3D extruded bottom lip
                shape
                    .fill(isFilled ? tint.opacity(0.95) : tint.opacity(0.32))
                    .overlay(shape.strokeBorder(Color.black.opacity(isFilled ? 0.28 : 0.18), lineWidth: 1).allowsHitTesting(false))
                    .offset(y: isPressed ? 1 : 3.5)
            )
            .offset(y: pressOffset)
            .padding(.bottom, 3.5)
            .shadow(
                color: (isFilled ? tint.opacity(0.28) : Color.black.opacity(0.12)),
                radius: isPressed ? 2 : 6,
                x: 0,
                y: isPressed ? 1 : 4
            )
            .scaleEffect(isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.20, dampingFraction: 0.76), value: isPressed)
    }
}

public enum DokusBoardTheme: String, CaseIterable, Identifiable, Sendable {
    case marble = "Marble"
    case sandalwood = "Sandalwood"
    case jade = "Jade"
    case editorialIvory = "Editorial Ivory"
    case midnightInk = "Midnight Ink"
    case espressoLinen = "Espresso Linen"
    case sageLibrary = "Sage Library"
    case obsidianSlate = "Obsidian Slate"
    case warmParchment = "Warm Parchment"
    case cyberGrid = "Cyber Grid"
    case frostedIce = "Frosted Ice"
    case beechwood = "Warm Beechwood"
    case slateMarble = "Slate Marble"
    case midnightFelt = "Midnight Felt"

    public var id: String { rawValue }
    public var textureName: String {
        switch self {
        case .marble: "BoardTex_Marble"
        case .sandalwood: "BoardTex_Sandalwood"
        case .jade: "BoardTex_Jade"
        case .editorialIvory: "BoardTex_EditorialIvory"
        case .midnightInk: "BoardTex_MidnightInk"
        case .espressoLinen: "BoardTex_EspressoLinen"
        case .sageLibrary: "BoardTex_SageLibrary"
        case .obsidianSlate: "BoardTex_ObsidianSlate"
        case .warmParchment: "BoardTex_WarmParchment"
        case .cyberGrid: "BoardTex_CyberGrid"
        case .frostedIce: "BoardTex_FrostedIce"
        case .beechwood: "BoardTex_Beechwood"
        case .slateMarble: "BoardTex_SlateMarble"
        case .midnightFelt: "BoardTex_MidnightFelt"
        }
    }
}

public struct DokusThemePicker: View {
    @AppStorage("dokus_board_theme") private var themeRaw: String = DokusBoardTheme.marble.rawValue
    public init() {}
    public var body: some View {
        Menu {
            Picker("Board Appearance", selection: $themeRaw) {
                ForEach(DokusBoardTheme.allCases) { t in Text(t.rawValue).tag(t.rawValue) }
            }
        } label: {
            HStack(spacing: 6) {
                Text("Board")
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer(minLength: 8)
                HStack(spacing: 5) {
                    Image(systemName: "paintpalette.fill")
                    Text(themeRaw)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption2.weight(.bold))
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(PuzzleDesignTokens.accentBrandLight)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(PuzzleDesignTokens.accentBrandLight.opacity(0.12), in: Capsule())
                .overlay(Capsule().strokeBorder(PuzzleDesignTokens.accentBrandLight.opacity(0.32), lineWidth: 1))
            }
            .frame(minHeight: 36)
            .contentShape(Rectangle())
        }
        .accessibilityLabel("Board appearance, \(themeRaw)")
    }
}

/// 3D beveled board container with extruded base, themed surface, and crisp dual outlines.
public struct Dokus3DBoardModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("dokus_board_theme") private var themeRaw: String = DokusBoardTheme.marble.rawValue
    public var tint: Color
    public var cornerRadius: CGFloat
    private var theme: DokusBoardTheme { DokusBoardTheme(rawValue: themeRaw) ?? .marble }

    public init(tint: Color = PuzzleDesignTokens.accentBrandLight, cornerRadius: CGFloat = 14) {
        self.tint = tint
        self.cornerRadius = cornerRadius
    }

    public func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let isDark = colorScheme == .dark
        content
            .background {
                ZStack {
                    Color.clear
                        .overlay {
                            Image(theme.textureName)
                                .resizable()
                                .scaledToFill()
                                .opacity(isDark ? (theme == .jade ? 0.48 : 0.24) : 0.85)
                                .allowsHitTesting(false)
                        }
                        .clipped()
                        .allowsHitTesting(false)
                    shape.fill(
                        LinearGradient(
                            colors: [Color.white.opacity(isDark ? 0.06 : 0.14), tint.opacity(0.06)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                }
            }
            .overlay {
                ZStack {
                    shape.strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.65), Color.clear],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1.5
                    )
                    shape.strokeBorder(tint.opacity(0.55), lineWidth: 1.5)
                }
                .allowsHitTesting(false)
            }
            .clipShape(shape)
            .background(
                shape
                    .fill(tint.opacity(0.24))
                    .overlay(shape.strokeBorder(tint.opacity(0.45), lineWidth: 1).allowsHitTesting(false))
                    .offset(y: 4)
            )
            .padding(.bottom, 4)
            .shadow(color: Color.black.opacity(0.16), radius: 10, x: 0, y: 5)
    }
}

public extension View {
    /// Applies a 3D beveled frame with crisp outlines for puzzle boards.
    func dokus3DBoard(tint: Color = PuzzleDesignTokens.accentBrandLight, cornerRadius: CGFloat = 14) -> some View {
        modifier(Dokus3DBoardModifier(tint: tint, cornerRadius: cornerRadius))
    }

    /// Applies a slight 3D tactile bevel, bottom lip, and crisp outline to individual board tiles.
    func dokus3DTile(
        cornerRadius: CGFloat = 6,
        borderColor: Color = Color.primary.opacity(0.28),
        borderWidth: CGFloat = 1,
        depth: CGFloat = 1.5
    ) -> some View {
        modifier(Dokus3DTileModifier(
            cornerRadius: cornerRadius,
            borderColor: borderColor,
            borderWidth: borderWidth,
            depth: depth
        ))
    }
}

/// Lightweight 3D tile bevel with top specular sheen, bottom lip, and crisp outline.
public struct Dokus3DTileModifier: ViewModifier {
    public var cornerRadius: CGFloat
    public var borderColor: Color
    public var borderWidth: CGFloat
    public var depth: CGFloat

    public init(cornerRadius: CGFloat = 6, borderColor: Color = Color.primary.opacity(0.28), borderWidth: CGFloat = 1, depth: CGFloat = 1.5) {
        self.cornerRadius = cornerRadius
        self.borderColor = borderColor
        self.borderWidth = borderWidth
        self.depth = depth
    }

    public func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .overlay {
                shape.fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.22), Color.clear, Color.black.opacity(0.08)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .allowsHitTesting(false)
            }
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Color.black.opacity(0.14))
                    .frame(height: depth)
                    .allowsHitTesting(false)
            }
            .overlay {
                shape.strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.55), Color.clear],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )
                .allowsHitTesting(false)
            }
            .clipShape(shape)
            .overlay(
                shape.stroke(borderColor, lineWidth: borderWidth)
                    .allowsHitTesting(false)
            )
    }
}

/// Editorial compact glassy button styles for Dokus.
public struct DokusPrimaryButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) private var colorScheme
    public var tint: Color
    public init(tint: Color = PuzzleDesignTokens.accentBrandLight) { self.tint = tint }

    public func makeBody(configuration: Configuration) -> some View {
        let resolvedTint = (colorScheme == .dark && tint == PuzzleDesignTokens.accentBrandLight)
            ? Color(red: 0.14, green: 0.45, blue: 0.78)
            : tint
        configuration.label
            .font(.footnote.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.85)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .frame(minHeight: 44)
            .foregroundStyle(.white)
            .modifier(DokusGlassSurface(tint: resolvedTint, cornerRadius: 10, isFilled: true, isPressed: configuration.isPressed))
    }
}

public struct DokusSecondaryButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) private var colorScheme
    public var tint: Color
    public var isActive: Bool
    public init(tint: Color = PuzzleDesignTokens.accentBrandLight, isActive: Bool = false) {
        self.tint = tint
        self.isActive = isActive
    }

    public func makeBody(configuration: Configuration) -> some View {
        let isDark = colorScheme == .dark
        let surfaceTint: Color = {
            if !isDark { return tint }
            if tint == .red { return Color(red: 0.98, green: 0.42, blue: 0.42) }
            if tint == PuzzleDesignTokens.accentBrandLight { return PuzzleDesignTokens.accentBrandDark }
            return tint
        }()
        let labelColor: Color = {
            if isActive { return isDark ? Color(red: 0.04, green: 0.08, blue: 0.14) : .white }
            if !isDark { return tint }
            if tint == .red { return Color(red: 1.0, green: 0.56, blue: 0.56) }
            return Color(red: 0.90, green: 0.96, blue: 1.0)
        }()
        configuration.label
            .font(.caption.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.85)
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .frame(minWidth: 44, minHeight: 44)
            .foregroundStyle(labelColor)
            .modifier(DokusGlassSurface(tint: surfaceTint, cornerRadius: 9, isFilled: isActive, isPressed: configuration.isPressed))
    }
}

public struct DokusKeypadButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) private var colorScheme
    public var tint: Color
    public init(tint: Color = PuzzleDesignTokens.accentBrandLight) { self.tint = tint }

    public func makeBody(configuration: Configuration) -> some View {
        let resolvedTint = (colorScheme == .dark && tint == PuzzleDesignTokens.accentBrandLight)
            ? Color(red: 0.14, green: 0.45, blue: 0.78)
            : tint
        configuration.label
            .font(.subheadline.monospacedDigit().weight(.semibold))
            .padding(.horizontal, 4)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, minHeight: 44, maxHeight: 48)
            .foregroundStyle(.white)
            .modifier(DokusGlassSurface(tint: resolvedTint, cornerRadius: 9, isFilled: true, isPressed: configuration.isPressed))
    }
}

/// Shared adaptive sizing helpers so small grids (2×2–5×5) look refined and balanced
/// without ever being over-enlarged into chunky tiles on iPad or overflowing on iPhone.
public enum PuzzleBoardSizing {
    public static func cellSide(
        availableWidth: CGFloat,
        columns: Int,
        spacing: CGFloat = 4,
        chromeWidth: CGFloat = 0,
        maxBoardSide: CGFloat,
        minCell: CGFloat = 44,
        maxCell: CGFloat = 88
    ) -> CGFloat {
        let cols = max(1, columns)
        let usable = min(maxBoardSide, max(0, availableWidth - chromeWidth))
        let totalSpacing = spacing * CGFloat(max(0, cols - 1))
        let raw = (usable - totalSpacing) / CGFloat(cols)
        return min(maxCell, max(minCell, raw.rounded(.down)))
    }

    public static func gridUnit(
        availableWidth: CGFloat,
        segments: Int,
        gutter: CGFloat,
        chromeWidth: CGFloat = 0,
        maxBoardSide: CGFloat,
        minUnit: CGFloat = 44,
        maxUnit: CGFloat = 98
    ) -> CGFloat {
        let count = max(1, segments)
        let usable = min(maxBoardSide, max(0, availableWidth - chromeWidth))
        let raw = (usable - CGFloat(count + 1) * gutter) / CGFloat(count)
        return min(maxUnit, max(minUnit, raw.rounded(.down)))
    }
}

public struct PuzzleWidthReader: ViewModifier {
    @Binding var width: CGFloat

    public func body(content: Content) -> some View {
        content
            .background(
                GeometryReader { proxy in
                    Color.clear
                        .onAppear {
                            if proxy.size.width > 0 { width = proxy.size.width }
                        }
                        .onChange(of: proxy.size.width) { _, newWidth in
                            if newWidth > 0 { width = newWidth }
                        }
                }
            )
    }
}

public extension View {
    func trackAvailableWidth(_ width: Binding<CGFloat>) -> some View {
        modifier(PuzzleWidthReader(width: width))
    }
}
