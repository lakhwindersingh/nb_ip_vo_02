import Foundation
import SwiftUI

@MainActor
public final class RoomBoardSession: ObservableObject {
    @Published public var gameID: RoomGameID
    @Published public var topology: RoomTopology = .vsAI {
        didSet {
            if topology != .passAndPlay {
                passCurtainSeat = nil
            }
            scheduleAIIfNeeded()
        }
    }
    @Published public var boardTheme: RoomBoardTheme = .beechwood
    @Published public var boardZoom: Double = 1.0
    @Published public var seatCount: Int
    @Published public var snapshot: RoomStateSnapshot
    @Published public var selectedCell: Int?
    @Published public var legalTargets: Set<Int> = []
    @Published public var hintTargetCell: Int?
    @Published public var hintEdgeKey: String?
    @Published public var passCurtainSeat: Int?
    @Published public var isControllerOnlyOnThisDevice = false
    @Published public var errorBanner: String?

    public var hintsUsed: Int { snapshot.extraData["hintsUsed"] ?? 0 }
    private let maxHints = 5

    public let p2p = RoomP2PService(displayName: "RoomBoard-\(Int.random(in: 100...999))")

    public init(gameID: RoomGameID = .chineseCheckers, seatCount: Int = 2) {
        self.gameID = gameID
        let meta = RoomGameCatalog.metadata(for: gameID)
        let clamped = min(max(seatCount, meta.minPlayers), meta.maxPlayers)
        self.seatCount = clamped
        self.p2p.maximumRemoteSeats = max(1, clamped - 1)
        self.snapshot = RoomRulesEngine.initialSnapshot(gameID: gameID, seatCount: clamped)
        wireP2P()
    }

    private func wireP2P() {
        p2p.onPeerConnected = { [weak self] _, _ in
            guard let self, self.p2p.isHosting else { return }
            self.p2p.send(RoomP2PMessage(kind: .roomSnapshot, seat: 0, snapshot: self.snapshot))
        }
        p2p.onMessageReceived = { [weak self] msg, peerName, senderSeat in
            guard let self else { return }
            switch msg.kind {
            case .roomSnapshot:
                guard senderSeat == 0, let snap = msg.snapshot, RoomRulesEngine.isValidSnapshot(snap) else { return }
                self.gameID = snap.gameID
                self.seatCount = snap.seatCount
                self.p2p.maximumRemoteSeats = max(1, snap.seatCount - 1)
                self.snapshot = snap
                self.selectedCell = nil
                self.legalTargets = []
                self.errorBanner = nil
                self.passCurtainSeat = (self.topology == .passAndPlay && !snap.isFinished) ? snap.currentSeat : nil
            case .turnAction:
                guard self.p2p.isHosting,
                      let move = msg.move,
                      let senderSeat,
                      senderSeat > 0,
                      senderSeat == move.seat,
                      move.sequence == self.snapshot.turnSequence + 1 else {
                    if self.p2p.isHosting {
                        self.p2p.send(RoomP2PMessage(kind: .roomSnapshot, seat: 0, snapshot: self.snapshot), toPeerNamed: peerName)
                    }
                    return
                }
                if case .success(let next) = RoomRulesEngine.applyMove(move, to: self.snapshot) {
                    self.snapshot = next
                    self.selectedCell = nil
                    self.legalTargets = []
                    self.errorBanner = nil
                    self.p2p.send(RoomP2PMessage(kind: .roomSnapshot, seat: 0, snapshot: next))
                } else {
                    self.p2p.send(RoomP2PMessage(kind: .roomSnapshot, seat: 0, snapshot: self.snapshot), toPeerNamed: peerName)
                }
            case .hintRequest:
                guard self.p2p.isHosting,
                      let senderSeat,
                      senderSeat > 0,
                      senderSeat == msg.seat,
                      senderSeat == self.snapshot.currentSeat else {
                    if self.p2p.isHosting {
                        self.p2p.send(RoomP2PMessage(kind: .roomSnapshot, seat: 0, snapshot: self.snapshot), toPeerNamed: peerName)
                    }
                    return
                }
                self.applyHint()
            case .rematchRequest:
                guard self.p2p.isHosting, let senderSeat, senderSeat > 0, msg.seat == senderSeat else { return }
                self.resetGame(seed: msg.seed ?? UInt64.random(in: 1...UInt64.max), broadcast: true)
            case .seatAssignment:
                break
            }
        }
    }

    public func switchGame(_ newGame: RoomGameID, seatCount: Int? = nil) {
        gameID = newGame
        let meta = RoomGameCatalog.metadata(for: newGame)
        let desired = seatCount ?? self.seatCount
        self.seatCount = min(max(desired, meta.minPlayers), meta.maxPlayers)
        p2p.maximumRemoteSeats = max(1, self.seatCount - 1)
        resetGame(seed: UInt64.random(in: 1...UInt64.max), broadcast: true)
    }

    public func resetGame(seed: UInt64 = UInt64.random(in: 1...UInt64.max), broadcast: Bool = true) {
        snapshot = RoomRulesEngine.initialSnapshot(gameID: gameID, seatCount: seatCount, seed: seed)
        selectedCell = nil
        legalTargets = []
        errorBanner = nil
        passCurtainSeat = (topology == .passAndPlay) ? snapshot.currentSeat : nil
        if broadcast && p2p.isHosting {
            p2p.send(RoomP2PMessage(kind: .roomSnapshot, seat: 0, snapshot: snapshot))
        }
        scheduleAIIfNeeded()
    }

    public var isLocalTurnAllowed: Bool {
        guard !snapshot.isFinished else { return false }
        switch topology {
        case .syncedMirror, .centerTable:
            return p2p.connectedPeers.isEmpty || snapshot.currentSeat == p2p.localSeatIndex
        case .passAndPlay:
            return passCurtainSeat == nil
        case .vsAI:
            return snapshot.currentSeat == 0
        }
    }

    public func handleTap(cell: Int) {
        guard isLocalTurnAllowed else {
            errorBanner = "Wait for Seat \(snapshot.currentSeat + 1)'s turn."
            return
        }
        guard snapshot.boardCells.indices.contains(cell) else {
            errorBanner = "Selected board cell is out of range."
            return
        }
        errorBanner = nil

        switch gameID {
        case .mancala, .reversi, .fourInARow:
            submitMove(RoomMove(seat: snapshot.currentSeat, from: gameID == .mancala ? cell : nil, to: gameID == .mancala ? nil : cell, sequence: snapshot.turnSequence + 1))

        case .nineMensMorris:
            let placed = snapshot.extraData["placed\(snapshot.currentSeat)"] ?? 0
            if (snapshot.extraData["capturePending"] ?? 0) == 1 || placed < 9 {
                submitMove(RoomMove(seat: snapshot.currentSeat, to: cell, sequence: snapshot.turnSequence + 1))
            } else if let from = selectedCell {
                if from == cell { selectedCell = nil; legalTargets = []; return }
                if snapshot.boardCells[cell] == snapshot.currentSeat {
                    selectedCell = cell
                    legalTargets = RoomRulesEngine.legalTargets(in: snapshot, from: cell)
                } else {
                    submitMove(RoomMove(seat: snapshot.currentSeat, from: from, to: cell, sequence: snapshot.turnSequence + 1))
                }
            } else if snapshot.boardCells[cell] == snapshot.currentSeat {
                selectedCell = cell
                legalTargets = RoomRulesEngine.legalTargets(in: snapshot, from: cell)
            }

        case .ludo:
            if (snapshot.extraData["needsRoll"] ?? 1) == 0 {
                submitMove(RoomMove(seat: snapshot.currentSeat, to: cell, sequence: snapshot.turnSequence + 1))
            }

        case .backgammon:
            if (snapshot.extraData["bar\(snapshot.currentSeat)"] ?? 0) > 0 {
                submitMove(RoomMove(seat: snapshot.currentSeat, from: nil, to: cell, sequence: snapshot.turnSequence + 1))
                return
            }
            if let from = selectedCell {
                if from == cell { selectedCell = nil; legalTargets = []; return }
                if legalTargets.contains(cell) {
                    submitMove(RoomMove(seat: snapshot.currentSeat, from: from, to: cell, sequence: snapshot.turnSequence + 1))
                } else {
                    selectedCell = cell
                    legalTargets = RoomRulesEngine.legalTargets(in: snapshot, from: cell)
                }
            } else {
                let targets = RoomRulesEngine.legalTargets(in: snapshot, from: cell)
                if !targets.isEmpty {
                    selectedCell = cell
                    legalTargets = targets
                }
            }

        case .chineseCheckers, .halma, .checkers, .foxAndGeese, .hnefatafl, .fanorona, .surakarta, .konane:
            if let from = selectedCell {
                if from == cell { selectedCell = nil; legalTargets = []; return }
                if legalTargets.contains(cell) {
                    submitMove(RoomMove(seat: snapshot.currentSeat, from: from, to: cell, sequence: snapshot.turnSequence + 1))
                } else {
                    let targets = RoomRulesEngine.legalTargets(in: snapshot, from: cell)
                    if !targets.isEmpty {
                        selectedCell = cell
                        legalTargets = targets
                    }
                }
            } else {
                let targets = RoomRulesEngine.legalTargets(in: snapshot, from: cell)
                if !targets.isEmpty {
                    selectedCell = cell
                    legalTargets = targets
                }
            }

        case .seega:
            if (snapshot.extraData["placed"] ?? 0) < 24 {
                submitMove(RoomMove(seat: snapshot.currentSeat, to: cell, sequence: snapshot.turnSequence + 1))
            } else if let from = selectedCell {
                if from == cell { selectedCell = nil; legalTargets = []; return }
                if legalTargets.contains(cell) {
                    submitMove(RoomMove(seat: snapshot.currentSeat, from: from, to: cell, sequence: snapshot.turnSequence + 1))
                } else {
                    let targets = RoomRulesEngine.legalTargets(in: snapshot, from: cell)
                    if !targets.isEmpty {
                        selectedCell = cell
                        legalTargets = targets
                    }
                }
            } else {
                let targets = RoomRulesEngine.legalTargets(in: snapshot, from: cell)
                if !targets.isEmpty {
                    selectedCell = cell
                    legalTargets = targets
                }
            }

        case .royalGameOfUr, .senet:
            if (snapshot.extraData["needsRoll"] ?? 1) == 0 {
                submitMove(RoomMove(seat: snapshot.currentSeat, to: cell, sequence: snapshot.turnSequence + 1))
            }

        case .goNine:
            submitMove(RoomMove(seat: snapshot.currentSeat, to: cell, sequence: snapshot.turnSequence + 1))

        case .snakesAndLadders, .dotsAndBoxes, .dominoes, .yacht:
            break
        }
    }

    public func handleEdgeTap(_ edgeKey: String) {
        guard isLocalTurnAllowed, gameID == .dotsAndBoxes else { return }
        submitMove(RoomMove(seat: snapshot.currentSeat, edgeKey: edgeKey, sequence: snapshot.turnSequence + 1))
    }

    public func rollDice() {
        guard isLocalTurnAllowed else { return }
        if gameID == .royalGameOfUr {
            let move = RoomMove(seat: snapshot.currentSeat, sequence: snapshot.turnSequence + 1)
            if !p2p.connectedPeers.isEmpty && !p2p.isHosting {
                p2p.sendToHost(RoomP2PMessage(kind: .turnAction, seat: move.seat, move: move))
            } else {
                submitMove(move)
            }
        } else if gameID == .backgammon {
            let d1 = Int.random(in: 1...6)
            let d2 = Int.random(in: 1...6)
            submitMove(RoomMove(seat: snapshot.currentSeat, diceRoll: d1 * 10 + d2, sequence: snapshot.turnSequence + 1))
        } else {
            let roll = Int.random(in: 1...6)
            submitMove(RoomMove(seat: snapshot.currentSeat, diceRoll: roll, sequence: snapshot.turnSequence + 1))
        }
    }

    public func triggerHint() {
        guard isLocalTurnAllowed else { return }
        if !p2p.connectedPeers.isEmpty && !p2p.isHosting {
            p2p.send(RoomP2PMessage(kind: .hintRequest, seat: p2p.localSeatIndex))
            errorBanner = "Hint request sent to the host."
            return
        }
        applyHint()
    }

    private func applyHint() {
        guard !snapshot.isFinished,
              let move = RoomRulesEngine.pickAIMove(for: snapshot) else {
            if p2p.isHosting {
                p2p.send(RoomP2PMessage(kind: .roomSnapshot, seat: 0, snapshot: snapshot))
            }
            return
        }
        var next = snapshot
        let nextHintCount = hintsUsed + 1
        next.extraData["hintsUsed"] = nextHintCount
        if nextHintCount >= maxHints {
            let winner = (snapshot.currentSeat + 1) % snapshot.seatCount
            next.winnerSeat = winner
            next.statusMessage = "Seat \(snapshot.currentSeat + 1) lost after using 5 hints. Seat \(winner + 1) wins."
            selectedCell = nil
            legalTargets = []
            hintTargetCell = nil
            hintEdgeKey = nil
            snapshot = next
            errorBanner = nil
            if p2p.isHosting {
                p2p.send(RoomP2PMessage(kind: .roomSnapshot, seat: 0, snapshot: snapshot))
            }
            return
        }

        snapshot = next
        selectedCell = move.from
        if let from = move.from {
            legalTargets = RoomRulesEngine.legalTargets(in: snapshot, from: from)
        }
        hintTargetCell = move.to ?? move.from
        hintEdgeKey = move.edgeKey
        errorBanner = "Hint \(nextHintCount)/\(maxHints) used."
        if p2p.isHosting {
            p2p.send(RoomP2PMessage(kind: .roomSnapshot, seat: 0, snapshot: snapshot))
        }
    }

    public func submitMove(_ move: RoomMove) {
        hintTargetCell = nil
        hintEdgeKey = nil
        switch RoomRulesEngine.applyMove(move, to: snapshot) {
        case .success(let next):
            let previousSeat = snapshot.currentSeat
            snapshot = next
            selectedCell = nil
            legalTargets = []
            errorBanner = nil
            if topology == .passAndPlay && !next.isFinished && next.currentSeat != previousSeat {
                passCurtainSeat = next.currentSeat
            }
            if !p2p.connectedPeers.isEmpty && (topology == .syncedMirror || topology == .centerTable) {
                if p2p.isHosting {
                    p2p.send(RoomP2PMessage(kind: .roomSnapshot, seat: 0, snapshot: next))
                } else {
                    p2p.sendToHost(RoomP2PMessage(kind: .turnAction, seat: move.seat, move: move))
                }
            }
            scheduleAIIfNeeded()
        case .failure(let err):
            errorBanner = err.localizedDescription
        }
    }

    private func scheduleAIIfNeeded() {
        guard topology == .vsAI, !snapshot.isFinished, snapshot.currentSeat != 0 else { return }
        let expectedSeq = snapshot.turnSequence
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 450_000_000)
            guard let self, self.topology == .vsAI, !self.snapshot.isFinished,
                  self.snapshot.turnSequence == expectedSeq, self.snapshot.currentSeat != 0 else { return }
            if let aiMove = RoomRulesEngine.pickAIMove(for: self.snapshot) {
                self.submitMove(aiMove)
            }
        }
    }
}
