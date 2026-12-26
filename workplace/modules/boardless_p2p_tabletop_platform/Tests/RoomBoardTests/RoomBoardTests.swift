import Foundation
import Testing
@testable import RoomBoardKit

@Test
func all12BoardlessGamesInitializeValidateMovesAndHashDeterministically() throws {
    #expect(RoomGameCatalog.allGames.count == 12)

    for meta in RoomGameCatalog.allGames {
        let snap1 = RoomRulesEngine.initialSnapshot(gameID: meta.id, seatCount: meta.minPlayers, seed: 42)
        let snap2 = RoomRulesEngine.initialSnapshot(gameID: meta.id, seatCount: meta.minPlayers, seed: 42)
        #expect(snap1.stateHash == snap2.stateHash)
        #expect(!meta.howToPlaySteps.isEmpty)
        #expect(!meta.strategies.isEmpty)
        #expect(!meta.winCondition.isEmpty)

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
}
