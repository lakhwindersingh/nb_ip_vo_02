import Foundation

public struct CharkoniCell: Sendable, Hashable {
    public let row: Int
    public let column: Int

    public init(row: Int, column: Int) {
        self.row = row
        self.column = column
    }
}

public enum CharkoniBoardGeometry {
    public static let dimension = 19
    public static let armWidth = 3
    public static let armLength = 8
    public static let centerStart = 8

    public static let cells: [CharkoniCell] = {
        var result = Set<CharkoniCell>()
        for offset in 0..<armLength {
            for lane in 0..<armWidth {
                result.insert(CharkoniCell(row: offset, column: centerStart + lane))
                result.insert(CharkoniCell(row: centerStart + armWidth + offset, column: centerStart + lane))
                result.insert(CharkoniCell(row: centerStart + lane, column: offset))
                result.insert(CharkoniCell(row: centerStart + lane, column: centerStart + armWidth + offset))
            }
        }
        for row in centerStart..<(centerStart + armWidth) {
            for column in centerStart..<(centerStart + armWidth) {
                result.insert(CharkoniCell(row: row, column: column))
            }
        }
        return result.sorted { ($0.row, $0.column) < ($1.row, $1.column) }
    }()

    private static let northTrack: [CharkoniCell] = {
        var result = (0..<armLength).reversed().map { CharkoniCell(row: $0, column: centerStart + 1) }
        result.append(CharkoniCell(row: 0, column: centerStart + 2))
        result.append(CharkoniCell(row: 0, column: centerStart))
        result.append(contentsOf: (1..<armLength).map { CharkoniCell(row: $0, column: centerStart) })
        return result
    }()

    private static let armTracks: [[CharkoniCell]] = (0..<4).map { rotation in
        northTrack.map { cell in
            var row = cell.row - 9
            var column = cell.column - 9
            for _ in 0..<rotation {
                (row, column) = (column, -row)
            }
            return CharkoniCell(row: row + 9, column: column + 9)
        }
    }

    public static func trackCell(position: Int, seat: Int = 0) -> CharkoniCell? {
        guard (1...68).contains(position), (0..<4).contains(seat) else { return nil }
        let relative = position - 1
        let arm = (seat + relative / 17) % 4
        let slot = relative % 17
        return armTracks[arm][slot]
    }
}

public struct ChauparTeamState: Sendable, Equatable {
    public static let playerCount = 4
    public static let piecesPerPlayer = 4
    public static let trackLength = 68
    public static let dieFaces = [1, 2, 5, 6]

    public var positions: [[Int]]
    public var currentSeat: Int
    public var remainingDice: [Int]
    public var hasRolled: Bool
    public var capturedBySeat: [Bool]
    public var winnerTeam: Int?

    public init() {
        positions = Array(repeating: [6, 7, 23, 24], count: Self.playerCount)
        currentSeat = 0
        remainingDice = []
        hasRolled = false
        capturedBySeat = Array(repeating: false, count: Self.playerCount)
        winnerTeam = nil
    }

    public var isTerminal: Bool { winnerTeam != nil }
    public var teamForCurrentSeat: Int { currentSeat % 2 }

    public var availableSteps: [Int] {
        guard hasRolled, !isTerminal else { return [] }
        var sums = Set<Int>()
        for mask in 1..<(1 << remainingDice.count) {
            var sum = 0
            for index in remainingDice.indices where mask & (1 << index) != 0 {
                sum += remainingDice[index]
            }
            sums.insert(sum)
        }
        return sums.sorted()
    }

    public mutating func roll(_ dice: [Int]) -> Bool {
        guard !isTerminal, !hasRolled, dice.count == 3, dice.allSatisfy(Self.dieFaces.contains) else { return false }
        remainingDice = dice
        hasRolled = true
        return true
    }

    public func legalSteps(for pieceIndex: Int) -> [Int] {
        guard positions.indices.contains(currentSeat), positions[currentSeat].indices.contains(pieceIndex) else { return [] }
        let current = positions[currentSeat][pieceIndex]
        return availableSteps.filter { steps in
            let destination = current == 0 ? steps : current + steps
            guard destination <= Self.trackLength else { return false }
            if destination == Self.trackLength {
                guard capturedBySeat[currentSeat] else { return false }
                if currentSeat == 2 && !positions[0].allSatisfy({ $0 == Self.trackLength }) { return false }
                if currentSeat == 3 && !positions[1].allSatisfy({ $0 == Self.trackLength }) { return false }
            }
            guard destination < Self.trackLength else { return true }
            let movingStackCount = current == 0 ? 1 : positions[currentSeat].filter { $0 == current }.count
            let ownStack = movingStackCount + positions[currentSeat].filter { $0 == destination }.count
            for seat in positions.indices where seat % 2 != currentSeat % 2 {
                for otherPosition in positions[seat].indices where positions[seat][otherPosition] > 0 && positions[seat][otherPosition] < Self.trackLength {
                    guard let targetCell = CharkoniBoardGeometry.trackCell(position: destination, seat: currentSeat),
                          let otherCell = CharkoniBoardGeometry.trackCell(position: positions[seat][otherPosition], seat: seat),
                          targetCell == otherCell else { continue }
                    let opposingStack = positions[seat].filter { $0 == positions[seat][otherPosition] }.count
                    if ownStack < opposingStack { return false }
                }
            }
            return true
        }
    }

    public mutating func move(pieceIndex: Int, using steps: Int) -> Bool {
        guard !isTerminal, legalSteps(for: pieceIndex).contains(steps),
              let diceIndices = diceSubset(for: steps), positions.indices.contains(currentSeat) else { return false }
        let start = positions[currentSeat][pieceIndex]
        let destination = (start == 0 ? 0 : start) + steps
        let movingIndices = start == 0
            ? [pieceIndex]
            : positions[currentSeat].indices.filter { positions[currentSeat][$0] == start }
        for index in movingIndices { positions[currentSeat][index] = destination }
        remainingDice = remainingDice.enumerated().compactMap { index, value in
            diceIndices.contains(index) ? nil : value
        }

        if destination < Self.trackLength {
            let ownStackCount = positions[currentSeat].filter { $0 == destination }.count
            for seat in positions.indices where seat % 2 != currentSeat % 2 {
                let matchingIndices = positions[seat].indices.filter { index in
                    guard positions[seat][index] > 0, positions[seat][index] < Self.trackLength,
                          let targetCell = CharkoniBoardGeometry.trackCell(position: destination, seat: currentSeat),
                          let otherCell = CharkoniBoardGeometry.trackCell(position: positions[seat][index], seat: seat) else { return false }
                    return targetCell == otherCell
                }
                guard !matchingIndices.isEmpty else { continue }
                let opposingStackCount = matchingIndices.count
                guard ownStackCount >= opposingStackCount else { continue }
                for index in matchingIndices { positions[seat][index] = 0 }
                capturedBySeat[currentSeat] = true
            }
        }

        if positions[currentSeat].allSatisfy({ $0 == Self.trackLength }) {
            let team = currentSeat % 2
            let partner = currentSeat == 0 ? 2 : (currentSeat == 2 ? 0 : (currentSeat == 1 ? 3 : 1))
            if positions[partner].allSatisfy({ $0 == Self.trackLength }) { winnerTeam = team }
        }
        return true
    }

    public func hasLegalMove() -> Bool {
        positions[currentSeat].indices.contains { !legalSteps(for: $0).isEmpty }
    }

    public mutating func endTurn() {
        guard !isTerminal else { return }
        currentSeat = (currentSeat + 1) % Self.playerCount
        remainingDice = []
        hasRolled = false
    }

    private func diceSubset(for steps: Int) -> Set<Int>? {
        guard !remainingDice.isEmpty else { return nil }
        let masks = (1..<(1 << remainingDice.count)).sorted { lhs, rhs in
            if lhs.nonzeroBitCount != rhs.nonzeroBitCount {
                return lhs.nonzeroBitCount < rhs.nonzeroBitCount
            }
            return lhs < rhs
        }
        for mask in masks {
            let sum = remainingDice.indices.reduce(0) { partial, index in
                partial + (mask & (1 << index) == 0 ? 0 : remainingDice[index])
            }
            if sum == steps {
                return Set(remainingDice.indices.filter { mask & (1 << $0) != 0 })
            }
        }
        return nil
    }
}

public enum ChauparTeamAI {
    public static func chooseMove(for state: ChauparTeamState, skillTier: Int = 0) -> (pieceIndex: Int, steps: Int)? {
        guard state.positions.indices.contains(state.currentSeat) else { return nil }
        let tier = max(0, skillTier)
        var candidates: [(pieceIndex: Int, steps: Int)] = []
        for pieceIndex in state.positions[state.currentSeat].indices {
            candidates.append(contentsOf: state.legalSteps(for: pieceIndex).map { (pieceIndex, $0) })
        }
        guard !candidates.isEmpty else { return nil }
        guard tier > 0 else { return candidates[0] }

        var best: (pieceIndex: Int, steps: Int, score: Int)?
        for candidate in candidates {
            let pieceIndex = candidate.pieceIndex
            let steps = candidate.steps
            let current = state.positions[state.currentSeat][pieceIndex]
            let destination = current == 0 ? steps : current + steps
            var next = state
            guard next.move(pieceIndex: pieceIndex, using: steps) else { continue }
            let team = state.currentSeat % 2
            var score = destination * 4
            if current == 0 { score += 12 }
            if destination == ChauparTeamState.trackLength { score += 2_000 }
            if next.winnerTeam == team { score += 20_000 }

            if tier >= 2 {
                let opposingSeats = state.positions.indices.filter { $0 % 2 != team }
                let activeBefore = opposingSeats.reduce(0) { total, seat in
                    total + state.positions[seat].filter { $0 > 0 && $0 < ChauparTeamState.trackLength }.count
                }
                let activeAfter = opposingSeats.reduce(0) { total, seat in
                    total + next.positions[seat].filter { $0 > 0 && $0 < ChauparTeamState.trackLength }.count
                }
                score += (activeBefore - activeAfter) * 1_200
            }

            if tier >= 3, destination < ChauparTeamState.trackLength,
               let destinationCell = CharkoniBoardGeometry.trackCell(position: destination, seat: state.currentSeat) {
                let partner = (state.currentSeat + 2) % ChauparTeamState.playerCount
                let partnerSupport = next.positions[partner].filter { position in
                    position > 0 && position < ChauparTeamState.trackLength &&
                        CharkoniBoardGeometry.trackCell(position: position, seat: partner) == destinationCell
                }.count
                score += partnerSupport * 100
            }

            if tier >= 5 {
                let teamProgress = next.positions.indices.filter { $0 % 2 == team }.reduce(0) { total, seat in
                    total + next.positions[seat].reduce(0) { $0 + max(0, $1) }
                }
                let opposingProgress = next.positions.indices.filter { $0 % 2 != team }.reduce(0) { total, seat in
                    total + next.positions[seat].reduce(0) { $0 + max(0, $1) }
                }
                score += (teamProgress - opposingProgress) / 4
            }

            if best == nil || score > best!.score { best = (pieceIndex, steps, score) }
        }
        guard let best else { return nil }
        return (best.pieceIndex, best.steps)
    }
}

public struct SiruKattamState: Sendable, Equatable {
    public var owners: [Int]
    public var reserves: [Int]
    public var currentPlayer: Int
    public var winner: Int?
    public var isDraw: Bool
    public var positionHistory: [String]
    public var plies: Int

    public init() {
        owners = Array(repeating: 0, count: 9)
        reserves = [3, 3]
        currentPlayer = 0
        winner = nil
        isDraw = false
        positionHistory = [Self.positionKey(owners, currentPlayer: 0)]
        plies = 0
    }

    public var isTerminal: Bool { winner != nil || isDraw }

    public static let winningLines = [
        [0, 1, 2], [3, 4, 5], [6, 7, 8],
        [0, 3, 6], [1, 4, 7], [2, 5, 8],
        [0, 4, 8], [2, 4, 6]
    ]

    public static let edges = [
        (0, 1), (1, 2), (3, 4), (4, 5), (6, 7), (7, 8),
        (0, 3), (3, 6), (1, 4), (4, 7), (2, 5), (5, 8),
        (0, 4), (4, 8), (2, 4), (4, 6)
    ]

    public mutating func play(from: Int?, to: Int) -> Bool {
        guard !isTerminal, owners.indices.contains(to), reserves.indices.contains(currentPlayer) else { return false }
        if reserves[currentPlayer] > 0 {
            guard from == nil, owners[to] == 0 else { return false }
            owners[to] = currentPlayer + 1
            reserves[currentPlayer] -= 1
        } else {
            guard let from, owners.indices.contains(from), owners[from] == currentPlayer + 1,
                  owners[to] == 0, Self.edges.contains(where: { ($0.0 == from && $0.1 == to) || ($0.1 == from && $0.0 == to) }) else { return false }
            owners[from] = 0
            owners[to] = currentPlayer + 1
        }

        plies += 1
        if Self.winningLines.contains(where: { $0.allSatisfy { owners[$0] == currentPlayer + 1 } }) {
            winner = currentPlayer
            return true
        }

        currentPlayer = 1 - currentPlayer
        let key = Self.positionKey(owners, currentPlayer: currentPlayer)
        positionHistory.append(key)
        if positionHistory.filter({ $0 == key }).count >= 3 || plies >= 100 {
            isDraw = true
        }
        return true
    }

    public func legalMoves() -> [(from: Int?, to: Int)] {
        guard !isTerminal else { return [] }
        if reserves[currentPlayer] > 0 {
            return owners.indices.compactMap { owners[$0] == 0 ? (nil, $0) : nil }
        }
        return Self.edges.flatMap { edge -> [(Int?, Int)] in
            [(edge.0, edge.1), (edge.1, edge.0)].filter { from, to in
                owners[from ?? 0] == currentPlayer + 1 && owners[to] == 0
            }
        }
    }

    public static func positionKey(_ owners: [Int], currentPlayer: Int) -> String {
        owners.map(String.init).joined() + ":\(currentPlayer)"
    }
}

public enum SiruKattamAI {
    public static func chooseMove(for state: SiruKattamState, skillTier: Int = 0) -> (from: Int?, to: Int)? {
        let moves = state.legalMoves()
        guard !moves.isEmpty else { return nil }
        let player = state.currentPlayer

        guard skillTier > 0 else { return moves[0] }
        for move in moves {
            var next = state
            if next.play(from: move.from, to: move.to), next.winner == player { return move }
        }

        if skillTier == 1 {
            let safeMoves = moves.filter { move in
                var next = state
                guard next.play(from: move.from, to: move.to) else { return false }
                return next.winner == player || !hasImmediateWin(for: next, player: next.currentPlayer)
            }
            let candidates = safeMoves.isEmpty ? moves : safeMoves
            return candidates.max { staticScore(after: $0, in: state, for: player) < staticScore(after: $1, in: state, for: player) }
        }

        let searchDepth = min(7, 2 * min(skillTier - 1, 3) + 1)
        var bestMove: (from: Int?, to: Int)?
        var bestScore = Int.min
        var alpha = Int.min
        for move in moves {
            var next = state
            guard next.play(from: move.from, to: move.to) else { continue }
            let score = search(next, rootPlayer: player, depth: searchDepth - 1, alpha: alpha, beta: Int.max)
            if bestMove == nil || score > bestScore {
                bestMove = move
                bestScore = score
            }
            alpha = max(alpha, bestScore)
        }
        return bestMove
    }

    private static func hasImmediateWin(for state: SiruKattamState, player: Int) -> Bool {
        guard !state.isTerminal, state.currentPlayer == player else { return false }
        return state.legalMoves().contains { move in
            var next = state
            return next.play(from: move.from, to: move.to) && next.winner == player
        }
    }

    private static func staticScore(after move: (from: Int?, to: Int), in state: SiruKattamState, for player: Int) -> Int {
        var next = state
        guard next.play(from: move.from, to: move.to) else { return Int.min }
        if next.winner == player { return 10_000 }
        if next.winner != nil { return -10_000 }
        return evaluate(next, for: player)
    }

    private static func search(_ state: SiruKattamState, rootPlayer: Int, depth: Int, alpha initialAlpha: Int, beta initialBeta: Int) -> Int {
        if let winner = state.winner { return winner == rootPlayer ? 10_000 + depth : -10_000 - depth }
        if state.isDraw { return 0 }
        let moves = state.legalMoves()
        if moves.isEmpty {
            return state.reserves[state.currentPlayer] == 0
                ? (state.currentPlayer == rootPlayer ? -10_000 - depth : 10_000 + depth)
                : 0
        }
        guard depth > 0 else { return evaluate(state, for: rootPlayer) }

        var alpha = initialAlpha
        var beta = initialBeta
        if state.currentPlayer == rootPlayer {
            var best = Int.min
            for move in moves {
                var next = state
                guard next.play(from: move.from, to: move.to) else { continue }
                best = max(best, search(next, rootPlayer: rootPlayer, depth: depth - 1, alpha: alpha, beta: beta))
                alpha = max(alpha, best)
                if alpha >= beta { break }
            }
            return best
        }

        var best = Int.max
        for move in moves {
            var next = state
            guard next.play(from: move.from, to: move.to) else { continue }
            best = min(best, search(next, rootPlayer: rootPlayer, depth: depth - 1, alpha: alpha, beta: beta))
            beta = min(beta, best)
            if alpha >= beta { break }
        }
        return best
    }

    private static func evaluate(_ state: SiruKattamState, for player: Int) -> Int {
        let opponent = 1 - player
        var score = 0
        for line in SiruKattamState.winningLines {
            let own = line.filter { state.owners[$0] == player + 1 }.count
            let other = line.filter { state.owners[$0] == opponent + 1 }.count
            if other == 0 { score += [0, 2, 14, 0][own] }
            if own == 0 { score -= [0, 2, 14, 0][other] }
        }
        if state.owners[4] == player + 1 { score += 3 }
        if state.owners[4] == opponent + 1 { score -= 3 }
        return score
    }
}

public struct PanchKoneMove: Sendable, Hashable {
    public let from: Int
    public let over: Int
    public let to: Int

    public init(from: Int, over: Int, to: Int) {
        self.from = from
        self.over = over
        self.to = to
    }
}

public enum PanchKoneSolitaireEngine {
    public static let nodeCoordinates: [(Double, Double)] = (0..<10).map { index in
        let isOuter = index < 5
        let point = isOuter ? index : index - 5
        let angle = (2 * Double.pi * Double(point) / 5) - Double.pi / 2 + (isOuter ? 0 : Double.pi / 5)
        let radius = isOuter ? 0.42 : 0.19
        return (0.5 + radius * cos(angle), 0.5 + radius * sin(angle))
    }

    public static let edges: [(Int, Int)] = {
        var result: [(Int, Int)] = []
        for index in 0..<5 {
            result.append((index, 5 + index))
            result.append((index, 5 + (index + 4) % 5))
            result.append((5 + index, 5 + (index + 1) % 5))
        }
        return result
    }()

    public static let jumps: [PanchKoneMove] = {
        var result = Set<PanchKoneMove>()
        for index in 0..<5 {
            let outer = index
            let inner = 5 + index
            let nextInner = 5 + (index + 1) % 5
            let previousInner = 5 + (index + 4) % 5
            result.insert(PanchKoneMove(from: outer, over: inner, to: nextInner))
            result.insert(PanchKoneMove(from: nextInner, over: inner, to: outer))
            result.insert(PanchKoneMove(from: outer, over: previousInner, to: inner))
            result.insert(PanchKoneMove(from: inner, over: previousInner, to: outer))
        }
        return result.sorted { ($0.from, $0.over, $0.to) < ($1.from, $1.over, $1.to) }
    }()

    public static let startingEmptyNode: Int = {
        (0..<10).first(where: { isSolvable(initialMask(emptyNode: $0)) }) ?? 0
    }()

    public static func initialMask(emptyNode: Int = startingEmptyNode) -> Int {
        guard (0..<10).contains(emptyNode) else { return 0 }
        return ((1 << 10) - 1) ^ (1 << emptyNode)
    }

    public static func legalMoves(mask: Int) -> [PanchKoneMove] {
        jumps.filter { mask & (1 << $0.from) != 0 && mask & (1 << $0.over) != 0 && mask & (1 << $0.to) == 0 }
    }

    public static func applying(_ move: PanchKoneMove, to mask: Int) -> Int? {
        guard legalMoves(mask: mask).contains(move) else { return nil }
        return mask ^ (1 << move.from) ^ (1 << move.over) ^ (1 << move.to)
    }

    public static func isSolvable(_ initialMask: Int) -> Bool {
        var memo: Set<Int> = []
        return canReachOnePeg(mask: initialMask, memo: &memo)
    }

    private static func canReachOnePeg(mask: Int, memo: inout Set<Int>) -> Bool {
        if mask.nonzeroBitCount == 1 { return true }
        guard memo.insert(mask).inserted else { return false }
        for move in legalMoves(mask: mask) {
            if let next = applying(move, to: mask), canReachOnePeg(mask: next, memo: &memo) { return true }
        }
        return false
    }
}
