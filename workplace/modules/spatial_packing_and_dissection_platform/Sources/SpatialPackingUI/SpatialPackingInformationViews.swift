import PuzzlePlatformUI
import SpatialPackingKit
import SwiftUI

public struct SpatialPackingPrivacyAndDisclaimersView: View {
    @ObservedObject var progress: SpatialPracticeProgressStore

    public init(progress: SpatialPracticeProgressStore = SpatialPracticeProgressStore()) {
        self.progress = progress
    }

    public var body: some View {
        VStack(spacing: 8) {
            SpatialTabBanner(title: "Privacy & Notice", subtitle: "Documentation • by Neutron Binary")

            List {
                Section {
                    Toggle(isOn: $progress.hapticsEnabled) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Haptic Feedback")
                                .font(.system(.subheadline, design: .rounded).weight(.bold))
                            Text("Optional tactile feedback when placing or rotating pieces.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(minHeight: SpatialDesignTokens.minTapTarget)
                    .modifier(SpatialStripedCardChrome(index: 0))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 5, leading: 14, bottom: 5, trailing: 14))
                } header: { headerText("Sensory & Comfort") }

                ForEach(SpatialPackingNoticeCategory.allCases) { category in
                    Section {
                        let sections = SpatialPackingLegalRegistry.shared.sections(for: category)
                        ForEach(Array(sections.enumerated()), id: \.element.id) { idx, section in
                            VStack(alignment: .leading, spacing: 6) {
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
                            .modifier(SpatialStripedCardChrome(index: idx))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 5, leading: 14, bottom: 5, trailing: 14))
                            .accessibilityElement(children: .combine)
                        }
                    } header: { headerText(category.rawValue) }
                }
            }
            .listStyle(.plain)
        }
        .navigationTitle("Privacy & Product Notice")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private func headerText(_ text: String) -> some View {
        Text(text)
            .font(.caption.weight(.bold))
            .textCase(.uppercase)
            .foregroundStyle(SpatialDesignTokens.accentBrandLight)
    }
}

/// Reconciled identically to KnotasRulesCoachView (Picker, Theme, Step-by-Step, Win/Loss, Coach, Privacy Link, NB Logo).
public struct SpatialPackingRulesAndCoachView: View {
    @ObservedObject var progress: SpatialPracticeProgressStore
    @State private var selectedID = "pentomino_6x10"

    public init(progress: SpatialPracticeProgressStore = SpatialPracticeProgressStore()) {
        self.progress = progress
    }

    private var pickerOptions: [(id: String, name: String)] {
        SpatialVerifiedCatalog.packingDefinitions.map { ($0.id, $0.title) }
            + SpatialVerifiedCatalog.macMahonDefinitions.map { ($0.id, $0.title) }
            + SpatialVerifiedCatalog.dissectionDefinitions.map { ($0.id, $0.title) }
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                SpatialTabBanner(title: "Rules & Coach", subtitle: "Mechanics, Par & Legal • by Neutron Binary")

                List {
                    Section {
                        Menu {
                            Picker("Game", selection: $selectedID) {
                                ForEach(pickerOptions, id: \.id) { Text($0.name).tag($0.id) }
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Text("Game")
                                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                                    .foregroundStyle(.secondary)
                                Spacer(minLength: 8)
                                HStack(spacing: 5) {
                                    Image(systemName: "gamecontroller.fill")
                                    Text(pickerOptions.first(where: { $0.id == selectedID })?.name ?? "Select Game")
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.85)
                                    Image(systemName: "chevron.up.chevron.down")
                                        .font(.caption2.weight(.bold))
                                }
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(SpatialDesignTokens.accentBrandLight)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(SpatialDesignTokens.accentBrandLight.opacity(0.12), in: Capsule())
                                .overlay(Capsule().strokeBorder(SpatialDesignTokens.accentBrandLight.opacity(0.32), lineWidth: 1))
                            }
                            .frame(minHeight: 36)
                            .contentShape(Rectangle())
                        }
                        .accessibilityLabel("Select game, \(pickerOptions.first(where: { $0.id == selectedID })?.name ?? "")")
                        .modifier(SpatialStripedCardChrome(index: 0))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                        DokusThemePicker()
                            .modifier(SpatialStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                    } header: { headerText("Game & Board Appearance") }

                    Section {
                        rulesCards(for: selectedID)
                    } header: { headerText("Rules, Background & Strategy") }

                    Section {
                        NavigationLink {
                            SpatialPackingPrivacyAndDisclaimersView(progress: progress)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "lock.shield.fill")
                                    .font(.title3)
                                    .foregroundStyle(SpatialDesignTokens.accentGold)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Privacy & Product Notice")
                                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                                    Text("Local-only storage, App Shortcuts, geometry limits & haptic settings")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .modifier(SpatialStripedCardChrome(index: 0))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                    } header: { headerText("Privacy & Product Notice") }

                    Section {
                        HStack {
                            Spacer()
                            Image("NeutronBinaryLogoHorizontal")
                                .resizable()
                                .scaledToFit()
                                .frame(height: 44)
                                .opacity(0.88)
                            Spacer()
                        }
                        .padding(.vertical, 8)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    }
                }
                .listStyle(.plain)
            }
            #if os(iOS)
            .toolbar(.hidden, for: .navigationBar)
            #endif
        }
    }

    @ViewBuilder
    private func rulesCards(for id: String) -> some View {
        let info = describeGame(id: id)
        VStack(alignment: .leading, spacing: 6) {
            Label("Pieces & Mechanisms", systemImage: "puzzlepiece.extension.fill")
                .font(.system(.subheadline, design: .rounded).weight(.bold))
            ForEach(info.pieces, id: \.self) { line in
                HStack(alignment: .top, spacing: 6) {
                    Image(systemName: "circle.fill")
                        .font(.system(size: 5))
                        .foregroundStyle(SpatialDesignTokens.accentGold)
                        .padding(.top, 5)
                    Text(line).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .modifier(SpatialStripedCardChrome(index: 0))
        .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

        VStack(alignment: .leading, spacing: 6) {
            Label("How to Play (Step-by-Step)", systemImage: "list.number")
                .font(.system(.subheadline, design: .rounded).weight(.bold))
            ForEach(Array(info.steps.enumerated()), id: \.offset) { idx, step in
                HStack(alignment: .top, spacing: 6) {
                    Text("\(idx + 1)")
                        .font(.caption2.monospacedDigit().bold())
                        .foregroundStyle(.white)
                        .frame(width: 18, height: 18)
                        .background(SpatialDesignTokens.accentBrandLight, in: Circle())
                    Text(step).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .modifier(SpatialStripedCardChrome(index: 1))
        .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

        VStack(alignment: .leading, spacing: 6) {
            Label("Win, Loss & Par Rules", systemImage: "trophy.fill")
                .font(.system(.subheadline, design: .rounded).weight(.bold))
            ForEach(info.winRules, id: \.self) { rule in
                HStack(alignment: .top, spacing: 6) {
                    Image(systemName: "flag.checkered")
                        .font(.caption2)
                        .foregroundStyle(SpatialDesignTokens.accentGold)
                        .padding(.top, 2)
                    Text(rule).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .modifier(SpatialStripedCardChrome(index: 0))
        .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

        VStack(alignment: .leading, spacing: 6) {
            Label("Coach & Winning Strategies", systemImage: "lightbulb.fill")
                .font(.system(.subheadline, design: .rounded).weight(.bold))
            ForEach(info.tips, id: \.self) { tip in
                HStack(alignment: .top, spacing: 6) {
                    Image(systemName: "lightbulb.fill")
                        .font(.caption2)
                        .foregroundStyle(SpatialDesignTokens.accentGold)
                        .padding(.top, 2)
                    Text(tip).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .modifier(SpatialStripedCardChrome(index: 1))
        .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
    }

    private func describeGame(id: String) -> (pieces: [String], steps: [String], winRules: [String], tips: [String]) {
        if let def = SpatialVerifiedCatalog.packingDefinitions.first(where: { $0.id == id }) {
            let sym = def.dimension == .threeD ? "24 proper 3D cube rotations (no reflection)" : (def.allowReflection ? "D4 (4 rotations + mirror flip)" : "C4 rotation-only (flip forbidden)")
            return (
                pieces: [
                    "\(def.problem.pieces.count) pieces covering exactly \(def.problem.board.usableCells.count) usable cells.",
                    "Symmetry policy: \(sym).",
                    def.holes.isEmpty ? "Solid frame with zero blocked holes." : "\(def.holes.count) recessed hole cell(s) excluded by the board mask.",
                ],
                steps: [
                    "Tap any piece card in the tray to rotate it 90° (3D taps cycle X, Y, and Z axes).",
                    def.dimension == .threeD ? "Switch Z-layers with the scrubber and drag the SceneKit viewport to inspect depth." : "Use Flip when the puzzle permits mirror reflections.",
                    "Drag and drop pieces directly onto open board cells to place them. Drag an already-placed piece to reposition it.",
                ],
                winRules: [
                    "Win when all \(def.problem.pieces.count) pieces fit inside the mask with zero overlaps and pass certificate verification.",
                    "5 illegal placements trigger Game Over (with Reveal Solution or Reset); up to 10 solver-backed hints per game.",
                ],
                tips: [
                    def.dimension == .threeD ? "Drag the SceneKit viewport to inspect depth and fill bottom layers first." : "Anchor awkward corner or cross pieces early to avoid isolated single-cell cavities.",
                    "On iPad with a hardware keyboard: R rotates, F flips, Z undoes, and H requests a hint.",
                ],
            )
        }
        if let def = SpatialVerifiedCatalog.macMahonDefinitions.first(where: { $0.id == id }) {
            return (
                pieces: [
                    "\(def.solvedTiles.count) quadrant-colored tiles on a \(def.rows)×\(def.columns) tray.",
                    "Every edge color carries a unique symbol: Dot (Crimson), Diamond (Sapphire), Triangle (Gold), Square (Jade).",
                ],
                steps: [
                    "Tap any tile to rotate it 90° clockwise.",
                    "Drag and drop a tile onto another tile to swap their positions on the tray.",
                    "Match every touching inner edge and make all outer border edges \(SpatialDesignTokens.edgeLabel(for: def.borderColor)).",
                ],
                winRules: [
                    "Win when every internal edge pair matches color + symbol and the entire perimeter matches \(SpatialDesignTokens.edgeLabel(for: def.borderColor)).",
                    "10 alignment hints available per puzzle.",
                ],
                tips: [
                    "Place corner tiles first—each corner must display two border edges of \(SpatialDesignTokens.edgeLabel(for: def.borderColor)).",
                ],
            )
        }
        if let def = SpatialVerifiedCatalog.dissectionDefinitions.first(where: { $0.id == id }) {
            return (
                pieces: [
                    "\(def.solvedPieces.count) strictly convex integer-grid polygons.",
                    "Target area: \(SpatialDesignTokens.areaDescription(areaTwice: def.target.areaTwice)). The doubled integer is an internal exact-arithmetic representation.",
                ],
                steps: [
                    "Drag any polygon directly on the board to snap it onto the integer lattice.",
                    "Eliminate all overlaps inside the dashed Solar Gold target outline.",
                ],
                winRules: [
                    "Win when PolygonDissectionValidator confirms exact area coverage, containment, and zero SAT overlap.",
                    "10 snap-to-verified-position hints available per puzzle.",
                ],
                tips: [
                    "Align the largest base triangles against the square perimeter first, then tuck small polygons into the interior.",
                ],
            )
        }
        return (
            pieces: ["Certified combinatorial geometry pieces."],
            steps: ["Select a piece, orient it, and place it onto the board."],
            winRules: ["Complete the verified cover within 5 mistakes."],
            tips: ["Use Undo and solver-backed Hints anytime."],
        )
    }

    private func headerText(_ text: String) -> some View {
        Text(text)
            .font(.caption.weight(.bold))
            .textCase(.uppercase)
            .foregroundStyle(SpatialDesignTokens.accentBrandLight)
    }
}

struct SpatialContextualHelpSheet: View {
    let title: String
    let details: [String]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(Array(details.enumerated()), id: \.offset) { index, detail in
                        HStack(alignment: .top, spacing: 10) {
                            Text("\(index + 1)")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(width: 24, height: 24)
                                .background(SpatialDesignTokens.accentBrandLight, in: Circle())
                            Text(detail)
                                .font(.body)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(12)
                        .modifier(SpatialEditorialCardChrome())
                        .accessibilityElement(children: .combine)
                    }
                }
                .padding()
            }
            .background(SpatialDesignTokens.surfacePrimaryLight.ignoresSafeArea())
            .navigationTitle("\(title) Guide")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
