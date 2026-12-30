import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

private struct PasaCowrieAvailableBoardWidthKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

extension EnvironmentValues {
    var pasaCowrieAvailableBoardWidth: CGFloat {
        get { self[PasaCowrieAvailableBoardWidthKey.self] }
        set { self[PasaCowrieAvailableBoardWidthKey.self] = newValue }
    }
}

public enum PasaCowriePieceSizing {
    public static func nodeTokenDiameter(boardSide: CGFloat) -> CGFloat {
        guard boardSide.isFinite else { return 26 }
        return min(74, max(26, boardSide * 0.115))
    }
}

public struct PasaCowrieGameplayHeader: View {
    public let title: String
    public let startDate: Date
    public let isPaused: Bool
    public let frozenSeconds: Int?
    public let mistakes: Int?
    public let maxMistakes: Int

    public init(
        title: String,
        startDate: Date,
        isPaused: Bool = false,
        frozenSeconds: Int? = nil,
        mistakes: Int? = nil,
        maxMistakes: Int = 5
    ) {
        self.title = title
        self.startDate = startDate
        self.isPaused = isPaused
        self.frozenSeconds = frozenSeconds
        self.mistakes = mistakes
        self.maxMistakes = maxMistakes
    }

    public var body: some View {
        LiveSolveTimerCard(
            puzzleName: title,
            startDate: startDate,
            isPaused: isPaused,
            frozenSeconds: frozenSeconds,
            mistakes: mistakes,
            maxMistakes: maxMistakes
        )
        .varga3DBoard(cornerRadius: 14)
        .padding(.horizontal, 10)
        .vargaBoardWidth(maxWidth: 840)
    }
}

public struct PasaCowrieGameplayStatPanel<Content: View>: View {
    public let title: String?
    private let content: Content

    public init(title: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title {
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .varga3DBoard(cornerRadius: 14)
        .padding(.horizontal, 10)
        .vargaBoardWidth(maxWidth: 840)
    }
}

public struct PasaCowrieThrowResultView: View {
    public let faces: [Bool]
    public let result: String
    public let cowrieSize: CGSize
    public let stacked: Bool

    public init(
        faces: [Bool],
        result: String,
        cowrieSize: CGSize = CGSize(width: 22, height: 26),
        stacked: Bool = false
    ) {
        self.faces = faces
        self.result = result
        self.cowrieSize = cowrieSize
        self.stacked = stacked
    }

    private var mouthUpCount: Int { faces.filter { $0 }.count }

    public var body: some View {
        if stacked {
            VStack(alignment: .trailing, spacing: 3) {
                HStack(spacing: 4) {
                    Text("Throw")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.secondary)
                    Text(result)
                        .font(.caption.monospacedDigit().weight(.bold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(Color.secondary.opacity(0.12), in: Capsule())

                HStack(spacing: 2) {
                    ForEach(Array(faces.enumerated()), id: \.offset) { _, mouthUp in
                        Image("InGame_Cowrie")
                            .resizable()
                            .scaledToFit()
                            .frame(width: cowrieSize.width, height: cowrieSize.height)
                            .rotationEffect(.degrees(mouthUp ? 0 : 180))
                            .shadow(color: .black.opacity(0.18), radius: 1.5, x: 0, y: 1)
                            .accessibilityHidden(true)
                    }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Cowrie throw")
            .accessibilityValue("\(mouthUpCount) mouth up, \(faces.count - mouthUpCount) mouth down. Result \(result).")
        } else {
            HStack(spacing: 5) {
                Text("Throw")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)

                HStack(spacing: 2) {
                    ForEach(Array(faces.enumerated()), id: \.offset) { _, mouthUp in
                        Image("InGame_Cowrie")
                            .resizable()
                            .scaledToFit()
                            .frame(width: cowrieSize.width, height: cowrieSize.height)
                            .rotationEffect(.degrees(mouthUp ? 0 : 180))
                            .shadow(color: .black.opacity(0.12), radius: 1, x: 0, y: 0.5)
                            .accessibilityHidden(true)
                    }
                }

                Text(result)
                    .font(.caption2.monospacedDigit().weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Cowrie throw")
            .accessibilityValue("\(mouthUpCount) mouth up, \(faces.count - mouthUpCount) mouth down. Result \(result).")
        }
    }
}

public struct PasaCowrieGameplayActionRow<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                content
            }
            .environment(\.pasaCowrieButtonFillsWidth, true)
            .frame(maxWidth: 520)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    content
                }
                .fixedSize(horizontal: true, vertical: false)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 10)
        .contentShape(Rectangle())
        .zIndex(10)
        .vargaBoardWidth(maxWidth: 840)
    }
}

public struct PasaCowrieTopDownPeg: View {
    public let label: String
    public let tint: Color
    public let size: CGFloat
    public let assetName: String?

    public init(label: String, tint: Color, size: CGFloat, assetName: String? = nil) {
        self.label = label
        self.tint = tint
        self.size = size
        self.assetName = assetName
    }

    private var resolvedAssetName: String {
        if let assetName { return assetName }
        let isGold = (tint == PasaCowrieDesignTokens.accentGold)
        let side = isGold ? "Gold" : "Sapphire"
        switch label {
        case "K": return "InGame_Chaturanga_Raja_\(side)"
        case "M": return "InGame_Chaturanga_Mantri_\(side)"
        case "E": return "InGame_Chaturanga_Gaja_\(side)"
        case "H": return "InGame_Chaturanga_Ashva_\(side)"
        case "R": return "InGame_Chaturanga_Ratha_\(side)"
        case "P": return "InGame_Chaturanga_Padati_\(side)"
        case "G": return "InGame_Goat"
        case "T": return "InGame_Tiger"
        case "C": return "InGame_Crow"
        case "V": return "InGame_Vulture"
        case "S": return "InGame_CarromStriker"
        case "Y": return isGold ? "InGame_Raja" : "InGame_WarriorSapphire"
        case "A": return "InGame_WarriorSapphire"
        case "W": return isGold ? "InGame_WarriorGold" : "InGame_WarriorSapphire"
        case "2": return "InGame_WarriorSapphire"
        case "3": return "InGame_WarriorEmerald"
        case "4": return "InGame_WarriorRuby"
        default: return isGold ? "InGame_WarriorGold" : "InGame_WarriorSapphire"
        }
    }

    public var body: some View {
        let diameter = max(12, size)
        Group {
            #if canImport(UIKit)
            if UIImage(named: resolvedAssetName) != nil {
                Image(resolvedAssetName)
                    .resizable()
                    .scaledToFit()
            } else {
                fallbackCircle(diameter: diameter)
            }
            #else
            fallbackCircle(diameter: diameter)
            #endif
        }
        .frame(width: diameter, height: diameter)
        .accessibilityHidden(true)
    }

    private func fallbackCircle(diameter: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(tint)
            Circle()
                .strokeBorder(Color.white.opacity(0.88), lineWidth: max(1, diameter * 0.055))
                .padding(diameter * 0.12)
            Text(label)
                .font(.system(size: max(8, diameter * 0.38), weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.55)
        }
    }
}

public struct PasaCowrieResponsiveBoardModifier: ViewModifier {
    @Environment(\.pasaCowrieAvailableBoardWidth) private var availableBoardWidth
    public let maxWidth: CGFloat
    public let aspectRatio: CGFloat
    public let minimumWidth: CGFloat

    public init(maxWidth: CGFloat = 640, aspectRatio: CGFloat = 1, minimumWidth: CGFloat = 0) {
        self.maxWidth = maxWidth
        self.aspectRatio = aspectRatio.isFinite && aspectRatio > 0 ? aspectRatio : 1
        self.minimumWidth = min(maxWidth, max(0, minimumWidth))
    }

    public func body(content: Content) -> some View {
#if canImport(UIKit)
        let fallbackWidth = UIDevice.current.userInterfaceIdiom == .pad ? min(maxWidth, 600) : (minimumWidth > 0 ? minimumWidth : 360)
#else
        let fallbackWidth = minimumWidth > 0 ? minimumWidth : 360
#endif
        let boardWidth = availableBoardWidth > 0 ? min(maxWidth, availableBoardWidth) : min(maxWidth, fallbackWidth)
        content
            .aspectRatio(aspectRatio, contentMode: .fit)
            .frame(width: boardWidth)
            .environment(\.pasaCowrieAvailableBoardWidth, boardWidth)
            .frame(maxWidth: .infinity)
    }
}

public extension View {
    func vargaResponsiveBoard(maxWidth: CGFloat = 640, aspectRatio: CGFloat = 1, minimumWidth: CGFloat = 0) -> some View {
        modifier(PasaCowrieResponsiveBoardModifier(maxWidth: maxWidth, aspectRatio: aspectRatio, minimumWidth: minimumWidth))
    }

    func vargaBoardWidth(maxWidth: CGFloat = 640) -> some View {
        frame(maxWidth: maxWidth)
            .frame(maxWidth: .infinity)
    }
}

public enum PasaCowrieGameplayStatusKind {
    case message
    case victory
    case defeat

    fileprivate var tint: Color {
        switch self {
        case .message: PasaCowrieDesignTokens.accentBrandLight
        case .victory: .green
        case .defeat: .red
        }
    }

    fileprivate var symbolName: String {
        switch self {
        case .message: "info.circle.fill"
        case .victory: "checkmark.seal.fill"
        case .defeat: "xmark.octagon.fill"
        }
    }
}

public struct PasaCowrieGameplayStatusPanel: View {
    public let message: String
    public let kind: PasaCowrieGameplayStatusKind

    public init(message: String, kind: PasaCowrieGameplayStatusKind = .message) {
        self.message = message
        self.kind = kind
    }

    public var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: kind.symbolName)
                .foregroundStyle(kind.tint)
                .accessibilityHidden(true)
            Text(message)
                .font(.footnote.weight(.medium))
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .varga3DBoard(tint: kind.tint, cornerRadius: 14)
        .padding(.horizontal, 10)
        .vargaBoardWidth(maxWidth: 840)
        .accessibilityElement(children: .combine)
    }
}

public struct PasaCowrieGameplayControlStatusLayout<Actions: View>: View {
    public let message: String
    public let kind: PasaCowrieGameplayStatusKind
    private let actions: Actions

    public init(
        message: String,
        kind: PasaCowrieGameplayStatusKind = .message,
        @ViewBuilder actions: () -> Actions
    ) {
        self.message = message
        self.kind = kind
        self.actions = actions()
    }

    public var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: 8) {
                PasaCowrieGameplayStatusPanel(message: message, kind: kind)
                    .frame(minWidth: 250, maxWidth: .infinity, alignment: .leading)
                PasaCowrieGameplayActionRow {
                    actions
                }
                .frame(minWidth: 250, maxWidth: .infinity)
            }
            .frame(maxWidth: 840)

            VStack(spacing: 8) {
                PasaCowrieGameplayActionRow {
                    actions
                }
                PasaCowrieGameplayStatusPanel(message: message, kind: kind)
            }
            .frame(maxWidth: 840)
        }
        .frame(maxWidth: .infinity)
    }
}
