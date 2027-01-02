import SwiftUI
import IndianGamesKit
#if canImport(UIKit)
import UIKit
#endif

public struct PasaCowrieGameHostView: View {
    public let entry: IndianGameEntry
    @State private var level: DifficultyLevel
    @State private var puzzleSeed: UInt64 = UInt64.random(in: 2...UInt64.max)
    @State private var campaignProgress: IndianGameCampaignProgress
    @State private var campaignStage: Int
    @State private var showCompletionBanner = false
    @State private var completedStageSnapshot = 1
    @State private var nextStageSnapshot: Int?
    @State private var completionElapsedSeconds = 0
    @State private var bannerPulse = false
    @State private var advanceTask: Task<Void, Never>?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    public let onMatchComplete: ((DifficultyLevel, Bool, Int) -> Void)?

    public init(entry: IndianGameEntry, level: DifficultyLevel = .beginner, onMatchComplete: ((DifficultyLevel, Bool, Int) -> Void)? = nil) {
        self.entry = entry
        _level = State(initialValue: level)
        let progress = IndianGameCampaignProgress.load()
        _campaignProgress = State(initialValue: progress)
        _campaignStage = State(initialValue: progress.currentStage(gameID: entry.id, difficulty: level))
        self.onMatchComplete = onMatchComplete
    }

    public var body: some View {
        ZStack(alignment: .top) {
        GeometryReader { proxy in
            let campaignComplete = campaignProgress.isCampaignComplete(gameID: entry.id, difficulty: level)
            let stageLabel = campaignComplete
                ? "Complete · \(campaignStage)/\(IndianGameCampaignProgress.maximumStage)"
                : "Stage \(campaignStage)/\(IndianGameCampaignProgress.maximumStage)"
            let accessibilityStageLabel = campaignComplete
                ? "Campaign complete, stage \(campaignStage) of \(IndianGameCampaignProgress.maximumStage)"
                : "Stage \(campaignStage) of \(IndianGameCampaignProgress.maximumStage)"

            VStack(spacing: 6) {
                Group {
                    switch entry.id {
                    case "chaupar_team":
                        ChauparTeamBoardView(entry: entry, level: level, stage: campaignStage, onNewGame: startNewGame) { won, secs in
                            handleMatchCompletion(won: won, elapsedSeconds: secs)
                        }
                        .id("\(entry.id)-\(level.rawValue)-\(puzzleSeed)")

                    case "siru_kattam":
                        SiruKattamBoardView(entry: entry, level: level, stage: campaignStage, onNewGame: startNewGame) { won, secs in
                            handleMatchCompletion(won: won, elapsedSeconds: secs)
                        }
                        .id("\(entry.id)-\(level.rawValue)-\(puzzleSeed)")

                    case "panch_kone_solitaire":
                        PanchKoneSolitaireBoardView(entry: entry, onNewGame: startNewGame) { won, secs in
                            handleMatchCompletion(won: won, elapsedSeconds: secs)
                        }
                        .id("\(entry.id)-\(level.rawValue)-\(puzzleSeed)")

                    case "chaturanga":
                        ChaturangaBoardView(entry: entry, spec: IndianGamesLibrary.board8x8Spec(for: entry.id, level: level, seed: puzzleSeed), level: level, stage: campaignStage, onNewGame: startNewGame) { won, secs in
                            handleMatchCompletion(won: won, elapsedSeconds: secs)
                        }
                        .id("\(entry.id)-\(level.rawValue)-\(puzzleSeed)")

                    case "ashtapada", "dasapada", "chomal_ishto", "dayakattai":
                        AshtapadaSpiralBoardView(entry: entry, spec: IndianGamesLibrary.spiralRaceSpec(for: entry.id, level: level, seed: puzzleSeed), level: level, stage: campaignStage, onNewGame: startNewGame) { won, secs in
                            handleMatchCompletion(won: won, elapsedSeconds: secs)
                        }
                        .id("\(entry.id)-\(level.rawValue)-\(puzzleSeed)")

                    case "pachisi", "chaupar", "gyan_chauper":
                        CowrieRaceBoardView(entry: entry, spec: IndianGamesLibrary.raceSpec(for: entry.id, level: level, seed: puzzleSeed), level: level, stage: campaignStage, onNewGame: startNewGame) { won, secs in
                            handleMatchCompletion(won: won, elapsedSeconds: secs)
                        }
                        .id("\(entry.id)-\(level.rawValue)-\(puzzleSeed)")

                    case "pallanguzhi", "carrom_strike":
                        MancalaCarromBoardView(entry: entry, spec: IndianGamesLibrary.mancalaCarromSpec(for: entry.id, level: level, seed: puzzleSeed), level: level, stage: campaignStage, onNewGame: startNewGame) { won, secs in
                            handleMatchCompletion(won: won, elapsedSeconds: secs)
                        }
                        .id("\(entry.id)-\(level.rawValue)-\(puzzleSeed)")

                    default:
                        GraphWarBoardView(entry: entry, spec: IndianGamesLibrary.graphWarSpec(for: entry.id, level: level, seed: puzzleSeed), level: level, stage: campaignStage, onNewGame: startNewGame) { won, secs in
                            handleMatchCompletion(won: won, elapsedSeconds: secs)
                        }
                        .id("\(entry.id)-\(level.rawValue)-\(puzzleSeed)")
                    }
                }
                .environment(\.pasaCowrieCampaignHeaderContext, PasaCowrieCampaignHeaderContext(
                    level: $level,
                    stageLabel: stageLabel,
                    accessibilityStageLabel: accessibilityStageLabel
                ))
                .onChange(of: level) { _, newLevel in
                    cancelBanner()
                    campaignStage = campaignProgress.currentStage(gameID: entry.id, difficulty: newLevel)
                    startNewGame()
                }
                Spacer(minLength: 0)
            }
            .environment(\.pasaCowrieAvailableBoardWidth, max(0, proxy.size.width - 24))
        }
        .allowsHitTesting(!showCompletionBanner)

        if showCompletionBanner {
            Button(action: advanceFromBanner) {
                VStack(spacing: 5) {
                    HStack(spacing: 8) {
                        Image(systemName: "sparkles")
                            .foregroundStyle(.yellow)
                        Text(nextStageSnapshot == nil ? "Campaign Complete!" : "Stage \(completedStageSnapshot) Complete!")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.primary)
                    }
                    Text("\(entry.name) · Stage \(completedStageSnapshot)/\(IndianGameCampaignProgress.maximumStage)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text(String(format: "Winner: You · Time %d:%02d", max(0, completionElapsedSeconds) / 60, max(0, completionElapsedSeconds) % 60))
                        .font(.caption.weight(.medium).monospacedDigit())
                        .foregroundStyle(.secondary)
                    Text(nextStageSnapshot.map { "Tap to continue to Stage \($0)" } ?? "Tap to dismiss")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.orange)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .frame(minWidth: 260, minHeight: 48)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Color.yellow.opacity(0.85), lineWidth: 1.5))
                .shadow(color: .black.opacity(0.18), radius: 12, y: 5)
                .scaleEffect(!reduceMotion && bannerPulse ? 1.04 : 1.0)
            }
            .buttonStyle(.plain)
            .padding(.top, 12)
            .padding(.horizontal, 18)
            .zIndex(2)
            .transition(.move(edge: .top).combined(with: .opacity))
            .accessibilityElement(children: .combine)
            .accessibilityHint(nextStageSnapshot != nil ? "Double tap to continue to the next stage immediately." : "Double tap to dismiss this completion banner.")
        }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.82), value: showCompletionBanner)
        .onDisappear { cancelBanner() }
        .navigationTitle(entry.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        #endif
    }

    private func startNewGame() {
        cancelBanner()
        puzzleSeed = UInt64.random(in: 2...UInt64.max)
    }

    private func cancelBanner() {
        advanceTask?.cancel()
        advanceTask = nil
        showCompletionBanner = false
        bannerPulse = false
    }

    private func advanceFromBanner() {
        let shouldStartNext = nextStageSnapshot != nil
        cancelBanner()
        campaignStage = campaignProgress.currentStage(gameID: entry.id, difficulty: level)
        if shouldStartNext {
            puzzleSeed = UInt64.random(in: 2...UInt64.max)
        }
    }

    private func handleMatchCompletion(won: Bool, elapsedSeconds: Int) {
        onMatchComplete?(level, won, elapsedSeconds)
        guard won, !showCompletionBanner else { return }

        completedStageSnapshot = campaignStage
        completionElapsedSeconds = elapsedSeconds
        let campaignComplete = campaignProgress.recordWin(gameID: entry.id, difficulty: level)
        campaignProgress.save()
        nextStageSnapshot = campaignComplete ? nil : campaignProgress.currentStage(gameID: entry.id, difficulty: level)
        bannerPulse = false
        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
            showCompletionBanner = true
        }
        advanceTask?.cancel()
        advanceTask = Task { @MainActor in
            if !reduceMotion {
                withAnimation(.easeInOut(duration: 0.28).repeatCount(6, autoreverses: true)) {
                    bannerPulse = true
                }
            }
            do {
                try await Task.sleep(for: .seconds(2.4))
            } catch {
                return
            }
            guard !Task.isCancelled else { return }
            advanceFromBanner()
        }
    }
}

// MARK: - 1. Graph War, Concentric Circle, Hunt & Alignment Board (10 Games)
public struct GraphWarBoardView: View {
    public let entry: IndianGameEntry
    public let spec: GraphWarSpec
    public let level: DifficultyLevel
    public let stage: Int
    public let onComplete: ((Bool, Int) -> Void)?
    public let onNewGame: (() -> Void)?

    @State private var owners: [Int]
    @State private var dropReserve: Int
    @State private var selectedNode: Int?
    @State private var forcedCaptureNode: Int?
    @State private var playerCaptures = 0
    @State private var aiCaptures = 0
    @State private var nonCapturePlies = 0
    @State private var hintFromNode: Int?
    @State private var hintToNode: Int?
    @State private var mistakes = 0
    @State private var hintsUsed = 0
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecorded = false
    @State private var status: String
    @State private var startDate = Date()
    @State private var frozenSecs: Int?
    private let maxHints = 5
    private let maxMistakes = 5

    private var allowsCaptureChains: Bool {
        ["lau_kata_kati", "terhuchu"].contains(entry.id)
    }

    public init(entry: IndianGameEntry, spec: GraphWarSpec, level: DifficultyLevel = .beginner, stage: Int = 1, onNewGame: (() -> Void)? = nil, onComplete: ((Bool, Int) -> Void)? = nil) {
        self.entry = entry
        self.spec = spec
        self.level = level
        self.stage = IndianGameStageProfile(stage: stage).stage
        self.onNewGame = onNewGame
        self.onComplete = onComplete
        _owners = State(initialValue: spec.initialOwners)
        _dropReserve = State(initialValue: spec.initialDropReserve)
        _status = State(initialValue: spec.initialDropReserve > 0
            ? "Tap an empty point to drop a piece (\(spec.initialDropReserve) left in reserve)."
            : "Tap your Gold piece, then an adjacent empty point or leap over Sapphire.")
    }

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @AppStorage("varga_board_theme") private var themeRaw: String = PasaCowrieBoardTheme.marble.rawValue
    private var activeTheme: PasaCowrieBoardTheme { PasaCowrieBoardTheme(rawValue: themeRaw) ?? .marble }

    private func elapsedNow() -> Int { frozenSecs ?? max(0, Int(Date().timeIntervalSince(startDate))) }

    private var playerPegLabel: String {
        switch entry.id {
        case "aadu_puli_aattam", "bagh_bandhi": "G"
        case "kaooa": "C"
        default: "W"
        }
    }

    private var aiPegLabel: String {
        switch entry.id {
        case "aadu_puli_aattam", "bagh_bandhi": "T"
        case "kaooa": "V"
        default: "W"
        }
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                PasaCowrieGameplayHeader(
                    startDate: startDate,
                    isPaused: frozenSecs != nil,
                    frozenSeconds: frozenSecs,
                    mistakes: mistakes,
                    maxMistakes: maxMistakes,
                    status: status,
                    statusKind: solved ? .victory : (isLost ? .defeat : .message)
                ) {
                    HStack {
                        Text(dropReserve > 0 ? "Reserve: \(dropReserve)" : "Gold: \(owners.filter { $0 == 1 }.count)")
                        Spacer()
                        Text("Captured: \(playerCaptures) • AI Captures: \(aiCaptures)")
                    }
                    .font(.caption.monospacedDigit().bold())
                    .foregroundStyle(.secondary)
                }

                GeometryReader { geo in
                    let w = geo.size.width
                    let h = geo.size.height
                    let boardSide = min(w, h)
                    let pegSize = PasaCowriePieceSizing.nodeTokenDiameter(boardSide: boardSide)
                    let hitSize = min(96, max(64, boardSide * 0.16))
                    ZStack {
                        Canvas { ctx, size in
                            let isDark = colorScheme == .dark
                            let ringStyle = StrokeStyle(lineWidth: 1.4, lineCap: .round, dash: [2.5, 4.5])
                            let edgeStyle = StrokeStyle(lineWidth: 1.65, lineCap: .round, dash: [5.5, 4.0])
                            let grooveColor = isDark ? Color.black.opacity(0.45) : Color.white.opacity(0.42)
                            let lineColor = activeTheme.inlayLineColor(isDark: isDark, highContrast: accessibilityContrast == .increased)
                            if spec.isConcentricCircle {
                                for r in 1...spec.ringCount {
                                    let rad = 0.11 * Double(r) * min(size.width, size.height)
                                    let rect = CGRect(x: size.width * 0.5 - rad, y: size.height * 0.5 - rad, width: rad * 2, height: rad * 2)
                                    ctx.stroke(Path(ellipseIn: rect.offsetBy(dx: 0, dy: 0.8)), with: .color(grooveColor), style: ringStyle)
                                    ctx.stroke(Path(ellipseIn: rect), with: .color(lineColor), style: ringStyle)
                                }
                            }
                            for (u, v) in spec.edges {
                                let a = spec.nodes[u], b = spec.nodes[v]
                                var p = Path()
                                p.move(to: CGPoint(x: a.x * size.width, y: a.y * size.height))
                                p.addLine(to: CGPoint(x: b.x * size.width, y: b.y * size.height))
                                var groove = Path()
                                groove.move(to: CGPoint(x: a.x * size.width, y: a.y * size.height + 0.8))
                                groove.addLine(to: CGPoint(x: b.x * size.width, y: b.y * size.height + 0.8))
                                ctx.stroke(groove, with: .color(grooveColor), style: edgeStyle)
                                ctx.stroke(p, with: .color(lineColor), style: edgeStyle)
                            }
                        }
                        .drawingGroup(opaque: false)
                        .allowsHitTesting(false)

                        ForEach(spec.nodes, id: \.id) { node in
                            let owner = owners[node.id]
                            let isSel = selectedNode == node.id
                            let isHintTarget = hintToNode == node.id
                            Button {
                                tapNode(node.id)
                            } label: {
                                ZStack {
                                    if owner == 0 {
                                        let nodeColor = activeTheme.inlayLineColor(isDark: colorScheme == .dark, highContrast: accessibilityContrast == .increased)
                                        let selColor = activeTheme.inlayAccentColor(isDark: colorScheme == .dark, highContrast: accessibilityContrast == .increased)
                                        Circle()
                                            .fill(isHintTarget ? Color.green.opacity(0.45) : (isSel ? selColor.opacity(0.55) : nodeColor.opacity(0.50)))
                                            .frame(width: isHintTarget ? pegSize * 0.42 : pegSize * 0.22, height: isHintTarget ? pegSize * 0.42 : pegSize * 0.22)
                                            .overlay(
                                                Circle()
                                                    .strokeBorder(
                                                        isHintTarget ? Color.green : (isSel ? selColor : nodeColor.opacity(0.85)),
                                                        style: StrokeStyle(lineWidth: isHintTarget ? 2.5 : 1.25, dash: [2.5, 2.5])
                                                    )
                                                    .frame(width: isHintTarget ? pegSize * 0.68 : pegSize * 0.40, height: isHintTarget ? pegSize * 0.68 : pegSize * 0.40)
                                            )
                                    } else {
                                        if isSel {
                                            Circle()
                                                .strokeBorder(PasaCowrieDesignTokens.accentGold, style: StrokeStyle(lineWidth: 2, dash: [3, 3]))
                                                .frame(width: pegSize + 8, height: pegSize + 8)
                                        }
                                        PasaCowrieTopDownPeg(
                                            label: owner == 1 ? playerPegLabel : aiPegLabel,
                                            tint: owner == 1 ? PasaCowrieDesignTokens.accentGold : PasaCowrieDesignTokens.accentBrandLight,
                                            size: pegSize
                                        )
                                    }
                                    if isHintTarget {
                                        Image(systemName: "arrow.down.circle.fill")
                                            .font(.system(size: max(12, pegSize * 0.42), weight: .bold))
                                            .foregroundStyle(.green)
                                            .background(Circle().fill(.white).padding(2))
                                            .offset(y: -pegSize * 0.44)
                                    }
                                }
                                .frame(width: hitSize, height: hitSize)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .disabled(solved || isLost)
                            .accessibilityLabel(owner == 0 ? "Empty point \(node.id + 1)" : "\(owner == 1 ? "Your" : "Opponent") piece at point \(node.id + 1)")
                            .accessibilityValue(isHintTarget ? "Suggested move destination" : (isSel ? "Selected" : ""))
                            .accessibilityHint(isSel ? "Tap an adjacent empty point to move this piece." : (owner == 1 ? "Select this piece, then tap an adjacent empty point." : (owner == 0 ? "Tap here after selecting one of your pieces." : "Opponent piece.")))
                            .accessibilityIdentifier("graph-node-\(node.id)")
                            .position(x: node.x * w, y: node.y * h)
                        }

                        if let fromID = hintFromNode, let toID = hintToNode,
                           let p1 = spec.nodes.first(where: { $0.id == fromID }),
                           let p2 = spec.nodes.first(where: { $0.id == toID }) {
                            Path { path in
                                path.move(to: CGPoint(x: p1.x * w, y: p1.y * h))
                                path.addLine(to: CGPoint(x: p2.x * w, y: p2.y * h))
                            }
                            .stroke(Color.green, style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [6, 4]))
                            .allowsHitTesting(false)
                        }
                    }
                }
                .allowsHitTesting(!solved && !isLost)
                .contentShape(Rectangle())
                .clipped()
                .zIndex(0)
                .vargaResponsiveBoard(maxWidth: 640, minimumWidth: 360)
                .padding(8)
                .varga3DBoard()
                .padding(.horizontal, 10)
                .vargaBoardWidth(maxWidth: 840)
                PasaCowrieGameplayActionRow {
                    Button("Reset") {
                        owners = spec.initialOwners; dropReserve = spec.initialDropReserve
                        selectedNode = nil; forcedCaptureNode = nil; hintFromNode = nil; hintToNode = nil
                        playerCaptures = 0; aiCaptures = 0; nonCapturePlies = 0
                        mistakes = 0; hintsUsed = 0; solved = false; isLost = false; hasRecorded = false
                        startDate = Date(); frozenSecs = nil; status = "Board reset."
                    }.buttonStyle(PasaCowrieSecondaryButtonStyle())

                    Button("Hint (\(maxHints - hintsUsed))") {
                        applyHint()
                    }
                    .disabled(hintsUsed >= maxHints || solved || isLost)
                    .buttonStyle(PasaCowrieSecondaryButtonStyle())

                    if let onNewGame {
                        Spacer(minLength: 0)
                        Button("New", action: onNewGame)
                            .buttonStyle(PasaCowrieSecondaryButtonStyle())
                    }
                }
            }
            .padding(.bottom, 96)
        }
    }

    private func areAdjacent(_ a: Int, _ b: Int) -> Bool {
        spec.edges.contains { ($0.0 == a && $0.1 == b) || ($0.0 == b && $0.1 == a) }
    }

    private func tapNode(_ id: Int) {
        guard !solved && !isLost else { return }
        hintFromNode = nil
        hintToNode = nil

        // Drop phase for Hunt games (Aadu Puli Aattam, Bagh-Bandhi, Kaooa)
        if dropReserve > 0 {
            guard owners[id] == 0 else { recordMistake("Point \(id + 1) is already occupied."); return }
            owners[id] = 1
            dropReserve -= 1
            performAITurn()
            return
        }

        if let forcedCaptureNode, selectedNode == nil { selectedNode = forcedCaptureNode }
        guard let src = selectedNode else {
            if owners[id] == 1 { selectedNode = id; status = "Selected piece at point \(id + 1)." } else { recordMistake("Select one of your Gold pieces first.") }
            return
        }
        if src == id {
            if forcedCaptureNode == nil { selectedNode = nil }
            return
        }
        guard owners[id] == 0 else {
            if forcedCaptureNode != nil { selectedNode = src }
            recordMistake("Destination point must be empty.")
            return
        }

        if !spec.isHuntGame,
           let jmp = spec.jumps.first(where: { $0.from == src && $0.to == id && owners[$0.over] == 2 }) {
            owners[src] = 0; owners[jmp.over] = 0; owners[id] = 1
            selectedNode = nil
            forcedCaptureNode = nil
            playerCaptures += 1
            nonCapturePlies = 0
            status = "Captured AI piece!"
            if checkWinOrLossAfterPlayer() { return }
            if allowsCaptureChains,
               GraphWarAI.chooseMove(spec: spec, owners: owners, level: level, forcedFrom: id, stage: stage) != nil {
                forcedCaptureNode = id
                selectedNode = id
                status = "Capture chain — jump again from point \(id + 1)."
                return
            }
            performAITurn()
        } else if areAdjacent(src, id) {
            guard forcedCaptureNode == nil else {
                selectedNode = src
                recordMistake("A capture chain must continue with another jump.")
                return
            }
            selectedNode = nil
            owners[src] = 0; owners[id] = 1
            nonCapturePlies += 1
            if checkWinOrLossAfterPlayer() { return }
            performAITurn()
        } else {
            if forcedCaptureNode != nil { selectedNode = src }
            recordMistake("Illegal move: must move 1 step along a line or leap an adjacent enemy.")
        }
    }

    private func checkWinOrLossAfterPlayer() -> Bool {
        if entry.id == "tant_fant" {
            let lines = [[0, 1, 2], [3, 4, 5], [6, 7, 8], [0, 3, 6], [1, 4, 7], [2, 5, 8], [0, 4, 8], [2, 4, 6]]
            if lines.contains(where: { $0 != [6, 7, 8] && $0.allSatisfy { owners[$0] == 1 } }) {
                markOutcome(won: true, msg: "3-in-a-row alignment! Win recorded.")
                return true
            }
        } else if spec.isHuntGame {
            let aiNodes = owners.indices.filter { owners[$0] == 2 }
            let canAIJump = spec.jumps.contains { owners[$0.from] == 2 && owners[$0.over] == 1 && owners[$0.to] == 0 }
            let canAIStep = aiNodes.contains { u in spec.edges.contains { ($0.0 == u && owners[$0.1] == 0) || ($0.1 == u && owners[$0.0] == 0) } }
            if !canAIJump && !canAIStep {
                markOutcome(won: true, msg: "Tigers/Vulture trapped! Win recorded.")
                return true
            }
        } else if !owners.contains(2) {
            markOutcome(won: true, msg: "All opposing war pieces captured! Win recorded.")
            return true
        } else if nonCapturePlies >= 20 && owners.filter({ $0 == 1 }).count == 1 && owners.filter({ $0 == 2 }).count == 1 {
            markOutcome(won: true, msg: "20-ply 1v1 stalemate resolved cleanly.")
            return true
        }
        return false
    }

    private func performAITurn() {
        guard !solved && !isLost else { return }
        guard var move = GraphWarAI.chooseMove(spec: spec, owners: owners, level: level, stage: stage) else {
            markOutcome(won: true, msg: spec.isHuntGame ? "AI immobilized! Win recorded." : "AI has no legal moves! Win recorded.")
            return
        }
        while true {
            let mayContinueCapture = allowsCaptureChains && move.capturedNode != nil
            if applyAIMove(move) { return }
            guard mayContinueCapture,
                  let nextMove = GraphWarAI.chooseMove(spec: spec, owners: owners, level: level, forcedFrom: move.to, stage: stage) else { break }
            move = nextMove
        }
        status = dropReserve > 0 ? "AI moved. Tap an empty point to drop (\(dropReserve) left)." : "AI moved. Your turn."
        if dropReserve == 0 && !hasPlayerGraphMove() {
            markOutcome(won: false, msg: "You have no legal moves left! Loss recorded.")
        }
    }

    private func applyAIMove(_ move: GraphWarAIMove) -> Bool {
        owners[move.from] = 0
        owners[move.to] = 2
        if let captured = move.capturedNode {
            owners[captured] = 0
            aiCaptures += 1
            nonCapturePlies = 0
        } else {
            nonCapturePlies += 1
        }
        if spec.isHuntGame && aiCaptures >= spec.captureTargetToWin {
            markOutcome(won: false, msg: "AI reached \(spec.captureTargetToWin) captures. Loss recorded.")
            return true
        }
        if !spec.isHuntGame && !owners.contains(1) {
            markOutcome(won: false, msg: "All your pieces were captured. Loss recorded.")
            return true
        }
        if entry.id == "tant_fant" {
            let lines = [[0, 1, 2], [3, 4, 5], [6, 7, 8], [0, 3, 6], [1, 4, 7], [2, 5, 8], [0, 4, 8], [2, 4, 6]]
            if lines.contains(where: { $0 != [0, 1, 2] && $0.allSatisfy { owners[$0] == 2 } }) {
                markOutcome(won: false, msg: "AI formed 3-in-a-row! Loss recorded.")
                return true
            }
        }
        return false
    }

    private func hasPlayerGraphMove() -> Bool {
        if !spec.isHuntGame && owners.indices.contains(where: { idx in spec.jumps.contains { $0.from == idx && owners[idx] == 1 && owners[$0.over] == 2 && owners[$0.to] == 0 } }) {
            return true
        }
        for u in owners.indices where owners[u] == 1 {
            if spec.edges.contains(where: { ($0.0 == u && owners[$0.1] == 0) || ($0.1 == u && owners[$0.0] == 0) }) {
                return true
            }
        }
        return false
    }

    private func applyHint() {
        guard !solved && !isLost && hintsUsed < maxHints else { return }
        hintsUsed += 1
        if hintsUsed >= maxHints {
            markOutcome(won: false, msg: "Game Over — 5/5 hints used. Loss recorded.")
            return
        }
        if dropReserve > 0, let empty = owners.firstIndex(of: 0) {
            hintFromNode = nil
            hintToNode = empty
            status = "Hint: tap green pointer at point \(empty + 1) to drop (\(maxHints - hintsUsed) left)."
            return
        }
        if let forcedCaptureNode,
           let jump = spec.jumps.first(where: { $0.from == forcedCaptureNode && owners[$0.over] == 2 && owners[$0.to] == 0 }) {
            selectedNode = forcedCaptureNode
            hintFromNode = forcedCaptureNode
            hintToNode = jump.to
            status = "Hint: continue the capture chain from point \(forcedCaptureNode + 1) to \(jump.to + 1)."
            return
        }
        if !spec.isHuntGame,
           let jmp = spec.jumps.first(where: { owners[$0.from] == 1 && owners[$0.over] == 2 && owners[$0.to] == 0 }) {
            selectedNode = jmp.from
            hintFromNode = jmp.from
            hintToNode = jmp.to
            status = "Hint: leap from \(jmp.from + 1) to green pointer \(jmp.to + 1) (\(maxHints - hintsUsed) left)."
            return
        }
        for u in owners.indices where owners[u] == 1 {
            for (a, b) in spec.edges {
                let t = a == u ? b : (b == u ? a : -1)
                if t != -1 && owners[t] == 0 {
                    selectedNode = u
                    hintFromNode = u
                    hintToNode = t
                    status = "Hint: move from \(u + 1) to green pointer \(t + 1) (\(maxHints - hintsUsed) left)."
                    return
                }
            }
        }
    }

    private func markOutcome(won: Bool, msg: String) {
        if won { solved = true } else { isLost = true }
        if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(won, s) }
        status = msg
    }

    private func recordMistake(_ reason: String) {
        mistakes += 1
        if mistakes >= maxMistakes {
            markOutcome(won: false, msg: "Game Over — 5/5 mistakes reached. Loss recorded.")
        } else {
            status = "\(reason) (Mistake \(mistakes)/\(maxMistakes))"
        }
    }
}

// MARK: - 2. 8x8 Chaturanga & Ashtapada Board
public struct ChaturangaBoardView: View {
    public let entry: IndianGameEntry
    public let spec: Board8x8Spec
    public let level: DifficultyLevel
    public let stage: Int
    public let onComplete: ((Bool, Int) -> Void)?
    public let onNewGame: (() -> Void)?

    @State private var board: [[ChaturangaPiece?]]
    @State private var selected: (Int, Int)?
    @State private var hintTarget: (Int, Int)?
    @State private var playerPos = 0
    @State private var aiPos = 0
    @State private var lastCowrie = 0
    @State private var mistakes = 0
    @State private var hintsUsed = 0
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecorded = false
    @State private var status = "Play classical 8×8 Ashtapada rules."
    @State private var startDate = Date()
    @State private var frozenSecs: Int?
    private let maxHints = 5
    private let maxMistakes = 5

    public init(entry: IndianGameEntry, spec: Board8x8Spec, level: DifficultyLevel = .beginner, stage: Int = 1, onNewGame: (() -> Void)? = nil, onComplete: ((Bool, Int) -> Void)? = nil) {
        self.entry = entry
        self.spec = spec
        self.level = level
        self.stage = IndianGameStageProfile(stage: stage).stage
        self.onNewGame = onNewGame
        self.onComplete = onComplete
        _board = State(initialValue: spec.initialBoard)
    }

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    @Environment(\.pasaCowrieAvailableBoardWidth) private var availableBoardWidth
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @AppStorage("varga_board_theme") private var themeRaw: String = PasaCowrieBoardTheme.marble.rawValue
    private var activeTheme: PasaCowrieBoardTheme { PasaCowrieBoardTheme(rawValue: themeRaw) ?? .marble }
    private var boardSide: CGFloat {
#if canImport(UIKit)
        let fallbackWidth: CGFloat = UIDevice.current.userInterfaceIdiom == .pad ? 600 : 352
#else
        let fallbackWidth: CGFloat = 352
#endif
        return min(640, max(352, availableBoardWidth > 0 ? availableBoardWidth : fallbackWidth))
    }

    private func elapsedNow() -> Int { frozenSecs ?? max(0, Int(Date().timeIntervalSince(startDate))) }

    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                PasaCowrieGameplayHeader(
                    startDate: startDate,
                    isPaused: frozenSecs != nil,
                    frozenSeconds: frozenSecs,
                    mistakes: mistakes,
                    maxMistakes: maxMistakes,
                    status: status,
                    statusKind: solved ? .victory : (isLost ? .defeat : .message)
                ) {
                    if entry.id == "ashtapada" {
                        HStack(spacing: 12) {
                            Image("InGame_Cowrie")
                                .resizable().scaledToFit().frame(width: 44, height: 44)
                            VStack(alignment: .leading) {
                                Text("Spiral Progress: You \(playerPos)/64 • AI \(aiPos)/64").font(.caption.bold())
                                Text("Last Cowrie Throw: \(lastCowrie == 0 ? "-" : "\(lastCowrie)")").font(.caption2).foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                    } else {
                        HStack {
                            Label("Gold: \(board.flatMap { $0 }.compactMap { $0 }.filter { $0.isGold }.count)", systemImage: "person.fill")
                            Spacer()
                            Label("Sapphire: \(board.flatMap { $0 }.compactMap { $0 }.filter { !$0.isGold }.count)", systemImage: "cpu")
                        }
                        .font(.caption.monospacedDigit().bold())
                    }
                }

                ZStack {
                    Canvas { ctx, size in
                        let isDark = colorScheme == .dark
                        let dash = StrokeStyle(lineWidth: 1.15, lineCap: .round, dash: [3.5, 3.0])
                        let grooveColor = isDark ? Color.black.opacity(0.40) : Color.white.opacity(0.38)
                        let gridColor = activeTheme.inlayLineColor(isDark: isDark, highContrast: accessibilityContrast == .increased)
                        for i in 1..<8 {
                            let x = size.width * CGFloat(i) / 8.0
                            let y = size.height * CGFloat(i) / 8.0
                            var vGroove = Path(); vGroove.move(to: CGPoint(x: x + 0.6, y: 0)); vGroove.addLine(to: CGPoint(x: x + 0.6, y: size.height))
                            ctx.stroke(vGroove, with: .color(grooveColor), style: dash)
                            var vPath = Path(); vPath.move(to: CGPoint(x: x, y: 0)); vPath.addLine(to: CGPoint(x: x, y: size.height))
                            ctx.stroke(vPath, with: .color(gridColor), style: dash)
                            var hGroove = Path(); hGroove.move(to: CGPoint(x: 0, y: y + 0.6)); hGroove.addLine(to: CGPoint(x: size.width, y: y + 0.6))
                            ctx.stroke(hGroove, with: .color(grooveColor), style: dash)
                            var hPath = Path(); hPath.move(to: CGPoint(x: 0, y: y)); hPath.addLine(to: CGPoint(x: size.width, y: y))
                            ctx.stroke(hPath, with: .color(gridColor), style: dash)
                        }
                    }
                    .drawingGroup(opaque: false)
                    .allowsHitTesting(false)

                    VStack(spacing: 0) {
                        ForEach(0..<8, id: \.self) { r in
                            HStack(spacing: 0) {
                                ForEach(0..<8, id: \.self) { c in
                                    let cellSide = boardSide / 8
                                    let isCastle = spec.castleCoords.contains { $0 == (r, c) }
                                    let isSel = selected.map { $0 == (r, c) } ?? false
                                    let isHintTarget = hintTarget.map { $0 == (r, c) } ?? false
                                    let piece = board[r][c]
                                    let isLegalDestination = !solved && !isLost && (selected.map {
                                        ChaturangaEngine.isLegalMove(on: board, from: $0, to: (r, c))
                                    } ?? false)
                                    Button {
                                        if entry.id == "chaturanga" { tapChaturanga(r, c) }
                                    } label: {
                                        ZStack {
                                            Rectangle()
                                                .fill(
                                                    isHintTarget
                                                    ? Color.green.opacity(0.32)
                                                    : (isSel
                                                       ? PasaCowrieDesignTokens.accentGold.opacity(0.28)
                                                       : (isLegalDestination
                                                          ? Color.green.opacity(0.22)
                                                          : (isCastle
                                                             ? PasaCowrieDesignTokens.accentGold.opacity(0.11)
                                                             : ((r + c).isMultiple(of: 2) ? Color.clear : PasaCowrieDesignTokens.accentBrandLight.opacity(0.08)))))
                                                )
                                            if let p = piece {
                                                GeometryReader { cell in
                                                    PasaCowrieTopDownPeg(
                                                        label: chaturangaPegLabel(for: p),
                                                        tint: p.isGold ? PasaCowrieDesignTokens.accentGold : PasaCowrieDesignTokens.accentBrandLight,
                                                        size: min(cell.size.width, cell.size.height) * chaturangaPegScale(for: p)
                                                    )
                                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                                }
                                                .allowsHitTesting(false)
                                            } else if isCastle {
                                                Text("✕")
                                                    .font(.caption2)
                                                    .foregroundStyle(PasaCowrieDesignTokens.accentGold.opacity(0.55))
                                            }
                                            if isSel {
                                                RoundedRectangle(cornerRadius: 4)
                                                    .strokeBorder(PasaCowrieDesignTokens.accentGold, style: StrokeStyle(lineWidth: 1.8, dash: [3, 2]))
                                                    .padding(1.5)
                                            }
                                            if isHintTarget {
                                                RoundedRectangle(cornerRadius: 4)
                                                    .strokeBorder(Color.green, lineWidth: 2.2)
                                                    .padding(1.5)
                                                Image(systemName: "arrow.down.circle.fill")
                                                    .font(.system(size: 16, weight: .bold))
                                                    .foregroundStyle(.green)
                                                    .background(Circle().fill(.white).padding(2))
                                            }
                                            if isLegalDestination && !isHintTarget {
                                                if piece == nil {
                                                    Circle()
                                                        .fill(Color.green)
                                                        .frame(width: max(10, cellSide * 0.22), height: max(10, cellSide * 0.22))
                                                } else {
                                                    Circle()
                                                        .strokeBorder(Color.orange, lineWidth: 2.5)
                                                        .padding(cellSide * 0.12)
                                                    Image(systemName: "xmark")
                                                        .font(.system(size: max(9, cellSide * 0.22), weight: .bold))
                                                        .foregroundStyle(Color.orange)
                                                }
                                            }
                                        }
                                        .frame(width: cellSide, height: cellSide)
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                    .frame(width: cellSide, height: cellSide)
                                    .contentShape(Rectangle())
                                    .disabled(entry.id != "chaturanga" || solved || isLost)
                                    .accessibilityLabel(chaturangaSquareAccessibilityLabel(piece: piece, row: r, column: c))
                                    .accessibilityIdentifier("chaturanga-square-\(r)-\(c)")
                                    .accessibilityValue(isHintTarget ? "Hint destination" : (isLegalDestination ? "Legal move destination" : (isSel ? "Selected square" : "")))
                                    .accessibilityHint(entry.id != "chaturanga" ? "" : (isLegalDestination ? "Tap to move the selected piece here." : (piece?.isGold == true ? "Select this Gold piece to see its legal moves." : "Select a Gold piece, then tap a highlighted legal destination.")))
                                }
                            }
                        }
                    }
                    .zIndex(1)
                }
                .frame(width: boardSide, height: boardSide)
                .vargaResponsiveBoard(maxWidth: 640, minimumWidth: 352)
                .padding(4).varga3DBoard().padding(.horizontal, 10).vargaBoardWidth(maxWidth: 840)

                PasaCowrieGameplayActionRow {
                    Button("Reset") {
                        board = spec.initialBoard; selected = nil; hintTarget = nil; playerPos = 0; aiPos = 0
                        mistakes = 0; hintsUsed = 0; solved = false; isLost = false; hasRecorded = false
                        startDate = Date(); frozenSecs = nil; status = "Reset."
                    }.buttonStyle(PasaCowrieSecondaryButtonStyle())

                    Button("Hint (\(maxHints - hintsUsed))") {
                        applyChaturangaHint()
                    }
                    .disabled(hintsUsed >= maxHints || solved || isLost)
                    .buttonStyle(PasaCowrieSecondaryButtonStyle())
                    if entry.id == "ashtapada" {
                        Button("Throw Cowries") { throwAshtapada() }
                            .buttonStyle(PasaCowriePrimaryButtonStyle())
                            .disabled(solved || isLost)
                    }
                    if let onNewGame {
                        Spacer(minLength: 0)
                        Button("New", action: onNewGame)
                            .buttonStyle(PasaCowrieSecondaryButtonStyle())
                    }
                }
            }
            .padding(.bottom, 96)
        }
    }

    private func throwAshtapada() {
        guard !solved && !isLost else { return }
        let roll = Int.random(in: 1...4)
        lastCowrie = roll
        if playerPos + roll <= 64 { playerPos += roll }
        if playerPos == 64 {
            solved = true
            if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(true, s) }
            status = "Reached center of Ashtapada! Win recorded."
            return
        }
        let aiRoll = Int.random(in: 1...4)
        if aiPos + aiRoll <= 64 { aiPos += aiRoll }
        if aiPos == 64 {
            isLost = true
            if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(false, s) }
            status = "AI reached center first. Loss recorded."
            return
        }
        status = "Rolled \(roll) on 4 cowries."
    }

    private func tapChaturanga(_ r: Int, _ c: Int) {
        guard !solved && !isLost else { return }
        hintTarget = nil
        if let tappedPiece = board[r][c], tappedPiece.isGold {
            if selected.map({ $0 == (r, c) }) == true {
                selected = nil
                status = "Selection cleared."
            } else {
                selected = (r, c)
                let moveCount = ChaturangaEngine.legalDestinations(on: board, from: (r, c)).count
                status = moveCount > 0
                    ? "Selected \(tappedPiece.kind.rawValue). \(moveCount) legal moves highlighted."
                    : "Selected \(tappedPiece.kind.rawValue). No legal moves from this square yet; it is blocked by friendly pieces."
            }
            return
        }

        guard let sel = selected else {
            status = board[r][c]?.isGold == false
                ? "Sapphire pieces are AI-controlled. Select a Gold piece to move."
                : "Select a Gold piece to move."
            return
        }
        guard let piece = board[sel.0][sel.1] else { return }

        guard ChaturangaEngine.isLegalMove(on: board, from: sel, to: (r, c)) else {
            recordMistake("Illegal \(piece.kind.rawValue) move.")
            return
        }

        selected = nil
        let capturedRaja = board[r][c]?.kind == .raja
        board[sel.0][sel.1] = nil
        board[r][c] = (piece.kind == .padati && r == 0) ? ChaturangaPiece(kind: .mantri, isGold: true) : piece
        if capturedRaja {
            solved = true
            if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(true, s) }
            status = "Captured enemy Raja! Victory recorded."
            return
        }
        if isBareKing(isGold: false) {
            solved = true
            if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(true, s) }
            status = "Enemy reduced to bare Raja! Victory recorded."
            return
        }
        performChaturangaAI()
    }

    private func isBareKing(isGold: Bool) -> Bool {
        var count = 0
        for r in 0..<8 {
            for c in 0..<8 {
                if let p = board[r][c], p.isGold == isGold { count += 1 }
            }
        }
        return count == 1
    }

    private func pieceValue(_ kind: ChaturangaPiece.Kind) -> Int {
        switch kind {
        case .raja: 100
        case .ratha: 9
        case .mantri: 5
        case .ashva: 4
        case .gaja: 3
        case .padati: 1
        }
    }

    private func performChaturangaAI() {
        var bestMove: (from: (Int, Int), to: (Int, Int), score: Int)?
        for ar in 0..<8 {
            for ac in 0..<8 {
                guard let ap = board[ar][ac], !ap.isGold else { continue }
                for tr in 0..<8 {
                    for tc in 0..<8 {
                        guard ChaturangaEngine.isLegalMove(on: board, from: (ar, ac), to: (tr, tc)) else { continue }
                        let stageProfile = IndianGameStageProfile(stage: stage)
                        let effectiveDifficulty = stageProfile.effectiveDifficulty(for: level)
                        let difficultyBoost = switch effectiveDifficulty {
                        case .beginner: 0
                        case .intermediate: 2
                        case .expert: 4
                        }
                        let capScore = board[tr][tc].map { pieceValue($0.kind) * (9 + stageProfile.stage + difficultyBoost) } ?? 0
                        let advanceScore = (tr - ar)
                        let score = capScore + advanceScore * (1 + stageProfile.strategyTier)
                        if bestMove == nil || score > bestMove!.score {
                            bestMove = ((ar, ac), (tr, tc), score)
                        }
                    }
                }
            }
        }
        guard let move = bestMove else {
            solved = true
            if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(true, s) }
            status = "AI has no legal moves! Victory recorded."
            return
        }
        let capturedGoldRaja = board[move.to.0][move.to.1]?.kind == .raja
        let movedPiece = board[move.from.0][move.from.1]!
        board[move.from.0][move.from.1] = nil
        board[move.to.0][move.to.1] = (movedPiece.kind == .padati && move.to.0 == 7) ? ChaturangaPiece(kind: .mantri, isGold: false) : movedPiece
        if capturedGoldRaja {
            isLost = true
            if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(false, s) }
            status = "AI captured your Raja! Loss recorded."
        } else if isBareKing(isGold: true) {
            isLost = true
            if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(false, s) }
            status = "Reduced to bare Raja! Loss recorded."
        } else if !hasAnyChaturangaMove(isGold: true) {
            isLost = true
            if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(false, s) }
            status = "Stalemate — no legal moves! Loss recorded."
        } else {
            status = "Moved. AI replied."
        }
    }

    private func hasAnyChaturangaMove(isGold: Bool) -> Bool {
        for r in 0..<8 {
            for c in 0..<8 {
                guard let p = board[r][c], p.isGold == isGold else { continue }
                for tr in 0..<8 {
                    for tc in 0..<8 where ChaturangaEngine.isLegalMove(on: board, from: (r, c), to: (tr, tc)) {
                        return true
                    }
                }
            }
        }
        return false
    }

    private func applyChaturangaHint() {
        guard hintsUsed < maxHints && !solved && !isLost else { return }
        guard let move = ChaturangaEngine.hintMove(on: board, forGold: true, preferredFrom: selected) else {
            status = "No legal Gold moves are available."
            return
        }
        hintsUsed += 1
        if hintsUsed >= maxHints {
            isLost = true
            if !hasRecorded {
                hasRecorded = true
                let secs = elapsedNow()
                frozenSecs = secs
                onComplete?(false, secs)
            }
            status = "Game Over — 5/5 hints used. Loss recorded."
            return
        }
        guard let piece = board[move.from.0][move.from.1] else { return }
        selected = move.from
        hintTarget = move.to
        status = "Hint: move your \(piece.kind.rawValue) from (\(move.from.0 + 1), \(move.from.1 + 1)) to the green marker (\(move.to.0 + 1), \(move.to.1 + 1)). (\(maxHints - hintsUsed) left)"
    }

    private func chaturangaSquareAccessibilityLabel(piece: ChaturangaPiece?, row: Int, column: Int) -> String {
        guard let piece else { return "Empty square \(row + 1), \(column + 1)" }
        let side = piece.isGold ? "Gold" : "Sapphire"
        return "\(side) \(piece.kind.rawValue), square \(row + 1), \(column + 1)"
    }

    private func chaturangaPegLabel(for piece: ChaturangaPiece) -> String {
        switch piece.kind {
        case .raja: "K"
        case .mantri: "M"
        case .gaja: "E"
        case .ashva: "H"
        case .ratha: "R"
        case .padati: "P"
        }
    }

    /// Proportional piece scales relative to cell size: Raja (King) largest, Padati (Pawn) 1/2 of 0.84.
    private func chaturangaPegScale(for piece: ChaturangaPiece) -> CGFloat {
        switch piece.kind {
        case .raja: 0.90
        case .mantri: 0.80
        case .gaja: 0.70
        case .ashva: 0.62
        case .ratha: 0.55
        case .padati: 0.42
        }
    }

    private func recordMistake(_ msg: String) {
        mistakes += 1
        if mistakes >= maxMistakes {
            isLost = true
            if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(false, s) }
            status = "Game Over — 5/5 mistakes reached."
        } else {
            status = "\(msg) (Mistake \(mistakes)/\(maxMistakes))"
        }
    }
}

// MARK: - 3. Cross-Circle Cowrie Race & Gyan Chauper Board
public struct CowrieRaceBoardView: View {
    public let entry: IndianGameEntry
    public let spec: RaceBoardSpec
    public let level: DifficultyLevel
    public let stage: Int
    public let onComplete: ((Bool, Int) -> Void)?
    public let onNewGame: (() -> Void)?

    @State private var playerPositions: [Int]
    @State private var aiPositions: [Int]
    @State private var selectedPlayerPiece = 0
    @State private var lastRoll = "-"
    @State private var lastCowrieFaces: [Bool]?
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecorded = false
    @State private var status: String
    @State private var startDate = Date()
    @State private var frozenSecs: Int?

    public init(entry: IndianGameEntry, spec: RaceBoardSpec, level: DifficultyLevel = .beginner, stage: Int = 1, onNewGame: (() -> Void)? = nil, onComplete: ((Bool, Int) -> Void)? = nil) {
        self.entry = entry; self.spec = spec; self.onNewGame = onNewGame; self.onComplete = onComplete
        self.level = level
        self.stage = IndianGameStageProfile(stage: stage).stage
        let startingPositions = Self.initialPositions(for: entry.id, maximumPieces: spec.pawnCount, stage: stage)
        _playerPositions = State(initialValue: startingPositions)
        _aiPositions = State(initialValue: startingPositions)
        _status = State(initialValue: entry.id == "pachisi"
            ? "Throw 6, 10, or 25 to leave Charkoni."
            : (entry.id == "gyan_chauper"
                ? "Throw cowries to advance toward Moksha (square 100)."
                : "Throw cowries/dice to advance."))
    }

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @AppStorage("varga_board_theme") private var themeRaw: String = PasaCowrieBoardTheme.marble.rawValue
    private var activeTheme: PasaCowrieBoardTheme { PasaCowrieBoardTheme(rawValue: themeRaw) ?? .marble }
    private var startingPosition: Int { Self.startingPosition(for: entry.id) }
    private var stageProfile: IndianGameStageProfile { IndianGameStageProfile(stage: stage) }
    private var aiStrategyTier: Int { stageProfile.strategyTier(for: level) }
    private var playerPos: Int { playerPositions.max() ?? startingPosition }
    private var aiPos: Int { aiPositions.max() ?? startingPosition }
    private var statCowrieSize: CGSize {
        horizontalSizeClass == .regular
            ? CGSize(width: 30, height: 38)
            : CGSize(width: 24, height: 31)
    }

    static func startingPosition(for gameID: String) -> Int {
        gameID == "pachisi" ? 0 : 1
    }

    static func initialPositions(for gameID: String, maximumPieces: Int, stage: Int) -> [Int] {
        let count = IndianGameStageProfile(stage: stage).opponentPieceCount(maximum: maximumPieces)
        return Array(repeating: startingPosition(for: gameID), count: count)
    }

    private func elapsedNow() -> Int { frozenSecs ?? max(0, Int(Date().timeIntervalSince(startDate))) }

    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                PasaCowrieGameplayHeader(
                    startDate: startDate,
                    isPaused: frozenSecs != nil,
                    frozenSeconds: frozenSecs,
                    status: status,
                    statusKind: solved ? .victory : (isLost ? .defeat : .message)
                ) {
                    HStack(alignment: .center, spacing: 10) {
                        Image("InGame_Cowrie")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 48, height: 48)
                            .vargaAssetTheme(isPlayer: true)
                            .shadow(color: .black.opacity(0.25), radius: 2.5, x: 0, y: 1.5)

                        VStack(alignment: .leading, spacing: 3) {
                            Text("You: \(playerPos)/\(spec.trackLength) • AI: \(aiPos)/\(spec.trackLength)")
                                .font(.caption.bold())

                            if playerPositions.count > 1 {
                                Menu("Pawn \(selectedPlayerPiece + 1) · sq \(playerPositions[selectedPlayerPiece])") {
                                    ForEach(playerPositions.indices, id: \.self) { pieceIndex in
                                        Button("Pawn \(pieceIndex + 1) · sq \(playerPositions[pieceIndex])") {
                                            selectedPlayerPiece = pieceIndex
                                        }
                                    }
                                }
                                .font(.caption2.weight(.semibold))
                                .frame(minHeight: PasaCowrieDesignTokens.minTapTarget)
                                .accessibilityLabel("Select your race pawn")
                                .accessibilityValue("Pawn \(selectedPlayerPiece + 1), square \(playerPositions[selectedPlayerPiece])")
                            } else {
                                Text(entry.id == "gyan_chauper" ? "Square \(playerPos) of 100 (Moksha)" : "Square \(playerPos)")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Spacer(minLength: 8)

                        // Right side: Prominently sized cowrie combination & result badge
                        if let lastCowrieFaces {
                            PasaCowrieThrowResultView(
                                faces: lastCowrieFaces,
                                result: lastRoll,
                                cowrieSize: statCowrieSize,
                                stacked: true
                            )
                        } else if entry.id == "pachisi" || entry.id == "gyan_chauper" {
                            // Initial placeholder state before first roll: show 6 ready cowries
                            VStack(alignment: .trailing, spacing: 3) {
                                Text("Ready to Roll")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 2)
                                    .background(Color.secondary.opacity(0.12), in: Capsule())

                                HStack(spacing: 2) {
                                    ForEach(0..<6, id: \.self) { _ in
                                        Image("InGame_Cowrie")
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: statCowrieSize.width, height: statCowrieSize.height)
                                            .opacity(0.38)
                                    }
                                }
                            }
                            .accessibilityLabel("Cowries ready to roll")
                        } else {
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("Last Throw")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 2)
                                    .background(Color.secondary.opacity(0.12), in: Capsule())
                                Text(lastRoll)
                                    .font(.subheadline.monospacedDigit().weight(.bold))
                                    .foregroundStyle(.primary)
                            }
                        }
                    }
                }

                if entry.id == "gyan_chauper" {
                    gyanChauperBoard
                } else {
                    cruciformRaceBoard
                }

                PasaCowrieGameplayActionRow {
                    Button("Reset") {
                        playerPositions = Self.initialPositions(for: entry.id, maximumPieces: spec.pawnCount, stage: stage)
                        aiPositions = playerPositions
                        selectedPlayerPiece = 0
                        lastRoll = "-"
                        lastCowrieFaces = nil
                        solved = false; isLost = false; hasRecorded = false
                        startDate = Date(); frozenSecs = nil
                        status = entry.id == "pachisi"
                            ? "Board reset. Throw 6, 10, or 25 to leave Charkoni."
                            : (entry.id == "gyan_chauper"
                                ? "Board reset. Throw cowries to advance toward Moksha."
                                : "Board reset. Throw cowries/dice to begin.")
                    }.buttonStyle(PasaCowrieSecondaryButtonStyle())
                    Button("Roll") { rollTurn() }
                        .buttonStyle(PasaCowriePrimaryButtonStyle())
                        .disabled(solved || isLost)
                    if let onNewGame {
                        Spacer(minLength: 0)
                        Button("New", action: onNewGame)
                            .buttonStyle(PasaCowrieSecondaryButtonStyle())
                    }
                }
            }
            .padding(.bottom, 96)
        }
    }

    private func gyanCenter(for square: Int, in size: CGSize) -> CGPoint {
        let clamped = max(1, min(100, square))
        let zeroIdx = clamped - 1
        let rowFromBottom = zeroIdx / 10
        let colInRow = zeroIdx % 10
        let col = rowFromBottom.isMultiple(of: 2) ? colInRow : (9 - colInRow)
        let row = 9 - rowFromBottom
        let cw = size.width / 10.0
        let ch = size.height / 10.0
        return CGPoint(x: (CGFloat(col) + 0.5) * cw, y: (CGFloat(row) + 0.5) * ch)
    }

    private var gyanChauperBoard: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                VStack(spacing: 0) {
                    ForEach(0..<10, id: \.self) { row in
                        let rowFromBottom = 9 - row
                        HStack(spacing: 0) {
                            ForEach(0..<10, id: \.self) { col in
                                let colInRow = rowFromBottom.isMultiple(of: 2) ? col : (9 - col)
                                let sq = rowFromBottom * 10 + colInRow + 1
                                let isLadderStart = spec.ladders[sq] != nil
                                let isSnakeStart = spec.snakes[sq] != nil
                                ZStack(alignment: .topLeading) {
                                    Rectangle()
                                        .fill(
                                            sq == 100
                                            ? PasaCowrieDesignTokens.accentGold.opacity(0.24)
                                            : (isLadderStart
                                               ? PasaCowrieDesignTokens.accentGold.opacity(0.11)
                                               : (isSnakeStart
                                                  ? Color.red.opacity(0.10)
                                                  : ((row + col).isMultiple(of: 2) ? Color.clear : PasaCowrieDesignTokens.accentBrandLight.opacity(0.06))))
                                        )
                                    Text("\(sq)")
                                        .font(.system(.caption2, design: .monospaced).weight(.semibold))
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.7)
                                        .padding(2)
                                }
                                .frame(width: size.width / 10, height: size.height / 10)
                            }
                        }
                    }
                }

                Canvas { ctx, canvasSize in
                    let isDark = colorScheme == .dark
                    let groove = isDark ? Color.black.opacity(0.40) : Color.white.opacity(0.40)
                    let dash = StrokeStyle(lineWidth: 1.0, lineCap: .round, dash: [3, 3])
                    let gridColor = activeTheme.inlayLineColor(isDark: isDark, highContrast: accessibilityContrast == .increased)
                    for i in 1..<10 {
                        let x = canvasSize.width * CGFloat(i) / 10.0
                        let y = canvasSize.height * CGFloat(i) / 10.0
                        var vg = Path(); vg.move(to: CGPoint(x: x + 0.6, y: 0)); vg.addLine(to: CGPoint(x: x + 0.6, y: canvasSize.height))
                        ctx.stroke(vg, with: .color(groove), style: dash)
                        var vp = Path(); vp.move(to: CGPoint(x: x, y: 0)); vp.addLine(to: CGPoint(x: x, y: canvasSize.height))
                        ctx.stroke(vp, with: .color(gridColor), style: dash)
                        var hg = Path(); hg.move(to: CGPoint(x: 0, y: y + 0.6)); hg.addLine(to: CGPoint(x: canvasSize.width, y: y + 0.6))
                        ctx.stroke(hg, with: .color(groove), style: dash)
                        var hp = Path(); hp.move(to: CGPoint(x: 0, y: y)); hp.addLine(to: CGPoint(x: canvasSize.width, y: y))
                        ctx.stroke(hp, with: .color(gridColor), style: dash)
                    }
                    // Subtle dotted boustrophedon progression path (1 -> 100)
                    var navPath = Path()
                    for sq in 1...100 {
                        let pt = gyanCenter(for: sq, in: canvasSize)
                        if sq == 1 { navPath.move(to: pt) } else { navPath.addLine(to: pt) }
                    }
                    ctx.stroke(navPath, with: .color(gridColor.opacity(0.45)), style: StrokeStyle(lineWidth: 1.15, lineCap: .round, dash: [2, 5]))
                }
                .drawingGroup(opaque: false)
                .allowsHitTesting(false)

                // Virtue Ladders (Vidya, Dharma, Satya, Bhakti...) & Karma Snakes (Krodha, Ahankara, Lobha...)
                ForEach(Array(spec.ladders.keys.sorted()), id: \.self) { start in
                    if let end = spec.ladders[start] {
                        let p1 = gyanCenter(for: start, in: size)
                        let p2 = gyanCenter(for: end, in: size)
                        let len = hypot(p2.x - p1.x, p2.y - p1.y)
                        let angle = atan2(p2.y - p1.y, p2.x - p1.x) + .pi / 2
                        let label = virtueName(for: start)
                        let cellSize = min(size.width, size.height) / 10
                        ZStack {
                            Image("InGame_GyanLadder")
                                .resizable(capInsets: EdgeInsets(top: 28, leading: 0, bottom: 28, trailing: 0), resizingMode: .stretch)
                                .frame(width: cellSize * 0.55, height: max(cellSize * 1.2, len))
                                .rotationEffect(.radians(angle))
                                .opacity(0.90)
                            Text(label)
                                .font(.system(.caption2, design: .rounded).weight(.heavy))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                                .padding(.horizontal, 4).padding(.vertical, 1)
                                .background(Color(red: 0.62, green: 0.30, blue: 0.04))
                                .foregroundStyle(.white)
                                .clipShape(Capsule())
                        }
                        .position(x: (p1.x + p2.x) * 0.5, y: (p1.y + p2.y) * 0.5)
                        .allowsHitTesting(false)
                    }
                }

                ForEach(Array(spec.snakes.keys.sorted()), id: \.self) { start in
                    if let end = spec.snakes[start] {
                        let p1 = gyanCenter(for: start, in: size)
                        let p2 = gyanCenter(for: end, in: size)
                        let len = hypot(p2.x - p1.x, p2.y - p1.y)
                        let angle = atan2(p2.y - p1.y, p2.x - p1.x) - .pi / 2
                        let label = viceName(for: start)
                        let cellSize = min(size.width, size.height) / 10
                        ZStack {
                            Image("InGame_GyanSnake")
                                .resizable(capInsets: EdgeInsets(top: 28, leading: 0, bottom: 28, trailing: 0), resizingMode: .stretch)
                                .frame(width: cellSize * 0.65, height: max(cellSize * 1.25, len))
                                .rotationEffect(.radians(angle))
                                .opacity(0.90)
                            Text(label)
                                .font(.system(.caption2, design: .rounded).weight(.heavy))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                                .padding(.horizontal, 4).padding(.vertical, 1)
                                .background(Color(red: 0.48, green: 0.06, blue: 0.10))
                                .foregroundStyle(.white)
                                .clipShape(Capsule())
                        }
                        .position(x: (p1.x + p2.x) * 0.5, y: (p1.y + p2.y) * 0.5)
                        .allowsHitTesting(false)
                    }
                }

                ForEach(aiPositions.indices, id: \.self) { pieceIndex in
                    let position = aiPositions[pieceIndex]
                    if position > 0 {
                        let pt = gyanCenter(for: position, in: size)
                        PasaCowrieTopDownPeg(label: "A", tint: PasaCowrieDesignTokens.accentBrandLight, size: min(size.width, size.height) * 0.088)
                            .position(x: pt.x + 4 + CGFloat(pieceIndex) * 2, y: pt.y + 4 + CGFloat(pieceIndex) * 2)
                            .animation(.spring(response: 0.35, dampingFraction: 0.78), value: aiPositions)
                    }
                }
                ForEach(playerPositions.indices, id: \.self) { pieceIndex in
                    let position = playerPositions[pieceIndex]
                    if position > 0 {
                        let pt = gyanCenter(for: position, in: size)
                        PasaCowrieTopDownPeg(label: "Y", tint: PasaCowrieDesignTokens.accentGold, size: min(size.width, size.height) * 0.095)
                            .position(x: pt.x - 3 - CGFloat(pieceIndex) * 2, y: pt.y - 3 - CGFloat(pieceIndex) * 2)
                            .animation(.spring(response: 0.35, dampingFraction: 0.78), value: playerPositions)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .vargaResponsiveBoard(maxWidth: 620)
        .padding(4).varga3DBoard().padding(.horizontal, 10).vargaBoardWidth(maxWidth: 840)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Gyan Chauper board")
        .accessibilityValue("Your furthest pawn is at square \(playerPos) of \(spec.trackLength); opponent's furthest pawn is at square \(aiPos).")
    }

    private func virtueName(for square: Int) -> String {
        switch square {
        case 4: "Vidya"
        case 13: "Satya"
        case 28: "Dharma"
        case 42: "Dayā"
        case 50: "Bhakti"
        default: "Viveka"
        }
    }

    private func viceName(for square: Int) -> String {
        switch square {
        case 27: "Lobha"
        case 40: "Krodha"
        case 54: "Moha"
        case 66: "Irshya"
        case 87: "Ahankara"
        default: "Mada"
        }
    }

    private var cruciformRaceBoard: some View {
        PasaCowrieCharkoniBoard(
            positions: [playerPositions, [], aiPositions, []],
            safeSquares: spec.safeSquares,
            title: "\(entry.name) four-arm Charkoni board. Your furthest pawn is at square \(playerPos) of \(spec.trackLength); the opponent's furthest pawn is at square \(aiPos). Last throw: \(lastRoll).",
            expandsToSurface: entry.id == "pachisi"
        )
    }

    nonisolated public static func throwRaceDice(gameID: String, diceLabels: [String] = []) -> (step: Int, label: String, bonus: Bool, cowrieFaces: [Bool]?) {
        if gameID == "pachisi" {
            // 6 cowries: 0 up = 25 (bonus), 1 up = 10 (bonus), 2..5 up = 2..5, 6 up = 6 (bonus)
            let cowrieFaces = (0..<6).map { _ in Bool.random() }
            let up = cowrieFaces.filter { $0 }.count
            switch up {
            case 0: return (25, "25 (Pachisi!)", true, cowrieFaces)
            case 1: return (10, "10 (Dasa!)", true, cowrieFaces)
            case 6: return (6, "6 (Chakka!)", true, cowrieFaces)
            default: return (up, "\(up)", false, cowrieFaces)
            }
        }
        if gameID == "gyan_chauper" {
            // 6 cowries: 1..4 mouths up = 1..4, 5 mouths up = 6 (Chakka), 6 or 0 mouths up = 6 (Chakka! bonus)
            let cowrieFaces = (0..<6).map { _ in Bool.random() }
            let up = cowrieFaces.filter { $0 }.count
            switch up {
            case 1: return (1, "1", false, cowrieFaces)
            case 2: return (2, "2", false, cowrieFaces)
            case 3: return (3, "3", false, cowrieFaces)
            case 4: return (4, "4", false, cowrieFaces)
            case 5: return (6, "6 (Chakka)", true, cowrieFaces)
            case 6: return (6, "6 (Chakka!)", true, cowrieFaces)
            default: return (6, "6 (Chakka!)", true, cowrieFaces) // 0 up
            }
        }
        if gameID == "chaupar" {
            // Three 4-sided stick dice (Pasa) with faces {1, 2, 5, 6}
            let faces = [1, 2, 5, 6]
            let d1 = faces.randomElement() ?? 1
            let d2 = faces.randomElement() ?? 2
            let d3 = faces.randomElement() ?? 5
            let total = d1 + d2 + d3
            return (total, "\(d1)+\(d2)+\(d3) = \(total)", d1 == d2 && d2 == d3, nil)
        }
        let label = diceLabels.randomElement() ?? "1"
        let step = Int(label.components(separatedBy: " ").first ?? "1") ?? 1
        return (step, label, false, nil)
    }

    private func throwRaceDice() -> (step: Int, label: String, bonus: Bool, cowrieFaces: [Bool]?) {
        Self.throwRaceDice(gameID: entry.id, diceLabels: spec.diceLabels)
    }

    private func rollTurn() {
        guard !solved && !isLost else { return }
        let roll = throwRaceDice()
        lastRoll = roll.label
        lastCowrieFaces = roll.cowrieFaces
        let step = roll.step
        var earnedBonus = roll.bonus
        guard playerPositions.indices.contains(selectedPlayerPiece) else { return }

        if entry.id == "pachisi" && playerPositions[selectedPlayerPiece] == 0 && [6, 10, 25].contains(step) {
            playerPositions[selectedPlayerPiece] = 1
            status = "Grace throw \(roll.label)! Pawn \(selectedPlayerPiece + 1) entered from Charkoni — roll again!"
            return
        }

        let currentPosition = playerPositions[selectedPlayerPiece]
        if let destination = raceDestination(from: currentPosition, roll: step) {
            playerPositions[selectedPlayerPiece] = destination
            let rawDestination = currentPosition + step
            if let up = spec.ladders[rawDestination] {
                status = "Virtue Ladder! Climbed to \(up)."
            } else if let down = spec.snakes[rawDestination] {
                status = "Karma Snake! Slid to \(down)."
            } else if entry.id == "pachisi" || entry.id == "chaupar",
                      destination > 0,
                      !spec.safeSquares.contains(destination),
                      let destCell = CharkoniBoardGeometry.trackCell(position: destination, seat: 0),
                      let capturedIndex = aiPositions.firstIndex(where: { aiPos in
                          aiPos > 0 && !spec.safeSquares.contains(aiPos) && CharkoniBoardGeometry.trackCell(position: aiPos, seat: 2) == destCell
                      }) {
                aiPositions[capturedIndex] = 0
                earnedBonus = true
                status = "Captured Sapphire pawn \(capturedIndex + 1) at \(destination)! Bonus roll!"
            } else {
                status = "Pawn \(selectedPlayerPiece + 1) advanced \(step) to square \(destination)."
            }
        } else {
            status = entry.id == "pachisi" && currentPosition == 0
                ? "Rolled \(roll.label) — need 6, 10, or 25 to leave Charkoni."
                : "Rolled \(step) — need exact \(spec.trackLength - currentPosition) to reach \(spec.trackLength)."
        }

        if playerPositions.allSatisfy({ $0 >= spec.trackLength }) {
            solved = true
            if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(true, s) }
            status = entry.id == "gyan_chauper"
                ? "Reached Moksha (square 100)! Spiritual liberation achieved."
                : "All your pawns reached \(spec.trackLength) (Charkoni)! Victory recorded."
            return
        }

        if earnedBonus {
            if entry.id == "gyan_chauper" {
                status += " Chakka bonus roll!"
            }
            return
        }

        // AI turn (loops on bonus throws)
        var aiContinue = true
        var guardRolls = 0
        while aiContinue && guardRolls < stageProfile.maximumRaceBonusRolls && !solved && !isLost {
            guardRolls += 1
            let aiRoll = throwRaceDice()
            let aiStep = aiRoll.step
            aiContinue = aiRoll.bonus

            if entry.id == "pachisi",
               let reserveIndex = aiPositions.firstIndex(of: 0),
               [6, 10, 25].contains(aiStep) {
                aiPositions[reserveIndex] = 1
                status = "Sapphire pawn \(reserveIndex + 1) entered from Charkoni."
            } else if let aiPieceIndex = chooseAIPieceIndex(roll: aiStep),
                      let destination = raceDestination(from: aiPositions[aiPieceIndex], roll: aiStep) {
                let rawDestination = aiPositions[aiPieceIndex] + aiStep
                aiPositions[aiPieceIndex] = destination
                if entry.id == "pachisi" || entry.id == "chaupar",
                   destination > 0,
                   !spec.safeSquares.contains(destination),
                   let destCell = CharkoniBoardGeometry.trackCell(position: destination, seat: 2),
                   let capturedIndex = playerPositions.firstIndex(where: { pPos in
                       pPos > 0 && !spec.safeSquares.contains(pPos) && CharkoniBoardGeometry.trackCell(position: pPos, seat: 0) == destCell
                   }) {
                    playerPositions[capturedIndex] = 0
                    aiContinue = true
                    status = "Sapphire captured your pawn \(capturedIndex + 1) back to Charkoni!"
                } else if let up = spec.ladders[rawDestination] {
                    status = "Sapphire climbed a virtue ladder to \(up)."
                } else if let down = spec.snakes[rawDestination] {
                    status = "Sapphire slid down a karma snake to \(down)."
                }
            }

            if aiPositions.allSatisfy({ $0 >= spec.trackLength }) {
                isLost = true
                if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(false, s) }
                status = "AI finished all pawns first. Loss recorded."
                return
            }
        }
    }

    private func raceDestination(from position: Int, roll: Int) -> Int? {
        if entry.id == "pachisi" && position == 0 {
            return [6, 10, 25].contains(roll) ? 1 : nil
        }
        guard position + roll <= spec.trackLength else { return nil }
        let destination = position + roll
        return spec.ladders[destination] ?? spec.snakes[destination] ?? destination
    }

    private func chooseAIPieceIndex(roll: Int) -> Int? {
        let candidates = aiPositions.indices.filter { raceDestination(from: aiPositions[$0], roll: roll) != nil }
        guard !candidates.isEmpty else { return nil }
        guard aiStrategyTier > 0 else { return candidates.first }
        return candidates.max { lhs, rhs in
            raceMoveScore(pieceIndex: lhs, roll: roll) < raceMoveScore(pieceIndex: rhs, roll: roll)
        }
    }

    private func raceMoveScore(pieceIndex: Int, roll: Int) -> Int {
        let position = aiPositions[pieceIndex]
        guard let destination = raceDestination(from: position, roll: roll) else { return Int.min }
        let rawDestination = position + roll
        var score = destination
        if aiStrategyTier >= 2,
           entry.id == "pachisi" || entry.id == "chaupar",
           destination > 0,
           !spec.safeSquares.contains(destination),
           let destCell = CharkoniBoardGeometry.trackCell(position: destination, seat: 2),
           playerPositions.contains(where: { pPos in
               pPos > 0 && !spec.safeSquares.contains(pPos) && CharkoniBoardGeometry.trackCell(position: pPos, seat: 0) == destCell
           }) {
            score += spec.trackLength
        }
        if aiStrategyTier >= 3, spec.safeSquares.contains(destination) {
            score += spec.trackLength / 4
        }
        if let ladder = spec.ladders[rawDestination] { score += ladder - rawDestination }
        if let snake = spec.snakes[rawDestination] { score -= rawDestination - snake }
        return score
    }
}

// MARK: - 4. Pallanguzhi Mancala & Carrom Board
public struct MancalaCarromBoardView: View {
    public let entry: IndianGameEntry
    public let spec: MancalaCarromSpec
    public let level: DifficultyLevel
    public let stage: Int
    public let onComplete: ((Bool, Int) -> Void)?
    public let onNewGame: (() -> Void)?

    @State private var pits: [Int]
    @State private var playerScore = 0
    @State private var playerMenCleared = 0
    @State private var aiScore = 0
    @State private var activePit: Int?
    @State private var isSowing = false
    @State private var queenPotted = false
    @State private var queenPendingCover = false
    @State private var turnTask: Task<Void, Never>?
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecorded = false
    @State private var status = "Tap any Gold pit on your side to sow seeds counter-clockwise."
    @State private var startDate = Date()
    @State private var frozenSecs: Int?

    public init(entry: IndianGameEntry, spec: MancalaCarromSpec, level: DifficultyLevel = .beginner, stage: Int = 1, onNewGame: (() -> Void)? = nil, onComplete: ((Bool, Int) -> Void)? = nil) {
        self.entry = entry; self.spec = spec; self.onNewGame = onNewGame; self.onComplete = onComplete
        self.level = level
        self.stage = IndianGameStageProfile(stage: stage).stage
        _pits = State(initialValue: spec.initialPits)
    }

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @AppStorage("varga_board_theme") private var themeRaw: String = PasaCowrieBoardTheme.marble.rawValue
    private var activeTheme: PasaCowrieBoardTheme { PasaCowrieBoardTheme(rawValue: themeRaw) ?? .marble }
    private var stageProfile: IndianGameStageProfile { IndianGameStageProfile(stage: stage) }
    private var aiStrategyTier: Int { stageProfile.strategyTier(for: level) }
    private var scoreGoldColor: Color {
        colorScheme == .dark ? PasaCowrieDesignTokens.accentGoldBright : Color(red: 0.51, green: 0.25, blue: 0.02)
    }
    private var scoreBlueColor: Color {
        colorScheme == .dark ? PasaCowrieDesignTokens.accentBrandDark : PasaCowrieDesignTokens.accentBrandLight
    }

    private func elapsedNow() -> Int { frozenSecs ?? max(0, Int(Date().timeIntervalSince(startDate))) }

    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                PasaCowrieGameplayHeader(
                    startDate: startDate,
                    isPaused: frozenSecs != nil,
                    frozenSeconds: frozenSecs,
                    status: status,
                    statusKind: solved ? .victory : (isLost ? .defeat : .message)
                ) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Label("You: \(playerScore)", systemImage: "crown.fill")
                                .foregroundStyle(scoreGoldColor)
                            Spacer()
                            Label("AI: \(aiScore)", systemImage: "cpu")
                                .foregroundStyle(scoreBlueColor)
                        }
                        .font(.subheadline.monospacedDigit().bold())
                        if entry.id == "carrom_strike" {
                            Text("Remaining Men: \(max(0, spec.carromDiscCount - playerMenCleared)) • Queen: \(queenPotted ? "Potted" : "On Board")")
                                .font(.caption.bold())
                        }
                    }
                }

                if entry.id == "pallanguzhi" {
                    GeometryReader { geo in
                        let spacing = min(6, max(3, geo.size.width * 0.015))
                        let horizontalPitSize = (geo.size.width - 16 - spacing * 6) / 7
                        let verticalPitSize = (geo.size.height - 84) / 2
                        let deviceCap: CGFloat = horizontalSizeClass == .regular ? 68 : 48
                        let pitDiameter = max(26, min(deviceCap, min(horizontalPitSize, verticalPitSize)))
                        VStack(spacing: min(9, pitDiameter * 0.2)) {
                            Text("AI Pits (Sapphire)")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.secondary)
                            HStack(spacing: spacing) {
                                ForEach((7..<14).reversed(), id: \.self) { idx in
                                    pitView(idx: idx, isPlayer: false, diameter: pitDiameter)
                                }
                            }
                            HStack(spacing: spacing) {
                                Rectangle()
                                    .stroke(PasaCowrieDesignTokens.accentGold.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                                    .frame(height: 1)
                                Text("Pasu = 4")
                                    .font(.caption2.monospacedDigit())
                                    .foregroundStyle(.secondary)
                                Rectangle()
                                    .stroke(PasaCowrieDesignTokens.accentGold.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                                    .frame(height: 1)
                            }
                            HStack(spacing: spacing) {
                                ForEach(0..<7, id: \.self) { idx in
                                    pitView(idx: idx, isPlayer: true, diameter: pitDiameter)
                                }
                            }
                            Text("Your Pits (Gold)")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(PasaCowrieDesignTokens.accentGold)
                        }
                    }
                    .vargaResponsiveBoard(maxWidth: 620, aspectRatio: horizontalSizeClass == .regular ? 2.2 : 1.75, minimumWidth: 370)
                    .padding(8).varga3DBoard().padding(.horizontal, 10).vargaBoardWidth(maxWidth: 840)
                } else {
                    GeometryReader { geo in
                        let side = min(geo.size.width, geo.size.height)
                        ZStack {
                            Canvas { ctx, size in
                                let highContrast = accessibilityContrast == .increased
                                let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                                let r = min(size.width, size.height) * 0.21
                                ctx.stroke(
                                    Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)),
                                    with: .color(PasaCowrieDesignTokens.accentGold.opacity(highContrast ? 0.95 : 0.45)),
                                    style: StrokeStyle(lineWidth: max(1, side * (highContrast ? 0.006 : 0.004)), dash: [side * 0.014, side * 0.011])
                                )
                                let inset = min(size.width, size.height) * 0.046
                                ctx.stroke(
                                    Path(roundedRect: CGRect(x: inset, y: inset, width: size.width - inset * 2, height: size.height - inset * 2), cornerRadius: side * 0.03),
                                    with: .color(PasaCowrieDesignTokens.accentBrandLight.opacity(highContrast ? 0.82 : 0.32)),
                                    style: StrokeStyle(lineWidth: max(1, side * (highContrast ? 0.005 : 0.003)), dash: [side * 0.011, side * 0.011])
                                )
                            }
                            PasaCowrieTopDownPeg(label: "S", tint: PasaCowrieDesignTokens.accentGold, size: side * 0.34)
                        }
                    }
                    .contentShape(Rectangle())
                    .clipped()
                    .zIndex(0)
                    .vargaResponsiveBoard(maxWidth: 620)
                    .padding(8).varga3DBoard().padding(.horizontal, 10).vargaBoardWidth(maxWidth: 840)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Carrom board")
                    .accessibilityValue("Your pocketed men: \(playerScore). Opponent's pocketed men: \(aiScore). Queen \(queenPotted ? "potted" : "on the board").")
                }

                PasaCowrieGameplayActionRow {
                    Button("Reset") {
                        turnTask?.cancel(); turnTask = nil
                        pits = spec.initialPits; playerScore = 0; playerMenCleared = 0; aiScore = 0
                        activePit = nil; isSowing = false; queenPotted = false; queenPendingCover = false
                        solved = false; isLost = false; hasRecorded = false
                        startDate = Date(); frozenSecs = nil
                        status = "Board reset."
                    }.buttonStyle(PasaCowrieSecondaryButtonStyle())
                    if entry.id == "carrom_strike" {
                        Button("Pocket White") { shootCarrom(potQueen: false) }
                            .buttonStyle(PasaCowriePrimaryButtonStyle())
                            .disabled(solved || isLost)
                        if !queenPotted {
                            Button("Pot Queen") { shootCarrom(potQueen: true) }
                                .buttonStyle(PasaCowrieSecondaryButtonStyle(tint: .red))
                                .disabled(solved || isLost)
                        }
                    }
                    if let onNewGame {
                        Spacer(minLength: 0)
                        Button("New", action: onNewGame)
                            .buttonStyle(PasaCowrieSecondaryButtonStyle())
                    }
                }
            }
            .padding(.bottom, 96)
        }
        .onDisappear { turnTask?.cancel(); turnTask = nil }
    }

    private func pitView(idx: Int, isPlayer: Bool, diameter: CGFloat) -> some View {
        let count = pits[idx]
        let isActive = activePit == idx
        let visibleSeeds = min(count, 5)
        let pitDiameter = diameter
        let seedSize = min(20, max(7, pitDiameter * 0.3))
        let ringRadius = pitDiameter * 0.29
        return Button {
            if isPlayer { startSowing(from: idx, isPlayerTurn: true) }
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    Circle()
                        .fill((isActive ? PasaCowrieDesignTokens.accentGold : (isPlayer ? PasaCowrieDesignTokens.accentGold : PasaCowrieDesignTokens.accentBrandLight)).opacity(isActive ? 0.24 : 0.08))
                        .overlay(
                            Circle()
                                .strokeBorder(
                                    (isActive ? PasaCowrieDesignTokens.accentGold : (isPlayer ? PasaCowrieDesignTokens.accentGold : PasaCowrieDesignTokens.accentBrandLight)).opacity(isActive ? 0.95 : 0.45),
                                    style: StrokeStyle(lineWidth: isActive ? 2.2 : 1.25, dash: [4, 3])
                                )
                        )
                    if visibleSeeds > 0 {
                        ZStack {
                            ForEach(0..<visibleSeeds, id: \.self) { sIdx in
                                let angle = Double(sIdx) * (2.0 * Double.pi / Double(max(1, visibleSeeds)))
                                let rad: CGFloat = visibleSeeds == 1 ? 0 : ringRadius
                                Image("InGame_TamarindSeed")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: seedSize, height: seedSize)
                                    .offset(x: cos(angle) * rad, y: sin(angle) * rad)
                            }
                        }
                    }
                }
                .frame(width: pitDiameter, height: pitDiameter)
                Text("\(count)")
                    .font(.caption2.monospacedDigit().bold())
                    .foregroundStyle(count == 0 ? .secondary : .primary)
            }
            .frame(maxWidth: .infinity, minHeight: max(pitDiameter + 20, PasaCowrieDesignTokens.minTapTarget))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
        .accessibilityLabel(isPlayer ? "Your pit \(idx + 1), \(count) seeds" : "Opponent pit \(idx - 6), \(count) seeds")
        .accessibilityHint(isPlayer && count > 0 && !isSowing && !solved && !isLost ? "Double-tap to sow seeds from this pit." : "")
        .disabled(!isPlayer || count == 0 || isSowing || solved || isLost)
    }

    private func startSowing(from startPit: Int, isPlayerTurn: Bool) {
        guard !isSowing && !solved && !isLost else { return }
        isSowing = true
        turnTask?.cancel()
        turnTask = Task { @MainActor in
            await runSowing(from: startPit, isPlayerTurn: isPlayerTurn)
            activePit = nil
            isSowing = false
        }
    }

    @MainActor
    private func runSowing(from startPit: Int, isPlayerTurn: Bool) async {
        var cur = startPit
        var seeds = pits[cur]
        pits[cur] = 0
        activePit = cur
        status = isPlayerTurn ? "Sowing from your pit \(startPit + 1)..." : "AI sowing from pit \(startPit - 6)..."

        var laps = 0
        while seeds > 0 && laps < 3 {
            laps += 1
            while seeds > 0 {
                try? await Task.sleep(nanoseconds: 35_000_000)
                if Task.isCancelled { return }
                cur = (cur + 1) % 14
                pits[cur] += 1
                seeds -= 1
                activePit = cur
                if pits[cur] == 4 {
                    if cur < 7 { playerScore += 4 } else { aiScore += 4 }
                    pits[cur] = 0
                    status = "Pasu! 4 seeds captured!"
                }
            }
            // Multi-lap Pallanguzhi continuation: if next pit has seeds, pick them up and continue sowing
            let next = (cur + 1) % 14
            if laps < 3 && pits[next] > 0 && pits.reduce(0, +) > 4 {
                seeds = pits[next]
                pits[next] = 0
                cur = next
                activePit = cur
                status = isPlayerTurn ? "Continuing sow from pit \(next + 1)..." : "AI continuing sow..."
            }
        }
        let next = (cur + 1) % 14
        if pits[next] == 0 {
            let cap = (next + 1) % 14
            if pits[cap] > 0 {
                if isPlayerTurn { playerScore += pits[cap] } else { aiScore += pits[cap] }
                status = "Captured \(pits[cap]) seeds from pit \(cap + 1)!"
                pits[cap] = 0
            }
        }

        if pits.reduce(0, +) <= 4 {
            playerScore += pits[0..<7].reduce(0, +)
            aiScore += pits[7..<14].reduce(0, +)
            pits = Array(repeating: 0, count: 14)
            solved = playerScore >= aiScore; isLost = !solved
            if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(solved, s) }
            status = solved ? "Pallanguzhi won! \(playerScore)-\(aiScore)" : "AI won \(aiScore)-\(playerScore)."
            return
        }

        if isPlayerTurn {
            if let aiPit = choosePallanguzhiAIPit() {
                try? await Task.sleep(nanoseconds: 120_000_000)
                if Task.isCancelled { return }
                await runSowing(from: aiPit, isPlayerTurn: false)
            } else {
                playerScore += pits[0..<7].reduce(0, +)
                pits = Array(repeating: 0, count: 14)
                solved = playerScore >= aiScore; isLost = !solved
                if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(solved, s) }
                status = solved ? "AI out of seeds! You win \(playerScore)-\(aiScore)." : "Game over \(playerScore)-\(aiScore)."
            }
        } else {
            if !(0..<7).contains(where: { pits[$0] > 0 }) {
                aiScore += pits[7..<14].reduce(0, +)
                pits = Array(repeating: 0, count: 14)
                solved = playerScore >= aiScore; isLost = !solved
                if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(solved, s) }
                status = solved ? "Out of seeds! You win \(playerScore)-\(aiScore)." : "Out of seeds! AI wins \(aiScore)-\(playerScore)."
            } else {
                status = "Your turn — tap a Gold pit to sow."
            }
        }
    }

    private func choosePallanguzhiAIPit() -> Int? {
        let candidates = (7..<14).filter { pits.indices.contains($0) && pits[$0] > 0 }
        guard !candidates.isEmpty else { return nil }
        guard aiStrategyTier > 0 else { return candidates.first }
        return candidates.max { estimatedPallanguzhiGain(from: $0) < estimatedPallanguzhiGain(from: $1) }
    }

    private func estimatedPallanguzhiGain(from startPit: Int) -> Int {
        var simulatedPits = pits
        var currentPit = startPit
        var seeds = simulatedPits[currentPit]
        simulatedPits[currentPit] = 0
        var capturedBalance = 0
        var laps = 0

        while seeds > 0 && laps < 3 {
            laps += 1
            while seeds > 0 {
                currentPit = (currentPit + 1) % 14
                simulatedPits[currentPit] += 1
                seeds -= 1
                if simulatedPits[currentPit] == 4 {
                    capturedBalance += currentPit >= 7 ? 4 : -4
                    simulatedPits[currentPit] = 0
                }
            }
            let nextPit = (currentPit + 1) % 14
            if laps < 3 && simulatedPits[nextPit] > 0 && simulatedPits.reduce(0, +) > 4 {
                seeds = simulatedPits[nextPit]
                simulatedPits[nextPit] = 0
                currentPit = nextPit
            }
        }

        let nextPit = (currentPit + 1) % 14
        if simulatedPits[nextPit] == 0 {
            let capturedPit = (nextPit + 1) % 14
            if simulatedPits[capturedPit] > 0 {
                capturedBalance += capturedPit >= 7 ? simulatedPits[capturedPit] : -simulatedPits[capturedPit]
            }
        }

        let aiSeeds = simulatedPits[7..<14].reduce(0, +)
        let playerSeeds = simulatedPits[0..<7].reduce(0, +)
        return capturedBalance * (1 + aiStrategyTier) + aiSeeds - playerSeeds
    }

    private func shootCarrom(potQueen: Bool) {
        guard !solved && !isLost else { return }
        if potQueen {
            queenPotted = true
            queenPendingCover = true
            status = "Queen potted! Now Pocket White to cover (+3 bonus)."
            return
        }
        playerScore += 1
        playerMenCleared += 1
        if queenPendingCover {
            queenPendingCover = false
            playerScore += 3
            status = "Queen covered (+3)! \(max(0, spec.carromDiscCount - playerMenCleared)) left."
        } else {
            status = "Pocketed White! \(max(0, spec.carromDiscCount - playerMenCleared)) left."
        }
        if playerMenCleared >= spec.carromDiscCount {
            solved = true
            if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(true, s) }
            status = "Board cleared! Victory recorded."
            return
        }
        // AI counter-shot
        if Double.random(in: 0..<1) < stageProfile.carromCounterShotChance(for: level) {
            aiScore += 1
            if aiScore >= spec.carromDiscCount {
                isLost = true
                if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(false, s) }
                status = "AI cleared all Black discs first! Loss recorded."
            }
        }
    }
}

// MARK: - 5. Ashtapada, Dasapada & Chomal Ishto (2-4 Player Spiral Race)
public struct AshtapadaSpiralBoardView: View {
    public let entry: IndianGameEntry
    public let spec: SpiralRaceSpec
    public let level: DifficultyLevel
    public let stage: Int
    public let onComplete: ((Bool, Int) -> Void)?
    public let onNewGame: (() -> Void)?

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @AppStorage("varga_board_theme") private var themeRaw: String = PasaCowrieBoardTheme.marble.rawValue
    private var activeTheme: PasaCowrieBoardTheme { PasaCowrieBoardTheme(rawValue: themeRaw) ?? .marble }

    @State private var playerCount: Int = 2
    // positions[playerIdx][pieceIdx]: -1 = reserve, 0..<pathCount = on spiral, pathCount = finished
    // Start with 1 piece entered on the board (0) and 1 in reserve (-1) so pieces are visible & playable immediately!
    @State private var positions: [[Int]]
    @State private var pendingThrows: [Int] = []
    @State private var selectedThrowIdx: Int = 0
    @State private var canRoll: Bool = true
    @State private var isAITurn: Bool = false
    @State private var lastRollText: String = "-"
    @State private var lastCowrieFaces: [Bool]?
    @State private var turnTask: Task<Void, Never>?
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecorded = false
    @State private var status = "Throw 4 cowries! Roll 1 to enter; 1/4/8 grant bonus rolls."
    @State private var startDate = Date()
    @State private var frozenSecs: Int?

    public init(entry: IndianGameEntry, spec: SpiralRaceSpec, level: DifficultyLevel = .beginner, stage: Int = 1, onNewGame: (() -> Void)? = nil, onComplete: ((Bool, Int) -> Void)? = nil) {
        self.entry = entry
        self.spec = spec
        self.level = level
        self.stage = IndianGameStageProfile(stage: stage).stage
        self.onNewGame = onNewGame
        self.onComplete = onComplete
        _positions = State(initialValue: Self.initialPositions(
            for: entry.id,
            piecesPerPlayer: spec.piecesPerPlayer,
            playerCount: 2
        ))
    }

    private func elapsedNow() -> Int { frozenSecs ?? max(0, Int(Date().timeIntervalSince(startDate))) }
    private var pathCount: Int { spec.playerPaths[0].count }
    private var stageProfile: IndianGameStageProfile { IndianGameStageProfile(stage: stage) }
    private var aiStrategyTier: Int { stageProfile.strategyTier(for: level) }

    private func playerColor(_ p: Int) -> Color {
        switch p {
        case 0: PasaCowrieDesignTokens.accentGold
        case 1: PasaCowrieDesignTokens.accentBrandDark
        case 2: Color(red: 0.16, green: 0.72, blue: 0.48)
        default: Color(red: 0.88, green: 0.28, blue: 0.34)
        }
    }

    private func playerName(_ p: Int) -> String {
        switch p {
        case 0: "You"
        case 1: "AI-2"
        case 2: "AI-3"
        default: "AI-4"
        }
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                PasaCowrieGameplayHeader(
                    startDate: startDate,
                    isPaused: frozenSecs != nil,
                    frozenSeconds: frozenSecs,
                    status: status,
                    statusKind: solved ? .victory : (isLost ? .defeat : .message)
                ) {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 280, maximum: 420), spacing: 10)], spacing: 8) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Players")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            Menu {
                                Picker("Players", selection: Binding(
                                    get: { playerCount },
                                    set: { newCount in
                                        guard newCount != playerCount else { return }
                                        playerCount = newCount
                                        resetBoard(count: newCount)
                                    }
                                )) {
                                    Text("2 Players").tag(2)
                                    Text("3 Players").tag(3)
                                    Text("4 Players").tag(4)
                                }
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: "person.2.fill")
                                    Text("\(playerCount) Players")
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.85)
                                    Image(systemName: "chevron.up.chevron.down")
                                        .font(.caption2.weight(.bold))
                                }
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(PasaCowrieDesignTokens.accentBrandLight)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(PasaCowrieDesignTokens.accentBrandLight.opacity(0.12), in: Capsule())
                                .overlay(Capsule().strokeBorder(PasaCowrieDesignTokens.accentBrandLight.opacity(0.32), lineWidth: 1))
                            }
                            .accessibilityLabel("Players, \(playerCount)")
                        }

                        HStack(spacing: 10) {
                            Image("InGame_Cowrie")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 50, height: 50)
                                .vargaAssetTheme(isPlayer: true)
                                .shadow(color: .black.opacity(0.28), radius: 2.5, x: 0, y: 1.5)

                            VStack(alignment: .leading, spacing: 3) {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 8) {
                                        ForEach(0..<playerCount, id: \.self) { p in
                                            let playerPieces = positions.indices.contains(p) ? positions[p] : []
                                            let homeCount = playerPieces.filter { $0 >= pathCount }.count
                                            HStack(spacing: 4) {
                                                Circle().fill(playerColor(p)).frame(width: 8, height: 8)
                                                Text("\(playerName(p)): \(homeCount)/\(playerPieces.count)")
                                                    .font(.caption.monospacedDigit().weight(.bold))
                                            }
                                        }
                                    }
                                }
                                if let lastCowrieFaces {
                                    PasaCowrieThrowResultView(faces: lastCowrieFaces, result: lastRollText)
                                }
                                if pendingThrows.isEmpty {
                                    if lastCowrieFaces == nil {
                                        Text("Last Throw: \(lastRollText)")
                                            .font(.caption2).foregroundStyle(.secondary)
                                    }
                                } else {
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 5) {
                                            ForEach(Array(pendingThrows.enumerated()), id: \.offset) { idx, val in
                                                Button {
                                                    selectedThrowIdx = idx
                                                } label: {
                                                    HStack(spacing: 4) {
                                                        Text("\(val)")
                                                        if selectedThrowIdx == idx {
                                                            Image(systemName: "checkmark")
                                                                .accessibilityHidden(true)
                                                        }
                                                    }
                                                    .frame(minWidth: PasaCowrieDesignTokens.minTapTarget, minHeight: PasaCowrieDesignTokens.minTapTarget)
                                                }
                                                .font(.caption.monospacedDigit().bold())
                                                .background(selectedThrowIdx == idx ? PasaCowrieDesignTokens.accentGold : PasaCowrieDesignTokens.accentBrandLight.opacity(0.22))
                                                .foregroundStyle(selectedThrowIdx == idx ? .white : .primary)
                                                .clipShape(Capsule())
                                                .accessibilityLabel("Cowrie throw \(val)")
                                                .accessibilityValue(selectedThrowIdx == idx ? "Selected" : "Not selected")
                                                .disabled(isAITurn || solved || isLost)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .frame(maxWidth: 840)
                    .frame(maxWidth: .infinity)
                }

                // N x N Interactive Spiral Board
                spiralGridBoard

                PasaCowrieGameplayActionRow {
                    Button("Reset") { resetBoard(count: playerCount) }
                        .buttonStyle(PasaCowrieSecondaryButtonStyle())
                    if canRoll {
                        Button("Throw") { throwCowries() }
                            .buttonStyle(PasaCowriePrimaryButtonStyle())
                            .disabled(isAITurn || solved || isLost)
                    } else if canEnterWithSelectedThrow {
                        Button("Enter") { enterPiece() }
                            .buttonStyle(PasaCowriePrimaryButtonStyle(tint: PasaCowrieDesignTokens.accentGold))
                            .disabled(isAITurn || solved || isLost)
                    } else if !hasAnyLegalPlayerMove() {
                        Button("Pass") { endPlayerTurn() }
                            .buttonStyle(PasaCowrieSecondaryButtonStyle())
                            .disabled(isAITurn || solved || isLost || pendingThrows.isEmpty)
                    }
                    if !canRoll && !pendingThrows.isEmpty {
                        Button("Auto Move") { autoMovePlayer() }
                            .buttonStyle(PasaCowrieSecondaryButtonStyle())
                            .disabled(isAITurn || solved || isLost || !hasAnyLegalPlayerMove())
                    }
                    if let onNewGame {
                        Spacer(minLength: 0)
                        Button("New", action: onNewGame)
                            .buttonStyle(PasaCowrieSecondaryButtonStyle())
                    }
                }
            }
            .padding(.bottom, 96)
        }
        .onDisappear { turnTask?.cancel(); turnTask = nil }
    }

    private var canEnterWithSelectedThrow: Bool {
        guard !canRoll, pendingThrows.indices.contains(selectedThrowIdx), pendingThrows[selectedThrowIdx] == 1 else { return false }
        return positions.indices.contains(0) && positions[0].contains(-1)
    }

    private func canTapPlayerPiece(at row: Int, col: Int) -> Bool {
        guard !canRoll, !isAITurn, !solved, !isLost,
              pendingThrows.indices.contains(selectedThrowIdx),
              positions.indices.contains(0), spec.playerPaths.indices.contains(0) else { return false }
        if canEnterWithSelectedThrow && spec.playerPaths[0][0] == (row, col) { return true }
        let value = pendingThrows[selectedThrowIdx]
        return positions[0].contains { position in
            position >= 0 && position < pathCount && position + value <= finishIndex && spec.playerPaths[0][position] == (row, col)
        }
    }

    private var spiralGridBoard: some View {
        let n = spec.gridSize
        return GeometryReader { geo in
            let size = geo.size
            let cw = size.width / CGFloat(n)
            let ch = size.height / CGFloat(n)
            ZStack {
                VStack(spacing: 0) {
                    ForEach(0..<n, id: \.self) { r in
                        HStack(spacing: 0) {
                            ForEach(0..<n, id: \.self) { c in
                                let isSafe = spec.safeCoords.contains("\(r),\(c)")
                                let isCenter = (r == n / 2 || r == (n - 1) / 2) && (c == n / 2 || c == (n - 1) / 2)
                                let isLegalMove = canTapPlayerPiece(at: r, col: c)
                                let cellLabel = spiralCellAccessibilityLabel(row: r, column: c, isSafe: isSafe)
                                let cellFill = isCenter
                                    ? PasaCowrieDesignTokens.accentGold.opacity(0.18)
                                    : (isSafe
                                       ? PasaCowrieDesignTokens.accentGold.opacity(0.08)
                                       : ((r + c).isMultiple(of: 2) ? Color.clear : PasaCowrieDesignTokens.accentBrandLight.opacity(0.05)))
                                Button {
                                    tapCell(r: r, c: c)
                                } label: {
                                    ZStack {
                                        Rectangle().fill(cellFill)
                                        if isSafe {
                                            Text("✕")
                                                .font(.system(.body, design: .rounded).weight(.heavy))
                                                .foregroundStyle(activeTheme.inlayAccentColor(isDark: colorScheme == .dark, highContrast: accessibilityContrast == .increased))
                                                .accessibilityHidden(true)
                                        }
                                    }
                                    .frame(width: cw, height: ch)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                .disabled(!isLegalMove)
                                .accessibilityLabel(cellLabel)
                                .accessibilityValue(isLegalMove ? "Legal move" : "Not currently playable")
                                .accessibilityHint(isLegalMove ? "Double-tap to move a piece to this square." : "")
                            }
                        }
                    }
                }

                // Etched dashed-dotted grid + subtle counterclockwise spiral path
                Canvas { ctx, canvasSize in
                    let isDark = colorScheme == .dark
                    let groove = isDark ? Color.black.opacity(0.40) : Color.white.opacity(0.38)
                    let lineColor = activeTheme.inlayLineColor(isDark: isDark, highContrast: accessibilityContrast == .increased)
                    let dash = StrokeStyle(lineWidth: 1.0, lineCap: .round, dash: [3, 3])
                    for i in 1..<n {
                        let x = canvasSize.width * CGFloat(i) / CGFloat(n)
                        let y = canvasSize.height * CGFloat(i) / CGFloat(n)
                        var vp = Path(); vp.move(to: CGPoint(x: x, y: 0)); vp.addLine(to: CGPoint(x: x, y: canvasSize.height))
                        ctx.stroke(vp, with: .color(groove), style: styleWithGroove(dash))
                        ctx.stroke(vp, with: .color(lineColor), style: dash)
                        var hp = Path(); hp.move(to: CGPoint(x: 0, y: y)); hp.addLine(to: CGPoint(x: canvasSize.width, y: y))
                        ctx.stroke(hp, with: .color(groove), style: styleWithGroove(dash))
                        ctx.stroke(hp, with: .color(lineColor), style: dash)
                    }
                    // Prominent carved-groove + brass-inlay counterclockwise spiral path
                    let pathPts: [CGPoint] = spec.playerPaths[0].map { coord in
                        CGPoint(x: (CGFloat(coord.1) + 0.5) * cw, y: (CGFloat(coord.0) + 0.5) * ch)
                    }
                    if pathPts.count >= 2 {
                        var spiral = Path()
                        var spiralGroove = Path()
                        for (idx, pt) in pathPts.enumerated() {
                            let gpt = CGPoint(x: pt.x, y: pt.y + 1.2)
                            if idx == 0 {
                                spiral.move(to: pt)
                                spiralGroove.move(to: gpt)
                            } else {
                                spiral.addLine(to: pt)
                                spiralGroove.addLine(to: gpt)
                            }
                        }
                        let pathWidth = max(2.6, min(4.2, cw * 0.065))
                        let grooveStyle = StrokeStyle(lineWidth: pathWidth + 1.6, lineCap: .round, lineJoin: .round)
                        let inlayStyle = StrokeStyle(lineWidth: pathWidth, lineCap: .round, lineJoin: .round)
                        let inlayColor = activeTheme.inlayAccentColor(isDark: isDark, highContrast: accessibilityContrast == .increased)

                        ctx.stroke(spiralGroove, with: .color(Color.black.opacity(isDark ? 0.55 : 0.25)), style: grooveStyle)
                        ctx.stroke(spiral, with: .color(inlayColor.opacity(accessibilityContrast == .increased ? 1 : 0.86)), style: inlayStyle)
                        ctx.stroke(
                            spiral,
                            with: .color(Color.white.opacity(isDark ? 0.28 : 0.42)),
                            style: StrokeStyle(lineWidth: max(1.0, pathWidth * 0.35), lineCap: .round, dash: [4, 7])
                        )

                        // Directional carved chevrons along the spiral to show movement flow
                        let arrowStep = max(3, pathPts.count / 10)
                        for idx in stride(from: 1, to: pathPts.count - 1, by: arrowStep) {
                            let a = pathPts[idx - 1], b = pathPts[idx]
                            let dx = b.x - a.x, dy = b.y - a.y
                            let len = hypot(dx, dy)
                            guard len > 1 else { continue }
                            let ux = dx / len, uy = dy / len
                            let mx = (a.x + b.x) * 0.5, my = (a.y + b.y) * 0.5
                            let tip = CGPoint(x: mx + ux * 5.0, y: my + uy * 5.0)
                            let left = CGPoint(x: mx - ux * 3.5 - uy * 4.5, y: my - uy * 3.5 + ux * 4.5)
                            let right = CGPoint(x: mx - ux * 3.5 + uy * 4.5, y: my - uy * 3.5 - ux * 4.5)
                            var chev = Path()
                            chev.move(to: left); chev.addLine(to: tip); chev.addLine(to: right)
                            ctx.stroke(chev, with: .color(inlayColor), style: StrokeStyle(lineWidth: 2.0, lineCap: .round, lineJoin: .round))
                        }
                    }
                }
                .drawingGroup(opaque: false)
                .allowsHitTesting(false)

                // Render all players' active pieces on the board
                ForEach(0..<playerCount, id: \.self) { p in
                    if positions.indices.contains(p), spec.playerPaths.indices.contains(p) {
                        let grouped = Dictionary(grouping: positions[p].enumerated().filter { $0.element >= 0 && $0.element < spec.playerPaths[p].count }, by: { $0.element })
                        ForEach(Array(grouped.keys.sorted()), id: \.self) { stepIdx in
                            let coord = spec.playerPaths[p][stepIdx]
                            let stackCount = grouped[stepIdx]?.count ?? 1
                            let offsetShift = CGFloat(p - 1) * 3.0
                            ZStack(alignment: .topTrailing) {
                                PasaCowrieTopDownPeg(
                                    label: p == 0 ? "Y" : "\(p + 1)",
                                    tint: playerColor(p),
                                    size: min(cw, ch) * 0.80
                                )
                                if stackCount > 1 {
                                    Text("×\(stackCount)")
                                        .font(.caption2.monospacedDigit().weight(.heavy))
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.7)
                                        .padding(.horizontal, max(2, min(cw, ch) * 0.05)).padding(.vertical, 1)
                                        .background(playerColor(p))
                                        .foregroundStyle(p == 0 ? Color.black : Color.white)
                                        .clipShape(Capsule())
                                }
                            }
                            .position(
                                x: (CGFloat(coord.1) + 0.5) * cw + offsetShift * min(cw, ch) / 48,
                                y: (CGFloat(coord.0) + 0.5) * ch + offsetShift * min(cw, ch) / 48
                            )
                            .allowsHitTesting(false)
                            .animation(.spring(response: 0.3, dampingFraction: 0.78), value: positions)
                        }
                    }
                }
            }
        }
        .contentShape(Rectangle())
        .clipped()
        .zIndex(0)
        .frame(maxWidth: .infinity)
        .vargaResponsiveBoard(maxWidth: 640, minimumWidth: CGFloat(spec.gridSize) * 44)
        .padding(4)
        .varga3DBoard()
        .padding(.horizontal, 10)
        .vargaBoardWidth(maxWidth: 840)
        }

    private func styleWithGroove(_ base: StrokeStyle) -> StrokeStyle {
        StrokeStyle(lineWidth: base.lineWidth + 0.8, lineCap: base.lineCap, dash: base.dash)
    }

    private var finishIndex: Int { spec.gridSize % 2 == 1 ? pathCount - 1 : pathCount }

    private func spiralCellAccessibilityLabel(row: Int, column: Int, isSafe: Bool) -> String {
        let occupants = positions.indices.compactMap { playerIndex -> String? in
            guard spec.playerPaths.indices.contains(playerIndex) else { return nil }
            let count = positions[playerIndex].filter { position in
                position >= 0 && position < spec.playerPaths[playerIndex].count &&
                    spec.playerPaths[playerIndex][position].0 == row &&
                    spec.playerPaths[playerIndex][position].1 == column
            }.count
            guard count > 0 else { return nil }
            return "\(playerName(playerIndex)), \(count) piece\(count == 1 ? "" : "s")"
        }
        let square = isSafe ? "Safe square" : "Square"
        return "\(square), row \(row + 1), column \(column + 1), \(occupants.isEmpty ? "empty" : occupants.joined(separator: ", "))"
    }

    static func initialPositions(for gameID: String, piecesPerPlayer: Int, playerCount: Int) -> [[Int]] {
        if gameID == "dayakattai" {
            return Array(repeating: Array(repeating: -1, count: piecesPerPlayer), count: playerCount)
        }
        return Array(repeating: [0, -1], count: playerCount)
    }

    private func resetBoard(count: Int) {
        turnTask?.cancel(); turnTask = nil
        positions = Self.initialPositions(for: entry.id, piecesPerPlayer: spec.piecesPerPlayer, playerCount: count)
        pendingThrows = []
        selectedThrowIdx = 0
        canRoll = true
        isAITurn = false
        lastRollText = "-"
        lastCowrieFaces = nil
        solved = false
        isLost = false
        hasRecorded = false
        startDate = Date()
        frozenSecs = nil
        status = entry.id == "dayakattai"
            ? "\(count)-Player Dayakattai (7×7). Roll 1 (Daayam) to enter a piece!"
            : "\(count)-Player \(entry.name). 1 piece on board, 1 in reserve (roll 1 to enter)."
    }

    private func rollCowrieValue() -> (value: Int, faces: [Bool]?) {
        if entry.id == "dayakattai" {
            // Two 4-sided brass stick dice with faces {0, 1, 2, 3}; (0,0) = 12
            let d1 = Int.random(in: 0...3)
            let d2 = Int.random(in: 0...3)
            return ((d1 == 0 && d2 == 0) ? 12 : (d1 + d2), nil)
        }
        // 4 cowrie shells: 0 mouths = 8 (Ashta), 1..4 mouths = 1..4
        let faces = (0..<4).map { _ in Bool.random() }
        let mouths = faces.filter { $0 }.count
        return (mouths == 0 ? 8 : mouths, faces)
    }

    private func isBonusRoll(_ val: Int) -> Bool {
        if entry.id == "dayakattai" {
            return val == 1 || val == 5 || val == 6 || val == 12
        }
        return val == 1 || val == 4 || val == 8
    }

    private func throwCowries() {
        guard canRoll && !isAITurn && !solved && !isLost else { return }
        let roll = rollCowrieValue()
        let val = roll.value
        lastCowrieFaces = roll.faces
        lastRollText = entry.id == "dayakattai"
            ? (val == 1 ? "1 (Daayam)" : (val == 12 ? "12 (Baran)" : "\(val)"))
            : (val == 8 ? "8 (Ashta)" : "\(val)")
        pendingThrows.append(val)
        selectedThrowIdx = 0

        if isBonusRoll(val) {
            status = "Rolled \(lastRollText)! Bonus roll — throw again!"
        } else {
            canRoll = false
            if !hasAnyLegalPlayerMove() {
                status = "Rolled \(val). No legal moves available — passing to AI."
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 550_000_000)
                    endPlayerTurn()
                }
            } else {
                status = "Rolled \(val). Tap Enter or tap your piece to apply \(pendingThrows)."
            }
        }
    }

    private func hasAnyLegalPlayerMove() -> Bool {
        for t in pendingThrows {
            if t == 1 && positions[0].contains(-1) { return true }
            if positions[0].contains(where: { $0 >= 0 && $0 + t <= finishIndex }) { return true }
        }
        return false
    }

    private func enterPiece() {
        guard canEnterWithSelectedThrow, let resIdx = positions[0].firstIndex(of: -1) else { return }
        applyMove(player: 0, pieceIdx: resIdx, throwIdx: selectedThrowIdx)
    }

    private func tapCell(r: Int, c: Int) {
        guard !canRoll && !isAITurn && !solved && !isLost else { return }
        guard pendingThrows.indices.contains(selectedThrowIdx) else { return }
        // Check if player tapped one of their active pieces at (r, c)
        for pIdx in 0..<positions[0].count {
            let pos = positions[0][pIdx]
            if pos >= 0 && pos < pathCount && spec.playerPaths[0][pos] == (r, c) {
                applyMove(player: 0, pieceIdx: pIdx, throwIdx: selectedThrowIdx)
                return
            }
        }
        // If tapped entry square and throw is 1, enter reserve piece
        if spec.playerPaths[0][0] == (r, c) && canEnterWithSelectedThrow {
            enterPiece()
        }
    }

    private func autoMovePlayer() {
        guard !canRoll && !isAITurn && !pendingThrows.isEmpty else { return }
        let orderedIndices = [selectedThrowIdx < pendingThrows.count ? selectedThrowIdx : 0]
            + pendingThrows.indices.filter { $0 != selectedThrowIdx }
        for tIdx in orderedIndices {
            let val = pendingThrows[tIdx]
            if let pIdx = positions[0].firstIndex(where: { $0 >= 0 && $0 + val <= finishIndex }) {
                applyMove(player: 0, pieceIdx: pIdx, throwIdx: tIdx)
                return
            } else if val == 1, let resIdx = positions[0].firstIndex(of: -1) {
                applyMove(player: 0, pieceIdx: resIdx, throwIdx: tIdx)
                return
            }
        }
        let dropIdx = selectedThrowIdx < pendingThrows.count ? selectedThrowIdx : 0
        pendingThrows.remove(at: dropIdx)
        selectedThrowIdx = 0
        if pendingThrows.isEmpty || !hasAnyLegalPlayerMove() { endPlayerTurn() }
    }

    private func applyMove(player: Int, pieceIdx: Int, throwIdx: Int) {
        let val = pendingThrows[throwIdx]
        let cur = positions[player][pieceIdx]
        let target: Int
        if cur == -1 {
            guard val == 1 else { status = "Need a 1 to enter from reserve."; return }
            target = 0
        } else {
            guard cur + val <= finishIndex else { status = "Exact roll needed for center sanctuary."; return }
            target = cur + val
        }

        positions[player][pieceIdx] = target
        pendingThrows.remove(at: throwIdx)
        selectedThrowIdx = 0

        // Check capture on target if on board & outside safe square
        resolveCaptures(player: player, target: target)

        if positions[player].allSatisfy({ $0 >= finishIndex }) {
            let won = player == 0
            if won { solved = true } else { isLost = true }
            if !hasRecorded {
                hasRecorded = true
                let s = elapsedNow()
                frozenSecs = s
                onComplete?(won, s)
            }
            status = won ? "All pieces reached sanctuary! Victory recorded." : "\(playerName(player)) finished first. Loss recorded."
            return
        }

        if player == 0 {
            if pendingThrows.isEmpty || !hasAnyLegalPlayerMove() {
                endPlayerTurn()
            } else {
                status = "Applied! Remaining throws: \(pendingThrows)"
            }
        }
    }

    private func resolveCaptures(player: Int, target: Int) {
        guard spec.playerPaths.indices.contains(player),
              target >= 0, target < spec.playerPaths[player].count else { return }
        let coord = spec.playerPaths[player][target]
        let key = "\(coord.0),\(coord.1)"
        guard !spec.safeCoords.contains(key) else { return }
        for opp in 0..<playerCount where opp != player && positions.indices.contains(opp) && spec.playerPaths.indices.contains(opp) {
            let oppMatches = positions[opp].indices.filter {
                let opPos = positions[opp][$0]
                return opPos >= 0 && opPos < spec.playerPaths[opp].count && spec.playerPaths[opp][opPos] == coord
            }
            if oppMatches.count == 1 {
                positions[opp][oppMatches[0]] = -1
                status = "\(playerName(player)) captured \(playerName(opp))!"
            }
        }
    }

    private func endPlayerTurn() {
        pendingThrows = []
        selectedThrowIdx = 0
        canRoll = false
        isAITurn = true
        turnTask?.cancel()
        turnTask = Task { @MainActor in
            for ai in 1..<playerCount {
                guard !solved && !isLost else { break }
                try? await Task.sleep(nanoseconds: 350_000_000)
                if Task.isCancelled { return }
                var aiRolls: [Int] = []
                while aiRolls.count < stageProfile.maximumRaceBonusRolls {
                    let r = rollCowrieValue().value
                    aiRolls.append(r)
                    if !isBonusRoll(r) { break }
                }
                for r in aiRolls {
                    guard !solved && !isLost && !Task.isCancelled && positions.indices.contains(ai) else { break }
                    let reserveIndex = positions[ai].firstIndex(of: -1)
                    let moveIndex = chooseSpiralAIPiece(player: ai, roll: r)
                    if r == 1, let reserveIndex, aiStrategyTier < 2 || moveIndex == nil {
                        positions[ai][reserveIndex] = 0
                        resolveCaptures(player: ai, target: 0)
                    } else if let idx = moveIndex {
                        positions[ai][idx] += r
                        resolveCaptures(player: ai, target: positions[ai][idx])
                    } else if r == 1, let reserveIndex {
                        positions[ai][reserveIndex] = 0
                        resolveCaptures(player: ai, target: 0)
                    }
                    if positions[ai].allSatisfy({ $0 >= finishIndex }) {
                        isLost = true
                        if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(false, s) }
                        status = "\(playerName(ai)) reached sanctuary first!"
                        isAITurn = false
                        return
                    }
                }
                status = "\(playerName(ai)) rolled \(aiRolls). Your turn!"
            }
            isAITurn = false
            canRoll = true
        }
    }

    private func chooseSpiralAIPiece(player: Int, roll: Int) -> Int? {
        guard positions.indices.contains(player) else { return nil }
        let candidates = positions[player].indices.filter { positionIndex in
            let position = positions[player][positionIndex]
            return position >= 0 && position + roll <= finishIndex
        }
        guard !candidates.isEmpty else { return nil }
        guard aiStrategyTier > 0 else { return candidates.first }
        return candidates.max { lhs, rhs in
            spiralAIMoveScore(player: player, pieceIndex: lhs, roll: roll)
                < spiralAIMoveScore(player: player, pieceIndex: rhs, roll: roll)
        }
    }

    private func spiralAIMoveScore(player: Int, pieceIndex: Int, roll: Int) -> Int {
        guard positions.indices.contains(player),
              positions[player].indices.contains(pieceIndex),
              spec.playerPaths.indices.contains(player) else { return 0 }
        let target = positions[player][pieceIndex] + roll
        guard target < spec.playerPaths[player].count else { return target }
        let coordinate = spec.playerPaths[player][target]
        let key = "\(coordinate.0),\(coordinate.1)"
        var score = target
        if !spec.safeCoords.contains(key) {
            let opponentsAtTarget = (0..<playerCount).filter { opponent in
                opponent != player &&
                positions.indices.contains(opponent) &&
                spec.playerPaths.indices.contains(opponent) &&
                positions[opponent].contains { position in
                    position >= 0 && position < spec.playerPaths[opponent].count && spec.playerPaths[opponent][position] == coordinate
                }
            }
            if opponentsAtTarget.count == 1 {
                score += pathCount * (1 + aiStrategyTier)
            } else if aiStrategyTier >= 2 && opponentsAtTarget.count > 1 {
                score -= pathCount
            }
        } else if aiStrategyTier >= 3 {
            score += pathCount / 4
        }
        return score
    }
}
