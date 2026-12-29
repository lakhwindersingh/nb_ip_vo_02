import Foundation

/// Deterministic turn engines and heuristic/search AI opponents for RoomBoard Wave-2 games (#13–#22).
public enum RoomWave2Engines {

    // MARK: - Initial Snapshots
    public static func initialSnapshot(gameID: RoomGameID, seatCount: Int, seed: UInt64) -> RoomStateSnapshot {
        switch gameID {
        case .hnefatafl:
            // 121 cells: -1 empty, 0 Attacker (24), 1 Defender (12), 2 King (1)
            var cells = Array(repeating: -1, count: 121)
            let attackers = [
                3, 4, 5, 6, 7, 16,
                33, 44, 55, 66, 77, 56,
                43, 54, 65, 76, 87, 64,
                113, 114, 115, 116, 117, 104
            ]
            for i in attackers { cells[i] = 0 }
            let defenders = [38, 48, 49, 50, 58, 59, 61, 62, 70, 71, 72, 82]
            for i in defenders { cells[i] = 1 }
            cells[60] = 2
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: 2, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Seat 1 (Attackers) opens — surround the Golden King.", lastDice: [], boardCells: cells, extraData: [:], edgeOwners: [:])

        case .royalGameOfUr:
            // 14 cells: 0..6 Seat 0 tokens (0=reserve, 1..14=on board, 15=exited), 7..13 Seat 1 tokens
            let cells = Array(repeating: 0, count: 14)
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: 2, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Seat 1's turn — roll the 4 tetrahedral dice.", lastDice: [], boardCells: cells, extraData: ["needsRoll": 1, "urRollSequence": 0], edgeOwners: [:])

        case .senet:
            // 10 cells: 0..4 Seat 0 tokens (1,3,5,7,9), 5..9 Seat 1 tokens (2,4,6,8,10), 31=exited
            let cells = [1, 3, 5, 7, 9, 2, 4, 6, 8, 10]
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: 2, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Seat 1's turn — cast the 4 throw-sticks.", lastDice: [], boardCells: cells, extraData: ["needsRoll": 1], edgeOwners: [:])

        case .fanorona:
            // 45 cells (9x5): -1 empty, 0 Seat 0 (22), 1 Seat 1 (22)
            var cells = Array(repeating: -1, count: 45)
            for r in 0..<5 {
                for c in 0..<9 {
                    let idx = r * 9 + c
                    if idx == 22 { continue }
                    if r < 2 { cells[idx] = 1 }
                    else if r > 2 { cells[idx] = 0 }
                    else {
                        // Row 2 alternates: 1, 0, 1, 0, empty, 1, 0, 1, 0
                        if c < 4 { cells[idx] = (c % 2 == 0) ? 1 : 0 }
                        else if c > 4 { cells[idx] = ((c - 5) % 2 == 0) ? 1 : 0 }
                    }
                }
            }
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: 2, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Seat 1's turn — slide adjacent to capture by approach or withdrawal.", lastDice: [], boardCells: cells, extraData: ["nonCapturePlies": 0], edgeOwners: [:])

        case .surakarta:
            // 36 cells (6x6): -1 empty, 0 Seat 0 (rows 0-1), 1 Seat 1 (rows 4-5)
            var cells = Array(repeating: -1, count: 36)
            for i in 0..<12 { cells[i] = 0 }
            for i in 24..<36 { cells[i] = 1 }
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: 2, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Seat 1's turn — step or loop-capture around a corner.", lastDice: [], boardCells: cells, extraData: ["nonCapturePlies": 0], edgeOwners: [:])

        case .konane:
            // 64 cells (8x8) alternating 0/1, with center (3,3) and (3,4) removed to start
            var cells = Array(repeating: -1, count: 64)
            for r in 0..<8 {
                for c in 0..<8 {
                    cells[r * 8 + c] = (r + c) % 2
                }
            }
            cells[3 * 8 + 3] = -1
            cells[3 * 8 + 4] = -1
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: 2, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Seat 1 (Black) — jump orthogonally over a White stone.", lastDice: [], boardCells: cells, extraData: [:], edgeOwners: [:])

        case .seega:
            // 25 cells (5x5): -1 empty; Phase 1 places 2 per turn (placed < 24), Phase 2 slides
            let cells = Array(repeating: -1, count: 25)
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: 2, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Phase 1: Seat 1 drops 2 pieces (center square stays open).", lastDice: [], boardCells: cells, extraData: ["placed": 0, "subDrop": 0, "nonCapturePlies": 0], edgeOwners: [:])

        case .goNine:
            // 81 cells (9x9): -1 empty, 0 Black, 1 White
            let cells = Array(repeating: -1, count: 81)
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: 2, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Seat 1 (Black) — place a stone on any intersection.", lastDice: [], boardCells: cells, extraData: ["passes": 0, "cap0": 0, "cap1": 0, "koCell": -1], edgeOwners: [:])

        case .dominoes:
            // 28 cells: -1 boneyard, 0..3 in seat hand, 100+order in chain
            var order = Array(0..<28)
            var state = seed == 0 ? 1 : seed
            for i in stride(from: order.count - 1, through: 1, by: -1) {
                state = state &* 6364136223846793005 &+ 1442695040888963407
                let j = Int(state % UInt64(i + 1))
                order.swapAt(i, j)
            }
            var cells = Array(repeating: -1, count: 28)
            let handSize = seatCount == 2 ? 7 : 5
            var cursor = 0
            for seat in 0..<seatCount {
                for _ in 0..<handSize {
                    cells[order[cursor]] = seat
                    cursor += 1
                }
            }
            var extra: [String: Int] = ["leftEnd": -1, "rightEnd": -1, "chainCount": 0, "passes": 0]
            for s in 0..<seatCount { extra["score\(s)"] = 0 }
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: seatCount, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Seat 1's turn — play any domino to open the chain.", lastDice: [], boardCells: cells, extraData: extra, edgeOwners: [:])

        case .yacht:
            // boardCells: seatCount * 12 categories (-1 = unused, 0..50 = scored)
            let cells = Array(repeating: -1, count: seatCount * 12)
            let extra: [String: Int] = [
                "rollsUsed": 0, "round": 1,
                "hold0": 0, "hold1": 0, "hold2": 0, "hold3": 0, "hold4": 0
            ]
            return RoomStateSnapshot(gameID: gameID, seed: seed, seatCount: seatCount, currentSeat: 0, turnSequence: 0, winnerSeat: nil, statusMessage: "Round 1 • Seat 1's turn — tap Roll Dice.", lastDice: [1, 2, 3, 4, 5], boardCells: cells, extraData: extra, edgeOwners: [:])

        default:
            return RoomRulesEngine.initialSnapshot(gameID: .reversi, seatCount: 2, seed: seed)
        }
    }

    // MARK: - Snapshot Validation
    public static func isValidSnapshot(_ snapshot: RoomStateSnapshot) -> Bool {
        switch snapshot.gameID {
        case .hnefatafl:
            return snapshot.seatCount == 2 && snapshot.boardCells.count == 121 && snapshot.boardCells.allSatisfy { (-1...2).contains($0) }
        case .royalGameOfUr:
            guard snapshot.seatCount == 2,
                  snapshot.boardCells.count == 14,
                  snapshot.boardCells.allSatisfy({ (0...15).contains($0) }),
                  (snapshot.extraData["urRollSequence"] ?? 0) >= 0 else { return false }
            let faceKeys = (0..<4).map { "urDieFace\($0)" }
            let faces = faceKeys.compactMap { snapshot.extraData[$0] }
            guard faces.isEmpty || (faces.count == 4 && faces.allSatisfy({ (0...1).contains($0) })) else { return false }
            if !faces.isEmpty {
                guard let roll = snapshot.lastDice.first, faces.reduce(0, +) == roll else { return false }
            }
            return true
        case .senet:
            return snapshot.seatCount == 2 && snapshot.boardCells.count == 10 && snapshot.boardCells.allSatisfy { (1...31).contains($0) }
        case .fanorona:
            return snapshot.seatCount == 2 && snapshot.boardCells.count == 45 && snapshot.boardCells.allSatisfy { (-1...1).contains($0) }
        case .surakarta:
            return snapshot.seatCount == 2 && snapshot.boardCells.count == 36 && snapshot.boardCells.allSatisfy { (-1...1).contains($0) }
        case .konane:
            return snapshot.seatCount == 2 && snapshot.boardCells.count == 64 && snapshot.boardCells.allSatisfy { (-1...1).contains($0) }
        case .seega:
            return snapshot.seatCount == 2 && snapshot.boardCells.count == 25 && snapshot.boardCells.allSatisfy { (-1...1).contains($0) }
        case .goNine:
            return snapshot.seatCount == 2 && snapshot.boardCells.count == 81 && snapshot.boardCells.allSatisfy { (-1...1).contains($0) }
        case .dominoes:
            return snapshot.boardCells.count == 28 && snapshot.boardCells.allSatisfy { (-1...150).contains($0) }
        case .yacht:
            return snapshot.boardCells.count == snapshot.seatCount * 12 && snapshot.boardCells.allSatisfy { (-1...50).contains($0) }
        default:
            return false
        }
    }

    // MARK: - Legal Targets
    public static func legalTargets(in snapshot: RoomStateSnapshot, from: Int?) -> Set<Int> {
        guard !snapshot.isFinished else { return [] }
        switch snapshot.gameID {
        case .hnefatafl:
            guard let from, snapshot.boardCells.indices.contains(from) else { return [] }
            let val = snapshot.boardCells[from]
            let isKing = (val == 2 && snapshot.currentSeat == 1)
            let isFriendly = (snapshot.currentSeat == 0 && val == 0) || (snapshot.currentSeat == 1 && (val == 1 || val == 2))
            guard isFriendly else { return [] }
            var res = Set<Int>()
            let r0 = from / 11, c0 = from % 11
            for (dr, dc) in [(-1, 0), (1, 0), (0, -1), (0, 1)] {
                var r = r0 + dr, c = c0 + dc
                while r >= 0 && r < 11 && c >= 0 && c < 11 {
                    let idx = r * 11 + c
                    if snapshot.boardCells[idx] != -1 { break }
                    if isKing || !RoomBoardLayouts.hnefataflThrones.contains(idx) {
                        res.insert(idx)
                    }
                    r += dr; c += dc
                }
            }
            return res

        case .royalGameOfUr:
            guard (snapshot.extraData["needsRoll"] ?? 1) == 0, let roll = snapshot.lastDice.first, roll > 0 else { return [] }
            let base = snapshot.currentSeat * 7
            let own = Set((0..<7).map { snapshot.boardCells[base + $0] }.filter { $0 > 0 && $0 < 15 })
            let oppBase = (1 - snapshot.currentSeat) * 7
            let oppPositions = Set((0..<7).map { snapshot.boardCells[oppBase + $0] }.filter { $0 >= 5 && $0 <= 12 })
            var res = Set<Int>()
            for t in 0..<7 {
                let pos = snapshot.boardCells[base + t]
                if pos >= 15 { continue }
                let dest = pos + roll
                if dest > 15 { continue }
                if dest < 15 && own.contains(dest) { continue }
                if dest == 8 && oppPositions.contains(8) { continue } // central Rosette is safe
                res.insert(t)
            }
            return res

        case .senet:
            guard (snapshot.extraData["needsRoll"] ?? 1) == 0, let roll = snapshot.lastDice.first, roll > 0 else { return [] }
            let base = snapshot.currentSeat * 5
            var res = Set<Int>()
            for t in 0..<5 {
                let pos = snapshot.boardCells[base + t]
                if pos > 30 { continue }
                if senetMoveDestination(snapshot: snapshot, tokenIndex: t, roll: roll, forward: true) != nil {
                    res.insert(t)
                }
            }
            if res.isEmpty {
                for t in 0..<5 where snapshot.boardCells[base + t] <= 30 {
                    if senetMoveDestination(snapshot: snapshot, tokenIndex: t, roll: roll, forward: false) != nil {
                        res.insert(t)
                    }
                }
            }
            return res

        case .fanorona:
            let mustCapture = fanoronaHasAnyCapture(snapshot: snapshot, seat: snapshot.currentSeat)
            guard let from, snapshot.boardCells.indices.contains(from), snapshot.boardCells[from] == snapshot.currentSeat else { return [] }
            var res = Set<Int>()
            for n in RoomBoardLayouts.fanoronaNeighbors(of: from) where snapshot.boardCells[n] == -1 {
                if !mustCapture || !fanoronaCaptures(snapshot: snapshot, from: from, to: n, seat: snapshot.currentSeat).isEmpty {
                    res.insert(n)
                }
            }
            return res

        case .surakarta:
            guard let from, snapshot.boardCells.indices.contains(from), snapshot.boardCells[from] == snapshot.currentSeat else { return [] }
            var res = Set<Int>()
            let r = from / 6, c = from % 6
            for dr in -1...1 {
                for dc in -1...1 where !(dr == 0 && dc == 0) {
                    let nr = r + dr, nc = c + dc
                    if nr >= 0 && nr < 6 && nc >= 0 && nc < 6 && snapshot.boardCells[nr * 6 + nc] == -1 {
                        res.insert(nr * 6 + nc)
                    }
                }
            }
            for target in surakartaLoopCaptures(snapshot: snapshot, from: from, seat: snapshot.currentSeat) {
                res.insert(target)
            }
            return res

        case .konane:
            guard let from, snapshot.boardCells.indices.contains(from), snapshot.boardCells[from] == snapshot.currentSeat else { return [] }
            var res = Set<Int>()
            let r = from / 8, c = from % 8
            for (dr, dc) in [(-1, 0), (1, 0), (0, -1), (0, 1)] {
                let mr = r + dr, mc = c + dc
                let jr = r + 2 * dr, jc = c + 2 * dc
                if jr >= 0 && jr < 8 && jc >= 0 && jc < 8 {
                    let mid = mr * 8 + mc, dst = jr * 8 + jc
                    if snapshot.boardCells[mid] == (1 - snapshot.currentSeat) && snapshot.boardCells[dst] == -1 {
                        res.insert(dst)
                    }
                }
            }
            return res

        case .seega:
            let placed = snapshot.extraData["placed"] ?? 0
            if placed < 24 {
                return Set((0..<25).filter { $0 != 12 && snapshot.boardCells[$0] == -1 })
            }
            guard let from, snapshot.boardCells.indices.contains(from), snapshot.boardCells[from] == snapshot.currentSeat else { return [] }
            var res = Set<Int>()
            let r = from / 5, c = from % 5
            for (dr, dc) in [(-1, 0), (1, 0), (0, -1), (0, 1)] {
                let nr = r + dr, nc = c + dc
                if nr >= 0 && nr < 5 && nc >= 0 && nc < 5 && snapshot.boardCells[nr * 5 + nc] == -1 {
                    res.insert(nr * 5 + nc)
                }
            }
            return res

        case .goNine:
            let koCell = snapshot.extraData["koCell"] ?? -1
            return Set((0..<81).filter { idx in
                guard snapshot.boardCells[idx] == -1 && idx != koCell else { return false }
                return goSimulatePlace(cells: snapshot.boardCells, at: idx, seat: snapshot.currentSeat) != nil
            })

        default:
            return []
        }
    }

    // MARK: - Apply Move
    public static func applyMove(_ move: RoomMove, to snapshot: RoomStateSnapshot) -> Result<RoomStateSnapshot, RoomEngineError> {
        switch snapshot.gameID {
        case .hnefatafl:
            guard let from = move.from, let to = move.to, legalTargets(in: snapshot, from: from).contains(to) else {
                return .failure(.invalidMove("Select a piece and slide orthogonally to an open square."))
            }
            var next = snapshot
            let moving = next.boardCells[from]
            next.boardCells[from] = -1
            next.boardCells[to] = moving

            if moving == 2 && RoomBoardLayouts.hnefataflCorners.contains(to) {
                next.winnerSeat = 1
                next.statusMessage = "The Viking King escaped to a corner throne! Defenders (Seat 2) win!"
                return .success(next)
            }

            // Custodian captures around `to`
            let tr = to / 11, tc = to % 11
            var captured = 0
            for (dr, dc) in [(-1, 0), (1, 0), (0, -1), (0, 1)] {
                let ar = tr + dr, ac = tc + dc
                let br = tr + 2 * dr, bc = tc + 2 * dc
                guard ar >= 0 && ar < 11 && ac >= 0 && ac < 11,
                      br >= 0 && br < 11 && bc >= 0 && bc < 11 else { continue }
                let adj = ar * 11 + ac
                let beyond = br * 11 + bc
                let adjVal = next.boardCells[adj]
                let beyondVal = next.boardCells[beyond]
                let isBeyondFriendlyOrThrone =
                    (snapshot.currentSeat == 0 && beyondVal == 0) ||
                    (snapshot.currentSeat == 1 && (beyondVal == 1 || beyondVal == 2)) ||
                    (RoomBoardLayouts.hnefataflThrones.contains(beyond) && beyondVal == -1)

                if snapshot.currentSeat == 0 && adjVal == 1 && isBeyondFriendlyOrThrone {
                    next.boardCells[adj] = -1; captured += 1
                } else if snapshot.currentSeat == 1 && adjVal == 0 && isBeyondFriendlyOrThrone {
                    next.boardCells[adj] = -1; captured += 1
                }
            }

            // Check 4-side King capture
            if let kingPos = next.boardCells.firstIndex(of: 2) {
                let kr = kingPos / 11, kc = kingPos % 11
                let surrounded = [(-1, 0), (1, 0), (0, -1), (0, 1)].allSatisfy { dr, dc in
                    let nr = kr + dr, nc = kc + dc
                    guard nr >= 0 && nr < 11 && nc >= 0 && nc < 11 else { return false }
                    let nIdx = nr * 11 + nc
                    return next.boardCells[nIdx] == 0 || (nIdx == RoomBoardLayouts.hnefataflCenter && next.boardCells[nIdx] == -1)
                }
                if surrounded {
                    next.boardCells[kingPos] = -1
                    next.winnerSeat = 0
                    next.statusMessage = "The Viking King is surrounded on 4 sides! Attackers (Seat 1) win!"
                    return .success(next)
                }
            }

            next.currentSeat = 1 - snapshot.currentSeat
            if !hasAnyMove(in: next) {
                next.winnerSeat = 1 - next.currentSeat
                next.statusMessage = "Seat \(next.currentSeat + 1) has no legal moves! Seat \(next.winnerSeat! + 1) wins!"
                return .success(next)
            }
            next.statusMessage = captured > 0
                ? "Seat \(snapshot.currentSeat + 1) captured \(captured) piece(s)! Seat \(next.currentSeat + 1)'s turn."
                : "Seat \(next.currentSeat + 1)'s turn."
            return .success(next)

        case .royalGameOfUr:
            var next = snapshot
            if (snapshot.extraData["needsRoll"] ?? 1) == 1 {
                guard move.diceRoll == nil else {
                    return .failure(.invalidMove("Ur dice are rolled by the game; do not submit a roll total."))
                }
                let faces = (0..<4).map { _ in Int.random(in: 0...1) }
                let total = faces.reduce(0, +)
                next.lastDice = [total]
                for (index, face) in faces.enumerated() {
                    next.extraData["urDieFace\(index)"] = face
                }
                let rollSequence = snapshot.extraData["urRollSequence"] ?? 0
                next.extraData["urRollSequence"] = rollSequence == Int.max ? 1 : max(0, rollSequence) + 1
                if total == 0 {
                    next.currentSeat = 1 - snapshot.currentSeat
                    next.extraData["needsRoll"] = 1
                    next.statusMessage = "Seat \(snapshot.currentSeat + 1) rolled 0 — turn passes to Seat \(next.currentSeat + 1)."
                    return .success(next)
                }
                next.extraData["needsRoll"] = 0
                if legalTargets(in: next, from: nil).isEmpty {
                    next.currentSeat = 1 - snapshot.currentSeat
                    next.extraData["needsRoll"] = 1
                    next.statusMessage = "Seat \(snapshot.currentSeat + 1) rolled \(total) with no legal moves — Seat \(next.currentSeat + 1)'s turn."
                } else {
                    next.statusMessage = "Seat \(snapshot.currentSeat + 1) rolled \(total) — tap a token to advance."
                }
                return .success(next)
            }

            guard let token = move.to, legalTargets(in: snapshot, from: nil).contains(token) else {
                return .failure(.invalidMove("Select a highlighted token to move."))
            }
            let roll = snapshot.lastDice.first ?? 1
            let base = snapshot.currentSeat * 7
            let dest = next.boardCells[base + token] + roll
            next.boardCells[base + token] = dest
            next.extraData["needsRoll"] = 1

            let oppBase = (1 - snapshot.currentSeat) * 7
            var captured = false
            if dest >= 5 && dest <= 12 && dest != 8 {
                for ot in 0..<7 where next.boardCells[oppBase + ot] == dest {
                    next.boardCells[oppBase + ot] = 0
                    captured = true
                }
            }
            if (0..<7).allSatisfy({ next.boardCells[base + $0] >= 15 }) {
                next.winnerSeat = snapshot.currentSeat
                next.statusMessage = "Seat \(snapshot.currentSeat + 1) bore off all 7 tokens! Victory!"
                return .success(next)
            }
            if RoomBoardLayouts.urRosettes.contains(dest) {
                next.statusMessage = "Rosette! Seat \(snapshot.currentSeat + 1) earns a bonus roll!"
            } else {
                next.currentSeat = 1 - snapshot.currentSeat
                next.statusMessage = captured
                    ? "Captured an opponent token! Seat \(next.currentSeat + 1)'s turn."
                    : "Seat \(next.currentSeat + 1)'s turn — roll the 4 dice."
            }
            return .success(next)

        case .senet:
            var next = snapshot
            if (snapshot.extraData["needsRoll"] ?? 1) == 1 {
                let sticks = (0..<4).map { _ in Int.random(in: 0...1) }.reduce(0, +)
                let total = move.diceRoll ?? (sticks == 0 ? 5 : sticks)
                next.lastDice = [total]
                next.extraData["needsRoll"] = 0
                if legalTargets(in: next, from: nil).isEmpty {
                    next.currentSeat = 1 - snapshot.currentSeat
                    next.extraData["needsRoll"] = 1
                    next.statusMessage = "Seat \(snapshot.currentSeat + 1) rolled \(total) with no legal moves — Seat \(next.currentSeat + 1)'s turn."
                } else {
                    next.statusMessage = "Seat \(snapshot.currentSeat + 1) rolled \(total) — tap a token to move."
                }
                return .success(next)
            }

            guard let token = move.to, legalTargets(in: snapshot, from: nil).contains(token) else {
                return .failure(.invalidMove("Select a legal Senet token."))
            }
            let roll = snapshot.lastDice.first ?? 1
            let base = snapshot.currentSeat * 5
            let origin = next.boardCells[base + token]
            let dest = senetMoveDestination(snapshot: snapshot, tokenIndex: token, roll: roll, forward: true)
                ?? senetMoveDestination(snapshot: snapshot, tokenIndex: token, roll: roll, forward: false)
                ?? origin

            var finalDest = dest
            if finalDest == RoomBoardLayouts.senetWater {
                let occupied = Set(next.boardCells.filter { $0 <= 30 })
                var rebirth = RoomBoardLayouts.senetRebirth
                while rebirth > 1 && occupied.contains(rebirth) { rebirth -= 1 }
                finalDest = rebirth
            } else if finalDest <= 30 {
                let oppBase = (1 - snapshot.currentSeat) * 5
                for ot in 0..<5 where next.boardCells[oppBase + ot] == finalDest {
                    next.boardCells[oppBase + ot] = origin
                }
            }

            next.boardCells[base + token] = finalDest
            next.extraData["needsRoll"] = 1

            if (0..<5).allSatisfy({ next.boardCells[base + $0] > 30 }) {
                next.winnerSeat = snapshot.currentSeat
                next.statusMessage = "Seat \(snapshot.currentSeat + 1) exited all 5 tokens! Victory!"
                return .success(next)
            }
            if [1, 4, 5].contains(roll) {
                next.statusMessage = "Bonus throw (\(roll))! Seat \(snapshot.currentSeat + 1) rolls again."
            } else {
                next.currentSeat = 1 - snapshot.currentSeat
                next.statusMessage = "Seat \(next.currentSeat + 1)'s turn — cast the 4 throw-sticks."
            }
            return .success(next)

        case .fanorona:
            guard let from = move.from, let to = move.to, legalTargets(in: snapshot, from: from).contains(to) else {
                return .failure(.invalidMove("Slide along a line to an empty adjacent intersection."))
            }
            var next = snapshot
            next.boardCells[from] = -1
            next.boardCells[to] = snapshot.currentSeat
            let capturedSet = fanoronaCaptures(snapshot: snapshot, from: from, to: to, seat: snapshot.currentSeat)
            for idx in capturedSet { next.boardCells[idx] = -1 }

            if !next.boardCells.contains(1 - snapshot.currentSeat) {
                next.winnerSeat = snapshot.currentSeat
                next.statusMessage = "Seat \(snapshot.currentSeat + 1) captured all opposing stones! Victory!"
                return .success(next)
            }
            let plies = capturedSet.isEmpty ? ((snapshot.extraData["nonCapturePlies"] ?? 0) + 1) : 0
            next.extraData["nonCapturePlies"] = plies
            if plies >= 40 {
                next.isDraw = true
                next.statusMessage = "40 non-capture plies reached — Draw."
                return .success(next)
            }
            next.currentSeat = 1 - snapshot.currentSeat
            if !hasAnyMove(in: next) {
                next.winnerSeat = snapshot.currentSeat
                next.statusMessage = "Seat \(next.currentSeat + 1) has no legal moves! Seat \(snapshot.currentSeat + 1) wins!"
                return .success(next)
            }
            next.statusMessage = capturedSet.isEmpty
                ? "Seat \(next.currentSeat + 1)'s turn."
                : "Captured \(capturedSet.count) stone(s)! Seat \(next.currentSeat + 1)'s turn."
            return .success(next)

        case .surakarta:
            guard let from = move.from, let to = move.to, legalTargets(in: snapshot, from: from).contains(to) else {
                return .failure(.invalidMove("Step 1 space or capture via a corner loop."))
            }
            var next = snapshot
            let didCapture = next.boardCells[to] == (1 - snapshot.currentSeat)
            next.boardCells[from] = -1
            next.boardCells[to] = snapshot.currentSeat

            let c0 = next.boardCells.filter { $0 == 0 }.count
            let c1 = next.boardCells.filter { $0 == 1 }.count
            if c0 == 0 || c1 == 0 {
                next.winnerSeat = c0 == 0 ? 1 : 0
                next.statusMessage = "All opponent pebbles captured! Seat \(next.winnerSeat! + 1) wins!"
                return .success(next)
            }
            let plies = didCapture ? 0 : ((snapshot.extraData["nonCapturePlies"] ?? 0) + 1)
            next.extraData["nonCapturePlies"] = plies
            if plies >= 30 {
                if c0 == c1 {
                    next.isDraw = true
                    next.statusMessage = "30 non-capture plies with \(c0)–\(c1) pebbles — Draw."
                } else {
                    next.winnerSeat = c0 > c1 ? 0 : 1
                    next.statusMessage = "30-ply limit reached! Seat \(next.winnerSeat! + 1) wins \(max(c0, c1))–\(min(c0, c1))."
                }
                return .success(next)
            }
            next.currentSeat = 1 - snapshot.currentSeat
            next.statusMessage = didCapture
                ? "Loop capture! Seat \(next.currentSeat + 1)'s turn."
                : "Seat \(next.currentSeat + 1)'s turn."
            return .success(next)

        case .konane:
            guard let from = move.from, let to = move.to, legalTargets(in: snapshot, from: from).contains(to) else {
                return .failure(.invalidMove("Jump orthogonally over an adjacent enemy stone."))
            }
            var next = snapshot
            let mid = (from + to) / 2
            next.boardCells[from] = -1
            next.boardCells[mid] = -1
            next.boardCells[to] = snapshot.currentSeat
            next.currentSeat = 1 - snapshot.currentSeat
            if !hasAnyMove(in: next) {
                next.winnerSeat = snapshot.currentSeat
                next.statusMessage = "Seat \(next.currentSeat + 1) has no legal jumps! Seat \(snapshot.currentSeat + 1) wins!"
                return .success(next)
            }
            next.statusMessage = "Seat \(next.currentSeat + 1)'s turn — jump orthogonally."
            return .success(next)

        case .seega:
            var next = snapshot
            let placed = snapshot.extraData["placed"] ?? 0
            if placed < 24 {
                guard let to = move.to, to != 12, (0..<25).contains(to), next.boardCells[to] == -1 else {
                    return .failure(.invalidMove("Drop a piece on any empty non-center square."))
                }
                next.boardCells[to] = snapshot.currentSeat
                    let newPlaced = placed + 1
                next.extraData["placed"] = newPlaced
                let subDrop = (snapshot.extraData["subDrop"] ?? 0) + 1
                if newPlaced == 24 {
                    next.currentSeat = 1
                    next.extraData["subDrop"] = 0
                    next.statusMessage = "All 24 pieces placed! Seat 2 opens Phase 2."
                } else if subDrop >= 2 {
                    next.currentSeat = 1 - snapshot.currentSeat
                    next.extraData["subDrop"] = 0
                    next.statusMessage = "Seat \(next.currentSeat + 1): Drop 2 pieces."
                } else {
                    next.extraData["subDrop"] = subDrop
                    next.statusMessage = "Seat \(snapshot.currentSeat + 1): Drop 1 more piece."
                }
                return .success(next)
            }

            guard let from = move.from, let to = move.to, legalTargets(in: snapshot, from: from).contains(to) else {
                return .failure(.invalidMove("Slide 1 square orthogonally to an empty cell."))
            }
            next.boardCells[from] = -1
            next.boardCells[to] = snapshot.currentSeat
            let tr = to / 5, tc = to % 5
            var captured = 0
            for (dr, dc) in [(-1, 0), (1, 0), (0, -1), (0, 1)] {
                let ar = tr + dr, ac = tc + dc
                let br = tr + 2 * dr, bc = tc + 2 * dc
                guard ar >= 0 && ar < 5 && ac >= 0 && ac < 5,
                      br >= 0 && br < 5 && bc >= 0 && bc < 5 else { continue }
                let adj = ar * 5 + ac, beyond = br * 5 + bc
                if adj != 12 && next.boardCells[adj] == (1 - snapshot.currentSeat) && next.boardCells[beyond] == snapshot.currentSeat {
                    next.boardCells[adj] = -1
                    captured += 1
                }
            }
            let oppCount = next.boardCells.filter { $0 == (1 - snapshot.currentSeat) }.count
            if oppCount <= 1 {
                next.winnerSeat = snapshot.currentSeat
                next.statusMessage = "Opponent reduced to \(oppCount) piece! Seat \(snapshot.currentSeat + 1) wins!"
                return .success(next)
            }
            let plies = captured > 0 ? 0 : ((snapshot.extraData["nonCapturePlies"] ?? 0) + 1)
            next.extraData["nonCapturePlies"] = plies
            if plies >= 30 {
                next.isDraw = true
                next.statusMessage = "30 non-capture plies — Draw."
                return .success(next)
            }
            next.currentSeat = 1 - snapshot.currentSeat
            if !hasAnyMove(in: next) {
                next.currentSeat = snapshot.currentSeat
                next.statusMessage = "Opponent blocked — Seat \(snapshot.currentSeat + 1) moves again."
            } else {
                next.statusMessage = captured > 0 ? "Sandwiched \(captured) piece(s)! Seat \(next.currentSeat + 1)'s turn." : "Seat \(next.currentSeat + 1)'s turn."
            }
            return .success(next)

        case .goNine:
            var next = snapshot
            if move.edgeKey == "PASS" {
                let passes = (snapshot.extraData["passes"] ?? 0) + 1
                next.extraData["passes"] = passes
                next.extraData["koCell"] = -1
                if passes >= 2 {
                    let (bScore, wScore) = goAreaScores(cells: next.boardCells)
                    let winner = Double(bScore) > Double(wScore) + 6.5 ? 0 : 1
                    next.winnerSeat = winner
                    next.statusMessage = "Both passed! Area score — Black: \(bScore), White: \(wScore) + 6.5 komi. Seat \(winner + 1) wins!"
                    return .success(next)
                }
                next.currentSeat = 1 - snapshot.currentSeat
                next.statusMessage = "Seat \(snapshot.currentSeat + 1) passed. Seat \(next.currentSeat + 1)'s turn."
                return .success(next)
            }

            guard let to = move.to, legalTargets(in: snapshot, from: nil).contains(to),
                  let sim = goSimulatePlace(cells: snapshot.boardCells, at: to, seat: snapshot.currentSeat) else {
                return .failure(.invalidMove("Illegal Go intersection (occupied, suicide, or Ko)."))
            }
            next.boardCells = sim.cells
            next.extraData["passes"] = 0
            next.extraData["koCell"] = sim.koCell
            next.extraData["cap\(snapshot.currentSeat)"] = (snapshot.extraData["cap\(snapshot.currentSeat)"] ?? 0) + sim.capturedCount
            next.currentSeat = 1 - snapshot.currentSeat
            next.statusMessage = sim.capturedCount > 0
                ? "Captured \(sim.capturedCount) stone(s)! Seat \(next.currentSeat + 1)'s turn."
                : "Seat \(next.currentSeat + 1)'s turn."
            return .success(next)

        case .dominoes:
            var next = snapshot
            let key = move.edgeKey ?? ""
            if key == "DRAW" {
                guard let boneyardIdx = next.boardCells.firstIndex(of: -1) else {
                    return .failure(.invalidMove("Boneyard is empty."))
                }
                next.boardCells[boneyardIdx] = snapshot.currentSeat
                next.extraData["passes"] = 0
                next.statusMessage = "Seat \(snapshot.currentSeat + 1) drew a tile from the Boneyard."
                return .success(next)
            }
            if key == "PASS" {
                let passes = (snapshot.extraData["passes"] ?? 0) + 1
                next.extraData["passes"] = passes
                if passes >= snapshot.seatCount {
                    // Blocked board: lowest pip sum wins
                    var bestSeat = 0
                    var bestPips = Int.max
                    for s in 0..<snapshot.seatCount {
                        let pips = dominoHandPips(cells: next.boardCells, seat: s)
                        if pips < bestPips { bestPips = pips; bestSeat = s }
                    }
                    next.winnerSeat = bestSeat
                    next.statusMessage = "Board locked! Seat \(bestSeat + 1) wins with lowest pips (\(bestPips))."
                    return .success(next)
                }
                next.currentSeat = (snapshot.currentSeat + 1) % snapshot.seatCount
                next.statusMessage = "Seat \(snapshot.currentSeat + 1) passed. Seat \(next.currentSeat + 1)'s turn."
                return .success(next)
            }

            let parts = key.split(separator: ":")
            guard parts.count == 2, let tileIdx = Int(parts[1]),
                  (0..<28).contains(tileIdx),
                  next.boardCells[tileIdx] == snapshot.currentSeat else {
                return .failure(.invalidMove("Select a matching domino from your rack."))
            }
            let tile = RoomBoardLayouts.dominoDoubleSixTiles[tileIdx]
            let chainCount = snapshot.extraData["chainCount"] ?? 0
            var left = snapshot.extraData["leftEnd"] ?? -1
            var right = snapshot.extraData["rightEnd"] ?? -1
            if chainCount == 0 {
                left = tile.0; right = tile.1
            } else if parts[0] == "L" {
                if tile.0 == left { left = tile.1 }
                else if tile.1 == left { left = tile.0 }
                else { return .failure(.invalidMove("Tile does not match left open end \(left).")) }
            } else {
                if tile.0 == right { right = tile.1 }
                else if tile.1 == right { right = tile.0 }
                else { return .failure(.invalidMove("Tile does not match right open end \(right).")) }
            }

            next.boardCells[tileIdx] = 100 + chainCount
            next.extraData["leftEnd"] = left
            next.extraData["rightEnd"] = right
            next.extraData["chainCount"] = chainCount + 1
            next.extraData["passes"] = 0

            let endSum = left + right
            if endSum > 0 && endSum % 5 == 0 {
                next.extraData["score\(snapshot.currentSeat)"] = (next.extraData["score\(snapshot.currentSeat)"] ?? 0) + endSum
            }
            if !next.boardCells.contains(snapshot.currentSeat) {
                next.winnerSeat = snapshot.currentSeat
                next.statusMessage = "Domino! Seat \(snapshot.currentSeat + 1) emptied their rack and wins!"
                return .success(next)
            }
            next.currentSeat = (snapshot.currentSeat + 1) % snapshot.seatCount
            next.statusMessage = "Open ends: [\(left) | \(right)] • Seat \(next.currentSeat + 1)'s turn."
            return .success(next)

        case .yacht:
            var next = snapshot
            let rollsUsed = snapshot.extraData["rollsUsed"] ?? 0
            if let key = move.edgeKey, key.hasPrefix("HOLD:"), let dieIdx = Int(key.dropFirst(5)), (0..<5).contains(dieIdx) {
                guard rollsUsed > 0 && rollsUsed < 3 else {
                    return .failure(.invalidMove("Roll first before holding dice."))
                }
                let cur = next.extraData["hold\(dieIdx)"] ?? 0
                next.extraData["hold\(dieIdx)"] = cur == 0 ? 1 : 0
                return .success(next)
            }
            if let key = move.edgeKey, key.hasPrefix("SCORE:"), let catIdx = Int(key.dropFirst(6)), (0..<12).contains(catIdx) {
                guard rollsUsed > 0 else { return .failure(.invalidMove("Roll the dice at least once before scoring.")) }
                let cellIdx = snapshot.currentSeat * 12 + catIdx
                guard next.boardCells[cellIdx] == -1 else { return .failure(.invalidMove("Category already scored.")) }
                let pts = yachtCategoryScore(dice: next.lastDice, category: catIdx)
                next.boardCells[cellIdx] = pts
                for d in 0..<5 { next.extraData["hold\(d)"] = 0 }
                next.extraData["rollsUsed"] = 0

                let nextSeat = (snapshot.currentSeat + 1) % snapshot.seatCount
                let nextRound = nextSeat == 0 ? ((snapshot.extraData["round"] ?? 1) + 1) : (snapshot.extraData["round"] ?? 1)
                next.extraData["round"] = nextRound

                if nextRound > 12 {
                    let totals = (0..<snapshot.seatCount).map { s in
                        (0..<12).reduce(0) { $0 + max(0, next.boardCells[s * 12 + $1]) }
                    }
                    let maxTotal = totals.max() ?? 0
                    let winners = totals.indices.filter { totals[$0] == maxTotal }
                    if winners.count > 1 {
                        next.isDraw = true
                        next.statusMessage = "12 rounds complete! Tied at \(maxTotal) points — Draw."
                    } else {
                        next.winnerSeat = winners[0]
                        next.statusMessage = "12 rounds complete! Seat \(winners[0] + 1) wins with \(maxTotal) points!"
                    }
                    return .success(next)
                }
                next.currentSeat = nextSeat
                next.statusMessage = "Scored \(pts) pts! Round \(nextRound) • Seat \(nextSeat + 1)'s turn."
                return .success(next)
            }

            // Otherwise roll dice
            guard rollsUsed < 3 else { return .failure(.invalidMove("No rerolls left — pick a scorecard category.")) }
            var newDice = next.lastDice.count == 5 ? next.lastDice : [1, 2, 3, 4, 5]
            for d in 0..<5 where (next.extraData["hold\(d)"] ?? 0) == 0 {
                newDice[d] = Int.random(in: 1...6)
            }
            next.lastDice = newDice
            next.extraData["rollsUsed"] = rollsUsed + 1
            next.statusMessage = "Roll \(rollsUsed + 1)/3: \(newDice.map(String.init).joined(separator: "-")) — hold dice or pick a category."
            return .success(next)

        default:
            return .failure(.invalidMove("Unsupported game."))
        }
    }

    // MARK: - AI Opponent Engines
    public static func pickAIMove(for snapshot: RoomStateSnapshot) -> RoomMove? {
        guard !snapshot.isFinished else { return nil }
        let seat = snapshot.currentSeat
        let seq = snapshot.turnSequence + 1

        switch snapshot.gameID {
        case .hnefatafl:
            var candidates: [(RoomMove, Int)] = []
            for idx in 0..<121 {
                let val = snapshot.boardCells[idx]
                let isOwn = (seat == 0 && val == 0) || (seat == 1 && (val == 1 || val == 2))
                guard isOwn else { continue }
                for to in legalTargets(in: snapshot, from: idx) {
                    let mv = RoomMove(seat: seat, from: idx, to: to, sequence: seq)
                    guard case .success(let sim) = applyMove(mv, to: snapshot) else { continue }
                    if sim.winnerSeat == seat { return mv }
                    var score = 0
                    if seat == 1, let k = sim.boardCells.firstIndex(of: 2) {
                        let kr = k / 11, kc = k % 11
                        let dist = min(kr + kc, kr + (10 - kc), (10 - kr) + kc, (10 - kr) + (10 - kc))
                        score += (20 - dist) * 6
                    } else if seat == 0, let k = sim.boardCells.firstIndex(of: 2) {
                        let kr = k / 11, kc = k % 11
                        let adjAtk = [(-1,0),(1,0),(0,-1),(0,1)].filter {
                            let nr = kr + $0.0, nc = kc + $0.1
                            return nr >= 0 && nr < 11 && nc >= 0 && nc < 11 && sim.boardCells[nr * 11 + nc] == 0
                        }.count
                        score += adjAtk * 25
                    }
                    let oppCount = sim.boardCells.filter { $0 == (1 - seat) }.count
                    score -= oppCount * 12
                    candidates.append((mv, score))
                }
            }
            return candidates.max(by: { $0.1 < $1.1 })?.0

        case .royalGameOfUr:
            if (snapshot.extraData["needsRoll"] ?? 1) == 1 {
                return RoomMove(seat: seat, sequence: seq)
            }
            let roll = snapshot.lastDice.first ?? 1
            let base = seat * 7
            let oppBase = (1 - seat) * 7
            let oppSet = Set((0..<7).map { snapshot.boardCells[oppBase + $0] }.filter { $0 >= 5 && $0 <= 12 })
            return legalTargets(in: snapshot, from: nil).max { a, b in
                let da = snapshot.boardCells[base + a] + roll
                let db = snapshot.boardCells[base + b] + roll
                let sa = (RoomBoardLayouts.urRosettes.contains(da) ? 45 : 0) + (oppSet.contains(da) ? 55 : 0) + da
                let sb = (RoomBoardLayouts.urRosettes.contains(db) ? 45 : 0) + (oppSet.contains(db) ? 55 : 0) + db
                return sa < sb
            }.map { RoomMove(seat: seat, to: $0, sequence: seq) }

        case .senet:
            if (snapshot.extraData["needsRoll"] ?? 1) == 1 {
                return RoomMove(seat: seat, diceRoll: 1, sequence: seq)
            }
            let roll = snapshot.lastDice.first ?? 1
            let base = seat * 5
            return legalTargets(in: snapshot, from: nil).max { a, b in
                let da = snapshot.boardCells[base + a] + roll
                let db = snapshot.boardCells[base + b] + roll
                let sa = (da == 27 ? -60 : da) + (da > 30 ? 45 : 0)
                let sb = (db == 27 ? -60 : db) + (db > 30 ? 45 : 0)
                return sa < sb
            }.map { RoomMove(seat: seat, to: $0, sequence: seq) }

        case .fanorona:
            var best: (RoomMove, Int)?
            for idx in 0..<45 where snapshot.boardCells[idx] == seat {
                for to in legalTargets(in: snapshot, from: idx) {
                    let cap = fanoronaCaptures(snapshot: snapshot, from: idx, to: to, seat: seat).count
                    let strong = ((to / 9 + to % 9) % 2 == 0) ? 3 : 0
                    let sc = cap * 20 + strong
                    if best == nil || sc > best!.1 {
                        best = (RoomMove(seat: seat, from: idx, to: to, sequence: seq), sc)
                    }
                }
            }
            return best?.0

        case .surakarta:
            var best: (RoomMove, Int)?
            for idx in 0..<36 where snapshot.boardCells[idx] == seat {
                for to in legalTargets(in: snapshot, from: idx) {
                    let cap = snapshot.boardCells[to] == (1 - seat) ? 50 : 0
                    let sc = cap + ((1...4).contains(to / 6) && (1...4).contains(to % 6) ? 4 : 0)
                    if best == nil || sc > best!.1 {
                        best = (RoomMove(seat: seat, from: idx, to: to, sequence: seq), sc)
                    }
                }
            }
            return best?.0

        case .konane:
            for idx in 0..<64 where snapshot.boardCells[idx] == seat {
                if let to = legalTargets(in: snapshot, from: idx).first {
                    return RoomMove(seat: seat, from: idx, to: to, sequence: seq)
                }
            }
            return nil

        case .seega:
            let placed = snapshot.extraData["placed"] ?? 0
            if placed < 24 {
                if let spot = legalTargets(in: snapshot, from: nil).sorted(by: {
                    abs($0 / 5 - 2) + abs($0 % 5 - 2) < abs($1 / 5 - 2) + abs($1 % 5 - 2)
                }).first {
                    return RoomMove(seat: seat, to: spot, sequence: seq)
                }
                return nil
            }
            var best: (RoomMove, Int)?
            for idx in 0..<25 where snapshot.boardCells[idx] == seat {
                for to in legalTargets(in: snapshot, from: idx) {
                    let mv = RoomMove(seat: seat, from: idx, to: to, sequence: seq)
                    guard case .success(let sim) = applyMove(mv, to: snapshot) else { continue }
                    let oppLeft = sim.boardCells.filter { $0 == (1 - seat) }.count
                    let sc = -oppLeft * 20 + (to == 12 ? 8 : 0)
                    if best == nil || sc > best!.1 { best = (mv, sc) }
                }
            }
            return best?.0

        case .goNine:
            let targets = legalTargets(in: snapshot, from: nil)
            if snapshot.turnSequence > 65 || targets.isEmpty {
                return RoomMove(seat: seat, edgeKey: "PASS", sequence: seq)
            }
            let scored = targets.max { a, b in
                let sa = goMoveHeuristic(cells: snapshot.boardCells, at: a, seat: seat)
                let sb = goMoveHeuristic(cells: snapshot.boardCells, at: b, seat: seat)
                return sa < sb
            }
            if let best = scored {
                return RoomMove(seat: seat, to: best, sequence: seq)
            }
            return RoomMove(seat: seat, edgeKey: "PASS", sequence: seq)

        case .dominoes:
            let hand = (0..<28).filter { snapshot.boardCells[$0] == seat }
            let chainCount = snapshot.extraData["chainCount"] ?? 0
            if chainCount == 0, let first = hand.max(by: {
                let ta = RoomBoardLayouts.dominoDoubleSixTiles[$0], tb = RoomBoardLayouts.dominoDoubleSixTiles[$1]
                return (ta.0 + ta.1) < (tb.0 + tb.1)
            }) {
                return RoomMove(seat: seat, edgeKey: "L:\(first)", sequence: seq)
            }
            let left = snapshot.extraData["leftEnd"] ?? -1
            let right = snapshot.extraData["rightEnd"] ?? -1
            var playable: [(String, Int)] = []
            for idx in hand {
                let t = RoomBoardLayouts.dominoDoubleSixTiles[idx]
                if t.0 == left || t.1 == left {
                    let newL = (t.0 == left) ? t.1 : t.0
                    let fives = ((newL + right) % 5 == 0) ? (newL + right) : 0
                    playable.append(("L:\(idx)", fives * 10 + t.0 + t.1))
                }
                if t.0 == right || t.1 == right {
                    let newR = (t.0 == right) ? t.1 : t.0
                    let fives = ((left + newR) % 5 == 0) ? (left + newR) : 0
                    playable.append(("R:\(idx)", fives * 10 + t.0 + t.1))
                }
            }
            if let best = playable.max(by: { $0.1 < $1.1 }) {
                return RoomMove(seat: seat, edgeKey: best.0, sequence: seq)
            }
            if snapshot.boardCells.contains(-1) {
                return RoomMove(seat: seat, edgeKey: "DRAW", sequence: seq)
            }
            return RoomMove(seat: seat, edgeKey: "PASS", sequence: seq)

        case .yacht:
            let rollsUsed = snapshot.extraData["rollsUsed"] ?? 0
            if rollsUsed == 0 {
                return RoomMove(seat: seat, diceRoll: 1, sequence: seq)
            }
            let openCats = (0..<12).filter { snapshot.boardCells[seat * 12 + $0] == -1 }
            guard let bestCat = openCats.max(by: {
                yachtCategoryScore(dice: snapshot.lastDice, category: $0) < yachtCategoryScore(dice: snapshot.lastDice, category: $1)
            }) else { return nil }
            let bestPts = yachtCategoryScore(dice: snapshot.lastDice, category: bestCat)
            if rollsUsed < 3 && bestPts < 22 {
                return RoomMove(seat: seat, diceRoll: 1, sequence: seq)
            }
            return RoomMove(seat: seat, edgeKey: "SCORE:\(bestCat)", sequence: seq)

        default:
            return nil
        }
    }

    // MARK: - Helpers
    public static func hasAnyMove(in snapshot: RoomStateSnapshot) -> Bool {
        switch snapshot.gameID {
        case .hnefatafl:
            return (0..<121).contains { idx in
                let val = snapshot.boardCells[idx]
                let own = (snapshot.currentSeat == 0 && val == 0) || (snapshot.currentSeat == 1 && (val == 1 || val == 2))
                return own && !legalTargets(in: snapshot, from: idx).isEmpty
            }
        case .fanorona:
            return (0..<45).contains { snapshot.boardCells[$0] == snapshot.currentSeat && !legalTargets(in: snapshot, from: $0).isEmpty }
        case .konane:
            return (0..<64).contains { snapshot.boardCells[$0] == snapshot.currentSeat && !legalTargets(in: snapshot, from: $0).isEmpty }
        case .seega:
            return (0..<25).contains { snapshot.boardCells[$0] == snapshot.currentSeat && !legalTargets(in: snapshot, from: $0).isEmpty }
        default:
            return true
        }
    }

    private static func senetMoveDestination(snapshot: RoomStateSnapshot, tokenIndex: Int, roll: Int, forward: Bool) -> Int? {
        let base = snapshot.currentSeat * 5
        let oppBase = (1 - snapshot.currentSeat) * 5
        let pos = snapshot.boardCells[base + tokenIndex]
        let dest = forward ? (pos + roll) : (pos - roll)
        if dest < 1 { return nil }
        let ownSet = Set((0..<5).map { snapshot.boardCells[base + $0] }.filter { $0 <= 30 })
        let oppSet = Set((0..<5).map { snapshot.boardCells[oppBase + $0] }.filter { $0 <= 30 })
        if dest > 30 {
            return (pos < 26 && dest > 26) ? nil : 31 // must stop on or pass 26 cleanly
        }
        if ownSet.contains(dest) { return nil }
        // 3-piece opponent blockade cannot be passed
        if forward {
            for sq in (pos + 1)..<dest where oppSet.contains(sq) && oppSet.contains(sq + 1) && oppSet.contains(sq + 2) {
                return nil
            }
        }
        // Protected pair cannot be swapped
        if oppSet.contains(dest) && (oppSet.contains(dest - 1) || oppSet.contains(dest + 1)) {
            return nil
        }
        return dest
    }

    private static func fanoronaHasAnyCapture(snapshot: RoomStateSnapshot, seat: Int) -> Bool {
        for from in 0..<45 where snapshot.boardCells[from] == seat {
            for to in RoomBoardLayouts.fanoronaNeighbors(of: from) where snapshot.boardCells[to] == -1 {
                if !fanoronaCaptures(snapshot: snapshot, from: from, to: to, seat: seat).isEmpty {
                    return true
                }
            }
        }
        return false
    }

    private static func fanoronaCaptures(snapshot: RoomStateSnapshot, from: Int, to: Int, seat: Int) -> [Int] {
        let r1 = from / 9, c1 = from % 9
        let r2 = to / 9, c2 = to % 9
        let dr = r2 - r1, dc = c2 - c1
        let opp = 1 - seat

        var approach: [Int] = []
        var ar = r2 + dr, ac = c2 + dc
        while ar >= 0 && ar < 5 && ac >= 0 && ac < 9 && snapshot.boardCells[ar * 9 + ac] == opp {
            approach.append(ar * 9 + ac)
            ar += dr; ac += dc
        }
        if !approach.isEmpty { return approach }

        var withdrawal: [Int] = []
        var wr = r1 - dr, wc = c1 - dc
        while wr >= 0 && wr < 5 && wc >= 0 && wc < 9 && snapshot.boardCells[wr * 9 + wc] == opp {
            withdrawal.append(wr * 9 + wc)
            wr -= dr; wc -= dc
        }
        return withdrawal
    }

    private static func surakartaLoopCaptures(snapshot: RoomStateSnapshot, from: Int, seat: Int) -> [Int] {
        let opp = 1 - seat
        var targets: [Int] = []
        // Trace along inner/outer loop tracks (indices 1, 2, 3, 4 on 6x6)
        let loopCoords = [1, 2, 3, 4]
        for (dr, dc) in [(-1, 0), (1, 0), (0, -1), (0, 1)] {
            var r = from / 6 + dr, c = from % 6 + dc
            var traversedLoop = false
            var steps = 0
            while steps < 24 {
                steps += 1
                if r < 0 || r >= 6 || c < 0 || c >= 6 {
                    // Enter corner loop if on a loop lane (1,2,3,4)
                    if r < 0 && loopCoords.contains(c) {
                        traversedLoop = true
                        if c <= 2 { (r, c) = (c, 0); /* turn right */ } else { (r, c) = (5 - c, 5) }
                    } else if r >= 6 && loopCoords.contains(c) {
                        traversedLoop = true
                        if c <= 2 { (r, c) = (5 - c, 0) } else { (r, c) = (c, 5) }
                    } else {
                        break
                    }
                    let idx = r * 6 + c
                    if snapshot.boardCells[idx] == opp { targets.append(idx); break }
                    if snapshot.boardCells[idx] != -1 { break }
                    break
                }
                let idx = r * 6 + c
                if snapshot.boardCells[idx] == opp {
                    if traversedLoop { targets.append(idx) }
                    break
                }
                if snapshot.boardCells[idx] != -1 { break }
                r += dr; c += dc
            }
        }
        return targets
    }

    private static func goGroupAndLiberties(cells: [Int], start: Int) -> (group: Set<Int>, liberties: Set<Int>) {
        let color = cells[start]
        var group: Set<Int> = [start]
        var liberties: Set<Int> = []
        var stack = [start]
        while let cur = stack.popLast() {
            let r = cur / 9, c = cur % 9
            for (dr, dc) in [(-1, 0), (1, 0), (0, -1), (0, 1)] {
                let nr = r + dr, nc = c + dc
                guard nr >= 0 && nr < 9 && nc >= 0 && nc < 9 else { continue }
                let n = nr * 9 + nc
                if cells[n] == -1 { liberties.insert(n) }
                else if cells[n] == color && group.insert(n).inserted { stack.append(n) }
            }
        }
        return (group, liberties)
    }

    private static func goSimulatePlace(cells: [Int], at idx: Int, seat: Int) -> (cells: [Int], capturedCount: Int, koCell: Int)? {
        var next = cells
        next[idx] = seat
        let opp = 1 - seat
        var captured = 0
        var lastCaptured = -1
        let r = idx / 9, c = idx % 9
        for (dr, dc) in [(-1, 0), (1, 0), (0, -1), (0, 1)] {
            let nr = r + dr, nc = c + dc
            guard nr >= 0 && nr < 9 && nc >= 0 && nc < 9 else { continue }
            let n = nr * 9 + nc
            if next[n] == opp {
                let info = goGroupAndLiberties(cells: next, start: n)
                if info.liberties.isEmpty {
                    for g in info.group { next[g] = -1; lastCaptured = g }
                    captured += info.group.count
                }
            }
        }
        if goGroupAndLiberties(cells: next, start: idx).liberties.isEmpty { return nil }
        let ko = (captured == 1 && goGroupAndLiberties(cells: next, start: idx).group.count == 1) ? lastCaptured : -1
        return (next, captured, ko)
    }

    private static func goMoveHeuristic(cells: [Int], at idx: Int, seat: Int) -> Int {
        guard let sim = goSimulatePlace(cells: cells, at: idx, seat: seat) else { return -999 }
        var score = sim.capturedCount * 40
        if RoomBoardLayouts.goNineHoshi.contains(idx) { score += 12 }
        let r = idx / 9, c = idx % 9
        if (2...6).contains(r) && (2...6).contains(c) { score += 6 }
        score += goGroupAndLiberties(cells: sim.cells, start: idx).liberties.count * 3
        return score
    }

    private static func goAreaScores(cells: [Int]) -> (black: Int, white: Int) {
        var black = cells.filter { $0 == 0 }.count
        var white = cells.filter { $0 == 1 }.count
        var visited: Set<Int> = []
        for idx in 0..<81 where cells[idx] == -1 && !visited.contains(idx) {
            var region: [Int] = []
            var borders: Set<Int> = []
            var stack = [idx]
            visited.insert(idx)
            while let cur = stack.popLast() {
                region.append(cur)
                let r = cur / 9, c = cur % 9
                for (dr, dc) in [(-1, 0), (1, 0), (0, -1), (0, 1)] {
                    let nr = r + dr, nc = c + dc
                    guard nr >= 0 && nr < 9 && nc >= 0 && nc < 9 else { continue }
                    let n = nr * 9 + nc
                    if cells[n] == -1 {
                        if visited.insert(n).inserted { stack.append(n) }
                    } else {
                        borders.insert(cells[n])
                    }
                }
            }
            if borders == [0] { black += region.count }
            else if borders == [1] { white += region.count }
        }
        return (black, white)
    }

    private static func dominoHandPips(cells: [Int], seat: Int) -> Int {
        (0..<28).filter { cells[$0] == seat }.reduce(0) { sum, idx in
            let t = RoomBoardLayouts.dominoDoubleSixTiles[idx]
            return sum + t.0 + t.1
        }
    }

    public static func yachtCategoryScore(dice: [Int], category: Int) -> Int {
        guard dice.count == 5 else { return 0 }
        let counts = Dictionary(grouping: dice, by: { $0 }).mapValues(\.count)
        let sorted = dice.sorted()
        let sum = dice.reduce(0, +)
        switch category {
        case 0...5:
            let target = category + 1
            return dice.filter { $0 == target }.reduce(0, +)
        case 6:
            return sum // Choice
        case 7:
            return counts.values.contains(where: { $0 >= 4 }) ? sum : 0 // 4 of a kind
        case 8:
            let vals = Set(counts.values)
            return (vals == [2, 3] || vals == [5]) ? sum : 0 // Full House
        case 9:
            return sorted == [1, 2, 3, 4, 5] ? 30 : 0 // Little Straight
        case 10:
            return sorted == [2, 3, 4, 5, 6] ? 30 : 0 // Big Straight
        case 11:
            return counts.values.contains(5) ? 50 : 0 // Yacht
        default:
            return 0
        }
    }
}
