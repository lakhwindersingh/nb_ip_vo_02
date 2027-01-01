import Foundation
import Testing
@testable import RoomBoardKit

@Test
func all22BoardlessGamesInitializeValidateMovesAndHashDeterministically() throws {
    #expect(RoomGameCatalog.allGames.count == 22)

    for meta in RoomGameCatalog.allGames {
        let snap1 = RoomRulesEngine.initialSnapshot(gameID: meta.id, seatCount: meta.minPlayers, seed: 42)
        let snap2 = RoomRulesEngine.initialSnapshot(gameID: meta.id, seatCount: meta.minPlayers, seed: 42)
        #expect(snap1.stateHash == snap2.stateHash)
        #expect(RoomRulesEngine.isValidSnapshot(snap1))
        #expect(!meta.pieces.isEmpty)
        #expect(!meta.boardSetup.isEmpty)
        #expect(!meta.howToPlaySteps.isEmpty)
        #expect(!meta.strategies.isEmpty)
        #expect(!meta.winCondition.isEmpty)
        #expect(!meta.lossAndDrawRules.isEmpty)

        // Verify AI can pick and apply a legal opening move for every single game
        let aiMove = RoomRulesEngine.pickAIMove(for: snap1)
        #expect(aiMove != nil)
        if let move = aiMove {
            let result = RoomRulesEngine.applyMove(move, to: snap1)
            switch result {
            case .success(let next):
                #expect(next.turnSequence == 1)
                #expect(next.stateHash != snap1.stateHash)
            case .failure(let err):
                Issue.record("Opening AI move failed for \(meta.id.rawValue): \(err.localizedDescription)")
            }
        }
    }
}

@Test
func roomP2PMessageCodableRoundTrip() throws {
    let snap = RoomRulesEngine.initialSnapshot(gameID: .ludo, seatCount: 4, seed: 99)
    let msg = RoomP2PMessage(kind: .roomSnapshot, seat: 0, playerName: "Host", snapshot: snap)
    let data = try JSONEncoder().encode(msg)
    let decoded = try JSONDecoder().decode(RoomP2PMessage.self, from: data)
    #expect(decoded.kind == .roomSnapshot)
    #expect(decoded.snapshot?.stateHash == snap.stateHash)
    #expect(decoded.snapshot?.seatCount == 4)
    #expect(decoded.protocolVersion == 3)

    let hintRequest = RoomP2PMessage(kind: .hintRequest, seat: 1)
    let decodedHintRequest = try JSONDecoder().decode(RoomP2PMessage.self, from: JSONEncoder().encode(hintRequest))
    #expect(decodedHintRequest.kind == .hintRequest)
    #expect(decodedHintRequest.seat == 1)
}

@Test
func snapshotHashCoversSeedDiceAndTerminalState() {
    let initial = RoomRulesEngine.initialSnapshot(gameID: .backgammon, seatCount: 2, seed: 42)
    var changed = initial
    changed.seed += 1
    #expect(changed.stateHash != initial.stateHash)
    changed = initial
    changed.lastDice = [2, 5]
    #expect(changed.stateHash != initial.stateHash)
    changed = initial
    changed.winnerSeat = 1
    #expect(changed.stateHash != initial.stateHash)
    changed = initial
    changed.isDraw = true
    #expect(changed.stateHash != initial.stateHash)
}

@Test
func invalidNetworkMovesAndSnapshotShapesAreRejected() {
    let chinese = RoomRulesEngine.initialSnapshot(gameID: .chineseCheckers, seatCount: 2, seed: 7)
    if case .success = RoomRulesEngine.applyMove(RoomMove(seat: 0, from: Int.max, to: 0, sequence: 1), to: chinese) {
        Issue.record("Out-of-range Chinese Checkers move was accepted.")
    }
    var malformed = chinese
    malformed.boardCells = []
    #expect(!RoomRulesEngine.isValidSnapshot(malformed))
    if case .success = RoomRulesEngine.applyMove(RoomMove(seat: 0, from: 0, to: 1, sequence: 1), to: malformed) {
        Issue.record("Malformed board snapshot was accepted.")
    }
    let snakes = RoomRulesEngine.initialSnapshot(gameID: .snakesAndLadders, seatCount: 2, seed: 7)
    if case .success = RoomRulesEngine.applyMove(RoomMove(seat: 0, diceRoll: 99, sequence: 1), to: snakes) {
        Issue.record("Out-of-range dice roll was accepted.")
    }
    var overHintLimit = chinese
    overHintLimit.extraData["hintsUsed"] = 6
    #expect(!RoomRulesEngine.isValidSnapshot(overHintLimit))
}

@Test
func everyRoomGameAcceptsSeveralLegalStateTransitions() {
    for metadata in RoomGameCatalog.allGames {
        var state = RoomRulesEngine.initialSnapshot(gameID: metadata.id, seatCount: metadata.minPlayers, seed: 91)
        var acceptedMoves = 0
        for _ in 0..<4 where !state.isFinished {
            guard let move = RoomRulesEngine.pickAIMove(for: state) else { break }
            switch RoomRulesEngine.applyMove(move, to: state) {
            case .success(let next):
                state = next
                acceptedMoves += 1
                #expect(RoomRulesEngine.isValidSnapshot(state))
            case .failure(let error):
                Issue.record("AI transition failed for \(metadata.id.rawValue): \(error.localizedDescription)")
            }
        }
        #expect(acceptedMoves > 0)
    }
}

@Test
func scoringGamesRepresentTiesAsDraws() {
    var mancala = RoomRulesEngine.initialSnapshot(gameID: .mancala, seatCount: 2, seed: 1)
    mancala.boardCells = [0, 0, 0, 0, 0, 1, 23, 0, 0, 0, 0, 0, 0, 24]
    if case .success(let result) = RoomRulesEngine.applyMove(RoomMove(seat: 0, from: 5, sequence: 1), to: mancala) {
        #expect(result.isDraw)
        #expect(result.winnerSeat == nil)
        #expect(result.isFinished)
    } else {
        Issue.record("A legal final Mancala move was rejected.")
    }

    var dots = RoomRulesEngine.initialSnapshot(gameID: .dotsAndBoxes, seatCount: 4, seed: 1)
    dots.currentSeat = 3
    dots.boardCells = [-1] + Array(repeating: 0, count: 4) + Array(repeating: 1, count: 4) + Array(repeating: 2, count: 4) + Array(repeating: 3, count: 3)
    for row in 0...4 {
        for col in 0..<4 {
            let key = "h_\(row)_\(col)"
            if key != "h_0_0" { dots.edgeOwners[key] = 0 }
        }
    }
    for row in 0..<4 {
        for col in 0...4 {
            let key = "v_\(row)_\(col)"
            dots.edgeOwners[key] = 0
        }
    }
    #expect(RoomRulesEngine.isValidSnapshot(dots))
    if case .success(let result) = RoomRulesEngine.applyMove(RoomMove(seat: 3, edgeKey: "h_0_0", sequence: 1), to: dots) {
        #expect(result.isDraw)
        #expect(result.winnerSeat == nil)
    } else {
        Issue.record("The final tied Dots-and-Boxes edge was rejected.")
    }
}

@Test
func mancalaSowingStepsFollowTheBoardCycleAndSkipOpponentStore() {
    var mancala = RoomRulesEngine.initialSnapshot(gameID: .mancala, seatCount: 2, seed: 1)
    mancala.boardCells[5] = 10
    mancala.boardCells[2] = 2
    mancala.boardCells[3] = 2
    mancala.boardCells[4] = 2

    let steps = RoomRulesEngine.mancalaSowSteps(from: 5, in: mancala)
    #expect(steps.map(\.pit) == [6, 7, 8, 9, 10, 11, 12, 0, 1, 2])
    #expect(steps.allSatisfy { $0.boardCells[13] == 0 })

    if case .success(let next) = RoomRulesEngine.applyMove(RoomMove(seat: 0, from: 5, sequence: 1), to: mancala) {
        #expect(steps.last?.boardCells == next.boardCells)
    } else {
        Issue.record("A legal Mancala sow could not be applied.")
    }
}

@Test @MainActor
func roomBoardSessionSwitchesAcrossAll12Games() async throws {
    let session = RoomBoardSession(gameID: .chineseCheckers, seatCount: 2)
    for meta in RoomGameCatalog.allGames {
        session.switchGame(meta.id)
        #expect(session.gameID == meta.id)
        #expect(session.snapshot.gameID == meta.id)
        #expect(session.snapshot.turnSequence == 0)
    }
    session.handleTap(cell: Int.max)
    #expect(session.snapshot.turnSequence == 0)
    #expect(session.errorBanner != nil)
}

@Test @MainActor
func roomBoardFifthHintEndsTheMatchAndResetRestoresBudget() {
    let session = RoomBoardSession(gameID: .chineseCheckers, seatCount: 2)
    for hintNumber in 1..<5 {
        session.triggerHint()
        #expect(session.hintsUsed == hintNumber)
        #expect(!session.snapshot.isFinished)
    }

    session.triggerHint()
    #expect(session.hintsUsed == 5)
    #expect(session.snapshot.isFinished)
    #expect(session.snapshot.winnerSeat == 1)
    #expect(session.snapshot.statusMessage.contains("lost after using 5 hints"))

    session.resetGame()
    #expect(session.hintsUsed == 0)
    #expect(!session.snapshot.isFinished)
}

@Test
func privacyAndDisclaimersInvariants() {
    let registry = RoomBoardLegalRegistry.shared
    #expect(registry.sections.count >= 8)

    let privacySections = registry.sections(for: .privacy)
    #expect(privacySections.count >= 3)
    let allPrivacyText = privacySections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
    #expect(allPrivacyText.contains("p2p") || allPrivacyText.contains("multipeer"))
    #expect(allPrivacyText.contains("camera") || allPrivacyText.contains("spatial"))
    #expect(allPrivacyText.contains("coppa"))

    let disclaimerSections = registry.sections(for: .disclaimers)
    #expect(disclaimerSections.count >= 3)
    let allDisclaimerText = disclaimerSections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
    #expect(allDisclaimerText.contains("third-party names") || allDisclaimerText.contains("respective owners"))
    #expect(allDisclaimerText.contains("prng") || allDisclaimerText.contains("random") || allDisclaimerText.contains("dice"))

    let complianceSections = registry.sections(for: .compliance)
    #expect(complianceSections.count >= 2)
    let allComplianceText = complianceSections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
    #expect(allComplianceText.contains("ada") || allComplianceText.contains("accessibility"))
    #expect(allComplianceText.contains("no ada") || allComplianceText.contains("no wcag"))

    let allLegalText = registry.sections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
    #expect(!allLegalText.contains("context engineering"))
    #expect(!allLegalText.contains("quad-space"))
    #expect(!allLegalText.contains("certified"))
}

@Test
func all12BoardlessGamesSupportMaxPlayerSeatsAndMultiTurnAIPlay() throws {
    for meta in RoomGameCatalog.allGames {
        #expect(meta.minPlayers >= 2 && meta.minPlayers <= meta.maxPlayers)
        #expect(!meta.winCondition.isEmpty)
        var snap = RoomRulesEngine.initialSnapshot(gameID: meta.id, seatCount: meta.maxPlayers, seed: 77)
        #expect(RoomRulesEngine.isValidSnapshot(snap))
        for _ in 0..<8 {
            if snap.winnerSeat != nil || snap.isDraw { break }
            guard let move = RoomRulesEngine.pickAIMove(for: snap) else { break }
            let next = try RoomRulesEngine.applyMove(move, to: snap).get()
            #expect(RoomRulesEngine.isValidSnapshot(next))
            #expect(next.turnSequence == snap.turnSequence + 1)
            snap = next
        }
    }
}

@Test
func roomBoardCatalogHasUniqueIDsAndValidSeatBounds() {
    let ids = RoomGameCatalog.allGames.map(\.id)
    #expect(Set(ids).count == RoomGameCatalog.allGames.count)
    for meta in RoomGameCatalog.allGames {
        let tooFew = RoomRulesEngine.initialSnapshot(gameID: meta.id, seatCount: meta.minPlayers, seed: 1)
        #expect(tooFew.seatCount == meta.minPlayers)
    }
}

@Test
func wave2HnefataflKingEscapeAndCapture() throws {
    var snap = RoomRulesEngine.initialSnapshot(gameID: .hnefatafl, seatCount: 2, seed: 1)
    snap.boardCells = Array(repeating: -1, count: 121)
    snap.boardCells[1] = 2 // King next to corner 0
    snap.currentSeat = 1
    let winMove = RoomMove(seat: 1, from: 1, to: 0, sequence: 1)
    let escaped = try RoomRulesEngine.applyMove(winMove, to: snap).get()
    #expect(escaped.winnerSeat == 1)

    // 4-side King capture
    var capSnap = RoomRulesEngine.initialSnapshot(gameID: .hnefatafl, seatCount: 2, seed: 1)
    capSnap.boardCells = Array(repeating: -1, count: 121)
    capSnap.boardCells[24] = 2 // King at (2,2)
    capSnap.boardCells[13] = 0 // N
    capSnap.boardCells[35] = 0 // S
    capSnap.boardCells[23] = 0 // W
    capSnap.boardCells[26] = 0 // E-1 ready to slide to 25
    capSnap.currentSeat = 0
    let capRes = try RoomRulesEngine.applyMove(RoomMove(seat: 0, from: 26, to: 25, sequence: 1), to: capSnap).get()
    #expect(capRes.winnerSeat == 0)
}

@Test
func wave2UrRosetteAndSenetWater() throws {
    var ur = RoomRulesEngine.initialSnapshot(gameID: .royalGameOfUr, seatCount: 2, seed: 2)
    ur.lastDice = [4]
    ur.extraData["needsRoll"] = 0
    ur.extraData["urRollSequence"] = 1
    for index in 0..<4 { ur.extraData["urDieFace\(index)"] = 1 }
    ur = try RoomRulesEngine.applyMove(RoomMove(seat: 0, to: 0, sequence: 1), to: ur).get()
    // Step 4 is a rosette: Seat 0 keeps turn & gets needsRoll == 1
    #expect(ur.currentSeat == 0)
    #expect(ur.extraData["needsRoll"] == 1)

    var senet = RoomRulesEngine.initialSnapshot(gameID: .senet, seatCount: 2, seed: 2)
    senet.boardCells[0] = 25
    senet = try RoomRulesEngine.applyMove(RoomMove(seat: 0, diceRoll: 2, sequence: 1), to: senet).get()
    senet = try RoomRulesEngine.applyMove(RoomMove(seat: 0, to: 0, sequence: 2), to: senet).get()
    // Landing on House of Water (27) returns token to House of Rebirth (15)
    #expect(senet.boardCells[0] == 15)
}

@Test
func royalGameOfUrRollsFourBinaryDiceAndRejectsSubmittedTotals() throws {
    for seed in 0..<64 {
        var ur = RoomRulesEngine.initialSnapshot(gameID: .royalGameOfUr, seatCount: 2, seed: UInt64(seed))
        ur = try RoomRulesEngine.applyMove(RoomMove(seat: 0, sequence: 1), to: ur).get()
        let dieFaces = (0..<4).compactMap { ur.extraData["urDieFace\($0)"] }
        #expect(dieFaces.count == 4)
        #expect(dieFaces.allSatisfy { (0...1).contains($0) })
        #expect(dieFaces.reduce(0, +) == ur.lastDice.first)
        #expect((0...4).contains(ur.lastDice.first ?? -1))
        #expect(ur.extraData["urRollSequence"] == 1)
        #expect(RoomRulesEngine.isValidSnapshot(ur))
    }

    let ur = RoomRulesEngine.initialSnapshot(gameID: .royalGameOfUr, seatCount: 2, seed: 2)
    if case .success = RoomRulesEngine.applyMove(RoomMove(seat: 0, diceRoll: 4, sequence: 1), to: ur) {
        Issue.record("Royal Game of Ur accepted a client-supplied roll total.")
    }
}

@Test
func wave2GoNineCaptureKoAndPassScoring() throws {
    var go = RoomRulesEngine.initialSnapshot(gameID: .goNine, seatCount: 2, seed: 3)
    // Surround corner 0 (White) by Black at 1 and 9
    go.boardCells[0] = 1
    go.boardCells[1] = 0
    go.currentSeat = 0
    go = try RoomRulesEngine.applyMove(RoomMove(seat: 0, to: 9, sequence: 1), to: go).get()
    #expect(go.boardCells[0] == -1)
    #expect(go.extraData["cap0"] == 1)

    // Two consecutive passes end the game with komi
    go = try RoomRulesEngine.applyMove(RoomMove(seat: go.currentSeat, edgeKey: "PASS", sequence: go.turnSequence + 1), to: go).get()
    go = try RoomRulesEngine.applyMove(RoomMove(seat: go.currentSeat, edgeKey: "PASS", sequence: go.turnSequence + 1), to: go).get()
    #expect(go.winnerSeat != nil)
}

@Test
func wave2DominoesAndYachtScoring() throws {
    let dom = RoomRulesEngine.initialSnapshot(gameID: .dominoes, seatCount: 2, seed: 5)
    let firstHandIdx = try #require(dom.boardCells.firstIndex(of: 0))
    let domNext = try RoomRulesEngine.applyMove(RoomMove(seat: 0, edgeKey: "L:\(firstHandIdx)", sequence: 1), to: dom).get()
    #expect(domNext.extraData["chainCount"] == 1)

    // Yacht scoring
    #expect(RoomWave2Engines.yachtCategoryScore(dice: [6, 6, 6, 6, 6], category: 11) == 50)
    #expect(RoomWave2Engines.yachtCategoryScore(dice: [1, 2, 3, 4, 5], category: 9) == 30)
    #expect(RoomWave2Engines.yachtCategoryScore(dice: [2, 2, 3, 3, 3], category: 8) == 13)
}
