import Foundation
import Testing
import SpatialPackingKit
import SpatialPackingUI

@Suite("Spatial Practice Campaign and Session")
struct SpatialPackingUITests {
    @Test("Training levels are deterministic and solver-certified before exposure")
    func trainingCatalogCertificates() throws {
        let first = try SpatialTrainingCatalog.verifiedDominoLevels()
        let second = try SpatialTrainingCatalog.verifiedDominoLevels()

        #expect(first.count == 3)
        #expect(first.map(\.id) == second.map(\.id))
        #expect(first.map(\.problem.stableDigest) == second.map(\.problem.stableDigest))
        #expect(first.allSatisfy { $0.startCertificate.verifies(for: $0.problem) })
        #expect(first.map { $0.problem.board.usableCells.count } == [4, 6, 8])
    }

    @Test("Practice deep links accept only the three solver-certified stages")
    func practiceRouteValidation() throws {
        for stage in 1...3 {
            let url = try #require(SpatialPracticeRoute.url(for: stage))
            #expect(SpatialPracticeRoute.stage(from: url) == stage)
        }
        #expect(SpatialPracticeRoute.url(for: 0) == nil)
        #expect(SpatialPracticeRoute.stage(from: URL(string: "spatialform://practice/4")!) == nil)
        #expect(SpatialPracticeRoute.stage(from: URL(string: "https://example.com/practice/1")!) == nil)
    }

    @Test("Privacy notices state local storage, shortcut, purchase, and geometry limits")
    func privacyNoticeCapabilityDisclosure() {
        let registry = SpatialPackingLegalRegistry.shared
        let noticeText = registry.sections.flatMap { [$0.title, $0.summary] + $0.details }
            .joined(separator: " ")
            .lowercased()

        #expect(registry.sections.count == 5)
        #expect(registry.sections(for: .privacy).count == 3)
        #expect(registry.sections(for: .disclaimers).count == 2)
        #expect(noticeText.contains("local app preferences"))
        #expect(noticeText.contains("app shortcut"))
        #expect(noticeText.contains("no purchase products"))
        #expect(noticeText.contains("145 cells") && noticeText.contains("125 cells"))
        #expect(noticeText.contains("no ada") || noticeText.contains("no wcag"))
    }

    @MainActor
    @Test("Practice progression persists and caps at the configured maximum")
    func practiceProgressPersistence() throws {
        let suiteName = "SpatialPackingTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let first = SpatialPracticeProgressStore(defaults: defaults, key: "progress", maximumStage: 3)
        #expect(first.highestUnlockedStage == 1)
        first.unlock(stage: 2, maximumStage: 3)
        #expect(first.highestUnlockedStage == 2)

        let reopened = SpatialPracticeProgressStore(defaults: defaults, key: "progress", maximumStage: 3)
        #expect(reopened.highestUnlockedStage == 2)
        reopened.unlock(stage: 99, maximumStage: 3)
        #expect(reopened.highestUnlockedStage == 3)
        reopened.reset()
        #expect(reopened.highestUnlockedStage == 1)
    }

    @MainActor
    @Test("Session validates placement, solver hint, undo, reset, and completion")
    func interactiveSessionTransitions() async throws {
        let level = try #require(SpatialTrainingCatalog.verifiedDominoLevels().first)
        let session = try PackingGameSession(level: level)

        #expect(session.remainingPieces.count == 2)
        session.selectPiece(level.problem.pieces[0].id)
        #expect(!session.legalPlacementOptions.isEmpty)
        let firstPlacement = try #require(session.legalPlacementOptions.first)
        session.place(firstPlacement)
        #expect(session.placements.count == 1)
        let foundHint = await session.requestHint()
        #expect(foundHint)
        let hint = try #require(session.suggestedPlacement)
        session.place(hint)

        #expect(session.isComplete)
        #expect(session.placements.count == level.problem.pieces.count)
        session.undo()
        #expect(!session.isComplete)
        #expect(session.placements.count == 1)
        session.reset()
        #expect(session.placements.isEmpty)
        #expect(!session.isComplete)
    }

    @MainActor
    @Test("Selected pieces rotate in quarter turns and dragged pieces place only legally")
    func pieceRotationAndDragPlacement() throws {
        let level = try #require(SpatialTrainingCatalog.verifiedDominoLevels().first)
        let session = try PackingGameSession(level: level)
        let firstPiece = try #require(level.problem.pieces.first)
        let secondPiece = try #require(level.problem.pieces.dropFirst().first)

        session.selectPiece(firstPiece.id)
        let initialOrientation = try #require(session.selectedOrientation)
        let initialMatrix = initialOrientation.matrix
        let expectedQuarterTurn = try LatticeTransform(
            dimension: .twoD,
            matrix: [-initialMatrix[2], -initialMatrix[3], initialMatrix[0], initialMatrix[1]],
        )
        session.rotateSelectedPiece()
        #expect(session.selectedOrientation == expectedQuarterTurn)
        session.rotateSelectedPiece()
        session.rotateSelectedPiece()
        session.rotateSelectedPiece()
        #expect(session.selectedOrientation == initialOrientation)

        let target = GridCoordinate(x: 0, y: 0)
        #expect(session.dropPiece(secondPiece.id, at: target))
        #expect(session.placements.count == 1)
        #expect(session.placements.first?.pieceID == secondPiece.id)
        #expect(session.placements.first?.occupiedCells.contains(target) == true)
        let mistakesBeforeInvalidDrop = session.mistakes
        #expect(!session.dropPiece(firstPiece.id, at: target))
        #expect(session.placements.count == 1)
        #expect(session.mistakes == mistakesBeforeInvalidDrop)
    }

    @MainActor
    @Test("Tapping a 3D piece cycles 90-degree rotations across all axes")
    func threeDimensionalTapRotationCyclesAxes() throws {
        let definition = try #require(SpatialVerifiedCatalog.packingDefinitions.first { $0.dimension == .threeD })
        let session = try PackingGameSession(level: SpatialTrainingLevel(definition: definition))
        let piece = try #require(session.remainingPieces.first)

        session.selectPiece(piece.id)
        session.rotateSelectedPiece()
        #expect(session.statusMessage.contains("X-axis"))
        session.rotateSelectedPiece()
        #expect(session.statusMessage.contains("Y-axis"))
        session.rotateSelectedPiece()
        #expect(session.statusMessage.contains("Z-axis"))
    }
}
