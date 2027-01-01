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

/// Root container matching Knotas / MazeShift / Ganjifa / Udokus (1.5s splash + 4-tab shell).
public struct SpatialPackingHomeView: View {
    @StateObject private var progress = SpatialPracticeProgressStore()
    @Environment(\.colorScheme) private var colorScheme
    @State private var showSplash = true
    @State private var selectedTab = 0
    @State private var activeRoute: SpatialDestinationRoute?
    @State private var campaignLevels: [SpatialTrainingLevel] = []

    public init() {}

    public var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                SpatialPackingDiscoverView(progress: progress) { route in
                    activeRoute = route
                }
                .tabItem { Label("Spatial Form", systemImage: "square.grid.3x3.square") }
                .tag(0)

                SpatialPackingPlayHubView(
                    progress: progress,
                    campaignLevels: campaignLevels,
                ) { route in
                    activeRoute = route
                }
                .tabItem { Label("Play", systemImage: "play.circle.fill") }
                .tag(1)

                SpatialPackingRulesAndCoachView()
                    .tabItem { Label("Rules & Coach", systemImage: "book.closed.fill") }
                    .tag(2)

                SpatialPackingPrivacyAndDisclaimersView(progress: progress)
                    .tabItem { Label("Privacy", systemImage: "hand.raised.fill") }
                    .tag(3)
            }
            .tint(colorScheme == .dark ? SpatialDesignTokens.accentBrandDark : SpatialDesignTokens.accentBrandLight)
            #if os(iOS)
            .fullScreenCover(item: $activeRoute) { route in
                routeDestinationView(for: route)
            }
            #else
            .sheet(item: $activeRoute) { route in
                routeDestinationView(for: route)
            }
            #endif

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
                if SpatialVerifiedCatalog.packingDefinitions.contains(where: { $0.id == capID }) {
                    activeRoute = .packing(capID)
                } else if SpatialVerifiedCatalog.macMahonDefinitions.contains(where: { $0.id == capID }) {
                    activeRoute = .macMahon(capID)
                } else if SpatialVerifiedCatalog.dissectionDefinitions.contains(where: { $0.id == capID }) {
                    activeRoute = .dissection(capID)
                }
                return
            }
            try? await Task.sleep(for: .seconds(1.5))
            withAnimation(.easeOut(duration: 0.35)) { showSplash = false }
        }
        .onOpenURL(perform: openPracticeURL)
    }

    @ViewBuilder
    private func routeDestinationView(for route: SpatialDestinationRoute) -> some View {
        switch route {
        case .packing(let id):
            if let def = SpatialVerifiedCatalog.packingDefinitions.first(where: { $0.id == id }) {
                let level = SpatialTrainingLevel(definition: def, stage: 0, preplacedCount: 0)
                SpatialPackingGameHost(level: level, progress: progress) { activeRoute = nil }
            }
        case .campaign(let stage):
            if let level = campaignLevels.first(where: { $0.stage == stage }) {
                SpatialPackingGameHost(level: level, progress: progress) { activeRoute = nil }
            }
        case .macMahon(let id):
            if let def = SpatialVerifiedCatalog.macMahonDefinitions.first(where: { $0.id == id }) {
                MacMahonGameView(definition: def, progress: progress) { activeRoute = nil }
            }
        case .dissection(let id):
            if let def = SpatialVerifiedCatalog.dissectionDefinitions.first(where: { $0.id == id }) {
                PolygonDissectionGameView(definition: def, progress: progress) { activeRoute = nil }
            }
        }
    }

    private func openPracticeURL(_ url: URL) {
        guard let stage = SpatialPracticeRoute.stage(from: url) else { return }
        showSplash = false
        selectedTab = 1
        activeRoute = .campaign(stage)
    }
}

// MARK: - 1.5s Startup Splash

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
                    .frame(maxWidth: 520, maxHeight: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(SpatialDesignTokens.accentBrandDark.opacity(0.38), lineWidth: 1),
                    )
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

// MARK: - Discover Tab

private struct SpatialPackingDiscoverView: View {
    @ObservedObject var progress: SpatialPracticeProgressStore
    let onLaunch: (SpatialDestinationRoute) -> Void

    @Environment(\.colorScheme) private var colorScheme
    @State private var filter: SpatialDiscoverFilter = .all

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
                SpatialTabBanner(title: "Spatial Form", subtitle: "23 Certified Puzzles • by Neutron Binary")

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(SpatialDiscoverFilter.allCases) { item in
                            Button(item.rawValue) { filter = item }
                                .buttonStyle(SpatialSecondaryButtonStyle(isActive: filter == item))
                        }
                    }
                    .padding(.horizontal, 12)
                }

                List {
                    ForEach(Array(packings.enumerated()), id: \.element.id) { idx, def in
                        Button { onLaunch(.packing(def.id)) } label: {
                            HStack(spacing: 12) {
                                Image(def.family.categoryAssetName)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 48, height: 48)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Color.white.opacity(0.45), lineWidth: 1))
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack(spacing: 6) {
                                        Text(def.title)
                                            .font(.system(.subheadline, design: .rounded).weight(.bold))
                                            .foregroundStyle(.primary)
                                        Spacer(minLength: 4)
                                        SpatialBadgePill(def.dimension == .threeD ? "3D" : (def.allowReflection ? "D4" : "C4"), tint: SpatialDesignTokens.accentBrandLight)
                                    }
                                    Text(def.subtitle)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    Text("\(def.difficulty.displayName) • \(progress.solvedCount(for: def.id)) Won • Certificate Verified")
                                        .font(.caption2.weight(.semibold).monospacedDigit())
                                        .foregroundStyle(SpatialDesignTokens.accentGold)
                                }
                            }
                            .modifier(SpatialStripedCardChrome(index: idx))
                        }
                        .buttonStyle(.plain)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                    }

                    ForEach(Array(macMahons.enumerated()), id: \.element.id) { idx, def in
                        Button { onLaunch(.macMahon(def.id)) } label: {
                            HStack(spacing: 12) {
                                Image("CategoryMacMahon")
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 48, height: 48)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Color.white.opacity(0.45), lineWidth: 1))
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(def.title)
                                            .font(.system(.subheadline, design: .rounded).weight(.bold))
                                            .foregroundStyle(.primary)
                                        Spacer()
                                        SpatialBadgePill("SYMBOLS", tint: SpatialDesignTokens.accentGold)
                                    }
                                    Text("\(def.rows)×\(def.columns) tiles • uniform \(SpatialDesignTokens.edgeLabel(for: def.borderColor)) border")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .modifier(SpatialStripedCardChrome(index: idx + packings.count))
                        }
                        .buttonStyle(.plain)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                    }

                    ForEach(Array(dissections.enumerated()), id: \.element.id) { idx, def in
                        Button { onLaunch(.dissection(def.id)) } label: {
                            HStack(spacing: 12) {
                                Image("CategoryDissections")
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 48, height: 48)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Color.white.opacity(0.45), lineWidth: 1))
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(def.title)
                                            .font(.system(.subheadline, design: .rounded).weight(.bold))
                                            .foregroundStyle(.primary)
                                        Spacer()
                                        SpatialBadgePill("EXACT AREA", tint: .green)
                                    }
                                    Text("\(def.solvedPieces.count) convex integer polygons • doubled area \(def.target.areaTwice)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .modifier(SpatialStripedCardChrome(index: idx + packings.count + macMahons.count))
                        }
                        .buttonStyle(.plain)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                    }

                    if !quarantinedAndResearch.isEmpty {
                        Section {
                            ForEach(Array(quarantinedAndResearch.enumerated()), id: \.element.id) { idx, fam in
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(fam.displayName)
                                            .font(.system(.subheadline, design: .rounded).weight(.bold))
                                        Spacer()
                                        SpatialBadgePill(fam.availability == .geometryQuarantined ? "QUARANTINED" : "DEFERRED", tint: .orange)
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
                        }
                    }
                }
                .listStyle(.plain)
            }
            .background((colorScheme == .dark ? SpatialDesignTokens.surfacePrimaryDark : SpatialDesignTokens.surfacePrimaryLight).ignoresSafeArea())
            #if os(iOS)
            .toolbar(.hidden, for: .navigationBar)
            #endif
        }
    }
}

// MARK: - Play Hub Tab (Campaign 1..100 + Theme + History)

private struct SpatialPackingPlayHubView: View {
    @ObservedObject var progress: SpatialPracticeProgressStore
    let campaignLevels: [SpatialTrainingLevel]
    let onLaunch: (SpatialDestinationRoute) -> Void

    @Environment(\.colorScheme) private var colorScheme
    @State private var selectedDifficulty: SpatialDifficulty = .beginner

    private var filteredStages: [SpatialTrainingLevel] {
        campaignLevels.filter { $0.difficulty == selectedDifficulty }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                SpatialTabBanner(title: "Play Campaign", subtitle: "100 Certified Stages • by Neutron Binary")

                VStack(spacing: 8) {
                    HStack {
                        Picker("Difficulty", selection: $selectedDifficulty) {
                            ForEach(SpatialDifficulty.allCases) { d in
                                Text(d.displayName).tag(d)
                            }
                        }
                        .pickerStyle(.segmented)

                        NavigationLink {
                            SpatialHistoryView(progress: progress)
                        } label: {
                            Text(progress.summaryRatio)
                                .font(.caption.monospacedDigit().bold())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(SpatialDesignTokens.accentBrandLight.opacity(0.14), in: Capsule())
                                .foregroundStyle(colorScheme == .dark ? SpatialDesignTokens.accentBrandDark : SpatialDesignTokens.accentBrandLight)
                                .frame(minHeight: 44)
                        }
                    }
                    DokusThemePicker()
                }
                .padding(.horizontal, 14)

                List(Array(filteredStages.enumerated()), id: \.element.id) { idx, level in
                    let unlocked = level.stage <= max(progress.highestUnlockedStage, 3) || level.difficulty == selectedDifficulty
                    Button {
                        if unlocked { onLaunch(.campaign(level.stage)) }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: unlocked ? (level.dimension == .threeD ? "cube.fill" : "square.grid.2x2.fill") : "lock.fill")
                                .foregroundStyle(unlocked ? SpatialDesignTokens.accentBrandLight : .secondary)
                                .frame(width: 28)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(level.title)
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                    .foregroundStyle(.primary)
                                Text(level.subtitle)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if progress.solvedCount(for: level.problem.id) > 0 {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundStyle(.green)
                            } else if unlocked {
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .modifier(SpatialStripedCardChrome(index: idx))
                    }
                    .buttonStyle(.plain)
                    .disabled(!unlocked)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                }
                .listStyle(.plain)
            }
            .background((colorScheme == .dark ? SpatialDesignTokens.surfacePrimaryDark : SpatialDesignTokens.surfacePrimaryLight).ignoresSafeArea())
            #if os(iOS)
            .toolbar(.hidden, for: .navigationBar)
            #endif
        }
    }
}

private struct SpatialHistoryView: View {
    @ObservedObject var progress: SpatialPracticeProgressStore

    var body: some View {
        List {
            if progress.history.isEmpty {
                Text("No completed games yet. Solve any verified puzzle to record your Win:Loss history.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(Array(progress.history.enumerated()), id: \.element.id) { idx, rec in
                    HStack {
                        Image(systemName: rec.won ? "trophy.fill" : "xmark.octagon.fill")
                            .foregroundStyle(rec.won ? SpatialDesignTokens.accentGold : .red)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(rec.puzzleTitle).font(.subheadline.weight(.semibold))
                            Text("\(rec.difficulty.displayName) • \(rec.elapsedSeconds)s")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        SpatialBadgePill(rec.won ? "WIN" : "LOSS", tint: rec.won ? .green : .red)
                    }
                    .modifier(SpatialStripedCardChrome(index: idx))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle("History (\(progress.summaryRatio))")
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
        VStack(spacing: 10) {
            topBar

            if isRegularWide {
                // iPad Regular / Split View / Stage Manager two-pane workspace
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
                                .frame(height: 260)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                layerScrubber
                            }
                            boardGrid(maxSide: 540)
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
                // iPhone Compact single-column playfield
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
                            .frame(height: 190)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            layerScrubber
                        }
                        boardGrid(maxSide: 360)
                        pieceTrayCarousel
                        actionsBar(compact: true)
                        placementChoicesView
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 16)
                }
            }
        }
        .padding(.top, 6)
        .background((colorScheme == .dark ? SpatialDesignTokens.surfacePrimaryDark : SpatialDesignTokens.surfacePrimaryLight).ignoresSafeArea())
        // iPad hardware keyboard shortcuts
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

    private var topBar: some View {
        HStack(spacing: 8) {
            Button { onExit() } label: {
                Label("Back", systemImage: "chevron.left")
            }
            .buttonStyle(SpatialSecondaryButtonStyle())

            Spacer(minLength: 4)

            LiveSolveTimerCard(
                puzzleName: session.level.title,
                startDate: session.startDate,
                isPaused: session.isComplete || session.isGameOver,
                frozenSeconds: session.frozenSeconds,
                mistakes: session.mistakes,
                maxMistakes: PackingGameSession.maxMistakes,
                hintsRemaining: session.hintsRemaining,
                maxHints: PackingGameSession.maxHints,
                showsPuzzleInfo: false,
            )
        }
        .padding(.horizontal, 12)
    }

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text(session.level.title)
                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                Spacer()
                Text("\(session.placements.count)/\(session.level.problem.pieces.count)")
                    .font(.caption.monospacedDigit().bold())
                    .foregroundStyle(SpatialDesignTokens.accentGold)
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

        return VStack(spacing: 4) {
            if isRegularWide {
                HStack(spacing: 3) {
                    Spacer().frame(width: 18)
                    ForEach(0..<cols, id: \.self) { c in
                        Text("\(c + 1)")
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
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
                        boardCell(coord, owner: cellMap[coord])
                    }
                }
            }
        }
        .padding(8)
        .frame(maxWidth: maxSide)
        .frame(maxWidth: .infinity)
        .modifier(Dokus3DBoardModifier(tint: SpatialDesignTokens.accentBrandLight))
    }

    private func boardCell(_ coord: GridCoordinate, owner: String?) -> some View {
        let isHole = session.level.holes.contains(coord)
        let isSuggested = session.suggestedPlacement?.occupiedCells.contains(coord) == true
        let isLocked = owner.map { session.lockedPieceIDs.contains($0) } ?? false
        let fill: Color = {
            if isHole { return Color.black.opacity(0.68) }
            if let owner { return SpatialDesignTokens.color(for: owner) }
            return colorScheme == .dark ? Color.white.opacity(0.08) : Color.black.opacity(0.05)
        }()

        return Button {
            session.chooseBoardCell(coord)
            triggerHaptic(.light)
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(fill)
                if isHole {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white.opacity(0.45))
                } else if let owner {
                    Text(String(owner.prefix(2)))
                        .font(.system(size: session.level.width >= 10 ? 8 : 11, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                }
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .stroke(
                        isSuggested ? SpatialDesignTokens.accentGoldBright : (isLocked ? Color.white.opacity(0.85) : Color.white.opacity(0.28)),
                        lineWidth: isSuggested ? 2.5 : 0.8,
                    )
            }
            .aspectRatio(1, contentMode: .fit)
            .frame(minHeight: session.level.width <= 6 ? 44 : 26)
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
                    .font(.caption2.weight(.bold))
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
        Canvas { ctx, size in
            let step = min(size.width / CGFloat(maxX), size.height / CGFloat(maxY))
            let ox = (size.width - step * CGFloat(maxX)) / 2
            let oy = (size.height - step * CGFloat(maxY)) / 2
            for c in cells {
                let rect = CGRect(x: ox + CGFloat(c.x) * step + 1, y: oy + CGFloat(c.y) * step + 1, width: max(2, step - 2), height: max(2, step - 2))
                ctx.fill(Path(roundedRect: rect, cornerRadius: 2), with: .color(color))
            }
        }
    }
}
