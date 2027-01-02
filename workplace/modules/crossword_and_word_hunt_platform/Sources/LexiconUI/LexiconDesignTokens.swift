import SwiftUI
import LexiconKit
#if canImport(UIKit)
import UIKit
#endif

public enum LexiconDesignTokens {
    /// Exceeds WCAG 2.2 Target Size & Apple HIG (>= 48 pt for senior comfort).
    public static let minTapTarget: CGFloat = 48
    public static let cardCornerRadius: CGFloat = 14
    public static let surfacePrimaryLight = Color(red: 0.976, green: 0.969, blue: 0.949)
    public static let surfacePrimaryDark = Color(red: 0.055, green: 0.067, blue: 0.090)
    public static let accentBrandLight = Color(red: 0.078, green: 0.282, blue: 0.510)
    public static let accentBrandDark = Color(red: 0.220, green: 0.741, blue: 0.973)
    public static let accentGold = Color(red: 0.722, green: 0.392, blue: 0.020)
    public static let accentGoldBright = Color(red: 0.957, green: 0.690, blue: 0.118)
    public static let accentEmerald = Color(red: 0.090, green: 0.490, blue: 0.298)
    public static let accentHazard = Color(red: 0.780, green: 0.145, blue: 0.145)
}

public enum LexiconTestTierMode: String, CaseIterable, Identifiable, Sendable {
    case live = "StoreKit"
    case forceFree = "Free (Test)"
    case forcePro = "Pro (Test)"

    public var id: String { rawValue }
    public static let storageKey = "lexicon_test_tier_override"
}

public enum LexiconBoardTheme: String, CaseIterable, Identifiable {
    case editorialIvory = "Editorial Ivory"
    case midnightInk = "Midnight Ink"
    case espressoLinen = "Espresso Linen"
    case sageLibrary = "Sage Library"
    case kyotoCeladon = "Kyoto Celadon"
    case saharaTerracotta = "Sahara Terracotta"
    case andeanIndigo = "Andean Indigo"
    case nordicFjord = "Nordic Fjord"
    case marble = "Marble"
    case sandalwood = "Sandalwood"
    case jade = "Jade"
    case obsidianSlate = "Obsidian Slate"
    case warmParchment = "Warm Parchment"
    case cyberGrid = "Cyber Grid"
    case frostedIce = "Frosted Ice"
    case beechwood = "Warm Beechwood"
    case slateMarble = "Slate Marble"
    case midnightFelt = "Midnight Felt"

    public var id: String { rawValue }

    public var textureAssetName: String {
        switch self {
        case .editorialIvory: "BoardTex_EditorialIvory"
        case .midnightInk: "BoardTex_MidnightInk"
        case .espressoLinen: "BoardTex_EspressoLinen"
        case .sageLibrary: "BoardTex_SageLibrary"
        case .kyotoCeladon: "BoardTex_KyotoCeladon"
        case .saharaTerracotta: "BoardTex_SaharaTerracotta"
        case .andeanIndigo: "BoardTex_AndeanIndigo"
        case .nordicFjord: "BoardTex_NordicFjord"
        case .marble: "BoardTex_Marble"
        case .sandalwood: "BoardTex_Sandalwood"
        case .jade: "BoardTex_Jade"
        case .obsidianSlate: "BoardTex_ObsidianSlate"
        case .warmParchment: "BoardTex_WarmParchment"
        case .cyberGrid: "BoardTex_CyberGrid"
        case .frostedIce: "BoardTex_FrostedIce"
        case .beechwood: "BoardTex_Beechwood"
        case .slateMarble: "BoardTex_SlateMarble"
        case .midnightFelt: "BoardTex_MidnightFelt"
        }
    }

    public func boardSurface(isDark: Bool) -> Color {
        switch self {
        case .editorialIvory: return isDark ? Color(red: 0.13, green: 0.14, blue: 0.16) : Color(red: 0.97, green: 0.95, blue: 0.90)
        case .midnightInk: return isDark ? Color(red: 0.09, green: 0.11, blue: 0.15) : Color(red: 0.88, green: 0.90, blue: 0.93)
        case .espressoLinen: return isDark ? Color(red: 0.17, green: 0.14, blue: 0.11) : Color(red: 0.94, green: 0.89, blue: 0.81)
        case .sageLibrary: return isDark ? Color(red: 0.11, green: 0.15, blue: 0.13) : Color(red: 0.89, green: 0.93, blue: 0.88)
        case .kyotoCeladon: return isDark ? Color(red: 0.09, green: 0.15, blue: 0.14) : Color(red: 0.86, green: 0.93, blue: 0.89)
        case .saharaTerracotta: return isDark ? Color(red: 0.18, green: 0.12, blue: 0.10) : Color(red: 0.95, green: 0.87, blue: 0.80)
        case .andeanIndigo: return isDark ? Color(red: 0.10, green: 0.11, blue: 0.19) : Color(red: 0.88, green: 0.89, blue: 0.96)
        case .nordicFjord: return isDark ? Color(red: 0.09, green: 0.13, blue: 0.17) : Color(red: 0.86, green: 0.91, blue: 0.95)
        case .marble: return isDark ? Color(red: 0.13, green: 0.14, blue: 0.16) : Color(red: 0.96, green: 0.95, blue: 0.92)
        case .sandalwood: return isDark ? Color(red: 0.17, green: 0.13, blue: 0.09) : Color(red: 0.93, green: 0.85, blue: 0.74)
        case .jade: return isDark ? Color(red: 0.08, green: 0.15, blue: 0.13) : Color(red: 0.83, green: 0.91, blue: 0.87)
        case .obsidianSlate: return isDark ? Color(red: 0.10, green: 0.12, blue: 0.16) : Color(red: 0.89, green: 0.87, blue: 0.83)
        case .warmParchment: return isDark ? Color(red: 0.16, green: 0.13, blue: 0.10) : Color(red: 0.95, green: 0.91, blue: 0.82)
        case .cyberGrid: return isDark ? Color(red: 0.05, green: 0.09, blue: 0.13) : Color(red: 0.85, green: 0.91, blue: 0.95)
        case .frostedIce: return isDark ? Color(red: 0.09, green: 0.15, blue: 0.21) : Color(red: 0.87, green: 0.94, blue: 0.98)
        case .beechwood: return isDark ? Color(red: 0.18, green: 0.13, blue: 0.09) : Color(red: 0.93, green: 0.84, blue: 0.70)
        case .slateMarble: return isDark ? Color(red: 0.11, green: 0.13, blue: 0.17) : Color(red: 0.86, green: 0.89, blue: 0.93)
        case .midnightFelt: return isDark ? Color(red: 0.06, green: 0.14, blue: 0.13) : Color(red: 0.82, green: 0.89, blue: 0.87)
        }
    }
}

public struct LexiconBoardBackdrop: View {
    public let theme: LexiconBoardTheme
    @Environment(\.colorScheme) private var colorScheme

    public init(theme: LexiconBoardTheme) { self.theme = theme }

    public var body: some View {
        let isDark = colorScheme == .dark
        Color.clear
            .overlay {
                ZStack {
                    #if canImport(UIKit)
                    if UIImage(named: theme.textureAssetName) != nil {
                        Image(theme.textureAssetName)
                            .resizable()
                            .scaledToFill().allowsHitTesting(false)
                            .opacity(isDark ? 0.15 : 0.42)
                        Rectangle()
                            .fill(theme.boardSurface(isDark: isDark).opacity(isDark ? 0.88 : 0.56))
                    } else {
                        theme.boardSurface(isDark: isDark)
                    }
                    #else
                    theme.boardSurface(isDark: isDark)
                    #endif
                }
                .allowsHitTesting(false)
            }
            .clipped()
    }
}

public struct LexiconPrimaryButtonStyle: ButtonStyle {
    public var tint: Color
    public init(tint: Color = LexiconDesignTokens.accentBrandLight) { self.tint = tint }
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.bold))
            .lineLimit(1)
            .minimumScaleFactor(0.85)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .frame(minHeight: LexiconDesignTokens.minTapTarget)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(tint.opacity(configuration.isPressed ? 0.80 : 0.96)))
            .foregroundStyle(.white)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
    }
}

public struct LexiconSecondaryButtonStyle: ButtonStyle {
    public var tint: Color
    public var fillsWidth: Bool
    public init(tint: Color = LexiconDesignTokens.accentBrandLight, fillsWidth: Bool = false) {
        self.tint = tint
        self.fillsWidth = fillsWidth
    }
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: fillsWidth ? .infinity : nil, minHeight: LexiconDesignTokens.minTapTarget)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(tint.opacity(configuration.isPressed ? 0.22 : 0.12))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(tint.opacity(0.60), lineWidth: 1.4).allowsHitTesting(false))
            )
            .foregroundStyle(.primary)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
    }
}

/// Legacy custom letter keypad retained for source compatibility; game entry should use native text fields.
@available(*, deprecated, message: "Use a SwiftUI TextField to present the native on-screen keyboard.")
public struct LexiconEditorialKeyboard: View {
    public let badgeByLetter: [String: EchoMark]
    public let disabledLetters: Set<String>
    public let onLetter: (String) -> Void
    public let onBackspace: () -> Void
    public let onSubmit: (() -> Void)?
    public let submitLabel: String

    @AppStorage("lexicon_large_print") private var largePrint = false
    private let rows = [
        ["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P"],
        ["A", "S", "D", "F", "G", "H", "J", "K", "L"],
        ["Z", "X", "C", "V", "B", "N", "M"]
    ]

    public init(
        badgeByLetter: [String: EchoMark] = [:],
        disabledLetters: Set<String> = [],
        onLetter: @escaping (String) -> Void,
        onBackspace: @escaping () -> Void,
        onSubmit: (() -> Void)? = nil,
        submitLabel: String = "Enter"
    ) {
        self.badgeByLetter = badgeByLetter
        self.disabledLetters = disabledLetters
        self.onLetter = onLetter
        self.onBackspace = onBackspace
        self.onSubmit = onSubmit
        self.submitLabel = submitLabel
    }

    public var body: some View {
        VStack(spacing: 6) {
            ForEach(rows, id: \.self) { row in
                HStack(spacing: 5) {
                    ForEach(row, id: \.self) { key in
                        let mark = badgeByLetter[key]
                        let isDisabled = disabledLetters.contains(key)
                        let bgColor: Color = {
                            switch mark {
                            case .exactGold: return LexiconDesignTokens.accentGold
                            case .presentBlue: return LexiconDesignTokens.accentBrandLight
                            case .absentChar: return Color.secondary.opacity(0.32)
                            case nil: return Color.secondary.opacity(0.16)
                            }
                        }()
                        Button {
                            onLetter(key)
                        } label: {
                            VStack(spacing: 0) {
                                Text(key)
                                    .font(.system(size: largePrint ? 20 : 17, weight: .bold, design: .rounded))
                                if let mark {
                                    Text(mark.adaSymbol)
                                        .font(.system(size: 9, weight: .black))
                                }
                            }
                            .frame(maxWidth: 46, minHeight: LexiconDesignTokens.minTapTarget)
                            .background(RoundedRectangle(cornerRadius: 8).fill(bgColor))
                            .contentShape(Rectangle())
                            .foregroundStyle(mark == .exactGold || mark == .presentBlue ? Color.white : Color.primary)
                        }
                        .buttonStyle(.plain)
                        .disabled(isDisabled)
                        .opacity(isDisabled ? 0.45 : 1)
                        .accessibilityLabel(mark.map { "\(key), \($0 == .exactGold ? "exact" : ($0 == .presentBlue ? "present" : "absent"))" } ?? key)
                    }
                    if onSubmit == nil, row == rows.last {
                        Button {
                            onBackspace()
                        } label: {
                            Image(systemName: "delete.left.fill")
                                .frame(maxWidth: 60, minHeight: LexiconDesignTokens.minTapTarget)
                                .background(RoundedRectangle(cornerRadius: 8).fill(LexiconDesignTokens.accentHazard.opacity(0.24)))
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Back")
                    }
                }
            }

            if let onSubmit {
                HStack(spacing: 10) {
                    Button {
                        onBackspace()
                    } label: {
                        Label("Back", systemImage: "delete.left.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(LexiconSecondaryButtonStyle(tint: LexiconDesignTokens.accentHazard))

                    Button {
                        onSubmit()
                    } label: {
                        Label(submitLabel, systemImage: "checkmark.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(LexiconPrimaryButtonStyle(tint: LexiconDesignTokens.accentEmerald))
                }
                .padding(.horizontal, 12)
            }
        }
        .padding(.horizontal, 6)
    }
}

/// Senior-accessible HUD bar featuring Beginner/Intermediate/Expert selector, Topic selector, Speak Aloud, & WCAG-friendly actions.
public struct LexiconGameplayHUD: View {
    public let title: String
    public let stage: Int
    public let maxStages: Int
    public let status: String
    public let difficulty: Binding<LexiconDifficultyLevel>?
    public let topic: Binding<LexiconTopicPack>?
    public let onPrevStage: () -> Void
    public let onNextStage: () -> Void
    public let onNew: () -> Void
    public let onUndo: (() -> Void)?
    public let onCheck: (() -> Void)?
    public let onHint: () -> Void
    public let onSpeak: (() -> Void)?
    public let onGuide: () -> Void
    public let contextualContent: AnyView?
    @AppStorage("lexicon_large_print") private var largePrint = false
    @Environment(\.colorScheme) private var colorScheme

    public init(
        title: String,
        stage: Int,
        maxStages: Int,
        status: String,
        difficulty: Binding<LexiconDifficultyLevel>? = nil,
        topic: Binding<LexiconTopicPack>? = nil,
        onPrevStage: @escaping () -> Void,
        onNextStage: @escaping () -> Void,
        onNew: @escaping () -> Void,
        onUndo: (() -> Void)? = nil,
        onCheck: (() -> Void)? = nil,
        onHint: @escaping () -> Void,
        onSpeak: (() -> Void)? = nil,
        onGuide: @escaping () -> Void,
        contextualContent: AnyView? = nil
    ) {
        self.title = title
        self.stage = stage
        self.maxStages = maxStages
        self.status = status
        self.difficulty = difficulty
        self.topic = topic
        self.onPrevStage = onPrevStage
        self.onNextStage = onNextStage
        self.onNew = onNew
        self.onUndo = onUndo
        self.onCheck = onCheck
        self.onHint = onHint
        self.onSpeak = onSpeak
        self.onGuide = onGuide
        self.contextualContent = contextualContent
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(largePrint ? .title3.bold() : .headline.bold())
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                    Text("Level \(stage) of \(maxStages)")
                        .font(.caption.monospacedDigit().weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 4)
                Button(action: onPrevStage) { Image(systemName: "chevron.left") }
                    .buttonStyle(LexiconSecondaryButtonStyle())
                    .disabled(stage <= 1)
                    .accessibilityLabel("Prev")
                Button(action: onNextStage) { Image(systemName: "chevron.right") }
                    .buttonStyle(LexiconSecondaryButtonStyle())
                    .disabled(stage >= maxStages)
                    .accessibilityLabel("Next")
                Button(action: onGuide) { Image(systemName: "book") }
                    .buttonStyle(LexiconSecondaryButtonStyle(tint: LexiconDesignTokens.accentGold))
                    .accessibilityLabel("Guide")
            }

            HStack(spacing: 8) {
            if let difficulty {
                Menu {
                    Picker("Difficulty", selection: difficulty) {
                        ForEach(LexiconDifficultyLevel.allCases) { lvl in
                            Text(lvl.rawValue).tag(lvl)
                        }
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "slider.horizontal.3")
                        Text(difficulty.wrappedValue.rawValue)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.caption2.weight(.bold))
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(LexiconDesignTokens.accentBrandLight)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(LexiconDesignTokens.accentBrandLight.opacity(0.12), in: Capsule())
                    .overlay(Capsule().strokeBorder(LexiconDesignTokens.accentBrandLight.opacity(0.32), lineWidth: 1))
                }
                .accessibilityLabel("Difficulty level, \(difficulty.wrappedValue.rawValue)")
            }

            if let topic {
                Menu {
                    ForEach(LexiconTopicPack.allCases) { pack in
                        Button {
                            topic.wrappedValue = pack
                        } label: {
                            if topic.wrappedValue == pack {
                                Label(pack.rawValue, systemImage: "checkmark")
                            } else {
                                Text(pack.rawValue)
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "globe")
                        Text(topic.wrappedValue.rawValue)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.caption2.weight(.bold))
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(LexiconDesignTokens.accentBrandLight)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(LexiconDesignTokens.accentBrandLight.opacity(0.12), in: Capsule())
                    .overlay(Capsule().strokeBorder(LexiconDesignTokens.accentBrandLight.opacity(0.32), lineWidth: 1))
                }
                .accessibilityLabel("Topic, \(topic.wrappedValue.rawValue)")
            }
            }

            if let contextualContent {
                contextualContent
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            if !status.isEmpty {
                Text(status)
                    .font(largePrint ? .body.weight(.semibold) : .subheadline.weight(.medium))
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }

            ViewThatFits(in: .horizontal) {
                HStack(spacing: 6) {
                    actionItems
                }
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 3), spacing: 6) {
                    actionItems
                }
            }
        }
        .padding(10)
        .background {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(colorScheme == .dark ? Color.white.opacity(0.055) : Color.white.opacity(0.82))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.secondary.opacity(colorScheme == .dark ? 0.22 : 0.12), lineWidth: 1)
                .allowsHitTesting(false)
        }
        .padding(.horizontal)
    }

    private func actionButton(_ title: String, icon: String, label: String? = nil, tint: Color = LexiconDesignTokens.accentBrandLight, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Image(systemName: icon)
                Text(title)
                    .font(.caption2.weight(largePrint ? .semibold : .regular))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(minWidth: 48, maxWidth: .infinity, minHeight: LexiconDesignTokens.minTapTarget)
        }
        .buttonStyle(LexiconSecondaryButtonStyle(tint: tint, fillsWidth: true))
        .accessibilityLabel(label ?? title)
    }

    @ViewBuilder
    private var actionItems: some View {
        actionButton("New", icon: "arrow.counterclockwise", label: "New / Reset", action: onNew)
        if let onUndo {
            actionButton("Undo", icon: "arrow.uturn.backward", tint: LexiconDesignTokens.accentGold, action: onUndo)
        }
        if let onCheck {
            actionButton("Check", icon: "checkmark", action: onCheck)
        }
        actionButton("Hint", icon: "lightbulb", label: "AI Hint", tint: LexiconDesignTokens.accentEmerald, action: onHint)
        actionButton("Speak", icon: "speaker.wave.2") {
            if let onSpeak { onSpeak() } else { LexiconAppleAICoach.shared.speak(status) }
        }
        actionButton("Large", icon: "textformat.size", label: "Large Print", tint: largePrint ? LexiconDesignTokens.accentGold : .secondary) {
            largePrint.toggle()
        }
        .accessibilityAddTraits(largePrint ? .isSelected : [])
    }
}

#if canImport(UIKit)
/// Presents Apple's native offline system dictionary definition sheet for any solved word.
public struct LexiconAppleDictionarySheet: UIViewControllerRepresentable {
    public let term: String
    public init(term: String) { self.term = term }
    public func makeUIViewController(context: Context) -> UIReferenceLibraryViewController {
        UIReferenceLibraryViewController(term: term.lowercased())
    }
    public func updateUIViewController(_ uiViewController: UIReferenceLibraryViewController, context: Context) {}
}
#endif

public struct LexiconRulesGuideSheet: View {
    public let entry: LexiconGameEntry
    @Environment(\.dismiss) private var dismiss
#if DEBUG
    @AppStorage(LexiconTestTierMode.storageKey) private var testTierRaw = LexiconTestTierMode.live.rawValue
#endif

    public init(entry: LexiconGameEntry) { self.entry = entry }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(entry.tagline).font(.headline).foregroundStyle(LexiconDesignTokens.accentGold)
                    Text(entry.summary).font(.body)

                    infoBox(title: "Pieces & Components", text: entry.pieces.joined(separator: " • "), icon: "puzzlepiece.extension.fill")
                    infoBox(title: "Board & Initial Setup", text: entry.boardSetup, icon: "square.grid.3x3.fill")
                    infoBox(title: "Touch & Comfort Controls", text: entry.touchMechanism, icon: "hand.tap.fill")
                    infoBox(title: "Senior & ADA Accessibility", text: entry.adaNote, icon: "accessibility")
                    infoBox(title: "Fair-Play Boundary Rule", text: entry.boundaryRule, icon: "checkmark.shield.fill")

#if DEBUG
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Tier Testing Mode (QA)", systemImage: "slider.horizontal.3")
                            .font(.subheadline.bold())
                        Text("Switch between StoreKit, Free (3/day + locked Pro), and Pro (all 30 unlocked) to test tier behavior.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Picker("Test Tier Mode", selection: $testTierRaw) {
                            ForEach(LexiconTestTierMode.allCases) { mode in
                                Text(mode.rawValue).tag(mode.rawValue)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 12).fill(LexiconDesignTokens.accentBrandLight.opacity(0.10)))
#endif

                    VStack(alignment: .leading, spacing: 6) {
                        Label("How to Play (Step-by-Step)", systemImage: "list.number").font(.headline)
                        ForEach(Array(entry.howToPlay.enumerated()), id: \.offset) { idx, line in
                            Text("\(idx + 1). \(line)").font(.body)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.secondary.opacity(0.1)))

                    VStack(alignment: .leading, spacing: 6) {
                        Label("Win & Loss Rules", systemImage: "trophy.fill").font(.headline)
                        ForEach(entry.winAndLossRules, id: \.self) { rule in
                            Text("• \(rule)").font(.body)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.secondary.opacity(0.1)))

                    VStack(alignment: .leading, spacing: 6) {
                        Label("Coach & Winning Strategies", systemImage: "lightbulb.fill").font(.headline)
                        ForEach(entry.strategies, id: \.self) { tip in
                            Text("• \(tip)").font(.body)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 12).fill(LexiconDesignTokens.accentGold.opacity(0.12)))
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

    private func infoBox(title: String, text: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(title, systemImage: icon).font(.subheadline.bold())
            Text(text).font(.subheadline).foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.secondary.opacity(0.1)))
    }
}

public struct LexiconStageCompletionSummary: Equatable {
    public let gameName: String
    public let stage: Int
    public let maximumStage: Int
    public let elapsedSeconds: Int
    public let nextStage: Int?

    public init(gameName: String, stage: Int, maximumStage: Int, elapsedSeconds: Int, nextStage: Int?) {
        self.gameName = gameName
        self.stage = stage
        self.maximumStage = maximumStage
        self.elapsedSeconds = elapsedSeconds
        self.nextStage = nextStage
    }

    public var title: String {
        nextStage == nil ? "Campaign Complete!" : "Stage \(stage) Complete!"
    }

    public var formattedTime: String {
        let seconds = max(0, elapsedSeconds)
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}

public struct LexiconStageCompletionBanner: View {
    public let summary: LexiconStageCompletionSummary
    public let isPulsing: Bool
    public let onTap: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(summary: LexiconStageCompletionSummary, isPulsing: Bool = false, onTap: @escaping () -> Void) {
        self.summary = summary
        self.isPulsing = isPulsing
        self.onTap = onTap
    }

    public var body: some View {
        Button(action: onTap) {
            VStack(spacing: 5) {
                HStack(spacing: 8) {
                    Image(systemName: "sparkles")
                        .foregroundStyle(LexiconDesignTokens.accentGoldBright)
                    Text(summary.title)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.primary)
                }
                Text("\(summary.gameName) · Stage \(summary.stage)/\(summary.maximumStage)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                Text("Winner: You · Time \(summary.formattedTime)")
                    .font(.caption.weight(.medium).monospacedDigit())
                    .foregroundStyle(.secondary)
                if let nextStage = summary.nextStage {
                    Text("Tap to continue to Stage \(nextStage)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(LexiconDesignTokens.accentGold)
                } else {
                    Text("Tap to dismiss")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(LexiconDesignTokens.accentGold)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .frame(minWidth: 260, minHeight: LexiconDesignTokens.minTapTarget)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(LexiconDesignTokens.accentGoldBright.opacity(0.85), lineWidth: 1.5)
            )
            .shadow(color: .black.opacity(0.18), radius: 12, y: 5)
            .scaleEffect(!reduceMotion && isPulsing ? 1.04 : 1.0)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 18)
        .accessibilityElement(children: .combine)
        .accessibilityHint(summary.nextStage != nil ? "Double tap to continue to the next stage immediately." : "Double tap to dismiss this completion banner.")
    }
}
