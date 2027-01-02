import Foundation
import Testing
@testable import IndianGamesKit
@testable import IndianGamesUI

@Test func allIndianGamesCatalogAndSpecs() {
    let catalog = IndianCatalog.shared
    #expect(catalog.entries.count == 23)
    #expect(Set(catalog.entries.map(\.id)).count == catalog.entries.count)
    for entry in catalog.entries {
        #expect(!entry.historicalEvidence.isEmpty)
        #expect(!entry.ambiguityResolution.isEmpty)
        let guide = catalog.guide(for: entry)
        #expect(guide.howToPlaySteps.count >= 4)
        #expect(guide.strategies.count >= 3)
        #expect(!guide.historyAndOrigin.isEmpty)
        for level in DifficultyLevel.allCases {
            switch entry.id {
            case "chaturanga":
                let spec = IndianGamesLibrary.board8x8Spec(for: entry.id, level: level, seed: 42)
                #expect(spec.initialBoard.count == 8)
            case "ashtapada", "dasapada", "chomal_ishto":
                let spec = IndianGamesLibrary.spiralRaceSpec(for: entry.id, level: level, seed: 42)
                #expect(spec.playerPaths.count == 4)
                #expect(spec.playerPaths[0].count == spec.gridSize * spec.gridSize)
            case "pachisi", "chaupar", "dayakattai", "gyan_chauper":
                let spec = IndianGamesLibrary.raceSpec(for: entry.id, level: level, seed: 42)
                #expect(spec.trackLength >= 36)
            case "chaupar_team":
                #expect(ChauparTeamState().positions.count == 4)
            case "pallanguzhi", "carrom_strike":
                let spec = IndianGamesLibrary.mancalaCarromSpec(for: entry.id, level: level, seed: 42)
                #expect(spec.initialPits.count == 14)
            case "siru_kattam":
                #expect(SiruKattamState().reserves == [3, 3])
            case "panch_kone_solitaire":
                #expect(PanchKoneSolitaireEngine.initialMask().nonzeroBitCount == 9)
                #expect(PanchKoneSolitaireEngine.isSolvable(PanchKoneSolitaireEngine.initialMask()))
            default:
                let spec = IndianGamesLibrary.graphWarSpec(for: entry.id, level: level, seed: 42)
                #expect(!spec.nodes.isEmpty && !spec.edges.isEmpty)
                if entry.category == .indianWarGames {
                    // Historical invariant: center node 0 (or 12 for 5x5) starts vacant!
                    let center = entry.id == "terhuchu" ? 12 : 0
                    #expect(spec.initialOwners[center] == 0)
                }
            }
        }
    }
}

@Test func nodePieceSizingScalesAcrossBoardWidths() {
    let compact = PasaCowriePieceSizing.nodeTokenDiameter(boardSide: 280)
    let regular = PasaCowriePieceSizing.nodeTokenDiameter(boardSide: 360)
    let large = PasaCowriePieceSizing.nodeTokenDiameter(boardSide: 640)

    #expect(abs(compact - 32.2) < 0.01)
    #expect(abs(regular - 41.4) < 0.01)
    #expect(large > regular)
    #expect(PasaCowriePieceSizing.nodeTokenDiameter(boardSide: 800) == 74)
    #expect(PasaCowriePieceSizing.nodeTokenDiameter(boardSide: .nan) == 26)
}

@Test func responsiveBoardSizingReservesSurfacePaddingAndCapsExpandedBoards() {
    #expect(PasaCowrieResponsiveBoardModifier.resolvedBoardWidth(availableWidth: 390, fallbackWidth: 360, maxWidth: 804, availableWidthInset: 36) == 354)
    #expect(PasaCowrieResponsiveBoardModifier.resolvedBoardWidth(availableWidth: 1200, fallbackWidth: 600, maxWidth: 804, availableWidthInset: 36) == 804)
    #expect(PasaCowrieResponsiveBoardModifier.resolvedBoardWidth(availableWidth: 320, fallbackWidth: 360, maxWidth: 804, availableWidthInset: 36) == 284)
    #expect(PasaCowrieResponsiveBoardModifier.resolvedBoardWidth(availableWidth: .nan, fallbackWidth: 600, maxWidth: 804, availableWidthInset: 36) == 564)
}

@Test func charkoniBoardHasFourThreeByEightArmsAndUniqueTrackCells() {
    #expect(CharkoniBoardGeometry.dimension == 19)
    #expect(CharkoniBoardGeometry.cells.count == 105)
    let cells = (1...68).compactMap { CharkoniBoardGeometry.trackCell(position: $0) }
    #expect(cells.count == 68)
    #expect(Set(cells).count == 68)
    #expect(cells.allSatisfy(CharkoniBoardGeometry.cells.contains))
    #expect(CharkoniBoardGeometry.trackCell(position: 1, seat: 0) != CharkoniBoardGeometry.trackCell(position: 1, seat: 2))
}

@Test func chauparTeamSupportsSplitDiceCapturesAndFinishRestrictions() {
    var game = ChauparTeamState()
    let rolled = game.roll([1, 2, 6])
    #expect(rolled)
    #expect(game.availableSteps == [1, 2, 3, 6, 7, 8, 9])
    let moved = game.move(pieceIndex: 0, using: 3)
    #expect(moved)
    #expect(game.positions[0][0] == 9)
    #expect(game.remainingDice == [6])
    let invalidRoll = game.roll([1, 2, 3])
    #expect(!invalidRoll)

    var capture = ChauparTeamState()
    capture.positions[0] = [5, 6, 23, 24]
    capture.positions[1] = [57, 57, 23, 24]
    let captureRolled = capture.roll([1, 2, 6])
    #expect(captureRolled)
    #expect(capture.legalSteps(for: 0).contains(1))
    let captureMoved = capture.move(pieceIndex: 0, using: 1)
    #expect(captureMoved)
    #expect(capture.positions[1][0] == 0 && capture.positions[1][1] == 0)
    #expect(capture.capturedBySeat[0])

    var protectedStack = ChauparTeamState()
    protectedStack.positions[0] = [5, 7, 23, 24]
    protectedStack.positions[1] = [57, 57, 23, 24]
    let protectedRoll = protectedStack.roll([1, 2, 6])
    #expect(protectedRoll)
    #expect(!protectedStack.legalSteps(for: 0).contains(1))

    var movingStack = ChauparTeamState()
    movingStack.positions[0] = [5, 5, 23, 24]
    let stackRoll = movingStack.roll([1, 2, 6])
    #expect(stackRoll)
    let stackMoved = movingStack.move(pieceIndex: 0, using: 1)
    #expect(stackMoved)
    #expect(movingStack.positions[0][0] == 6 && movingStack.positions[0][1] == 6)

    var finish = ChauparTeamState()
    finish.positions[0] = [67, 68, 68, 68]
    finish.positions[2] = [65, 68, 68, 68]
    finish.capturedBySeat[2] = true
    finish.currentSeat = 2
    let finishRolled = finish.roll([1, 2, 5])
    #expect(finishRolled)
    #expect(!finish.legalSteps(for: 0).contains(3))
}

@Test func siruKattamPlacementSlidingWinAndIllegalMoves() {
    var game = SiruKattamState()
    let firstPlacement = game.play(from: nil, to: 0)
    let secondPlacement = game.play(from: nil, to: 3)
    let thirdPlacement = game.play(from: nil, to: 1)
    let fourthPlacement = game.play(from: nil, to: 4)
    let winningPlacement = game.play(from: nil, to: 2)
    #expect(firstPlacement && secondPlacement && thirdPlacement && fourthPlacement && winningPlacement)
    #expect(game.winner == 0)
    let rejectedPlacement = game.play(from: nil, to: 5)
    #expect(!rejectedPlacement)

    var sliding = SiruKattamState()
    sliding.owners = [1, 0, 2, 0, 1, 0, 0, 2, 1]
    sliding.reserves = [0, 0]
    sliding.currentPlayer = 0
    sliding.positionHistory = [SiruKattamState.positionKey(sliding.owners, currentPlayer: 0)]
    let rejectedSlide = sliding.play(from: 0, to: 8)
    #expect(!rejectedSlide)
    #expect(sliding.owners[0] == 1 && sliding.owners[8] == 1)
}

@Test func siruKattamAIUsesHigherTiersToFindForcedWin() {
    var game = SiruKattamState()
    game.owners = [0, 0, 0, 1, 1, 0, 2, 2, 0]
    game.reserves = [1, 1]
    game.currentPlayer = 0
    game.positionHistory = [SiruKattamState.positionKey(game.owners, currentPlayer: 0)]

    let beginnerMove = SiruKattamAI.chooseMove(for: game, skillTier: 0)
    let intermediateMove = SiruKattamAI.chooseMove(for: game, skillTier: 1)
    let expertMove = SiruKattamAI.chooseMove(for: game, skillTier: 9)

    #expect(beginnerMove?.to == 0)
    #expect(intermediateMove?.to == 5)
    #expect(expertMove?.to == 5)
    #expect(game.legalMoves().contains { $0.from == expertMove?.from && $0.to == expertMove?.to })
}

@Test func chauparTeamAdvancedAIChoosesLegalCapture() {
    guard let targetCell = CharkoniBoardGeometry.trackCell(position: 6, seat: 0),
          let enemyPosition = (1...ChauparTeamState.trackLength).first(where: {
              CharkoniBoardGeometry.trackCell(position: $0, seat: 1) == targetCell
          }) else {
        Issue.record("Each seat's track must include the same Charkoni cells.")
        return
    }

    var game = ChauparTeamState()
    game.positions[0] = [40, 44, 48, 5]
    game.positions[1] = [enemyPosition, 0, 0, 0]
    game.positions[2] = [30, 34, 38, 42]
    game.positions[3] = [0, 0, 0, 0]
    let rolled = game.roll([1, 2, 6])
    #expect(rolled)

    let beginnerMove = ChauparTeamAI.chooseMove(for: game, skillTier: 0)
    let advancedMove = ChauparTeamAI.chooseMove(for: game, skillTier: 5)

    #expect(beginnerMove?.pieceIndex == 0)
    #expect(advancedMove?.pieceIndex == 3)
    #expect(advancedMove?.steps == 1)
    if let advancedMove {
        #expect(game.legalSteps(for: advancedMove.pieceIndex).contains(advancedMove.steps))
        var afterMove = game
        let moved = afterMove.move(pieceIndex: advancedMove.pieceIndex, using: advancedMove.steps)
        #expect(moved)
        #expect(afterMove.positions[1][0] == 0)
    }
}

@Test func panchKoneInitialPositionIsSolverVerifiedAndEveryJumpRemovesOnePeg() {
    let mask = PanchKoneSolitaireEngine.initialMask()
    #expect((0..<10).contains(PanchKoneSolitaireEngine.startingEmptyNode))
    #expect(mask.nonzeroBitCount == 9)
    #expect(PanchKoneSolitaireEngine.isSolvable(mask))
    guard let move = PanchKoneSolitaireEngine.legalMoves(mask: mask).first,
          let next = PanchKoneSolitaireEngine.applying(move, to: mask) else {
        Issue.record("Solver-verified Panch Kone start must have a legal jump.")
        return
    }
    #expect(next.nonzeroBitCount == 8)
    #expect(PanchKoneSolitaireEngine.applying(move, to: next) == nil)
}

@Test func freePlayQuotaPersistsPerGameAndDate() throws {
    let suiteName = "varga.quota.tests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suiteName)!
    defer { defaults.removePersistentDomain(forName: suiteName) }
    let catalog = IndianCatalog.shared
    let freeEntry = catalog.entries.first { $0.tier == .free }!
    let otherFreeEntry = catalog.entries.first { $0.tier == .free && $0.id != freeEntry.id }!
    let date = Date(timeIntervalSince1970: 1_735_689_600)
    let quota = DailyPlayQuotaManager(defaults: defaults)

    for _ in 0..<DailyPlayQuotaManager.freeDailyLimitPerGame {
        #expect(quota.consumePlay(for: freeEntry, entitlement: .free, on: date))
    }
    #expect(!quota.consumePlay(for: freeEntry, entitlement: .free, on: date))
    #expect(DailyPlayQuotaManager(defaults: defaults).remainingPlays(for: freeEntry, entitlement: .free, on: date) == 0)
    #expect(quota.remainingPlays(for: otherFreeEntry, entitlement: .free, on: date) == 3)
    let nextDate = date.addingTimeInterval(86_400)
    #expect(quota.remainingPlays(for: freeEntry, entitlement: .free, on: nextDate) == 3)
    #expect(quota.consumePlay(for: freeEntry, entitlement: .free, on: nextDate))
    let rawData = try #require(defaults.data(forKey: "com.neutronbinary.varga.dailyPlayQuota.v1"))
    let storedCounts = try JSONDecoder().decode([String: Int].self, from: rawData)
    #expect(storedCounts.count == 1)
    #expect(storedCounts.values.first == 1)
    #expect(quota.consumePlay(for: freeEntry, entitlement: .pro, on: date))
}

@Test func campaignProgressAdvancesAndPersistsIndependentlyPerGameAndDifficulty() {
    let suiteName = "varga.campaign.tests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suiteName)!
    defer { defaults.removePersistentDomain(forName: suiteName) }

    var progress = IndianGameCampaignProgress()
    #expect(progress.currentStage(gameID: "pachisi", difficulty: .beginner) == 1)
    #expect(!progress.isCampaignComplete(gameID: "pachisi", difficulty: .beginner))
    let completedFirstWin = progress.recordWin(gameID: "pachisi", difficulty: .beginner)
    #expect(!completedFirstWin)
    #expect(progress.currentStage(gameID: "pachisi", difficulty: .beginner) == 2)
    #expect(progress.currentStage(gameID: "pachisi", difficulty: .expert) == 1)
    #expect(progress.currentStage(gameID: "chaupar", difficulty: .beginner) == 1)

    for _ in 2..<IndianGameCampaignProgress.maximumStage {
        let campaignComplete = progress.recordWin(gameID: "pachisi", difficulty: .beginner)
        #expect(!campaignComplete)
    }
    #expect(progress.currentStage(gameID: "pachisi", difficulty: .beginner) == IndianGameCampaignProgress.maximumStage)
    let completedFinalWin = progress.recordWin(gameID: "pachisi", difficulty: .beginner)
    #expect(completedFinalWin)
    #expect(progress.isCampaignComplete(gameID: "pachisi", difficulty: .beginner))
    #expect(progress.currentStage(gameID: "pachisi", difficulty: .beginner) == IndianGameCampaignProgress.maximumStage)

    progress.save(defaults: defaults)
    let reloaded = IndianGameCampaignProgress.load(defaults: defaults)
    #expect(reloaded.currentStage(gameID: "pachisi", difficulty: .beginner) == IndianGameCampaignProgress.maximumStage)
    #expect(reloaded.isCampaignComplete(gameID: "pachisi", difficulty: .beginner))
    #expect(reloaded.currentStage(gameID: "pachisi", difficulty: .expert) == 1)
    #expect(reloaded.currentStage(gameID: "chaupar", difficulty: .beginner) == 1)
}

@Test func stageProfileRaisesChallengeWithinSafeBounds() {
    let first = IndianGameStageProfile(stage: 1)
    let fourth = IndianGameStageProfile(stage: 4)
    let seventh = IndianGameStageProfile(stage: 7)
    let final = IndianGameStageProfile(stage: 10)

    #expect(IndianGameStageProfile(stage: 0).stage == 1)
    #expect(IndianGameStageProfile(stage: 99).stage == IndianGameStageProfile.maximumStage)
    #expect(first.effectiveDifficulty(for: .beginner) == .beginner)
    #expect(fourth.effectiveDifficulty(for: .beginner) == .beginner)
    #expect(seventh.effectiveDifficulty(for: .beginner) == .beginner)
    #expect(fourth.strategyTier(for: .beginner) > first.strategyTier(for: .beginner))
    #expect(seventh.strategyTier(for: .beginner) > fourth.strategyTier(for: .beginner))
    #expect(first.strategyTier(for: .expert) > first.strategyTier(for: .beginner))
    #expect(first.opponentPieceCount(maximum: 4) == 1)
    #expect(fourth.opponentPieceCount(maximum: 4) == 2)
    #expect(seventh.opponentPieceCount(maximum: 4) == 3)
    #expect(final.opponentPieceCount(maximum: 4) == 4)
    #expect(final.maximumRaceBonusRolls > first.maximumRaceBonusRolls)
    #expect(final.carromCounterShotChance(for: .beginner) > first.carromCounterShotChance(for: .beginner))
}

@MainActor
@Test func responsiveBoardSizingKeepsValidAspectRatiosAndFallsBackForInvalidValues() {
    let pallanguzhiLayout = PasaCowrieResponsiveBoardModifier(maxWidth: 620, aspectRatio: 1.55, minimumWidth: 370)
    #expect(pallanguzhiLayout.maxWidth == 620)
    #expect(pallanguzhiLayout.aspectRatio == 1.55)
    #expect(pallanguzhiLayout.minimumWidth == 370)
    #expect(PasaCowrieResponsiveBoardModifier(maxWidth: 300, minimumWidth: 400).minimumWidth == 300)
    #expect(PasaCowrieResponsiveBoardModifier(aspectRatio: 0).aspectRatio == 1)
    #expect(PasaCowrieResponsiveBoardModifier(aspectRatio: .infinity).aspectRatio == 1)
}

@Test func entitlementServiceStartsFreeWithoutTestUnlock() async {
    let service = StoreKit2EntitlementService()
    #expect(await service.currentTier() == .free)
}

@Test func graphWarAIProducesLegalDifficultyAwareMoves() {
    let nonGraphIDs: Set<String> = [
        "chaturanga", "ashtapada", "dasapada", "chomal_ishto",
        "pachisi", "chaupar", "dayakattai", "gyan_chauper",
        "pallanguzhi", "carrom_strike",
    ]
    for entry in IndianCatalog.shared.entries where !nonGraphIDs.contains(entry.id) {
        for level in DifficultyLevel.allCases {
            let spec = IndianGamesLibrary.graphWarSpec(for: entry.id, level: level, seed: 42)
            for stage in [1, 4, 7, 10] {
                guard let move = GraphWarAI.chooseMove(spec: spec, owners: spec.initialOwners, level: level, seed: 42, stage: stage) else {
                    Issue.record("AI produced no opening move for \(entry.id) at \(level), stage \(stage).")
                    continue
                }
                #expect(spec.initialOwners[move.from] == 2)
                #expect(spec.initialOwners[move.to] == 0)
                if let captured = move.capturedNode {
                    #expect(spec.initialOwners[captured] == 1)
                } else {
                    #expect(spec.edges.contains { ($0.0 == move.from && $0.1 == move.to) || ($0.1 == move.from && $0.0 == move.to) })
                }
            }
        }
    }
}

@Test func chaturangaEngineFindsOpeningMovesForEveryPawnAndHorse() {
    let spec = IndianGamesLibrary.board8x8Spec(for: "chaturanga", level: .beginner, seed: 42)

    for column in 0..<8 {
        #expect(ChaturangaEngine.legalDestinations(on: spec.initialBoard, from: (6, column)).contains { $0.0 == 5 && $0.1 == column })
    }
    #expect(ChaturangaEngine.legalDestinations(on: spec.initialBoard, from: (7, 1)).contains { $0.0 == 5 && $0.1 == 0 })
    #expect(ChaturangaEngine.legalDestinations(on: spec.initialBoard, from: (7, 1)).contains { $0.0 == 5 && $0.1 == 2 })
    #expect(ChaturangaEngine.legalDestinations(on: spec.initialBoard, from: (7, 2)).contains { $0.0 == 5 && $0.1 == 0 })
    #expect(ChaturangaEngine.legalDestinations(on: spec.initialBoard, from: (7, 2)).contains { $0.0 == 5 && $0.1 == 4 })
    #expect(ChaturangaEngine.legalDestinations(on: spec.initialBoard, from: (7, 0)).isEmpty)
    #expect(ChaturangaEngine.legalDestinations(on: spec.initialBoard, from: (7, 3)).isEmpty)
    #expect(!ChaturangaEngine.isLegalMove(on: spec.initialBoard, from: (7, 0), to: (5, 0)))
    #expect(ChaturangaEngine.legalDestinations(on: spec.initialBoard, from: (-1, 0)).isEmpty)
}

@Test func chaturangaHintsHonorSelectedPiecesAndEveryPieceHasLegalHints() {
    let spec = IndianGamesLibrary.board8x8Spec(for: "chaturanga", level: .beginner, seed: 42)
    let selectedGaja = ChaturangaEngine.hintMove(on: spec.initialBoard, forGold: true, preferredFrom: (7, 2))

    #expect(selectedGaja?.from.0 == 7)
    #expect(selectedGaja?.from.1 == 2)
    if let selectedGaja {
        #expect(ChaturangaEngine.isLegalMove(on: spec.initialBoard, from: selectedGaja.from, to: selectedGaja.to))
    }

    for kind in [ChaturangaPiece.Kind.raja, .mantri, .gaja, .ashva, .ratha, .padati] {
        var board = Array(repeating: [ChaturangaPiece?](repeating: nil, count: 8), count: 8)
        board[3][3] = ChaturangaPiece(kind: kind, isGold: true)
        guard let move = ChaturangaEngine.hintMove(on: board, forGold: true, preferredFrom: (3, 3)) else {
            Issue.record("Expected a legal \(kind.rawValue) hint.")
            continue
        }
        #expect(move.from.0 == 3 && move.from.1 == 3)
        #expect(ChaturangaEngine.isLegalMove(on: board, from: move.from, to: move.to))
    }

    let sapphireHint = ChaturangaEngine.hintMove(on: spec.initialBoard, forGold: false)
    if let sapphireHint {
        #expect(spec.initialBoard[sapphireHint.from.0][sapphireHint.from.1]?.isGold == false)
        #expect(ChaturangaEngine.isLegalMove(on: spec.initialBoard, from: sapphireHint.from, to: sapphireHint.to))
    } else {
        Issue.record("Sapphire should have an opening legal move for the computer.")
    }
}

@Test func graphWarAIHonorsForcedCaptureContinuation() {
    let spec = GraphWarSpec(
        puzzleID: "test_chain",
        nodes: (0..<3).map { BoardNode(id: $0, x: Double($0) / 2, y: 0.5) },
        edges: [(0, 2)],
        jumps: [JumpTriple(0, 1, 2)],
        initialOwners: [2, 1, 0],
        initialDropReserve: 0,
        isHuntGame: false,
        captureTargetToWin: 0,
        isConcentricCircle: false,
        ringCount: 0
    )
    #expect(GraphWarAI.chooseMove(spec: spec, owners: [2, 1, 0], level: .expert, forcedFrom: 0) == GraphWarAIMove(from: 0, to: 2, capturedNode: 1))
}

@Test func higherGraphWarDifficultyFindsImmediateAlignment() {
    let spec = GraphWarSpec(
        puzzleID: "tant_fant",
        nodes: (0..<9).map { BoardNode(id: $0, x: Double($0 % 3) / 2, y: Double($0 / 3) / 2) },
        edges: [(3, 4), (3, 2)],
        jumps: [],
        initialOwners: [],
        initialDropReserve: 0,
        isHuntGame: false,
        captureTargetToWin: 0,
        isConcentricCircle: false,
        ringCount: 0
    )
    let owners = [2, 2, 0, 2, 0, 0, 1, 1, 0]
    #expect(GraphWarAI.chooseMove(spec: spec, owners: owners, level: .beginner)?.to == 4)
    #expect(GraphWarAI.chooseMove(spec: spec, owners: owners, level: .intermediate)?.to == 2)
}

@Test func tantFantOpeningAllowsPlayerMoveAndLegalOpponentReply() {
    let spec = IndianGamesLibrary.graphWarSpec(for: "tant_fant", level: .beginner, seed: 42)
    var owners = spec.initialOwners
    let playerFrom = 6
    let playerTo = 3

    #expect(spec.edges.contains { ($0.0 == playerFrom && $0.1 == playerTo) || ($0.1 == playerFrom && $0.0 == playerTo) })
    #expect(owners[playerFrom] == 1)
    #expect(owners[playerTo] == 0)
    owners[playerFrom] = 0
    owners[playerTo] = 1

    guard let response = GraphWarAI.chooseMove(spec: spec, owners: owners, level: .beginner, seed: 42) else {
        Issue.record("Tant Fant AI should have a legal reply after the player's opening move.")
        return
    }
    #expect(owners[response.from] == 2)
    #expect(owners[response.to] == 0)
    #expect(spec.edges.contains { ($0.0 == response.from && $0.1 == response.to) || ($0.1 == response.from && $0.0 == response.to) })
}

@MainActor
@Test func raceGamesInitializeInTheSameStateUsedByReset() {
    #expect(CowrieRaceBoardView.startingPosition(for: "pachisi") == 0)
    #expect(CowrieRaceBoardView.startingPosition(for: "chaupar") == 1)
    #expect(CowrieRaceBoardView.initialPositions(for: "pachisi", maximumPieces: 4, stage: 1) == [0])
    #expect(CowrieRaceBoardView.initialPositions(for: "pachisi", maximumPieces: 4, stage: 4) == [0, 0])
    #expect(CowrieRaceBoardView.initialPositions(for: "pachisi", maximumPieces: 4, stage: 10) == [0, 0, 0, 0])

    let dayakattai = IndianGamesLibrary.spiralRaceSpec(for: "dayakattai", level: .beginner, seed: 42)
    let dayakattaiPositions = AshtapadaSpiralBoardView.initialPositions(
        for: "dayakattai",
        piecesPerPlayer: dayakattai.piecesPerPlayer,
        playerCount: 2
    )
    #expect(dayakattaiPositions == Array(repeating: Array(repeating: -1, count: dayakattai.piecesPerPlayer), count: 2))
    #expect(AshtapadaSpiralBoardView.initialPositions(for: "ashtapada", piecesPerPlayer: 2, playerCount: 2) == [[0, -1], [0, -1]])
}

@Test func privacyAndDisclaimersInvariants() {
    let registry = PasaCowrieLegalRegistry.shared
    #expect(registry.sections.count >= 8)

    let privacySections = registry.sections(for: .privacy)
    #expect(privacySections.count >= 3)
    let allPrivacyText = privacySections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
    #expect(allPrivacyText.contains("zero telemetry") || allPrivacyText.contains("on-device"))
    #expect(allPrivacyText.contains("coppa"))
    #expect(allPrivacyText.contains("storekit"))

    let disclaimerSections = registry.sections(for: .disclaimers)
    #expect(disclaimerSections.count >= 3)
    let allDisclaimerText = disclaimerSections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
    #expect(allDisclaimerText.contains("wager") || allDisclaimerText.contains("cash prizes"))
    #expect(allDisclaimerText.contains("historical") || allDisclaimerText.contains("traditional"))
    #expect(allDisclaimerText.contains("random outcomes") || allDisclaimerText.contains("local randomization"))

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

@Test func cowrieRaceDiceConsistencyAcrossGames() {
    // Gyan Chauper: 6 cowries cast, returning 6 faces and steps in [1, 2, 3, 4, 6]
    for _ in 0..<100 {
        let roll = CowrieRaceBoardView.throwRaceDice(gameID: "gyan_chauper", diceLabels: ["1", "2", "3", "4", "6"])
        guard let faces = roll.cowrieFaces else {
            Issue.record("Gyan Chauper must return 6 cowrie faces")
            return
        }
        #expect(faces.count == 6)
        #expect([1, 2, 3, 4, 6].contains(roll.step))
        if roll.bonus {
            #expect(roll.step == 6)
        }
    }

    // Pachisi: 6 cowries cast, returning 6 faces and steps in [2, 3, 4, 5, 6, 10, 25]
    for _ in 0..<100 {
        let roll = CowrieRaceBoardView.throwRaceDice(gameID: "pachisi", diceLabels: ["2", "3", "4", "5", "6", "10", "25"])
        guard let faces = roll.cowrieFaces else {
            Issue.record("Pachisi must return 6 cowrie faces")
            return
        }
        #expect(faces.count == 6)
        #expect([2, 3, 4, 5, 6, 10, 25].contains(roll.step))
        if [6, 10, 25].contains(roll.step) {
            #expect(roll.bonus == true)
        }
    }

    // Chaupar: 3 stick dice, nil cowrie faces, valid totals
    for _ in 0..<50 {
        let roll = CowrieRaceBoardView.throwRaceDice(gameID: "chaupar", diceLabels: ["1", "2", "5", "6"])
        #expect(roll.cowrieFaces == nil)
        #expect(roll.step >= 3 && roll.step <= 18)
    }
}

@Test func kaooaReverseJumpsAndHuntSideImmunity() {
    let kaooa = IndianGamesLibrary.graphWarSpec(for: "kaooa", level: .beginner, seed: 42)
    #expect(kaooa.isHuntGame)
    // Both outer->inner and inner->outer star-chord jumps must exist (10 total)
    #expect(kaooa.jumps.count == 20) // 10 outer/inner ring + 10 star-chord jumps

    // Side 1 (Crows) must never be given jump-captures in hunt games
    var owners = Array(repeating: 0, count: 10)
    owners[0] = 1
    owners[5] = 2
    owners[6] = 0
    if let aiMove = GraphWarAI.chooseMove(spec: kaooa, owners: owners, level: .beginner, stage: 1) {
        #expect(aiMove.capturedNode == nil || owners[aiMove.from] == 2)
    }
}

@Test func chauparTeamPrefersSingleDieMatchOverMultiDieSum() {
    var state = ChauparTeamState()
    state.remainingDice = [1, 5, 6]
    state.hasRolled = true
    state.positions[0] = [5, 0, 0, 0]
    let moved = state.move(pieceIndex: 0, using: 6)
    #expect(moved)
    #expect(state.remainingDice.sorted() == [1, 5])
}

@MainActor
@Test func spiralRaceGamesSupport2To4PlayersSafely() {
    for gameID in ["ashtapada", "dasapada", "chomal_ishto", "dayakattai"] {
        let spec = IndianGamesLibrary.spiralRaceSpec(for: gameID, level: .beginner, seed: 42)
        #expect(spec.playerPaths.count == 4)
        for count in 2...4 {
            let pos = AshtapadaSpiralBoardView.initialPositions(for: gameID, piecesPerPlayer: spec.piecesPerPlayer, playerCount: count)
            #expect(pos.count == count)
            for p in 0..<count {
                #expect(spec.playerPaths.indices.contains(p))
                #expect(!pos[p].isEmpty)
            }
        }
    }
}

@Test func testPlanCatalogFreeCountAndCampaignStageBounds() throws {
    let entries = IndianCatalog.shared.entries
    let freeCount = entries.filter { $0.tier == .free }.count
    #expect(entries.count == 23)
    #expect(freeCount > 0 && freeCount < entries.count)
    let progress = IndianGameCampaignProgress()
    for entry in entries {
        for diff in DifficultyLevel.allCases {
            let st = progress.currentStage(gameID: entry.id, difficulty: diff)
            #expect((1...IndianGameCampaignProgress.maximumStage).contains(st))
        }
    }
    let planURL = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .appendingPathComponent("TestPlan.xctestplan")
    let planData = try Data(contentsOf: planURL)
    let planJSON = try JSONSerialization.jsonObject(with: planData) as? [String: Any]
    let configs = planJSON?["configurations"] as? [[String: Any]]
    let targets = planJSON?["testTargets"] as? [[String: Any]]
    #expect((configs?.count ?? 0) >= 2)
    #expect((targets?.count ?? 0) == 1)
}
