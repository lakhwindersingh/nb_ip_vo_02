import Foundation

// MARK: - 17. Maze Forge TD (Wall Drawing + A* Anti-Blockade Guard + Towers)

public enum ForgeBuildMode: String, CaseIterable, Codable, Sendable {
    case drawWall = "Draw Wall"
    case erase = "Erase"
    case placeTower = "Place Tower"
}

public struct ForgeEnemy: Codable, Hashable, Sendable, Identifiable {
    public let id: Int
    public var pathIndex: Int
    public var hp: Int
}

public struct MazeForgeTDState: Codable, Sendable {
    public var stage: Int
    public var gridSize: Int
    public var walls: [[Bool]]
    public var towers: Set<GridCoord> = []
    public var spawn: GridCoord = GridCoord(0, 0)
    public var core: GridCoord
    public var gold: Int = 120
    public var coreHP: Int = 5
    public var wave: Int = 1
    public var mode: ForgeBuildMode = .drawWall
    public var enemies: [ForgeEnemy] = []
    public var won: Bool = false
    public var lost: Bool = false
    public var lastNotice: String?

    public static func make(stage: Int) -> MazeForgeTDState {
        let n = 8
        let walls = Array(repeating: Array(repeating: false, count: n), count: n)
        return MazeForgeTDState(stage: stage, gridSize: n, walls: walls, core: GridCoord(n - 1, n - 1))
    }

    public var currentPath: [GridCoord] {
        MazePathfinder.shortestPath(walls: walls, from: spawn, to: core) ?? []
    }

    @discardableResult
    public mutating func tapCell(_ coord: GridCoord) -> Bool {
        guard !won, !lost,
              (0..<gridSize).contains(coord.r), (0..<gridSize).contains(coord.c),
              coord != spawn, coord != core else { return false }
        lastNotice = nil
        switch mode {
        case .drawWall:
            guard !walls[coord.r][coord.c], !towers.contains(coord), gold >= 10 else { return false }
            walls[coord.r][coord.c] = true
            // Anti-blockade A*/BFS invariant: never seal all routes from spawn to core!
            if !MazePathfinder.isReachable(walls: walls, from: spawn, to: core) {
                walls[coord.r][coord.c] = false
                lastNotice = "Cannot block all paths to the Core!"
                return false
            }
            gold -= 10
            return true
        case .erase:
            if walls[coord.r][coord.c] {
                walls[coord.r][coord.c] = false
                gold += 5
                return true
            }
            if towers.remove(coord) != nil {
                gold += 15
                return true
            }
            return false
        case .placeTower:
            guard !walls[coord.r][coord.c], !towers.contains(coord), gold >= 25 else { return false }
            towers.insert(coord)
            gold -= 25
            return true
        }
    }

    public mutating func startWave() {
        guard !won, !lost, enemies.isEmpty else { return }
        let count = 3 + wave + stage / 2
        let stageArmor = max(0, stage - 10) / 10
        enemies = (0..<count).map { ForgeEnemy(id: $0 + wave * 100, pathIndex: -$0, hp: 2 + wave / 2 + stageArmor) }
    }

    public mutating func stepWaveTick() {
        guard !won, !lost, !enemies.isEmpty else { return }
        let path = currentPath
        guard !path.isEmpty else { return }

        for i in enemies.indices {
            enemies[i].pathIndex += 1
        }
        // Towers shoot enemies within Manhattan <= 2
        for t in towers {
            if let hitIdx = enemies.firstIndex(where: { e in
                e.pathIndex >= 0 && e.pathIndex < path.count && path[e.pathIndex].manhattan(to: t) <= 2
            }) {
                enemies[hitIdx].hp -= 1
            }
        }
        // Remove defeated enemies (+gold) & check leaks at Core
        var remaining: [ForgeEnemy] = []
        for e in enemies {
            if e.hp <= 0 {
                gold += 8
            } else if e.pathIndex >= path.count - 1 {
                coreHP -= 1
                if coreHP <= 0 { lost = true }
            } else {
                remaining.append(e)
            }
        }
        enemies = remaining
        if enemies.isEmpty && !lost {
            if wave >= 3 {
                won = true
            } else {
                wave += 1
                gold += 30
            }
        }
    }
}

// MARK: - 18. Tile Painter (25-Stage Full-Board Hamiltonian Flip + Undo)

public struct TilePainterState: Codable, Sendable {
    public var stage: Int
    public var gridSize: Int
    public var walls: [[Bool]]
    public var painted: Set<GridCoord>
    public var player: GridCoord
    public var history: [GridCoord] = []
    public var openCount: Int
    public var moves: Int = 0
    public var won: Bool = false

    public static func make(stage: Int) -> TilePainterState {
        // Guaranteed Hamiltonian-solvable progressive room layouts (serpentine carve from (0,0))
        let clampedStage = max(1, stage)
        let n = clampedStage <= 5 ? 4 : (clampedStage <= 10 ? 5 : (clampedStage <= 15 ? 6 : (clampedStage <= 20 ? 7 : 8)))
        var walls = Array(repeating: Array(repeating: true, count: n), count: n)
        // Carve a guaranteed connected single-stroke path spanning >= 65% of the grid
        var cursor = GridCoord(0, 0)
        var route = [cursor]
        walls[0][0] = false
        for r in 0..<n {
            let cols = r.isMultiple(of: 2) ? Array(0..<n) : Array((0..<n).reversed())
            for c in cols {
                if (r, c) != (0, 0) {
                    walls[r][c] = false
                    route.append(GridCoord(r, c))
                }
            }
        }
        // Add small stage-specific wall corners while keeping the serpentine cover valid!
        if clampedStage >= 2 && n >= 4 && route.last == GridCoord(n - 1, 0) {
            walls[n - 1][0] = true
        }
        let open = walls.reduce(0) { sum, row in sum + row.filter { !$0 }.count }
        cursor = GridCoord(0, 0)
        return TilePainterState(
            stage: clampedStage,
            gridSize: n,
            walls: walls,
            painted: [cursor],
            player: cursor,
            openCount: open
        )
    }

    public var isDeadEnded: Bool {
        !won && player.neighbors(rows: gridSize, cols: gridSize).allSatisfy { walls[$0.r][$0.c] || painted.contains($0) }
    }

    @discardableResult
    public mutating func step(_ dir: MazeDirection) -> Bool {
        guard !won else { return false }
        let next = GridCoord(player.r + dir.dr, player.c + dir.dc)
        guard next.r >= 0, next.r < gridSize, next.c >= 0, next.c < gridSize,
              !walls[next.r][next.c], !painted.contains(next) else { return false }
        history.append(player)
        player = next
        painted.insert(next)
        moves += 1
        if painted.count >= openCount { won = true }
        return true
    }

    @discardableResult
    public mutating func undo() -> Bool {
        guard let prev = history.popLast() else { return false }
        painted.remove(player)
        player = prev
        moves = max(0, moves - 1)
        won = false
        return true
    }
}

// MARK: - 19. Node Intrusion (Cyber-Network Maze + Trace Meter)

public enum CyberNodeKind: String, Codable, Sendable {
    case relay, vault, firewall, purge, exfil
}

public struct CyberNode: Codable, Hashable, Sendable, Identifiable {
    public let id: Int
    public var x: Double
    public var y: Double
    public var kind: CyberNodeKind
    public var breached: Bool = false
}

public struct NodeIntrusionState: Codable, Sendable {
    public var stage: Int
    public var nodes: [CyberNode]
    public var adjacency: [[Int]]
    public var playerNode: Int = 0
    public var tracePercent: Int = 0 // Clamped strictly [0, 100]
    public var vaultsRemaining: Int
    public var moves: Int = 0
    public var won: Bool = false
    public var lost: Bool = false

    public static func make(stage: Int) -> NodeIntrusionState {
        let positions: [(Double, Double, CyberNodeKind)] = [
            (0.14, 0.50, .relay),
            (0.32, 0.22, .firewall),
            (0.32, 0.78, .purge),
            (0.50, 0.50, .vault),
            (0.68, 0.22, .vault),
            (0.68, 0.78, .firewall),
            (0.86, 0.50, .exfil)
        ]
        let nodes = positions.enumerated().map { CyberNode(id: $0.offset, x: $0.element.0, y: $0.element.1, kind: $0.element.2) }
        let adj = [
            [1, 2, 3],
            [0, 3, 4],
            [0, 3, 5],
            [0, 1, 2, 4, 5],
            [1, 3, 6],
            [2, 3, 6],
            [4, 5]
        ]
        return NodeIntrusionState(
            stage: stage,
            nodes: nodes,
            adjacency: adj,
            tracePercent: min(30, max(0, (stage - 1) * 5)) + min(10, max(0, stage - 10)),
            vaultsRemaining: 2
        )
    }

    @discardableResult
    public mutating func hop(to target: Int) -> Bool {
        guard !won, !lost, adjacency[playerNode].contains(target) else { return false }
        playerNode = target
        moves += 1
        let baseStepTrace = 8 + min(8, max(1, stage)) + min(4, max(0, stage - 10))
        var nextTrace = tracePercent + baseStepTrace

        if !nodes[target].breached {
            nodes[target].breached = true
            switch nodes[target].kind {
            case .firewall:
                nextTrace += 20
            case .purge:
                nextTrace -= 25
            case .vault:
                vaultsRemaining = max(0, vaultsRemaining - 1)
            case .relay, .exfil:
                break
            }
        }
        tracePercent = min(100, max(0, nextTrace))
        if tracePercent >= 100 {
            lost = true
        } else if nodes[target].kind == .exfil && vaultsRemaining == 0 {
            won = true
        }
        return true
    }
}

// MARK: - 20. Arena Spell Brawl (2-3P Gold & Sabotage Spell Maze)

public struct ArenaActor: Codable, Hashable, Sendable {
    public var seat: Int
    public var coord: GridCoord
    public var score: Int = 0
    public var mana: Int = 1
    public var slowTurns: Int = 0
}

public struct ArenaTempWall: Codable, Hashable, Sendable {
    public var coord: GridCoord
    public var turnsLeft: Int
}

public struct ArenaSpellBrawlState: Codable, Sendable {
    public var stage: Int
    public var gridSize: Int
    public var walls: [[Bool]]
    public var tempWalls: [ArenaTempWall] = []
    public var actors: [ArenaActor]
    public var chests: Set<GridCoord>
    public var currentTurn: Int = 0
    public var targetScore: Int = 5
    public var winnerSeat: Int?
    public var passAndPlay: Bool = false
    private var rng: MazeSeedRNG

    public static func make(stage: Int, playerCount: Int = 3, passAndPlay: Bool = false, seed: UInt64 = 2020) -> ArenaSpellBrawlState {
        let n = 8
        let walls = MazePathfinder.generateMaze(rows: n, cols: n, seed: seed &+ UInt64(stage) &* 2713, extraOpenings: 8)
        let starts = [GridCoord(0, 0), GridCoord(0, n - 1), GridCoord(n - 1, n - 1)]
        let clampedCount = min(3, max(2, playerCount))
        let actors = (0..<clampedCount).map { ArenaActor(seat: $0, coord: starts[$0]) }
        let chests: Set<GridCoord> = [GridCoord(n / 2, n / 2), GridCoord(n / 2 - 1, 1), GridCoord(n - 2, n / 2)]
        return ArenaSpellBrawlState(
            stage: stage,
            gridSize: n,
            walls: walls,
            actors: actors,
            chests: chests,
            targetScore: 5 + max(0, stage - 10) / 5,
            passAndPlay: passAndPlay,
            rng: MazeSeedRNG(seed: seed &+ UInt64(stage))
        )
    }

    public func isBlocked(_ c: GridCoord) -> Bool {
        c.r < 0 || c.r >= gridSize || c.c < 0 || c.c >= gridSize || walls[c.r][c.c] || tempWalls.contains { $0.coord == c }
    }

    @discardableResult
    public mutating func stepCurrent(_ dir: MazeDirection) -> Bool {
        guard winnerSeat == nil else { return false }
        let seat = currentTurn
        if actors[seat].slowTurns > 0 {
            actors[seat].slowTurns -= 1
            advanceTurn()
            return true
        }
        let next = GridCoord(actors[seat].coord.r + dir.dr, actors[seat].coord.c + dir.dc)
        guard !isBlocked(next) else { return false }
        actors[seat].coord = next
        if chests.remove(next) != nil {
            actors[seat].score += 1
            actors[seat].mana = min(5, actors[seat].mana + 1)
            if actors[seat].score >= targetScore {
                winnerSeat = seat
                return true
            }
            spawnChest()
        }
        advanceTurn()
        return true
    }

    @discardableResult
    public mutating func castWallDropAhead(ofSeat rivalSeat: Int) -> Bool {
        guard winnerSeat == nil, actors[currentTurn].mana >= 1, actors.indices.contains(rivalSeat),
              let firstChest = chests.first else { return false }
        let rival = actors[rivalSeat].coord
        let occupied = Set(actors.map(\.coord))
        let candidates = rival.neighbors(rows: gridSize, cols: gridSize).filter {
            !isBlocked($0) && !occupied.contains($0) && $0 != firstChest && !chests.contains($0)
        }
        guard let drop = candidates.first else { return false }
        actors[currentTurn].mana -= 1
        tempWalls.append(ArenaTempWall(coord: drop, turnsLeft: 3))
        return true
    }

    @discardableResult
    public mutating func castFrostSlow(on rivalSeat: Int) -> Bool {
        guard winnerSeat == nil, actors[currentTurn].mana >= 1, actors.indices.contains(rivalSeat) else { return false }
        actors[currentTurn].mana -= 1
        actors[rivalSeat].slowTurns += 1
        return true
    }

    private mutating func spawnChest() {
        var candidateCount = 0
        var selectedCandidate: GridCoord?
        for r in 0..<gridSize {
            for c in 0..<gridSize {
                let coord = GridCoord(r, c)
                guard !isBlocked(coord), !chests.contains(coord), !actors.contains(where: { $0.coord == coord }) else { continue }
                candidateCount += 1
                if rng.nextInt(upperBound: candidateCount) == 0 {
                    selectedCandidate = coord
                }
            }
        }
        if let selectedCandidate { chests.insert(selectedCandidate) }
    }

    private mutating func advanceTurn() {
        tempWalls = tempWalls.compactMap { w in
            w.turnsLeft > 1 ? ArenaTempWall(coord: w.coord, turnsLeft: w.turnsLeft - 1) : nil
        }
        currentTurn = (currentTurn + 1) % actors.count
        if !passAndPlay && currentTurn != 0 && winnerSeat == nil {
            runAIStep()
        }
    }

    private mutating func runAIStep() {
        guard winnerSeat == nil, currentTurn != 0 else { return }
        let seat = currentTurn
        if actors[seat].slowTurns > 0 {
            actors[seat].slowTurns -= 1
            advanceTurn()
            return
        }
        let target = chests.min(by: { $0.manhattan(to: actors[seat].coord) < $1.manhattan(to: actors[seat].coord) }) ?? GridCoord(gridSize / 2, gridSize / 2)
        if let path = MazePathfinder.shortestPath(walls: walls, from: actors[seat].coord, to: target), path.count > 1 {
            let next = path[1]
            if !isBlocked(next) {
                actors[seat].coord = next
                if chests.remove(next) != nil {
                    actors[seat].score += 1
                    actors[seat].mana = min(5, actors[seat].mana + 1)
                    if actors[seat].score >= targetScore { winnerSeat = seat; return }
                    spawnChest()
                }
            }
        }
        advanceTurn()
    }
}
