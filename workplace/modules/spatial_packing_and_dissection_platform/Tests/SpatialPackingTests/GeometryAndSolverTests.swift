import Foundation
import SpatialPackingUI
import Testing
@testable import SpatialPackingKit

@Suite("Spatial Packing Geometry and Solver Invariants")
struct GeometryAndSolverTests {
    @Test("Responsive packing cells stay square and within compact and regular board bounds")
    func responsiveBoardCellSizing() {
        let compactSquare = SpatialDesignTokens.boardCellSide(rows: 5, columns: 5, maxSide: SpatialDesignTokens.compactBoardMaxSide)
        #expect(compactSquare == SpatialDesignTokens.minTapTarget)

        let compactDense = SpatialDesignTokens.boardCellSide(rows: 10, columns: 10, maxSide: SpatialDesignTokens.compactBoardMaxSide)
        #expect(compactDense < SpatialDesignTokens.minTapTarget)
        #expect(compactDense * 10 + 16 + 9 * 3 <= SpatialDesignTokens.compactBoardMaxSide)

        let regularWithLabels = SpatialDesignTokens.boardCellSide(
            rows: 10,
            columns: 10,
            maxSide: SpatialDesignTokens.regularBoardMaxSide,
            showsCoordinateLabels: true,
        )
        #expect(regularWithLabels * 10 + 16 + 18 + 3 + 9 * 3 <= SpatialDesignTokens.regularBoardMaxSide)
        #expect(regularWithLabels * 10 + 16 + 20 + 4 + 9 * 4 <= SpatialDesignTokens.regularBoardMaxSide)
        #expect(SpatialDesignTokens.boardCellSide(rows: 0, columns: 4, maxSide: 300) == 0)
    }

    @Test("Campaign progress is isolated per difficulty and migrates legacy beginner progress")
    @MainActor
    func campaignProgressTracks() {
        let suiteName = "SpatialPackingProgressTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }
        defaults.set(4, forKey: "campaign")

        let progress = SpatialPracticeProgressStore(defaults: defaults, key: "campaign")
        #expect(progress.highestUnlockedStages[.beginner] == 4)
        #expect(progress.isUnlocked(stage: 4, difficulty: .beginner))
        #expect(!progress.isUnlocked(stage: 5, difficulty: .beginner))
        #expect(progress.isUnlocked(stage: 31, difficulty: .intermediate))
        #expect(!progress.isUnlocked(stage: 32, difficulty: .intermediate))
        #expect(progress.isUnlocked(stage: 69, difficulty: .expert))
        #expect(!progress.isUnlocked(stage: 70, difficulty: .expert))

        defaults.set(34, forKey: "campaign-intermediate")
        let intermediateMigration = SpatialPracticeProgressStore(defaults: defaults, key: "campaign-intermediate")
        #expect(intermediateMigration.isUnlocked(stage: 30, difficulty: .beginner))
        #expect(!intermediateMigration.isUnlocked(stage: 31, difficulty: .beginner))
        #expect(intermediateMigration.isUnlocked(stage: 34, difficulty: .intermediate))
        #expect(!intermediateMigration.isUnlocked(stage: 35, difficulty: .intermediate))
        #expect(intermediateMigration.isUnlocked(stage: 69, difficulty: .expert))

        progress.unlock(stage: 5, difficulty: .beginner)
        #expect(progress.isUnlocked(stage: 5, difficulty: .beginner))
        #expect(!progress.isUnlocked(stage: 32, difficulty: .intermediate))

        let restored = SpatialPracticeProgressStore(defaults: defaults, key: "campaign")
        #expect(restored.isUnlocked(stage: 5, difficulty: .beginner))
        #expect(!restored.isUnlocked(stage: 6, difficulty: .beginner))
        restored.reset()
        #expect(restored.isUnlocked(stage: 1, difficulty: .beginner))
        #expect(restored.isUnlocked(stage: 31, difficulty: .intermediate))
        #expect(!restored.isUnlocked(stage: 5, difficulty: .beginner))
    }

    @Test("Dissection area presentation converts doubled integer area into square units")
    func areaDescriptionUsesPlayerFacingUnits() {
        #expect(SpatialDesignTokens.areaDescription(areaTwice: 7) == "3.5 square grid units")
        #expect(SpatialDesignTokens.areaDescription(areaTwice: 8) == "4 square grid units")
        #expect(SpatialDesignTokens.areaDescription(areaTwice: 0) == "0 square grid units")
    }

    @Test("Pieces normalize integer coordinates and reject duplicate cells")
    func pieceNormalizationAndValidation() throws {
        let piece = try LatticePiece(
            id: "domino",
            dimension: .twoD,
            cells: [GridCoordinate(x: 8, y: 13), GridCoordinate(x: 9, y: 13)],
        )
        #expect(piece.cells == [GridCoordinate(x: 0, y: 0), GridCoordinate(x: 1, y: 0)])
        #expect(throws: GeometryError.duplicateCell) {
            try LatticePiece(id: "duplicate", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 0)])
        }
        #expect(throws: GeometryError.coordinateOutOfBounds) {
            try LatticePiece(
                id: "oversized-span",
                dimension: .twoD,
                cells: [.init(x: -1_000_000, y: 0), .init(x: 1_000_000, y: 0)],
            )
        }
    }

    @Test("Orientation sets contain D4, one-sided rotations, and 24 proper cube rotations")
    func orientationGroups() throws {
        let free = try LatticeTransform.twoDimensional(allowReflections: true)
        let oneSided = try LatticeTransform.twoDimensional(allowReflections: false)
        let cube = try LatticeTransform.properCubeRotations()

        #expect(free.count == 8)
        #expect(Set(free.map(\.stableKey)).count == 8)
        #expect(oneSided.count == 4)
        #expect(oneSided.allSatisfy { $0.determinant == 1 })
        #expect(cube.count == 24)
        #expect(Set(cube.map(\.stableKey)).count == 24)
        #expect(cube.allSatisfy { $0.determinant == 1 })
    }

    @Test("Only solver-certified families are playable; quarantined and deferred families remain gated")
    func catalogPlayabilityGate() {
        #expect(SpatialPuzzleCatalog.allFamilies.count == 17)
        #expect(Set(SpatialPuzzleCatalog.playableFamilies.map(\.family)) == SpatialVerifiedCatalog.certifiedFamilies)
        #expect(SpatialPuzzleCatalog.playableFamilies.count == 13)
        #expect(
            SpatialPuzzleCatalog.allFamilies.filter { $0.availability == .geometryQuarantined }.map(\.family)
                == [.twentyNinePentacubes, .hoffmanPackingCandidate],
        )
        #expect(
            SpatialPuzzleCatalog.allFamilies.filter { $0.availability == .researchCandidate }.map(\.family)
                == [.dudeneyHaberdasher, .samLoydFivePieceDissection],
        )
    }

    @Test("One-sided pieces reject reflections and malformed decoded orientations")
    func oneSidedAndDecodedOrientationValidation() throws {
        let piece = try LatticePiece(
            id: "one-sided",
            dimension: .twoD,
            cells: [.init(x: 0, y: 0), .init(x: 1, y: 0)],
            orientationPolicy: .oneSided,
        )
        let reflection = try LatticeTransform(dimension: .twoD, matrix: [-1, 0, 0, 1])
        #expect(throws: GeometryError.invalidOrientation) {
            try piece.orientedCells(using: reflection)
        }

        let malformed = Data("{\"dimension\":2,\"matrix\":[2,0,0,1]}".utf8)
        #expect(throws: (any Error).self) {
            try JSONDecoder().decode(LatticeTransform.self, from: malformed)
        }
    }

    @Test("Exact volume rejects an impossible 29 pentacube 5x5x5 frame")
    func impossibleTwentyNinePentacubeFrame() throws {
        let pentacube = [
            GridCoordinate(x: 0, y: 0, z: 0),
            GridCoordinate(x: 1, y: 0, z: 0),
            GridCoordinate(x: 2, y: 0, z: 0),
            GridCoordinate(x: 0, y: 1, z: 0),
            GridCoordinate(x: 0, y: 0, z: 1),
        ]
        let pieces = try (0..<29).map { index in
            try LatticePiece(id: "pentacube-\(index)", dimension: .threeD, cells: pentacube)
        }
        let board = try BoardMask(id: "5-cube", dimension: .threeD, usableCells: cubeCells(x: 5, y: 5, z: 5))

        do {
            _ = try PackingProblem(id: "impossible-29-in-5-cube", board: board, pieces: pieces)
            Issue.record("The 145-cell piece set must not fit in a 125-cell board.")
        } catch let error as GeometryError {
            #expect(error == .volumeMismatch(pieceCells: 145, boardCells: 125))
        }
    }

    @Test("The revised 6x5x5 mask has exact volume but remains uncertified")
    func revisedPentacubeMaskVolumeOnly() throws {
        let allCells = cubeCells(x: 6, y: 5, z: 5)
        let voidCells = Set((0..<5).map { GridCoordinate(x: $0, y: 0, z: 0) })
        let candidateMask = try BoardMask(
            id: "research-candidate-6x5x5",
            dimension: .threeD,
            usableCells: allCells.filter { !voidCells.contains($0) },
        )

        #expect(candidateMask.usableCells.count == 145)
    }

    @Test("Two dominoes certify an exact 2x2 cover and detect certificate tampering")
    func twoDimensionalCertificateReplay() throws {
        let board = try BoardMask(id: "square-2", dimension: .twoD, usableCells: squareCells(size: 2))
        let pieces = try ["A", "B"].map { id in
            try LatticePiece(id: id, dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0)])
        }
        let problem = try PackingProblem(id: "two-domino-square", board: board, pieces: pieces)

        guard case let .solved(certificate) = ExactCoverSolver().solve(problem, maximumNodes: 10_000) else {
            Issue.record("The 2x2 two-domino fixture should solve.")
            return
        }
        #expect(certificate.verifies(for: problem))
        #expect(certificate.placements.count == 2)
        #expect(ExactCoverSolver().solve(problem, maximumNodes: 10_000) == .solved(certificate))

        let encoded = try JSONEncoder().encode(certificate)
        let decoded = try JSONDecoder().decode(SolutionCertificate.self, from: encoded)
        #expect(decoded.verifies(for: problem))

        var object = try #require(JSONSerialization.jsonObject(with: encoded) as? [String: Any])
        var placements = try #require(object["placements"] as? [[String: Any]])
        placements[0]["translation"] = ["x": 9, "y": 9, "z": 0]
        object["placements"] = placements
        let tamperedData = try JSONSerialization.data(withJSONObject: object)
        let tampered = try JSONDecoder().decode(SolutionCertificate.self, from: tamperedData)
        #expect(!tampered.verifies(for: problem))

        placements.removeLast()
        object["placements"] = placements
        let incompleteData = try JSONSerialization.data(withJSONObject: object)
        let incomplete = try JSONDecoder().decode(SolutionCertificate.self, from: incompleteData)
        #expect(!incomplete.verifies(for: problem))
    }

    @Test("Eight monominoes certify a 2x2x2 cube")
    func threeDimensionalCertificate() throws {
        let board = try BoardMask(id: "cube-2", dimension: .threeD, usableCells: cubeCells(x: 2, y: 2, z: 2))
        let pieces = try (0..<8).map { index in
            try LatticePiece(id: "unit-\(index)", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0)])
        }
        let problem = try PackingProblem(id: "eight-units", board: board, pieces: pieces)

        guard case let .solved(certificate) = ExactCoverSolver().solve(problem, maximumNodes: 100_000) else {
            Issue.record("Eight monominoes should cover a 2x2x2 cube.")
            return
        }
        #expect(certificate.verifies(for: problem))
        #expect(Set(certificate.placements.flatMap(\.occupiedCells)) == Set(board.usableCells))
    }

    @Test("Exact cover respects a board mask with an explicit hole")
    func holedBoardCertificate() throws {
        let hole = GridCoordinate(x: 1, y: 1)
        let boardCells = squareCells(size: 2).filter { $0 != hole }
        let board = try BoardMask(id: "square-with-hole", dimension: .twoD, usableCells: boardCells)
        let pieces = try (0..<3).map { index in
            try LatticePiece(id: "unit-\(index)", dimension: .twoD, cells: [.init(x: 0, y: 0)])
        }
        let problem = try PackingProblem(id: "three-units-around-hole", board: board, pieces: pieces)

        guard case let .solved(certificate) = ExactCoverSolver().solve(problem, maximumNodes: 10_000) else {
            Issue.record("Three monominoes should cover the explicit three-cell mask.")
            return
        }
        #expect(certificate.verifies(for: problem))
        #expect(!certificate.placements.flatMap(\.occupiedCells).contains(hole))
    }

    @Test("Solver-backed hints are deterministic, legal, and reject invalid partial states")
    func deterministicHintsFromPartialPlacements() throws {
        let board = try BoardMask(id: "square-2", dimension: .twoD, usableCells: squareCells(size: 2))
        let pieces = try ["A", "B"].map { id in
            try LatticePiece(id: id, dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0)])
        }
        let problem = try PackingProblem(id: "hint-domino-square", board: board, pieces: pieces)
        let solver = ExactCoverSolver()
        let first = solver.hint(for: problem, maximumNodes: 10_000)
        let repeated = solver.hint(for: problem, maximumNodes: 10_000)

        #expect(first == repeated)
        guard case let .placement(firstPlacement) = first else {
            Issue.record("An empty but solvable board should provide a placement hint.")
            return
        }
        #expect(PackingValidator.isValidPartial(placements: [firstPlacement], for: problem))

        guard case .placement = solver.hint(for: problem, currentPlacements: [firstPlacement], maximumNodes: 10_000) else {
            Issue.record("A partially filled solvable board should provide the remaining placement.")
            return
        }
        #expect(solver.hint(for: problem, currentPlacements: [firstPlacement, firstPlacement], maximumNodes: 10_000) == .invalidPartialState)
    }

    @Test("Unsatisfiable, placement-limit, node-budget, and cancellation results remain distinct")
    func boundedSearchOutcomes() throws {
        let board = try BoardMask(id: "square-2", dimension: .twoD, usableCells: squareCells(size: 2))
        let tPiece = try LatticePiece(
            id: "T",
            dimension: .twoD,
            cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 2, y: 0), .init(x: 1, y: 1)],
        )
        let impossible = try PackingProblem(id: "t-in-2-square", board: board, pieces: [tPiece])
        #expect(ExactCoverSolver().solve(impossible, maximumNodes: 100) == .unsatisfiable(nodesVisited: 1))

        let dominoes = try ["A", "B"].map { id in
            try LatticePiece(id: id, dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0)])
        }
        let solvable = try PackingProblem(id: "two-domino-square", board: board, pieces: dominoes)
        #expect(ExactCoverSolver(maximumPlacementRows: 1).solve(solvable, maximumNodes: 100) == .placementLimitExceeded)
        #expect(ExactCoverSolver().solve(solvable, maximumNodes: 1) == .nodeBudgetExceeded(nodesVisited: 1))
        #expect(ExactCoverSolver().solve(solvable, maximumNodes: 100, cancellationCheck: { true }) == .cancelled(nodesVisited: 0))
    }

    private func squareCells(size: Int) -> [GridCoordinate] {
        (0..<size).flatMap { y in (0..<size).map { x in GridCoordinate(x: x, y: y) } }
    }

    private func cubeCells(x: Int, y: Int, z: Int) -> [GridCoordinate] {
        (0..<z).flatMap { depth in
            (0..<y).flatMap { row in
                (0..<x).map { column in GridCoordinate(x: column, y: row, z: depth) }
            }
        }
    }
}
