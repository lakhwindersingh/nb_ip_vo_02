import Foundation
import Combine
import SpatialPackingKit

public struct SpatialTrainingLevel: Identifiable, Sendable {
    public let stage: Int
    public let title: String
    public let problem: PackingProblem
    public let startCertificate: SolutionCertificate

    public var id: String { problem.id }

    fileprivate init(stage: Int, problem: PackingProblem, startCertificate: SolutionCertificate) {
        self.stage = stage
        self.title = "Domino Practice \(stage)"
        self.problem = problem
        self.startCertificate = startCertificate
    }
}

public enum SpatialTrainingCatalog {
    public static func verifiedDominoLevels() throws -> [SpatialTrainingLevel] {
        try (1...3).map { stage in
            let columns = stage + 1
            let boardCells = (0..<2).flatMap { row in
                (0..<columns).map { column in GridCoordinate(x: column, y: row) }
            }
            let board = try BoardMask(
                id: "domino-practice-board-\(stage)",
                dimension: .twoD,
                usableCells: boardCells,
            )
            let pieces = try (0..<columns).map { index in
                try LatticePiece(
                    id: "domino-\(index + 1)",
                    dimension: .twoD,
                    cells: [.init(x: 0, y: 0), .init(x: 1, y: 0)],
                )
            }
            let problem = try PackingProblem(
                id: "domino-practice-stage-\(stage)",
                board: board,
                pieces: pieces,
            )
            let result = ExactCoverSolver().solve(problem, maximumNodes: 100_000)
            guard case let .solved(certificate) = result, certificate.verifies(for: problem) else {
                throw GeometryError.invalidCertificate
            }
            return SpatialTrainingLevel(stage: stage, problem: problem, startCertificate: certificate)
        }
    }
}

@MainActor
public final class PackingGameSession: ObservableObject {
    @Published public private(set) var placements: [Placement] = []
    @Published public private(set) var selectedPieceID: String?
    @Published public private(set) var selectedOrientation: LatticeTransform?
    @Published public private(set) var selectedAnchor: GridCoordinate?
    @Published public private(set) var suggestedPlacement: Placement?
    @Published public private(set) var statusMessage: String
    @Published public private(set) var isComplete = false
    @Published public private(set) var isComputingHint = false

    public let level: SpatialTrainingLevel
    private let solver = ExactCoverSolver()
    private var undoStack: [[Placement]] = []
    private var stateGeneration = 0
    private var hintWorker: Task<PackingHintResult, Never>?

    public init(level: SpatialTrainingLevel) throws {
        guard level.startCertificate.verifies(for: level.problem) else {
            throw GeometryError.invalidCertificate
        }
        self.level = level
        statusMessage = "Select a piece, then tap a board cell or choose a coordinate placement."
    }

    public var remainingPieces: [LatticePiece] {
        let placedIDs = Set(placements.map(\.pieceID))
        return level.problem.pieces.filter { !placedIDs.contains($0.id) }
    }

    public var selectedPiece: LatticePiece? {
        level.problem.pieces.first { $0.id == selectedPieceID }
    }

    public var legalPlacementOptions: [Placement] {
        guard let selectedPieceID, let selectedOrientation else { return [] }
        guard let allPlacements = try? PlacementGenerator.generate(
            for: level.problem,
            preserveSymmetricOrientations: true,
        ) else { return [] }
        let occupied = Set(placements.flatMap(\.occupiedCells))
        return allPlacements.filter { placement in
            placement.pieceID == selectedPieceID
                && placement.orientation == selectedOrientation
                && placement.occupiedCells.allSatisfy { !occupied.contains($0) }
        }
    }

    public var anchorFilteredPlacements: [Placement] {
        guard let selectedAnchor else { return legalPlacementOptions }
        return legalPlacementOptions.filter { $0.occupiedCells.contains(selectedAnchor) }
    }

    public func selectPiece(_ pieceID: String) {
        cancelHintSearch()
        guard let piece = remainingPieces.first(where: { $0.id == pieceID }) else {
            statusMessage = "That piece is already placed or is not in this puzzle."
            return
        }
        if selectedPieceID == pieceID {
            selectedPieceID = nil
            selectedOrientation = nil
            selectedAnchor = nil
        } else {
            selectedPieceID = pieceID
            selectedOrientation = try? piece.legalOrientations.first
            selectedAnchor = nil
        }
        suggestedPlacement = nil
        statusMessage = "\(piece.id) selected. Choose a board cell or a listed legal placement."
    }

    public func chooseBoardCell(_ coordinate: GridCoordinate) {
        cancelHintSearch()
        guard selectedPieceID != nil else {
            statusMessage = "Select a remaining piece before choosing a board cell."
            return
        }
        selectedAnchor = coordinate
        suggestedPlacement = nil
        let matching = anchorFilteredPlacements
        if matching.count == 1, let placement = matching.first {
            place(placement)
        } else if matching.isEmpty {
            statusMessage = "No legal placement covers row \(coordinate.y + 1), column \(coordinate.x + 1)."
        } else {
            statusMessage = "Choose one of the legal placements covering row \(coordinate.y + 1), column \(coordinate.x + 1)."
        }
    }

    public func place(_ placement: Placement) {
        cancelHintSearch()
        guard legalPlacementOptions.contains(placement) else {
            statusMessage = "That placement is not legal in the current board state."
            return
        }
        let proposed = placements + [placement]
        guard level.problem.validatesPartialPlacements(proposed) else {
            statusMessage = "The placement overlaps or leaves the board mask."
            return
        }
        undoStack.append(placements)
        placements = proposed.sorted()
        selectedAnchor = nil
        suggestedPlacement = nil
        selectedPieceID = nil
        selectedOrientation = nil
        checkCompletion()
    }

    public func rotateSelectedPiece() {
        cancelHintSearch()
        guard let piece = selectedPiece, let current = selectedOrientation,
              let orientations = try? piece.legalOrientations,
              !orientations.isEmpty else {
            statusMessage = "Select a piece before rotating."
            return
        }
        let index = orientations.firstIndex(of: current) ?? 0
        selectedOrientation = orientations[(index + 1) % orientations.count]
        selectedAnchor = nil
        suggestedPlacement = nil
        statusMessage = "\(piece.id) rotated. Choose a legal placement."
    }

    public func flipSelectedPiece() {
        cancelHintSearch()
        guard let piece = selectedPiece else {
            statusMessage = "Select a piece before flipping."
            return
        }
        guard piece.dimension == .twoD, piece.orientationPolicy == .free,
              let reflected = try? piece.legalOrientations.first(where: { $0.determinant == -1 }) else {
            statusMessage = "Flipping is not allowed for this piece."
            return
        }
        selectedOrientation = reflected
        selectedAnchor = nil
        suggestedPlacement = nil
        statusMessage = "\(piece.id) flipped. Choose a legal placement."
    }

    public func undo() {
        cancelHintSearch()
        guard let previous = undoStack.popLast() else {
            statusMessage = "There is no placement to undo."
            return
        }
        placements = previous
        isComplete = false
        selectedAnchor = nil
        suggestedPlacement = nil
        statusMessage = "Last placement undone."
    }

    public func reset() {
        cancelHintSearch()
        placements = []
        undoStack.removeAll()
        selectedPieceID = nil
        selectedOrientation = nil
        selectedAnchor = nil
        suggestedPlacement = nil
        isComplete = false
        statusMessage = "Board reset. Select a piece to begin."
    }

    @discardableResult
    public func requestHint(maximumNodes: Int = 100_000) async -> Bool {
        cancelHintSearch()
        let generation = stateGeneration
        let problem = level.problem
        let currentPlacements = placements
        let solver = self.solver
        isComputingHint = true
        statusMessage = "Searching for a solver-backed hint…"
        let worker = Task.detached(priority: .userInitiated) {
            solver.hint(
                for: problem,
                currentPlacements: currentPlacements,
                maximumNodes: maximumNodes,
                cancellationCheck: { Task.isCancelled },
            )
        }
        hintWorker = worker
        let result = await withTaskCancellationHandler {
            await worker.value
        } onCancel: {
            worker.cancel()
        }
        guard generation == stateGeneration else { return false }
        hintWorker = nil
        isComputingHint = false
        guard !Task.isCancelled else { return false }

        switch result {
        case .placement(let placement):
            suggestedPlacement = placement
            selectedPieceID = placement.pieceID
            selectedOrientation = placement.orientation
            selectedAnchor = placement.occupiedCells.first
            statusMessage = "Hint: place \(placement.pieceID) at row \((placement.occupiedCells.first?.y ?? 0) + 1)."
            return true
        case .complete:
            statusMessage = "This board is already complete."
            return false
        case .noSolution:
            statusMessage = "No legal completion exists for the current placements."
        case .nodeBudgetExceeded, .placementLimitExceeded:
            statusMessage = "The solver limit was reached; no hint was generated."
        case .cancelled:
            statusMessage = "Hint search was cancelled."
        case .invalidPartialState:
            statusMessage = "Current placements are invalid; reset or undo before requesting a hint."
        }
        return false
    }

    public func cancelHintSearch() {
        stateGeneration &+= 1
        hintWorker?.cancel()
        hintWorker = nil
        isComputingHint = false
    }

    private func checkCompletion() {
        guard placements.count == level.problem.pieces.count else {
            statusMessage = "\(placements.count) of \(level.problem.pieces.count) pieces placed."
            return
        }
        guard let certificate = try? SolutionCertificate.make(problem: level.problem, placements: placements),
              certificate.verifies(for: level.problem) else {
            statusMessage = "All pieces are placed, but the solution certificate did not validate."
            return
        }
        isComplete = true
        statusMessage = "Stage complete. The final placement matches a verified solver certificate."
    }
}
