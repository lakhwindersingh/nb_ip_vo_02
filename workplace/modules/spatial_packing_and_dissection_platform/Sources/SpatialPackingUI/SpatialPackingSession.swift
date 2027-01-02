import Combine
import Foundation
import SpatialPackingKit

public enum RotationAxis3D: String, CaseIterable, Identifiable, Sendable {
    case x = "X"
    case y = "Y"
    case z = "Z"

    public var id: String { rawValue }
}

public struct SpatialTrainingLevel: Identifiable, Sendable {
    public let stage: Int
    public let title: String
    public let difficulty: SpatialDifficulty
    public let dimension: LatticeDimension
    public let width: Int
    public let height: Int
    public let depth: Int
    public let holes: Set<GridCoordinate>
    public let problem: PackingProblem
    public let startCertificate: SolutionCertificate
    public let preplacedPieces: [Placement]
    public let allowReflection: Bool

    public var id: String { "\(problem.id)-stage-\(stage)" }

    public var subtitle: String {
        let dimText = dimension == .threeD ? "\(width)×\(height)×\(depth)" : "\(width)×\(height)"
        let remaining = max(0, problem.pieces.count - preplacedPieces.count)
        return "\(remaining) to place • \(dimText) • \(difficulty.displayName)"
    }

    public init(
        stage: Int,
        title: String,
        difficulty: SpatialDifficulty = .beginner,
        dimension: LatticeDimension = .twoD,
        width: Int,
        height: Int,
        depth: Int = 1,
        holes: Set<GridCoordinate> = [],
        problem: PackingProblem,
        startCertificate: SolutionCertificate,
        preplacedPieces: [Placement] = [],
        allowReflection: Bool = true,
    ) {
        self.stage = stage
        self.title = title
        self.difficulty = difficulty
        self.dimension = dimension
        self.width = width
        self.height = height
        self.depth = depth
        self.holes = holes
        self.problem = problem
        self.startCertificate = startCertificate
        self.preplacedPieces = preplacedPieces
        self.allowReflection = allowReflection
    }

    public init(definition: VerifiedPackingDefinition, stage: Int = 0, preplacedCount: Int = 0) {
        let locked = Array(definition.certificate.placements.prefix(max(0, min(preplacedCount, definition.certificate.placements.count - 1))))
        self.init(
            stage: stage,
            title: definition.title,
            difficulty: definition.difficulty,
            dimension: definition.dimension,
            width: definition.width,
            height: definition.height,
            depth: definition.depth,
            holes: definition.holes,
            problem: definition.problem,
            startCertificate: definition.certificate,
            preplacedPieces: locked,
            allowReflection: definition.allowReflection,
        )
    }
}

public enum SpatialTrainingCatalog {
    public static let campaignStageCount = 100

    /// Stages 1–3 kept identical for backward compatibility with SpatialPracticeRoute & unit tests.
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
            return SpatialTrainingLevel(
                stage: stage,
                title: "Domino Practice \(stage)",
                difficulty: .beginner,
                dimension: .twoD,
                width: columns,
                height: 2,
                depth: 1,
                problem: problem,
                startCertificate: certificate,
            )
        }
    }

    /// 100 progressive solver-certified stages spanning Beginner → Intermediate → Expert.
    public static func verifiedCampaignLevels() -> [SpatialTrainingLevel] {
        var result: [SpatialTrainingLevel] = (try? verifiedDominoLevels()) ?? []
        let definitions = SpatialVerifiedCatalog.packingDefinitions
        guard !definitions.isEmpty else { return result }

        let orderedDefs = definitions.sorted { lhs, rhs in
            func rank(_ d: SpatialDifficulty) -> Int {
                switch d {
                case .beginner: 0
                case .intermediate: 1
                case .expert: 2
                }
            }
            if rank(lhs.difficulty) != rank(rhs.difficulty) {
                return rank(lhs.difficulty) < rank(rhs.difficulty)
            }
            return lhs.problem.pieces.count < rhs.problem.pieces.count
        }

        let startStage = result.count + 1
        for stage in startStage...campaignStageCount {
            let offset = stage - startStage
            let def = orderedDefs[offset % orderedDefs.count]
            let totalPieces = def.problem.pieces.count
            // Progressively remove more starter pieces as stage climbs.
            let cycle = offset / orderedDefs.count
            let maxPreplaced = max(0, totalPieces - 2)
            let targetRemaining = min(totalPieces, 2 + cycle * 2 + (stage > 60 ? 2 : 0))
            let preplaced = max(0, min(maxPreplaced, totalPieces - targetRemaining))
            let label = preplaced > 0 ? "\(def.title) • Stage \(stage)" : "\(def.title) • Full"
            let base = SpatialTrainingLevel(definition: def, stage: stage, preplacedCount: preplaced)
            result.append(
                SpatialTrainingLevel(
                    stage: stage,
                    title: label,
                    difficulty: stage <= 30 ? .beginner : (stage <= 68 ? .intermediate : .expert),
                    dimension: base.dimension,
                    width: base.width,
                    height: base.height,
                    depth: base.depth,
                    holes: base.holes,
                    problem: base.problem,
                    startCertificate: base.startCertificate,
                    preplacedPieces: base.preplacedPieces,
                    allowReflection: base.allowReflection,
                ),
            )
        }
        return result
    }
}

@MainActor
public final class PackingGameSession: ObservableObject {
    public static let maxHints = 10
    public static let maxMistakes = 5

    @Published public private(set) var placements: [Placement]
    @Published public private(set) var selectedPieceID: String?
    @Published public private(set) var selectedOrientation: LatticeTransform?
    @Published public private(set) var selectedAnchor: GridCoordinate?
    @Published public private(set) var suggestedPlacement: Placement?
    @Published public private(set) var statusMessage: String
    @Published public private(set) var isComplete = false
    @Published public private(set) var isGameOver = false
    @Published public private(set) var isComputingHint = false
    @Published public private(set) var hintsRemaining: Int = maxHints
    @Published public private(set) var mistakes: Int = 0
    @Published public var selectedLayerZ: Int = 0
    @Published public private(set) var startDate: Date = Date()
    @Published public private(set) var frozenSeconds: Int?

    public let level: SpatialTrainingLevel
    public let lockedPieceIDs: Set<String>
    private let solver = ExactCoverSolver()
    private var undoStack: [[Placement]] = []
    private var stateGeneration = 0
    private var hintWorker: Task<PackingHintResult, Never>?
    private var cachedLegalPlacements: [Placement]?
    private var nextRotationAxisIndex = 0

    public init(level: SpatialTrainingLevel) throws {
        guard level.startCertificate.verifies(for: level.problem) else {
            throw GeometryError.invalidCertificate
        }
        self.level = level
        placements = level.preplacedPieces.sorted()
        lockedPieceIDs = Set(level.preplacedPieces.map(\.pieceID))
        statusMessage = "Drag a piece onto an open board cell, or select it and tap the board."
        if level.dimension == .twoD && level.problem.board.usableCells.count <= 36 {
            cachedLegalPlacements = try? PlacementGenerator.generate(
                for: level.problem,
                maximumRows: 12_000,
                preserveSymmetricOrientations: true,
            )
        }
    }

    public var elapsedSeconds: Int {
        if let frozenSeconds { return frozenSeconds }
        return max(0, Int(Date().timeIntervalSince(startDate)))
    }

    public var remainingPieces: [LatticePiece] {
        let placedIDs = Set(placements.map(\.pieceID))
        return level.problem.pieces.filter { !placedIDs.contains($0.id) }
    }

    public var selectedPiece: LatticePiece? {
        level.problem.pieces.first { $0.id == selectedPieceID }
    }

    public var canFlipSelectedPiece: Bool {
        guard let piece = selectedPiece else { return false }
        return piece.dimension == .twoD && piece.orientationPolicy == .free
    }

    /// Generates legal placements for only the currently selected piece & orientation (fast even on 9×10 and 3D boards).
    public var legalPlacementOptions: [Placement] {
        guard let piece = selectedPiece, let orientation = selectedOrientation else { return [] }
        if let cachedLegalPlacements {
            let occupied = Set(placements.flatMap(\.occupiedCells))
            return cachedLegalPlacements.filter { placement in
                placement.pieceID == piece.id
                    && placement.orientation == orientation
                    && placement.occupiedCells.allSatisfy { !occupied.contains($0) }
            }
        }
        let boardCells = Set(level.problem.board.usableCells)
        let occupied = Set(placements.flatMap(\.occupiedCells))
        guard let orientedCells = try? piece.orientedCells(using: orientation),
              let reference = orientedCells.first else { return [] }
        var results: [Placement] = []
        var seen = Set<String>()
        for boardAnchor in level.problem.board.usableCells {
            let tx = boardAnchor.x - reference.x
            let ty = boardAnchor.y - reference.y
            let tz = level.dimension == .threeD ? (boardAnchor.z - reference.z) : 0
            guard let placement = try? Placement.make(
                piece: piece,
                orientation: orientation,
                translation: GridCoordinate(x: tx, y: ty, z: tz),
            ) else { continue }
            guard placement.occupiedCells.allSatisfy({ boardCells.contains($0) && !occupied.contains($0) }) else { continue }
            if seen.insert(placement.stableKey).inserted {
                results.append(placement)
            }
        }
        return results.sorted()
    }

    public var anchorFilteredPlacements: [Placement] {
        guard let selectedAnchor else { return legalPlacementOptions }
        return legalPlacementOptions.filter { $0.occupiedCells.contains(selectedAnchor) }
    }

    public func previewCells(at coordinate: GridCoordinate) -> [GridCoordinate]? {
        guard let piece = selectedPiece, let orientation = selectedOrientation,
              let oriented = try? piece.orientedCells(using: orientation),
              let first = oriented.first else { return nil }
        let tx = coordinate.x - first.x
        let ty = coordinate.y - first.y
        let tz = level.dimension == .threeD ? (coordinate.z - first.z) : 0
        return oriented.map { GridCoordinate(x: $0.x + tx, y: $0.y + ty, z: $0.z + tz) }
    }

    public func selectPiece(_ pieceID: String) {
        cancelHintSearch()
        guard !isComplete, !isGameOver else { return }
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
            nextRotationAxisIndex = 0
        }
        suggestedPlacement = nil
        statusMessage = selectedPieceID == nil
            ? "Selection cleared."
            : "\(piece.id) selected (\(piece.cells.count) cells). Drag it to an open cell or tap a board cell."
    }

    @discardableResult
    public func dropPiece(_ pieceID: String, at coordinate: GridCoordinate) -> Bool {
        cancelHintSearch()
        guard !isComplete, !isGameOver, !isComputingHint else { return false }
        guard let piece = remainingPieces.first(where: { $0.id == pieceID }) else {
            statusMessage = "That piece is already placed or is not in this puzzle."
            return false
        }

        if selectedPieceID != pieceID {
            selectedPieceID = pieceID
            selectedOrientation = try? piece.legalOrientations.first
            selectedAnchor = nil
            nextRotationAxisIndex = 0
        }
        let options = legalPlacementOptions
        guard !options.isEmpty else {
            statusMessage = "No legal placement is available for \(piece.id)."
            return false
        }
        guard let placement = options.first(where: { $0.occupiedCells.contains(coordinate) }) else {
            selectedAnchor = coordinate
            suggestedPlacement = nil
            statusMessage = "That drop does not fit \(piece.id) at row \(coordinate.y + 1), column \(coordinate.x + 1)."
            return false
        }

        place(placement)
        return placements.contains { $0.pieceID == pieceID }
    }

    public func chooseBoardCell(_ coordinate: GridCoordinate) {
        cancelHintSearch()
        guard !isComplete, !isGameOver else { return }

        // Tap a placed unlocked piece to pick it back up cleanly.
        if selectedPieceID == nil,
           let placed = placements.first(where: { $0.occupiedCells.contains(coordinate) }) {
            if lockedPieceIDs.contains(placed.pieceID) {
                statusMessage = "\(placed.pieceID) is a starter piece and cannot be moved."
            } else {
                removePlacement(for: placed.pieceID)
            }
            return
        }

        guard selectedPieceID != nil else {
            statusMessage = "Select a piece first, or drag one onto this board cell."
            return
        }
        selectedAnchor = coordinate
        suggestedPlacement = nil
        let matching = anchorFilteredPlacements
        if matching.count == 1, let placement = matching.first {
            place(placement)
        } else if matching.isEmpty {
            recordMistake("No legal placement covers R\(coordinate.y + 1) C\(coordinate.x + 1)\(level.dimension == .threeD ? " L\(coordinate.z + 1)" : "").")
        } else {
            statusMessage = "Choose one of \(matching.count) legal placements covering R\(coordinate.y + 1) C\(coordinate.x + 1)."
        }
    }

    public func place(_ placement: Placement) {
        cancelHintSearch()
        guard !isComplete, !isGameOver else { return }
        guard legalPlacementOptions.contains(placement) else {
            recordMistake("That placement overlaps or leaves the board mask.")
            return
        }
        let proposed = placements + [placement]
        guard level.problem.validatesPartialPlacements(proposed) else {
            recordMistake("The placement overlaps or leaves the board mask.")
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

    public func removePlacement(for pieceID: String) {
        cancelHintSearch()
        guard !lockedPieceIDs.contains(pieceID),
              let existing = placements.first(where: { $0.pieceID == pieceID }) else { return }
        undoStack.append(placements)
        placements = placements.filter { $0.pieceID != pieceID }
        isComplete = false
        frozenSeconds = nil
        selectedPieceID = existing.pieceID
        selectedOrientation = existing.orientation
        selectedAnchor = nil
        suggestedPlacement = nil
        nextRotationAxisIndex = 0
        statusMessage = "Picked up \(pieceID). Drag it onto an open cell or tap the board to re-place it."
    }

    public func rotateSelectedPiece() {
        cancelHintSearch()
        guard !isComplete, !isGameOver else { return }
        guard let piece = selectedPiece, let current = selectedOrientation else {
            statusMessage = "Select a piece before rotating."
            return
        }

        if piece.dimension == .threeD {
            let axes = RotationAxis3D.allCases
            let axis = axes[nextRotationAxisIndex]
            nextRotationAxisIndex = (nextRotationAxisIndex + 1) % axes.count
            rotateAroundAxis(axis)
            return
        }
        guard let orientations = try? piece.legalOrientations, !orientations.isEmpty else {
            statusMessage = "This piece has no legal orientations."
            return
        }

        let quarterTurn = [0, -1, 1, 0]
        let currentMatrix = current.matrix
        let rotatedMatrix = [
            quarterTurn[0] * currentMatrix[0] + quarterTurn[1] * currentMatrix[2],
            quarterTurn[0] * currentMatrix[1] + quarterTurn[1] * currentMatrix[3],
            quarterTurn[2] * currentMatrix[0] + quarterTurn[3] * currentMatrix[2],
            quarterTurn[2] * currentMatrix[1] + quarterTurn[3] * currentMatrix[3],
        ]
        guard let rotated = try? LatticeTransform(dimension: .twoD, matrix: rotatedMatrix),
              orientations.contains(rotated) else {
            statusMessage = "This piece cannot be rotated in the current orientation."
            return
        }
        selectedOrientation = rotated
        selectedAnchor = nil
        suggestedPlacement = nil
        statusMessage = "\(piece.id) rotated 90 degrees."
    }

    public func rotateAroundAxis(_ axis: RotationAxis3D) {
        cancelHintSearch()
        guard !isComplete, !isGameOver else { return }
        guard let piece = selectedPiece, let current = selectedOrientation else {
            statusMessage = "Select a piece before rotating."
            return
        }
        guard piece.dimension == .threeD else {
            rotateSelectedPiece()
            return
        }
        let stepMatrix: [Int]
        switch axis {
        case .x: stepMatrix = [1, 0, 0, 0, 0, -1, 0, 1, 0]
        case .y: stepMatrix = [0, 0, 1, 0, 1, 0, -1, 0, 0]
        case .z: stepMatrix = [0, -1, 0, 1, 0, 0, 0, 0, 1]
        }
        let combined = Self.multiply3x3(stepMatrix, current.matrix)
        if let next = try? LatticeTransform(dimension: .threeD, matrix: combined),
           let legal = try? piece.legalOrientations,
           legal.contains(next) {
            selectedOrientation = next
            selectedAnchor = nil
            suggestedPlacement = nil
            statusMessage = "\(piece.id) rotated 90 degrees around the \(axis.rawValue)-axis."
        } else {
            statusMessage = "This piece cannot be rotated in that direction."
        }
    }

    public func flipSelectedPiece() {
        cancelHintSearch()
        guard let piece = selectedPiece else {
            statusMessage = "Select a piece before flipping."
            return
        }
        guard piece.dimension == .twoD, piece.orientationPolicy == .free,
              let legal = try? piece.legalOrientations else {
            statusMessage = "Flipping is not allowed for \(piece.id) (one-sided / 3D proper rotations)."
            return
        }
        let currentDet = selectedOrientation?.determinant ?? 1
        let targetDet = currentDet == 1 ? -1 : 1
        if let flipped = legal.first(where: { $0.determinant == targetDet }) {
            selectedOrientation = flipped
            selectedAnchor = nil
            suggestedPlacement = nil
            statusMessage = "\(piece.id) flipped."
        }
    }

    public func undo() {
        cancelHintSearch()
        guard let previous = undoStack.popLast() else {
            statusMessage = "There is no placement to undo."
            return
        }
        placements = previous
        isComplete = false
        isGameOver = false
        frozenSeconds = nil
        selectedAnchor = nil
        suggestedPlacement = nil
        statusMessage = "Last placement undone."
    }

    public func reset() {
        cancelHintSearch()
        placements = level.preplacedPieces.sorted()
        undoStack.removeAll()
        selectedPieceID = nil
        selectedOrientation = nil
        selectedAnchor = nil
        nextRotationAxisIndex = 0
        suggestedPlacement = nil
        isComplete = false
        isGameOver = false
        mistakes = 0
        hintsRemaining = Self.maxHints
        startDate = Date()
        frozenSeconds = nil
        statusMessage = "Board reset. Select a piece to begin."
    }

    public func revealVerifiedSolution() {
        cancelHintSearch()
        undoStack.append(placements)
        placements = level.startCertificate.placements.sorted()
        selectedPieceID = nil
        selectedOrientation = nil
        selectedAnchor = nil
        suggestedPlacement = nil
        frozenSeconds = elapsedSeconds
        statusMessage = "Verified certificate solution revealed."
    }

    @discardableResult
    public func requestHint(maximumNodes: Int = 100_000) async -> Bool {
        cancelHintSearch()
        guard !isComplete, !isGameOver else { return false }
        guard hintsRemaining > 0 else {
            statusMessage = "All \(Self.maxHints) hints used for this puzzle."
            return false
        }

        // Fast O(1) certificate-consistent hint check for large boards (6×10, 9×10, 5×4×3, 4×4×4).
        let certByPiece = Dictionary(uniqueKeysWithValues: level.startCertificate.placements.map { ($0.pieceID, $0) })
        let allConsistent = placements.allSatisfy { placed in
            certByPiece[placed.pieceID]?.occupiedCells == placed.occupiedCells
        }
        if allConsistent {
            let placedIDs = Set(placements.map(\.pieceID))
            if let next = level.startCertificate.placements.first(where: { !placedIDs.contains($0.pieceID) }) {
                hintsRemaining -= 1
                suggestedPlacement = next
                selectedPieceID = next.pieceID
                selectedOrientation = next.orientation
                selectedAnchor = next.occupiedCells.first
                if level.dimension == .threeD, let z = next.occupiedCells.first?.z {
                    selectedLayerZ = z
                }
                let anchor = next.occupiedCells.first ?? GridCoordinate(x: 0, y: 0)
                let layerNote = level.dimension == .threeD ? ", L\(anchor.z + 1)" : ""
                statusMessage = "Hint: place \(next.pieceID) at R\(anchor.y + 1), C\(anchor.x + 1)\(layerNote)."
                return true
            }
        }

        // Off-main-actor bounded exact-cover search for diverged partial states.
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
            hintsRemaining -= 1
            suggestedPlacement = placement
            selectedPieceID = placement.pieceID
            selectedOrientation = placement.orientation
            selectedAnchor = placement.occupiedCells.first
            if level.dimension == .threeD, let z = placement.occupiedCells.first?.z {
                selectedLayerZ = z
            }
            let anchor = placement.occupiedCells.first ?? GridCoordinate(x: 0, y: 0)
            statusMessage = "Hint: place \(placement.pieceID) at R\(anchor.y + 1), C\(anchor.x + 1)."
            return true
        case .complete:
            statusMessage = "This board is already complete."
            return false
        case .noSolution:
            statusMessage = "No legal completion from current state — undo the last piece or tap Reset."
        case .nodeBudgetExceeded, .placementLimitExceeded:
            if let conflict = placements.first(where: { !lockedPieceIDs.contains($0.pieceID) && certByPiece[$0.pieceID]?.occupiedCells != $0.occupiedCells }) {
                hintsRemaining -= 1
                statusMessage = "Hint: try picking up \(conflict.pieceID) (diverges from verified route)."
                return true
            }
            statusMessage = "Solver limit reached; undo a piece to simplify search."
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

    private func recordMistake(_ message: String) {
        mistakes += 1
        if mistakes >= Self.maxMistakes {
            isGameOver = true
            frozenSeconds = elapsedSeconds
            statusMessage = "Game Over (\(mistakes)/\(Self.maxMistakes)) — tap Reveal Solution or Reset."
        } else {
            statusMessage = "\(message) (\(mistakes)/\(Self.maxMistakes))"
        }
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
        frozenSeconds = elapsedSeconds
        statusMessage = "Stage complete! Solution matches a verified certificate."
    }

    private static func multiply3x3(_ lhs: [Int], _ rhs: [Int]) -> [Int] {
        var out = Array(repeating: 0, count: 9)
        for r in 0..<3 {
            for c in 0..<3 {
                out[r * 3 + c] = (0..<3).reduce(0) { $0 + lhs[r * 3 + $1] * rhs[$1 * 3 + c] }
            }
        }
        return out
    }
}
