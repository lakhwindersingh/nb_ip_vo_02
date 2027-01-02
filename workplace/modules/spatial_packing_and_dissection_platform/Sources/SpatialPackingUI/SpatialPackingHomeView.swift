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
                    .transition(.opacity)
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
            withAnimation(.easeOut(duration: 0.35)) { showSplash = false }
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
                                parText: "Area \(def.target.areaTwice / 2)",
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
                            .lineLimit(1)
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
                    .lineLimit(2)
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

                    let stageSlice = campaignLevels.filter { $0.difficulty == selectedDifficulty }.prefix(20)
                    if !stageSlice.isEmpty {
                        Section {
                            ForEach(Array(stageSlice.enumerated()), id: \.element.id) { idx, level in
                                Button { activeRoute = .campaign(level.stage) } label: {
                                    playRow(
                                        thumb: SpatialDesignTokens.thumbnailName(for: level.problem.id, fallbackAsset: level.dimension == .threeD ? "CategoryPolycube3D" : "CategoryPolyomino2D"),
                                        title: level.title,
                                        badge: level.dimension == .threeD ? "3D" : "STAGE",
                                        parText: "\(level.problem.pieces.count - level.preplacedPieces.count) left",
                                        index: idx,
                                    )
                                }
                                .buttonStyle(.plain)
                                .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                            }
                        } header: { sectionHeader("\(selectedDifficulty.displayName) Campaign Stages") }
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
                SpatialPackingGameHost(level: level, progress: progress) { dismiss() }
            }
        case .campaign(let stage):
            let levels = campaignLevels.isEmpty ? SpatialTrainingCatalog.verifiedCampaignLevels() : campaignLevels
            if let level = levels.first(where: { $0.stage == stage }) {
                SpatialPackingGameHost(level: level, progress: progress) { dismiss() }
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
    @ObservedObject var progress: SpatialPracticeProgressStore
    let onExit: () -> Void

    @State private var session: PackingGameSession?
    @State private var initError: String?

    var body: some View {
        Group {
            if let session {
                SpatialPackingGameView(session: session, progress: progress, onExit: onExit)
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
}

private struct SpatialPackingGameView: View {
    @ObservedObject var session: PackingGameSession
    @ObservedObject var progress: SpatialPracticeProgressStore
    let onExit: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var sizeClass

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
            LiveSolveTimerCard(
                puzzleName: session.level.title,
                startDate: session.startDate,
                isPaused: session.isComplete || session.isGameOver,
                frozenSeconds: session.frozenSeconds,
                mistakes: session.mistakes,
                maxMistakes: PackingGameSession.maxMistakes,
                hintsRemaining: session.hintsRemaining,
                maxHints: PackingGameSession.maxHints,
            )
            .padding(.horizontal)

            SpatialMistakeCounterPill(mistakes: session.mistakes, maxMistakes: PackingGameSession.maxMistakes)
                .padding(.horizontal)

            if isRegularWide {
                HStack(alignment: .top, spacing: 14) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            statusCard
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
                            actionsBar(compact: false)
                            pieceTrayGrid
                            placementChoicesView
                        }
                    }
                    .frame(width: 340)
                }
                .padding(.horizontal, 14)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        statusCard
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
                        actionsBar(compact: true)
                        placementChoicesView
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
        .onChange(of: session.isComplete) { _, complete in
            guard complete else { return }
            triggerHaptic(.success)
            if session.level.stage > 0 {
                progress.unlock(stage: session.level.stage + 1, maximumStage: SpatialTrainingCatalog.campaignStageCount)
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

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text(session.level.subtitle)
                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                Spacer()
                Text("\(session.placements.count)/\(session.level.problem.pieces.count)")
                    .font(.caption.monospacedDigit().weight(.bold))
                    .foregroundStyle(colorScheme == .dark ? SpatialDesignTokens.accentGoldBright : SpatialDesignTokens.accentGold)
            }
            Text(session.statusMessage)
                .font(.caption)
                .foregroundStyle(session.isComplete ? .green : (session.isGameOver ? .red : .secondary))
        }
        .modifier(SpatialStripedCardChrome(index: session.isComplete ? 1 : 0))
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
            session.selectPiece(piece.id)
            triggerHaptic(.selection)
        } label: {
            VStack(spacing: 4) {
                MiniPiecePreview(piece: piece, color: selected ? .white : tint)
                    .frame(width: 34, height: 28)
                Text(piece.id)
                    .font(.caption2.weight(.semibold))
            }
            .frame(minWidth: 56, minHeight: 54)
        }
        .buttonStyle(SpatialSecondaryButtonStyle(tint: tint, isActive: selected))
        .disabled(session.isComplete || session.isGameOver || session.isComputingHint)
    }

    private func actionsBar(compact: Bool) -> some View {
        let content = Group {
            if session.level.dimension == .threeD {
                Button { session.rotateAroundAxis(.x) } label: { Label("Rot X", systemImage: "rotate.right") }
                    .buttonStyle(SpatialSecondaryButtonStyle())
                    .disabled(session.selectedPieceID == nil || session.isComputingHint)
                Button { session.rotateAroundAxis(.y) } label: { Label("Rot Y", systemImage: "rotate.right") }
                    .buttonStyle(SpatialSecondaryButtonStyle())
                    .disabled(session.selectedPieceID == nil || session.isComputingHint)
                Button { session.rotateAroundAxis(.z) } label: { Label("Rot Z", systemImage: "rotate.right") }
                    .buttonStyle(SpatialSecondaryButtonStyle())
                    .disabled(session.selectedPieceID == nil || session.isComputingHint)
            } else {
                Button { session.rotateSelectedPiece() } label: { Label("Rotate", systemImage: "rotate.right") }
                    .buttonStyle(SpatialPrimaryButtonStyle())
                    .disabled(session.selectedPieceID == nil || session.isComputingHint)
                if session.level.allowReflection {
                    Button { session.flipSelectedPiece() } label: { Label("Flip", systemImage: "arrow.left.and.right.righttriangle.left.righttriangle.right") }
                        .buttonStyle(SpatialSecondaryButtonStyle())
                        .disabled(!session.canFlipSelectedPiece || session.isComputingHint)
                }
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
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 8)], spacing: 8) { content }
            }
        }
    }

    @ViewBuilder
    private var placementChoicesView: some View {
        if session.selectedPieceID != nil && !session.anchorFilteredPlacements.isEmpty && session.anchorFilteredPlacements.count <= 8 {
            VStack(alignment: .leading, spacing: 6) {
                Text("Exact Legal Placements")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                ForEach(session.anchorFilteredPlacements, id: \.stableKey) { placement in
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
    let color: Color

    var body: some View {
        let cells = piece.cells.filter { $0.z == 0 || piece.dimension == .threeD }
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
