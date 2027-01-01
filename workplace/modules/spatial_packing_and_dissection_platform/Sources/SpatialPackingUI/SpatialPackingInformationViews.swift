import PuzzlePlatformUI
import SpatialPackingKit
import SwiftUI

public struct SpatialPackingPrivacyAndDisclaimersView: View {
    @ObservedObject var progress: SpatialPracticeProgressStore
    @Environment(\.colorScheme) private var colorScheme

    public init(progress: SpatialPracticeProgressStore = SpatialPracticeProgressStore()) {
        self.progress = progress
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                List {
                    Section {
                        Toggle(isOn: $progress.hapticsEnabled) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Haptic Feedback")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                Text("Optional tactile tap feedback when placing or rotating pieces.")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .frame(minHeight: SpatialDesignTokens.minTapTarget)
                        .modifier(SpatialEditorialCardChrome())
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 5, leading: 14, bottom: 5, trailing: 14))
                    }

                    ForEach(SpatialPackingNoticeCategory.allCases) { category in
                        Section {
                            let sections = SpatialPackingLegalRegistry.shared.sections(for: category)
                            ForEach(sections) { section in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(section.title)
                                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                                    Text(section.summary)
                                        .font(.caption.weight(.medium))
                                        .foregroundStyle(.primary)
                                    ForEach(section.details, id: \.self) { detail in
                                        Text("• \(detail)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .modifier(SpatialEditorialCardChrome())
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                                .accessibilityElement(children: .combine)
                            }
                        } header: {
                            Text(category.rawValue)
                                .font(.caption.weight(.bold))
                                .foregroundStyle(colorScheme == .dark ? SpatialDesignTokens.accentBrandDark : SpatialDesignTokens.accentBrandLight)
                        }
                    }
                }
                .listStyle(.plain)
            }
            .background((colorScheme == .dark ? SpatialDesignTokens.surfacePrimaryDark : SpatialDesignTokens.surfacePrimaryLight).ignoresSafeArea())
            .navigationTitle("Privacy & Disclaimers")
        }
    }
}

public struct SpatialPackingRulesAndCoachView: View {
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("dokus_board_theme") private var boardThemeRaw = DokusBoardTheme.marble.rawValue

    public init() {}

    private let cards: [(String, String, String)] = [
        ("How to Play (iPhone & iPad)", "Tap a piece in the tray to select it, rotate or flip (if permitted), then tap any board cell to place. Tap a placed piece again to pick it back up. Dragging is never required.", "hand.tap.fill"),
        ("iPad Keyboard Shortcuts", "Press R to rotate, F to flip (2D free sets), Z to undo, and H to request a solver-backed hint while playing on iPad with a hardware keyboard.", "keyboard.fill"),
        ("2D Symmetry: Free (D4) vs One-Sided (C4)", "Standard pentominoes allow all 8 reflections and rotations. One-sided sets strictly forbid flipping, keeping only the 4 planar rotations.", "rotate.right.fill"),
        ("3D Polycubes & Layer-Slice Scrubber", "Drag the SceneKit viewport to orbit your 3D prism and pinch to zoom. Switch Z-layers with the slice scrubber to place interior blocks accurately.", "cube.fill"),
        ("MacMahon Non-Color Symbols", "Every edge color is paired with a unique shape (Crimson Dot, Sapphire Diamond, Gold Triangle, Jade Square) so matching works without relying on color alone.", "square.grid.2x2.fill"),
        ("Integer-Grid Dissections", "Tangram (7 pieces), Four-Piece Pinwheel, Greek Cross (4 pieces), and Archimedes’ Stomachion (14 pieces) are verified by exact doubled-area and Separating Axis Theorem checks.", "triangle.lefthalf.filled"),
        ("Quarantined & Deferred Families", "29 Pentacubes (145 vs 125 cubes) and Hoffman’s cuboid puzzle stay quarantined until exact-volume certified masks are verified. Continuous hinged motion remains deferred.", "exclamationmark.shield.fill"),
        ("Exact-Cover Solver & 10-Hint Coach", "Hints run deterministically against verified certificates and bounded Algorithm X search off the main actor—zero remote AI calls, zero telemetry.", "lightbulb.fill"),
    ]

    public var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                List {
                    Section("Board Appearance") {
                        Picker("Board Theme", selection: $boardThemeRaw) {
                            ForEach(DokusBoardTheme.allCases) { theme in
                                Text(theme.rawValue).tag(theme.rawValue)
                            }
                        }
                        .pickerStyle(.segmented)
                        .frame(minHeight: SpatialDesignTokens.minTapTarget)
                        .modifier(SpatialEditorialCardChrome())
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 5, leading: 14, bottom: 5, trailing: 14))
                    }

                    Section("Rules & Coach") {
                        ForEach(Array(cards.enumerated()), id: \.offset) { idx, card in
                            HStack(alignment: .top, spacing: 12) {
                                Image(systemName: card.2)
                                    .font(.title3)
                                    .foregroundStyle(idx % 2 == 0 ? SpatialDesignTokens.accentBrandLight : SpatialDesignTokens.accentGold)
                                    .frame(width: 28)
                                    .accessibilityHidden(true)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(card.0)
                                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                                    Text(card.1)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .modifier(SpatialEditorialCardChrome())
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 5, leading: 14, bottom: 5, trailing: 14))
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
                .listStyle(.plain)
            }
            .background((colorScheme == .dark ? SpatialDesignTokens.surfacePrimaryDark : SpatialDesignTokens.surfacePrimaryLight).ignoresSafeArea())
            .navigationTitle("Rules & Coach")
        }
    }
}
