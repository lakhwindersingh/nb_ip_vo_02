import Foundation

// MARK: - 6. Acoustic Stalker (Sound-Hunting Hunter)

public struct AcousticStalkerState: Codable, Sendable {
    public var stage: Int
    public var gridSize: Int
    public var walls: [[Bool]]
    public var player: GridCoord = GridCoord(0, 0)
    public var exit: GridCoord
    public var stalker: GridCoord
    public var isSprinting: Bool = false
    public var lastNoiseOrigin: GridCoord?
    public var lastNoiseRadius: Int = 0
    public var alertLevel: Int = 0 // 0=calm, 1=listening, 2=hunting
    public var moves: Int = 0
    public var won: Bool = false
    public var lost: Bool = false

    public static func make(stage: Int, seed: UInt64 = 606) -> AcousticStalkerState {
        let n = min(10, 7 + stage / 3)
        let walls = MazePathfinder.generateMaze(rows: n, cols: n, seed: seed &+ UInt64(stage) &* 6113, extraOpenings: 5)
        return AcousticStalkerState(
            stage: stage,
            gridSize: n,
            walls: walls,
            exit: GridCoord(n - 1, n - 1),
            stalker: GridCoord(n / 2, n - 1)
        )
    }

    @discardableResult
    public mutating func step(_ dir: MazeDirection) -> Bool {
        guard !won, !lost else { return false }
        let maxSteps = isSprinting ? 2 : 1
        var advanced = false
        for _ in 0..<maxSteps {
            let next = GridCoord(player.r + dir.dr, player.c + dir.dc)
            guard next.r >= 0, next.r < gridSize, next.c >= 0, next.c < gridSize, !walls[next.r][next.c] else { break }
            player = next
            advanced = true
            if player == exit {
                won = true
                return true
            }
            if player == stalker {
                lost = true
                return true
            }
        }
        guard advanced else { return false }
        moves += 1

        let radius = isSprinting ? 4 + min(2, max(0, stage - 10) / 5) : 1
        lastNoiseOrigin = player
        lastNoiseRadius = radius
        if player.manhattan(to: stalker) <= radius {
            alertLevel = 2
            lastNoiseOrigin = player
        } else if alertLevel > 0 {
            alertLevel = max(0, alertLevel - 1)
        }

        // Move blind stalker toward noise origin (or patrol toward center if calm)
        let target = (alertLevel >= 1 ? lastNoiseOrigin : nil) ?? GridCoord(gridSize / 2, gridSize / 2)
        let stalkerSpeed = (alertLevel == 2 && stage >= 4) ? 2 : 1
        for _ in 0..<stalkerSpeed {
            if let path = MazePathfinder.shortestPath(walls: walls, from: stalker, to: target), path.count > 1 {
                stalker = path[1]
            }
            if stalker == player {
                lost = true
                return true
            }
        }
        return true
    }
}

// MARK: - 7. Blind Echo (Concealed Avatar + Stereo/Haptic Wall Echo)

public struct BlindEchoState: Codable, Sendable {
    public var stage: Int
    public var gridSize: Int
    public var walls: [[Bool]]
    public var hiddenPlayer: GridCoord
    public var exit: GridCoord
    public var stepLog: [String] = []
    public var lastEchoMessage: String = "Tap compass directions — listen for walls vs. open chimes."
    public var moves: Int = 0
    public var revealPeekUsed: Bool = false
    public var won: Bool = false

    public static func make(stage: Int, seed: UInt64 = 707) -> BlindEchoState {
        let n = min(10, 5 + stage / 3)
        let walls = MazePathfinder.generateMaze(rows: n, cols: n, seed: seed &+ UInt64(stage) &* 7121, extraOpenings: max(1, 2 - stage / 12))
        var rng = MazeSeedRNG(seed: seed &+ UInt64(stage) &* 131)
        var start = GridCoord(0, 0)
        // Random open start away from exit after stage 1
        if stage > 1 {
            for _ in 0..<12 {
                let rr = rng.nextInt(upperBound: max(1, n - 1))
                let cc = rng.nextInt(upperBound: max(1, n - 1))
                if !walls[rr][cc] { start = GridCoord(rr, cc); break }
            }
        }
        return BlindEchoState(stage: stage, gridSize: n, walls: walls, hiddenPlayer: start, exit: GridCoord(n - 1, n - 1))
    }

    @discardableResult
    public mutating func step(_ dir: MazeDirection) -> Bool {
        guard !won else { return false }
        let target = GridCoord(hiddenPlayer.r + dir.dr, hiddenPlayer.c + dir.dc)
        moves += 1
        if target.r < 0 || target.r >= gridSize || target.c < 0 || target.c >= gridSize || walls[target.r][target.c] {
            MazeSensoryFeedback.shared.playWallBumpEcho()
            lastEchoMessage = "THUD (\(dir.rawValue.uppercased())): Solid stone wall!"
            stepLog.insert("✖ \(dir.rawValue.prefix(1).uppercased()) wall", at: 0)
            return false
        }
        hiddenPlayer = target
        let dist = hiddenPlayer.manhattan(to: exit)
        MazeSensoryFeedback.shared.playSoftStepEcho(distanceToExit: dist)
        lastEchoMessage = "CHIME (\(dir.rawValue.uppercased())): Step clear — exit echo distance \(dist)."
        stepLog.insert("✓ \(dir.rawValue.prefix(1).uppercased()) (d=\(dist))", at: 0)
        if stepLog.count > 12 { stepLog = Array(stepLog.prefix(12)) }
        if hiddenPlayer == exit { won = true }
        return true
    }
}

// MARK: - 8. Flash Memory (Brief Reveal + Pitch Darkness + Traps)

public struct FlashMemoryState: Codable, Sendable {
    public var stage: Int
    public var gridSize: Int
    public var walls: [[Bool]]
    public var traps: Set<GridCoord>
    public var player: GridCoord = GridCoord(0, 0)
    public var exit: GridCoord
    public var isFlashing: Bool = true
    public var shields: Int = 3
    public var moves: Int = 0
    public var won: Bool = false
    public var lost: Bool = false

    public static func make(stage: Int, seed: UInt64 = 808) -> FlashMemoryState {
        let n = min(10, 6 + stage / 3)
        let walls = MazePathfinder.generateMaze(rows: n, cols: n, seed: seed &+ UInt64(stage) &* 8219, extraOpenings: 4)
        var rng = MazeSeedRNG(seed: seed &+ UInt64(stage) &* 337)
        let safePath = Set(MazePathfinder.shortestPath(walls: walls, from: GridCoord(0, 0), to: GridCoord(n - 1, n - 1)) ?? [])
        var traps = Set<GridCoord>()
        for r in 0..<n {
            for c in 0..<n where !walls[r][c] {
                let g = GridCoord(r, c)
                let trapOdds = max(3, 4 - max(0, stage - 10) / 8)
                if !safePath.contains(g) && g != GridCoord(0, 0) && g != GridCoord(n - 1, n - 1) && rng.nextInt(upperBound: trapOdds) == 0 {
                    traps.insert(g)
                }
            }
        }
        return FlashMemoryState(stage: stage, gridSize: n, walls: walls, traps: traps, exit: GridCoord(n - 1, n - 1))
    }

    @discardableResult
    public mutating func step(_ dir: MazeDirection) -> Bool {
        guard !won, !lost else { return false }
        let next = GridCoord(player.r + dir.dr, player.c + dir.dc)
        guard next.r >= 0, next.r < gridSize, next.c >= 0, next.c < gridSize, !walls[next.r][next.c] else { return false }
        player = next
        moves += 1
        if traps.remove(next) != nil {
            shields -= 1
            if shields <= 0 { lost = true }
        }
        if player == exit { won = true }
        return true
    }
}

// MARK: - 9. WhiteOut: Hidden Path (Contact Wall Reveal + Sonar Pings)

public struct WhiteOutHiddenState: Codable, Sendable {
    public var stage: Int
    public var gridSize: Int
    public var walls: [[Bool]]
    public var revealedWalls: Set<GridCoord> = []
    public var revealedOpen: Set<GridCoord> = [GridCoord(0, 0)]
    public var sonarPingsLeft: Int = 3
    public var player: GridCoord = GridCoord(0, 0)
    public var exit: GridCoord
    public var moves: Int = 0
    public var won: Bool = false

    public static func make(stage: Int, seed: UInt64 = 909) -> WhiteOutHiddenState {
        let n = min(10, 6 + stage / 3)
        let walls = MazePathfinder.generateMaze(rows: n, cols: n, seed: seed &+ UInt64(stage) &* 9311, extraOpenings: max(1, 3 - stage / 10))
        return WhiteOutHiddenState(
            stage: stage,
            gridSize: n,
            walls: walls,
            sonarPingsLeft: stage >= 18 ? 2 : 3,
            exit: GridCoord(n - 1, n - 1)
        )
    }

    @discardableResult
    public mutating func step(_ dir: MazeDirection) -> Bool {
        guard !won else { return false }
        let next = GridCoord(player.r + dir.dr, player.c + dir.dc)
        guard next.r >= 0, next.r < gridSize, next.c >= 0, next.c < gridSize else { return false }
        moves += 1
        if walls[next.r][next.c] {
            revealedWalls.insert(next)
            return false
        }
        player = next
        revealedOpen.insert(next)
        if next == exit { won = true }
        return true
    }

    @discardableResult
    public mutating func triggerSonarPing() -> Bool {
        guard !won, sonarPingsLeft > 0 else { return false }
        sonarPingsLeft -= 1
        for dr in -1...1 {
            for dc in -1...1 {
                let c = GridCoord(player.r + dr, player.c + dc)
                guard c.r >= 0, c.r < gridSize, c.c >= 0, c.c < gridSize else { continue }
                if walls[c.r][c.c] { revealedWalls.insert(c) } else { revealedOpen.insert(c) }
            }
        }
        return true
    }
}

// MARK: - 10. Torch Radius (Shrinking Lantern + Amber Embers)

public struct TorchRadiusState: Codable, Sendable {
    public var stage: Int
    public var gridSize: Int
    public var walls: [[Bool]]
    public var embers: Set<GridCoord>
    public var visited: Set<GridCoord> = [GridCoord(0, 0)]
    public var player: GridCoord = GridCoord(0, 0)
    public var exit: GridCoord
    public var radius: Int = 3
    public var stepsSinceEmber: Int = 0
    public var moves: Int = 0
    public var won: Bool = false

    public static func make(stage: Int, seed: UInt64 = 1010) -> TorchRadiusState {
        let n = min(10, 7 + stage / 3)
        let walls = MazePathfinder.generateMaze(rows: n, cols: n, seed: seed &+ UInt64(stage) &* 4493, extraOpenings: 3)
        var rng = MazeSeedRNG(seed: seed &+ UInt64(stage) &* 223)
        var embers = Set<GridCoord>()
        for r in 0..<n {
            for c in 0..<n where !walls[r][c] {
                let g = GridCoord(r, c)
                let emberOdds = 6 + max(0, stage - 10) / 4
                if g != GridCoord(0, 0) && g != GridCoord(n - 1, n - 1) && rng.nextInt(upperBound: emberOdds) == 0 {
                    embers.insert(g)
                }
            }
        }
        return TorchRadiusState(stage: stage, gridSize: n, walls: walls, embers: embers, exit: GridCoord(n - 1, n - 1))
    }

    public func isVisible(_ coord: GridCoord) -> Bool {
        guard coord.r >= 0, coord.r < gridSize, coord.c >= 0, coord.c < gridSize,
              coord.r < walls.count, coord.c < walls[coord.r].count,
              player.r >= 0, player.r < gridSize, player.r < walls.count,
              player.c >= 0, player.c < gridSize,
              player.c < walls[player.r].count,
              coord.manhattan(to: player) <= radius else { return false }

        var x = player.c
        var y = player.r
        let endX = coord.c
        let endY = coord.r
        let dx = abs(endX - x)
        let sx = x < endX ? 1 : -1
        let dy = -abs(endY - y)
        let sy = y < endY ? 1 : -1
        var error = dx + dy

        while x != endX || y != endY {
            let doubledError = 2 * error
            if doubledError >= dy {
                error += dy
                x += sx
            }
            if doubledError <= dx {
                error += dx
                y += sy
            }
            guard y >= 0, y < walls.count, x >= 0, x < walls[y].count else { return false }
            if walls[y][x] {
                return x == endX && y == endY
            }
        }
        return true
    }

    @discardableResult
    public mutating func step(_ dir: MazeDirection) -> Bool {
        guard !won else { return false }
        let next = GridCoord(player.r + dir.dr, player.c + dir.dc)
        guard next.r >= 0, next.r < gridSize, next.c >= 0, next.c < gridSize, !walls[next.r][next.c] else { return false }
        player = next
        visited.insert(next)
        moves += 1
        if embers.remove(next) != nil {
            radius = 3
            stepsSinceEmber = 0
        } else {
            stepsSinceEmber += 1
            if stepsSinceEmber.isMultiple(of: 5) {
                radius = max(1, radius - 1) // Boundary invariant: radius >= 1
            }
        }
        if player == exit { won = true }
        return true
    }
}

// MARK: - 11. Guard Cones (Wall-Occluded Raycast Stealth)

public struct GuardPatrol: Codable, Hashable, Sendable {
    public var coord: GridCoord
    public var facing: MazeDirection
}

public struct GuardConesState: Codable, Sendable {
    public var stage: Int
    public var gridSize: Int
    public var walls: [[Bool]]
    public var guards: [GuardPatrol]
    public var player: GridCoord = GridCoord(0, 0)
    public var exit: GridCoord
    public var lives: Int = 3
    public var moves: Int = 0
    public var won: Bool = false
    public var lost: Bool = false

    public static func make(stage: Int, seed: UInt64 = 1111) -> GuardConesState {
        let n = min(10, 7 + stage / 3)
        let walls = MazePathfinder.generateMaze(rows: n, cols: n, seed: seed &+ UInt64(stage) &* 5237, extraOpenings: 5)
        var rng = MazeSeedRNG(seed: seed &+ UInt64(stage) &* 677)
        var guards: [GuardPatrol] = []
        let targetCount = min(5, 2 + stage / 4)
        for _ in 0..<30 where guards.count < targetCount {
            let r = 2 + rng.nextInt(upperBound: max(1, n - 2))
            let c = 2 + rng.nextInt(upperBound: max(1, n - 2))
            let g = GridCoord(r, c)
            if !walls[r][c] && g != GridCoord(n - 1, n - 1) && !guards.contains(where: { $0.coord == g }) {
                let dirs = MazeDirection.allCases
                guards.append(GuardPatrol(coord: g, facing: dirs[rng.nextInt(upperBound: dirs.count)]))
            }
        }
        return GuardConesState(stage: stage, gridSize: n, walls: walls, guards: guards, exit: GridCoord(n - 1, n - 1))
    }

    /// Computes each guard's wall-occluded light shaft, up to five tiles ahead.
    public var visionRays: [[GridCoord]] {
        let visionRange = min(5, 3 + max(0, stage - 10) / 6)
        return guards.map { g in
            var ray: [GridCoord] = []
            for dist in 1...visionRange {
                let probe = GridCoord(g.coord.r + g.facing.dr * dist, g.coord.c + g.facing.dc * dist)
                guard probe.r >= 0, probe.r < gridSize, probe.c >= 0, probe.c < gridSize,
                      probe.r < walls.count, probe.c < walls[probe.r].count, !walls[probe.r][probe.c] else {
                    break // occluded by solid wall
                }
                ray.append(probe)
            }
            return ray
        }
    }

    /// Computes the union of all cells covered by guards' wall-occluded rays.
    public func visionTiles() -> Set<GridCoord> {
        Set(visionRays.flatMap { $0 })
    }

    @discardableResult
    public mutating func step(_ dir: MazeDirection?) -> Bool {
        guard !won, !lost else { return false }
        if let dir {
            let next = GridCoord(player.r + dir.dr, player.c + dir.dc)
            guard next.r >= 0, next.r < gridSize, next.c >= 0, next.c < gridSize, !walls[next.r][next.c] else { return false }
            player = next
        }
        moves += 1
        if player == exit {
            won = true
            return true
        }
        // Advance/rotate guards
        for i in guards.indices {
            let ahead = GridCoord(guards[i].coord.r + guards[i].facing.dr, guards[i].coord.c + guards[i].facing.dc)
            if ahead.r >= 0, ahead.r < gridSize, ahead.c >= 0, ahead.c < gridSize, !walls[ahead.r][ahead.c], ahead != exit {
                guards[i].coord = ahead
            } else {
                // Rotate clockwise cleanly
                switch guards[i].facing {
                case .up: guards[i].facing = .right
                case .right: guards[i].facing = .down
                case .down: guards[i].facing = .left
                case .left: guards[i].facing = .up
                }
            }
        }
        if guards.contains(where: { $0.coord == player }) || visionTiles().contains(player) {
            lives -= 1
            if lives <= 0 {
                lost = true
            } else {
                player = GridCoord(0, 0)
            }
        }
        return true
    }
}
