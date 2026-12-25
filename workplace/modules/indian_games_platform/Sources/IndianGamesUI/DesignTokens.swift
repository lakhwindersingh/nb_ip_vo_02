import SwiftUI

public enum VargaDesignTokens {
    public static let minTapTarget: CGFloat = 44
    public static let cardCornerRadius: CGFloat = 14
    public static let surfacePrimaryLight = Color(red: 0.969, green: 0.961, blue: 0.941) // #F7F5F0
    public static let surfacePrimaryDark = Color(red: 0.043, green: 0.055, blue: 0.078)  // #0B0E14
    public static let accentBrandLight = Color(red: 0.059, green: 0.298, blue: 0.506)    // #0F4C81
    public static let accentBrandDark = Color(red: 0.220, green: 0.741, blue: 0.973)     // #38BDF8
    public static let accentGold = Color(red: 0.851, green: 0.467, blue: 0.024)          // #D97706
    public static let accentGoldBright = Color(red: 0.984, green: 0.749, blue: 0.141)    // #FBBF24
}

private struct VargaGlassSurface: ViewModifier {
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
                                ? [tint.opacity(isPressed ? 0.78 : 0.92), tint.opacity(isPressed ? 0.88 : 0.74)]
                                : [tint.opacity(isPressed ? 0.22 : 0.14), tint.opacity(isPressed ? 0.14 : 0.06)],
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
                    shape.strokeBorder(LinearGradient(colors: [Color.white.opacity(isFilled ? 0.62 : 0.75), Color.white.opacity(0.14)], startPoint: .top, endPoint: .bottom), lineWidth: 1.5)
                    shape.strokeBorder(isFilled ? tint.opacity(0.95) : tint.opacity(0.48), lineWidth: 1)
                }
            }
            .clipShape(shape)
            .background(
                shape
                    .fill(isFilled ? tint.opacity(0.95) : tint.opacity(0.32))
                    .overlay(shape.strokeBorder(Color.black.opacity(isFilled ? 0.28 : 0.18), lineWidth: 1))
                    .offset(y: isPressed ? 1 : 3.5)
            )
            .offset(y: isPressed ? 2.5 : 0)
            .padding(.bottom, 3.5)
            .shadow(color: isFilled ? tint.opacity(0.28) : Color.black.opacity(0.12), radius: isPressed ? 2 : 6, x: 0, y: isPressed ? 1 : 4)
            .scaleEffect(isPressed ? 0.97 : 1.0)
            .animation(.spring(response: 0.20, dampingFraction: 0.76), value: isPressed)
    }
}

public struct VargaPrimaryButtonStyle: ButtonStyle {
    public var tint: Color
    public init(tint: Color = VargaDesignTokens.accentBrandLight) { self.tint = tint }
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.footnote.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.85)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .frame(minHeight: 36)
            .foregroundStyle(.white)
            .modifier(VargaGlassSurface(tint: tint, cornerRadius: 10, isFilled: true, isPressed: configuration.isPressed))
    }
}

public struct VargaSecondaryButtonStyle: ButtonStyle {
    public var tint: Color
    public var isActive: Bool
    public init(tint: Color = VargaDesignTokens.accentBrandLight, isActive: Bool = false) {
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
            .modifier(VargaGlassSurface(tint: tint, cornerRadius: 9, isFilled: isActive, isPressed: configuration.isPressed))
    }
}

public struct VargaMarbleBoardSurface: View {
    @Environment(\.colorScheme) private var colorScheme
    public init() {}

    public var body: some View {
        let isDark = colorScheme == .dark
        ZStack {
            LinearGradient(
                colors: isDark
                    ? [Color(red: 0.067, green: 0.086, blue: 0.122), Color(red: 0.098, green: 0.125, blue: 0.176), Color(red: 0.055, green: 0.071, blue: 0.102)]
                    : [Color(red: 0.965, green: 0.953, blue: 0.925), Color(red: 0.925, green: 0.906, blue: 0.867), Color(red: 0.953, green: 0.937, blue: 0.902)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Canvas { ctx, size in
                let veinColor = isDark
                    ? Color.white.opacity(0.055)
                    : Color(red: 0.42, green: 0.37, blue: 0.30).opacity(0.085)
                let goldVein = VargaDesignTokens.accentGold.opacity(isDark ? 0.09 : 0.08)

                let veins: [(CGPoint, CGPoint, CGPoint, CGPoint, Bool)] = [
                    (CGPoint(x: 0, y: size.height * 0.18), CGPoint(x: size.width * 0.35, y: size.height * 0.10), CGPoint(x: size.width * 0.65, y: size.height * 0.34), CGPoint(x: size.width, y: size.height * 0.24), false),
                    (CGPoint(x: 0, y: size.height * 0.62), CGPoint(x: size.width * 0.28, y: size.height * 0.72), CGPoint(x: size.width * 0.72, y: size.height * 0.48), CGPoint(x: size.width, y: size.height * 0.68), true),
                    (CGPoint(x: size.width * 0.15, y: 0), CGPoint(x: size.width * 0.32, y: size.height * 0.42), CGPoint(x: size.width * 0.58, y: size.height * 0.66), CGPoint(x: size.width * 0.82, y: size.height), false),
                    (CGPoint(x: size.width * 0.75, y: 0), CGPoint(x: size.width * 0.52, y: size.height * 0.28), CGPoint(x: size.width * 0.40, y: size.height * 0.75), CGPoint(x: size.width * 0.20, y: size.height), true)
                ]
                for (p0, c1, c2, p1, isGold) in veins {
                    var path = Path()
                    path.move(to: p0)
                    path.addCurve(to: p1, control1: c1, control2: c2)
                    ctx.stroke(path, with: .color(isGold ? goldVein : veinColor), lineWidth: isGold ? 1.1 : 1.8)
                }
            }
            RadialGradient(
                colors: [Color.white.opacity(isDark ? 0.05 : 0.22), Color.clear],
                center: .topLeading,
                startRadius: 10,
                endRadius: 340
            )
        }
    }
}

public struct Varga3DBoardModifier: ViewModifier {
    public var tint: Color
    public var cornerRadius: CGFloat
    public func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .background {
                ZStack {
                    VargaMarbleBoardSurface()
                    shape.fill(tint.opacity(0.04))
                }
            }
            .overlay {
                ZStack {
                    shape.strokeBorder(LinearGradient(colors: [Color.white.opacity(0.55), Color.clear], startPoint: .top, endPoint: .bottom), lineWidth: 1.2)
                    shape.strokeBorder(tint.opacity(0.40), lineWidth: 1.2)
                }
            }
            .clipShape(shape)
            .background(
                shape.fill(tint.opacity(0.22))
                    .overlay(shape.strokeBorder(tint.opacity(0.38), lineWidth: 1))
                    .offset(y: 4)
            )
            .padding(.bottom, 4)
            .shadow(color: Color.black.opacity(0.16), radius: 10, x: 0, y: 5)
    }
}

public struct Varga3DTileModifier: ViewModifier {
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
    func varga3DBoard(tint: Color = VargaDesignTokens.accentBrandLight, cornerRadius: CGFloat = 14) -> some View {
        modifier(Varga3DBoardModifier(tint: tint, cornerRadius: cornerRadius))
    }
    func varga3DTile(cornerRadius: CGFloat = 6, borderColor: Color = Color.primary.opacity(0.28), borderWidth: CGFloat = 1, depth: CGFloat = 1.5) -> some View {
        modifier(Varga3DTileModifier(cornerRadius: cornerRadius, borderColor: borderColor, borderWidth: borderWidth, depth: depth))
    }
}

public struct VargaStripedCardChrome: ViewModifier {
    public let index: Int
    public init(index: Int) { self.index = index }
    private var stripeColor: Color {
        index.isMultiple(of: 2) ? Color.white : Color(white: 0.56)
    }
    public func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        content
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
            }
            .overlay(alignment: .bottom) {
                Rectangle().fill(stripeColor.opacity(0.22)).frame(height: 1.5)
            }
            .overlay {
                shape.strokeBorder(LinearGradient(colors: [Color.white.opacity(0.55), stripeColor.opacity(0.25)], startPoint: .top, endPoint: .bottom), lineWidth: 1)
            }
            .clipShape(shape)
            .shadow(color: Color.black.opacity(0.07), radius: 3, x: 0, y: 2)
    }
}

public struct VargaTabBanner: View {
    public let title: String
    public let subtitle: String
    public init(title: String, subtitle: String) { self.title = title; self.subtitle = subtitle }
    public var body: some View {
        ZStack(alignment: .leading) {
            Image("VargaHeroBanner")
                .resizable()
                .scaledToFill()
                .frame(height: 54)
                .clipped()
                .overlay(
                    LinearGradient(
                        colors: [VargaDesignTokens.surfacePrimaryDark.opacity(0.86), VargaDesignTokens.surfacePrimaryDark.opacity(0.45)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.headline.bold()).foregroundStyle(.white)
                Text(subtitle).font(.caption2).foregroundStyle(.white.opacity(0.80))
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

    public init(puzzleName: String, startDate: Date, isPaused: Bool = false, frozenSeconds: Int? = nil) {
        self.puzzleName = puzzleName
        self.startDate = startDate
        self.isPaused = isPaused
        self.staticSeconds = frozenSeconds
    }

    public var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(puzzleName).font(.subheadline.weight(.semibold))
                Text("Historical Heritage Mode").font(.caption2).foregroundStyle(.secondary)
            }
            Spacer()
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
        .background(VargaDesignTokens.surfacePrimaryLight.opacity(0.15))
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
                .foregroundStyle(mistakes >= maxMistakes ? .red : (mistakes > 0 ? VargaDesignTokens.accentGold : .secondary))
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
        .background((mistakes >= maxMistakes ? Color.red : VargaDesignTokens.accentBrandLight).opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .padding(.horizontal)
    }
}
