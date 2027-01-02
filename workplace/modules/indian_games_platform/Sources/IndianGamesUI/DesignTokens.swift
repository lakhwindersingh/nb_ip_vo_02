import SwiftUI

public enum PasaCowrieDesignTokens {
    public static let minTapTarget: CGFloat = 48
    public static let cardCornerRadius: CGFloat = 14
    public static let surfacePrimaryLight = Color(red: 0.969, green: 0.961, blue: 0.941) // #F7F5F0
    public static let surfacePrimaryDark = Color(red: 0.043, green: 0.055, blue: 0.078)  // #0B0E14
    public static let accentBrandLight = Color(red: 0.059, green: 0.298, blue: 0.506)    // #0F4C81
    public static let accentBrandDark = Color(red: 0.220, green: 0.741, blue: 0.973)     // #38BDF8
    public static let accentGold = Color(red: 0.851, green: 0.467, blue: 0.024)          // #D97706
    public static let accentGoldBright = Color(red: 0.984, green: 0.749, blue: 0.141)    // #FBBF24
}

private struct PasaCowrieGlassSurface: ViewModifier {
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    let tint: Color
    let cornerRadius: CGFloat
    let isFilled: Bool
    let isPressed: Bool

    func body(content: Content) -> some View {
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
                                : [tint.opacity(isPressed ? 0.30 : (highContrast ? 0.24 : 0.14)), tint.opacity(isPressed ? 0.22 : (highContrast ? 0.16 : 0.06))],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    shape.fill(
                        LinearGradient(
                            colors: [Color.white.opacity(isFilled ? 0.36 : 0.46), Color.white.opacity(0.06), Color.clear, Color.white.opacity(0.10)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                }
            }
            .overlay {
                ZStack {
                    shape.strokeBorder(LinearGradient(colors: [Color.white.opacity(isFilled ? 0.62 : 0.75), Color.white.opacity(0.14)], startPoint: .top, endPoint: .bottom), lineWidth: highContrast ? 2 : 1.5)
                    shape.strokeBorder(isFilled ? tint.opacity(0.95) : tint.opacity(highContrast ? 0.94 : 0.48), lineWidth: highContrast ? 1.5 : 1)
                }
                .allowsHitTesting(false)
            }
            .clipShape(shape)
            .background(
                shape
                    .fill(isFilled ? tint.opacity(0.95) : tint.opacity(0.32))
                    .overlay(shape.strokeBorder(Color.black.opacity(isFilled ? 0.28 : 0.18), lineWidth: 1).allowsHitTesting(false))
                    .offset(y: isPressed ? 1 : 3.5)
            )
            .offset(y: isPressed ? 2.5 : 0)
            .padding(.bottom, 3.5)
            .shadow(color: isFilled ? tint.opacity(0.28) : Color.black.opacity(0.12), radius: isPressed ? 2 : 6, x: 0, y: isPressed ? 1 : 4)
            .scaleEffect(isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.20, dampingFraction: 0.76), value: isPressed)
    }
}

extension EnvironmentValues {
    @Entry var pasaCowrieButtonFillsWidth = false
}

public struct PasaCowriePrimaryButtonStyle: ButtonStyle {
    @Environment(\.pasaCowrieButtonFillsWidth) private var fillsWidth
    public var tint: Color
    public init(tint: Color = PasaCowrieDesignTokens.accentBrandLight) { self.tint = tint }
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.footnote.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.85)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .frame(maxWidth: fillsWidth ? .infinity : nil, minHeight: PasaCowrieDesignTokens.minTapTarget)
            .foregroundStyle(.white)
            .modifier(PasaCowrieGlassSurface(tint: tint, cornerRadius: 10, isFilled: true, isPressed: configuration.isPressed))
            .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

public struct PasaCowrieSecondaryButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) private var colorScheme
    public var tint: Color
    public var isActive: Bool
    @Environment(\.pasaCowrieButtonFillsWidth) private var fillsWidth
    public init(tint: Color = PasaCowrieDesignTokens.accentBrandLight, isActive: Bool = false) {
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
            .frame(maxWidth: fillsWidth ? .infinity : nil, minHeight: PasaCowrieDesignTokens.minTapTarget)
            .foregroundStyle(isActive ? .white : (colorScheme == .dark ? Color.white : Color.primary))
            .modifier(PasaCowrieGlassSurface(tint: tint, cornerRadius: 9, isFilled: isActive, isPressed: configuration.isPressed))
            .contentShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
    }
}

public enum PasaCowrieBoardTheme: String, CaseIterable, Identifiable, Sendable {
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

    public var lineColor: Color {
        switch self {
        case .sandalwood, .beechwood, .warmParchment, .espressoLinen:
            Color(red: 0.48, green: 0.28, blue: 0.12)
        case .jade, .sageLibrary:
            Color(red: 0.36, green: 0.88, blue: 0.68)
        case .cyberGrid, .frostedIce:
            Color(red: 0.24, green: 0.58, blue: 0.78)
        case .midnightInk, .midnightFelt, .obsidianSlate, .slateMarble, .marble, .editorialIvory:
            PasaCowrieDesignTokens.accentBrandLight
        }
    }

    public var accentColor: Color {
        switch self {
        case .sandalwood, .beechwood, .warmParchment, .espressoLinen:
            Color(red: 0.80, green: 0.52, blue: 0.16)
        case .jade, .sageLibrary:
            Color(red: 0.92, green: 0.34, blue: 0.42)
        case .cyberGrid, .frostedIce, .midnightInk, .midnightFelt, .obsidianSlate, .slateMarble, .marble, .editorialIvory:
            PasaCowrieDesignTokens.accentGold
        }
    }

    public func inlayLineColor(isDark: Bool, highContrast: Bool = false) -> Color {
        let opacity = highContrast ? 1.0 : 0.82
        switch self {
        case .sandalwood, .beechwood, .warmParchment, .espressoLinen:
            return (isDark ? Color(red: 0.98, green: 0.86, blue: 0.58) : Color(red: 0.32, green: 0.16, blue: 0.06)).opacity(opacity)
        case .jade, .sageLibrary:
            return (isDark ? Color(red: 0.68, green: 0.96, blue: 0.84) : Color(red: 0.04, green: 0.32, blue: 0.24)).opacity(opacity)
        case .cyberGrid, .frostedIce, .midnightInk, .midnightFelt, .obsidianSlate, .slateMarble, .marble, .editorialIvory:
            return (isDark ? Color(red: 0.62, green: 0.80, blue: 0.98) : Color(red: 0.12, green: 0.25, blue: 0.42)).opacity(opacity)
        }
    }

    public func inlayAccentColor(isDark: Bool, highContrast: Bool = false) -> Color {
        let opacity = highContrast ? 1.0 : 0.92
        switch self {
        case .sandalwood, .beechwood, .warmParchment, .espressoLinen:
            return (isDark ? Color(red: 0.99, green: 0.80, blue: 0.34) : Color(red: 0.68, green: 0.38, blue: 0.04)).opacity(opacity)
        case .jade, .sageLibrary:
            return (isDark ? Color(red: 0.98, green: 0.48, blue: 0.54) : Color(red: 0.72, green: 0.16, blue: 0.24)).opacity(opacity)
        case .cyberGrid, .frostedIce, .midnightInk, .midnightFelt, .obsidianSlate, .slateMarble, .marble, .editorialIvory:
            return (isDark ? Color(red: 0.99, green: 0.78, blue: 0.24) : Color(red: 0.76, green: 0.42, blue: 0.02)).opacity(opacity)
        }
    }
}

public struct PasaCowrieThemePicker: View {
    @AppStorage("varga_board_theme") private var themeRaw: String = PasaCowrieBoardTheme.marble.rawValue
    public init() {}
    public var body: some View {
        Menu {
            Picker("Board Appearance", selection: $themeRaw) {
                ForEach(PasaCowrieBoardTheme.allCases) { t in
                    Text(t.rawValue).tag(t.rawValue)
                }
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
                .foregroundStyle(PasaCowrieDesignTokens.accentBrandLight)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(PasaCowrieDesignTokens.accentBrandLight.opacity(0.12), in: Capsule())
                .overlay(Capsule().strokeBorder(PasaCowrieDesignTokens.accentBrandLight.opacity(0.32), lineWidth: 1))
            }
            .frame(minHeight: 36)
            .contentShape(Rectangle())
        }
        .accessibilityLabel("Board appearance, \(themeRaw)")
    }
}

public struct PasaCowrieAssetThemeModifier: ViewModifier {
    @AppStorage("varga_board_theme") private var themeRaw: String = PasaCowrieBoardTheme.marble.rawValue
    public let isPlayer: Bool
    public init(isPlayer: Bool = true) { self.isPlayer = isPlayer }

    private var theme: PasaCowrieBoardTheme { PasaCowrieBoardTheme(rawValue: themeRaw) ?? .marble }

    public func body(content: Content) -> some View {
        switch theme {
        case .sandalwood, .beechwood, .warmParchment, .espressoLinen:
            content
                .hueRotation(.degrees(isPlayer ? -14 : 22))
                .saturation(isPlayer ? 0.92 : 0.78)
                .colorMultiply(isPlayer ? Color(red: 1.0, green: 0.93, blue: 0.84) : Color(red: 0.92, green: 0.96, blue: 0.94))
        case .jade, .sageLibrary:
            content
                .hueRotation(.degrees(isPlayer ? 95 : 132))
                .saturation(1.08)
                .contrast(1.06)
        case .cyberGrid, .frostedIce, .midnightInk, .midnightFelt, .obsidianSlate, .slateMarble, .marble, .editorialIvory:
            content
        }
    }
}

public struct PasaCowrieMarbleBoardSurface: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    @AppStorage("varga_board_theme") private var themeRaw: String = PasaCowrieBoardTheme.marble.rawValue
    public init() {}

    private var theme: PasaCowrieBoardTheme { PasaCowrieBoardTheme(rawValue: themeRaw) ?? .marble }

    public var body: some View {
        let isDark = colorScheme == .dark
        let highContrast = accessibilityContrast == .increased
        ZStack {
            Color.clear
                .overlay {
                    Image(theme.textureName)
                        .resizable()
                        .scaledToFill()
                        .opacity(isDark ? (highContrast ? 0.20 : 0.42) : (highContrast ? 0.44 : 0.68))
                        .allowsHitTesting(false)
                }
                .clipped()
                .allowsHitTesting(false)
            LinearGradient(
                colors: baseGradient(isDark: isDark),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .opacity(isDark ? (highContrast ? 0.96 : 0.72) : (highContrast ? 0.52 : 0.22))
            RadialGradient(
                colors: [Color.white.opacity(highContrast ? 0.04 : (isDark ? 0.05 : 0.18)), Color.clear],
                center: .topLeading,
                startRadius: 10,
                endRadius: 360
            )
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func baseGradient(isDark: Bool) -> [Color] {
        switch theme {
        case .sandalwood, .beechwood, .warmParchment, .espressoLinen:
            return isDark
                ? [Color(red: 0.18, green: 0.11, blue: 0.06), Color(red: 0.12, green: 0.07, blue: 0.04)]
                : [Color(red: 0.93, green: 0.82, blue: 0.67), Color(red: 0.85, green: 0.71, blue: 0.53)]
        case .jade, .sageLibrary:
            return isDark
                ? [Color(red: 0.04, green: 0.13, blue: 0.11), Color(red: 0.03, green: 0.08, blue: 0.07)]
                : [Color(red: 0.78, green: 0.89, blue: 0.84), Color(red: 0.66, green: 0.81, blue: 0.75)]
        case .cyberGrid, .frostedIce, .midnightInk, .midnightFelt, .obsidianSlate, .slateMarble, .marble, .editorialIvory:
            return isDark
                ? [Color(red: 0.067, green: 0.086, blue: 0.122), Color(red: 0.098, green: 0.125, blue: 0.176)]
                : [Color(red: 0.965, green: 0.953, blue: 0.925), Color(red: 0.915, green: 0.896, blue: 0.857)]
        }
    }
}

public struct PasaCowrie3DBoardModifier: ViewModifier {
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    public var tint: Color
    public var cornerRadius: CGFloat
    public func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let highContrast = accessibilityContrast == .increased
        content
            .background {
                ZStack {
                    PasaCowrieMarbleBoardSurface()
                    shape.fill(tint.opacity(0.04))
                }
            }
            .overlay {
                ZStack {
                    shape.strokeBorder(LinearGradient(colors: [Color.white.opacity(0.55), Color.clear], startPoint: .top, endPoint: .bottom), lineWidth: highContrast ? 2 : 1.2)
                    shape.strokeBorder(tint.opacity(highContrast ? 0.90 : 0.40), lineWidth: highContrast ? 1.8 : 1.2)
                }
                .allowsHitTesting(false)
            }
            .clipShape(shape)
            .background(
                shape.fill(tint.opacity(0.22))
                    .overlay(shape.strokeBorder(tint.opacity(0.38), lineWidth: 1).allowsHitTesting(false))
                    .offset(y: 4)
            )
            .padding(.bottom, 4)
            .shadow(color: Color.black.opacity(0.16), radius: 10, x: 0, y: 5)
    }
}

public struct PasaCowrie3DTileModifier: ViewModifier {
    public var cornerRadius: CGFloat
    public var borderColor: Color
    public var borderWidth: CGFloat
    public var depth: CGFloat
    public func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .overlay {
                shape.fill(LinearGradient(colors: [Color.white.opacity(0.22), Color.clear, Color.black.opacity(0.08)], startPoint: .top, endPoint: .bottom))
                    .allowsHitTesting(false)
            }
            .overlay(alignment: .bottom) {
                Rectangle().fill(Color.black.opacity(0.14)).frame(height: depth).allowsHitTesting(false)
            }
            .overlay {
                shape.strokeBorder(LinearGradient(colors: [Color.white.opacity(0.55), Color.clear], startPoint: .top, endPoint: .bottom), lineWidth: 1)
                    .allowsHitTesting(false)
            }
            .clipShape(shape)
            .overlay(shape.stroke(borderColor, lineWidth: borderWidth).allowsHitTesting(false))
    }
}

public extension View {
    func varga3DBoard(tint: Color = PasaCowrieDesignTokens.accentBrandLight, cornerRadius: CGFloat = 14) -> some View {
        modifier(PasaCowrie3DBoardModifier(tint: tint, cornerRadius: cornerRadius))
    }
    func varga3DTile(cornerRadius: CGFloat = 6, borderColor: Color = Color.primary.opacity(0.28), borderWidth: CGFloat = 1, depth: CGFloat = 1.5) -> some View {
        modifier(PasaCowrie3DTileModifier(cornerRadius: cornerRadius, borderColor: borderColor, borderWidth: borderWidth, depth: depth))
    }
    func vargaAssetTheme(isPlayer: Bool = true) -> some View {
        modifier(PasaCowrieAssetThemeModifier(isPlayer: isPlayer))
    }
}

public struct PasaCowrieStripedCardChrome: ViewModifier {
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
                    shape.fill(LinearGradient(colors: [stripeColor.opacity(index.isMultiple(of: 2) ? 0.20 : 0.16), stripeColor.opacity(0.05)], startPoint: .topLeading, endPoint: .bottomTrailing))
                }
            }
            .overlay(alignment: .leading) {
                Rectangle().fill(LinearGradient(colors: [stripeColor, stripeColor.opacity(0.75)], startPoint: .top, endPoint: .bottom)).frame(width: 4.5)
                    .allowsHitTesting(false)
            }
            .overlay(alignment: .bottom) {
                Rectangle().fill(stripeColor.opacity(0.22)).frame(height: 1.5)
                    .allowsHitTesting(false)
            }
            .overlay {
                shape.strokeBorder(LinearGradient(colors: [Color.white.opacity(0.55), stripeColor.opacity(0.25)], startPoint: .top, endPoint: .bottom), lineWidth: 1)
                    .allowsHitTesting(false)
            }
            .clipShape(shape)
            .shadow(color: Color.black.opacity(0.07), radius: 3, x: 0, y: 2)
    }
}

public struct PasaCowrieTabBanner: View {
    public let title: String
    public let subtitle: String
    public init(title: String, subtitle: String) { self.title = title; self.subtitle = subtitle }
    public var body: some View {
        ZStack(alignment: .leading) {
            Image("PasaCowrieHeroBanner")
                .resizable()
                .scaledToFill().allowsHitTesting(false)
                .frame(height: 54)
                .clipped()
                .overlay(
                    LinearGradient(
                        colors: [PasaCowrieDesignTokens.surfacePrimaryDark.opacity(0.86), PasaCowrieDesignTokens.surfacePrimaryDark.opacity(0.45)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .allowsHitTesting(false)
                )
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).font(.headline.bold()).foregroundStyle(.white)
                    Text(subtitle).font(.caption2).foregroundStyle(.white.opacity(0.80))
                }
                Spacer()
                Image("NeutronBinaryIcon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 26, height: 26)
                    .opacity(0.90)
            }
            .padding(.horizontal, 14)
        }
        .frame(height: 54)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
    }
}

public struct LiveSolveTimerCard: View {
    public let puzzleName: String
    private let startDate: Date
    private let staticSeconds: Int?
    private let isPaused: Bool
    private let mistakes: Int?
    private let maxMistakes: Int

    public init(puzzleName: String, startDate: Date, isPaused: Bool = false, frozenSeconds: Int? = nil, mistakes: Int? = nil, maxMistakes: Int = 5) {
        self.puzzleName = puzzleName
        self.startDate = startDate
        self.isPaused = isPaused
        self.staticSeconds = frozenSeconds
        self.mistakes = mistakes
        self.maxMistakes = maxMistakes
    }

    public var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(puzzleName).font(.subheadline.weight(.semibold))
                Text("Historical Heritage Mode").font(.caption2).foregroundStyle(.secondary)
            }
            Spacer()
            if let mistakes {
                HStack(spacing: 4) {
                    Image(systemName: mistakes >= maxMistakes ? "xmark.octagon.fill" : "exclamationmark.triangle.fill")
                    Text("\(mistakes)/\(maxMistakes)").monospacedDigit()
                }
                .font(.caption2.weight(.bold))
                .foregroundStyle(mistakes >= maxMistakes ? .red : (mistakes > 0 ? PasaCowrieDesignTokens.accentGold : .secondary))
                .padding(.horizontal, 7)
                .padding(.vertical, 4)
                .background((mistakes >= maxMistakes ? Color.red : PasaCowrieDesignTokens.accentBrandLight).opacity(0.08))
                .clipShape(Capsule())
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Mistakes \(mistakes) of \(maxMistakes)\(mistakes >= maxMistakes ? ", game over" : "")")
            }
            if isPaused {
                Text(Self.format(staticSeconds ?? 0)).font(.callout.monospacedDigit().weight(.bold))
            } else {
                TimelineView(.periodic(from: startDate, by: 1)) { ctx in
                    Text(Self.format(max(0, Int(ctx.date.timeIntervalSince(startDate)))))
                        .font(.callout.monospacedDigit().weight(.bold))
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(PasaCowrieDesignTokens.surfacePrimaryLight.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private static func format(_ s: Int) -> String { String(format: "%02d:%02d", s / 60, s % 60) }
}

public struct MistakeCounterPill: View {
    public let mistakes: Int
    public let maxMistakes: Int
    public init(mistakes: Int, maxMistakes: Int = 5) { self.mistakes = mistakes; self.maxMistakes = maxMistakes }
    public var body: some View {
        HStack(spacing: 6) {
            Image(systemName: mistakes >= maxMistakes ? "xmark.octagon.fill" : "exclamationmark.triangle.fill")
                .font(.caption)
                .foregroundStyle(mistakes >= maxMistakes ? .red : (mistakes > 0 ? PasaCowrieDesignTokens.accentGold : .secondary))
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
                    .background(.red)
                    .clipShape(Capsule())
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background((mistakes >= maxMistakes ? Color.red : PasaCowrieDesignTokens.accentBrandLight).opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .padding(.horizontal)
    }
}
