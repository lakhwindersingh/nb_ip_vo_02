import SwiftUI

public enum ChakraPatraDesignTokens {
    public static let minTapTarget: CGFloat = 48
    public static let cardCornerRadius: CGFloat = 14
    public static let surfacePrimaryLight = Color(red: 0.969, green: 0.961, blue: 0.941)
    public static let surfacePrimaryDark = Color(red: 0.043, green: 0.055, blue: 0.078)
    public static let accentBrandLight = Color(red: 0.059, green: 0.298, blue: 0.506)
    public static let accentBrandDark = Color(red: 0.220, green: 0.741, blue: 0.973)
    public static let accentGold = Color(red: 0.851, green: 0.467, blue: 0.024)
    public static let accentGoldBright = Color(red: 0.984, green: 0.749, blue: 0.141)
}

public enum ChakraPatraBoardTheme: String, CaseIterable, Identifiable, Sendable {
    case marble = "Marble"
    case sandalwood = "Sandalwood"
    case jade = "Jade"
    public var id: String { rawValue }
    public var textureName: String {
        switch self {
        case .marble: "BoardTex_Marble"
        case .sandalwood: "BoardTex_Sandalwood"
        case .jade: "BoardTex_Jade"
        }
    }
    public func surfaceColor(isDark: Bool) -> Color {
        switch self {
        case .marble:
            return isDark ? Color(red: 0.13, green: 0.14, blue: 0.16) : Color(red: 0.97, green: 0.95, blue: 0.90)
        case .sandalwood:
            return isDark ? Color(red: 0.17, green: 0.14, blue: 0.11) : Color(red: 0.94, green: 0.89, blue: 0.81)
        case .jade:
            return isDark ? Color(red: 0.11, green: 0.15, blue: 0.13) : Color(red: 0.89, green: 0.93, blue: 0.88)
        }
    }
    public func inlayLineColor(isDark: Bool, highContrast: Bool = false) -> Color {
        switch self {
        case .marble:
            return (isDark ? Color(red: 0.62, green: 0.80, blue: 0.98) : Color(red: 0.12, green: 0.25, blue: 0.42)).opacity(highContrast ? 1 : (isDark ? 0.65 : 0.62))
        case .sandalwood:
            return (isDark ? Color(red: 0.98, green: 0.86, blue: 0.58) : Color(red: 0.32, green: 0.16, blue: 0.06)).opacity(highContrast ? 1 : 0.65)
        case .jade:
            return (isDark ? Color(red: 0.68, green: 0.96, blue: 0.84) : Color(red: 0.04, green: 0.32, blue: 0.24)).opacity(highContrast ? 1 : 0.68)
        }
    }
}

public struct ChakraPatraThemePicker: View {
    @AppStorage("chakrapatra_board_theme") private var themeRaw: String = ChakraPatraBoardTheme.marble.rawValue
    public init() {}
    public var body: some View {
        Picker("Theme", selection: $themeRaw) {
            ForEach(ChakraPatraBoardTheme.allCases) { t in Text(t.rawValue).tag(t.rawValue) }
        }
        .pickerStyle(.segmented)
    }
}

private struct ChakraPatraGlassSurface: ViewModifier {
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    let tint: Color; let cornerRadius: CGFloat; let isFilled: Bool; let isPressed: Bool
    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let highContrast = accessibilityContrast == .increased
        content
            .background {
                ZStack {
                    shape.fill(.ultraThinMaterial)
                    shape.fill(LinearGradient(colors: isFilled ? [tint.opacity(isPressed ? 0.78 : 0.92), tint.opacity(isPressed ? 0.88 : 0.74)] : [tint.opacity(isPressed ? 0.30 : (highContrast ? 0.24 : 0.14)), tint.opacity(isPressed ? 0.22 : (highContrast ? 0.16 : 0.06))], startPoint: .topLeading, endPoint: .bottomTrailing))
                }
            }
            .overlay(shape.strokeBorder(isFilled ? tint.opacity(0.95) : tint.opacity(highContrast ? 0.94 : 0.48), lineWidth: highContrast ? 2 : 1).allowsHitTesting(false))
            .clipShape(shape)
            .background(shape.fill(isFilled ? tint.opacity(0.95) : tint.opacity(0.32)).offset(y: isPressed ? 1 : 3.5))
            .offset(y: isPressed ? 2.5 : 0)
            .padding(.bottom, 3.5)
            .scaleEffect(isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.20, dampingFraction: 0.76), value: isPressed)
    }
}

public struct ChakraPatraPrimaryButtonStyle: ButtonStyle {
    public var tint: Color
    public init(tint: Color = ChakraPatraDesignTokens.accentBrandLight) { self.tint = tint }
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.footnote.weight(.semibold))
            .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 12).padding(.vertical, 6).frame(minWidth: ChakraPatraDesignTokens.minTapTarget, minHeight: ChakraPatraDesignTokens.minTapTarget).foregroundStyle(.white)
            .modifier(ChakraPatraGlassSurface(tint: tint, cornerRadius: 10, isFilled: true, isPressed: configuration.isPressed))
    }
}

public struct ChakraPatraSecondaryButtonStyle: ButtonStyle {
    @Environment(\.colorScheme) private var colorScheme
    public var tint: Color; public var isActive: Bool
    public init(tint: Color = ChakraPatraDesignTokens.accentBrandLight, isActive: Bool = false) { self.tint = tint; self.isActive = isActive }
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.caption.weight(.semibold))
            .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 9).padding(.vertical, 5).frame(minWidth: ChakraPatraDesignTokens.minTapTarget, minHeight: ChakraPatraDesignTokens.minTapTarget).foregroundStyle(isActive ? Color.white : (colorScheme == .dark ? Color.white : Color.primary))
            .modifier(ChakraPatraGlassSurface(tint: tint, cornerRadius: 9, isFilled: isActive, isPressed: configuration.isPressed))
    }
}

public struct ChakraPatraTableBoardModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    @AppStorage("chakrapatra_board_theme") private var themeRaw: String = ChakraPatraBoardTheme.marble.rawValue
    public var tint: Color; public var cornerRadius: CGFloat
    private var theme: ChakraPatraBoardTheme { ChakraPatraBoardTheme(rawValue: themeRaw) ?? .marble }

    public func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let isDark = colorScheme == .dark
        let highContrast = accessibilityContrast == .increased
        content
            .background {
                ZStack {
                    shape.fill(theme.surfaceColor(isDark: isDark))
                    Color.clear
                        .overlay {
                            Image(theme.textureName)
                                .resizable()
                                .scaledToFill()
                                .opacity(highContrast ? 0.12 : (isDark ? 0.15 : 0.42))
                                .allowsHitTesting(false)
                        }
                        .clipped()
                        .allowsHitTesting(false)
                    shape.fill(tint.opacity(highContrast ? 0.04 : 0.025))
                }
                .clipShape(shape)
            }
            .overlay(shape.strokeBorder(theme.inlayLineColor(isDark: isDark, highContrast: highContrast), lineWidth: highContrast ? 2.4 : 1.2).allowsHitTesting(false))
            .clipShape(shape)
            .shadow(color: Color.black.opacity(isDark ? 0.22 : 0.10), radius: 12, x: 0, y: 5)
    }
}

public extension View {
    func chakrapatra3DBoard(tint: Color = ChakraPatraDesignTokens.accentBrandLight, cornerRadius: CGFloat = 14) -> some View {
        modifier(ChakraPatraTableBoardModifier(tint: tint, cornerRadius: cornerRadius))
    }
}

public struct ChakraPatraStripedCardChrome: ViewModifier {
    public let index: Int
    public init(index: Int) { self.index = index }
    private var stripeColor: Color { index.isMultiple(of: 2) ? Color.white : Color(white: 0.56) }
    public func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 14).padding(.trailing, 12).padding(.vertical, 10)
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
            .overlay(alignment: .bottom) { Rectangle().fill(stripeColor.opacity(0.22)).frame(height: 1.5).allowsHitTesting(false) }
            .overlay { shape.strokeBorder(LinearGradient(colors: [Color.white.opacity(0.55), stripeColor.opacity(0.25)], startPoint: .top, endPoint: .bottom), lineWidth: 1).allowsHitTesting(false) }
            .clipShape(shape)
            .shadow(color: Color.black.opacity(0.07), radius: 3, x: 0, y: 2)
    }
}

public struct ChakraPatraTabBanner: View {
    public let title: String; public let subtitle: String
    public init(title: String, subtitle: String) { self.title = title; self.subtitle = subtitle }
    public var body: some View {
        ZStack(alignment: .leading) {
            Image("ChakraPatraHeroBanner").resizable().scaledToFill().allowsHitTesting(false).frame(height: 54).clipped()
                .overlay(LinearGradient(colors: [ChakraPatraDesignTokens.surfacePrimaryDark.opacity(0.86), ChakraPatraDesignTokens.surfacePrimaryDark.opacity(0.45)], startPoint: .leading, endPoint: .trailing).allowsHitTesting(false))
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).font(.headline.bold()).foregroundStyle(.white)
                    Text(subtitle).font(.caption2).foregroundStyle(.white.opacity(0.80))
                }
                Spacer()
                Image("NeutronBinaryIcon").resizable().scaledToFit().frame(width: 26, height: 26).opacity(0.90)
            }
            .padding(.horizontal, 14)
        }
        .frame(height: 54).clipShape(RoundedRectangle(cornerRadius: 12)).padding(.horizontal)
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
        self.puzzleName = puzzleName; self.startDate = startDate; self.isPaused = isPaused; self.staticSeconds = frozenSeconds
        self.mistakes = mistakes; self.maxMistakes = maxMistakes
    }
    public var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(puzzleName).font(.subheadline.weight(.semibold))
                Text("Circular Ganjifa Mode").font(.caption2).foregroundStyle(.secondary)
            }
            Spacer()
            if let mistakes {
                HStack(spacing: 4) {
                    Image(systemName: mistakes >= maxMistakes ? "xmark.octagon.fill" : "exclamationmark.triangle.fill")
                    Text("\(mistakes)/\(maxMistakes)").monospacedDigit()
                }
                .font(.caption2.weight(.bold))
                .foregroundStyle(mistakes >= maxMistakes ? .red : (mistakes > 0 ? ChakraPatraDesignTokens.accentGold : .secondary))
                .padding(.horizontal, 7).padding(.vertical, 4)
                .background((mistakes >= maxMistakes ? Color.red : ChakraPatraDesignTokens.accentBrandLight).opacity(0.08))
                .clipShape(Capsule())
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Mistakes \(mistakes) of \(maxMistakes)\(mistakes >= maxMistakes ? ", game over" : "")")
            }
            if isPaused {
                Text(Self.format(staticSeconds ?? 0)).font(.callout.monospacedDigit().weight(.bold))
            } else {
                TimelineView(.periodic(from: startDate, by: 1)) { ctx in
                    Text(Self.format(max(0, Int(ctx.date.timeIntervalSince(startDate))))).font(.callout.monospacedDigit().weight(.bold))
                }
            }
        }
        .padding(.horizontal, 12).padding(.vertical, 8)
        .background(ChakraPatraDesignTokens.surfacePrimaryLight.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    private static func format(_ s: Int) -> String { String(format: "%02d:%02d", s / 60, s % 60) }
}

public struct MistakeCounterPill: View {
    public let mistakes: Int; public let maxMistakes: Int
    public init(mistakes: Int, maxMistakes: Int = 5) { self.mistakes = mistakes; self.maxMistakes = maxMistakes }
    public var body: some View {
        HStack(spacing: 6) {
            Image(systemName: mistakes >= maxMistakes ? "xmark.octagon.fill" : "exclamationmark.triangle.fill")
                .font(.caption).foregroundStyle(mistakes >= maxMistakes ? .red : (mistakes > 0 ? ChakraPatraDesignTokens.accentGold : .secondary))
            Text("Mistakes: \(mistakes) / \(maxMistakes)")
                .font(.caption.monospacedDigit().weight(.semibold)).foregroundStyle(mistakes >= maxMistakes ? .red : .primary)
            Spacer()
            if mistakes >= maxMistakes {
                Text("Game Over").font(.caption2.weight(.bold)).foregroundStyle(.white)
                    .padding(.horizontal, 8).padding(.vertical, 3).background(.red).clipShape(Capsule())
            }
        }
        .padding(.horizontal, 12).padding(.vertical, 6)
        .background((mistakes >= maxMistakes ? Color.red : ChakraPatraDesignTokens.accentBrandLight).opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .padding(.horizontal)
    }
}
