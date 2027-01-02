import SwiftUI
import MazeGamesKit
#if canImport(UIKit)
import UIKit
#endif

public enum MazeDesignTokens {
    public static let minTapTarget: CGFloat = 48
    public static let cardCornerRadius: CGFloat = 14
    public static let surfacePrimaryLight = Color(red: 0.969, green: 0.961, blue: 0.941) // #F7F5F0
    public static let surfacePrimaryDark = Color(red: 0.043, green: 0.055, blue: 0.078)  // #0B0E14
    public static let accentBrandLight = Color(red: 0.059, green: 0.298, blue: 0.506)    // #0F4C81
    public static let accentBrandDark = Color(red: 0.220, green: 0.741, blue: 0.973)     // #38BDF8
    public static let accentGold = Color(red: 0.851, green: 0.467, blue: 0.024)          // #D97706
    public static let accentGoldBright = Color(red: 0.984, green: 0.749, blue: 0.141)    // #FBBF24
    public static let accentEmerald = Color(red: 0.118, green: 0.549, blue: 0.353)       // #1E8C5A
    public static let accentHazard = Color(red: 0.878, green: 0.235, blue: 0.192)        // #E03C31
}

public enum MazeBoardTheme: String, CaseIterable, Identifiable {
    case obsidianSlate = "Obsidian Slate"
    case warmParchment = "Warm Parchment"
    case cyberGrid = "Cyber Grid"
    case frostedIce = "Frosted Ice"
    case marble = "Marble"
    case sandalwood = "Sandalwood"
    case jade = "Jade"
    case editorialIvory = "Editorial Ivory"
    case midnightInk = "Midnight Ink"
    case espressoLinen = "Espresso Linen"
    case sageLibrary = "Sage Library"
    case beechwood = "Warm Beechwood"
    case slateMarble = "Slate Marble"
    case midnightFelt = "Midnight Felt"

    public var id: String { rawValue }

    public func boardSurface(isDark: Bool) -> Color {
        switch self {
        case .obsidianSlate:
            return isDark ? Color(red: 0.10, green: 0.12, blue: 0.16) : Color(red: 0.89, green: 0.87, blue: 0.83)
        case .warmParchment:
            return isDark ? Color(red: 0.16, green: 0.13, blue: 0.10) : Color(red: 0.95, green: 0.91, blue: 0.82)
        case .cyberGrid:
            return isDark ? Color(red: 0.05, green: 0.09, blue: 0.13) : Color(red: 0.85, green: 0.91, blue: 0.95)
        case .frostedIce:
            return isDark ? Color(red: 0.09, green: 0.15, blue: 0.21) : Color(red: 0.87, green: 0.94, blue: 0.98)
        case .marble, .editorialIvory:
            return isDark ? Color(red: 0.12, green: 0.13, blue: 0.16) : Color(red: 0.95, green: 0.94, blue: 0.90)
        case .sandalwood, .beechwood, .espressoLinen:
            return isDark ? Color(red: 0.17, green: 0.13, blue: 0.10) : Color(red: 0.93, green: 0.86, blue: 0.77)
        case .jade, .sageLibrary, .midnightFelt:
            return isDark ? Color(red: 0.08, green: 0.15, blue: 0.13) : Color(red: 0.86, green: 0.92, blue: 0.88)
        case .midnightInk, .slateMarble:
            return isDark ? Color(red: 0.09, green: 0.11, blue: 0.16) : Color(red: 0.87, green: 0.90, blue: 0.94)
        }
    }

    public func wallColor(isDark: Bool) -> Color {
        switch self {
        case .obsidianSlate, .midnightInk, .slateMarble, .marble, .editorialIvory:
            return isDark ? Color(red: 0.28, green: 0.33, blue: 0.42) : Color(red: 0.22, green: 0.24, blue: 0.29)
        case .warmParchment, .sandalwood, .beechwood, .espressoLinen:
            return isDark ? Color(red: 0.42, green: 0.34, blue: 0.24) : Color(red: 0.36, green: 0.26, blue: 0.16)
        case .cyberGrid:
            return isDark ? Color(red: 0.15, green: 0.32, blue: 0.44) : Color(red: 0.12, green: 0.26, blue: 0.38)
        case .frostedIce:
            return isDark ? Color(red: 0.26, green: 0.44, blue: 0.58) : Color(red: 0.22, green: 0.40, blue: 0.56)
        case .jade, .sageLibrary, .midnightFelt:
            return isDark ? Color(red: 0.19, green: 0.36, blue: 0.30) : Color(red: 0.16, green: 0.32, blue: 0.26)
        }
    }

    public func gridLineColor(isDark: Bool) -> Color {
        isDark ? Color.white.opacity(0.14) : Color.black.opacity(0.14)
    }

    public var textureAssetName: String {
        switch self {
        case .obsidianSlate: "BoardTex_ObsidianSlate"
        case .warmParchment: "BoardTex_WarmParchment"
        case .cyberGrid: "BoardTex_CyberGrid"
        case .frostedIce: "BoardTex_FrostedIce"
        case .marble: "BoardTex_Marble"
        case .sandalwood: "BoardTex_Sandalwood"
        case .jade: "BoardTex_Jade"
        case .editorialIvory: "BoardTex_EditorialIvory"
        case .midnightInk: "BoardTex_MidnightInk"
        case .espressoLinen: "BoardTex_EspressoLinen"
        case .sageLibrary: "BoardTex_SageLibrary"
        case .beechwood: "BoardTex_Beechwood"
        case .slateMarble: "BoardTex_SlateMarble"
        case .midnightFelt: "BoardTex_MidnightFelt"
        }
    }

    public var wallAssetName: String {
        switch self {
        case .cyberGrid: "MazeWall_Cyber"
        default: "MazeWall_Stone"
        }
    }
}

/// Renders adaptive Comfy Cloud 3D tabletop floor texture behind open maze cells.
public struct MazeBoardBackdropView: View {
    public let theme: MazeBoardTheme
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast

    public init(theme: MazeBoardTheme) {
        self.theme = theme
    }

    public var body: some View {
        let isDark = colorScheme == .dark
        let highContrast = accessibilityContrast == .increased
        ZStack {
            #if canImport(UIKit)
            if UIImage(named: theme.textureAssetName) != nil {
                Color.clear
                    .overlay {
                        Image(theme.textureAssetName)
                            .resizable()
                            .scaledToFill()
                            .opacity(highContrast ? 0.18 : (isDark ? 0.85 : 0.72))
                            .allowsHitTesting(false)
                    }
                    .clipped()
                    .allowsHitTesting(false)
                Rectangle()
                    .fill(theme.boardSurface(isDark: isDark).opacity(highContrast ? 0.82 : (isDark ? 0.32 : 0.45)))
            } else {
                theme.boardSurface(isDark: isDark)
            }
            #else
            theme.boardSurface(isDark: isDark)
            #endif
        }
    }
}

/// Renders a raised 3D carved wall block using Comfy Cloud wall textures with crisp bevel highlights.
public struct MazeWallBlockView: View {
    public let theme: MazeBoardTheme
    public let isGoldShift: Bool
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast

    public init(theme: MazeBoardTheme, isGoldShift: Bool = false) {
        self.theme = theme
        self.isGoldShift = isGoldShift
    }

    public var body: some View {
        let asset = isGoldShift ? "MazeWall_GoldShift" : theme.wallAssetName
        let isDark = colorScheme == .dark
        let highContrast = accessibilityContrast == .increased
        ZStack {
            #if canImport(UIKit)
            if UIImage(named: asset) != nil {
                Color.clear
                    .overlay {
                        Image(asset)
                            .resizable()
                            .scaledToFill()
                            .allowsHitTesting(false)
                    }
                    .clipped()
                    .allowsHitTesting(false)
            } else {
                Rectangle().fill(isGoldShift ? MazeDesignTokens.accentGold.opacity(0.72) : theme.wallColor(isDark: isDark))
            }
            #else
            Rectangle().fill(isGoldShift ? MazeDesignTokens.accentGold.opacity(0.72) : theme.wallColor(isDark: isDark))
            #endif
        }
        .clipped()
        .overlay(
            Rectangle()
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(isGoldShift ? 0.55 : 0.25), Color.black.opacity(0.45)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: highContrast ? 2 : 1
                )
                .allowsHitTesting(false)
        )
        .shadow(color: Color.black.opacity(0.32), radius: 1.5, x: 0, y: 1.5)
    }
}

public struct Maze3DBoardFrameModifier: ViewModifier {
    public let theme: MazeBoardTheme
    public let cornerRadius: CGFloat
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast

    public init(theme: MazeBoardTheme, cornerRadius: CGFloat = 16) {
        self.theme = theme
        self.cornerRadius = cornerRadius
    }

    public func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let isDark = colorScheme == .dark
        let highContrast = accessibilityContrast == .increased
        content
            .background { MazeBoardBackdropView(theme: theme) }
            .clipShape(shape)
            .overlay(
                shape.strokeBorder(
                    LinearGradient(
                        colors: [MazeDesignTokens.accentGoldBright.opacity(0.65), MazeDesignTokens.accentGold.opacity(0.30)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: highContrast ? 3.2 : 2.2
                )
                .allowsHitTesting(false)
            )
            .padding(5)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius + 4, style: .continuous)
                    .fill(isDark ? Color(red: 0.08, green: 0.09, blue: 0.12) : Color(red: 0.78, green: 0.74, blue: 0.68))
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius + 4, style: .continuous)
                            .strokeBorder(Color.white.opacity(isDark ? 0.14 : 0.55), lineWidth: 1)
                            .allowsHitTesting(false)
                    )
            )
            .shadow(color: Color.black.opacity(isDark ? 0.45 : 0.22), radius: 10, x: 0, y: 6)
    }
}

public extension View {
    func maze3DBoard(theme: MazeBoardTheme, cornerRadius: CGFloat = 16) -> some View {
        modifier(Maze3DBoardFrameModifier(theme: theme, cornerRadius: cornerRadius))
    }
}

public struct MazePrimaryButtonStyle: ButtonStyle {
    public var tint: Color
    public init(tint: Color = MazeDesignTokens.accentBrandLight) { self.tint = tint }
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.footnote.weight(.bold))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(minWidth: MazeDesignTokens.minTapTarget, minHeight: MazeDesignTokens.minTapTarget)
            .background(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(tint.opacity(configuration.isPressed ? 0.78 : 0.95))
            )
            .foregroundStyle(.white)
            .contentShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

public struct MazeSecondaryButtonStyle: ButtonStyle {
    public var tint: Color
    public init(tint: Color = MazeDesignTokens.accentBrandLight) { self.tint = tint }
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.footnote.weight(.semibold))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(minWidth: MazeDesignTokens.minTapTarget, minHeight: MazeDesignTokens.minTapTarget)
            .background(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(tint.opacity(configuration.isPressed ? 0.24 : 0.14))
                    .overlay(
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .strokeBorder(tint.opacity(0.55), lineWidth: 1.2)
                            .allowsHitTesting(false)
                    )
            )
            .foregroundStyle(.primary)
            .contentShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// Proportional sprite renderer enforcing transparent Comfy Cloud token hierarchy & zero-confusion color coding.
public enum MazeTokenRole {
    case actorGold       // Player / Explorer (0.86 * cell)
    case portalExit      // Exit Goal Beacon (0.86 * cell)
    case hunterSapphire  // Primary Guard / Stalker / AI-1 (0.78 * cell)
    case rivalEmerald    // Multi-rival AI-2 / Swarm (0.78 * cell)
    case rivalRuby       // Multi-rival AI-3 (0.78 * cell)
    case iceBlock        // Pushable Ice Block (0.78 * cell)
    case towerTurret     // TD Defense Tower (0.78 * cell)
    case relicGold       // Collectible / Ember / Chest / Data Vault (0.48 * cell)
    case trapHazard      // Spike Trap / Firewall / Pitfall (0.48 * cell)

    public var assetName: String {
        switch self {
        case .actorGold: "Maze_ActorGold"
        case .portalExit: "Maze_PortalExit"
        case .hunterSapphire: "Maze_HunterSapphire"
        case .rivalEmerald: "Maze_RivalEmerald"
        case .rivalRuby: "Maze_RivalRuby"
        case .iceBlock: "Maze_IceBlock"
        case .towerTurret: "Maze_TowerTurret"
        case .relicGold: "Maze_RelicGold"
        case .trapHazard: "Maze_TrapHazard"
        }
    }

    public var proportionToCell: CGFloat {
        switch self {
        case .actorGold, .portalExit: 0.86
        case .hunterSapphire, .rivalEmerald, .rivalRuby, .iceBlock, .towerTurret: 0.78
        case .relicGold, .trapHazard: 0.48
        }
    }

    public var fallbackColor: Color {
        switch self {
        case .actorGold, .relicGold: MazeDesignTokens.accentGoldBright
        case .portalExit, .rivalEmerald: MazeDesignTokens.accentEmerald
        case .hunterSapphire, .iceBlock: MazeDesignTokens.accentBrandDark
        case .rivalRuby, .trapHazard: MazeDesignTokens.accentHazard
        case .towerTurret: MazeDesignTokens.accentGold
        }
    }

    public var fallbackSymbol: String {
        switch self {
        case .actorGold: "star.fill"
        case .portalExit: "door.left.hand.open"
        case .hunterSapphire: "eye.fill"
        case .rivalEmerald: "shield.fill"
        case .rivalRuby: "flame.fill"
        case .iceBlock: "cube.fill"
        case .towerTurret: "bolt.shield.fill"
        case .relicGold: "diamond.fill"
        case .trapHazard: "exclamationmark.triangle.fill"
        }
    }
}

public struct MazeTokenView: View {
    public let role: MazeTokenRole
    public let cellSize: CGFloat

    public init(role: MazeTokenRole, cellSize: CGFloat) {
        self.role = role
        self.cellSize = cellSize
    }

    public var body: some View {
        let dim = max(12, cellSize * role.proportionToCell)
        Group {
            #if canImport(UIKit)
            if UIImage(named: role.assetName) != nil {
                Image(role.assetName)
                    .resizable()
                    .scaledToFit()
            } else {
                fallbackBadge(dim: dim)
            }
            #else
            fallbackBadge(dim: dim)
            #endif
        }
        .frame(width: dim, height: dim)
        .accessibilityHidden(true)
    }

    private func fallbackBadge(dim: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(role.fallbackColor)
            Image(systemName: role.fallbackSymbol)
                .font(.system(size: max(8, dim * 0.46), weight: .bold))
                .foregroundStyle(.white)
        }
    }
}

public struct MazeResponsiveBoardModifier: ViewModifier {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    public var maxWidth: CGFloat

    public init(maxWidth: CGFloat = 680) {
        self.maxWidth = maxWidth
    }

    public func body(content: Content) -> some View {
        let cap: CGFloat = if verticalSizeClass == .compact {
            min(maxWidth, 440)
        } else if horizontalSizeClass == .regular {
            min(maxWidth, 680)
        } else {
            min(maxWidth, 520)
        }
        content
            .aspectRatio(1, contentMode: .fit)
            .frame(maxWidth: cap)
            .frame(maxWidth: .infinity)
    }
}

public extension View {
    func mazeResponsiveBoard(maxWidth: CGFloat = 680) -> some View {
        modifier(MazeResponsiveBoardModifier(maxWidth: maxWidth))
    }
}

public struct MazeGameplayHUD: View {
    public let title: String
    public let stage: Int
    public let maxStages: Int
    public let moves: Int
    public let status: String
    public let onPrevStage: () -> Void
    public let onNextStage: () -> Void
    public let onNew: () -> Void
    public let onUndo: (() -> Void)?
    public let onHint: () -> Void
    public let onShowRules: () -> Void

    public init(
        title: String,
        stage: Int,
        maxStages: Int,
        moves: Int,
        status: String,
        onPrevStage: @escaping () -> Void,
        onNextStage: @escaping () -> Void,
        onNew: @escaping () -> Void,
        onUndo: (() -> Void)? = nil,
        onHint: @escaping () -> Void,
        onShowRules: @escaping () -> Void
    ) {
        self.title = title
        self.stage = stage
        self.maxStages = maxStages
        self.moves = moves
        self.status = status
        self.onPrevStage = onPrevStage
        self.onNextStage = onNextStage
        self.onNew = onNew
        self.onUndo = onUndo
        self.onHint = onHint
        self.onShowRules = onShowRules
    }

    public var body: some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline.bold())
                    Text("Stage \(stage)/\(maxStages) • Moves \(moves)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                Spacer()
                HStack(spacing: 6) {
                    Button { onPrevStage() } label: {
                        Image(systemName: "chevron.left")
                    }
                    .buttonStyle(MazeSecondaryButtonStyle())
                    .accessibilityLabel("Previous stage")
                    .disabled(stage <= 1)

                    Button { onNextStage() } label: {
                        Image(systemName: "chevron.right")
                    }
                    .buttonStyle(MazeSecondaryButtonStyle())
                    .accessibilityLabel("Next stage")
                    .disabled(stage >= maxStages)

                    Button { onShowRules() } label: {
                        Image(systemName: "book.closed")
                    }
                    .buttonStyle(MazeSecondaryButtonStyle(tint: MazeDesignTokens.accentGold))
                    .accessibilityLabel("Rules and instructions")
                }
            }

            Text(status)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(RoundedRectangle(cornerRadius: 8).fill(Color.secondary.opacity(0.12)))
                .accessibilityLabel("Game status")
                .accessibilityValue(status)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    Button("New / Reset", action: onNew)
                        .buttonStyle(MazeSecondaryButtonStyle())
                    if let onUndo {
                        Button("Undo", action: onUndo)
                            .buttonStyle(MazeSecondaryButtonStyle(tint: MazeDesignTokens.accentGold))
                    }
                    Button("Hint", action: onHint)
                        .buttonStyle(MazeSecondaryButtonStyle(tint: MazeDesignTokens.accentEmerald))
                }
            }
        }
        .padding(.horizontal)
    }
}

public struct MazeRulesCoachSheet: View {
    public let entry: MazeGameEntry
    @Environment(\.dismiss) private var dismiss

    public init(entry: MazeGameEntry) {
        self.entry = entry
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(entry.tagline)
                        .font(.subheadline.bold())
                        .foregroundStyle(MazeDesignTokens.accentGold)
                    Text(entry.summary)
                        .font(.body)

                    sectionCard(title: "Pieces & Entities", text: entry.pieces.joined(separator: " • "), icon: "puzzlepiece.extension.fill")
                    sectionCard(title: "Maze Board & Setup", text: entry.boardSetup, icon: "square.grid.3x3.fill")
                    sectionCard(title: "Touch & Screen Control", text: entry.touchMechanism, icon: "hand.tap.fill")
                    sectionCard(title: "Boundary & Fair-Play Rule", text: entry.boundaryRule, icon: "shield.checkered")

                    VStack(alignment: .leading, spacing: 6) {
                        Label("How to Play (Step-by-Step)", systemImage: "list.number")
                            .font(.headline)
                        ForEach(Array(entry.howToPlay.enumerated()), id: \.offset) { i, line in
                            Text("\(i + 1). \(line)")
                                .font(.subheadline)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.secondary.opacity(0.1)))

                    VStack(alignment: .leading, spacing: 6) {
                        Label("Win & Loss Rules", systemImage: "trophy.fill")
                            .font(.headline)
                        ForEach(entry.winAndLossRules, id: \.self) { rule in
                            Text("• \(rule)")
                                .font(.subheadline)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.secondary.opacity(0.1)))

                    VStack(alignment: .leading, spacing: 6) {
                        Label("Coach & Winning Strategies", systemImage: "lightbulb.fill")
                            .font(.headline)
                        ForEach(entry.strategies, id: \.self) { tip in
                            Text("• \(tip)")
                                .font(.subheadline)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 12).fill(MazeDesignTokens.accentGold.opacity(0.1)))
                }
                .padding()
            }
            .navigationTitle("\(entry.name) Guide")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func sectionCard(title: String, text: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(title, systemImage: icon)
                .font(.subheadline.bold())
            Text(text)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.secondary.opacity(0.1)))
    }
}
