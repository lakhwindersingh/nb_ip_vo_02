import Foundation

// MARK: - 1. Hyperbolic Maze (Poincaré Disk Tiling + Hunters)

public struct HyperbolicPoint: Hashable, Codable, Sendable {
    public var x: Double
    public var y: Double

    public init(x: Double, y: Double) {
        // Strict Poincaré disk boundary clamp: |z| < 0.98
        let r2 = x * x + y * y
        if r2 >= 0.9604 {
            let scale = 0.979 / sqrt(r2)
            self.x = x * scale
            self.y = y * scale
        } else {
            self.x = x
            self.y = y
        }
    }

    public var magnitude: Double { sqrt(x * x + y * y) }

    /// Möbius recenter translating `origin` to (0, 0), clamped strictly inside unit disk.
    public func recentered(around a: HyperbolicPoint) -> HyperbolicPoint {
        // Complex (z - a) / (1 - conj(a) * z)
        let zx = x - a.x
        let zy = y - a.y
        let dx = 1.0 - (a.x * x + a.y * y)
        let dy = -(a.x * y - a.y * x)
        let denom = max(1e-6, dx * dx + dy * dy)
        return HyperbolicPoint(
            x: (zx * dx + zy * dy) / denom,
            y: (zy * dx - zx * dy) / denom
        )
    }
}

public struct HyperbolicMazeState: Codable, Sendable {
    public var stage: Int
    public var playerNode: Int
    public var portalNode: Int
    public var relics: Set<Int>
    public var collectedRelics: Int
    public var targetRelics: Int
    public var hunters: [Int]
    public var nodeCoords: [HyperbolicPoint]
    public var adjacency: [[Int]]
    public var moves: Int = 0
    public var won: Bool = false
    public var lost: Bool = false

    public static func make(stage: Int, seed: UInt64 = 101) -> HyperbolicMazeState {
        // Build a deterministic 2-ring hyperbolic-style heptagonal tree + cross-chords (22 nodes)
        var rng = MazeSeedRNG(seed: seed &+ UInt64(stage) &* 7919)
        var pts: [HyperbolicPoint] = [HyperbolicPoint(x: 0, y: 0)]
        var adj = Array(repeating: [Int](), count: 22)

        func connect(_ u: Int, _ v: Int) {
            if !adj[u].contains(v) { adj[u].append(v) }
            if !adj[v].contains(u) { adj[v].append(u) }
        }

        // Ring 1: 7 nodes at radius 0.42
        for i in 0..<7 {
            let a = Double(i) * (2.0 * .pi / 7.0)
            pts.append(HyperbolicPoint(x: 0.42 * cos(a), y: 0.42 * sin(a)))
            connect(0, i + 1)
            connect(i + 1, ((i + 1) % 7) + 1)
        }
        // Ring 2: 14 nodes at radius 0.78
        for i in 0..<14 {
            let a = Double(i) * (2.0 * .pi / 14.0)
            pts.append(HyperbolicPoint(x: 0.78 * cos(a), y: 0.78 * sin(a)))
            let parent = (i / 2) + 1
            connect(parent, 8 + i)
            if i % 2 == 1 {
                connect(8 + i, 8 + ((i + 1) % 14))
            }
        }
        // Extra hyperbolic ring chords to escape pursuers cleanly
        for i in stride(from: 0, to: 14, by: 2) {
            connect(8 + i, 8 + ((i + 1) % 14))
        }

        var relicCandidates = Array(8..<22)
        rng.shuffle(&relicCandidates)
        let target = min(6, 2 + stage / 2)
        let relics = Set(relicCandidates.prefix(target + 1))
        let portal = relicCandidates.last ?? 21
        let hunterCount = min(4, 1 + (stage - 1) / 3)
        let occupiedGoals = relics.union([portal])
        let hunters = Array(relicCandidates.filter { !occupiedGoals.contains($0) }.prefix(hunterCount))

        return HyperbolicMazeState(
            stage: stage,
            playerNode: 0,
            portalNode: portal,
            relics: relics,
            collectedRelics: 0,
            targetRelics: target,
            hunters: hunters.isEmpty ? [15] : hunters,
            nodeCoords: pts,
            adjacency: adj
        )
    }

    /// Re-centers rendered node coordinates around `playerNode` while maintaining Poincaré clamping.
    public var diskPositions: [HyperbolicPoint] {
        let origin = nodeCoords[playerNode]
        return nodeCoords.map { $0.recentered(around: origin) }
    }

    @discardableResult
    public mutating func move(to neighbor: Int) -> Bool {
        guard !won, !lost, adjacency[playerNode].contains(neighbor) else { return false }
        playerNode = neighbor
        moves += 1
        if relics.remove(neighbor) != nil {
            collectedRelics += 1
        }
        if collectedRelics >= targetRelics && playerNode == portalNode {
            won = true
            return true
        }
        // Hunters step 1 node toward player via BFS
        for hIdx in hunters.indices {
            let cur = hunters[hIdx]
            if cur == playerNode {
                lost = true
                return true
            }
            if let next = shortestNextStep(from: cur, to: playerNode) {
                hunters[hIdx] = next
                if next == playerNode {
                    lost = true
                    return true
                }
            }
        }
        return true
    }

    private func shortestNextStep(from start: Int, to goal: Int) -> Int? {
        var visited = Set([start])
        var firstStep: [Int: Int] = [:]
        var queue = [start]
        var head = 0
        while head < queue.count {
            let u = queue[head]
            head += 1
            for v in adjacency[u] where !visited.contains(v) {
                visited.insert(v)
                firstStep[v] = (u == start) ? v : firstStep[u]
                if v == goal { return firstStep[v] }
                queue.append(v)
            }
        }
        return nil
    }
}

// MARK: - 2. Camera Shift (Nymphiad-inspired Coupled Wall Shift)

public struct CameraShiftState: Codable, Sendable {
    public var stage: Int
    public var rows: Int
    public var cols: Int
    public var staticWalls: [[Bool]]
    public var linkedBlocks: Set<GridCoord>
    public var player: GridCoord
    public var exit: GridCoord
    public var cameraOffset: GridCoord = GridCoord(0, 0)
    public var moves: Int = 0
    public var won: Bool = false
    public var lastRejectedReason: String?

    public static func make(stage: Int, seed: UInt64 = 202) -> CameraShiftState {
        let size = min(10, 6 + stage / 3)
        let walls = MazePathfinder.generateMaze(rows: size, cols: size, seed: seed &+ UInt64(stage) &* 3571, extraOpenings: 3)
        var rng = MazeSeedRNG(seed: seed &+ UInt64(stage) &* 991)
        let start = GridCoord(0, 0)
        let goal = GridCoord(size - 1, size - 1)
        let protectedRoute = Set(MazePathfinder.shortestPath(walls: walls, from: start, to: goal) ?? [])
        let linkedBlockOdds = max(3, 6 - stage / 5)
        var linked = Set<GridCoord>()
        for r in 1..<(size - 1) {
            for c in 1..<(size - 1) {
                let coord = GridCoord(r, c)
                if !walls[r][c] && !protectedRoute.contains(coord) && rng.nextInt(upperBound: linkedBlockOdds) == 0 {
                    linked.insert(coord)
                }
            }
        }
        return CameraShiftState(
            stage: stage,
            rows: size,
            cols: size,
            staticWalls: walls,
            linkedBlocks: linked,
            player: start,
            exit: goal
        )
    }

    public func isBlocked(_ coord: GridCoord) -> Bool {
        guard coord.r >= 0, coord.r < rows, coord.c >= 0, coord.c < cols else { return true }
        return staticWalls[coord.r][coord.c] || linkedBlocks.contains(coord)
    }

    @discardableResult
    public mutating func stepHero(_ dir: MazeDirection) -> Bool {
        guard !won else { return false }
        lastRejectedReason = nil
        let target = GridCoord(player.r + dir.dr, player.c + dir.dc)
        guard !isBlocked(target) else { return false }
        player = target
        moves += 1
        if player == exit { won = true }
        return true
    }

    /// Shifts all camera-linked blocks by 1 tile; enforces 1-tile safe corridor invariant around hero.
    @discardableResult
    public mutating func shiftCamera(_ dir: MazeDirection) -> Bool {
        guard !won else { return false }
        var nextBlocks = Set<GridCoord>()
        for b in linkedBlocks {
            let nr = (b.r + dir.dr + rows) % rows
            let nc = (b.c + dir.dc + cols) % cols
            let shifted = GridCoord(nr, nc)
            // Boundary condition: never shift a linked block onto player or exit.
            if shifted == player || shifted == exit {
                lastRejectedReason = "Safe corridor blocked camera shift onto player/exit."
                return false
            }
            nextBlocks.insert(shifted)
        }
        linkedBlocks = nextBlocks
        cameraOffset = GridCoord(cameraOffset.r + dir.dr, cameraOffset.c + dir.dc)
        moves += 1
        lastRejectedReason = nil
        return true
    }
}

// MARK: - 3. Sliding Rooms (Modular Room Slide + 90° Rotate)

public struct RoomTile: Codable, Hashable, Sendable {
    public var id: Int
    public var doors: Set<MazeDirection>
    public var isExit: Bool

    public mutating func rotateCW() {
        let mapped = doors.map { dir -> MazeDirection in
            switch dir {
            case .up: return .right
            case .right: return .down
            case .down: return .left
            case .left: return .up
            }
        }
        doors = Set(mapped)
    }
}

public struct SlidingRoomsState: Codable, Sendable {
    public var stage: Int
    public var gridSize: Int
    public var rooms: [[RoomTile?]]
    public var emptyCoord: GridCoord
    public var playerRoomCoord: GridCoord
    public var moves: Int = 0
    public var won: Bool = false
    public var lastNotice: String?

    public static func make(stage: Int, seed: UInt64 = 303) -> SlidingRoomsState {
        let n = stage <= 5 ? 3 : (stage <= 10 ? 4 : 5)
        var rng = MazeSeedRNG(seed: seed &+ UInt64(stage) &* 4211)
        var grid: [[RoomTile?]] = Array(repeating: Array(repeating: nil, count: n), count: n)
        var nextID = 1
        let presets: [Set<MazeDirection>] = [
            [.up, .down, .left, .right],
            [.up, .right, .down],
            [.left, .right, .down],
            [.up, .right],
            [.down, .left],
            [.up, .down],
            [.left, .right]
        ]
        for r in 0..<n {
            for c in 0..<n {
                if r == n - 1 && c == n - 2 { continue } // leave 1 empty gap
                if r == 0 && c == 0 {
                    grid[r][c] = RoomTile(id: nextID, doors: [.right, .down], isExit: false)
                } else if r == n - 1 && c == n - 1 {
                    grid[r][c] = RoomTile(id: nextID, doors: [.up, .left], isExit: true)
                } else {
                    let template = presets[rng.nextInt(upperBound: presets.count)]
                    grid[r][c] = RoomTile(id: nextID, doors: template, isExit: false)
                }
                nextID += 1
            }
        }
        return SlidingRoomsState(
            stage: stage,
            gridSize: n,
            rooms: grid,
            emptyCoord: GridCoord(n - 1, n - 2),
            playerRoomCoord: GridCoord(0, 0)
        )
    }

    @discardableResult
    public mutating func slideRoom(at coord: GridCoord) -> Bool {
        guard !won,
              rooms.indices.contains(coord.r), rooms[coord.r].indices.contains(coord.c),
              coord.manhattan(to: emptyCoord) == 1,
              let moving = rooms[coord.r][coord.c] else { return false }
        if moving.isExit {
            lastNotice = "Anchor rule: Exit Sanctum stays locked in place."
            return false
        }
        rooms[emptyCoord.r][emptyCoord.c] = moving
        rooms[coord.r][coord.c] = nil
        if playerRoomCoord == coord {
            playerRoomCoord = emptyCoord
        }
        emptyCoord = coord
        moves += 1
        lastNotice = nil
        return true
    }

    @discardableResult
    public mutating func rotateRoom(at coord: GridCoord) -> Bool {
        guard !won, rooms.indices.contains(coord.r), rooms[coord.r].indices.contains(coord.c),
              var room = rooms[coord.r][coord.c], !room.isExit else { return false }
        room.rotateCW()
        rooms[coord.r][coord.c] = room
        moves += 1
        return true
    }

    public func canHeroMove(to target: GridCoord) -> Bool {
        guard target.r >= 0, target.r < gridSize, target.c >= 0, target.c < gridSize,
              target.manhattan(to: playerRoomCoord) == 1,
              let fromRoom = rooms[playerRoomCoord.r][playerRoomCoord.c],
              let toRoom = rooms[target.r][target.c] else { return false }
        let dr = target.r - playerRoomCoord.r
        let dc = target.c - playerRoomCoord.c
        let (outDir, inDir): (MazeDirection, MazeDirection) =
            dr == -1 ? (.up, .down) :
            dr == 1 ? (.down, .up) :
            dc == -1 ? (.left, .right) : (.right, .left)
        return fromRoom.doors.contains(outDir) && toRoom.doors.contains(inDir)
    }

    @discardableResult
    public mutating func moveHero(to target: GridCoord) -> Bool {
        guard !won, canHeroMove(to: target) else { return false }
        playerRoomCoord = target
        moves += 1
        if rooms[target.r][target.c]?.isExit == true { won = true }
        return true
    }
}

// MARK: - 4. Multi-Floor Citadel (Rule-Coupled 3-Floor Castle)

public struct MultiFloorCitadelState: Codable, Sendable {
    public var stage: Int
    public var gridSize: Int
    public var floors: [[[Bool]]] // [3][r][c] permanent walls
    public var phasePolarityA: [[GridCoord]] // open when switchParity == false
    public var phasePolarityB: [[GridCoord]] // open when switchParity == true
    public var stairsUp: [GridCoord] // floor 0->1, floor 1->2
    public var runeSwitches: [GridCoord] // one per floor
    public var switchParity: Bool = false
    public var currentFloor: Int = 0
    public var player: GridCoord = GridCoord(0, 0)
    public var exitFloor: Int = 2
    public var exitCoord: GridCoord
    public var moves: Int = 0
    public var won: Bool = false

    public static func make(stage: Int, seed: UInt64 = 404) -> MultiFloorCitadelState {
        let n = min(9, 6 + max(0, stage - 10) / 4)
        var floors: [[[Bool]]] = []
        for f in 0..<3 {
            floors.append(MazePathfinder.generateMaze(rows: n, cols: n, seed: seed &+ UInt64(stage * 10 + f), extraOpenings: 3))
        }
        let sUp = [GridCoord(n - 1, 1), GridCoord(1, n - 1), GridCoord(n - 1, n - 1)]
        for f in 0..<3 { floors[f][sUp[f].r][sUp[f].c] = false }
        let runes = [GridCoord(1, 2), GridCoord(2, 3), GridCoord(3, 1)]
        for f in 0..<3 { floors[f][runes[f].r][runes[f].c] = false }
        let exitC = GridCoord(n - 1, n - 1)
        floors[2][exitC.r][exitC.c] = false

        let phaseA = [[GridCoord(2, 1)], [GridCoord(3, 2)], [GridCoord(4, 3)]]
        let phaseB = [[GridCoord(1, 4)], [GridCoord(4, 1)], [GridCoord(2, 4)]]
        for f in 0..<3 {
            for p in phaseA[f] { floors[f][p.r][p.c] = false }
            for p in phaseB[f] { floors[f][p.r][p.c] = false }
        }

        return MultiFloorCitadelState(
            stage: stage,
            gridSize: n,
            floors: floors,
            phasePolarityA: phaseA,
            phasePolarityB: phaseB,
            stairsUp: sUp,
            runeSwitches: runes,
            exitCoord: exitC
        )
    }

    public func isWalkable(floor: Int, coord: GridCoord) -> Bool {
        guard floor >= 0, floor < 3, coord.r >= 0, coord.r < gridSize, coord.c >= 0, coord.c < gridSize else { return false }
        if floors[floor][coord.r][coord.c] { return false }
        if switchParity && phasePolarityA[floor].contains(coord) { return false }
        if !switchParity && phasePolarityB[floor].contains(coord) { return false }
        return true
    }

    @discardableResult
    public mutating func step(_ dir: MazeDirection) -> Bool {
        guard !won else { return false }
        let target = GridCoord(player.r + dir.dr, player.c + dir.dc)
        guard isWalkable(floor: currentFloor, coord: target) else { return false }
        player = target
        moves += 1
        if target == runeSwitches[currentFloor] {
            let nextParity = !switchParity
            let blockedByFlip = (nextParity && phasePolarityA[currentFloor].contains(player))
                || (!nextParity && phasePolarityB[currentFloor].contains(player))
            if !blockedByFlip { switchParity = nextParity }
        }
        if currentFloor < 2 && target == stairsUp[currentFloor] {
            currentFloor += 1
        } else if currentFloor > 0 && target == stairsUp[currentFloor - 1] {
            currentFloor -= 1
        }
        if currentFloor == exitFloor && player == exitCoord {
            won = true
        }
        return true
    }

    @discardableResult
    public mutating func switchFloor(_ floor: Int) -> Bool {
        guard !won, (0..<3).contains(floor), abs(floor - currentFloor) == 1 else { return false }
        // Only climb/descend when standing on a shared stairwell
        let allowed = (floor > currentFloor && player == stairsUp[currentFloor])
            || (floor < currentFloor && player == stairsUp[floor])
        guard allowed else { return false }
        currentFloor = floor
        moves += 1
        return true
    }
}

// MARK: - 5. Morphing Labyrinth (Rhythmic Phase Gates)

public struct MorphingLabyrinthState: Codable, Sendable {
    public var stage: Int
    public var gridSize: Int
    public var baseWalls: [[Bool]]
    public var phaseGates: [GridCoord: Int] // period 2 or 3
    public var player: GridCoord = GridCoord(0, 0)
    public var exit: GridCoord
    public var beat: Int = 0
    public var moves: Int = 0
    public var won: Bool = false

    public static func make(stage: Int, seed: UInt64 = 505) -> MorphingLabyrinthState {
        let n = min(10, 6 + stage / 3)
        let walls = MazePathfinder.generateMaze(rows: n, cols: n, seed: seed &+ UInt64(stage) &* 5119, extraOpenings: 4)
        var rng = MazeSeedRNG(seed: seed &+ UInt64(stage) &* 8191)
        var gates: [GridCoord: Int] = [:]
        let gateOdds = max(3, 5 - stage / 8)
        for r in 0..<n {
            for c in 0..<n where !walls[r][c] {
                let g = GridCoord(r, c)
                if g != GridCoord(0, 0) && g != GridCoord(n - 1, n - 1) && rng.nextInt(upperBound: gateOdds) == 0 {
                    gates[g] = rng.nextInt(upperBound: 2) == 0 ? 2 : 3
                }
            }
        }
        return MorphingLabyrinthState(
            stage: stage,
            gridSize: n,
            baseWalls: walls,
            phaseGates: gates,
            exit: GridCoord(n - 1, n - 1)
        )
    }

    public func isGateClosed(_ coord: GridCoord, atBeat b: Int) -> Bool {
        guard let period = phaseGates[coord] else { return false }
        return (b % period) == (period - 1)
    }

    public func isOpen(_ coord: GridCoord) -> Bool {
        guard coord.r >= 0, coord.r < gridSize, coord.c >= 0, coord.c < gridSize else { return false }
        return !baseWalls[coord.r][coord.c] && !isGateClosed(coord, atBeat: beat)
    }

    @discardableResult
    public mutating func step(_ dir: MazeDirection?) -> Bool {
        guard !won else { return false }
        let nextBeat = beat + 1
        if let dir {
            let target = GridCoord(player.r + dir.dr, player.c + dir.dc)
            guard target.r >= 0, target.r < gridSize, target.c >= 0, target.c < gridSize,
                  !baseWalls[target.r][target.c],
                  !isGateClosed(target, atBeat: beat) else { return false }
            player = target
        }
        beat = nextBeat
        moves += 1
        if player == exit { won = true }
        return true
    }
}
