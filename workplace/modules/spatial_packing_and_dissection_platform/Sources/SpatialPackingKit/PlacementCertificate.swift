import Foundation

public struct Placement: Codable, Hashable, Comparable, Sendable {
    public let pieceID: String
    public let orientation: LatticeTransform
    public let translation: GridCoordinate
    public let occupiedCells: [GridCoordinate]

    private init(
        pieceID: String,
        orientation: LatticeTransform,
        translation: GridCoordinate,
        occupiedCells: [GridCoordinate],
    ) {
        self.pieceID = pieceID
        self.orientation = orientation
        self.translation = translation
        self.occupiedCells = occupiedCells.sorted()
    }

    private enum CodingKeys: String, CodingKey {
        case pieceID
        case orientation
        case translation
        case occupiedCells
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let pieceID = try container.decode(String.self, forKey: .pieceID)
        let orientation = try container.decode(LatticeTransform.self, forKey: .orientation)
        let translation = try container.decode(GridCoordinate.self, forKey: .translation)
        let occupiedCells = try container.decode([GridCoordinate].self, forKey: .occupiedCells)
        guard !pieceID.isEmpty, !occupiedCells.isEmpty, Set(occupiedCells).count == occupiedCells.count else {
            throw DecodingError.dataCorruptedError(
                forKey: .occupiedCells,
                in: container,
                debugDescription: "Placement identifiers and occupied cells must be valid and unique.",
            )
        }
        self.init(
            pieceID: pieceID,
            orientation: orientation,
            translation: translation,
            occupiedCells: occupiedCells,
        )
    }

    public var stableKey: String {
        "\(pieceID)|\(orientation.stableKey)|\(translation)|" + occupiedCells.map(\.description).joined(separator: ";")
    }

    var coverageKey: String {
        "\(pieceID)|" + occupiedCells.map(\.description).joined(separator: ";")
    }

    public static func < (lhs: Placement, rhs: Placement) -> Bool {
        lhs.stableKey < rhs.stableKey
    }

    public static func make(
        piece: LatticePiece,
        orientation: LatticeTransform,
        translation: GridCoordinate,
    ) throws -> Placement {
        guard LatticePiece.isValid(translation, dimension: piece.dimension) else {
            throw GeometryError.coordinateOutOfBounds
        }
        let oriented = try piece.orientedCells(using: orientation)
        let cells = try oriented.map { try $0.adding(translation) }.sorted()
        guard Set(cells).count == cells.count else { throw GeometryError.duplicateCell }
        return Placement(
            pieceID: piece.id,
            orientation: orientation,
            translation: translation,
            occupiedCells: cells,
        )
    }
}

public struct SolutionCertificate: Codable, Hashable, Sendable {
    public let problemID: String
    public let problemVersion: Int
    public let problemDigest: String
    public let placements: [Placement]
    public let certificateDigest: String

    private init(
        problemID: String,
        problemVersion: Int,
        problemDigest: String,
        placements: [Placement],
        certificateDigest: String,
    ) {
        self.problemID = problemID
        self.problemVersion = problemVersion
        self.problemDigest = problemDigest
        self.placements = placements
        self.certificateDigest = certificateDigest
    }

    private enum CodingKeys: String, CodingKey {
        case problemID
        case problemVersion
        case problemDigest
        case placements
        case certificateDigest
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let problemID = try container.decode(String.self, forKey: .problemID)
        let problemVersion = try container.decode(Int.self, forKey: .problemVersion)
        let problemDigest = try container.decode(String.self, forKey: .problemDigest)
        let placements = try container.decode([Placement].self, forKey: .placements)
        let certificateDigest = try container.decode(String.self, forKey: .certificateDigest)
        guard !problemID.isEmpty,
              problemVersion > 0,
              problemDigest.count == 16,
              certificateDigest.count == 16,
              !placements.isEmpty else {
            throw DecodingError.dataCorruptedError(
                forKey: .placements,
                in: container,
                debugDescription: "The solution certificate metadata is invalid.",
            )
        }
        self.init(
            problemID: problemID,
            problemVersion: problemVersion,
            problemDigest: problemDigest,
            placements: placements,
            certificateDigest: certificateDigest,
        )
    }

    public static func make(problem: PackingProblem, placements: [Placement]) throws -> SolutionCertificate {
        let ordered = placements.sorted()
        guard PackingValidator.isValid(placements: ordered, for: problem) else {
            throw GeometryError.invalidCertificate
        }
        let digest = Self.digest(problemDigest: problem.stableDigest, placements: ordered)
        return SolutionCertificate(
            problemID: problem.id,
            problemVersion: problem.version,
            problemDigest: problem.stableDigest,
            placements: ordered,
            certificateDigest: digest,
        )
    }

    public func verifies(for problem: PackingProblem) -> Bool {
        guard problemID == problem.id,
              problemVersion == problem.version,
              problemDigest == problem.stableDigest,
              placements == placements.sorted(),
              PackingValidator.isValid(placements: placements, for: problem) else {
            return false
        }
        return certificateDigest == Self.digest(problemDigest: problemDigest, placements: placements)
    }

    private static func digest(problemDigest: String, placements: [Placement]) -> String {
        StableDigest.hex(problemDigest + "||" + placements.map(\.stableKey).joined(separator: "||"))
    }
}

enum PackingValidator {
    static func isValidPartial(placements: [Placement], for problem: PackingProblem) -> Bool {
        guard placements.count <= problem.pieces.count else { return false }
        let pieceByID = Dictionary(uniqueKeysWithValues: problem.pieces.map { ($0.id, $0) })
        var placedPieceIDs = Set<String>()
        var occupied = Set<GridCoordinate>()
        let boardCells = Set(problem.board.usableCells)

        for placement in placements {
            guard let piece = pieceByID[placement.pieceID],
                  placedPieceIDs.insert(placement.pieceID).inserted,
                  let expected = try? Placement.make(
                    piece: piece,
                    orientation: placement.orientation,
                    translation: placement.translation,
                  ),
                  expected.occupiedCells == placement.occupiedCells,
                  placement.occupiedCells.allSatisfy({ boardCells.contains($0) }) else {
                return false
            }
            for cell in placement.occupiedCells where !occupied.insert(cell).inserted {
                return false
            }
        }
        return true
    }

    static func isValid(placements: [Placement], for problem: PackingProblem) -> Bool {
        guard placements.count == problem.pieces.count else { return false }
        let pieceByID = Dictionary(uniqueKeysWithValues: problem.pieces.map { ($0.id, $0) })
        guard Set(placements.map(\.pieceID)) == Set(pieceByID.keys) else { return false }

        let boardCells = Set(problem.board.usableCells)
        var occupied = Set<GridCoordinate>()
        for placement in placements {
            guard let piece = pieceByID[placement.pieceID],
                  let expected = try? Placement.make(
                    piece: piece,
                    orientation: placement.orientation,
                    translation: placement.translation,
                  ),
                  expected.occupiedCells == placement.occupiedCells,
                  placement.occupiedCells.allSatisfy({ boardCells.contains($0) }) else {
                return false
            }
            for cell in placement.occupiedCells where !occupied.insert(cell).inserted {
                return false
            }
        }
        return occupied == boardCells
    }
}
