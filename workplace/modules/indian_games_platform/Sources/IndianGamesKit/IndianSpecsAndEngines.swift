import Foundation

public struct SeededRandomGenerator: RandomNumberGenerator, Sendable {
    private var state: UInt64
    public init(seed: UInt64) { self.state = seed == 0 ? 0x9E37_79B9_7F4A_7C15 : seed }
    public mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}

public struct BoardNode: Sendable, Hashable {
    public let id: Int
    public let x: Double
    public let y: Double
    public init(id: Int, x: Double, y: Double) { self.id = id; self.x = x; self.y = y }
}

public struct JumpTriple: Sendable, Hashable {
    public let from: Int
    public let over: Int
    public let to: Int
    public init(_ f: Int, _ o: Int, _ t: Int) { self.from = f; self.over = o; self.to = t }
}

// MARK: - 1. Graph War, Hunt & Alignment Spec (10 Games)
public struct GraphWarSpec: Sendable {
    public let puzzleID: String
    public let nodes: [BoardNode]
    public let edges: [(Int, Int)]
    public let jumps: [JumpTriple]
    public let initialOwners: [Int] // 0 = empty, 1 = Player (Gold/Goat/Crow), 2 = AI (Sapphire/Tiger/Vulture)
    public let initialDropReserve: Int // > 0 for Aadu Puli (15) & Kaooa (7)
    public let isHuntGame: Bool
    public let captureTargetToWin: Int // For Tiger/Vulture, or 0 for War Games (capture all)
    public let isConcentricCircle: Bool
    public let ringCount: Int
}

public struct GraphWarAIMove: Sendable, Equatable {
    public let from: Int
    public let to: Int
    public let capturedNode: Int?

    public init(from: Int, to: Int, capturedNode: Int? = nil) {
        self.from = from
        self.to = to
        self.capturedNode = capturedNode
    }
}

public enum GraphWarAI {
    private static let alignmentLines = [
        [0, 1, 2], [3, 4, 5], [6, 7, 8], [0, 3, 6],
        [1, 4, 7], [2, 5, 8], [0, 4, 8], [2, 4, 6],
    ]

    public static func chooseMove(
        spec: GraphWarSpec,
        owners: [Int],
        level: DifficultyLevel,
        seed: UInt64 = 0,
        forcedFrom: Int? = nil,
        stage: Int = 1
    ) -> GraphWarAIMove? {
        guard owners.count == spec.nodes.count,
              spec.nodes.enumerated().allSatisfy({ $0.element.id == $0.offset }),
              owners.allSatisfy({ (0...2).contains($0) }),
              spec.edges.allSatisfy({ owners.indices.contains($0.0) && owners.indices.contains($0.1) }),
              spec.jumps.allSatisfy({ owners.indices.contains($0.from) && owners.indices.contains($0.over) && owners.indices.contains($0.to) }) else { return nil }
        let captures = captureMoves(spec: spec, owners: owners, side: 2, forcedFrom: forcedFrom)
        let candidates = forcedFrom != nil ? captures : (captures.isEmpty ? stepMoves(spec: spec, owners: owners, side: 2) : captures)
        guard !candidates.isEmpty else { return nil }
        let stageProfile = IndianGameStageProfile(stage: stage)
        let aiStrategyTier = stageProfile.strategyTier(for: level)
        guard aiStrategyTier > 0 else { return candidates[0] }
        if spec.puzzleID == "tant_fant" {
            if let winningMove = candidates.first(where: { completesAlignment($0, owners: owners, side: 2) }) {
                return winningMove
            }
            if aiStrategyTier >= 2,
               let blockingMove = candidates.first(where: { blocksAlignment($0, owners: owners) }) {
                return blockingMove
            }
        }

        return candidates.max { lhs, rhs in score(lhs) < score(rhs) }

        func score(_ move: GraphWarAIMove) -> Double {
            var next = owners
            next[move.from] = 0
            next[move.to] = 2
            if let captured = move.capturedNode { next[captured] = 0 }
            var value = evaluate(spec: spec, owners: next)
            let tieBreak = (seed ^ UInt64(move.from * 131 + move.to * 17)) % 997
            value += Double(tieBreak) / 10_000
            if aiStrategyTier >= 2 {
                let replies = captureMoves(spec: spec, owners: next, side: 1, forcedFrom: nil)
                if !replies.isEmpty {
                    let worstReply = replies.map { reply -> Double in
                        var afterReply = next
                        afterReply[reply.from] = 0
                        afterReply[reply.to] = 1
                        if let captured = reply.capturedNode { afterReply[captured] = 0 }
                        return evaluate(spec: spec, owners: afterReply)
                    }.min() ?? value
                    value = min(value, worstReply)
                }
            }
            if stageProfile.stage >= 7 {
                let immediateThreats = captureMoves(spec: spec, owners: next, side: 1, forcedFrom: nil).count
                value -= Double(immediateThreats * (stageProfile.stage - 6)) * 0.2
            }
            return value
        }
    }

    private static func captureMoves(spec: GraphWarSpec, owners: [Int], side: Int, forcedFrom: Int?) -> [GraphWarAIMove] {
        if spec.isHuntGame && side == 1 { return [] }
        return spec.jumps.compactMap { jump in
            guard forcedFrom == nil || jump.from == forcedFrom,
                  owners[jump.from] == side,
                  owners[jump.over] == (side == 1 ? 2 : 1),
                  owners[jump.to] == 0 else { return nil }
            return GraphWarAIMove(from: jump.from, to: jump.to, capturedNode: jump.over)
        }
    }

    private static func stepMoves(spec: GraphWarSpec, owners: [Int], side: Int) -> [GraphWarAIMove] {
        var moves: [GraphWarAIMove] = []
        for (from, owner) in owners.enumerated() where owner == side {
            for (a, b) in spec.edges {
                let to = a == from ? b : (b == from ? a : -1)
                if owners.indices.contains(to), owners[to] == 0 {
                    moves.append(GraphWarAIMove(from: from, to: to))
                }
            }
        }
        return moves
    }

    private static func evaluate(spec: GraphWarSpec, owners: [Int]) -> Double {
        let pieceWeight = spec.isHuntGame ? 18.0 : 42.0
        var score = Double(owners.filter { $0 == 2 }.count - owners.filter { $0 == 1 }.count) * pieceWeight
        for node in spec.nodes {
            let distance = abs(node.x - 0.5) + abs(node.y - 0.5)
            if owners[node.id] == 2 { score += (1.0 - distance) * 2.0 }
            if owners[node.id] == 1 { score -= (1.0 - distance) * 2.0 }
        }
        score += Double(stepMoves(spec: spec, owners: owners, side: 2).count - stepMoves(spec: spec, owners: owners, side: 1).count)
        score += Double(captureMoves(spec: spec, owners: owners, side: 2, forcedFrom: nil).count - captureMoves(spec: spec, owners: owners, side: 1, forcedFrom: nil).count) * 8
        if spec.puzzleID == "tant_fant" {
            for line in alignmentLines {
                let aiCount = line.filter { owners.indices.contains($0) && owners[$0] == 2 }.count
                let playerCount = line.filter { owners.indices.contains($0) && owners[$0] == 1 }.count
                if aiCount == 3 && line != [0, 1, 2] { score += 1_000 } else if aiCount == 2 && playerCount == 0 { score += 25 }
                if playerCount == 3 && line != [6, 7, 8] { score -= 1_000 } else if playerCount == 2 && aiCount == 0 { score -= 40 }
            }
        }
        return score
    }

    private static func completesAlignment(_ move: GraphWarAIMove, owners: [Int], side: Int) -> Bool {
        var next = owners
        next[move.from] = 0
        next[move.to] = side
        if let captured = move.capturedNode { next[captured] = 0 }
        return alignmentLines.contains { line in
            !line.allSatisfy { owners[$0] == side } && line.allSatisfy { next.indices.contains($0) && next[$0] == side }
        }
    }

    private static func blocksAlignment(_ move: GraphWarAIMove, owners: [Int]) -> Bool {
        alignmentLines.contains { line in
            line.contains(move.to) &&
                line.filter { owners.indices.contains($0) && owners[$0] == 1 }.count == 2 &&
                line.filter { owners.indices.contains($0) && owners[$0] == 0 }.count == 1
        }
    }
}

// MARK: - 2. 8x8 Chaturanga & Ashtapada Spec
public struct ChaturangaPiece: Sendable, Equatable {
    public enum Kind: String, Sendable { case raja = "R", mantri = "M", gaja = "G", ashva = "A", ratha = "T", padati = "P" }
    public let kind: Kind
    public let isGold: Bool
    public init(kind: Kind, isGold: Bool) { self.kind = kind; self.isGold = isGold }
    public var symbol: String {
        switch kind {
        case .raja: isGold ? "♔" : "♚"
        case .mantri: isGold ? "♕" : "♛"
        case .gaja: isGold ? "♗" : "♝"
        case .ashva: isGold ? "♘" : "♞"
        case .ratha: isGold ? "♖" : "♜"
        case .padati: isGold ? "♙" : "♟"
        }
    }
}

public struct Board8x8Spec: Sendable {
    public let puzzleID: String
    public let initialBoard: [[ChaturangaPiece?]]
    public let castleCoords: [(Int, Int)]
    public let spiralOrder: [(Int, Int)]
}

public enum ChaturangaEngine {
    public static func legalDestinations(on board: [[ChaturangaPiece?]], from: (Int, Int)) -> [(Int, Int)] {
        guard hasValidBoardShape(board), isOnBoard(from) else { return [] }
        return (0..<8).flatMap { row in
            (0..<8).compactMap { column in
                isLegalMove(on: board, from: from, to: (row, column)) ? (row, column) : nil
            }
        }
    }

    public static func hintMove(on board: [[ChaturangaPiece?]], forGold: Bool, preferredFrom: (Int, Int)? = nil) -> (from: (Int, Int), to: (Int, Int))? {
        guard hasValidBoardShape(board) else { return nil }
        if let preferredFrom, isOnBoard(preferredFrom), let piece = board[preferredFrom.0][preferredFrom.1], piece.isGold == forGold,
           let destination = legalDestinations(on: board, from: preferredFrom).first {
            return (preferredFrom, destination)
        }

        for row in 0..<8 {
            for column in 0..<8 {
                guard let piece = board[row][column], piece.isGold == forGold else { continue }
                if let destination = legalDestinations(on: board, from: (row, column)).first {
                    return ((row, column), destination)
                }
            }
        }
        return nil
    }

    public static func isLegalMove(on board: [[ChaturangaPiece?]], from: (Int, Int), to: (Int, Int)) -> Bool {
        guard hasValidBoardShape(board), isOnBoard(from), isOnBoard(to), from != to,
              let piece = board[from.0][from.1] else { return false }
        if let destination = board[to.0][to.1], destination.isGold == piece.isGold { return false }

        let rowDelta = to.0 - from.0
        let columnDelta = to.1 - from.1
        switch piece.kind {
        case .raja:
            return max(abs(rowDelta), abs(columnDelta)) == 1
        case .mantri:
            return abs(rowDelta) == 1 && abs(columnDelta) == 1
        case .gaja:
            return abs(rowDelta) == 2 && abs(columnDelta) == 2
        case .ashva:
            return abs(rowDelta) * abs(columnDelta) == 2
        case .ratha:
            return (rowDelta == 0 || columnDelta == 0) && isClearLine(on: board, from: from, to: to)
        case .padati:
            let forward = piece.isGold ? -1 : 1
            return (rowDelta == forward && columnDelta == 0 && board[to.0][to.1] == nil) ||
                (rowDelta == forward && abs(columnDelta) == 1 && board[to.0][to.1] != nil)
        }
    }

    private static func hasValidBoardShape(_ board: [[ChaturangaPiece?]]) -> Bool {
        board.count == 8 && board.allSatisfy { $0.count == 8 }
    }

    private static func isOnBoard(_ square: (Int, Int)) -> Bool {
        (0..<8).contains(square.0) && (0..<8).contains(square.1)
    }

    private static func isClearLine(on board: [[ChaturangaPiece?]], from: (Int, Int), to: (Int, Int)) -> Bool {
        let rowStep = (to.0 - from.0).signum()
        let columnStep = (to.1 - from.1).signum()
        var row = from.0 + rowStep
        var column = from.1 + columnStep
        while (row, column) != to {
            if board[row][column] != nil { return false }
            row += rowStep
            column += columnStep
        }
        return true
    }
}

public struct SpiralRaceSpec: Sendable {
    public let puzzleID: String
    public let gridSize: Int
    public let piecesPerPlayer: Int
    public let safeCoords: Set<String> // "r,c"
    public let playerPaths: [[(Int, Int)]] // 4 players, each counterclockwise spiral to center
    public init(puzzleID: String, gridSize: Int, piecesPerPlayer: Int, safeCoords: Set<String>, playerPaths: [[(Int, Int)]]) {
        self.puzzleID = puzzleID
        self.gridSize = gridSize
        self.piecesPerPlayer = piecesPerPlayer
        self.safeCoords = safeCoords
        self.playerPaths = playerPaths
    }
}

// MARK: - 3. Cross-Circle Race & Karma Spec (Pachisi, Chaupar, Dayakattai, Gyan Chauper)
public struct RaceBoardSpec: Sendable {
    public let puzzleID: String
    public let trackLength: Int
    public let pawnCount: Int
    public let safeSquares: Set<Int>
    public let ladders: [Int: Int]
    public let snakes: [Int: Int]
    public let diceLabels: [String]
}

// MARK: - 4. Pallanguzhi & Carrom Spec
public struct MancalaCarromSpec: Sendable {
    public let puzzleID: String
    public let initialPits: [Int] // 14 pits for Pallanguzhi
    public let carromDiscCount: Int // per side for Carrom
}

// MARK: - Library & Builders

public enum IndianGamesLibrary {
    private static func saltedSeed(_ seed: UInt64, level: DifficultyLevel) -> UInt64 {
        let salt: UInt64 = level == .beginner ? 0x1357_9BDF_2468_ACE0 : (level == .intermediate ? 0x2468_ACE0_1357_9BDF : 0x9E37_79B9_7F4A_7C15)
        return seed ^ salt
    }

    public static func graphWarSpec(for id: String, level: DifficultyLevel, seed: UInt64) -> GraphWarSpec {
        switch id {
        case "lau_kata_kati", "dash_guti", "egara_guti":
            // Dual-triangle apex board: top triangle + bottom triangle sharing center (id 0)
            // Center = 0 at (0.5, 0.5). Top rows = 3 rows; Bottom rows = 3 rows.
            let rowsPerSide = id == "lau_kata_kati" ? 3 : 3
            var nodes: [BoardNode] = [BoardNode(id: 0, x: 0.5, y: 0.5)]
            var edges: [(Int, Int)] = []
            var jumps: [JumpTriple] = []

            // Build top (AI = 2) and bottom (Player = 1) 3-column symmetric wings
            // 3 tiers per side -> 9 points/side (Lau Kata Kati), + 1 wing point/side (Dash-guti), + 2 (Egara-guti)
            var nextID = 1
            var topRows: [[Int]] = []
            var botRows: [[Int]] = []
            for tier in 1...rowsPerSide {
                let yTop = 0.5 - Double(tier) * 0.14
                let yBot = 0.5 + Double(tier) * 0.14
                let spread = 0.14 + Double(tier) * 0.08
                let xs = [0.5 - spread, 0.5, 0.5 + spread]
                topRows.append(xs.map { x in defer { nextID += 1 }; nodes.append(BoardNode(id: nextID, x: x, y: yTop)); return nextID })
                botRows.append(xs.map { x in defer { nextID += 1 }; nodes.append(BoardNode(id: nextID, x: x, y: yBot)); return nextID })
            }
            // Extra wing tips for Dash-guti (1/side) & Egara-guti (2/side)
            if id == "dash_guti" || id == "egara_guti" {
                let tL = nextID; nextID += 1; nodes.append(BoardNode(id: tL, x: 0.12, y: 0.22))
                let bR = nextID; nextID += 1; nodes.append(BoardNode(id: bR, x: 0.88, y: 0.78))
                edges.append((tL, topRows[1][0])); edges.append((tL, topRows[2][0]))
                edges.append((bR, botRows[1][2])); edges.append((bR, botRows[2][2]))
                if id == "egara_guti" {
                    let tR = nextID; nextID += 1; nodes.append(BoardNode(id: tR, x: 0.88, y: 0.22))
                    let bL = nextID; nextID += 1; nodes.append(BoardNode(id: bL, x: 0.12, y: 0.78))
                    edges.append((tR, topRows[1][2])); edges.append((tR, topRows[2][2]))
                    edges.append((bL, botRows[1][0])); edges.append((bL, botRows[2][0]))
                }
            }
            for c in 0..<3 {
                edges.append((0, topRows[0][c]))
                edges.append((0, botRows[0][c]))
                jumps.append(JumpTriple(topRows[0][c], 0, botRows[0][2 - c]))
                jumps.append(JumpTriple(botRows[0][2 - c], 0, topRows[0][c]))
            }
            for r in 0..<rowsPerSide {
                edges.append((topRows[r][0], topRows[r][1])); edges.append((topRows[r][1], topRows[r][2]))
                edges.append((botRows[r][0], botRows[r][1])); edges.append((botRows[r][1], botRows[r][2]))
                jumps.append(JumpTriple(topRows[r][0], topRows[r][1], topRows[r][2]))
                jumps.append(JumpTriple(topRows[r][2], topRows[r][1], topRows[r][0]))
                jumps.append(JumpTriple(botRows[r][0], botRows[r][1], botRows[r][2]))
                jumps.append(JumpTriple(botRows[r][2], botRows[r][1], botRows[r][0]))
                if r + 1 < rowsPerSide {
                    for c in 0..<3 {
                        edges.append((topRows[r][c], topRows[r + 1][c]))
                        edges.append((botRows[r][c], botRows[r + 1][c]))
                    }
                }
            }
            for c in 0..<3 {
                jumps.append(JumpTriple(topRows[2][c], topRows[1][c], topRows[0][c]))
                jumps.append(JumpTriple(topRows[0][c], topRows[1][c], topRows[2][c]))
                jumps.append(JumpTriple(botRows[2][c], botRows[1][c], botRows[0][c]))
                jumps.append(JumpTriple(botRows[0][c], botRows[1][c], botRows[2][c]))
                jumps.append(JumpTriple(topRows[1][c], topRows[0][c], 0))
                jumps.append(JumpTriple(0, topRows[0][c], topRows[1][c]))
                jumps.append(JumpTriple(botRows[1][c], botRows[0][c], 0))
                jumps.append(JumpTriple(0, botRows[0][c], botRows[1][c]))
            }
            var owners = Array(repeating: 0, count: nodes.count)
            for idx in 1..<nodes.count {
                owners[idx] = nodes[idx].y < 0.5 ? 2 : 1
            }
            return GraphWarSpec(puzzleID: id, nodes: nodes, edges: edges, jumps: jumps, initialOwners: owners, initialDropReserve: 0, isHuntGame: false, captureTargetToWin: 0, isConcentricCircle: false, ringCount: 0)

        case "pretwa", "gol_skuish":
            let rings = id == "pretwa" ? 3 : 4
            let spokes = 6
            var nodes = [BoardNode(id: 0, x: 0.5, y: 0.5)]
            var edges: [(Int, Int)] = []
            var jumps: [JumpTriple] = []
            var ringNodes: [[Int]] = []
            var nextID = 1
            for r in 1...rings {
                let rad = 0.11 * Double(r)
                var row: [Int] = []
                for s in 0..<spokes {
                    let ang = (2.0 * Double.pi * Double(s) / Double(spokes)) - Double.pi / 2.0
                    nodes.append(BoardNode(id: nextID, x: 0.5 + rad * cos(ang), y: 0.5 + rad * sin(ang)))
                    row.append(nextID)
                    nextID += 1
                }
                ringNodes.append(row)
            }
            // Ring arcs & radial spokes
            for r in 0..<rings {
                for s in 0..<spokes {
                    let cur = ringNodes[r][s]
                    let nxt = ringNodes[r][(s + 1) % spokes]
                    let nxt2 = ringNodes[r][(s + 2) % spokes]
                    edges.append((cur, nxt))
                    jumps.append(JumpTriple(cur, nxt, nxt2))
                    jumps.append(JumpTriple(nxt2, nxt, cur))
                    if r == 0 {
                        edges.append((0, cur))
                        jumps.append(JumpTriple(cur, 0, ringNodes[0][(s + 3) % spokes]))
                    } else {
                        edges.append((ringNodes[r - 1][s], cur))
                    }
                }
            }
            for s in 0..<spokes {
                for r in 0..<(rings - 1) {
                    if r == 0 {
                        jumps.append(JumpTriple(0, ringNodes[0][s], ringNodes[1][s]))
                        jumps.append(JumpTriple(ringNodes[1][s], ringNodes[0][s], 0))
                    }
                    if r + 2 < rings {
                        jumps.append(JumpTriple(ringNodes[r][s], ringNodes[r + 1][s], ringNodes[r + 2][s]))
                        jumps.append(JumpTriple(ringNodes[r + 2][s], ringNodes[r + 1][s], ringNodes[r][s]))
                    }
                }
            }
            var owners = Array(repeating: 0, count: nodes.count)
            for idx in 1..<nodes.count {
                owners[idx] = nodes[idx].y <= 0.5 ? 2 : 1
            }
            return GraphWarSpec(puzzleID: id, nodes: nodes, edges: edges, jumps: jumps, initialOwners: owners, initialDropReserve: 0, isHuntGame: false, captureTargetToWin: 0, isConcentricCircle: true, ringCount: rings)

        case "terhuchu", "bagh_bandhi":
            // 5x5 Alquerque grid (25 intersections, center 12 empty for Terhuchu)
            var nodes: [BoardNode] = []
            var edges: [(Int, Int)] = []
            var jumps: [JumpTriple] = []
            for r in 0..<5 {
                for c in 0..<5 {
                    nodes.append(BoardNode(id: r * 5 + c, x: 0.14 + Double(c) * 0.18, y: 0.14 + Double(r) * 0.18))
                }
            }
            for r in 0..<5 {
                for c in 0..<5 {
                    let cur = r * 5 + c
                    let dirs = (r + c) % 2 == 0
                        ? [(0, 1), (1, 0), (1, 1), (1, -1)]
                        : [(0, 1), (1, 0)]
                    for (dr, dc) in dirs {
                        let nr = r + dr, nc = c + dc
                        if (0..<5).contains(nr), (0..<5).contains(nc) {
                            edges.append((cur, nr * 5 + nc))
                        }
                        let jr = r + 2 * dr, jc = c + 2 * dc
                        if (0..<5).contains(jr), (0..<5).contains(jc) {
                            let over = (r + dr) * 5 + (c + dc)
                            let to = jr * 5 + jc
                            jumps.append(JumpTriple(cur, over, to))
                            jumps.append(JumpTriple(to, over, cur))
                        }
                    }
                }
            }
            var owners = Array(repeating: 0, count: 25)
            if id == "bagh_bandhi" {
                owners[6] = 2; owners[18] = 2
                owners[0] = 1; owners[4] = 1; owners[20] = 1; owners[24] = 1
                return GraphWarSpec(puzzleID: id, nodes: nodes, edges: edges, jumps: jumps, initialOwners: owners, initialDropReserve: 16, isHuntGame: true, captureTargetToWin: 10, isConcentricCircle: false, ringCount: 0)
            }
            for i in 0..<25 where i != 12 { owners[i] = i < 12 ? 2 : 1 }
            return GraphWarSpec(puzzleID: id, nodes: nodes, edges: edges, jumps: jumps, initialOwners: owners, initialDropReserve: 0, isHuntGame: false, captureTargetToWin: 0, isConcentricCircle: false, ringCount: 0)

        case "aadu_puli_aattam":
            // 23-point triangular apex board: 0 = apex, 3 rows of 6 + bottom row of 4
            var nodes = [BoardNode(id: 0, x: 0.5, y: 0.12)]
            var edges: [(Int, Int)] = []
            var jumps: [JumpTriple] = []
            let rowYs = [0.34, 0.56, 0.78]
            let rowXs = [0.12, 0.27, 0.42, 0.58, 0.73, 0.88]
            var rows: [[Int]] = []
            var nid = 1
            for y in rowYs {
                var rIds: [Int] = []
                for x in rowXs {
                    nodes.append(BoardNode(id: nid, x: x, y: y))
                    rIds.append(nid); nid += 1
                }
                rows.append(rIds)
            }
            let botXs = [0.22, 0.40, 0.60, 0.78]
            var botRow: [Int] = []
            for x in botXs { nodes.append(BoardNode(id: nid, x: x, y: 0.92)); botRow.append(nid); nid += 1 }
            for c in 1...4 { edges.append((0, rows[0][c])) }
            for r in 0..<3 {
                for c in 0..<5 { edges.append((rows[r][c], rows[r][c + 1])) }
                for c in 0..<4 {
                    jumps.append(JumpTriple(rows[r][c], rows[r][c + 1], rows[r][c + 2]))
                    jumps.append(JumpTriple(rows[r][c + 2], rows[r][c + 1], rows[r][c]))
                }
                if r < 2 {
                    for c in 0..<6 { edges.append((rows[r][c], rows[r + 1][c])) }
                }
            }
            for c in 0..<3 { edges.append((botRow[c], botRow[c + 1])) }
            for c in 0..<2 {
                jumps.append(JumpTriple(botRow[c], botRow[c + 1], botRow[c + 2]))
                jumps.append(JumpTriple(botRow[c + 2], botRow[c + 1], botRow[c]))
            }
            for c in 0..<4 {
                edges.append((rows[2][c + 1], botRow[c]))
                jumps.append(JumpTriple(rows[1][c + 1], rows[2][c + 1], botRow[c]))
                jumps.append(JumpTriple(botRow[c], rows[2][c + 1], rows[1][c + 1]))
            }
            for c in 1...4 {
                jumps.append(JumpTriple(0, rows[0][c], rows[1][c]))
                jumps.append(JumpTriple(rows[1][c], rows[0][c], 0))
                jumps.append(JumpTriple(rows[0][c], rows[1][c], rows[2][c]))
                jumps.append(JumpTriple(rows[2][c], rows[1][c], rows[0][c]))
            }
            var owners = Array(repeating: 0, count: nodes.count)
            owners[0] = 2; owners[rows[0][2]] = 2; owners[rows[0][3]] = 2
            return GraphWarSpec(puzzleID: id, nodes: nodes, edges: edges, jumps: jumps, initialOwners: owners, initialDropReserve: 15, isHuntGame: true, captureTargetToWin: 5, isConcentricCircle: false, ringCount: 0)

        case "kaooa":
            // 10-point pentagram star: 5 outer tips (0..4), 5 inner pentagon (5..9)
            var nodes: [BoardNode] = []
            for i in 0..<5 {
                let ang = (2.0 * Double.pi * Double(i) / 5.0) - Double.pi / 2.0
                nodes.append(BoardNode(id: i, x: 0.5 + 0.42 * cos(ang), y: 0.5 + 0.42 * sin(ang)))
            }
            for i in 0..<5 {
                let ang = (2.0 * Double.pi * Double(i) / 5.0) - Double.pi / 2.0 + Double.pi / 5.0
                nodes.append(BoardNode(id: 5 + i, x: 0.5 + 0.19 * cos(ang), y: 0.5 + 0.19 * sin(ang)))
            }
            // Star chords: outer tip i connects to inner 5+i and inner 5+(i+4)%5; inner ring connects along chords
            var edges: [(Int, Int)] = []
            var jumps: [JumpTriple] = []
            for i in 0..<5 {
                let a = i, b = 5 + i, c = 5 + (i + 1) % 5, d = (i + 2) % 5
                edges.append((a, b)); edges.append((b, c))
                jumps.append(JumpTriple(a, b, c))
                jumps.append(JumpTriple(c, b, a))
                let bPrev = 5 + (i + 4) % 5
                edges.append((a, bPrev))
                jumps.append(JumpTriple(a, bPrev, 5 + (i + 3) % 5))
                jumps.append(JumpTriple(5 + (i + 3) % 5, bPrev, a))
                _ = d
            }
            var owners = Array(repeating: 0, count: 10)
            owners[0] = 2 // 1 Vulture at top tip
            return GraphWarSpec(puzzleID: id, nodes: nodes, edges: edges, jumps: jumps, initialOwners: owners, initialDropReserve: 7, isHuntGame: true, captureTargetToWin: 4, isConcentricCircle: false, ringCount: 0)

        default: // tant_fant
            var nodes: [BoardNode] = []
            for r in 0..<3 {
                for c in 0..<3 {
                    nodes.append(BoardNode(id: r * 3 + c, x: 0.18 + Double(c) * 0.32, y: 0.18 + Double(r) * 0.32))
                }
            }
            let edges = [(0, 1), (1, 2), (3, 4), (4, 5), (6, 7), (7, 8), (0, 3), (3, 6), (1, 4), (4, 7), (2, 5), (5, 8), (0, 4), (4, 8), (2, 4), (4, 6)]
            let owners = [2, 2, 2, 0, 0, 0, 1, 1, 1]
            return GraphWarSpec(puzzleID: id, nodes: nodes, edges: edges, jumps: [], initialOwners: owners, initialDropReserve: 0, isHuntGame: false, captureTargetToWin: 0, isConcentricCircle: false, ringCount: 0)
        }
    }

    public static func board8x8Spec(for id: String, level: DifficultyLevel, seed: UInt64) -> Board8x8Spec {
        let castles = [(0, 0), (0, 7), (3, 3), (3, 4), (4, 3), (4, 4), (7, 0), (7, 7)]
        var board: [[ChaturangaPiece?]] = Array(repeating: Array(repeating: nil, count: 8), count: 8)
        if id == "chaturanga" {
            let back: [ChaturangaPiece.Kind] = [.ratha, .ashva, .gaja, .mantri, .raja, .gaja, .ashva, .ratha]
            for c in 0..<8 {
                board[0][c] = ChaturangaPiece(kind: back[c], isGold: false)
                board[1][c] = ChaturangaPiece(kind: .padati, isGold: false)
                board[6][c] = ChaturangaPiece(kind: .padati, isGold: true)
                board[7][c] = ChaturangaPiece(kind: back[c], isGold: true)
            }
        }
        return Board8x8Spec(puzzleID: id, initialBoard: board, castleCoords: castles, spiralOrder: [])
    }

    public static func spiralRaceSpec(for id: String, level: DifficultyLevel, seed: UInt64) -> SpiralRaceSpec {
        let n = id == "dasapada" ? 10 : (id == "chomal_ishto" ? 5 : (id == "dayakattai" ? 7 : 8))
        let mid = n / 2
        let midLow = (n - 1) / 2

        var safe = Set<String>()
        // Corners
        for (r, c) in [(0, 0), (0, n - 1), (n - 1, 0), (n - 1, n - 1)] { safe.insert("\(r),\(c)") }
        // Side centers & central sanctuary
        for r in [midLow, mid] {
            safe.insert("\(r),0"); safe.insert("\(r),\(n - 1)")
            for c in [midLow, mid] { safe.insert("\(r),\(c)") }
        }
        for c in [midLow, mid] {
            safe.insert("0,\(c)"); safe.insert("\(n - 1),\(c)")
        }

        // Build counterclockwise spiral paths per player starting from each side center
        // Ring-by-ring counterclockwise perimeter: bottom->right->top->left
        func ringCCW(layer: Int) -> [(Int, Int)] {
            let minI = layer, maxI = n - 1 - layer
            if minI > maxI { return [] }
            if minI == maxI { return [(minI, minI)] }
            var pts: [(Int, Int)] = []
            for c in minI..<maxI { pts.append((maxI, c)) }       // bottom L->R
            for r in stride(from: maxI, to: minI, by: -1) { pts.append((r, maxI)) } // right B->T
            for c in stride(from: maxI, to: minI, by: -1) { pts.append((minI, c)) } // top R->L
            for r in minI..<maxI { pts.append((r, minI)) }       // left T->B
            return pts
        }

        let outer = ringCCW(layer: 0)
        let entryCoords: [(Int, Int)] = [
            (n - 1, mid),     // P1 Bottom
            (0, midLow),      // P2 Top
            (midLow, n - 1),  // P3 Right
            (mid, 0)          // P4 Left
        ]

        let innerLayers = (1..<(n + 1) / 2).flatMap { ringCCW(layer: $0) }
        var paths: [[(Int, Int)]] = []
        for entry in entryCoords {
            let startIdx = outer.firstIndex(where: { $0 == entry }) ?? 0
            let rotatedOuter = Array(outer[startIdx...] + outer[..<startIdx])
            paths.append(rotatedOuter + innerLayers)
        }
        return SpiralRaceSpec(puzzleID: id, gridSize: n, piecesPerPlayer: id == "dayakattai" ? 4 : 2, safeCoords: safe, playerPaths: paths)
    }

    public static func raceSpec(for id: String, level: DifficultyLevel, seed: UInt64) -> RaceBoardSpec {
        switch id {
        case "gyan_chauper":
            return RaceBoardSpec(
                puzzleID: id, trackLength: 100, pawnCount: 1,
                safeSquares: [1, 100],
                ladders: [4: 25, 13: 46, 28: 84, 42: 63, 50: 69, 74: 92],
                snakes: [27: 5, 40: 3, 54: 31, 66: 45, 87: 24, 97: 78],
                diceLabels: ["1", "2", "3", "4", "6"]
            )
        case "chaupar":
            return RaceBoardSpec(puzzleID: id, trackLength: 36, pawnCount: 2, safeSquares: [1, 9, 17, 25, 36], ladders: [:], snakes: [:], diceLabels: ["1", "2", "5", "6"])
        case "dayakattai":
            return RaceBoardSpec(puzzleID: id, trackLength: 36, pawnCount: 2, safeSquares: [1, 8, 16, 24, 36], ladders: [:], snakes: [:], diceLabels: ["1 (Dayam)", "2", "3", "4", "5", "6", "12"])
        default: // pachisi
            return RaceBoardSpec(puzzleID: id, trackLength: 68, pawnCount: 4, safeSquares: [1, 9, 14, 22, 27, 35, 40, 48, 53, 61, 68], ladders: [:], snakes: [:], diceLabels: ["2", "3", "4", "5", "6", "10", "25"])
        }
    }

    public static func mancalaCarromSpec(for id: String, level: DifficultyLevel, seed: UInt64) -> MancalaCarromSpec {
        let seeds = level == .beginner ? 4 : 6
        return MancalaCarromSpec(puzzleID: id, initialPits: Array(repeating: seeds, count: 14), carromDiscCount: level == .beginner ? 5 : 9)
    }
}
