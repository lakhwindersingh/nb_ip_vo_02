import SwiftUI
import MazeGamesKit

// MARK: - Pillar 1 & Pillar 2 Interactive Game Boards (11 Games)

private func directionFrom(_ from: GridCoord, to: GridCoord) -> MazeDirection? {
    let dr = to.r - from.r
    let dc = to.c - from.c
    guard abs(dr) + abs(dc) == 1 else { return nil }
    if dr == -1 { return .up }
    if dr == 1 { return .down }
    if dc == -1 { return .left }
    return .right
}

private struct SonarPingRipple: View {
    let cellSize: CGFloat
    let center: CGPoint

    @State private var expansion: CGFloat = 0.08

    var body: some View {
        Circle()
            .stroke(MazeDesignTokens.accentGoldBright, lineWidth: max(1.5, cellSize * 0.045))
            .frame(width: cellSize * 3, height: cellSize * 3)
            .scaleEffect(expansion)
            .opacity(1 - expansion)
            .position(center)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .onAppear {
                withAnimation(.easeOut(duration: 0.85)) {
                    expansion = 1
                }
            }
    }
}

// MARK: 1. Hyperbolic Maze (Poincaré Disk View)

public struct HyperbolicMazeView: View {
    public let entry: MazeGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    @State private var state: HyperbolicMazeState
    @State private var startDate = Date()
    @State private var hintNode: Int?
    @State private var showRules = false
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("mazeshift_theme") private var themeRaw = MazeBoardTheme.obsidianSlate.rawValue
    private var theme: MazeBoardTheme { MazeBoardTheme(rawValue: themeRaw) ?? .obsidianSlate }

    public init(entry: MazeGameEntry, initialStage: Int = 1, onResult: @escaping (Int, Bool, Int) -> Void) {
        self.entry = entry
        self.initialStage = initialStage
        self.onResult = onResult
        _state = State(initialValue: HyperbolicMazeState.make(stage: initialStage))
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                MazeGameplayHUD(
                    title: entry.name,
                    stage: state.stage,
                    maxStages: entry.maxCampaignLevels,
                    moves: state.moves,
                    status: state.won
                        ? "Portal reached! Relics secured (\(state.collectedRelics)/\(state.targetRelics))."
                        : (state.lost ? "Caught by a Sapphire Hunter! Tap New / Reset." : "Relics: \(state.collectedRelics)/\(state.targetRelics) • Tap adjacent glowing node"),
                    onPrevStage: { loadStage(max(1, state.stage - 1)) },
                    onNextStage: { loadStage(min(entry.maxCampaignLevels, state.stage + 1)) },
                    onNew: { loadStage(state.stage) },
                    onHint: {
                        let neighbors = state.adjacency[state.playerNode]
                        if state.collectedRelics < state.targetRelics,
                           let relicN = neighbors.first(where: { state.relics.contains($0) && !state.hunters.contains($0) }) {
                            hintNode = relicN
                        } else {
                            hintNode = neighbors.first { !state.hunters.contains($0) }
                        }
                    },
                    onShowRules: { showRules = true }
                )

                GeometryReader { geo in
                    let side = min(geo.size.width, geo.size.height)
                    let pts = state.diskPositions
                    let unit = side * 0.44
                    let cx = side / 2
                    let cy = side / 2

                    ZStack {
                        #if canImport(UIKit)
                        if UIImage(named: "MazeBoard_PoincareRim") != nil {
                            Image("MazeBoard_PoincareRim")
                                .resizable()
                                .scaledToFit()
                                .opacity(colorScheme == .dark ? 0.92 : 0.88)
                        } else {
                            Circle()
                                .fill(theme.boardSurface(isDark: colorScheme == .dark))
                                .overlay(Circle().strokeBorder(MazeDesignTokens.accentGold.opacity(0.65), lineWidth: 2.5))
                        }
                        #else
                        Circle()
                            .fill(theme.boardSurface(isDark: colorScheme == .dark))
                            .overlay(Circle().strokeBorder(MazeDesignTokens.accentGold.opacity(0.65), lineWidth: 2.5))
                        #endif

                        Circle()
                            .fill(Color.black.opacity(colorScheme == .dark ? 0.25 : 0.12))
                            .padding(side * 0.06)

                        // Hyperbolic edges
                        Canvas { ctx, _ in
                            for u in 0..<state.adjacency.count {
                                let pu = CGPoint(x: cx + pts[u].x * unit, y: cy + pts[u].y * unit)
                                for v in state.adjacency[u] where u < v {
                                    let pv = CGPoint(x: cx + pts[v].x * unit, y: cy + pts[v].y * unit)
                                    var path = Path()
                                    path.move(to: pu)
                                    // Subtle inward geodesic curve toward disk center
                                    let mid = CGPoint(x: (pu.x + pv.x) * 0.47 + cx * 0.06, y: (pu.y + pv.y) * 0.47 + cy * 0.06)
                                    path.addQuadCurve(to: pv, control: mid)
                                    ctx.stroke(path, with: .color(theme.gridLineColor(isDark: colorScheme == .dark).opacity(1.8)), lineWidth: 1.8)
                                }
                            }
                        }

                        // Nodes
                        ForEach(0..<pts.count, id: \.self) { idx in
                            let pos = CGPoint(x: cx + pts[idx].x * unit, y: cy + pts[idx].y * unit)
                            let isAdj = state.adjacency[state.playerNode].contains(idx)
                            let distFactor = max(0.55, 1.0 - pts[idx].magnitude * 0.35)
                            let nodeDim = side * 0.11 * distFactor

                            Button {
                                guard state.move(to: idx) else { return }
                                hintNode = nil
                                if state.won || state.lost {
                                    onResult(state.stage, state.won, max(1, Int(Date().timeIntervalSince(startDate))))
                                }
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(isAdj ? MazeDesignTokens.accentGold.opacity(0.28) : Color.secondary.opacity(0.18))
                                        .overlay(Circle().strokeBorder(hintNode == idx ? Color.green : (isAdj ? MazeDesignTokens.accentGoldBright : Color.clear), lineWidth: 2.2))
                                        .frame(width: nodeDim, height: nodeDim)

                                    if idx == state.playerNode {
                                        MazeTokenView(role: .actorGold, cellSize: nodeDim * 1.1)
                                    } else if state.hunters.contains(idx) {
                                        MazeTokenView(role: .hunterSapphire, cellSize: nodeDim)
                                    } else if idx == state.portalNode {
                                        MazeTokenView(role: .portalExit, cellSize: nodeDim * (state.collectedRelics >= state.targetRelics ? 1.05 : 0.72))
                                    } else if state.relics.contains(idx) {
                                        MazeTokenView(role: .relicGold, cellSize: nodeDim * 1.2)
                                    }
                                }
                                .frame(width: max(36, nodeDim), height: max(36, nodeDim))
                                .contentShape(Circle())
                            }
                            .buttonStyle(.plain)
                            .position(pos)
                        }
                    }
                    .frame(width: side, height: side)
                }
                .aspectRatio(1, contentMode: .fit)
                .maze3DBoard(theme: theme)
                .mazeResponsiveBoard()
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .sheet(isPresented: $showRules) { MazeRulesCoachSheet(entry: entry) }
    }

    private func loadStage(_ s: Int) {
        state = HyperbolicMazeState.make(stage: s)
        startDate = Date()
        hintNode = nil
    }
}

// MARK: 2. Camera Shift + 3. Sliding Rooms + 4. Multi-Floor Citadel + 5. Morphing Labyrinth

public struct CameraShiftView: View {
    public let entry: MazeGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    @State private var state: CameraShiftState
    @State private var startDate = Date()
    @State private var showRules = false
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("mazeshift_theme") private var themeRaw = MazeBoardTheme.obsidianSlate.rawValue
    private var theme: MazeBoardTheme { MazeBoardTheme(rawValue: themeRaw) ?? .obsidianSlate }

    public init(entry: MazeGameEntry, initialStage: Int = 1, onResult: @escaping (Int, Bool, Int) -> Void) {
        self.entry = entry
        self.initialStage = initialStage
        self.onResult = onResult
        _state = State(initialValue: CameraShiftState.make(stage: initialStage))
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                MazeGameplayHUD(
                    title: entry.name,
                    stage: state.stage,
                    maxStages: entry.maxCampaignLevels,
                    moves: state.moves,
                    status: state.won ? "Cleared Camera Shift Stage \(state.stage)!" : (state.lastRejectedReason ?? "Tap adjacent open tiles to move; use Camera Pad to shift gold blocks."),
                    onPrevStage: { reset(max(1, state.stage - 1)) },
                    onNextStage: { reset(min(entry.maxCampaignLevels, state.stage + 1)) },
                    onNew: { reset(state.stage) },
                    onHint: { _ = state.shiftCamera(.right) },
                    onShowRules: { showRules = true }
                )

                gridView
                    .aspectRatio(1, contentMode: .fit)
                    .maze3DBoard(theme: theme)
                    .mazeResponsiveBoard()
                    .mazeDeadZonedSwipe { dir in
                        if state.stepHero(dir) && state.won {
                            onResult(state.stage, true, max(1, Int(Date().timeIntervalSince(startDate))))
                        }
                    }
                    .padding(.horizontal)

                HStack(spacing: 24) {
                    MazeCompassPad(title: "Hero") { dir in
                        if state.stepHero(dir) && state.won {
                            onResult(state.stage, true, max(1, Int(Date().timeIntervalSince(startDate))))
                        }
                    }
                    MazeCompassPad(title: "Camera") { dir in
                        _ = state.shiftCamera(dir)
                    }
                }
            }
            .padding(.vertical)
        }
        .sheet(isPresented: $showRules) { MazeRulesCoachSheet(entry: entry) }
    }

    private var gridView: some View {
        GeometryReader { geo in
            let cell = min(geo.size.width, geo.size.height) / CGFloat(state.cols)
            VStack(spacing: 0) {
                ForEach(0..<state.rows, id: \.self) { r in
                    HStack(spacing: 0) {
                        ForEach(0..<state.cols, id: \.self) { c in
                            let coord = GridCoord(r, c)
                            Button {
                                if let dir = directionFrom(state.player, to: coord) {
                                    if state.stepHero(dir) && state.won {
                                        onResult(state.stage, true, max(1, Int(Date().timeIntervalSince(startDate))))
                                    }
                                }
                            } label: {
                                ZStack {
                                    if state.staticWalls[r][c] {
                                        MazeWallBlockView(theme: theme)
                                    } else if state.linkedBlocks.contains(coord) {
                                        MazeWallBlockView(theme: theme, isGoldShift: true)
                                    } else {
                                        Rectangle()
                                            .fill(Color.clear)
                                            .overlay(Rectangle().strokeBorder(theme.gridLineColor(isDark: colorScheme == .dark), lineWidth: 0.6))
                                    }

                                    if coord == state.exit {
                                        MazeTokenView(role: .portalExit, cellSize: cell)
                                    }
                                    if coord == state.player {
                                        MazeTokenView(role: .actorGold, cellSize: cell)
                                    }
                                }
                                .frame(width: cell, height: cell)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    private func reset(_ s: Int) {
        state = CameraShiftState.make(stage: s)
        startDate = Date()
    }
}

public struct SlidingRoomsView: View {
    public let entry: MazeGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    @State private var state: SlidingRoomsState
    @State private var startDate = Date()
    @State private var showRules = false
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("mazeshift_theme") private var themeRaw = MazeBoardTheme.obsidianSlate.rawValue
    private var theme: MazeBoardTheme { MazeBoardTheme(rawValue: themeRaw) ?? .obsidianSlate }

    public init(entry: MazeGameEntry, initialStage: Int = 1, onResult: @escaping (Int, Bool, Int) -> Void) {
        self.entry = entry
        self.initialStage = initialStage
        self.onResult = onResult
        _state = State(initialValue: SlidingRoomsState.make(stage: initialStage))
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                MazeGameplayHUD(
                    title: entry.name,
                    stage: state.stage,
                    maxStages: entry.maxCampaignLevels,
                    moves: state.moves,
                    status: state.won ? "Escaped Sliding Rooms!" : (state.lastNotice ?? "Tap a room beside the empty gap to slide, Rotate badge to turn 90°, or step through doorway."),
                    onPrevStage: { reset(max(1, state.stage - 1)) },
                    onNextStage: { reset(min(entry.maxCampaignLevels, state.stage + 1)) },
                    onNew: { reset(state.stage) },
                    onHint: {
                        // Auto-slide a random room beside empty gap if needed
                        for c in state.emptyCoord.neighbors(rows: state.gridSize, cols: state.gridSize) {
                            if state.slideRoom(at: c) { break }
                        }
                    },
                    onShowRules: { showRules = true }
                )

                GeometryReader { geo in
                    let n = state.gridSize
                    let cell = (min(geo.size.width, geo.size.height) - CGFloat(n - 1) * 6) / CGFloat(n)
                    VStack(spacing: 6) {
                        ForEach(0..<n, id: \.self) { r in
                            HStack(spacing: 6) {
                                ForEach(0..<n, id: \.self) { c in
                                    let coord = GridCoord(r, c)
                                    if let room = state.rooms[r][c] {
                                        ZStack(alignment: .topTrailing) {
                                            Button {
                                                if state.moveHero(to: coord) {
                                                    if state.won { onResult(state.stage, true, max(1, Int(Date().timeIntervalSince(startDate)))) }
                                                } else {
                                                    _ = state.slideRoom(at: coord)
                                                }
                                            } label: {
                                                ZStack {
                                                    RoundedRectangle(cornerRadius: 10)
                                                        .fill(room.isExit ? MazeDesignTokens.accentEmerald.opacity(0.22) : Color.secondary.opacity(0.18))
                                                        .overlay(
                                                            RoundedRectangle(cornerRadius: 10)
                                                                .strokeBorder(state.canHeroMove(to: coord) ? Color.green : MazeDesignTokens.accentGold.opacity(0.45), lineWidth: state.canHeroMove(to: coord) ? 2.5 : 1)
                                                        )

                                                    // Draw doorway bars on N/S/E/W edges
                                                    if room.doors.contains(.up) { Capsule().fill(MazeDesignTokens.accentGoldBright).frame(width: cell * 0.28, height: 6).frame(maxHeight: .infinity, alignment: .top) }
                                                    if room.doors.contains(.down) { Capsule().fill(MazeDesignTokens.accentGoldBright).frame(width: cell * 0.28, height: 6).frame(maxHeight: .infinity, alignment: .bottom) }
                                                    if room.doors.contains(.left) { Capsule().fill(MazeDesignTokens.accentGoldBright).frame(width: 6, height: cell * 0.28).frame(maxWidth: .infinity, alignment: .leading) }
                                                    if room.doors.contains(.right) { Capsule().fill(MazeDesignTokens.accentGoldBright).frame(width: 6, height: cell * 0.28).frame(maxWidth: .infinity, alignment: .trailing) }

                                                    if room.isExit {
                                                        MazeTokenView(role: .portalExit, cellSize: cell * 0.56)
                                                    }
                                                    if state.playerRoomCoord == coord {
                                                        MazeTokenView(role: .actorGold, cellSize: cell * 0.56)
                                                    }
                                                }
                                                .frame(width: cell, height: cell)
                                                .contentShape(Rectangle())
                                            }
                                            .buttonStyle(.plain)

                                            if !room.isExit {
                                                Button {
                                                    _ = state.rotateRoom(at: coord)
                                                } label: {
                                                    Image(systemName: "rotate.right.fill")
                                                        .font(.caption2.bold())
                                                        .padding(6)
                                                        .frame(width: 44, height: 44)
                                                        .background(Circle().fill(Color.black.opacity(colorScheme == .dark ? 0.55 : 0.25)))
                                                        .foregroundStyle(.white)
                                                }
                                                .buttonStyle(.plain)
                                                .padding(4)
                                                .accessibilityLabel("Rotate room")
                                            }
                                        }
                                        .frame(width: cell, height: cell)
                                    } else {
                                        RoundedRectangle(cornerRadius: 10)
                                            .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                                            .foregroundStyle(.secondary.opacity(0.4))
                                            .frame(width: cell, height: cell)
                                    }
                                }
                            }
                        }
                    }
                }
                .aspectRatio(1, contentMode: .fit)
                .maze3DBoard(theme: theme)
                .mazeResponsiveBoard()
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .sheet(isPresented: $showRules) { MazeRulesCoachSheet(entry: entry) }
    }

    private func reset(_ s: Int) {
        state = SlidingRoomsState.make(stage: s)
        startDate = Date()
    }
}

public struct MultiFloorCitadelView: View {
    public let entry: MazeGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    @State private var state: MultiFloorCitadelState
    @State private var previewFloor: Int = 0
    @State private var startDate = Date()
    @State private var showRules = false
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("mazeshift_theme") private var themeRaw = MazeBoardTheme.obsidianSlate.rawValue
    private var theme: MazeBoardTheme { MazeBoardTheme(rawValue: themeRaw) ?? .obsidianSlate }

    public init(entry: MazeGameEntry, initialStage: Int = 1, onResult: @escaping (Int, Bool, Int) -> Void) {
        self.entry = entry
        self.initialStage = initialStage
        self.onResult = onResult
        _state = State(initialValue: MultiFloorCitadelState.make(stage: initialStage))
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                MazeGameplayHUD(
                    title: entry.name,
                    stage: state.stage,
                    maxStages: entry.maxCampaignLevels,
                    moves: state.moves,
                    status: state.won ? "Citadel Sanctum Conquered!" : "Floor \(state.currentFloor + 1)/3 • Switch Polarity: \(state.switchParity ? "B" : "A")",
                    onPrevStage: { reset(max(1, state.stage - 1)) },
                    onNextStage: { reset(min(entry.maxCampaignLevels, state.stage + 1)) },
                    onNew: { reset(state.stage) },
                    onHint: { previewFloor = state.currentFloor },
                    onShowRules: { showRules = true }
                )

                Picker("Preview Floor", selection: $previewFloor) {
                    Text("Floor 1").tag(0)
                    Text("Floor 2").tag(1)
                    Text("Floor 3").tag(2)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                GeometryReader { geo in
                    let n = state.gridSize
                    let cell = min(geo.size.width, geo.size.height) / CGFloat(n)
                    VStack(spacing: 0) {
                        ForEach(0..<n, id: \.self) { r in
                            HStack(spacing: 0) {
                                ForEach(0..<n, id: \.self) { c in
                                    let coord = GridCoord(r, c)
                                    let walk = state.isWalkable(floor: previewFloor, coord: coord)
                                    Button {
                                        guard previewFloor == state.currentFloor,
                                              let dir = directionFrom(state.player, to: coord) else { return }
                                        if state.step(dir) {
                                            previewFloor = state.currentFloor
                                            if state.won { onResult(state.stage, true, max(1, Int(Date().timeIntervalSince(startDate)))) }
                                        }
                                    } label: {
                                        ZStack {
                                            if !walk {
                                                MazeWallBlockView(theme: theme)
                                            } else {
                                                Rectangle()
                                                    .fill(Color.clear)
                                                    .overlay(Rectangle().strokeBorder(theme.gridLineColor(isDark: colorScheme == .dark), lineWidth: 0.6))
                                            }

                                            if coord == state.runeSwitches[previewFloor] {
                                                Image(systemName: "switch.2").foregroundStyle(MazeDesignTokens.accentGoldBright)
                                            }
                                            if previewFloor < 2 && coord == state.stairsUp[previewFloor] {
                                                Image(systemName: "stairs").foregroundStyle(MazeDesignTokens.accentBrandDark)
                                            }
                                            if previewFloor == state.exitFloor && coord == state.exitCoord {
                                                MazeTokenView(role: .portalExit, cellSize: cell)
                                            }
                                            if previewFloor == state.currentFloor && coord == state.player {
                                                MazeTokenView(role: .actorGold, cellSize: cell)
                                            }
                                        }
                                        .frame(width: cell, height: cell)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }
                .aspectRatio(1, contentMode: .fit)
                .maze3DBoard(theme: theme)
                .mazeResponsiveBoard()
                .mazeDeadZonedSwipe { dir in
                    if previewFloor == state.currentFloor && state.step(dir) {
                        previewFloor = state.currentFloor
                        if state.won { onResult(state.stage, true, max(1, Int(Date().timeIntervalSince(startDate)))) }
                    }
                }
                .padding(.horizontal)

                MazeCompassPad(title: "Move") { dir in
                    previewFloor = state.currentFloor
                    if state.step(dir) {
                        previewFloor = state.currentFloor
                        if state.won { onResult(state.stage, true, max(1, Int(Date().timeIntervalSince(startDate)))) }
                    }
                }
            }
            .padding(.vertical)
        }
        .sheet(isPresented: $showRules) { MazeRulesCoachSheet(entry: entry) }
    }

    private func reset(_ s: Int) {
        state = MultiFloorCitadelState.make(stage: s)
        previewFloor = 0
        startDate = Date()
    }
}

public struct MorphingLabyrinthView: View {
    public let entry: MazeGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    @State private var state: MorphingLabyrinthState
    @State private var startDate = Date()
    @State private var showRules = false
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("mazeshift_theme") private var themeRaw = MazeBoardTheme.obsidianSlate.rawValue
    private var theme: MazeBoardTheme { MazeBoardTheme(rawValue: themeRaw) ?? .obsidianSlate }

    public init(entry: MazeGameEntry, initialStage: Int = 1, onResult: @escaping (Int, Bool, Int) -> Void) {
        self.entry = entry
        self.initialStage = initialStage
        self.onResult = onResult
        _state = State(initialValue: MorphingLabyrinthState.make(stage: initialStage))
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                MazeGameplayHUD(
                    title: entry.name,
                    stage: state.stage,
                    maxStages: entry.maxCampaignLevels,
                    moves: state.moves,
                    status: state.won ? "Rhythmic Exit Reached!" : "Beat \(state.beat) • Amber phase gates cycle every 2–3 beats.",
                    onPrevStage: { reset(max(1, state.stage - 1)) },
                    onNextStage: { reset(min(entry.maxCampaignLevels, state.stage + 1)) },
                    onNew: { reset(state.stage) },
                    onHint: { _ = state.step(nil) },
                    onShowRules: { showRules = true }
                )

                GeometryReader { geo in
                    let n = state.gridSize
                    let cell = min(geo.size.width, geo.size.height) / CGFloat(n)
                    VStack(spacing: 0) {
                        ForEach(0..<n, id: \.self) { r in
                            HStack(spacing: 0) {
                                ForEach(0..<n, id: \.self) { c in
                                    let coord = GridCoord(r, c)
                                    let isGate = state.phaseGates[coord] != nil
                                    let closedGate = state.isGateClosed(coord, atBeat: state.beat)

                                    Button {
                                        if let dir = directionFrom(state.player, to: coord), state.step(dir), state.won {
                                            onResult(state.stage, true, max(1, Int(Date().timeIntervalSince(startDate))))
                                        }
                                    } label: {
                                        ZStack {
                                            if state.baseWalls[r][c] {
                                                MazeWallBlockView(theme: theme)
                                            } else if closedGate {
                                                MazeWallBlockView(theme: theme, isGoldShift: true)
                                                    .overlay(Color.red.opacity(0.28))
                                            } else {
                                                Rectangle()
                                                    .fill(isGate ? MazeDesignTokens.accentGold.opacity(0.22) : Color.clear)
                                                    .overlay(Rectangle().strokeBorder(theme.gridLineColor(isDark: colorScheme == .dark), lineWidth: 0.6))
                                            }
                                            if coord == state.exit { MazeTokenView(role: .portalExit, cellSize: cell) }
                                            if coord == state.player { MazeTokenView(role: .actorGold, cellSize: cell) }
                                        }
                                        .frame(width: cell, height: cell)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }
                .aspectRatio(1, contentMode: .fit)
                .maze3DBoard(theme: theme)
                .mazeResponsiveBoard()
                .mazeDeadZonedSwipe { dir in
                    if state.step(dir) && state.won { onResult(state.stage, true, max(1, Int(Date().timeIntervalSince(startDate)))) }
                }
                .padding(.horizontal)

                MazeCompassPad(title: "Step", onDirection: { dir in
                    if state.step(dir) && state.won { onResult(state.stage, true, max(1, Int(Date().timeIntervalSince(startDate)))) }
                }, onWait: {
                    _ = state.step(nil)
                })
            }
            .padding(.vertical)
        }
        .sheet(isPresented: $showRules) { MazeRulesCoachSheet(entry: entry) }
    }

    private func reset(_ s: Int) {
        state = MorphingLabyrinthState.make(stage: s)
        startDate = Date()
    }
}

// MARK: - Pillar 2: Stealth, Darkness & Sensory Navigation (6 Games Unified View)

public struct SensoryStealthGameView: View {
    public let entry: MazeGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    @State private var acoustic: AcousticStalkerState
    @State private var blind: BlindEchoState
    @State private var flash: FlashMemoryState
    @State private var whiteOut: WhiteOutHiddenState
    @State private var torch: TorchRadiusState
    @State private var guardState: GuardConesState
    @State private var peekTimerTask: Task<Void, Never>?
    @State private var flashRevealOpacity: Double = 1
    @State private var sonarPulseOrigin: GridCoord?
    @State private var sonarPulseID = 0
    @State private var startDate = Date()
    @State private var showRules = false
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("mazeshift_theme") private var themeRaw = MazeBoardTheme.obsidianSlate.rawValue
    private var theme: MazeBoardTheme { MazeBoardTheme(rawValue: themeRaw) ?? .obsidianSlate }

    public init(entry: MazeGameEntry, initialStage: Int = 1, onResult: @escaping (Int, Bool, Int) -> Void) {
        self.entry = entry
        self.initialStage = initialStage
        self.onResult = onResult
        _acoustic = State(initialValue: AcousticStalkerState.make(stage: initialStage))
        _blind = State(initialValue: BlindEchoState.make(stage: initialStage))
        _flash = State(initialValue: FlashMemoryState.make(stage: initialStage))
        _whiteOut = State(initialValue: WhiteOutHiddenState.make(stage: initialStage))
        _torch = State(initialValue: TorchRadiusState.make(stage: initialStage))
        _guardState = State(initialValue: GuardConesState.make(stage: initialStage))
    }

    private var activeStage: Int {
        switch entry.id {
        case "acoustic_stalker": acoustic.stage
        case "blind_echo": blind.stage
        case "flash_memory": flash.stage
        case "whiteout_hidden_path": whiteOut.stage
        case "torch_radius": torch.stage
        default: guardState.stage
        }
    }

    private var activeMoves: Int {
        switch entry.id {
        case "acoustic_stalker": acoustic.moves
        case "blind_echo": blind.moves
        case "flash_memory": flash.moves
        case "whiteout_hidden_path": whiteOut.moves
        case "torch_radius": torch.moves
        default: guardState.moves
        }
    }

    private var statusText: String {
        switch entry.id {
        case "acoustic_stalker":
            if acoustic.won { return "Escaped the Acoustic Stalker!" }
            if acoustic.lost { return "The Stalker heard and caught you!" }
            return "Stance: \(acoustic.isSprinting ? "SPRINT (Loud)" : "Tiptoe (Silent)") • Alert: \(acoustic.alertLevel)"
        case "blind_echo":
            return blind.won ? "Blind Echo solved in \(blind.moves) steps!" : blind.lastEchoMessage
        case "flash_memory":
            if flash.won { return "Navigated darkness! Shields left: \(flash.shields)" }
            if flash.lost { return "No shields left — tap New / Reset!" }
            return flash.isFlashing ? "Memorize layout now — lights dimming..." : "Darkness! Shields: \(flash.shields)/3"
        case "whiteout_hidden_path":
            return whiteOut.won ? "Hidden Path cleared!" : "Sonar Pings: \(whiteOut.sonarPingsLeft) • Tap adjacent tile to probe"
        case "torch_radius":
            return torch.won ? "Beacon Reached!" : "Torch Radius: \(torch.radius) • Gather embers to stay bright"
        default:
            if guardState.won { return "Infiltrated unseen!" }
            if guardState.lost { return "Spotted 3 times — Mission failed!" }
            return "Lives: \(guardState.lives)/3 • Avoid sapphire vision cones"
        }
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                MazeGameplayHUD(
                    title: entry.name,
                    stage: activeStage,
                    maxStages: entry.maxCampaignLevels,
                    moves: activeMoves,
                    status: statusText,
                    onPrevStage: { reload(stage: max(1, activeStage - 1)) },
                    onNextStage: { reload(stage: min(entry.maxCampaignLevels, activeStage + 1)) },
                    onNew: { reload(stage: activeStage) },
                    onHint: { triggerHint() },
                    onShowRules: { showRules = true }
                )

                if entry.id == "acoustic_stalker" {
                    Toggle("Sprint Stance (2 tiles, Loud Radius 4)", isOn: $acoustic.isSprinting)
                        .font(.caption.bold())
                        .padding(.horizontal)
                } else if entry.id == "whiteout_hidden_path" {
                    Button("Fire Sonar Ping (\(whiteOut.sonarPingsLeft) left)") {
                        triggerSonarPing()
                    }
                    .buttonStyle(MazeSecondaryButtonStyle(tint: MazeDesignTokens.accentGold))
                    .disabled(whiteOut.sonarPingsLeft <= 0)
                }

                stealthGrid
                    .aspectRatio(1, contentMode: .fit)
                    .maze3DBoard(theme: theme)
                    .mazeResponsiveBoard()
                    .mazeDeadZonedSwipe { dir in handleMove(dir) }
                    .padding(.horizontal)

                if entry.id == "blind_echo" && !blind.stepLog.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(blind.stepLog, id: \.self) { log in
                                Text(log)
                                    .font(.caption2.monospaced())
                                    .padding(.horizontal, 8).padding(.vertical, 4)
                                    .background(Capsule().fill(Color.secondary.opacity(0.15)))
                            }
                        }
                        .padding(.horizontal)
                    }
                }

                MazeCompassPad(
                    title: "Step",
                    onDirection: { dir in handleMove(dir) },
                    onWait: entry.id == "guard_cones" ? { handleWait() } : nil
                )
            }
            .padding(.vertical)
        }
        .onAppear {
            if entry.id == "flash_memory" { scheduleFlashOff() }
        }
        .onDisappear {
            peekTimerTask?.cancel()
            peekTimerTask = nil
        }
        .sheet(isPresented: $showRules) { MazeRulesCoachSheet(entry: entry) }
    }

    @ViewBuilder
    private var stealthGrid: some View {
        let n: Int = {
            switch entry.id {
            case "acoustic_stalker": return acoustic.gridSize
            case "blind_echo": return blind.gridSize
            case "flash_memory": return flash.gridSize
            case "whiteout_hidden_path": return whiteOut.gridSize
            case "torch_radius": return torch.gridSize
            default: return guardState.gridSize
            }
        }()

        GeometryReader { geo in
            let cell = min(geo.size.width, geo.size.height) / CGFloat(n)
            let guardRays = entry.id == "guard_cones" ? guardState.visionRays : []

            ZStack {
                if entry.id == "torch_radius" {
                    RadialGradient(
                        stops: [
                            .init(color: MazeDesignTokens.accentGoldBright.opacity(0.30), location: 0),
                            .init(color: MazeDesignTokens.accentGold.opacity(0.17), location: 0.52),
                            .init(color: MazeDesignTokens.accentGold.opacity(0.04), location: 0.86),
                            .init(color: .clear, location: 1)
                        ],
                        center: UnitPoint(
                            x: (CGFloat(torch.player.c) + 0.5) / CGFloat(n),
                            y: (CGFloat(torch.player.r) + 0.5) / CGFloat(n)
                        ),
                        startRadius: cell * 0.08,
                        endRadius: cell * CGFloat(torch.radius + 1)
                    )
                    .allowsHitTesting(false)
                }

                if entry.id == "guard_cones" {
                    Canvas { context, _ in
                        for (patrol, ray) in zip(guardState.guards, guardRays) where !ray.isEmpty {
                            let start = CGPoint(
                                x: (CGFloat(patrol.coord.c) + 0.5) * cell,
                                y: (CGFloat(patrol.coord.r) + 0.5) * cell
                            )
                            guard let lastTile = ray.last else { continue }
                            let end = CGPoint(
                                x: (CGFloat(lastTile.c) + 0.5) * cell,
                                y: (CGFloat(lastTile.r) + 0.5) * cell
                            )
                            let dx = end.x - start.x
                            let dy = end.y - start.y
                            let length = max(1, hypot(dx, dy))
                            let perpendicular = CGPoint(x: -dy / length, y: dx / length)
                            let nearHalfWidth = cell * 0.30
                            let farHalfWidth = cell * 0.10
                            var shaft = Path()
                            shaft.move(to: CGPoint(x: start.x + perpendicular.x * nearHalfWidth, y: start.y + perpendicular.y * nearHalfWidth))
                            shaft.addLine(to: CGPoint(x: end.x + perpendicular.x * farHalfWidth, y: end.y + perpendicular.y * farHalfWidth))
                            shaft.addLine(to: CGPoint(x: end.x - perpendicular.x * farHalfWidth, y: end.y - perpendicular.y * farHalfWidth))
                            shaft.addLine(to: CGPoint(x: start.x - perpendicular.x * nearHalfWidth, y: start.y - perpendicular.y * nearHalfWidth))
                            shaft.closeSubpath()
                            context.fill(
                                shaft,
                                with: .linearGradient(
                                    Gradient(colors: [MazeDesignTokens.accentGoldBright.opacity(0.34), MazeDesignTokens.accentGoldBright.opacity(0.04)]),
                                    startPoint: start,
                                    endPoint: end
                                )
                            )
                        }
                    }
                    .allowsHitTesting(false)
                }

                VStack(spacing: 0) {
                    ForEach(0..<n, id: \.self) { r in
                        HStack(spacing: 0) {
                            ForEach(0..<n, id: \.self) { c in
                                let coord = GridCoord(r, c)
                                cellButton(coord: coord, cell: cell)
                            }
                        }
                    }
                }

                if entry.id == "whiteout_hidden_path", let origin = sonarPulseOrigin {
                    SonarPingRipple(
                        cellSize: cell,
                        center: CGPoint(x: (CGFloat(origin.c) + 0.5) * cell, y: (CGFloat(origin.r) + 0.5) * cell)
                    )
                    .id(sonarPulseID)
                }
            }
        }
    }

    @ViewBuilder
    private func cellButton(coord: GridCoord, cell: CGFloat) -> some View {
        let playerCoord: GridCoord = {
            switch entry.id {
            case "acoustic_stalker": return acoustic.player
            case "blind_echo": return blind.hiddenPlayer
            case "flash_memory": return flash.player
            case "whiteout_hidden_path": return whiteOut.player
            case "torch_radius": return torch.player
            default: return guardState.player
            }
        }()

        Button {
            if let dir = directionFrom(playerCoord, to: coord) {
                handleMove(dir)
            }
        } label: {
            ZStack {
                cellBackground(coord: coord)
                cellOverlay(coord: coord, cell: cell)
            }
            .frame(width: cell, height: cell)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(cellAccessibilityLabel(coord: coord, playerCoord: playerCoord))
        .accessibilityHint(directionFrom(playerCoord, to: coord) == nil ? "Use the directional controls to move one adjacent cell." : "Activate to move one cell toward this location.")
    }

    private func cellAccessibilityLabel(coord: GridCoord, playerCoord: GridCoord) -> String {
        let location = "Row \(coord.r + 1), column \(coord.c + 1)"
        if coord == playerCoord { return "\(location), your position" }

        switch entry.id {
        case "acoustic_stalker":
            if coord == acoustic.exit { return "\(location), exit" }
            if coord == acoustic.stalker { return "\(location), acoustic stalker" }
            return "\(location), \(acoustic.walls[coord.r][coord.c] ? "wall" : "open path")"
        case "blind_echo":
            if coord == blind.exit { return "\(location), exit" }
            return "\(location), \(blind.walls[coord.r][coord.c] ? "wall" : "open path")"
        case "flash_memory":
            guard flash.isFlashing else { return "\(location), hidden tile" }
            if flash.walls[coord.r][coord.c] { return "\(location), wall" }
            if coord == flash.exit { return "\(location), exit" }
            if flash.traps.contains(coord) { return "\(location), hazard" }
            return "\(location), open path"
        case "whiteout_hidden_path":
            if coord == whiteOut.exit { return "\(location), exit" }
            if whiteOut.revealedWalls.contains(coord) { return "\(location), revealed wall" }
            if whiteOut.revealedOpen.contains(coord) { return "\(location), revealed path" }
            return "\(location), unknown tile"
        case "torch_radius":
            guard torch.isVisible(coord) else { return "\(location), dark unexplored area" }
            if torch.walls[coord.r][coord.c] { return "\(location), wall" }
            if coord == torch.exit { return "\(location), exit" }
            if torch.embers.contains(coord) { return "\(location), ember" }
            return "\(location), visible path"
        default:
            if coord == guardState.exit { return "\(location), exit" }
            if guardState.guards.contains(where: { $0.coord == coord }) { return "\(location), guard" }
            return "\(location), \(guardState.walls[coord.r][coord.c] ? "wall" : "open path")"
        }
    }

    @ViewBuilder
    private func cellBackground(coord: GridCoord) -> some View {
        let isDarkMode = colorScheme == .dark
        let isWall: Bool = {
            switch entry.id {
            case "acoustic_stalker": return acoustic.walls[coord.r][coord.c]
            case "blind_echo": return blind.walls[coord.r][coord.c]
            case "flash_memory": return (flashRevealOpacity > 0 || coord == flash.player) && flash.walls[coord.r][coord.c]
            case "whiteout_hidden_path": return whiteOut.revealedWalls.contains(coord)
            case "torch_radius": return torch.isVisible(coord) && torch.walls[coord.r][coord.c]
            default: return guardState.walls[coord.r][coord.c]
            }
        }()

        if isWall {
            MazeWallBlockView(theme: theme)
                .opacity(entry.id == "flash_memory" ? flashRevealOpacity : 1)
        } else {
            let tint: Color = {
                switch entry.id {
                case "flash_memory":
                    return coord == flash.player ? Color.clear : Color.black.opacity(flash.isFlashing ? 0.92 * (1 - flashRevealOpacity) : 0.92)
                case "whiteout_hidden_path":
                    return whiteOut.revealedOpen.contains(coord) ? MazeDesignTokens.accentGold.opacity(0.18) : Color.clear
                case "torch_radius":
                    return torch.isVisible(coord) ? Color.clear : Color.black.opacity(0.97)
                default:
                    return Color.clear
                }
            }()
            Rectangle()
                .fill(tint)
                .overlay(Rectangle().strokeBorder(theme.gridLineColor(isDark: isDarkMode), lineWidth: 0.55))
        }
    }

    @ViewBuilder
    private func cellOverlay(coord: GridCoord, cell: CGFloat) -> some View {
        switch entry.id {
        case "acoustic_stalker":
            if coord == acoustic.exit { MazeTokenView(role: .portalExit, cellSize: cell) }
            if coord == acoustic.stalker { MazeTokenView(role: .hunterSapphire, cellSize: cell) }
            if coord == acoustic.player { MazeTokenView(role: .actorGold, cellSize: cell) }
        case "blind_echo":
            if coord == blind.exit { MazeTokenView(role: .portalExit, cellSize: cell) }
            if blind.revealPeekUsed && coord == blind.hiddenPlayer { MazeTokenView(role: .actorGold, cellSize: cell) }
        case "flash_memory":
            if flash.isFlashing && flash.traps.contains(coord) { MazeTokenView(role: .trapHazard, cellSize: cell).opacity(flashRevealOpacity) }
            if flash.isFlashing && coord == flash.exit { MazeTokenView(role: .portalExit, cellSize: cell).opacity(flashRevealOpacity) }
            if coord == flash.player { MazeTokenView(role: .actorGold, cellSize: cell) }
        case "whiteout_hidden_path":
            if coord == whiteOut.exit { MazeTokenView(role: .portalExit, cellSize: cell) }
            if coord == whiteOut.player { MazeTokenView(role: .actorGold, cellSize: cell) }
        case "torch_radius":
            if torch.isVisible(coord) && torch.embers.contains(coord) { MazeTokenView(role: .relicGold, cellSize: cell) }
            if (torch.isVisible(coord) || torch.won) && coord == torch.exit { MazeTokenView(role: .portalExit, cellSize: cell) }
            if torch.visited.contains(coord) && coord != torch.player {
                Circle().fill(MazeDesignTokens.accentGold.opacity(0.35)).frame(width: cell * 0.16, height: cell * 0.16)
            }
            if coord == torch.player { MazeTokenView(role: .actorGold, cellSize: cell) }
        default:
            if coord == guardState.exit { MazeTokenView(role: .portalExit, cellSize: cell) }
            if guardState.guards.contains(where: { $0.coord == coord }) { MazeTokenView(role: .hunterSapphire, cellSize: cell) }
            if coord == guardState.player { MazeTokenView(role: .actorGold, cellSize: cell) }
        }
    }

    private func handleMove(_ dir: MazeDirection) {
        switch entry.id {
        case "acoustic_stalker":
            if acoustic.step(dir) && (acoustic.won || acoustic.lost) {
                onResult(acoustic.stage, acoustic.won, max(1, Int(Date().timeIntervalSince(startDate))))
            }
        case "blind_echo":
            _ = blind.step(dir)
            if blind.won { onResult(blind.stage, true, max(1, Int(Date().timeIntervalSince(startDate)))) }
        case "flash_memory":
            if flash.step(dir) && (flash.won || flash.lost) {
                onResult(flash.stage, flash.won, max(1, Int(Date().timeIntervalSince(startDate))))
            }
        case "whiteout_hidden_path":
            _ = whiteOut.step(dir)
            if whiteOut.won { onResult(whiteOut.stage, true, max(1, Int(Date().timeIntervalSince(startDate)))) }
        case "torch_radius":
            if torch.step(dir) && torch.won {
                onResult(torch.stage, true, max(1, Int(Date().timeIntervalSince(startDate))))
            }
        default:
            if guardState.step(dir) && (guardState.won || guardState.lost) {
                onResult(guardState.stage, guardState.won, max(1, Int(Date().timeIntervalSince(startDate))))
            }
        }
    }

    private func handleWait() {
        if guardState.step(nil) && (guardState.won || guardState.lost) {
            onResult(guardState.stage, guardState.won, max(1, Int(Date().timeIntervalSince(startDate))))
        }
    }

    private func triggerHint() {
        switch entry.id {
        case "blind_echo":
            blind.revealPeekUsed = true
        case "flash_memory":
            flash.isFlashing = true
            scheduleFlashOff()
        case "whiteout_hidden_path":
            triggerSonarPing()
        case "torch_radius":
            torch.radius = 3
        default:
            break
        }
    }

    private func reload(stage s: Int) {
        startDate = Date()
        switch entry.id {
        case "acoustic_stalker": acoustic = AcousticStalkerState.make(stage: s)
        case "blind_echo": blind = BlindEchoState.make(stage: s)
        case "flash_memory":
            flash = FlashMemoryState.make(stage: s)
            flashRevealOpacity = 1
            scheduleFlashOff()
        case "whiteout_hidden_path":
            whiteOut = WhiteOutHiddenState.make(stage: s)
            sonarPulseOrigin = nil
        case "torch_radius": torch = TorchRadiusState.make(stage: s)
        default: guardState = GuardConesState.make(stage: s)
        }
    }

    private func scheduleFlashOff() {
        peekTimerTask?.cancel()
        flashRevealOpacity = 1
        peekTimerTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.4))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.8)) {
                flashRevealOpacity = 0
            }
            try? await Task.sleep(for: .milliseconds(800))
            if !Task.isCancelled { flash.isFlashing = false }
        }
    }

    private func triggerSonarPing() {
        let origin = whiteOut.player
        guard whiteOut.triggerSonarPing() else { return }
        sonarPulseOrigin = origin
        sonarPulseID += 1
    }
}
