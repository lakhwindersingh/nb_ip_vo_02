import Combine
import SwiftUI
import MazeGamesKit

// MARK: - Pillar 3 & Pillar 4 Interactive Game Boards (9 Games)

private func gridStepDir(_ from: GridCoord, to: GridCoord) -> MazeDirection? {
    let dr = to.r - from.r
    let dc = to.c - from.c
    guard abs(dr) + abs(dc) == 1 else { return nil }
    if dr == -1 { return .up }
    if dr == 1 { return .down }
    if dc == -1 { return .left }
    return .right
}

// MARK: 12. Swarm Tide (Liquid War Gradient Swarm)

public struct SwarmTideView: View {
    public let entry: MazeGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    @State private var state: SwarmTideState
    @State private var startDate = Date()
    @State private var showRules = false
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("mazeshift_theme") private var themeRaw = MazeBoardTheme.obsidianSlate.rawValue
    private var theme: MazeBoardTheme { MazeBoardTheme(rawValue: themeRaw) ?? .obsidianSlate }
    private let timer = Timer.publish(every: 0.22, on: .main, in: .common).autoconnect()

    public init(entry: MazeGameEntry, initialStage: Int = 1, onResult: @escaping (Int, Bool, Int) -> Void) {
        self.entry = entry
        self.initialStage = initialStage
        self.onResult = onResult
        _state = State(initialValue: SwarmTideState.make(stage: initialStage))
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                MazeGameplayHUD(
                    title: entry.name,
                    stage: state.stage,
                    maxStages: entry.maxCampaignLevels,
                    moves: state.ticks,
                    status: state.won ? "Total Fluid Dominance!" : (state.lost ? "Swarm Consumed!" : "Gold Swarm: \(state.playerCount) • Enemy Swarm: \(state.enemyCount) • Tap to move Gold Beacon"),
                    onPrevStage: { reset(max(1, state.stage - 1)) },
                    onNextStage: { reset(min(entry.maxCampaignLevels, state.stage + 1)) },
                    onNew: { reset(state.stage) },
                    onHint: { state.setBeacon(state.enemyBeacon) },
                    onShowRules: { showRules = true }
                )

                GeometryReader { geo in
                    let n = state.gridSize
                    let cell = min(geo.size.width, geo.size.height) / CGFloat(n)
                    ZStack {
                        VStack(spacing: 0) {
                            ForEach(0..<n, id: \.self) { r in
                                HStack(spacing: 0) {
                                    ForEach(0..<n, id: \.self) { c in
                                        let coord = GridCoord(r, c)
                                        Button {
                                            state.setBeacon(coord)
                                        } label: {
                                            ZStack {
                                                if state.walls[r][c] {
                                                    MazeWallBlockView(theme: theme)
                                                } else {
                                                    Rectangle()
                                                        .fill(Color.clear)
                                                        .overlay(Rectangle().strokeBorder(theme.gridLineColor(isDark: colorScheme == .dark), lineWidth: 0.45))
                                                }
                                            }
                                            .frame(width: cell, height: cell)
                                            .contentShape(Rectangle())
                                        }
                                        .buttonStyle(.plain)
                                        .disabled(state.won || state.lost || state.walls[r][c])
                                        .accessibilityLabel(state.walls[r][c] ? "Blocked cell, row \(r + 1), column \(c + 1)" : "Set beacon to row \(r + 1), column \(c + 1)")
                                    }
                                }
                            }
                        }

                        // Particles (0.26 * cell proportional scale)
                        ForEach(Array(state.particles.enumerated()), id: \.offset) { idx, p in
                            let color: Color = p.team == 0 ? MazeDesignTokens.accentGoldBright : (p.team == 1 ? MazeDesignTokens.accentBrandDark : MazeDesignTokens.accentEmerald)
                            Circle()
                                .fill(color)
                                .frame(width: max(6, cell * 0.26), height: max(6, cell * 0.26))
                                .position(
                                    x: (CGFloat(p.c) + 0.5 + CGFloat((idx % 3) - 1) * 0.14) * cell,
                                    y: (CGFloat(p.r) + 0.5 + CGFloat(((idx / 3) % 3) - 1) * 0.14) * cell
                                )
                                .allowsHitTesting(false)
                        }

                        // Persistent Gold Beacon
                        MazeTokenView(role: .actorGold, cellSize: cell * 0.85)
                            .position(x: (CGFloat(state.playerBeacon.c) + 0.5) * cell, y: (CGFloat(state.playerBeacon.r) + 0.5) * cell)
                            .allowsHitTesting(false)
                    }
                    .simultaneousGesture(
                        DragGesture(minimumDistance: 12)
                            .onChanged { val in
                                let c = Int(val.location.x / cell)
                                let r = Int(val.location.y / cell)
                                state.setBeacon(GridCoord(r, c))
                            }
                    )
                }
                .aspectRatio(1, contentMode: .fit)
                .maze3DBoard(theme: theme)
                .mazeResponsiveBoard()
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .onReceive(timer) { _ in
            let wasDone = state.won || state.lost
            state.stepTick()
            if !wasDone && (state.won || state.lost) {
                onResult(state.stage, state.won, max(1, Int(Date().timeIntervalSince(startDate))))
            }
        }
        .sheet(isPresented: $showRules) { MazeRulesCoachSheet(entry: entry) }
    }

    private func reset(_ s: Int) {
        state = SwarmTideState.make(stage: s)
        startDate = Date()
    }
}

// MARK: 13. Card Labyrinth + 14. Timing Steps 3D + 15. Tilt Ball Maze + 16. Ice Block Push

public struct CardLabyrinthView: View {
    public let entry: MazeGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    @State private var state: CardLabyrinthState
    @State private var startDate = Date()
    @State private var showRules = false
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("mazeshift_theme") private var themeRaw = MazeBoardTheme.obsidianSlate.rawValue
    private var theme: MazeBoardTheme { MazeBoardTheme(rawValue: themeRaw) ?? .obsidianSlate }

    public init(entry: MazeGameEntry, initialStage: Int = 1, onResult: @escaping (Int, Bool, Int) -> Void) {
        self.entry = entry
        self.initialStage = initialStage
        self.onResult = onResult
        _state = State(initialValue: CardLabyrinthState.make(stage: initialStage))
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                MazeGameplayHUD(
                    title: entry.name,
                    stage: state.stage,
                    maxStages: entry.maxCampaignLevels,
                    moves: state.moves,
                    status: state.won ? "Card Labyrinth Conquered!" : (state.lost ? "Defeated by Sentinel!" : "HP: \(state.hp)/3 \(state.shieldActive ? "🛡 Shielded" : "") • Pick card then tap green cell"),
                    onPrevStage: { reset(max(1, state.stage - 1)) },
                    onNextStage: { reset(min(entry.maxCampaignLevels, state.stage + 1)) },
                    onNew: { reset(state.stage) },
                    onHint: { state.selectedCardIndex = 0 },
                    onShowRules: { showRules = true }
                )

                let selIdx = state.selectedCardIndex ?? 0
                let targets = state.hand.indices.contains(selIdx) ? Set(state.legalTargets(for: state.hand[selIdx])) : Set<GridCoord>()

                GeometryReader { geo in
                    let n = state.gridSize
                    let cell = min(geo.size.width, geo.size.height) / CGFloat(n)
                    VStack(spacing: 0) {
                        ForEach(0..<n, id: \.self) { r in
                            HStack(spacing: 0) {
                                ForEach(0..<n, id: \.self) { c in
                                    let coord = GridCoord(r, c)
                                    let isTarget = targets.contains(coord)
                                    Button {
                                        if state.playCard(at: selIdx, target: coord) && (state.won || state.lost) {
                                            onResult(state.stage, state.won, max(1, Int(Date().timeIntervalSince(startDate))))
                                        }
                                    } label: {
                                        ZStack {
                                            if state.walls[r][c] {
                                                MazeWallBlockView(theme: theme)
                                            } else {
                                                Rectangle()
                                                    .fill(isTarget ? MazeDesignTokens.accentEmerald.opacity(0.32) : Color.clear)
                                                    .overlay(Rectangle().strokeBorder(isTarget ? Color.green : theme.gridLineColor(isDark: colorScheme == .dark), lineWidth: isTarget ? 1.8 : 0.5))
                                            }
                                            if coord == state.exit { MazeTokenView(role: .portalExit, cellSize: cell) }
                                            if state.sentinels.contains(coord) { MazeTokenView(role: .hunterSapphire, cellSize: cell) }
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
                .padding(.horizontal)

                HStack(spacing: 8) {
                    ForEach(Array(state.hand.enumerated()), id: \.offset) { idx, card in
                        Button(card.rawValue) {
                            state.selectedCardIndex = idx
                        }
                        .buttonStyle(MazeSecondaryButtonStyle(tint: selIdx == idx ? MazeDesignTokens.accentGold : MazeDesignTokens.accentBrandLight))
                    }
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .sheet(isPresented: $showRules) { MazeRulesCoachSheet(entry: entry) }
    }

    private func reset(_ s: Int) {
        state = CardLabyrinthState.make(stage: s)
        startDate = Date()
    }
}

public struct TimingSteps3DView: View {
    public let entry: MazeGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    @State private var state: TimingSteps3DState
    @State private var startDate = Date()
    @State private var showRules = false
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("mazeshift_theme") private var themeRaw = MazeBoardTheme.obsidianSlate.rawValue
    private var theme: MazeBoardTheme { MazeBoardTheme(rawValue: themeRaw) ?? .obsidianSlate }

    public init(entry: MazeGameEntry, initialStage: Int = 1, onResult: @escaping (Int, Bool, Int) -> Void) {
        self.entry = entry
        self.initialStage = initialStage
        self.onResult = onResult
        _state = State(initialValue: TimingSteps3DState.make(stage: initialStage))
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                MazeGameplayHUD(
                    title: entry.name,
                    stage: state.stage,
                    maxStages: entry.maxCampaignLevels,
                    moves: state.moves,
                    status: state.won ? "Campaign Stage \(state.stage) Cleared!" : (state.lost ? "Spikes claimed all HP!" : "HP: \(state.hp)/3 • Steps Left: \(state.stepsRemaining) • Traps: \(state.trapsArmed ? "ARMED" : "SAFE")"),
                    onPrevStage: { reset(max(1, state.stage - 1)) },
                    onNextStage: { reset(min(entry.maxCampaignLevels, state.stage + 1)) },
                    onNew: { reset(state.stage) },
                    onHint: { _ = state.stopTimingBar(at: 0.5) },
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
                                    Button {
                                        if let dir = gridStepDir(state.player, to: coord), state.step(dir), state.won || state.lost {
                                            onResult(state.stage, state.won, max(1, Int(Date().timeIntervalSince(startDate))))
                                        }
                                    } label: {
                                        ZStack {
                                            if state.walls[r][c] {
                                                MazeWallBlockView(theme: theme)
                                            } else {
                                                Rectangle()
                                                    .fill(Color.clear)
                                                    .overlay(Rectangle().strokeBorder(theme.gridLineColor(isDark: colorScheme == .dark), lineWidth: 0.6))
                                            }
                                            if state.traps.contains(coord) {
                                                MazeTokenView(role: .trapHazard, cellSize: cell * (state.trapsArmed ? 1.15 : 0.72))
                                                    .opacity(state.trapsArmed ? 1.0 : 0.4)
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
                    // Subtle 3D isometric board tilt aesthetic
                    .rotation3DEffect(.degrees(16), axis: (x: 1, y: 0, z: 0))
                }
                .aspectRatio(1, contentMode: .fit)
                .maze3DBoard(theme: theme)
                .mazeResponsiveBoard()
                .mazeDeadZonedSwipe { dir in
                    if state.step(dir) && (state.won || state.lost) {
                        onResult(state.stage, state.won, max(1, Int(Date().timeIntervalSince(startDate))))
                    }
                }
                .padding(.horizontal)

                MazeTimingBarView(isActive: state.stepsRemaining == 0 && !state.won && !state.lost) { norm in
                    _ = state.stopTimingBar(at: norm)
                }

                if state.stepsRemaining > 0 {
                    MazeCompassPad(title: "\(state.stepsRemaining) Left") { dir in
                        if state.step(dir) && (state.won || state.lost) {
                            onResult(state.stage, state.won, max(1, Int(Date().timeIntervalSince(startDate))))
                        }
                    }
                }
            }
            .padding(.vertical)
        }
        .sheet(isPresented: $showRules) { MazeRulesCoachSheet(entry: entry) }
    }

    private func reset(_ s: Int) {
        state = TimingSteps3DState.make(stage: s)
        startDate = Date()
    }
}

public struct TiltBallMazeView: View {
    public let entry: MazeGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    @State private var state: TiltBallMazeState
    @StateObject private var tiltController = MazeTiltController()
    @State private var startDate = Date()
    @State private var showRules = false
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("mazeshift_theme") private var themeRaw = MazeBoardTheme.obsidianSlate.rawValue
    private var theme: MazeBoardTheme { MazeBoardTheme(rawValue: themeRaw) ?? .obsidianSlate }
    private let timer = Timer.publish(every: 1.0 / 60.0, on: .main, in: .common).autoconnect()

    public init(entry: MazeGameEntry, initialStage: Int = 1, onResult: @escaping (Int, Bool, Int) -> Void) {
        self.entry = entry
        self.initialStage = initialStage
        self.onResult = onResult
        _state = State(initialValue: TiltBallMazeState.make(stage: initialStage))
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                MazeGameplayHUD(
                    title: entry.name,
                    stage: state.stage,
                    maxStages: entry.maxCampaignLevels,
                    moves: 0,
                    status: state.won ? "Goal Socket Reached!" : (state.lost ? "All Spheres Lost!" : "Lives: \(state.lives)/3 • Drag Gimbal Pad or toggle Tilt Sensor"),
                    onPrevStage: { reset(max(1, state.stage - 1)) },
                    onNextStage: { reset(min(entry.maxCampaignLevels, state.stage + 1)) },
                    onNew: { reset(state.stage) },
                    onHint: { tiltController.calibrateNeutral() },
                    onShowRules: { showRules = true }
                )

                GeometryReader { geo in
                    let n = state.gridSize
                    let side = min(geo.size.width, geo.size.height)
                    let cell = side / CGFloat(n)
                    ZStack {
                        VStack(spacing: 0) {
                            ForEach(0..<n, id: \.self) { r in
                                HStack(spacing: 0) {
                                    ForEach(0..<n, id: \.self) { c in
                                        let coord = GridCoord(r, c)
                                        ZStack {
                                            if state.walls[r][c] {
                                                MazeWallBlockView(theme: theme)
                                            } else {
                                                Rectangle()
                                                    .fill(Color.clear)
                                                    .overlay(Rectangle().strokeBorder(theme.gridLineColor(isDark: colorScheme == .dark), lineWidth: 0.5))
                                            }
                                            if state.pitfalls.contains(coord) {
                                                Circle().fill(Color.black.opacity(0.85)).frame(width: cell * 0.65, height: cell * 0.65)
                                            }
                                            if coord == state.goal {
                                                MazeTokenView(role: .portalExit, cellSize: cell)
                                            }
                                        }
                                        .frame(width: cell, height: cell)
                                    }
                                }
                            }
                        }

                        MazeTokenView(role: .actorGold, cellSize: cell * 0.72)
                            .position(x: CGFloat(state.ballX) * cell, y: CGFloat(state.ballY) * cell)
                    }
                    .frame(width: side, height: side)
                }
                .aspectRatio(1, contentMode: .fit)
                .maze3DBoard(theme: theme)
                .mazeResponsiveBoard()
                .padding(.horizontal)

                MazeVirtualGimbalPad(controller: tiltController)
            }
            .padding(.vertical)
        }
        .onReceive(timer) { _ in
            let wasDone = state.won || state.lost
            state.stepPhysics(tiltX: tiltController.tiltX, tiltY: tiltController.tiltY, dt: 1.0 / 60.0)
            if !wasDone && (state.won || state.lost) {
                onResult(state.stage, state.won, max(1, Int(Date().timeIntervalSince(startDate))))
            }
        }
        .onAppear { tiltController.resumeSensorIfEnabled() }
        .onDisappear { tiltController.stopSensor() }
        .sheet(isPresented: $showRules) { MazeRulesCoachSheet(entry: entry) }
    }

    private func reset(_ s: Int) {
        state = TiltBallMazeState.make(stage: s)
        startDate = Date()
    }
}

public struct IceBlockPushView: View {
    public let entry: MazeGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    @State private var state: IceBlockPushState
    @State private var startDate = Date()
    @State private var showRules = false
    @Environment(\.colorScheme) private var colorScheme

    public init(entry: MazeGameEntry, initialStage: Int = 1, onResult: @escaping (Int, Bool, Int) -> Void) {
        self.entry = entry
        self.initialStage = initialStage
        self.onResult = onResult
        _state = State(initialValue: IceBlockPushState.make(stage: initialStage))
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                MazeGameplayHUD(
                    title: entry.name,
                    stage: state.stage,
                    maxStages: entry.maxCampaignLevels,
                    moves: state.moves,
                    status: state.won ? "All Beasts Crushed & Cleared!" : "Beasts Left: \(state.enemies.count) • Shove Ice Blocks against walls to crush beasts!",
                    onPrevStage: { reset(max(1, state.stage - 1)) },
                    onNextStage: { reset(min(entry.maxCampaignLevels, state.stage + 1)) },
                    onNew: { reset(state.stage) },
                    onHint: { _ = state.glide(.right) },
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
                                    Button {
                                        if let dir = gridStepDir(state.player, to: coord), state.glide(dir), state.won {
                                            onResult(state.stage, true, max(1, Int(Date().timeIntervalSince(startDate))))
                                        }
                                    } label: {
                                        ZStack {
                                            if state.walls[r][c] {
                                                MazeWallBlockView(theme: .frostedIce)
                                            } else {
                                                Rectangle()
                                                    .fill(Color.clear)
                                                    .overlay(Rectangle().strokeBorder(Color.white.opacity(0.22), lineWidth: 0.6))
                                            }
                                            if coord == state.exit {
                                                MazeTokenView(role: .portalExit, cellSize: cell * (state.enemies.isEmpty ? 1.0 : 0.6))
                                            }
                                            if state.blocks.contains(coord) { MazeTokenView(role: .iceBlock, cellSize: cell) }
                                            if state.enemies.contains(coord) { MazeTokenView(role: .hunterSapphire, cellSize: cell) }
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
                .maze3DBoard(theme: .frostedIce)
                .mazeResponsiveBoard()
                .mazeDeadZonedSwipe { dir in
                    if state.glide(dir) && state.won {
                        onResult(state.stage, true, max(1, Int(Date().timeIntervalSince(startDate))))
                    }
                }
                .padding(.horizontal)

                MazeCompassPad(title: "Slide") { dir in
                    if state.glide(dir) && state.won {
                        onResult(state.stage, true, max(1, Int(Date().timeIntervalSince(startDate))))
                    }
                }
            }
            .padding(.vertical)
        }
        .sheet(isPresented: $showRules) { MazeRulesCoachSheet(entry: entry) }
    }

    private func reset(_ s: Int) {
        state = IceBlockPushState.make(stage: s)
        startDate = Date()
    }
}

// MARK: - Pillar 4: 17. Maze Forge TD + 18. Tile Painter + 19. Node Intrusion + 20. Arena Spell Brawl

public struct MazeForgeTDView: View {
    public let entry: MazeGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    @State private var state: MazeForgeTDState
    @State private var startDate = Date()
    @State private var showRules = false
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("mazeshift_theme") private var themeRaw = MazeBoardTheme.obsidianSlate.rawValue
    private var theme: MazeBoardTheme { MazeBoardTheme(rawValue: themeRaw) ?? .obsidianSlate }
    private let timer = Timer.publish(every: 0.35, on: .main, in: .common).autoconnect()

    public init(entry: MazeGameEntry, initialStage: Int = 1, onResult: @escaping (Int, Bool, Int) -> Void) {
        self.entry = entry
        self.initialStage = initialStage
        self.onResult = onResult
        _state = State(initialValue: MazeForgeTDState.make(stage: initialStage))
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                MazeGameplayHUD(
                    title: entry.name,
                    stage: state.stage,
                    maxStages: entry.maxCampaignLevels,
                    moves: state.wave,
                    status: state.won ? "Core Defended!" : (state.lost ? "Core Breached!" : (state.lastNotice ?? "Gold: \(state.gold) • Core HP: \(state.coreHP) • Wave \(state.wave)/3 • Path: \(state.currentPath.count)")),
                    onPrevStage: { reset(max(1, state.stage - 1)) },
                    onNextStage: { reset(min(entry.maxCampaignLevels, state.stage + 1)) },
                    onNew: { reset(state.stage) },
                    onHint: { state.mode = .placeTower },
                    onShowRules: { showRules = true }
                )

                Picker("Build Mode", selection: $state.mode) {
                    ForEach(ForgeBuildMode.allCases, id: \.self) { m in
                        Text(m.rawValue).tag(m)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                GeometryReader { geo in
                    let n = state.gridSize
                    let cell = min(geo.size.width, geo.size.height) / CGFloat(n)
                    let path = state.currentPath
                    let pathSet = Set(path)

                    ZStack {
                        VStack(spacing: 0) {
                            ForEach(0..<n, id: \.self) { r in
                                HStack(spacing: 0) {
                                    ForEach(0..<n, id: \.self) { c in
                                        let coord = GridCoord(r, c)
                                        Button {
                                            _ = state.tapCell(coord)
                                        } label: {
                                            ZStack {
                                                if state.walls[r][c] {
                                                    MazeWallBlockView(theme: theme)
                                                } else {
                                                    Rectangle()
                                                        .fill(pathSet.contains(coord) ? MazeDesignTokens.accentEmerald.opacity(0.22) : Color.clear)
                                                        .overlay(Rectangle().strokeBorder(theme.gridLineColor(isDark: colorScheme == .dark), lineWidth: 0.5))
                                                }
                                                if coord == state.core { MazeTokenView(role: .portalExit, cellSize: cell) }
                                                if state.towers.contains(coord) { MazeTokenView(role: .towerTurret, cellSize: cell) }
                                            }
                                            .frame(width: cell, height: cell)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }

                        ForEach(state.enemies) { e in
                            if e.pathIndex >= 0 && e.pathIndex < path.count {
                                let coord = path[e.pathIndex]
                                MazeTokenView(role: .hunterSapphire, cellSize: cell * 0.72)
                                    .position(x: (CGFloat(coord.c) + 0.5) * cell, y: (CGFloat(coord.r) + 0.5) * cell)
                                    .allowsHitTesting(false)
                            }
                        }
                    }
                }
                .aspectRatio(1, contentMode: .fit)
                .maze3DBoard(theme: theme)
                .mazeResponsiveBoard()
                .padding(.horizontal)

                Button(state.enemies.isEmpty ? "Send Wave \(state.wave)" : "Wave Active...") {
                    state.startWave()
                }
                .buttonStyle(MazePrimaryButtonStyle(tint: MazeDesignTokens.accentEmerald))
                .disabled(!state.enemies.isEmpty || state.won || state.lost)
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .onReceive(timer) { _ in
            let wasDone = state.won || state.lost
            state.stepWaveTick()
            if !wasDone && (state.won || state.lost) {
                onResult(state.stage, state.won, max(1, Int(Date().timeIntervalSince(startDate))))
            }
        }
        .sheet(isPresented: $showRules) { MazeRulesCoachSheet(entry: entry) }
    }

    private func reset(_ s: Int) {
        state = MazeForgeTDState.make(stage: s)
        startDate = Date()
    }
}

public struct TilePainterView: View {
    public let entry: MazeGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    @State private var state: TilePainterState
    @State private var startDate = Date()
    @State private var showRules = false
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("mazeshift_theme") private var themeRaw = MazeBoardTheme.obsidianSlate.rawValue
    private var theme: MazeBoardTheme { MazeBoardTheme(rawValue: themeRaw) ?? .obsidianSlate }

    public init(entry: MazeGameEntry, initialStage: Int = 1, onResult: @escaping (Int, Bool, Int) -> Void) {
        self.entry = entry
        self.initialStage = initialStage
        self.onResult = onResult
        _state = State(initialValue: TilePainterState.make(stage: initialStage))
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                MazeGameplayHUD(
                    title: entry.name,
                    stage: state.stage,
                    maxStages: entry.maxCampaignLevels,
                    moves: state.moves,
                    status: state.won ? "100% Tiles Painted Gold!" : (state.isDeadEnded ? "Dead End! Tap Undo to back out cleanly." : "Painted \(state.painted.count)/\(state.openCount) tiles"),
                    onPrevStage: { reset(max(1, state.stage - 1)) },
                    onNextStage: { reset(min(entry.maxCampaignLevels, state.stage + 1)) },
                    onNew: { reset(state.stage) },
                    onUndo: { _ = state.undo() },
                    onHint: {
                        for dir in MazeDirection.allCases where state.step(dir) {
                            break
                        }
                    },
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
                                    let isPainted = state.painted.contains(coord)
                                    Button {
                                        if let dir = gridStepDir(state.player, to: coord), state.step(dir), state.won {
                                            onResult(state.stage, true, max(1, Int(Date().timeIntervalSince(startDate))))
                                        }
                                    } label: {
                                        ZStack {
                                            if state.walls[r][c] {
                                                MazeWallBlockView(theme: theme)
                                            } else {
                                                Rectangle()
                                                    .fill(isPainted ? MazeDesignTokens.accentGold.opacity(0.65) : Color.clear)
                                                    .overlay(Rectangle().strokeBorder(theme.gridLineColor(isDark: colorScheme == .dark), lineWidth: 0.6))
                                            }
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
                    if state.step(dir) && state.won {
                        onResult(state.stage, true, max(1, Int(Date().timeIntervalSince(startDate))))
                    }
                }
                .padding(.horizontal)

                MazeCompassPad(title: "Paint") { dir in
                    if state.step(dir) && state.won {
                        onResult(state.stage, true, max(1, Int(Date().timeIntervalSince(startDate))))
                    }
                }
            }
            .padding(.vertical)
        }
        .sheet(isPresented: $showRules) { MazeRulesCoachSheet(entry: entry) }
    }

    private func reset(_ s: Int) {
        state = TilePainterState.make(stage: s)
        startDate = Date()
    }
}

public struct NodeIntrusionView: View {
    public let entry: MazeGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    @State private var state: NodeIntrusionState
    @State private var startDate = Date()
    @State private var showRules = false
    @Environment(\.colorScheme) private var colorScheme

    public init(entry: MazeGameEntry, initialStage: Int = 1, onResult: @escaping (Int, Bool, Int) -> Void) {
        self.entry = entry
        self.initialStage = initialStage
        self.onResult = onResult
        _state = State(initialValue: NodeIntrusionState.make(stage: initialStage))
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                MazeGameplayHUD(
                    title: entry.name,
                    stage: state.stage,
                    maxStages: entry.maxCampaignLevels,
                    moves: state.moves,
                    status: state.won ? "Exfiltration Complete!" : (state.lost ? "100% Trace Detected!" : "Trace: \(state.tracePercent)% • Vaults Left: \(state.vaultsRemaining)"),
                    onPrevStage: { reset(max(1, state.stage - 1)) },
                    onNextStage: { reset(min(entry.maxCampaignLevels, state.stage + 1)) },
                    onNew: { reset(state.stage) },
                    onHint: {
                        if let adj = state.adjacency[state.playerNode].first(where: { state.nodes[$0].kind == .purge || state.nodes[$0].kind == .vault }) {
                            _ = state.hop(to: adj)
                        }
                    },
                    onShowRules: { showRules = true }
                )

                ProgressView(value: Double(state.tracePercent), total: 100)
                    .tint(state.tracePercent >= 75 ? MazeDesignTokens.accentHazard : MazeDesignTokens.accentGold)
                    .padding(.horizontal)

                GeometryReader { geo in
                    let side = min(geo.size.width, geo.size.height)
                    ZStack {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(MazeBoardTheme.cyberGrid.boardSurface(isDark: colorScheme == .dark))
                            .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(MazeDesignTokens.accentBrandDark.opacity(0.45), lineWidth: 1.5))

                        Canvas { ctx, _ in
                            for u in 0..<state.adjacency.count {
                                let pu = CGPoint(x: state.nodes[u].x * side, y: state.nodes[u].y * side)
                                for v in state.adjacency[u] where u < v {
                                    let pv = CGPoint(x: state.nodes[v].x * side, y: state.nodes[v].y * side)
                                    var path = Path()
                                    path.move(to: pu); path.addLine(to: pv)
                                    ctx.stroke(path, with: .color(MazeDesignTokens.accentBrandDark.opacity(0.55)), lineWidth: 2)
                                }
                            }
                        }

                        ForEach(state.nodes) { node in
                            let adj = state.adjacency[state.playerNode].contains(node.id)
                            let role: MazeTokenRole? = {
                                if node.id == state.playerNode { return .actorGold }
                                switch node.kind {
                                case .vault: return node.breached ? nil : .relicGold
                                case .firewall: return .trapHazard
                                case .purge: return .rivalEmerald
                                case .exfil: return .portalExit
                                case .relay: return nil
                                }
                            }()
                            Button {
                                if state.hop(to: node.id) && (state.won || state.lost) {
                                    onResult(state.stage, state.won, max(1, Int(Date().timeIntervalSince(startDate))))
                                }
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(adj ? MazeDesignTokens.accentBrandDark.opacity(0.35) : Color.secondary.opacity(0.25))
                                        .overlay(Circle().strokeBorder(adj ? MazeDesignTokens.accentGoldBright : Color.white.opacity(0.3), lineWidth: adj ? 2.2 : 1))
                                        .frame(width: 54, height: 54)
                                    if let role {
                                        MazeTokenView(role: role, cellSize: 52)
                                    } else {
                                        Text(node.kind.rawValue.prefix(3).uppercased())
                                            .font(.caption2.bold())
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                            .position(x: node.x * side, y: node.y * side)
                        }
                    }
                    .frame(width: side, height: side)
                }
                .aspectRatio(1, contentMode: .fit)
                .maze3DBoard(theme: .cyberGrid)
                .mazeResponsiveBoard()
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .sheet(isPresented: $showRules) { MazeRulesCoachSheet(entry: entry) }
    }

    private func reset(_ s: Int) {
        state = NodeIntrusionState.make(stage: s)
        startDate = Date()
    }
}

public struct ArenaSpellBrawlView: View {
    public let entry: MazeGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    @State private var state: ArenaSpellBrawlState
    @State private var startDate = Date()
    @State private var showRules = false
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("mazeshift_theme") private var themeRaw = MazeBoardTheme.obsidianSlate.rawValue
    private var theme: MazeBoardTheme { MazeBoardTheme(rawValue: themeRaw) ?? .obsidianSlate }

    public init(entry: MazeGameEntry, initialStage: Int = 1, onResult: @escaping (Int, Bool, Int) -> Void) {
        self.entry = entry
        self.initialStage = initialStage
        self.onResult = onResult
        _state = State(initialValue: ArenaSpellBrawlState.make(stage: initialStage))
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                MazeGameplayHUD(
                    title: entry.name,
                    stage: state.stage,
                    maxStages: entry.maxCampaignLevels,
                    moves: state.actors[0].score,
                    status: state.winnerSeat.map { "Seat \($0 + 1) Wins Arena!" } ?? "Seat \(state.currentTurn + 1) Turn • Mana: \(state.actors[state.currentTurn].mana) • First to \(state.targetScore) Gold",
                    onPrevStage: { reset(max(1, state.stage - 1)) },
                    onNextStage: { reset(min(entry.maxCampaignLevels, state.stage + 1)) },
                    onNew: { reset(state.stage) },
                    onHint: { _ = state.castWallDropAhead(ofSeat: 1) },
                    onShowRules: { showRules = true }
                )

                Toggle("Pass & Play Mode (Human Multi-Seat)", isOn: $state.passAndPlay)
                    .font(.caption.bold())
                    .padding(.horizontal)

                HStack(spacing: 12) {
                    ForEach(state.actors, id: \.seat) { a in
                        Text("P\(a.seat + 1): \(a.score)/\(state.targetScore)")
                            .font(.caption.bold().monospacedDigit())
                            .padding(.horizontal, 10).padding(.vertical, 4)
                            .background(Capsule().fill(Color.secondary.opacity(0.15)))
                    }
                }

                GeometryReader { geo in
                    let n = state.gridSize
                    let cell = min(geo.size.width, geo.size.height) / CGFloat(n)
                    let curCoord = state.actors[state.currentTurn].coord
                    VStack(spacing: 0) {
                        ForEach(0..<n, id: \.self) { r in
                            HStack(spacing: 0) {
                                ForEach(0..<n, id: \.self) { c in
                                    let coord = GridCoord(r, c)
                                    Button {
                                        if let dir = gridStepDir(curCoord, to: coord), state.stepCurrent(dir), let w = state.winnerSeat {
                                            onResult(state.stage, w == 0, max(1, Int(Date().timeIntervalSince(startDate))))
                                        }
                                    } label: {
                                        ZStack {
                                            if state.isBlocked(coord) {
                                                MazeWallBlockView(theme: theme, isGoldShift: state.tempWalls.contains { $0.coord == coord })
                                            } else {
                                                Rectangle()
                                                    .fill(Color.clear)
                                                    .overlay(Rectangle().strokeBorder(theme.gridLineColor(isDark: colorScheme == .dark), lineWidth: 0.5))
                                            }
                                            if state.chests.contains(coord) { MazeTokenView(role: .relicGold, cellSize: cell * 1.15) }
                                            ForEach(state.actors.filter { $0.coord == coord }, id: \.seat) { actor in
                                                let role: MazeTokenRole = actor.seat == 0 ? .actorGold : (actor.seat == 1 ? .hunterSapphire : .rivalEmerald)
                                                MazeTokenView(role: role, cellSize: cell)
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
                    if state.stepCurrent(dir), let w = state.winnerSeat {
                        onResult(state.stage, w == 0, max(1, Int(Date().timeIntervalSince(startDate))))
                    }
                }
                .padding(.horizontal)

                HStack(spacing: 10) {
                    Button("Wall Drop (1⚡)") {
                        let target = (state.currentTurn + 1) % state.actors.count
                        _ = state.castWallDropAhead(ofSeat: target)
                    }
                    .buttonStyle(MazeSecondaryButtonStyle(tint: MazeDesignTokens.accentGold))

                    Button("Frost Slow (1⚡)") {
                        let target = (state.currentTurn + 1) % state.actors.count
                        _ = state.castFrostSlow(on: target)
                    }
                    .buttonStyle(MazeSecondaryButtonStyle(tint: MazeDesignTokens.accentBrandDark))
                }

                MazeCompassPad(title: "P\(state.currentTurn + 1)") { dir in
                    if state.stepCurrent(dir), let w = state.winnerSeat {
                        onResult(state.stage, w == 0, max(1, Int(Date().timeIntervalSince(startDate))))
                    }
                }
            }
            .padding(.vertical)
        }
        .sheet(isPresented: $showRules) { MazeRulesCoachSheet(entry: entry) }
    }

    private func reset(_ s: Int) {
        state = ArenaSpellBrawlState.make(stage: s, passAndPlay: state.passAndPlay)
        startDate = Date()
    }
}
