import Foundation

public enum PackingSolveResult: Equatable, Sendable {
    case solved(SolutionCertificate)
    case unsatisfiable(nodesVisited: Int)
    case nodeBudgetExceeded(nodesVisited: Int)
    case placementLimitExceeded
    case cancelled(nodesVisited: Int)
    case invalidProblem(GeometryError)
    case invalidPartialState
}

public enum PackingHintResult: Equatable, Sendable {
    case placement(Placement)
    case complete
    case noSolution(nodesVisited: Int)
    case nodeBudgetExceeded(nodesVisited: Int)
    case placementLimitExceeded
    case cancelled(nodesVisited: Int)
    case invalidPartialState
}

public enum PlacementGenerator {
    public static func generate(
        for problem: PackingProblem,
        maximumRows: Int = 50_000,
        preserveSymmetricOrientations: Bool = false,
    ) throws -> [Placement] {
        guard maximumRows > 0 else { throw GeometryError.invalidSearchBudget }
        let boardCells = Set(problem.board.usableCells)
        var uniquePlacements: [String: Placement] = [:]

        for piece in problem.pieces {
            for orientation in try piece.legalOrientations {
                let orientedCells = try piece.orientedCells(using: orientation)
                guard let referenceCell = orientedCells.first else { throw GeometryError.emptyPiece }
                for boardAnchor in problem.board.usableCells {
                    guard let translation = subtracting(boardAnchor, referenceCell) else { continue }
                    let placement = try Placement.make(
                        piece: piece,
                        orientation: orientation,
                        translation: translation,
                    )
                    guard placement.occupiedCells.allSatisfy({ boardCells.contains($0) }) else { continue }
                    let orientationKey = preserveSymmetricOrientations ? "\(orientation.stableKey)|" : ""
                    let key = "\(piece.id)|\(orientationKey)" + placement.occupiedCells.map(\.description).joined(separator: ";")
                    uniquePlacements[key] = placement
                    guard uniquePlacements.count <= maximumRows else {
                        throw GeometryError.placementLimitExceeded
                    }
                }
            }
        }
        return uniquePlacements.values.sorted()
    }

    private static func subtracting(_ left: GridCoordinate, _ right: GridCoordinate) -> GridCoordinate? {
        let (x, xOverflow) = left.x.subtractingReportingOverflow(right.x)
        let (y, yOverflow) = left.y.subtractingReportingOverflow(right.y)
        let (z, zOverflow) = left.z.subtractingReportingOverflow(right.z)
        guard !xOverflow, !yOverflow, !zOverflow else { return nil }
        return GridCoordinate(x: x, y: y, z: z)
    }
}

public struct ExactCoverSolver: Sendable {
    public let maximumPlacementRows: Int

    public init(maximumPlacementRows: Int = 50_000) {
        self.maximumPlacementRows = maximumPlacementRows
    }

    public func solve(
        _ problem: PackingProblem,
        maximumNodes: Int,
        initialPlacements: [Placement] = [],
        cancellationCheck: @Sendable () -> Bool = { false },
    ) -> PackingSolveResult {
        guard maximumNodes > 0, maximumPlacementRows > 0 else {
            return .invalidProblem(.invalidSearchBudget)
        }
        guard PackingValidator.isValidPartial(placements: initialPlacements, for: problem) else {
            return .invalidPartialState
        }
        let placements: [Placement]
        do {
            placements = try PlacementGenerator.generate(for: problem, maximumRows: maximumPlacementRows)
        } catch GeometryError.placementLimitExceeded {
            return .placementLimitExceeded
        } catch let error as GeometryError {
            return .invalidProblem(error)
        } catch {
            return .invalidProblem(.invalidCertificate)
        }

        var rowsByPiece: [String: [Int]] = [:]
        var rowsByCell: [GridCoordinate: [Int]] = [:]
        for (index, placement) in placements.enumerated() {
            rowsByPiece[placement.pieceID, default: []].append(index)
            for cell in placement.occupiedCells {
                rowsByCell[cell, default: []].append(index)
            }
        }

        let rowIndexByCoverage = Dictionary(uniqueKeysWithValues: placements.enumerated().map { ($0.element.coverageKey, $0.offset) })
        var usedPieces = Set(initialPlacements.map(\.pieceID))
        var occupiedCells = Set(initialPlacements.flatMap(\.occupiedCells))
        var selectedRows: [Int] = []
        for placement in initialPlacements.sorted() {
            guard let rowIndex = rowIndexByCoverage[placement.coverageKey] else { return .invalidPartialState }
            selectedRows.append(rowIndex)
        }
        var nodesVisited = 0
        var stopResult: PackingSolveResult?
        var certificate: SolutionCertificate?

        func rowIsCompatible(_ rowIndex: Int) -> Bool {
            let placement = placements[rowIndex]
            return !usedPieces.contains(placement.pieceID)
                && placement.occupiedCells.allSatisfy { !occupiedCells.contains($0) }
        }

        func search() -> Bool {
            if cancellationCheck() {
                stopResult = .cancelled(nodesVisited: nodesVisited)
                return false
            }
            guard nodesVisited < maximumNodes else {
                stopResult = .nodeBudgetExceeded(nodesVisited: nodesVisited)
                return false
            }
            nodesVisited += 1

            if usedPieces.count == problem.pieces.count {
                guard occupiedCells.count == problem.board.usableCells.count else { return false }
                do {
                    certificate = try SolutionCertificate.make(
                        problem: problem,
                        placements: selectedRows.map { placements[$0] },
                    )
                    return true
                } catch {
                    stopResult = .invalidProblem(.invalidCertificate)
                    return false
                }
            }

            var bestRows: [Int]?
            for piece in problem.pieces where !usedPieces.contains(piece.id) {
                let candidateRows = (rowsByPiece[piece.id] ?? []).filter(rowIsCompatible)
                guard !candidateRows.isEmpty else { return false }
                if bestRows == nil || candidateRows.count < bestRows!.count {
                    bestRows = candidateRows
                }
            }
            for cell in problem.board.usableCells where !occupiedCells.contains(cell) {
                let candidateRows = (rowsByCell[cell] ?? []).filter(rowIsCompatible)
                guard !candidateRows.isEmpty else { return false }
                if bestRows == nil || candidateRows.count < bestRows!.count {
                    bestRows = candidateRows
                }
            }

            for rowIndex in bestRows ?? [] {
                guard rowIsCompatible(rowIndex) else { continue }
                let placement = placements[rowIndex]
                usedPieces.insert(placement.pieceID)
                occupiedCells.formUnion(placement.occupiedCells)
                selectedRows.append(rowIndex)

                if search() { return true }

                selectedRows.removeLast()
                usedPieces.remove(placement.pieceID)
                for cell in placement.occupiedCells { occupiedCells.remove(cell) }
                if stopResult != nil { return false }
            }
            return false
        }

        if search(), let certificate {
            return .solved(certificate)
        }
        return stopResult ?? .unsatisfiable(nodesVisited: nodesVisited)
    }

    public func hint(
        for problem: PackingProblem,
        currentPlacements: [Placement] = [],
        maximumNodes: Int,
        cancellationCheck: @Sendable () -> Bool = { false },
    ) -> PackingHintResult {
        switch solve(
            problem,
            maximumNodes: maximumNodes,
            initialPlacements: currentPlacements,
            cancellationCheck: cancellationCheck,
        ) {
        case .solved(let certificate):
            let placedPieceIDs = Set(currentPlacements.map(\.pieceID))
            guard let next = certificate.placements.first(where: { !placedPieceIDs.contains($0.pieceID) }) else {
                return .complete
            }
            return .placement(next)
        case .unsatisfiable(let nodesVisited):
            return .noSolution(nodesVisited: nodesVisited)
        case .nodeBudgetExceeded(let nodesVisited):
            return .nodeBudgetExceeded(nodesVisited: nodesVisited)
        case .placementLimitExceeded:
            return .placementLimitExceeded
        case .cancelled(let nodesVisited):
            return .cancelled(nodesVisited: nodesVisited)
        case .invalidPartialState, .invalidProblem:
            return .invalidPartialState
        }
    }
}
