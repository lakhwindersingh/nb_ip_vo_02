import Foundation

// MARK: - 12. Swarm Tide (Liquid War-inspired Fluid Particle Army)

public struct SwarmParticle: Codable, Hashable, Sendable {
    public var r: Int
    public var c: Int
    public var team: Int // 0 = Player Gold, 1 = AI Sapphire, 2 = AI Emerald
    public var hp: Int
}

public struct SwarmTideState: Codable, Sendable {
    public var stage: Int
    public var gridSize: Int
    public var walls: [[Bool]]
    public var playerBeacon: GridCoord
    public var enemyBeacon: GridCoord
    public var particles: [SwarmParticle]
    public var ticks: Int = 0
    public var won: Bool = false
    public var lost: Bool = false

    public var playerCount: Int { particles.filter { $0.team == 0 }.count }
    public var enemyCount: Int { particles.filter { $0.team != 0 }.count }

    public static func make(stage: Int, seed: UInt64 = 1212) -> SwarmTideState {
        let n = 11
        let walls = MazePathfinder.generateMaze(rows: n, cols: n, seed: seed &+ UInt64(stage) &* 3187, extraOpenings: 10)
        var openCells: [GridCoord] = []
        for r in 0..<n {
            for c in 0..<n where !walls[r][c] {
                openCells.append(GridCoord(r, c))
            }
        }
        var parts: [SwarmParticle] = []
        for coord in openCells.prefix(36) {
            parts.append(SwarmParticle(r: coord.r, c: coord.c, team: 0, hp: 3))
        }
        let enemyTeam = stage >= 4 ? 2 : 1
        let advancedOpponents = min(10, max(0, stage - 10))
        let enemyCount = min(32 + advancedOpponents * 2, max(0, openCells.count - 36))
        for (idx, coord) in openCells.dropFirst(36).suffix(enemyCount).enumerated() {
            let team = (stage >= 4 && idx % 2 == 0) ? 2 : enemyTeam
            parts.append(SwarmParticle(r: coord.r, c: coord.c, team: team, hp: 3))
        }
        return SwarmTideState(
            stage: stage,
            gridSize: n,
            walls: walls,
            playerBeacon: openCells.first ?? GridCoord(0, 0),
            enemyBeacon: openCells.last ?? GridCoord(n - 1, n - 1),
            particles: parts
        )
    }

    public mutating func setBeacon(_ coord: GridCoord) {
        guard !won, !lost,
              coord.r >= 0, coord.r < gridSize, coord.c >= 0, coord.c < gridSize,
              !walls[coord.r][coord.c] else { return }
        playerBeacon = coord
    }

    /// Advances 1 fluid-gradient tick while preserving total particle conservation invariant.
    public mutating func stepTick() {
        guard !won, !lost else { return }
        ticks += 1
        // Enemy beacon aims toward centroid of player particles
        let pParts = particles.filter { $0.team == 0 }
        if let sample = pParts.first {
            enemyBeacon = GridCoord(sample.r, sample.c)
        }
        let pGrad = bfsDistances(from: playerBeacon)
        let eGrad = bfsDistances(from: enemyBeacon)

        for i in particles.indices {
            let cur = GridCoord(particles[i].r, particles[i].c)
            let grad = particles[i].team == 0 ? pGrad : eGrad
            var best = cur
            var bestD = grad[cur.r][cur.c]
            for n in cur.neighbors(rows: gridSize, cols: gridSize) where !walls[n.r][n.c] {
                if grad[n.r][n.c] < bestD {
                    bestD = grad[n.r][n.c]
                    best = n
                }
            }
            particles[i].r = best.r
            particles[i].c = best.c
        }

        // Swarm conversion: if two opposing particles collide on same tile, majority neighborhood team converts minority.
        let grouped = Dictionary(grouping: particles.indices, by: { GridCoord(particles[$0].r, particles[$0].c) })
        for (_, indices) in grouped where indices.count >= 2 {
            let golds = indices.filter { particles[$0].team == 0 }.count
            let others = indices.count - golds
            if golds > others && others > 0 {
                for idx in indices { particles[idx].team = 0 }
            } else if others > golds && golds > 0 {
                let domTeam = particles[indices.first(where: { particles[$0].team != 0 }) ?? indices[0]].team
                for idx in indices { particles[idx].team = domTeam }
            }
        }

        if enemyCount == 0 { won = true }
        if playerCount == 0 { lost = true }
    }

    private func bfsDistances(from target: GridCoord) -> [[Int]] {
        var dist = Array(repeating: Array(repeating: Int.max, count: gridSize), count: gridSize)
        guard !walls[target.r][target.c] else { return dist }
        dist[target.r][target.c] = 0
        var queue = [target]
        var head = 0
        while head < queue.count {
            let cur = queue[head]
            head += 1
            for n in cur.neighbors(rows: gridSize, cols: gridSize) where !walls[n.r][n.c] && dist[n.r][n.c] == Int.max {
                dist[n.r][n.c] = dist[cur.r][cur.c] + 1
                queue.append(n)
            }
        }
        return dist
    }
}

// MARK: - 13. Card Labyrinth (Tactical Deck Roguelike Maze)

public enum MazeCardKind: String, Codable, Hashable, Sendable {
    case step = "Step 1"
    case dash = "Dash 2"
    case phaseWall = "Phase Wall"
    case wardShield = "Ward Shield"
}

public struct CardLabyrinthState: Codable, Sendable {
    public var stage: Int
    public var gridSize: Int
    public var walls: [[Bool]]
    public var hand: [MazeCardKind]
    public var selectedCardIndex: Int?
    public var player: GridCoord = GridCoord(0, 0)
    public var exit: GridCoord
    public var sentinels: [GridCoord]
    public var hp: Int = 3
    public var shieldActive: Bool = false
    public var moves: Int = 0
    public var won: Bool = false
    public var lost: Bool = false
    private var rng: MazeSeedRNG

    public static func make(stage: Int, seed: UInt64 = 1313) -> CardLabyrinthState {
        let n = min(10, 6 + stage / 3)
        let walls = MazePathfinder.generateMaze(rows: n, cols: n, seed: seed &+ UInt64(stage) &* 4129, extraOpenings: max(2, 4 - stage / 12))
        var rng = MazeSeedRNG(seed: seed &+ UInt64(stage) &* 97)
        var sentinelCandidates = (1..<(n - 1)).flatMap { r in
            (1..<(n - 1)).compactMap { c -> GridCoord? in
                !walls[r][c] ? GridCoord(r, c) : nil
            }
        }
        rng.shuffle(&sentinelCandidates)
        let sentinelCount = min(3, 1 + max(0, stage - 10) / 5)
        let sentinels = Array(sentinelCandidates.prefix(sentinelCount))
        return CardLabyrinthState(
            stage: stage,
            gridSize: n,
            walls: walls,
            hand: [.step, .dash, .phaseWall, .wardShield],
            selectedCardIndex: 0,
            exit: GridCoord(n - 1, n - 1),
            sentinels: sentinels,
            rng: rng
        )
    }

    public func legalTargets(for card: MazeCardKind) -> [GridCoord] {
        switch card {
        case .wardShield:
            return [player]
        case .step:
            return player.neighbors(rows: gridSize, cols: gridSize).filter { !walls[$0.r][$0.c] }
        case .dash:
            var targets: [GridCoord] = []
            for d in MazeDirection.allCases {
                let c1 = GridCoord(player.r + d.dr, player.c + d.dc)
                let c2 = GridCoord(player.r + d.dr * 2, player.c + d.dc * 2)
                if c1.r >= 0, c1.r < gridSize, c1.c >= 0, c1.c < gridSize, !walls[c1.r][c1.c] {
                    targets.append(c1)
                    if c2.r >= 0, c2.r < gridSize, c2.c >= 0, c2.c < gridSize, !walls[c2.r][c2.c] {
                        targets.append(c2)
                    }
                }
            }
            return targets
        case .phaseWall:
            var targets: [GridCoord] = []
            for d in MazeDirection.allCases {
                let c1 = GridCoord(player.r + d.dr, player.c + d.dc)
                let c2 = GridCoord(player.r + d.dr * 2, player.c + d.dc * 2)
                if c1.r >= 0, c1.r < gridSize, c1.c >= 0, c1.c < gridSize, walls[c1.r][c1.c],
                   c2.r >= 0, c2.r < gridSize, c2.c >= 0, c2.c < gridSize, !walls[c2.r][c2.c] {
                    targets.append(c2)
                }
            }
            return targets + player.neighbors(rows: gridSize, cols: gridSize).filter { !walls[$0.r][$0.c] }
        }
    }

    @discardableResult
    public mutating func playCard(at idx: Int, target: GridCoord) -> Bool {
        guard !won, !lost, hand.indices.contains(idx) else { return false }
        let card = hand[idx]
        guard legalTargets(for: card).contains(target) else { return false }
        if card == .wardShield {
            shieldActive = true
        } else {
            player = target
        }
        moves += 1
        // Draw replacement card (keep at least 1 movement card so zero softlocks)
        let pool: [MazeCardKind] = [.step, .step, .dash, .phaseWall, .wardShield]
        hand[idx] = pool[rng.nextInt(upperBound: pool.count)]
        if !hand.contains(.step) && !hand.contains(.dash) {
            hand[0] = .step
        }
        selectedCardIndex = 0
        if player == exit {
            won = true
            return true
        }
        // Sentinels advance 1 step toward player every 2 turns
        if moves.isMultiple(of: stage >= 15 ? 1 : 2) {
            for sIdx in sentinels.indices {
                if let path = MazePathfinder.shortestPath(walls: walls, from: sentinels[sIdx], to: player), path.count > 1 {
                    sentinels[sIdx] = path[1]
                }
                if sentinels[sIdx] == player {
                    if shieldActive {
                        shieldActive = false
                    } else {
                        hp -= 1
                        if hp <= 0 { lost = true }
                    }
                }
            }
        }
        return true
    }
}

// MARK: - 14. Timing Steps 3D (10-Level Timing Bar + Isometric Traps)

public struct TimingSteps3DState: Codable, Sendable {
    public var stage: Int
    public var gridSize: Int
    public var walls: [[Bool]]
    public var traps: Set<GridCoord>
    public var trapsArmed: Bool = false
    public var player: GridCoord = GridCoord(0, 0)
    public var exit: GridCoord
    public var stepsRemaining: Int = 0
    public var hp: Int = 3
    public var moves: Int = 0
    public var won: Bool = false
    public var lost: Bool = false

    public static func make(stage: Int, seed: UInt64 = 1414) -> TimingSteps3DState {
        let n = min(10, 7 + max(0, stage - 10) / 5)
        let walls = MazePathfinder.generateMaze(rows: n, cols: n, seed: seed &+ UInt64(stage) &* 6311, extraOpenings: 3)
        var rng = MazeSeedRNG(seed: seed &+ UInt64(stage) &* 199)
        var traps = Set<GridCoord>()
        for r in 0..<n {
            for c in 0..<n where !walls[r][c] {
                let g = GridCoord(r, c)
                let trapOdds = max(3, 5 - max(0, stage - 10) / 4)
                if g != GridCoord(0, 0) && g != GridCoord(n - 1, n - 1) && rng.nextInt(upperBound: trapOdds) == 0 {
                    traps.insert(g)
                }
            }
        }
        return TimingSteps3DState(stage: max(1, stage), gridSize: n, walls: walls, traps: traps, exit: GridCoord(n - 1, n - 1))
    }

    /// Evaluates normalized bar cursor [0, 1] into clamped movement steps [1, 3].
    @discardableResult
    public mutating func stopTimingBar(at normalizedPosition: Double) -> Int {
        guard !won, !lost, stepsRemaining == 0 else { return stepsRemaining }
        let distFromCenter = abs(normalizedPosition - 0.5)
        let advancedStages = max(0, stage - 10)
        let sweetSpot = max(0.06, 0.12 - Double(advancedStages) * 0.006)
        let outerBand = max(sweetSpot + 0.1, 0.28 - Double(advancedStages) * 0.01)
        let granted: Int
        if distFromCenter <= sweetSpot {
            granted = 3
        } else if distFromCenter <= outerBand {
            granted = 2
        } else {
            granted = 1
        }
        stepsRemaining = min(3, max(1, granted))
        return stepsRemaining
    }

    @discardableResult
    public mutating func step(_ dir: MazeDirection) -> Bool {
        guard !won, !lost, stepsRemaining > 0 else { return false }
        let next = GridCoord(player.r + dir.dr, player.c + dir.dc)
        guard next.r >= 0, next.r < gridSize, next.c >= 0, next.c < gridSize, !walls[next.r][next.c] else { return false }
        player = next
        stepsRemaining -= 1
        moves += 1
        if trapsArmed && traps.contains(player) {
            hp -= 1
            if hp <= 0 { lost = true; return true }
        }
        if player == exit {
            won = true
            return true
        }
        if stepsRemaining == 0 {
            trapsArmed.toggle()
            if trapsArmed && traps.contains(player) {
                hp -= 1
                if hp <= 0 { lost = true }
            }
        }
        return true
    }
}

// MARK: - 15. Tilt Ball Maze (4x Sub-Stepped Physics + Pitfall Forgiveness)

public struct TiltBallMazeState: Codable, Sendable {
    public var stage: Int
    public var gridSize: Int
    public var walls: [[Bool]]
    public var pitfalls: Set<GridCoord>
    public var ballX: Double
    public var ballY: Double
    public var velX: Double = 0
    public var velY: Double = 0
    public var goal: GridCoord
    public var ballRadius: Double = 0.30
    public var lives: Int = 3
    public var won: Bool = false
    public var lost: Bool = false

    public static func make(stage: Int, seed: UInt64 = 1515) -> TiltBallMazeState {
        let n = min(9, 7 + max(0, stage - 10) / 5)
        let walls = MazePathfinder.generateMaze(rows: n, cols: n, seed: seed &+ UInt64(stage) &* 7411, extraOpenings: 3)
        let safe = Set(MazePathfinder.shortestPath(walls: walls, from: GridCoord(0, 0), to: GridCoord(n - 1, n - 1)) ?? [])
        var rng = MazeSeedRNG(seed: seed &+ UInt64(stage) &* 443)
        var pits = Set<GridCoord>()
        for r in 0..<n {
            for c in 0..<n where !walls[r][c] {
                let g = GridCoord(r, c)
                let pitOdds = max(3, 5 - max(0, stage - 10) / 5)
                if !safe.contains(g) && g != GridCoord(0, 0) && g != GridCoord(n - 1, n - 1) && rng.nextInt(upperBound: pitOdds) == 0 {
                    pits.insert(g)
                }
            }
        }
        return TiltBallMazeState(
            stage: stage,
            gridSize: n,
            walls: walls,
            pitfalls: pits,
            ballX: 0.5,
            ballY: 0.5,
            goal: GridCoord(n - 1, n - 1)
        )
    }

    /// 4x sub-stepped integration prevents tunneling; 0.65 * radius pit-edge forgiveness.
    public mutating func stepPhysics(tiltX: Double, tiltY: Double, dt: Double = 1.0 / 60.0) {
        guard !won, !lost else { return }
        guard dt.isFinite, dt > 0, tiltX.isFinite, tiltY.isFinite,
              gridSize > 0, walls.count == gridSize, walls.allSatisfy({ $0.count == gridSize }),
              ballX.isFinite, ballY.isFinite, velX.isFinite, velY.isFinite,
              ballRadius.isFinite, ballRadius > 0, ballRadius < Double(gridSize) / 2,
              ballX >= ballRadius, ballX <= Double(gridSize) - ballRadius,
              ballY >= ballRadius, ballY <= Double(gridSize) - ballRadius else { return }
        let subDt = min(dt, 0.1) / 4.0
        let accel = 18.0
        for _ in 0..<4 {
            velX = (velX + max(-1.0, min(1.0, tiltX)) * accel * subDt) * 0.985
            velY = (velY + max(-1.0, min(1.0, tiltY)) * accel * subDt) * 0.985
            velX = max(-5.5, min(5.5, velX))
            velY = max(-5.5, min(5.5, velY))

            let nextX = ballX + velX * subDt
            if !collidesWall(x: nextX, y: ballY) {
                ballX = nextX
            } else {
                velX = -velX * 0.25
            }

            let nextY = ballY + velY * subDt
            if !collidesWall(x: ballX, y: nextY) {
                ballY = nextY
            } else {
                velY = -velY * 0.25
            }

            // Check goal
            let gx = Double(goal.c) + 0.5
            let gy = Double(goal.r) + 0.5
            if hypot(ballX - gx, ballY - gy) < 0.42 {
                won = true
                return
            }

            // Check pitfalls with 0.65 * ballRadius center-over-pit tolerance
            for p in pitfalls {
                let px = Double(p.c) + 0.5
                let py = Double(p.r) + 0.5
                if hypot(ballX - px, ballY - py) < ballRadius * 0.65 {
                    lives -= 1
                    ballX = 0.5
                    ballY = 0.5
                    velX = 0
                    velY = 0
                    if lives <= 0 { lost = true }
                    return
                }
            }
        }
    }

    private func collidesWall(x: Double, y: Double) -> Bool {
        guard x.isFinite, y.isFinite, ballRadius.isFinite, gridSize > 0 else { return true }
        let bound = Double(gridSize) - ballRadius
        if x < ballRadius || x > bound || y < ballRadius || y > bound { return true }
        let checks = [
            (x - ballRadius, y - ballRadius),
            (x + ballRadius, y - ballRadius),
            (x - ballRadius, y + ballRadius),
            (x + ballRadius, y + ballRadius)
        ]
        for (px, py) in checks {
            guard let r = Int(exactly: floor(py)), let c = Int(exactly: floor(px)),
                  walls.indices.contains(r), walls[r].indices.contains(c) else { return true }
            if walls[r][c] { return true }
        }
        return false
    }
}

// MARK: - 16. Ice Block Push (Frictionless Slide + Block-Crush Combat)

public struct IceBlockPushState: Codable, Sendable {
    public var stage: Int
    public var gridSize: Int
    public var walls: [[Bool]]
    public var blocks: Set<GridCoord>
    public var enemies: [GridCoord]
    public var player: GridCoord = GridCoord(0, 0)
    public var exit: GridCoord
    public var moves: Int = 0
    public var won: Bool = false

    public static func make(stage: Int, seed: UInt64 = 1616) -> IceBlockPushState {
        let n = 7
        var walls = Array(repeating: Array(repeating: false, count: n), count: n)
        var rng = MazeSeedRNG(seed: seed &+ UInt64(stage) &* 8521)
        for _ in 0..<4 {
            let r = 1 + rng.nextInt(upperBound: n - 2)
            let c = 1 + rng.nextInt(upperBound: n - 2)
            walls[r][c] = true
        }
        walls[0][0] = false
        walls[n - 1][n - 1] = false
        let block = GridCoord(1, 2)
        let block2 = GridCoord(3, 3)
        walls[block.r][block.c] = false
        walls[block2.r][block2.c] = false
        let enemy = GridCoord(1, n - 1)
        let enemy2 = GridCoord(n - 1, 3)
        walls[enemy.r][enemy.c] = false
        walls[enemy2.r][enemy2.c] = false
        let block3 = GridCoord(n - 2, 1)
        let enemy3 = GridCoord(n - 2, n - 1)
        if stage >= 11 {
            for c in 1..<n { walls[n - 2][c] = false }
        }

        return IceBlockPushState(
            stage: stage,
            gridSize: n,
            walls: walls,
            blocks: stage >= 11 ? [block, block2, block3] : [block, block2],
            enemies: stage >= 11 ? [enemy, enemy2, enemy3] : (stage >= 3 ? [enemy, enemy2] : [enemy]),
            exit: GridCoord(n - 1, n - 1)
        )
    }

    private func isSolid(_ c: GridCoord) -> Bool {
        guard c.r >= 0, c.r < gridSize, c.c >= 0, c.c < gridSize,
              walls.indices.contains(c.r), walls[c.r].indices.contains(c.c) else { return true }
        return walls[c.r][c.c]
    }

    private func isWithinBoard(_ c: GridCoord) -> Bool {
        c.r >= 0 && c.r < gridSize && c.c >= 0 && c.c < gridSize
    }

    /// Slides player across ice; if adjacent tile is an Ice Block, launches block until wall/edge (crushing pinned foes).
    @discardableResult
    public mutating func glide(_ dir: MazeDirection) -> Bool {
        guard !won, gridSize > 0, walls.count == gridSize,
              walls.allSatisfy({ $0.count == gridSize }),
              isWithinBoard(player), isWithinBoard(exit),
              blocks.allSatisfy(isWithinBoard), enemies.allSatisfy(isWithinBoard) else { return false }
        let adj = GridCoord(player.r + dir.dr, player.c + dir.dc)
        if blocks.contains(adj) {
            // Slide the ice block across the corridor!
            var cur = adj
            while true {
                let next = GridCoord(cur.r + dir.dr, cur.c + dir.dc)
                if isSolid(next) || blocks.contains(next) { break }
                cur = next
                // Crush enemy if pinned against solid/wall right behind it
                if let eIdx = enemies.firstIndex(of: cur) {
                    let behind = GridCoord(cur.r + dir.dr, cur.c + dir.dc)
                    if isSolid(behind) || blocks.contains(behind) {
                        enemies.remove(at: eIdx)
                    }
                }
            }
            if cur != adj {
                blocks.remove(adj)
                blocks.insert(cur)
                moves += 1
                return true
            }
            return false
        }

        // Slide player on frictionless ice
        var cur = player
        while true {
            let next = GridCoord(cur.r + dir.dr, cur.c + dir.dc)
            if isSolid(next) || blocks.contains(next) { break }
            cur = next
            if cur == exit && enemies.isEmpty {
                player = cur
                won = true
                moves += 1
                return true
            }
        }
        guard cur != player else { return false }
        player = cur
        moves += 1
        return true
    }
}
