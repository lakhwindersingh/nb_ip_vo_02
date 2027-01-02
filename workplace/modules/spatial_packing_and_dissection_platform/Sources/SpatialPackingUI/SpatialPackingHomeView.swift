import PuzzlePlatformUI
import SpatialPackingKit
import SwiftUI

#if os(iOS)
import UIKit
#endif

public enum SpatialDestinationRoute: Identifiable, Hashable, Sendable {
    case packing(String)
    case campaign(Int)
    case macMahon(String)
    case dissection(String)

    public var id: String {
        switch self {
        case .packing(let id): "packing:\(id)"
        case .campaign(let stage): "campaign:\(stage)"
        case .macMahon(let id): "macmahon:\(id)"
        case .dissection(let id): "dissection:\(id)"
        }
    }
}

public enum SpatialDiscoverFilter: String, CaseIterable, Identifiable, Sendable {
    case all = "All"
    case twoD = "2D Packing"
    case threeD = "3D Polycubes"
    case macMahon = "MacMahon"
    case dissections = "Dissections"
    case quarantined = "Research"

    public var id: String { rawValue }
}

/// Root container matching Knotas / Udokus / Ganjifa / PasaCowrie: 1.5s splash + exact 3-tab shell.
public struct SpatialPackingHomeView: View {
    @StateObject private var progress = SpatialPracticeProgressStore()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showSplash = true
    @State private var selectedTab = 0
    @State private var campaignLevels: [SpatialTrainingLevel] = []
    @State private var deepLinkRoute: SpatialDestinationRoute?

    public init() {}

    public var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                SpatialPackingDiscoverView(progress: progress)
                    .tabItem { Label("Spatial Form", systemImage: "square.grid.3x3.square") }
                    .tag(0)

                SpatialPackingPlayHubView(
                    progress: progress,
                    campaignLevels: campaignLevels,
                    deepLinkRoute: $deepLinkRoute,
                )
                .tabItem { Label("Play", systemImage: "play.circle.fill") }
                .tag(1)

                SpatialPackingRulesAndCoachView(progress: progress)
                    .tabItem { Label("Rules & Coach", systemImage: "book.closed.fill") }
                    .tag(2)
            }

            if showSplash {
                SpatialSplashView()
                    .transition(reduceMotion ? .identity : .opacity)
                    .zIndex(2)
            }
        }
        .task {
            if campaignLevels.isEmpty {
                campaignLevels = await Task.detached(priority: .userInitiated) {
                    SpatialTrainingCatalog.verifiedCampaignLevels()
                }.value
            }
            if let capID = ProcessInfo.processInfo.environment["APPSTORE_CAPTURE_GAME"] {
                showSplash = false
                selectedTab = 1
                if SpatialVerifiedCatalog.packingDefinitions.contains(where: { $0.id == capID }) {
                    deepLinkRoute = .packing(capID)
                } else if SpatialVerifiedCatalog.macMahonDefinitions.contains(where: { $0.id == capID }) {
                    deepLinkRoute = .macMahon(capID)
                } else if SpatialVerifiedCatalog.dissectionDefinitions.contains(where: { $0.id == capID }) {
                    deepLinkRoute = .dissection(capID)
                }
                return
            }
            try? await Task.sleep(for: .seconds(1.5))
            if reduceMotion {
                showSplash = false
            } else {
                withAnimation(.easeOut(duration: 0.35)) { showSplash = false }
            }
        }
        .onOpenURL(perform: openPracticeURL)
    }

    private func openPracticeURL(_ url: URL) {
        guard let stage = SpatialPracticeRoute.stage(from: url) else { return }
        showSplash = false
        selectedTab = 1
        deepLinkRoute = .campaign(stage)
    }
}

// MARK: - 1.5s Startup Splash (Exact KnotasSplashView Parity)

public struct SpatialSplashView: View {
    public init() {}

    public var body: some View {
        ZStack {
            SpatialDesignTokens.surfacePrimaryDark.ignoresSafeArea()
            VStack(spacing: 18) {
                Spacer()
                Image("SpatialHeroBanner")
                    .resizable()
                    .scaledToFill()
                    .frame(height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(SpatialDesignTokens.accentBrandDark.opacity(0.35), lineWidth: 1))
                    .padding(.horizontal, 24)
                    .allowsHitTesting(false)
                VStack(spacing: 6) {
                    Text("Spatial Form")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("Polyominoes, Polycubes & Geometric Dissections")
                        .font(.subheadline)
                        .foregroundStyle(SpatialDesignTokens.accentBrandDark)
                        .multilineTextAlignment(.center)
                }
                Spacer()
                Text("by Neutron Binary")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.55))
                    .padding(.bottom, 28)
            }
        }
    }
}

// MARK: - Discover Tab (Exact KnotasDiscoverView Parity)

private struct SpatialPackingDiscoverView: View {
    @ObservedObject var progress: SpatialPracticeProgressStore
    @Environment(\.colorScheme) private var colorScheme
    @State private var filter: SpatialDiscoverFilter = .all
    @State private var selectedDifficulty: SpatialDifficulty = .beginner
    @State private var activeRoute: SpatialDestinationRoute?

    private var packings: [VerifiedPackingDefinition] {
        switch filter {
        case .all: SpatialVerifiedCatalog.packingDefinitions
        case .twoD: SpatialVerifiedCatalog.packingDefinitions.filter { $0.dimension == .twoD }
        case .threeD: SpatialVerifiedCatalog.packingDefinitions.filter { $0.dimension == .threeD }
        case .macMahon, .dissections, .quarantined: []
        }
    }

    private var macMahons: [VerifiedMacMahonDefinition] {
        (filter == .all || filter == .macMahon) ? SpatialVerifiedCatalog.macMahonDefinitions : []
    }

    private var dissections: [VerifiedDissectionDefinition] {
        (filter == .all || filter == .dissections) ? SpatialVerifiedCatalog.dissectionDefinitions : []
    }

    private var quarantinedAndResearch: [SpatialPuzzleFamilyDefinition] {
        guard filter == .all || filter == .quarantined else { return [] }
        return SpatialPuzzleCatalog.allFamilies.filter { !$0.isPlayable }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                SpatialTabBanner(title: "Spatial Form", subtitle: "23 Certified Spatial Puzzles • by Neutron Binary")

                Text("Certified Free Catalog • 23 of 23 Playable Puzzles Available")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.green)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(Color.green.opacity(0.12), in: Capsule())

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(SpatialDiscoverFilter.allCases) { item in
                            Button(item == .all ? "All (23)" : item.rawValue) { filter = item }
                                .buttonStyle(SpatialSecondaryButtonStyle(isActive: filter == item))
                        }
                    }
                    .padding(.horizontal)
                }

                List {
                    ForEach(Array(packings.enumerated()), id: \.element.id) { idx, def in
                        Button { activeRoute = .packing(def.id) } label: {
                            discoverCard(
                                index: idx,
                                thumb: SpatialDesignTokens.thumbnailName(for: def.id, fallbackAsset: def.family.categoryAssetName),
                                title: def.title,
                                badge: def.dimension == .threeD ? "3D" : (def.allowReflection ? "D4" : "C4"),
                                badgeTint: SpatialDesignTokens.accentBrandLight,
                                parText: "\(def.problem.board.usableCells.count) Cells",
                                detail: "\(def.subtitle). Verified exact-cover packing with zero overlap and solver-backed hints.",
                                levelLabel: def.difficulty.displayName,
                                wonCount: progress.solvedCount(for: def.id),
                            )
                        }
                        .buttonStyle(.plain)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 5, leading: 14, bottom: 5, trailing: 14))
                    }

                    ForEach(Array(macMahons.enumerated()), id: \.element.id) { idx, def in
                        Button { activeRoute = .macMahon(def.id) } label: {
                            discoverCard(
                                index: idx + packings.count,
                                thumb: "CategoryMacMahon",
                                title: def.title,
                                badge: "SYMBOLS",
                                badgeTint: .green,
                                parText: "\(def.rows)×\(def.columns)",
                                detail: "Match all touching edge colors and geometric symbols with a uniform \(SpatialDesignTokens.edgeLabel(for: def.borderColor)) border.",
                                levelLabel: def.difficulty.displayName,
                                wonCount: progress.solvedCount(for: def.id),
                            )
                        }
                        .buttonStyle(.plain)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 5, leading: 14, bottom: 5, trailing: 14))
                    }

                    ForEach(Array(dissections.enumerated()), id: \.element.id) { idx, def in
                        Button { activeRoute = .dissection(def.id) } label: {
                            discoverCard(
                                index: idx + packings.count + macMahons.count,
                                thumb: SpatialDesignTokens.thumbnailName(for: def.id, fallbackAsset: "CategoryDissections"),
                                title: def.title,
                                badge: "FREE",
                                badgeTint: .green,
                                parText: SpatialDesignTokens.areaDescription(areaTwice: def.target.areaTwice),
                                detail: "\(def.solvedPieces.count) convex integer-grid polygons validated for exact area and zero overlap.",
                                levelLabel: def.difficulty.displayName,
                                wonCount: progress.solvedCount(for: def.id),
                            )
                        }
                        .buttonStyle(.plain)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 5, leading: 14, bottom: 5, trailing: 14))
                    }

                    if !quarantinedAndResearch.isEmpty {
                        Section {
                            ForEach(Array(quarantinedAndResearch.enumerated()), id: \.element.id) { idx, fam in
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(fam.displayName)
                                            .font(.system(.subheadline, design: .rounded).weight(.bold))
                                        Spacer()
                                        SpatialBadgePill(fam.availability == .geometryQuarantined ? "QUARANTINED" : "DEFERRED", tint: SpatialDesignTokens.accentGold)
                                    }
                                    Text(fam.gateNote)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                .modifier(SpatialStripedCardChrome(index: idx))
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                            }
                        } header: {
                            Text("Research & Quarantined Candidates")
                                .font(.caption.weight(.bold))
                                .textCase(.uppercase)
                                .foregroundStyle(SpatialDesignTokens.accentBrandLight)
                        }
                    }
                }
                .listStyle(.plain)
            }
            #if os(iOS)
            .toolbar(.hidden, for: .navigationBar)
            #endif
            .navigationDestination(item: $activeRoute) { route in
                SpatialRouteDestinationView(route: route, progress: progress, campaignLevels: [])
            }
        }
    }

    private func discoverCard(
        index: Int,
        thumb: String,
        title: String,
        badge: String,
        badgeTint: Color,
        parText: String,
        detail: String,
        levelLabel: String,
        wonCount: Int,
    ) -> some View {
        HStack(spacing: 12) {
            Image(thumb)
                .resizable()
                .scaledToFill()
                .frame(width: 44, height: 44)
                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(Color.white.opacity(0.45), lineWidth: 1))
                .modifier(SpatialAssetThemeModifier())
            VStack(alignment: .leading, spacing: 4) {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 6) {
                        Text(title)
                            .font(.system(.subheadline, design: .rounded).weight(.bold))
                            .shadow(color: SpatialDesignTokens.accentBrandLight.opacity(0.16), radius: 0.5, x: 0, y: 1)
                            .fixedSize(horizontal: false, vertical: true)
                        SpatialBadgePill(badge, tint: badgeTint)
                        Spacer(minLength: 4)
                        Text(parText)
                            .font(.caption2.weight(.semibold))
                            .fixedSize()
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background((colorScheme == .dark ? SpatialDesignTokens.accentGoldBright : SpatialDesignTokens.accentGold).opacity(0.16), in: Capsule())
                            .foregroundStyle(colorScheme == .dark ? SpatialDesignTokens.accentGoldBright : SpatialDesignTokens.accentGold)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.system(.subheadline, design: .rounded).weight(.bold))
                            .shadow(color: SpatialDesignTokens.accentBrandLight.opacity(0.16), radius: 0.5, x: 0, y: 1)
                            .fixedSize(horizontal: false, vertical: true)
                        HStack(spacing: 6) {
                            SpatialBadgePill(badge, tint: badgeTint)
                            Text(parText)
                                .font(.caption2.weight(.semibold))
                                .fixedSize()
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background((colorScheme == .dark ? SpatialDesignTokens.accentGoldBright : SpatialDesignTokens.accentGold).opacity(0.16), in: Capsule())
                                .foregroundStyle(colorScheme == .dark ? SpatialDesignTokens.accentGoldBright : SpatialDesignTokens.accentGold)
                        }
                    }
                }
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Level: \(levelLabel) • \(wonCount) Won")
                    .font(.caption2.weight(.semibold).monospacedDigit())
                    .foregroundStyle(SpatialDesignTokens.readableBrand(for: colorScheme))
            }
        }
        .modifier(SpatialStripedCardChrome(index: index))
    }
}

// MARK: - Play Hub Tab (Exact KnotasPlayHubView Parity)

private struct SpatialPackingPlayHubView: View {
    @ObservedObject var progress: SpatialPracticeProgressStore
    let campaignLevels: [SpatialTrainingLevel]
    @Binding var deepLinkRoute: SpatialDestinationRoute?

    @State private var selectedDifficulty: SpatialDifficulty = .beginner
    @State private var activeRoute: SpatialDestinationRoute?

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                SpatialTabBanner(title: "Play", subtitle: "23 Puzzles & 100 Stages • by Neutron Binary")

                HStack {
                    Picker("Level", selection: $selectedDifficulty) {
                        ForEach(SpatialDifficulty.allCases) { lvl in Text(lvl.displayName).tag(lvl) }
                    }
                    .pickerStyle(.segmented)

                    NavigationLink {
                        SpatialHistoryView(progress: progress)
                    } label: {
                        Text(progress.summaryRatio)
                            .font(.caption.monospacedDigit().bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(SpatialDesignTokens.accentBrandLight.opacity(0.14), in: Capsule())
                            .foregroundStyle(SpatialDesignTokens.accentBrandLight)
                    }
                }
                .padding(.horizontal)

                List {
                    let twoD = SpatialVerifiedCatalog.packingDefinitions.filter { $0.dimension == .twoD }
                    packingSection(title: "2D Polyomino Packing", items: twoD)

                    let threeD = SpatialVerifiedCatalog.packingDefinitions.filter { $0.dimension == .threeD }
                    packingSection(title: "3D Polycubes & Cuboids", items: threeD)

                    Section {
                        ForEach(Array(SpatialVerifiedCatalog.macMahonDefinitions.enumerated()), id: \.element.id) { idx, def in
                            Button { activeRoute = .macMahon(def.id) } label: {
                                playRow(thumb: "CategoryMacMahon", title: def.title, badge: "SYMBOLS", parText: "\(def.rows)×\(def.columns)", index: idx)
                            }
                            .buttonStyle(.plain)
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                        }
                    } header: { sectionHeader("MacMahon Edge-Matching") }

                    Section {
                        ForEach(Array(SpatialVerifiedCatalog.dissectionDefinitions.enumerated()), id: \.element.id) { idx, def in
                            Button { activeRoute = .dissection(def.id) } label: {
                                playRow(
                                    thumb: SpatialDesignTokens.thumbnailName(for: def.id, fallbackAsset: "CategoryDissections"),
                                    title: def.title,
                                    badge: "EXACT",
                                    parText: "\(def.solvedPieces.count) pcs",
                                    index: idx,
                                )
                            }
                            .buttonStyle(.plain)
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                        }
                    } header: { sectionHeader("Geometric Dissections") }

                    let stageSlice = campaignLevels.filter { $0.difficulty == selectedDifficulty }
                    if !stageSlice.isEmpty {
                        Section {
                            ForEach(Array(stageSlice.enumerated()), id: \.element.id) { idx, level in
                                let isUnlocked = progress.isUnlocked(stage: level.stage, difficulty: level.difficulty)
                                Button {
                                    guard isUnlocked else { return }
                                    activeRoute = .campaign(level.stage)
                                } label: {
                                    HStack(spacing: 8) {
                                        playRow(
                                            thumb: SpatialDesignTokens.thumbnailName(for: level.problem.id, fallbackAsset: level.dimension == .threeD ? "CategoryPolycube3D" : "CategoryPolyomino2D"),
                                            title: "Stage \(level.stage) • \(level.title)",
                                            badge: level.dimension == .threeD ? "3D" : "STAGE",
                                            parText: "\(level.problem.pieces.count - level.preplacedPieces.count) left",
                                            index: idx,
                                        )
                                        Image(systemName: isUnlocked ? "lock.open.fill" : "lock.fill")
                                            .foregroundStyle(isUnlocked ? SpatialDesignTokens.accentBrandLight : .secondary)
                                            .accessibilityHidden(true)
                                    }
                                }
                                .buttonStyle(.plain)
                                .disabled(!isUnlocked)
                                .accessibilityLabel("\(level.difficulty.displayName), stage \(level.stage), \(level.title)")
                                .accessibilityValue(isUnlocked ? "Unlocked" : "Locked. Complete the previous stage in this difficulty to unlock.")
                                .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                            }
                        } header: {
                            VStack(alignment: .leading, spacing: 4) {
                                sectionHeader("\(selectedDifficulty.displayName) Campaign • Stage \(progress.stageRange(for: selectedDifficulty).lowerBound)–\(progress.stageRange(for: selectedDifficulty).upperBound)")
                                Text("Complete each stage to unlock the next. Progress is kept separately for each difficulty.")
                                    .font(.caption)
                                    .textCase(nil)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
            #if os(iOS)
            .toolbar(.hidden, for: .navigationBar)
            #endif
            .navigationDestination(item: $activeRoute) { route in
                SpatialRouteDestinationView(route: route, progress: progress, campaignLevels: campaignLevels)
            }
            .onChange(of: deepLinkRoute, initial: true) { _, newRoute in
                guard let newRoute else { return }
                activeRoute = newRoute
                deepLinkRoute = nil
            }
        }
    }

    private func packingSection(title: String, items: [VerifiedPackingDefinition]) -> some View {
        Section {
            ForEach(Array(items.enumerated()), id: \.element.id) { idx, def in
                Button { activeRoute = .packing(def.id) } label: {
                    playRow(
                        thumb: SpatialDesignTokens.thumbnailName(for: def.id, fallbackAsset: def.family.categoryAssetName),
                        title: def.title,
                        badge: def.dimension == .threeD ? "3D" : (def.allowReflection ? "D4" : "C4"),
                        parText: "\(def.problem.board.usableCells.count) cells",
                        index: idx,
                    )
                }
                .buttonStyle(.plain)
                .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
            }
        } header: { sectionHeader(title) }
    }

    private func playRow(thumb: String, title: String, badge: String, parText: String, index: Int) -> some View {
        HStack(spacing: 10) {
            Image(thumb)
                .resizable()
                .scaledToFill()
                .frame(width: 36, height: 36)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.white.opacity(0.45), lineWidth: 1))
                .modifier(SpatialAssetThemeModifier())
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                    .shadow(color: SpatialDesignTokens.accentBrandLight.opacity(0.16), radius: 0.5, x: 0, y: 1)
                SpatialBadgePill(badge, tint: SpatialDesignTokens.accentBrandLight)
            }
            Spacer()
            Text(parText).font(.caption2).foregroundStyle(.secondary)
        }
        .modifier(SpatialStripedCardChrome(index: index))
    }

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.caption.weight(.bold))
            .textCase(.uppercase)
            .foregroundStyle(SpatialDesignTokens.accentBrandLight)
    }
}

private struct SpatialRouteDestinationView: View {
    let route: SpatialDestinationRoute
    @ObservedObject var progress: SpatialPracticeProgressStore
    let campaignLevels: [SpatialTrainingLevel]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        switch route {
        case .packing(let id):
            if let def = SpatialVerifiedCatalog.packingDefinitions.first(where: { $0.id == id }) {
                let level = SpatialTrainingLevel(definition: def, stage: 0, preplacedCount: 0)
                SpatialPackingGameHost(level: level, campaignLevels: campaignLevels, progress: progress) { dismiss() }
            }
        case .campaign(let stage):
            let levels = campaignLevels.isEmpty ? SpatialTrainingCatalog.verifiedCampaignLevels() : campaignLevels
            if let level = levels.first(where: { $0.stage == stage }) {
                if progress.isUnlocked(stage: level.stage, difficulty: level.difficulty) {
                    SpatialPackingGameHost(
                        level: level,
                        campaignLevels: levels,
                        progress: progress,
                    ) { dismiss() }
                } else {
                    SpatialLockedCampaignStageView(level: level) { dismiss() }
                }
            }
        case .macMahon(let id):
            if let def = SpatialVerifiedCatalog.macMahonDefinitions.first(where: { $0.id == id }) {
                MacMahonGameView(definition: def, progress: progress) { dismiss() }
            }
        case .dissection(let id):
            if let def = SpatialVerifiedCatalog.dissectionDefinitions.first(where: { $0.id == id }) {
                PolygonDissectionGameView(definition: def, progress: progress) { dismiss() }
            }
        }
    }
}

private struct SpatialLockedCampaignStageView: View {
    let level: SpatialTrainingLevel
    let onExit: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "lock.fill")
                .font(.largeTitle)
                .foregroundStyle(SpatialDesignTokens.accentGold)
            Text("Stage \(level.stage) is locked")
                .font(.headline)
            Text("Complete the previous \(level.difficulty.displayName.lowercased()) stage to unlock this solver-certified puzzle.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Back to stages", action: onExit)
                .buttonStyle(SpatialPrimaryButtonStyle())
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(SpatialDesignTokens.surfacePrimaryLight.ignoresSafeArea())
        .navigationTitle("Campaign")
        .accessibilityElement(children: .contain)
    }
}

private struct SpatialHistoryView: View {
    @ObservedObject var progress: SpatialPracticeProgressStore

    var body: some View {
        List {
            Section("Overall Record") {
                HStack { Text("Wins : Losses"); Spacer(); Text(progress.summaryRatio).font(.headline.monospacedDigit()) }
                HStack { Text("Total Played"); Spacer(); Text("\(progress.history.count)").font(.subheadline.monospacedDigit()) }
            }
            if !progress.history.isEmpty {
                Section("Recent Matches") {
                    ForEach(progress.history) { item in
                        HStack {
                            Image(systemName: item.won ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .foregroundStyle(item.won ? .green : .red)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(item.puzzleTitle) • \(item.difficulty.displayName)").font(.subheadline.bold())
                                Text(item.won ? "Solved in \(item.elapsedSeconds)s" : "Lost after \(item.elapsedSeconds)s")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Win : Loss History")
    }
}

// MARK: - Universal Adaptive iPhone + iPad Packing Game Host

private struct SpatialPackingGameHost: View {
    let level: SpatialTrainingLevel
    let campaignLevels: [SpatialTrainingLevel]
    @ObservedObject var progress: SpatialPracticeProgressStore
    let onExit: () -> Void

    @State private var session: PackingGameSession?
    @State private var initError: String?

    var body: some View {
        Group {
            if let session {
                SpatialPackingGameView(
                    session: session,
                    progress: progress,
                    nextCampaignLevel: nextCampaignLevel(after: session.level),
                    onExit: onExit,
                    onStartNextStage: startNextStage,
                )
            } else if let initError {
                VStack(spacing: 14) {
                    Text(initError).font(.headline)
                    Button("Back") { onExit() }
                        .buttonStyle(SpatialPrimaryButtonStyle())
                }
                .padding()
            } else {
                ProgressView("Verifying certificate…")
            }
        }
        .task {
            do {
                session = try PackingGameSession(level: level)
            } catch {
                initError = "The puzzle certificate failed verification."
            }
        }
    }

    private func nextCampaignLevel(after current: SpatialTrainingLevel) -> SpatialTrainingLevel? {
        guard current.stage > 0 else { return nil }
        return campaignLevels.first { $0.stage == current.stage + 1 && $0.difficulty == current.difficulty }
    }

    private func startNextStage(_ nextLevel: SpatialTrainingLevel) {
        do {
            session = try PackingGameSession(level: nextLevel)
            initError = nil
        } catch {
            session = nil
            initError = "The next puzzle certificate failed verification."
        }
    }
}

private struct SpatialPackingGameView: View {
    @ObservedObject var session: PackingGameSession
    @ObservedObject var progress: SpatialPracticeProgressStore
    let nextCampaignLevel: SpatialTrainingLevel?
    let onExit: () -> Void
    let onStartNextStage: (SpatialTrainingLevel) -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var placementRow = 1
    @State private var placementColumn = 1
    @State private var showCoordinatePlacement = false
    @State private var showHelp = false

    private var isRegularWide: Bool { sizeClass == .regular }

    private var pieceByCellOnActiveLayer: [GridCoordinate: String] {
        var map: [GridCoordinate: String] = [:]
        for placement in session.placements {
            for cell in placement.occupiedCells where (session.level.dimension == .twoD || cell.z == session.selectedLayerZ) {
                map[cell] = placement.pieceID
            }
        }
        return map
    }

    var body: some View {
        VStack(spacing: 8) {
            SpatialCompactGameHUD(
                subtitle: "\(session.level.subtitle) • \(session.placements.count)/\(session.level.problem.pieces.count) placed",
                startDate: session.startDate,
                isPaused: session.isComplete || session.isGameOver,
                frozenSeconds: session.frozenSeconds,
                hintsRemaining: session.hintsRemaining,
                maximumHints: PackingGameSession.maxHints,
                mistakes: session.mistakes,
                maximumMistakes: PackingGameSession.maxMistakes,
                status: session.statusMessage,
                statusColor: session.isComplete ? .green : (session.isGameOver ? .red : .secondary),
            )
            .padding(.horizontal, 12)

            if isRegularWide {
                HStack(alignment: .top, spacing: 14) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            campaignCompletion
                            if session.level.dimension == .threeD {
                                Polycube3DViewport(
                                    width: session.level.width,
                                    height: session.level.height,
                                    depth: session.level.depth,
                                    placements: session.placements,
                                    activeLayerZ: session.selectedLayerZ,
                                    suggestedPlacement: session.suggestedPlacement,
                                )
                                .frame(height: SpatialDesignTokens.regular3DViewportHeight)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                layerScrubber
                            }
                            boardGrid(maxSide: SpatialDesignTokens.regularBoardMaxSide)
                        }
                    }
                    .frame(maxWidth: .infinity)

                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            pieceTrayGrid
                            placementChoicesView
                            actionsBar(compact: false)
                        }
                    }
                    .frame(minWidth: 340)
                }
                .padding(.horizontal, 14)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        campaignCompletion
                        if session.level.dimension == .threeD {
                            Polycube3DViewport(
                                width: session.level.width,
                                height: session.level.height,
                                depth: session.level.depth,
                                placements: session.placements,
                                activeLayerZ: session.selectedLayerZ,
                                suggestedPlacement: session.suggestedPlacement,
                            )
                            .frame(height: SpatialDesignTokens.compact3DViewportHeight)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            layerScrubber
                        }
                        boardGrid(maxSide: SpatialDesignTokens.compactBoardMaxSide)
                        pieceTrayCarousel
                        placementChoicesView
                        actionsBar(compact: true)
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 16)
                }
            }
        }
        .padding(.top, 4)
        .navigationTitle(session.level.title)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .background(keyboardShortcutsHost)
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button { showHelp = true } label: { Image(systemName: "questionmark.circle") }
                    .accessibilityLabel("Rules for \(session.level.title)")
            }
        }
        .sheet(isPresented: $showHelp) {
            SpatialContextualHelpSheet(
                title: session.level.title,
                details: [
                    "Drag an available piece onto an open board cell to place it. You can also select a piece and tap the board, or use the coordinate controls as an alternative for dense boards.",
                    "Tap a selected piece again to rotate it 90 degrees; 3D taps cycle through the X, Y, and Z axes. Flip only when the puzzle allows that orientation. Occupied cells cannot overlap and every piece must remain inside the board mask.",
                    "Use Hint for a solver-backed legal placement. Undo reverses the last move; Reset restores the certified starting position.",
                ],
            )
        }
        .onChange(of: session.level.id) { _, _ in
            placementRow = 1
            placementColumn = 1
        }
        .onChange(of: session.isComplete) { _, complete in
            guard complete else { return }
            triggerHaptic(.success)
            if let next = nextCampaignLevel {
                progress.unlock(stage: next.stage, difficulty: next.difficulty, maximumStage: SpatialTrainingCatalog.campaignStageCount)
            }
            progress.recordOutcome(
                puzzleID: session.level.problem.id,
                title: session.level.title,
                difficulty: session.level.difficulty,
                won: true,
                elapsedSeconds: session.elapsedSeconds,
            )
        }
        .onChange(of: session.isGameOver) { _, over in
            guard over else { return }
            triggerHaptic(.error)
            progress.recordOutcome(
                puzzleID: session.level.problem.id,
                title: session.level.title,
                difficulty: session.level.difficulty,
                won: false,
                elapsedSeconds: session.elapsedSeconds,
            )
        }
        .onDisappear { session.cancelHintSearch() }
    }

    private var keyboardShortcutsHost: some View {
        Group {
            Button("") { session.rotateSelectedPiece() }.keyboardShortcut("r", modifiers: [])
            Button("") { session.flipSelectedPiece() }.keyboardShortcut("f", modifiers: [])
            Button("") { session.undo() }.keyboardShortcut("z", modifiers: [])
            Button("") { Task { await session.requestHint() } }.keyboardShortcut("h", modifiers: [])
        }
        .opacity(0.001)
        .frame(width: 0, height: 0)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var campaignCompletion: some View {
        if session.isComplete && session.level.stage > 0 {
            VStack(alignment: .leading, spacing: 8) {
                Label("Stage \(session.level.stage) complete", systemImage: "checkmark.seal.fill")
                    .font(.headline)
                    .foregroundStyle(.green)
                Text("Solved in \(session.elapsedSeconds) seconds • \(session.mistakes) mistakes • \(session.hintsRemaining) hints remaining")
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
                if let nextCampaignLevel {
                    Button {
                        onStartNextStage(nextCampaignLevel)
                    } label: {
                        Label("Next Stage • \(nextCampaignLevel.stage)", systemImage: "arrow.right.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(SpatialPrimaryButtonStyle())
                } else {
                    Text("You completed the \(session.level.difficulty.displayName) campaign.")
                        .font(.subheadline.weight(.semibold))
                        .fixedSize(horizontal: false, vertical: true)
                    Button("Back to stages", action: onExit)
                        .buttonStyle(SpatialSecondaryButtonStyle())
                }
            }
            .modifier(SpatialEditorialCardChrome())
            .accessibilityElement(children: .contain)
        }
    }

    private var layerScrubber: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Text("Z-Layer:")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                ForEach(0..<session.level.depth, id: \.self) { z in
                    Button("Layer \(z + 1)") {
                        session.selectedLayerZ = z
                        triggerHaptic(.selection)
                    }
                    .buttonStyle(SpatialSecondaryButtonStyle(tint: SpatialDesignTokens.accentGold, isActive: session.selectedLayerZ == z))
                }
            }
        }
    }

    private func boardGrid(maxSide: CGFloat) -> some View {
        let cols = max(session.level.width, 1)
        let rows = max(session.level.height, 1)
        let cellMap = pieceByCellOnActiveLayer
        let z = session.level.dimension == .threeD ? session.selectedLayerZ : 0
        let cellSide = SpatialDesignTokens.boardCellSide(
            rows: rows,
            columns: cols,
            maxSide: maxSide,
            showsCoordinateLabels: isRegularWide,
        )

        return VStack(spacing: 4) {
            if isRegularWide {
                HStack(spacing: 3) {
                    Spacer().frame(width: 18)
                    ForEach(0..<cols, id: \.self) { c in
                        Text("\(c + 1)")
                            .font(.caption2.monospacedDigit())
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            .foregroundStyle(.secondary)
                            .frame(width: cellSide)
                    }
                }
            }
            ForEach(0..<rows, id: \.self) { r in
                HStack(spacing: 3) {
                    if isRegularWide {
                        Text("\(r + 1)")
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(.secondary)
                            .frame(width: 18)
                    }
                    ForEach(0..<cols, id: \.self) { c in
                        let coord = GridCoordinate(x: c, y: r, z: z)
                        boardCell(coord, owner: cellMap[coord], side: cellSide)
                    }
                }
            }
        }
        .padding(8)
        .frame(maxWidth: maxSide)
        .frame(maxWidth: .infinity)
        .modifier(Dokus3DBoardModifier(tint: SpatialDesignTokens.accentBrandLight))
    }

    private func boardCell(_ coord: GridCoordinate, owner: String?, side: CGFloat) -> some View {
        let isHole = session.level.holes.contains(coord)
        let isSuggested = session.suggestedPlacement?.occupiedCells.contains(coord) == true
        let isLocked = owner.map { session.lockedPieceIDs.contains($0) } ?? false

        return Button {
            session.chooseBoardCell(coord)
            triggerHaptic(.light)
        } label: {
            SpatialLuxuryTileView(
                pieceID: owner,
                isHole: isHole,
                isSuggested: isSuggested,
                isLocked: isLocked,
                labelText: owner.map { String($0.prefix(2)) },
                cornerRadius: side < 26 ? 4 : 6,
            )
            .frame(width: side, height: side)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isHole || session.isComplete || session.isGameOver || session.isComputingHint)
        .accessibilityLabel("Row \(coord.y + 1), column \(coord.x + 1)\(session.level.dimension == .threeD ? ", layer \(coord.z + 1)" : "")")
        .accessibilityValue(isHole ? "Blocked hole" : (owner.map { "Occupied by \($0)" } ?? "Empty"))
        .dropDestination(for: String.self) { pieceIDs, _ in
            guard let pieceID = pieceIDs.first,
                  session.dropPiece(pieceID, at: coord) else { return false }
            triggerHaptic(.light)
            return true
        }
    }

    private var pieceTrayCarousel: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(session.remainingPieces) { piece in
                    pieceCard(piece)
                }
            }
            .padding(.vertical, 2)
        }
    }

    private var pieceTrayGrid: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Piece Palette (\(session.remainingPieces.count) left)")
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 84), spacing: 8)], spacing: 8) {
                ForEach(session.remainingPieces) { piece in
                    pieceCard(piece)
                }
            }
        }
    }

    private func pieceCard(_ piece: LatticePiece) -> some View {
        let selected = session.selectedPieceID == piece.id
        let tint = SpatialDesignTokens.color(for: piece.id)
        return Button {
            if selected {
                session.rotateSelectedPiece()
                triggerHaptic(.light)
            } else {
                session.selectPiece(piece.id)
                triggerHaptic(.selection)
            }
        } label: {
            VStack(spacing: 4) {
                MiniPiecePreview(piece: piece, orientation: selected ? session.selectedOrientation : nil, color: selected ? .white : tint)
                    .frame(width: 34, height: 28)
                Text(piece.id)
                    .font(.caption2.weight(.semibold))
            }
            .frame(minWidth: 56, minHeight: 54)
        }
        .buttonStyle(SpatialSecondaryButtonStyle(tint: tint, isActive: selected))
        .disabled(session.isComplete || session.isGameOver || session.isComputingHint)
        .accessibilityLabel("Piece \(piece.id)")
        .accessibilityValue(selected ? (session.level.dimension == .threeD ? "Selected. Tap again to rotate 90 degrees around the next axis." : "Selected. Tap again to rotate 90 degrees.") : "Available. Tap to select, or drag onto an open board cell.")
        .accessibilityHint(selected ? "Drag this piece onto an open board cell to place it." : "Select the piece, or drag it to an open board cell.")
        .draggable(piece.id)
    }

    private func actionsBar(compact: Bool) -> some View {
        let content = Group {
            if session.level.dimension == .twoD && session.level.allowReflection {
                Button { session.flipSelectedPiece() } label: { Label("Flip", systemImage: "arrow.left.and.right.righttriangle.left.righttriangle.right") }
                    .buttonStyle(SpatialSecondaryButtonStyle())
                    .disabled(!session.canFlipSelectedPiece || session.isComputingHint)
            }
            Button { Task { await session.requestHint() } } label: {
                Label("Hint (\(session.hintsRemaining))", systemImage: session.isComputingHint ? "hourglass" : "lightbulb.fill")
            }
            .buttonStyle(SpatialSecondaryButtonStyle(tint: SpatialDesignTokens.accentGold))
            .disabled(session.isComplete || session.isGameOver || session.hintsRemaining == 0 || session.isComputingHint)

            Button { session.undo() } label: { Label("Undo", systemImage: "arrow.uturn.backward") }
                .buttonStyle(SpatialSecondaryButtonStyle())
                .disabled(session.placements.count <= session.lockedPieceIDs.count || session.isComputingHint)

            Button { session.reset() } label: { Label("Reset", systemImage: "arrow.counterclockwise") }
                .buttonStyle(SpatialSecondaryButtonStyle())

            if session.isGameOver {
                Button { session.revealVerifiedSolution() } label: { Label("Reveal Solution", systemImage: "eye.fill") }
                    .buttonStyle(SpatialPrimaryButtonStyle(tint: SpatialDesignTokens.accentGold))
            }
        }

        return Group {
            if compact {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) { content }
                }
            } else {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) { content }
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
        }
    }

    @ViewBuilder
    private var placementChoicesView: some View {
        if session.selectedPieceID != nil && !session.isComplete && !session.isGameOver {
            VStack(alignment: .leading, spacing: 6) {
                Text("Drag the selected piece onto an open cell, or tap a board cell.")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)

                if let selectedAnchor = session.selectedAnchor {
                    let options = session.anchorFilteredPlacements
                    if options.isEmpty {
                        Text("No legal placement covers this coordinate. Choose another row or column.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        Text("Legal placements at R\(selectedAnchor.y + 1), C\(selectedAnchor.x + 1)")
                            .font(.caption.weight(.semibold))
                        ScrollView(.vertical, showsIndicators: true) {
                            LazyVStack(alignment: .leading, spacing: 6) {
                                ForEach(options, id: \.stableKey) { placement in
                                    let first = placement.occupiedCells.first ?? .init(x: 0, y: 0)
                                    Button {
                                        session.place(placement)
                                        triggerHaptic(.light)
                                    } label: {
                                        Text("Place \(placement.pieceID) at R\(first.y + 1), C\(first.x + 1)\(session.level.dimension == .threeD ? ", L\(first.z + 1)" : "")")
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                    .buttonStyle(SpatialSecondaryButtonStyle())
                                }
                            }
                        }
                        .frame(maxHeight: 180)
                    }
                }

                DisclosureGroup("Place by coordinates", isExpanded: $showCoordinatePlacement) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Choose a starting cell without tapping the board. The game still checks every placement for legality.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        ViewThatFits(in: .horizontal) {
                            HStack(spacing: 8) { coordinatePickers; coordinatePlacementButton }
                            VStack(alignment: .leading, spacing: 8) { coordinatePickers; coordinatePlacementButton }
                        }
                    }
                    .padding(.top, 6)
                }
                .font(.caption.weight(.semibold))
            }
            .padding(10)
            .modifier(SpatialEditorialCardChrome())
        }
    }

    private var coordinatePickers: some View {
        HStack(spacing: 8) {
            Picker("Row", selection: $placementRow) {
                ForEach(1...max(session.level.height, 1), id: \.self) { row in Text("Row \(row)").tag(row) }
            }
            .pickerStyle(.menu)
            .frame(minHeight: SpatialDesignTokens.minTapTarget)
            .accessibilityLabel("Placement row")

            Picker("Column", selection: $placementColumn) {
                ForEach(1...max(session.level.width, 1), id: \.self) { column in Text("Column \(column)").tag(column) }
            }
            .pickerStyle(.menu)
            .frame(minHeight: SpatialDesignTokens.minTapTarget)
            .accessibilityLabel("Placement column")

            if session.level.dimension == .threeD {
                Picker("Layer", selection: $session.selectedLayerZ) {
                    ForEach(0..<max(session.level.depth, 1), id: \.self) { layer in Text("Layer \(layer + 1)").tag(layer) }
                }
                .pickerStyle(.menu)
                .frame(minHeight: SpatialDesignTokens.minTapTarget)
                .accessibilityLabel("Placement layer")
            }
        }
    }

    private var coordinatePlacementButton: some View {
        Button {
            let z = session.level.dimension == .threeD ? session.selectedLayerZ : 0
            session.chooseBoardCell(GridCoordinate(x: placementColumn - 1, y: placementRow - 1, z: z))
            triggerHaptic(.light)
        } label: {
            Label("Use Coordinate", systemImage: "scope")
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(SpatialPrimaryButtonStyle())
        .disabled(session.isComputingHint)
    }

    private enum HapticKind { case light, selection, success, error }

    private func triggerHaptic(_ kind: HapticKind) {
        guard progress.hapticsEnabled else { return }
        #if os(iOS)
        switch kind {
        case .light: UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .selection: UISelectionFeedbackGenerator().selectionChanged()
        case .success: UINotificationFeedbackGenerator().notificationOccurred(.success)
        case .error: UINotificationFeedbackGenerator().notificationOccurred(.error)
        }
        #endif
    }
}

private struct MiniPiecePreview: View {
    let piece: LatticePiece
    let orientation: LatticeTransform?
    let color: Color

    var body: some View {
        let orientedCells = orientation.flatMap { try? piece.orientedCells(using: $0) } ?? piece.cells
        let cells = orientedCells.filter { $0.z == 0 || piece.dimension == .threeD }
        let maxX = max((cells.map(\.x).max() ?? 0) + 1, 1)
        let maxY = max((cells.map(\.y).max() ?? 0) + 1, 1)
        let tex = SpatialDesignTokens.tileTextureName(for: piece.id)
        GeometryReader { geo in
            let step = min(geo.size.width / CGFloat(maxX), geo.size.height / CGFloat(maxY))
            let ox = (geo.size.width - step * CGFloat(maxX)) / 2
            let oy = (geo.size.height - step * CGFloat(maxY)) / 2
            ZStack {
                ForEach(cells, id: \.self) { cell in
                    let side = max(3, step - 1.5)
                    let shape = RoundedRectangle(cornerRadius: max(1.5, side * 0.22), style: .continuous)
                    Image(tex)
                        .resizable()
                        .scaledToFill()
                        .overlay(shape.strokeBorder(Color.white.opacity(0.62), lineWidth: 0.7))
                        .frame(width: side, height: side)
                        .clipShape(shape)
                        .shadow(color: Color.black.opacity(0.32), radius: 1, x: 0, y: 0.8)
                        .position(x: ox + (CGFloat(cell.x) + 0.5) * step, y: oy + (CGFloat(cell.y) + 0.5) * step)
                }
            }
        }
        .accessibilityHidden(true)
    }
}
