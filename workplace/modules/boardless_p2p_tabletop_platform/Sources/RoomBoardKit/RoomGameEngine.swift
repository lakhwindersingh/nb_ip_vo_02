import Foundation

public struct RoomMancalaSowStep: Equatable, Sendable {
    public let pit: Int
    public let boardCells: [Int]

    public init(pit: Int, boardCells: [Int]) {
        self.pit = pit
        self.boardCells = boardCells
    }
}

public enum RoomRulesEngine {
    public static func initialSnapshot(gameID: RoomGameID, seatCount: Int, seed: UInt64 = UInt64.random(in: 1...UInt64.max)) -> RoomStateSnapshot {
        let meta = RoomGameCatalog.metadata(for: gameID)
        let clampedSeats = min(max(seatCount, meta.minPlayers), meta.maxPlayers)

        switch gameID {
        case .chineseCheckers:
            var cells = Array(repeating: -1, count: RoomBoardLayouts.chineseCheckersCoords.count)
            let pairs = RoomBoardLayouts.chineseCheckersSeatPoints(seatCount: clampedSeats)
            for (seat, pair) in pairs.enumerated() {
                for idx in RoomBoardLayouts.chineseCheckersTriangle(point: pair.start) {
                    cells[idx] = seat
                }
            }
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: clampedSeats, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Seat 1's turn — select a marble to step or chain-hop.", lastDice: [], boardCells: cells, extraData: [:], edgeOwners: [:])

        case .ludo:
            let cells = Array(repeating: -1, count: clampedSeats * 4)
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: clampedSeats, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Seat 1's turn — roll the die.", lastDice: [], boardCells: cells, extraData: ["needsRoll": 1], edgeOwners: [:])

        case .snakesAndLadders:
            let cells = Array(repeating: 0, count: clampedSeats)
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: clampedSeats, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Seat 1's turn — roll to begin the climb.", lastDice: [], boardCells: cells, extraData: ["needsRoll": 1], edgeOwners: [:])

        case .nineMensMorris:
            let cells = Array(repeating: -1, count: 24)
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: 2, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Seat 1: Place a piece on any intersection.", lastDice: [], boardCells: cells, extraData: ["placed0": 0, "placed1": 0, "capturePending": 0], edgeOwners: [:])

        case .halma:
            var cells = Array(repeating: -1, count: 100)
            let corners = clampedSeats == 2 ? [0, 1] : [0, 2, 1, 3]
            for seat in 0..<clampedSeats {
                for idx in RoomBoardLayouts.halmaCamp(corner: corners[seat]) {
                    cells[idx] = seat
                }
            }
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: clampedSeats, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Seat 1's turn — move or chain-hop toward the opposite camp.", lastDice: [], boardCells: cells, extraData: [:], edgeOwners: [:])

        case .mancala:
            var cells = Array(repeating: 4, count: 14)
            cells[6] = 0
            cells[13] = 0
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: 2, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Seat 1's turn — tap one of your 6 bottom pits to sow.", lastDice: [], boardCells: cells, extraData: [:], edgeOwners: [:])

        case .reversi:
            var cells = Array(repeating: -1, count: 64)
            cells[3 * 8 + 3] = 1
            cells[3 * 8 + 4] = 0
            cells[4 * 8 + 3] = 0
            cells[4 * 8 + 4] = 1
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: 2, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Seat 1's turn — place a disk to outflank.", lastDice: [], boardCells: cells, extraData: [:], edgeOwners: [:])

        case .fourInARow:
            let cells = Array(repeating: -1, count: 42)
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: 2, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Seat 1's turn — tap a column to drop your token.", lastDice: [], boardCells: cells, extraData: [:], edgeOwners: [:])

        case .dotsAndBoxes:
            let cells = Array(repeating: -1, count: 16)
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: clampedSeats, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Seat 1's turn — tap an edge between two dots.", lastDice: [], boardCells: cells, extraData: [:], edgeOwners: [:])

        case .checkers:
            var cells = Array(repeating: 0, count: 64)
            for r in 0..<8 {
                for c in 0..<8 where (r + c) % 2 == 1 {
                    if r < 3 { cells[r * 8 + c] = -1 }
                    else if r > 4 { cells[r * 8 + c] = 1 }
                }
            }
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: 2, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Seat 1's turn — select a piece to advance diagonally.", lastDice: [], boardCells: cells, extraData: [:], edgeOwners: [:])

        case .backgammon:
            var cells = Array(repeating: 0, count: 24)
            // Standard Backgammon setup: Seat 0 (>0) moves 0 -> 23; Seat 1 (<0) moves 23 -> 0
            cells[0] = 2; cells[11] = 5; cells[16] = 3; cells[18] = 5
            cells[23] = -2; cells[12] = -5; cells[7] = -3; cells[5] = -5
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: 2, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Seat 1's turn — roll the two dice.", lastDice: [], boardCells: cells, extraData: ["bar0": 0, "bar1": 0, "off0": 0, "off1": 0, "needsRoll": 1], edgeOwners: [:])

        case .foxAndGeese:
            var cells = Array(repeating: -1, count: 33)
            for (idx, pt) in RoomBoardLayouts.foxCrossPoints.enumerated() {
                if pt.y <= 1 || (pt.y == 2 && (pt.x <= 1 || pt.x >= 5)) {
                    cells[idx] = 0 // Geese (13)
                } else if pt.x == 3 && pt.y == 3 {
                    cells[idx] = 1 // Fox
                } else if pt.y == 2 && pt.x >= 2 && pt.x <= 4 {
                    cells[idx] = 0
                }
            }
            // Ensure exactly 13 geese on top rows + sides: y=0 (3), y=1 (3), y=2 (7) = 13 geese!
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: 2, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Seat 1 (Geese) — advance to surround the Fox.", lastDice: [], boardCells: cells, extraData: [:], edgeOwners: [:])
        case .hnefatafl, .royalGameOfUr, .senet, .fanorona, .surakarta, .konane, .seega, .goNine, .dominoes, .yacht:
            return RoomWave2Engines.initialSnapshot(gameID: gameID, seatCount: seatCount, seed: seed)
        }
    }

    private static func isWave2Game(_ id: RoomGameID) -> Bool {
        switch id {
        case .hnefatafl, .royalGameOfUr, .senet, .fanorona, .surakarta, .konane, .seega, .goNine, .dominoes, .yacht:
            return true
        default:
            return false
        }
    }

    public static func isValidSnapshot(_ snapshot: RoomStateSnapshot) -> Bool {
        if isWave2Game(snapshot.gameID) {
            return RoomWave2Engines.isValidSnapshot(snapshot)
        }
        let metadata = RoomGameCatalog.metadata(for: snapshot.gameID)
        guard (metadata.minPlayers...metadata.maxPlayers).contains(snapshot.seatCount),
              (0..<snapshot.seatCount).contains(snapshot.currentSeat),
              snapshot.winnerSeat.map({ (0..<snapshot.seatCount).contains($0) }) ?? true,
              !(snapshot.isDraw && snapshot.winnerSeat != nil),
              snapshot.turnSequence < UInt64.max,
              snapshot.statusMessage.count <= 2_048,
              snapshot.extraData.count <= 64,
              snapshot.extraData.keys.allSatisfy({ $0.count <= 64 }),
              snapshot.extraData.values.allSatisfy({ (0...100).contains($0) }),
              (0...5).contains(snapshot.extraData["hintsUsed"] ?? 0),
              snapshot.lastDice.count <= 4,
              snapshot.lastDice.allSatisfy({ (1...6).contains($0) }) else { return false }
        switch snapshot.gameID {
        case .ludo, .snakesAndLadders:
            guard snapshot.lastDice.count <= 1 else { return false }
        case .backgammon:
            guard snapshot.lastDice.count <= 4 else { return false }
        default:
            guard snapshot.lastDice.isEmpty else { return false }
        }
        let expectedCells: Int
        switch snapshot.gameID {
        case .hnefatafl, .royalGameOfUr, .senet, .fanorona, .surakarta, .konane, .seega, .goNine, .dominoes, .yacht:
            return RoomWave2Engines.isValidSnapshot(snapshot)
        case .chineseCheckers: expectedCells = RoomBoardLayouts.chineseCheckersCoords.count
        case .ludo: expectedCells = snapshot.seatCount * 4
        case .snakesAndLadders: expectedCells = snapshot.seatCount
        case .nineMensMorris: expectedCells = 24
        case .halma: expectedCells = 100
        case .mancala: expectedCells = 14
        case .reversi: expectedCells = 64
        case .fourInARow: expectedCells = 42
        case .dotsAndBoxes: expectedCells = 16
        case .checkers: expectedCells = 64
        case .backgammon: expectedCells = 24
        case .foxAndGeese: expectedCells = 33
        }
        guard snapshot.boardCells.count == expectedCells else { return false }
        switch snapshot.gameID {
        case .chineseCheckers, .halma:
            guard snapshot.boardCells.allSatisfy({ $0 == -1 || (0..<snapshot.seatCount).contains($0) }) else { return false }
        case .ludo:
            guard snapshot.boardCells.allSatisfy({ (-1...56).contains($0) }) else { return false }
        case .snakesAndLadders:
            guard snapshot.boardCells.allSatisfy({ (0...100).contains($0) }) else { return false }
        case .nineMensMorris, .reversi, .fourInARow, .dotsAndBoxes:
            guard snapshot.boardCells.allSatisfy({ $0 == -1 || (0..<snapshot.seatCount).contains($0) }) else { return false }
        case .mancala:
            guard snapshot.boardCells.allSatisfy({ (0...48).contains($0) }), snapshot.boardCells.reduce(0, +) == 48 else { return false }
        case .checkers:
            guard snapshot.boardCells.allSatisfy({ (-2...2).contains($0) }) else { return false }
        case .backgammon:
            guard snapshot.boardCells.allSatisfy({ (-15...15).contains($0) }) else { return false }
        case .foxAndGeese:
            guard snapshot.boardCells.allSatisfy({ (-1...1).contains($0) }) else { return false }
        case .hnefatafl, .royalGameOfUr, .senet, .fanorona, .surakarta, .konane, .seega, .goNine, .dominoes, .yacht:
            return RoomWave2Engines.isValidSnapshot(snapshot)
        }
        if snapshot.gameID == .dotsAndBoxes {
            guard snapshot.edgeOwners.count <= 40,
                  snapshot.edgeOwners.allSatisfy({ isValidDotsEdge($0.key) && (0..<snapshot.seatCount).contains($0.value) }) else { return false }
        } else if !snapshot.edgeOwners.isEmpty {
            return false
        }
        return true
    }

    private static func isValidDotsEdge(_ key: String) -> Bool {
        let parts = key.split(separator: "_")
        guard parts.count == 3, let row = Int(parts[1]), let col = Int(parts[2]) else { return false }
        switch parts[0] {
        case "h": return (0...4).contains(row) && (0..<4).contains(col)
        case "v": return (0..<4).contains(row) && (0...4).contains(col)
        default: return false
        }
    }

    public static func mancalaSowSteps(from pit: Int, in snapshot: RoomStateSnapshot) -> [RoomMancalaSowStep] {
        guard snapshot.gameID == .mancala,
              !snapshot.isFinished,
              isValidSnapshot(snapshot),
              (0..<2).contains(snapshot.currentSeat) else { return [] }
        let ownRange = snapshot.currentSeat == 0 ? (0..<6) : (7..<13)
        guard ownRange.contains(pit), snapshot.boardCells[pit] > 0 else { return [] }

        var cells = snapshot.boardCells
        var seeds = cells[pit]
        cells[pit] = 0
        let opponentStore = snapshot.currentSeat == 0 ? 13 : 6
        var currentPit = pit
        var steps: [RoomMancalaSowStep] = []
        steps.reserveCapacity(seeds)

        while seeds > 0 {
            currentPit = (currentPit + 1) % 14
            if currentPit == opponentStore { continue }
            cells[currentPit] += 1
            seeds -= 1
            steps.append(RoomMancalaSowStep(pit: currentPit, boardCells: cells))
        }
        return steps
    }

    // MARK: - Legal Targets Query
    public static func legalTargets(in snapshot: RoomStateSnapshot, from: Int?) -> Set<Int> {
        guard isValidSnapshot(snapshot), !snapshot.isFinished else { return [] }
        let seat = snapshot.currentSeat
        switch snapshot.gameID {
        case .chineseCheckers:
            guard let from, from >= 0, from < snapshot.boardCells.count, snapshot.boardCells[from] == seat else { return [] }
            return chineseCheckersTargets(cells: snapshot.boardCells, from: from)

        case .halma:
            guard let from, from >= 0, from < 100, snapshot.boardCells[from] == seat else { return [] }
            return halmaTargets(cells: snapshot.boardCells, from: from)

        case .nineMensMorris:
            if (snapshot.extraData["capturePending"] ?? 0) == 1 {
                let opp = 1 - seat
                let oppIndices = snapshot.boardCells.enumerated().compactMap { $0.element == opp ? $0.offset : nil }
                let nonMill = oppIndices.filter { !isPartOfMorrisMill(cells: snapshot.boardCells, idx: $0, seat: opp) }
                return Set(nonMill.isEmpty ? oppIndices : nonMill)
            }
            let placed = snapshot.extraData["placed\(seat)"] ?? 0
            if placed < 9 {
                return Set(snapshot.boardCells.enumerated().compactMap { $0.element == -1 ? $0.offset : nil })
            }
            guard let from, from >= 0, from < 24, snapshot.boardCells[from] == seat else { return [] }
            let count = snapshot.boardCells.filter { $0 == seat }.count
            if count == 3 {
                return Set(snapshot.boardCells.enumerated().compactMap { $0.element == -1 ? $0.offset : nil })
            }
            return Set(RoomBoardLayouts.morrisAdjacency[from].filter { snapshot.boardCells[$0] == -1 })

        case .mancala:
            let range = seat == 0 ? (0..<6) : (7..<13)
            return Set(range.filter { snapshot.boardCells[$0] > 0 })

        case .reversi:
            var valid = Set<Int>()
            for idx in 0..<64 where snapshot.boardCells[idx] == -1 {
                if !reversiFlips(cells: snapshot.boardCells, at: idx, seat: seat).isEmpty {
                    valid.insert(idx)
                }
            }
            return valid

        case .fourInARow:
            var cols = Set<Int>()
            for c in 0..<7 where snapshot.boardCells[c] == -1 {
                cols.insert(c)
            }
            return cols

        case .checkers:
            guard let from, from >= 0, from < 64 else { return [] }
            let piece = snapshot.boardCells[from]
            let isMine = (seat == 0 && piece > 0) || (seat == 1 && piece < 0)
            guard isMine else { return [] }
            return Set(checkersMoves(cells: snapshot.boardCells, from: from, seat: seat).map(\.to))

        case .foxAndGeese:
            guard let from, from >= 0, from < 33, snapshot.boardCells[from] == seat else { return [] }
            return Set(foxAndGeeseMoves(cells: snapshot.boardCells, from: from, seat: seat).map(\.to))

        case .backgammon:
            guard !snapshot.lastDice.isEmpty else { return [] }
            let barKey = "bar\(seat)"
            if (snapshot.extraData[barKey] ?? 0) > 0 && from == nil {
                var targets = Set<Int>()
                for d in Set(snapshot.lastDice) {
                    let entry = seat == 0 ? (d - 1) : (24 - d)
                    if canLandBackgammon(cells: snapshot.boardCells, point: entry, seat: seat) {
                        targets.insert(entry)
                    }
                }
                return targets
            }
            guard let from, from >= 0, from < 24 else { return [] }
            let count = snapshot.boardCells[from]
            guard (seat == 0 && count > 0) || (seat == 1 && count < 0) else { return [] }
            var targets = Set<Int>()
            let dir = seat == 0 ? 1 : -1
            let canBearOff = canBackgammonBearOff(cells: snapshot.boardCells, bar: snapshot.extraData[barKey] ?? 0, seat: seat)
            for d in Set(snapshot.lastDice) {
                let to = from + dir * d
                if to >= 0 && to < 24 {
                    if canLandBackgammon(cells: snapshot.boardCells, point: to, seat: seat) {
                        targets.insert(to)
                    }
                } else if canBearOff {
                    targets.insert(seat == 0 ? 24 : -1)
                }
            }
            return targets

        case .ludo:
            guard let d = snapshot.lastDice.first else { return [] }
            var movable = Set<Int>()
            let base = seat * 4
            for t in 0..<4 {
                let pos = snapshot.boardCells[base + t]
                if pos == -1 && d == 6 { movable.insert(t) }
                else if pos >= 0 && pos + d <= 56 { movable.insert(t) }
            }
            return movable

        case .snakesAndLadders, .dotsAndBoxes:
            return []
        case .hnefatafl, .royalGameOfUr, .senet, .fanorona, .surakarta, .konane, .seega, .goNine, .dominoes, .yacht:
            return RoomWave2Engines.legalTargets(in: snapshot, from: from)
        }
    }

    // MARK: - Apply Move
    public static func applyMove(_ move: RoomMove, to snapshot: RoomStateSnapshot) -> Result<RoomStateSnapshot, RoomEngineError> {
        guard isValidSnapshot(snapshot) else { return .failure(.invalidMove("Invalid game state.")) }
        guard !snapshot.isFinished else { return .failure(.gameAlreadyFinished) }
        guard (0..<snapshot.seatCount).contains(move.seat) else { return .failure(.invalidMove("Invalid player seat.")) }
        guard move.seat == snapshot.currentSeat else { return .failure(.outOfTurn) }

        var next = snapshot
        next.turnSequence += 1
        let seat = move.seat

        switch snapshot.gameID {
        case .chineseCheckers:
            guard let from = move.from, let to = move.to,
                  next.boardCells.indices.contains(from), next.boardCells.indices.contains(to) else {
                return .failure(.invalidMove("Select valid marble and destination cells."))
            }
            let targets = chineseCheckersTargets(cells: next.boardCells, from: from)
            guard next.boardCells[from] == seat, targets.contains(to) else { return .failure(.invalidMove("Illegal Chinese Checkers move.")) }
            next.boardCells[from] = -1
            next.boardCells[to] = seat
            let pairs = RoomBoardLayouts.chineseCheckersSeatPoints(seatCount: next.seatCount)
            let goalCells = RoomBoardLayouts.chineseCheckersTriangle(point: pairs[seat].target)
            if goalCells.allSatisfy({ next.boardCells[$0] == seat }) {
                next.winnerSeat = seat
                next.statusMessage = "Seat \(seat + 1) fills the opposite star and wins!"
            } else {
                next.currentSeat = (seat + 1) % next.seatCount
                next.statusMessage = "Seat \(next.currentSeat + 1)'s turn."
            }
            return .success(next)

        case .halma:
            guard let from = move.from, let to = move.to,
                  next.boardCells.indices.contains(from), next.boardCells.indices.contains(to) else {
                return .failure(.invalidMove("Select valid piece and destination cells."))
            }
            let targets = halmaTargets(cells: next.boardCells, from: from)
            guard next.boardCells[from] == seat, targets.contains(to) else { return .failure(.invalidMove("Illegal Halma move.")) }
            next.boardCells[from] = -1
            next.boardCells[to] = seat
            let corners = next.seatCount == 2 ? [1, 0] : [1, 3, 0, 2]
            let goalCells = RoomBoardLayouts.halmaCamp(corner: corners[seat])
            if goalCells.allSatisfy({ next.boardCells[$0] == seat }) {
                next.winnerSeat = seat
                next.statusMessage = "Seat \(seat + 1) completes the Halma camp and wins!"
            } else {
                next.currentSeat = (seat + 1) % next.seatCount
                next.statusMessage = "Seat \(next.currentSeat + 1)'s turn."
            }
            return .success(next)

        case .snakesAndLadders:
            guard let roll = move.diceRoll, (1...6).contains(roll) else {
                return .failure(.invalidMove("Dice roll must be between 1 and 6."))
            }
            next.lastDice = [roll]
            let currentPos = next.boardCells[seat]
            let candidate = currentPos + roll
            if candidate > 100 {
                next.currentSeat = (seat + 1) % next.seatCount
                next.statusMessage = "Seat \(seat + 1) rolled \(roll) (needs exact 100). Seat \(next.currentSeat + 1)'s turn."
                return .success(next)
            }
            var landed = candidate
            var note = "Seat \(seat + 1) rolled \(roll) → \(candidate)"
            if let top = RoomBoardLayouts.snakesAndLaddersLadders[candidate] {
                landed = top
                note += " (Ladder up to \(top)!)"
            } else if let tail = RoomBoardLayouts.snakesAndLaddersSnakes[candidate] {
                landed = tail
                note += " (Snake down to \(tail)!)"
            }
            next.boardCells[seat] = landed
            if landed == 100 {
                next.winnerSeat = seat
                next.statusMessage = "Seat \(seat + 1) reaches 100 and wins!"
            } else {
                next.currentSeat = (seat + 1) % next.seatCount
                next.statusMessage = "\(note) • Seat \(next.currentSeat + 1)'s turn."
            }
            return .success(next)

        case .ludo:
            if let roll = move.diceRoll, move.to == nil {
                guard (1...6).contains(roll) else { return .failure(.invalidMove("Dice roll must be between 1 and 6.")) }
                next.lastDice = [roll]
                next.extraData["needsRoll"] = 0
                let movable = legalTargets(in: next, from: nil)
                if movable.isEmpty {
                    next.currentSeat = (seat + 1) % next.seatCount
                    next.extraData["needsRoll"] = 1
                    next.statusMessage = "Seat \(seat + 1) rolled \(roll) with no legal token. Seat \(next.currentSeat + 1)'s turn."
                } else {
                    next.statusMessage = "Seat \(seat + 1) rolled \(roll) — tap a highlighted token."
                }
                return .success(next)
            }
            guard let tokenIdx = move.to, let roll = next.lastDice.first, tokenIdx >= 0, tokenIdx < 4 else {
                return .failure(.invalidMove("Roll first, then tap a legal token."))
            }
            let base = seat * 4
            let pos = next.boardCells[base + tokenIdx]
            var newPos = pos
            if pos == -1 && roll == 6 {
                newPos = 0
            } else if pos >= 0 && pos + roll <= 56 {
                newPos = pos + roll
            } else {
                return .failure(.invalidMove("Token cannot move \(roll) spaces."))
            }
            next.boardCells[base + tokenIdx] = newPos
            var captured = false
            if newPos >= 0 && newPos <= 50 {
                let globalSq = (RoomBoardLayouts.ludoStartSquares[seat] + newPos) % 52
                if !RoomBoardLayouts.ludoSafeTrackSquares.contains(globalSq) {
                    for otherSeat in 0..<next.seatCount where otherSeat != seat {
                        let oBase = otherSeat * 4
                        for ot in 0..<4 {
                            let oPos = next.boardCells[oBase + ot]
                            if oPos >= 0 && oPos <= 50 {
                                let oGlobal = (RoomBoardLayouts.ludoStartSquares[otherSeat] + oPos) % 52
                                if oGlobal == globalSq {
                                    next.boardCells[oBase + ot] = -1
                                    captured = true
                                }
                            }
                        }
                    }
                }
            }
            if (0..<4).allSatisfy({ next.boardCells[base + $0] == 56 }) {
                next.winnerSeat = seat
                next.statusMessage = "Seat \(seat + 1) brings all 4 tokens home and wins!"
                return .success(next)
            }
            next.lastDice = []
            next.extraData["needsRoll"] = 1
            if roll == 6 || captured {
                next.statusMessage = "Seat \(seat + 1) gets a bonus roll!"
            } else {
                next.currentSeat = (seat + 1) % next.seatCount
                next.statusMessage = "Seat \(next.currentSeat + 1)'s turn — roll the die."
            }
            return .success(next)

        case .nineMensMorris:
            guard let to = move.to, to >= 0, to < 24 else { return .failure(.invalidMove("Tap a valid intersection.")) }
            if (next.extraData["capturePending"] ?? 0) == 1 {
                let legal = legalTargets(in: next, from: nil)
                guard legal.contains(to) else { return .failure(.invalidMove("Select an opponent piece to remove.")) }
                next.boardCells[to] = -1
                next.extraData["capturePending"] = 0
                let opp = 1 - seat
                let oppPlaced = next.extraData["placed\(opp)"] ?? 0
                let oppCount = next.boardCells.filter { $0 == opp }.count
                if oppPlaced >= 9 && (oppCount < 3 || !hasMorrisLegalMoves(cells: next.boardCells, placed: oppPlaced, seat: opp)) {
                    next.winnerSeat = seat
                    next.statusMessage = oppCount < 3 ? "Seat \(seat + 1) reduces opponent below 3 pieces and wins!" : "Opponent has no legal moves — Seat \(seat + 1) wins!"
                } else {
                    next.currentSeat = opp
                    next.statusMessage = "Piece captured! Seat \(opp + 1)'s turn."
                }
                return .success(next)
            }
            let placed = next.extraData["placed\(seat)"] ?? 0
            if placed < 9 {
                guard next.boardCells[to] == -1 else { return .failure(.invalidMove("Intersection already occupied.")) }
                next.boardCells[to] = seat
                next.extraData["placed\(seat)"] = placed + 1
            } else {
                guard let from = move.from, legalTargets(in: next, from: from).contains(to) else {
                    return .failure(.invalidMove("Slide a piece to an adjacent empty intersection."))
                }
                next.boardCells[from] = -1
                next.boardCells[to] = seat
            }
            if isPartOfMorrisMill(cells: next.boardCells, idx: to, seat: seat) {
                next.extraData["capturePending"] = 1
                next.statusMessage = "Mill formed! Tap an opponent piece to remove."
            } else {
                let opp = 1 - seat
                let oppPlaced = next.extraData["placed\(opp)"] ?? 0
                if oppPlaced >= 9 && !hasMorrisLegalMoves(cells: next.boardCells, placed: oppPlaced, seat: opp) {
                    next.winnerSeat = seat
                    next.statusMessage = "Opponent blocked with no legal moves — Seat \(seat + 1) wins!"
                } else {
                    next.currentSeat = opp
                    next.statusMessage = oppPlaced < 9 ? "Seat \(opp + 1): Place a piece." : "Seat \(opp + 1): Slide a piece."
                }
            }
            return .success(next)

        case .mancala:
            guard let pit = move.from, (seat == 0 ? (0..<6) : (7..<13)).contains(pit), next.boardCells[pit] > 0 else {
                return .failure(.invalidMove("Select one of your non-empty pits."))
            }
            guard let finalSowStep = mancalaSowSteps(from: pit, in: snapshot).last else {
                return .failure(.invalidMove("Select one of your non-empty pits."))
            }
            next.boardCells = finalSowStep.boardCells
            let idx = finalSowStep.pit
            let ownStore = seat == 0 ? 6 : 13
            let ownRange = seat == 0 ? (0..<6) : (7..<13)
            if idx != ownStore && ownRange.contains(idx) && next.boardCells[idx] == 1 {
                let opposite = 12 - idx
                if next.boardCells[opposite] > 0 {
                    next.boardCells[ownStore] += next.boardCells[opposite] + 1
                    next.boardCells[opposite] = 0
                    next.boardCells[idx] = 0
                }
            }
            let p0Sum = (0..<6).reduce(0) { $0 + next.boardCells[$1] }
            let p1Sum = (7..<13).reduce(0) { $0 + next.boardCells[$1] }
            if p0Sum == 0 || p1Sum == 0 {
                next.boardCells[6] += p0Sum
                next.boardCells[13] += p1Sum
                for i in 0..<6 { next.boardCells[i] = 0 }
                for i in 7..<13 { next.boardCells[i] = 0 }
                if next.boardCells[6] > next.boardCells[13] {
                    next.winnerSeat = 0
                    next.statusMessage = "Seat 1 wins \(next.boardCells[6])–\(next.boardCells[13])!"
                } else if next.boardCells[13] > next.boardCells[6] {
                    next.winnerSeat = 1
                    next.statusMessage = "Seat 2 wins \(next.boardCells[13])–\(next.boardCells[6])!"
                } else {
                    next.isDraw = true
                    next.statusMessage = "Draw \(next.boardCells[6])–\(next.boardCells[13])!"
                }
                return .success(next)
            }
            if idx == ownStore {
                next.statusMessage = "Seat \(seat + 1) landed in Store — extra turn!"
            } else {
                next.currentSeat = 1 - seat
                next.statusMessage = "Seat \(next.currentSeat + 1)'s turn."
            }
            return .success(next)

        case .reversi:
            guard let to = move.to, to >= 0, to < 64, next.boardCells[to] == -1 else {
                return .failure(.invalidMove("Tap an empty legal square."))
            }
            let flips = reversiFlips(cells: next.boardCells, at: to, seat: seat)
            guard !flips.isEmpty else { return .failure(.invalidMove("Move must outflank at least one opponent disk.")) }
            next.boardCells[to] = seat
            for f in flips { next.boardCells[f] = seat }
            let opp = 1 - seat
            var testOpp = next; testOpp.currentSeat = opp
            if !legalTargets(in: testOpp, from: nil).isEmpty {
                next.currentSeat = opp
                next.statusMessage = "Seat \(opp + 1)'s turn."
            } else {
                var testSelf = next; testSelf.currentSeat = seat
                if !legalTargets(in: testSelf, from: nil).isEmpty {
                    next.statusMessage = "Seat \(opp + 1) has no moves — Seat \(seat + 1) plays again."
                } else {
                    let s0 = next.boardCells.filter { $0 == 0 }.count
                    let s1 = next.boardCells.filter { $0 == 1 }.count
                    if s0 == s1 {
                        next.isDraw = true
                        next.statusMessage = "Game Over — Draw! Seat 1: \(s0) • Seat 2: \(s1)"
                    } else {
                        next.winnerSeat = s0 > s1 ? 0 : 1
                        next.statusMessage = "Game Over! Seat 1: \(s0) • Seat 2: \(s1)"
                    }
                }
            }
            return .success(next)

        case .fourInARow:
            guard let col = move.to, col >= 0, col < 7 else { return .failure(.invalidMove("Tap a column 1–7.")) }
            var landingRow: Int?
            for r in stride(from: 5, through: 0, by: -1) {
                if next.boardCells[r * 7 + col] == -1 {
                    landingRow = r
                    break
                }
            }
            guard let r = landingRow else { return .failure(.invalidMove("Column is full.")) }
            next.boardCells[r * 7 + col] = seat
            if hasFourInARow(cells: next.boardCells, seat: seat) {
                next.winnerSeat = seat
                next.statusMessage = "Seat \(seat + 1) connects 4 in a row and wins!"
            } else if !next.boardCells.contains(-1) {
                next.isDraw = true
                next.statusMessage = "Board full — Draw!"
            } else {
                next.currentSeat = 1 - seat
                next.statusMessage = "Seat \(next.currentSeat + 1)'s turn."
            }
            return .success(next)

        case .dotsAndBoxes:
            guard let key = move.edgeKey, isValidDotsEdge(key), next.edgeOwners[key] == nil else {
                return .failure(.invalidMove("Tap an unclaimed edge."))
            }
            next.edgeOwners[key] = seat
            var claimedAny = false
            for br in 0..<4 {
                for bc in 0..<4 {
                    let bIdx = br * 4 + bc
                    if next.boardCells[bIdx] == -1 {
                        let top = "h_\(br)_\(bc)"
                        let bot = "h_\(br + 1)_\(bc)"
                        let left = "v_\(br)_\(bc)"
                        let right = "v_\(br)_\(bc + 1)"
                        if next.edgeOwners[top] != nil && next.edgeOwners[bot] != nil && next.edgeOwners[left] != nil && next.edgeOwners[right] != nil {
                            next.boardCells[bIdx] = seat
                            claimedAny = true
                        }
                    }
                }
            }
            if !next.boardCells.contains(-1) {
                let counts = (0..<next.seatCount).map { seat in next.boardCells.filter { $0 == seat }.count }
                let bestCount = counts.max() ?? 0
                let leaders = counts.indices.filter { counts[$0] == bestCount }
                if leaders.count > 1 {
                    next.isDraw = true
                    next.statusMessage = "Draw — tied at \(bestCount) boxes."
                } else if let winner = leaders.first {
                    next.winnerSeat = winner
                    next.statusMessage = "Seat \(winner + 1) wins with \(bestCount) boxes!"
                }
            } else if claimedAny {
                next.statusMessage = "Box claimed! Seat \(seat + 1) gets another turn."
            } else {
                next.currentSeat = (seat + 1) % next.seatCount
                next.statusMessage = "Seat \(next.currentSeat + 1)'s turn."
            }
            return .success(next)

        case .checkers:
            guard let from = move.from, let to = move.to,
                  next.boardCells.indices.contains(from), next.boardCells.indices.contains(to) else {
                return .failure(.invalidMove("Select valid piece and square."))
            }
            let moves = checkersMoves(cells: next.boardCells, from: from, seat: seat)
            guard let chosen = moves.first(where: { $0.to == to }) else {
                return .failure(.invalidMove("Illegal Checkers move."))
            }
            let piece = next.boardCells[from]
            next.boardCells[from] = 0
            if let cap = chosen.captured { next.boardCells[cap] = 0 }
            let destRow = to / 8
            if seat == 0 && destRow == 0 { next.boardCells[to] = 2 }
            else if seat == 1 && destRow == 7 { next.boardCells[to] = -2 }
            else { next.boardCells[to] = piece }
            let opp = 1 - seat
            let oppHasPieces = next.boardCells.contains { opp == 0 ? $0 > 0 : $0 < 0 }
            let oppCanMove = oppHasPieces && (0..<64).contains { idx in
                let p = next.boardCells[idx]
                guard (opp == 0 && p > 0) || (opp == 1 && p < 0) else { return false }
                return !checkersMoves(cells: next.boardCells, from: idx, seat: opp).isEmpty
            }
            if !oppCanMove {
                next.winnerSeat = seat
                next.statusMessage = oppHasPieces ? "Opponent has no legal moves — Seat \(seat + 1) wins!" : "Seat \(seat + 1) captures all opponent pieces and wins!"
            } else {
                next.currentSeat = opp
                next.statusMessage = "Seat \(opp + 1)'s turn."
            }
            return .success(next)

        case .backgammon:
            if let roll = move.diceRoll, move.to == nil {
                let d1 = roll / 10
                let d2 = roll % 10
                guard (1...6).contains(d1), (1...6).contains(d2) else {
                    return .failure(.invalidMove("Backgammon dice must each be between 1 and 6."))
                }
                next.lastDice = d1 == d2 ? [d1, d1, d1, d1] : [d1, d2]
                next.extraData["needsRoll"] = 0
                if !hasBackgammonLegalMoves(snapshot: next) {
                    next.lastDice = []
                    next.currentSeat = 1 - seat
                    next.extraData["needsRoll"] = 1
                    next.statusMessage = "Seat \(seat + 1) rolled \(d1) & \(d2) with no legal moves. Seat \(next.currentSeat + 1)'s turn."
                } else {
                    next.statusMessage = "Seat \(seat + 1) rolled \(d1) & \(d2)."
                }
                return .success(next)
            }
            guard let to = move.to, !next.lastDice.isEmpty else {
                return .failure(.invalidMove("Roll dice first, then move a checker."))
            }
            let barKey = "bar\(seat)"
            let oppBarKey = "bar\(1 - seat)"
            let offKey = "off\(seat)"
            let dir = seat == 0 ? 1 : -1
            let usedDie: Int
            if (next.extraData[barKey] ?? 0) > 0 && move.from == nil {
                guard (0..<24).contains(to) else { return .failure(.invalidMove("Bar entry destination is out of range.")) }
                let d = seat == 0 ? (to + 1) : (24 - to)
                guard let idx = next.lastDice.firstIndex(of: d), canLandBackgammon(cells: next.boardCells, point: to, seat: seat) else {
                    return .failure(.invalidMove("Must enter from Bar using an available die."))
                }
                usedDie = idx
                next.extraData[barKey] = (next.extraData[barKey] ?? 1) - 1
            } else {
                guard let from = move.from, from >= 0, from < 24 else { return .failure(.invalidMove("Select a point.")) }
                guard (0..<24).contains(to) || to == (seat == 0 ? 24 : -1) else {
                    return .failure(.invalidMove("Backgammon destination is out of range."))
                }
                let diff = (to - from) * dir
                guard diff > 0 else { return .failure(.invalidMove("Checkers move forward only.")) }
                if to == 24 || to == -1 {
                    guard canBackgammonBearOff(cells: next.boardCells, bar: next.extraData[barKey] ?? 0, seat: seat) else {
                        return .failure(.invalidMove("Move all checkers to home quadrant before bearing off."))
                    }
                    if let exact = next.lastDice.firstIndex(of: diff) { usedDie = exact }
                    else if !hasHigherBackgammonChecker(cells: next.boardCells, from: from, seat: seat),
                            let higher = next.lastDice.firstIndex(where: { $0 >= diff }) { usedDie = higher }
                    else { return .failure(.invalidMove("No legal die available to bear off from this point.")) }
                    next.boardCells[from] -= dir
                    next.extraData[offKey] = (next.extraData[offKey] ?? 0) + 1
                    next.lastDice.remove(at: usedDie)
                    if (next.extraData[offKey] ?? 0) >= 15 {
                        next.winnerSeat = seat
                        next.statusMessage = "Seat \(seat + 1) bears off all 15 checkers and wins!"
                        return .success(next)
                    }
                    if next.lastDice.isEmpty {
                        next.currentSeat = 1 - seat
                        next.extraData["needsRoll"] = 1
                        next.statusMessage = "Seat \(next.currentSeat + 1)'s turn — roll dice."
                    }
                    return .success(next)
                }
                guard let idx = next.lastDice.firstIndex(of: diff), canLandBackgammon(cells: next.boardCells, point: to, seat: seat) else {
                    return .failure(.invalidMove("Destination does not match available dice."))
                }
                usedDie = idx
                next.boardCells[from] -= dir
            }
            if (seat == 0 && next.boardCells[to] == -1) || (seat == 1 && next.boardCells[to] == 1) {
                next.boardCells[to] = dir
                next.extraData[oppBarKey] = (next.extraData[oppBarKey] ?? 0) + 1
            } else {
                next.boardCells[to] += dir
            }
            next.lastDice.remove(at: usedDie)
            if next.lastDice.isEmpty || !hasBackgammonLegalMoves(snapshot: next) {
                next.lastDice = []
                next.currentSeat = 1 - seat
                next.extraData["needsRoll"] = 1
                next.statusMessage = "Seat \(next.currentSeat + 1)'s turn — roll dice."
            } else {
                next.statusMessage = "Remaining dice: \(next.lastDice.map(String.init).joined(separator: ", "))"
            }
            return .success(next)

        case .foxAndGeese:
            guard let from = move.from, let to = move.to,
                  next.boardCells.indices.contains(from), next.boardCells.indices.contains(to) else {
                return .failure(.invalidMove("Select valid piece and destination cells."))
            }
            let moves = foxAndGeeseMoves(cells: next.boardCells, from: from, seat: seat)
            guard let chosen = moves.first(where: { $0.to == to }) else {
                return .failure(.invalidMove("Illegal Fox & Geese move."))
            }
            next.boardCells[from] = -1
            next.boardCells[to] = seat
            if let cap = chosen.captured { next.boardCells[cap] = -1 }
            let geeseCount = next.boardCells.filter { $0 == 0 }.count
            if geeseCount <= 3 {
                next.winnerSeat = 1
                next.statusMessage = "The Fox captures enough Geese and wins!"
            } else if let foxIdx = next.boardCells.firstIndex(of: 1), foxAndGeeseMoves(cells: next.boardCells, from: foxIdx, seat: 1).isEmpty {
                next.winnerSeat = 0
                next.statusMessage = "The Geese trap the Fox and win!"
            } else {
                next.currentSeat = 1 - seat
                next.statusMessage = next.currentSeat == 0 ? "Geese's turn." : "Fox's turn."
            }
            return .success(next)
        case .hnefatafl, .royalGameOfUr, .senet, .fanorona, .surakarta, .konane, .seega, .goNine, .dominoes, .yacht:
            return RoomWave2Engines.applyMove(move, to: next)
        }
    }

    // MARK: - AI Move Picker
    public static func pickAIMove(for snapshot: RoomStateSnapshot) -> RoomMove? {
        guard isValidSnapshot(snapshot), !snapshot.isFinished else { return nil }
        let seat = snapshot.currentSeat
        let seq = snapshot.turnSequence + 1

        switch snapshot.gameID {
        case .hnefatafl, .royalGameOfUr, .senet, .fanorona, .surakarta, .konane, .seega, .goNine, .dominoes, .yacht:
            return RoomWave2Engines.pickAIMove(for: snapshot)
        case .snakesAndLadders:
            return RoomMove(seat: seat, diceRoll: Int.random(in: 1...6), sequence: seq)

        case .ludo:
            if (snapshot.extraData["needsRoll"] ?? 1) == 1 {
                return RoomMove(seat: seat, diceRoll: Int.random(in: 1...6), sequence: seq)
            }
            let movable = Array(legalTargets(in: snapshot, from: nil)).sorted()
            guard let pick = movable.first else { return nil }
            return RoomMove(seat: seat, to: pick, sequence: seq)

        case .chineseCheckers, .halma:
            let myCells = snapshot.boardCells.enumerated().compactMap { $0.element == seat ? $0.offset : nil }
            for from in myCells {
                let targets = legalTargets(in: snapshot, from: from)
                if let best = targets.first {
                    return RoomMove(seat: seat, from: from, to: best, sequence: seq)
                }
            }
            return nil

        case .nineMensMorris:
            if (snapshot.extraData["capturePending"] ?? 0) == 1 {
                if let t = legalTargets(in: snapshot, from: nil).first {
                    return RoomMove(seat: seat, to: t, sequence: seq)
                }
                return nil
            }
            let placed = snapshot.extraData["placed\(seat)"] ?? 0
            if placed < 9 {
                if let t = legalTargets(in: snapshot, from: nil).first {
                    return RoomMove(seat: seat, to: t, sequence: seq)
                }
                return nil
            }
            let myCells = snapshot.boardCells.enumerated().compactMap { $0.element == seat ? $0.offset : nil }
            for from in myCells {
                if let to = legalTargets(in: snapshot, from: from).first {
                    return RoomMove(seat: seat, from: from, to: to, sequence: seq)
                }
            }
            return nil

        case .mancala:
            if let pit = legalTargets(in: snapshot, from: nil).sorted().first {
                return RoomMove(seat: seat, from: pit, sequence: seq)
            }
            return nil

        case .reversi:
            let valid = legalTargets(in: snapshot, from: nil)
            let corners: Set<Int> = [0, 7, 56, 63]
            if let corner = valid.first(where: { corners.contains($0) }) {
                return RoomMove(seat: seat, to: corner, sequence: seq)
            }
            if let pick = valid.sorted().first {
                return RoomMove(seat: seat, to: pick, sequence: seq)
            }
            return nil

        case .fourInARow:
            let cols = legalTargets(in: snapshot, from: nil)
            let preferred = [3, 2, 4, 1, 5, 0, 6]
            if let col = preferred.first(where: { cols.contains($0) }) {
                return RoomMove(seat: seat, to: col, sequence: seq)
            }
            return nil

        case .dotsAndBoxes:
            var allEdges: [String] = []
            for r in 0...4 { for c in 0..<4 { allEdges.append("h_\(r)_\(c)") } }
            for r in 0..<4 { for c in 0...4 { allEdges.append("v_\(r)_\(c)") } }
            if let edge = allEdges.first(where: { snapshot.edgeOwners[$0] == nil }) {
                return RoomMove(seat: seat, edgeKey: edge, sequence: seq)
            }
            return nil

        case .checkers, .foxAndGeese:
            let myCells = snapshot.boardCells.enumerated().compactMap { idx, val -> Int? in
                if snapshot.gameID == .checkers {
                    return ((seat == 0 && val > 0) || (seat == 1 && val < 0)) ? idx : nil
                }
                return val == seat ? idx : nil
            }
            for from in myCells {
                if let to = legalTargets(in: snapshot, from: from).first {
                    return RoomMove(seat: seat, from: from, to: to, sequence: seq)
                }
            }
            return nil

        case .backgammon:
            if (snapshot.extraData["needsRoll"] ?? 1) == 1 {
                let d1 = Int.random(in: 1...6)
                let d2 = Int.random(in: 1...6)
                return RoomMove(seat: seat, diceRoll: d1 * 10 + d2, sequence: seq)
            }
            if (snapshot.extraData["bar\(seat)"] ?? 0) > 0 {
                if let to = legalTargets(in: snapshot, from: nil).first {
                    return RoomMove(seat: seat, from: nil, to: to, sequence: seq)
                }
                return nil
            }
            for from in 0..<24 {
                if let to = legalTargets(in: snapshot, from: from).first {
                    return RoomMove(seat: seat, from: from, to: to, sequence: seq)
                }
            }
            return nil
        }
    }

    // MARK: - Private Helpers
    private static func chineseCheckersTargets(cells: [Int], from: Int) -> Set<Int> {
        let dirs = [(1, 0), (-1, 0), (0, 1), (0, -1), (1, -1), (-1, 1)]
        let c = RoomBoardLayouts.chineseCheckersCoords[from]
        var result = Set<Int>()
        for (dq, dr) in dirs {
            if let adj = RoomBoardLayouts.chineseCheckersIndex[HexCoord(c.q + dq, c.r + dr)], cells[adj] == -1 {
                result.insert(adj)
            }
        }
        var visited = Set<Int>([from])
        var queue = [from]
        var queueIndex = 0
        while queueIndex < queue.count {
            let cur = queue[queueIndex]
            queueIndex += 1
            let curC = RoomBoardLayouts.chineseCheckersCoords[cur]
            for (dq, dr) in dirs {
                if let mid = RoomBoardLayouts.chineseCheckersIndex[HexCoord(curC.q + dq, curC.r + dr)], cells[mid] != -1,
                   let land = RoomBoardLayouts.chineseCheckersIndex[HexCoord(curC.q + 2 * dq, curC.r + 2 * dr)], cells[land] == -1,
                   !visited.contains(land) {
                    visited.insert(land)
                    result.insert(land)
                    queue.append(land)
                }
            }
        }
        return result
    }

    private static func halmaTargets(cells: [Int], from: Int) -> Set<Int> {
        let r0 = from / 10, c0 = from % 10
        var result = Set<Int>()
        for dr in -1...1 {
            for dc in -1...1 where !(dr == 0 && dc == 0) {
                let nr = r0 + dr, nc = c0 + dc
                if nr >= 0 && nr < 10 && nc >= 0 && nc < 10 && cells[nr * 10 + nc] == -1 {
                    result.insert(nr * 10 + nc)
                }
            }
        }
        var visited = Set<Int>([from])
        var queue = [from]
        var queueIndex = 0
        while queueIndex < queue.count {
            let cur = queue[queueIndex]
            queueIndex += 1
            let cr = cur / 10, cc = cur % 10
            for dr in -1...1 {
                for dc in -1...1 where !(dr == 0 && dc == 0) {
                    let mr = cr + dr, mc = cc + dc
                    let lr = cr + 2 * dr, lc = cc + 2 * dc
                    if mr >= 0 && mr < 10 && mc >= 0 && mc < 10 && lr >= 0 && lr < 10 && lc >= 0 && lc < 10 {
                        if cells[mr * 10 + mc] != -1 && cells[lr * 10 + lc] == -1 {
                            let land = lr * 10 + lc
                            if !visited.contains(land) {
                                visited.insert(land)
                                result.insert(land)
                                queue.append(land)
                            }
                        }
                    }
                }
            }
        }
        return result
    }

    private static func isPartOfMorrisMill(cells: [Int], idx: Int, seat: Int) -> Bool {
        RoomBoardLayouts.morrisMills.contains { mill in
            mill.contains(idx) && mill.allSatisfy { cells[$0] == seat }
        }
    }

    private static func reversiFlips(cells: [Int], at idx: Int, seat: Int) -> [Int] {
        let r = idx / 8, c = idx % 8, opp = 1 - seat
        var allFlips: [Int] = []
        for dr in -1...1 {
            for dc in -1...1 where !(dr == 0 && dc == 0) {
                var line: [Int] = []
                var nr = r + dr, nc = c + dc
                while nr >= 0 && nr < 8 && nc >= 0 && nc < 8 {
                    let cur = cells[nr * 8 + nc]
                    if cur == opp {
                        line.append(nr * 8 + nc)
                        nr += dr; nc += dc
                    } else if cur == seat && !line.isEmpty {
                        allFlips.append(contentsOf: line)
                        break
                    } else {
                        break
                    }
                }
            }
        }
        return allFlips
    }

    private static func hasFourInARow(cells: [Int], seat: Int) -> Bool {
        for r in 0..<6 {
            for c in 0..<7 where cells[r * 7 + c] == seat {
                let dirs = [(0, 1), (1, 0), (1, 1), (1, -1)]
                for (dr, dc) in dirs {
                    var ok = true
                    for step in 1..<4 {
                        let nr = r + dr * step, nc = c + dc * step
                        if nr < 0 || nr >= 6 || nc < 0 || nc >= 7 || cells[nr * 7 + nc] != seat {
                            ok = false; break
                        }
                    }
                    if ok { return true }
                }
            }
        }
        return false
    }

    private static func checkersMoves(cells: [Int], from: Int, seat: Int) -> [(to: Int, captured: Int?)] {
        let piece = cells[from]
        let isKing = abs(piece) == 2
        let rowDirs = isKing ? [-1, 1] : (seat == 0 ? [-1] : [1])
        let r = from / 8, c = from % 8
        var res: [(Int, Int?)] = []
        for dr in rowDirs {
            for dc in [-1, 1] {
                let nr = r + dr, nc = c + dc
                if nr >= 0 && nr < 8 && nc >= 0 && nc < 8 {
                    let target = nr * 8 + nc
                    if cells[target] == 0 {
                        res.append((target, nil))
                    } else if (seat == 0 && cells[target] < 0) || (seat == 1 && cells[target] > 0) {
                        let jr = r + 2 * dr, jc = c + 2 * dc
                        if jr >= 0 && jr < 8 && jc >= 0 && jc < 8 && cells[jr * 8 + jc] == 0 {
                            res.append((jr * 8 + jc, target))
                        }
                    }
                }
            }
        }
        return res
    }

    private static func foxAndGeeseMoves(cells: [Int], from: Int, seat: Int) -> [(to: Int, captured: Int?)] {
        let p = RoomBoardLayouts.foxCrossPoints[from]
        var res: [(Int, Int?)] = []
        for n in RoomBoardLayouts.foxCrossNeighbors(of: from) {
            let np = RoomBoardLayouts.foxCrossPoints[n]
            if seat == 0 {
                if np.y >= p.y && cells[n] == -1 {
                    res.append((n, nil))
                }
            } else {
                if cells[n] == -1 {
                    res.append((n, nil))
                } else if cells[n] == 0 {
                    let jx = np.x + (np.x - p.x)
                    let jy = np.y + (np.y - p.y)
                    if let land = RoomBoardLayouts.foxCrossIndex[GridPoint(jx, jy)], cells[land] == -1 {
                        res.append((land, n))
                    }
                }
            }
        }
        return res
    }

    private static func canLandBackgammon(cells: [Int], point: Int, seat: Int) -> Bool {
        guard point >= 0 && point < 24 else { return false }
        return seat == 0 ? cells[point] >= -1 : cells[point] <= 1
    }

    private static func canBackgammonBearOff(cells: [Int], bar: Int, seat: Int) -> Bool {
        if bar > 0 { return false }
        if seat == 0 {
            return (0..<18).allSatisfy { cells[$0] <= 0 }
        } else {
            return (6..<24).allSatisfy { cells[$0] >= 0 }
        }
    }

    private static func hasHigherBackgammonChecker(cells: [Int], from: Int, seat: Int) -> Bool {
        if seat == 0 {
            return (18..<from).contains { cells[$0] > 0 }
        } else {
            return ((from + 1)...5).contains { cells[$0] < 0 }
        }
    }

    private static func hasBackgammonLegalMoves(snapshot: RoomStateSnapshot) -> Bool {
        let seat = snapshot.currentSeat
        if (snapshot.extraData["bar\(seat)"] ?? 0) > 0 {
            return !legalTargets(in: snapshot, from: nil).isEmpty
        }
        return (0..<24).contains { !legalTargets(in: snapshot, from: $0).isEmpty }
    }

    private static func hasMorrisLegalMoves(cells: [Int], placed: Int, seat: Int) -> Bool {
        if placed < 9 { return cells.contains(-1) }
        let count = cells.filter { $0 == seat }.count
        if count == 3 { return cells.contains(-1) }
        for idx in 0..<24 where cells[idx] == seat {
            if RoomBoardLayouts.morrisAdjacency[idx].contains(where: { cells[$0] == -1 }) {
                return true
            }
        }
        return false
    }
}

public enum RoomEngineError: Error, LocalizedError, Sendable {
    case gameAlreadyFinished
    case outOfTurn
    case invalidMove(String)

    public var errorDescription: String? {
        switch self {
        case .gameAlreadyFinished: return "Game is already finished."
        case .outOfTurn: return "Wait for your turn."
        case .invalidMove(let msg): return msg
        }
    }
}
