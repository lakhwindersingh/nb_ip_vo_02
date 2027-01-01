import Foundation

public enum SpatialDifficulty: String, CaseIterable, Identifiable, Codable, Hashable, Sendable {
    case beginner
    case intermediate
    case expert

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .beginner: "Beginner"
        case .intermediate: "Intermediate"
        case .expert: "Expert"
        }
    }
}

public struct CertifiedSeedPlacement: Sendable {
    public let pieceID: String
    public let matrix: [Int]
    public let translation: GridCoordinate

    public init(pieceID: String, matrix: [Int], translation: GridCoordinate) {
        self.pieceID = pieceID
        self.matrix = matrix
        self.translation = translation
    }
}

public struct VerifiedPackingDefinition: Identifiable, Sendable {
    public let id: String
    public let title: String
    public let family: SpatialPuzzleFamily
    public let difficulty: SpatialDifficulty
    public let dimension: LatticeDimension
    public let width: Int
    public let height: Int
    public let depth: Int
    public let holes: Set<GridCoordinate>
    public let problem: PackingProblem
    public let certificate: SolutionCertificate
    public let allowReflection: Bool

    public var subtitle: String {
        let dimLabel = dimension == .threeD ? "\(width)×\(height)×\(depth)" : "\(width)×\(height)"
        let flipLabel = (dimension == .twoD && !allowReflection) ? " • One-Sided" : ""
        return "\(problem.pieces.count) pieces • \(dimLabel)\(flipLabel)"
    }
}

public struct VerifiedMacMahonDefinition: Identifiable, Sendable {
    public let id: String
    public let title: String
    public let difficulty: SpatialDifficulty
    public let rows: Int
    public let columns: Int
    public let borderColor: MacMahonEdgeColor
    public let solvedTiles: [MacMahonTile]
    public let certificate: MacMahonCertificate
}

public struct VerifiedDissectionDefinition: Identifiable, Sendable {
    public let id: String
    public let title: String
    public let family: SpatialPuzzleFamily
    public let difficulty: SpatialDifficulty
    public let target: IntegerPolygon
    public let solvedPieces: [IntegerPolygon]
    public let certificate: PolygonDissectionCertificate
}

public enum SpatialVerifiedCatalog {
    public static let packingDefinitions: [VerifiedPackingDefinition] = {
        do {
            let raw: [(String, String, SpatialPuzzleFamily, SpatialDifficulty, LatticeDimension, Int, Int, Int, [GridCoordinate], [LatticePiece], [CertifiedSeedPlacement])] = [

        ("tetromino_4x4", "Tetromino 4×4", SpatialPuzzleFamily.standardPentominoRectangles, SpatialDifficulty.beginner, LatticeDimension.twoD, 4, 4, 1, [],
         [
            try LatticePiece(id: "I4", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 2, y: 0), .init(x: 3, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "L4a", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 2)], orientationPolicy: .free),
            try LatticePiece(id: "L4b", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 2)], orientationPolicy: .free),
            try LatticePiece(id: "O4", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1)], orientationPolicy: .free),
         ],
         [
            .init(pieceID: "I4", matrix: [0, -1, 1, 0], translation: .init(x: 3, y: 0)),
            .init(pieceID: "L4a", matrix: [0, -1, -1, 0], translation: .init(x: 0, y: 2)),
            .init(pieceID: "L4b", matrix: [-1, 0, 0, 1], translation: .init(x: 1, y: 0)),
            .init(pieceID: "O4", matrix: [1, 0, 0, 1], translation: .init(x: 0, y: 0)),
         ]),
        ("pentomino_3x5", "Mini Pentomino 3×5", SpatialPuzzleFamily.standardPentominoRectangles, SpatialDifficulty.beginner, LatticeDimension.twoD, 5, 3, 1, [],
         [
            try LatticePiece(id: "N", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 0, y: 3), .init(x: 1, y: 0), .init(x: 1, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "P", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 0), .init(x: 1, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "U", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 1), .init(x: 2, y: 0), .init(x: 2, y: 1)], orientationPolicy: .free),
         ],
         [
            .init(pieceID: "N", matrix: [0, -1, -1, 0], translation: .init(x: 0, y: 1)),
            .init(pieceID: "P", matrix: [0, 1, 1, 0], translation: .init(x: 0, y: 0)),
            .init(pieceID: "U", matrix: [0, 1, -1, 0], translation: .init(x: 3, y: 0)),
         ]),
        ("pentomino_4x5", "Mini Pentomino 4×5", SpatialPuzzleFamily.standardPentominoRectangles, SpatialDifficulty.beginner, LatticeDimension.twoD, 5, 4, 1, [],
         [
            try LatticePiece(id: "F", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "L", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 0, y: 3), .init(x: 1, y: 3)], orientationPolicy: .free),
            try LatticePiece(id: "P", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 0), .init(x: 1, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "U", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 1), .init(x: 2, y: 0), .init(x: 2, y: 1)], orientationPolicy: .free),
         ],
         [
            .init(pieceID: "F", matrix: [0, 1, -1, 0], translation: .init(x: 0, y: 0)),
            .init(pieceID: "L", matrix: [0, 1, 1, 0], translation: .init(x: 1, y: 0)),
            .init(pieceID: "P", matrix: [1, 0, 0, -1], translation: .init(x: 3, y: 1)),
            .init(pieceID: "U", matrix: [1, 0, 0, 1], translation: .init(x: 0, y: 2)),
         ]),
        ("pentomino_onesided_4x5", "One-Sided Pentomino 4×5", SpatialPuzzleFamily.oneSidedPentominoes, SpatialDifficulty.beginner, LatticeDimension.twoD, 5, 4, 1, [],
         [
            try LatticePiece(id: "L", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 0, y: 3), .init(x: 1, y: 3)], orientationPolicy: .oneSided),
            try LatticePiece(id: "N", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 0, y: 3), .init(x: 1, y: 0), .init(x: 1, y: 1)], orientationPolicy: .oneSided),
            try LatticePiece(id: "P", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 0), .init(x: 1, y: 1)], orientationPolicy: .oneSided),
            try LatticePiece(id: "U", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 1), .init(x: 2, y: 0), .init(x: 2, y: 1)], orientationPolicy: .oneSided),
         ],
         [
            .init(pieceID: "L", matrix: [1, 0, 0, 1], translation: .init(x: 0, y: 0)),
            .init(pieceID: "N", matrix: [0, 1, -1, 0], translation: .init(x: 1, y: 2)),
            .init(pieceID: "P", matrix: [0, 1, -1, 0], translation: .init(x: 1, y: 0)),
            .init(pieceID: "U", matrix: [0, 1, -1, 0], translation: .init(x: 3, y: 0)),
         ]),
        ("pentomino_5x6", "Pentomino Half-Board 5×6", SpatialPuzzleFamily.standardPentominoRectangles, SpatialDifficulty.intermediate, LatticeDimension.twoD, 6, 5, 1, [],
         [
            try LatticePiece(id: "L", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 0, y: 3), .init(x: 1, y: 3)], orientationPolicy: .free),
            try LatticePiece(id: "N", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 0, y: 3), .init(x: 1, y: 0), .init(x: 1, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "P", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 0), .init(x: 1, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "T", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "U", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 1), .init(x: 2, y: 0), .init(x: 2, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "V", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 2), .init(x: 2, y: 2)], orientationPolicy: .free),
         ],
         [
            .init(pieceID: "L", matrix: [1, 0, 0, 1], translation: .init(x: 0, y: 0)),
            .init(pieceID: "N", matrix: [0, -1, -1, 0], translation: .init(x: 0, y: 3)),
            .init(pieceID: "P", matrix: [1, 0, 0, 1], translation: .init(x: 1, y: 0)),
            .init(pieceID: "T", matrix: [0, -1, 1, 0], translation: .init(x: 2, y: 1)),
            .init(pieceID: "U", matrix: [-1, 0, 0, -1], translation: .init(x: 3, y: 0)),
            .init(pieceID: "V", matrix: [0, 1, -1, 0], translation: .init(x: 3, y: 2)),
         ]),
        ("polyomino_orders_1_4", "Polyomino Orders 1–4 (5×6 − 1)", SpatialPuzzleFamily.completePolyominoOrdersOneToFive, SpatialDifficulty.intermediate, LatticeDimension.twoD, 6, 5, 1, [GridCoordinate(x: 5, y: 4, z: 0)],
         [
            try LatticePiece(id: "I3", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 2, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "I4", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 2, y: 0), .init(x: 3, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "L3", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "L4", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 2)], orientationPolicy: .free),
            try LatticePiece(id: "O1", dimension: .twoD, cells: [.init(x: 0, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "O2", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "O4", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "T4", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 2, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "Z4", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 2, y: 1)], orientationPolicy: .free),
         ],
         [
            .init(pieceID: "I3", matrix: [1, 0, 0, 1], translation: .init(x: 0, y: 3)),
            .init(pieceID: "I4", matrix: [1, 0, 0, 1], translation: .init(x: 1, y: 0)),
            .init(pieceID: "L3", matrix: [1, 0, 0, 1], translation: .init(x: 0, y: 1)),
            .init(pieceID: "L4", matrix: [0, 1, -1, 0], translation: .init(x: 3, y: 0)),
            .init(pieceID: "O1", matrix: [1, 0, 0, 1], translation: .init(x: 0, y: 0)),
            .init(pieceID: "O2", matrix: [1, 0, 0, 1], translation: .init(x: 0, y: 4)),
            .init(pieceID: "O4", matrix: [1, 0, 0, 1], translation: .init(x: 4, y: 2)),
            .init(pieceID: "T4", matrix: [-1, 0, 0, -1], translation: .init(x: 2, y: 3)),
            .init(pieceID: "Z4", matrix: [1, 0, 0, 1], translation: .init(x: 1, y: 1)),
         ]),
        ("hexomino_6x6", "Hexomino Six-Pack 6×6", SpatialPuzzleFamily.freeHexominoes, SpatialDifficulty.intermediate, LatticeDimension.twoD, 6, 6, 1, [],
         [
            try LatticePiece(id: "H1", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 2, y: 0), .init(x: 3, y: 0), .init(x: 4, y: 0), .init(x: 5, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "H2", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 2, y: 0), .init(x: 2, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "H3", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 2, y: 0), .init(x: 3, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "H4", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 2, y: 0), .init(x: 2, y: 1), .init(x: 3, y: 0), .init(x: 3, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "H5", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 2, y: 0), .init(x: 3, y: 0), .init(x: 3, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "H6", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 2, y: 0), .init(x: 2, y: 1), .init(x: 3, y: 0)], orientationPolicy: .free),
         ],
         [
            .init(pieceID: "H1", matrix: [1, 0, 0, 1], translation: .init(x: 0, y: 0)),
            .init(pieceID: "H2", matrix: [0, -1, 1, 0], translation: .init(x: 0, y: 1)),
            .init(pieceID: "H3", matrix: [1, 0, 0, 1], translation: .init(x: 0, y: 4)),
            .init(pieceID: "H4", matrix: [1, 0, 0, -1], translation: .init(x: 2, y: 4)),
            .init(pieceID: "H5", matrix: [1, 0, 0, 1], translation: .init(x: 2, y: 1)),
            .init(pieceID: "H6", matrix: [-1, 0, 0, -1], translation: .init(x: 2, y: 2)),
         ]),
        ("pentomino_6x10", "Standard 12 Pentominoes (6×10)", SpatialPuzzleFamily.standardPentominoRectangles, SpatialDifficulty.expert, LatticeDimension.twoD, 10, 6, 1, [],
         [
            try LatticePiece(id: "F", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "I", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 2, y: 0), .init(x: 3, y: 0), .init(x: 4, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "L", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 0, y: 3), .init(x: 1, y: 3)], orientationPolicy: .free),
            try LatticePiece(id: "N", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 0, y: 3), .init(x: 1, y: 0), .init(x: 1, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "P", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 0), .init(x: 1, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "T", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "U", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 1), .init(x: 2, y: 0), .init(x: 2, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "V", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 2), .init(x: 2, y: 2)], orientationPolicy: .free),
            try LatticePiece(id: "W", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 2)], orientationPolicy: .free),
            try LatticePiece(id: "X", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "Y", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 1, y: 3)], orientationPolicy: .free),
            try LatticePiece(id: "Z", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 2)], orientationPolicy: .free),
         ],
         [
            .init(pieceID: "F", matrix: [0, 1, -1, 0], translation: .init(x: 0, y: 0)),
            .init(pieceID: "I", matrix: [1, 0, 0, 1], translation: .init(x: 1, y: 0)),
            .init(pieceID: "L", matrix: [1, 0, 0, 1], translation: .init(x: 0, y: 2)),
            .init(pieceID: "N", matrix: [0, 1, -1, 0], translation: .init(x: 4, y: 2)),
            .init(pieceID: "P", matrix: [0, -1, 1, 0], translation: .init(x: 1, y: 4)),
            .init(pieceID: "T", matrix: [0, -1, 1, 0], translation: .init(x: 4, y: 0)),
            .init(pieceID: "U", matrix: [-1, 0, 0, -1], translation: .init(x: 7, y: 0)),
            .init(pieceID: "V", matrix: [0, 1, -1, 0], translation: .init(x: 7, y: 3)),
            .init(pieceID: "W", matrix: [0, 1, -1, 0], translation: .init(x: 1, y: 1)),
            .init(pieceID: "X", matrix: [1, 0, 0, 1], translation: .init(x: 7, y: 1)),
            .init(pieceID: "Y", matrix: [0, 1, -1, 0], translation: .init(x: 5, y: 4)),
            .init(pieceID: "Z", matrix: [1, 0, 0, 1], translation: .init(x: 3, y: 3)),
         ]),
        ("pentomino_5x12", "Standard 12 Pentominoes (5×12)", SpatialPuzzleFamily.standardPentominoRectangles, SpatialDifficulty.expert, LatticeDimension.twoD, 12, 5, 1, [],
         [
            try LatticePiece(id: "F", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "I", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 2, y: 0), .init(x: 3, y: 0), .init(x: 4, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "L", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 0, y: 3), .init(x: 1, y: 3)], orientationPolicy: .free),
            try LatticePiece(id: "N", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 0, y: 3), .init(x: 1, y: 0), .init(x: 1, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "P", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 0), .init(x: 1, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "T", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "U", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 1), .init(x: 2, y: 0), .init(x: 2, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "V", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 2), .init(x: 2, y: 2)], orientationPolicy: .free),
            try LatticePiece(id: "W", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 2)], orientationPolicy: .free),
            try LatticePiece(id: "X", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "Y", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 1, y: 3)], orientationPolicy: .free),
            try LatticePiece(id: "Z", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 2)], orientationPolicy: .free),
         ],
         [
            .init(pieceID: "F", matrix: [0, 1, -1, 0], translation: .init(x: 0, y: 0)),
            .init(pieceID: "I", matrix: [1, 0, 0, 1], translation: .init(x: 1, y: 0)),
            .init(pieceID: "L", matrix: [-1, 0, 0, 1], translation: .init(x: 10, y: 0)),
            .init(pieceID: "N", matrix: [0, 1, -1, 0], translation: .init(x: 6, y: 0)),
            .init(pieceID: "P", matrix: [1, 0, 0, -1], translation: .init(x: 0, y: 2)),
            .init(pieceID: "T", matrix: [1, 0, 0, 1], translation: .init(x: 4, y: 1)),
            .init(pieceID: "U", matrix: [1, 0, 0, 1], translation: .init(x: 2, y: 3)),
            .init(pieceID: "V", matrix: [-1, 0, 0, -1], translation: .init(x: 8, y: 0)),
            .init(pieceID: "W", matrix: [0, -1, 1, 0], translation: .init(x: 7, y: 2)),
            .init(pieceID: "X", matrix: [1, 0, 0, 1], translation: .init(x: 2, y: 1)),
            .init(pieceID: "Y", matrix: [0, 1, 1, 0], translation: .init(x: 8, y: 3)),
            .init(pieceID: "Z", matrix: [-1, 0, 0, 1], translation: .init(x: 5, y: 2)),
         ]),
        ("pentomino_4x15", "Standard 12 Pentominoes (4×15)", SpatialPuzzleFamily.standardPentominoRectangles, SpatialDifficulty.expert, LatticeDimension.twoD, 15, 4, 1, [],
         [
            try LatticePiece(id: "F", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "I", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 2, y: 0), .init(x: 3, y: 0), .init(x: 4, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "L", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 0, y: 3), .init(x: 1, y: 3)], orientationPolicy: .free),
            try LatticePiece(id: "N", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 0, y: 3), .init(x: 1, y: 0), .init(x: 1, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "P", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 0), .init(x: 1, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "T", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "U", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 1), .init(x: 2, y: 0), .init(x: 2, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "V", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 2), .init(x: 2, y: 2)], orientationPolicy: .free),
            try LatticePiece(id: "W", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 2)], orientationPolicy: .free),
            try LatticePiece(id: "X", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "Y", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 1, y: 3)], orientationPolicy: .free),
            try LatticePiece(id: "Z", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 2)], orientationPolicy: .free),
         ],
         [
            .init(pieceID: "F", matrix: [0, 1, -1, 0], translation: .init(x: 0, y: 0)),
            .init(pieceID: "I", matrix: [1, 0, 0, 1], translation: .init(x: 6, y: 0)),
            .init(pieceID: "L", matrix: [0, -1, -1, 0], translation: .init(x: 0, y: 2)),
            .init(pieceID: "N", matrix: [0, -1, 1, 0], translation: .init(x: 2, y: 2)),
            .init(pieceID: "P", matrix: [0, 1, -1, 0], translation: .init(x: 6, y: 2)),
            .init(pieceID: "T", matrix: [0, -1, 1, 0], translation: .init(x: 9, y: 0)),
            .init(pieceID: "U", matrix: [1, 0, 0, 1], translation: .init(x: 10, y: 2)),
            .init(pieceID: "V", matrix: [-1, 0, 0, -1], translation: .init(x: 12, y: 0)),
            .init(pieceID: "W", matrix: [-1, 0, 0, -1], translation: .init(x: 7, y: 1)),
            .init(pieceID: "X", matrix: [1, 0, 0, 1], translation: .init(x: 4, y: 0)),
            .init(pieceID: "Y", matrix: [0, -1, -1, 0], translation: .init(x: 1, y: 0)),
            .init(pieceID: "Z", matrix: [1, 0, 0, 1], translation: .init(x: 12, y: 1)),
         ]),
        ("pentomino_8x8_dudeney", "Dudeney 8×8 Checkerboard", SpatialPuzzleFamily.dudeneyEightByEightPentominoes, SpatialDifficulty.expert, LatticeDimension.twoD, 8, 8, 1, [GridCoordinate(x: 3, y: 3, z: 0), GridCoordinate(x: 3, y: 4, z: 0), GridCoordinate(x: 4, y: 3, z: 0), GridCoordinate(x: 4, y: 4, z: 0)],
         [
            try LatticePiece(id: "F", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "I", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 2, y: 0), .init(x: 3, y: 0), .init(x: 4, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "L", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 0, y: 3), .init(x: 1, y: 3)], orientationPolicy: .free),
            try LatticePiece(id: "N", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 0, y: 3), .init(x: 1, y: 0), .init(x: 1, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "P", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 0), .init(x: 1, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "T", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "U", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 1), .init(x: 2, y: 0), .init(x: 2, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "V", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 2), .init(x: 2, y: 2)], orientationPolicy: .free),
            try LatticePiece(id: "W", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 2)], orientationPolicy: .free),
            try LatticePiece(id: "X", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "Y", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 1, y: 3)], orientationPolicy: .free),
            try LatticePiece(id: "Z", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 2)], orientationPolicy: .free),
         ],
         [
            .init(pieceID: "F", matrix: [0, 1, -1, 0], translation: .init(x: 0, y: 0)),
            .init(pieceID: "I", matrix: [1, 0, 0, 1], translation: .init(x: 1, y: 0)),
            .init(pieceID: "L", matrix: [0, 1, -1, 0], translation: .init(x: 4, y: 6)),
            .init(pieceID: "N", matrix: [0, 1, 1, 0], translation: .init(x: 2, y: 6)),
            .init(pieceID: "P", matrix: [-1, 0, 0, -1], translation: .init(x: 0, y: 5)),
            .init(pieceID: "T", matrix: [0, 1, -1, 0], translation: .init(x: 2, y: 4)),
            .init(pieceID: "U", matrix: [-1, 0, 0, -1], translation: .init(x: 5, y: 3)),
            .init(pieceID: "V", matrix: [0, 1, -1, 0], translation: .init(x: 5, y: 0)),
            .init(pieceID: "W", matrix: [0, 1, -1, 0], translation: .init(x: 1, y: 1)),
            .init(pieceID: "X", matrix: [1, 0, 0, 1], translation: .init(x: 5, y: 4)),
            .init(pieceID: "Y", matrix: [-1, 0, 0, -1], translation: .init(x: 0, y: 2)),
            .init(pieceID: "Z", matrix: [0, -1, 1, 0], translation: .init(x: 4, y: 0)),
         ]),
        ("polyomino_orders_1_5", "Complete Orders 1–5 (9×10 − 1)", SpatialPuzzleFamily.completePolyominoOrdersOneToFive, SpatialDifficulty.expert, LatticeDimension.twoD, 10, 9, 1, [GridCoordinate(x: 4, y: 4, z: 0)],
         [
            try LatticePiece(id: "F", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "I", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 2, y: 0), .init(x: 3, y: 0), .init(x: 4, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "I3", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 2, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "I4", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 2, y: 0), .init(x: 3, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "L", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 0, y: 3), .init(x: 1, y: 3)], orientationPolicy: .free),
            try LatticePiece(id: "L3", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "L4", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 2)], orientationPolicy: .free),
            try LatticePiece(id: "N", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 0, y: 3), .init(x: 1, y: 0), .init(x: 1, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "O1", dimension: .twoD, cells: [.init(x: 0, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "O2", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "O4", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "P", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 0), .init(x: 1, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "T", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "T4", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 2, y: 0)], orientationPolicy: .free),
            try LatticePiece(id: "U", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 1), .init(x: 2, y: 0), .init(x: 2, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "V", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 2), .init(x: 2, y: 2)], orientationPolicy: .free),
            try LatticePiece(id: "W", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 2)], orientationPolicy: .free),
            try LatticePiece(id: "X", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 1)], orientationPolicy: .free),
            try LatticePiece(id: "Y", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 1, y: 3)], orientationPolicy: .free),
            try LatticePiece(id: "Z", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 2)], orientationPolicy: .free),
            try LatticePiece(id: "Z4", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 2, y: 1)], orientationPolicy: .free),
         ],
         [
            .init(pieceID: "F", matrix: [0, 1, -1, 0], translation: .init(x: 1, y: 0)),
            .init(pieceID: "I", matrix: [1, 0, 0, 1], translation: .init(x: 2, y: 0)),
            .init(pieceID: "I3", matrix: [1, 0, 0, 1], translation: .init(x: 7, y: 0)),
            .init(pieceID: "I4", matrix: [0, -1, 1, 0], translation: .init(x: 9, y: 4)),
            .init(pieceID: "L", matrix: [0, 1, -1, 0], translation: .init(x: 3, y: 6)),
            .init(pieceID: "L3", matrix: [1, 0, 0, 1], translation: .init(x: 8, y: 7)),
            .init(pieceID: "L4", matrix: [0, -1, 1, 0], translation: .init(x: 5, y: 1)),
            .init(pieceID: "N", matrix: [0, 1, -1, 0], translation: .init(x: 1, y: 7)),
            .init(pieceID: "O1", matrix: [1, 0, 0, 1], translation: .init(x: 0, y: 0)),
            .init(pieceID: "O2", matrix: [1, 0, 0, 1], translation: .init(x: 0, y: 8)),
            .init(pieceID: "O4", matrix: [1, 0, 0, 1], translation: .init(x: 8, y: 1)),
            .init(pieceID: "P", matrix: [-1, 0, 0, -1], translation: .init(x: 3, y: 1)),
            .init(pieceID: "T", matrix: [0, 1, -1, 0], translation: .init(x: 0, y: 5)),
            .init(pieceID: "T4", matrix: [1, 0, 0, 1], translation: .init(x: 7, y: 3)),
            .init(pieceID: "U", matrix: [0, -1, 1, 0], translation: .init(x: 1, y: 3)),
            .init(pieceID: "V", matrix: [0, 1, -1, 0], translation: .init(x: 5, y: 6)),
            .init(pieceID: "W", matrix: [-1, 0, 0, -1], translation: .init(x: 6, y: 4)),
            .init(pieceID: "X", matrix: [1, 0, 0, 1], translation: .init(x: 4, y: 4)),
            .init(pieceID: "Y", matrix: [-1, 0, 0, 1], translation: .init(x: 0, y: 1)),
            .init(pieceID: "Z", matrix: [1, 0, 0, 1], translation: .init(x: 2, y: 4)),
            .init(pieceID: "Z4", matrix: [-1, 0, 0, 1], translation: .init(x: 5, y: 2)),
         ]),
        ("slothouber_graatsma_3x3x3", "Slothouber–Graatsma 3×3×3", SpatialPuzzleFamily.slothouberGraatsma, SpatialDifficulty.intermediate, LatticeDimension.threeD, 3, 3, 3, [],
         [
            try LatticePiece(id: "B1", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 1, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 1, y: 1, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "B2", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 1, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 1, y: 1, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "B3", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 1, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 1, y: 1, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "B4", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 1, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 1, y: 1, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "B5", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 1, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 1, y: 1, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "B6", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 1, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 1, y: 1, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "U1", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "U2", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "U3", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0)], orientationPolicy: .oneSided),
         ],
         [
            .init(pieceID: "B1", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 0, y: 0, z: 0)),
            .init(pieceID: "B2", matrix: [-1, 0, 0, 0, 0, -1, 0, -1, 0], translation: .init(x: 0, y: 2, z: 0)),
            .init(pieceID: "B3", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 1, y: 1, z: 2)),
            .init(pieceID: "B4", matrix: [0, 0, -1, -1, 0, 0, 0, 1, 0], translation: .init(x: 0, y: 0, z: 1)),
            .init(pieceID: "B5", matrix: [-1, 0, 0, 0, 0, -1, 0, -1, 0], translation: .init(x: 1, y: 0, z: 1)),
            .init(pieceID: "B6", matrix: [0, 0, -1, -1, 0, 0, 0, 1, 0], translation: .init(x: 2, y: 1, z: 0)),
            .init(pieceID: "U1", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 0, y: 2, z: 2)),
            .init(pieceID: "U2", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 1, y: 1, z: 1)),
            .init(pieceID: "U3", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 2, y: 0, z: 0)),
         ]),
        ("pentacube_box_5x4x3", "3D Pentacube Box (5×4×3)", SpatialPuzzleFamily.pentacubeBoxPacking, SpatialDifficulty.expert, LatticeDimension.threeD, 5, 4, 3, [],
         [
            try LatticePiece(id: "F", dimension: .threeD, cells: [.init(x: 0, y: 1, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 1, y: 1, z: 0), .init(x: 1, y: 2, z: 0), .init(x: 2, y: 0, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "I", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 2, y: 0, z: 0), .init(x: 3, y: 0, z: 0), .init(x: 4, y: 0, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "L", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 1, z: 0), .init(x: 0, y: 2, z: 0), .init(x: 0, y: 3, z: 0), .init(x: 1, y: 3, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "N", dimension: .threeD, cells: [.init(x: 0, y: 1, z: 0), .init(x: 0, y: 2, z: 0), .init(x: 0, y: 3, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 1, y: 1, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "P", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 1, z: 0), .init(x: 0, y: 2, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 1, y: 1, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "T", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 1, y: 1, z: 0), .init(x: 1, y: 2, z: 0), .init(x: 2, y: 0, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "U", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 1, z: 0), .init(x: 1, y: 1, z: 0), .init(x: 2, y: 0, z: 0), .init(x: 2, y: 1, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "V", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 1, z: 0), .init(x: 0, y: 2, z: 0), .init(x: 1, y: 2, z: 0), .init(x: 2, y: 2, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "W", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 1, z: 0), .init(x: 1, y: 1, z: 0), .init(x: 1, y: 2, z: 0), .init(x: 2, y: 2, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "X", dimension: .threeD, cells: [.init(x: 0, y: 1, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 1, y: 1, z: 0), .init(x: 1, y: 2, z: 0), .init(x: 2, y: 1, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "Y", dimension: .threeD, cells: [.init(x: 0, y: 1, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 1, y: 1, z: 0), .init(x: 1, y: 2, z: 0), .init(x: 1, y: 3, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "Z", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 1, y: 1, z: 0), .init(x: 1, y: 2, z: 0), .init(x: 2, y: 2, z: 0)], orientationPolicy: .oneSided),
         ],
         [
            .init(pieceID: "F", matrix: [-1, 0, 0, 0, 1, 0, 0, 0, -1], translation: .init(x: 0, y: 0, z: 0)),
            .init(pieceID: "I", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 0, y: 3, z: 0)),
            .init(pieceID: "L", matrix: [0, -1, 0, 0, 0, 1, -1, 0, 0], translation: .init(x: 0, y: 1, z: 0)),
            .init(pieceID: "N", matrix: [0, 1, 0, 0, 0, -1, -1, 0, 0], translation: .init(x: 0, y: 0, z: 1)),
            .init(pieceID: "P", matrix: [0, -1, 0, 0, 0, 1, -1, 0, 0], translation: .init(x: 1, y: 2, z: 0)),
            .init(pieceID: "T", matrix: [0, -1, 0, 0, 0, -1, 1, 0, 0], translation: .init(x: 2, y: 0, z: 0)),
            .init(pieceID: "U", matrix: [0, 0, -1, 1, 0, 0, 0, -1, 0], translation: .init(x: 4, y: 1, z: 1)),
            .init(pieceID: "V", matrix: [0, 0, -1, -1, 0, 0, 0, 1, 0], translation: .init(x: 0, y: 0, z: 0)),
            .init(pieceID: "W", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 2, y: 0, z: 0)),
            .init(pieceID: "X", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 2, y: 1, z: 2)),
            .init(pieceID: "Y", matrix: [0, -1, 0, 0, 0, 1, -1, 0, 0], translation: .init(x: 0, y: 3, z: 1)),
            .init(pieceID: "Z", matrix: [-1, 0, 0, 0, 1, 0, 0, 0, -1], translation: .init(x: 0, y: 1, z: 2)),
         ]),
        ("pentacube_box_6x5x2", "3D Pentacube Box (6×5×2)", SpatialPuzzleFamily.pentacubeBoxPacking, SpatialDifficulty.expert, LatticeDimension.threeD, 6, 5, 2, [],
         [
            try LatticePiece(id: "F", dimension: .threeD, cells: [.init(x: 0, y: 1, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 1, y: 1, z: 0), .init(x: 1, y: 2, z: 0), .init(x: 2, y: 0, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "I", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 2, y: 0, z: 0), .init(x: 3, y: 0, z: 0), .init(x: 4, y: 0, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "L", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 1, z: 0), .init(x: 0, y: 2, z: 0), .init(x: 0, y: 3, z: 0), .init(x: 1, y: 3, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "N", dimension: .threeD, cells: [.init(x: 0, y: 1, z: 0), .init(x: 0, y: 2, z: 0), .init(x: 0, y: 3, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 1, y: 1, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "P", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 1, z: 0), .init(x: 0, y: 2, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 1, y: 1, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "T", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 1, y: 1, z: 0), .init(x: 1, y: 2, z: 0), .init(x: 2, y: 0, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "U", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 1, z: 0), .init(x: 1, y: 1, z: 0), .init(x: 2, y: 0, z: 0), .init(x: 2, y: 1, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "V", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 1, z: 0), .init(x: 0, y: 2, z: 0), .init(x: 1, y: 2, z: 0), .init(x: 2, y: 2, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "W", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 1, z: 0), .init(x: 1, y: 1, z: 0), .init(x: 1, y: 2, z: 0), .init(x: 2, y: 2, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "X", dimension: .threeD, cells: [.init(x: 0, y: 1, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 1, y: 1, z: 0), .init(x: 1, y: 2, z: 0), .init(x: 2, y: 1, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "Y", dimension: .threeD, cells: [.init(x: 0, y: 1, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 1, y: 1, z: 0), .init(x: 1, y: 2, z: 0), .init(x: 1, y: 3, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "Z", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 1, y: 1, z: 0), .init(x: 1, y: 2, z: 0), .init(x: 2, y: 2, z: 0)], orientationPolicy: .oneSided),
         ],
         [
            .init(pieceID: "F", matrix: [-1, 0, 0, 0, 1, 0, 0, 0, -1], translation: .init(x: 0, y: 0, z: 0)),
            .init(pieceID: "I", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 0, y: 0, z: 1)),
            .init(pieceID: "L", matrix: [1, 0, 0, 0, 1, 0, 0, 0, 1], translation: .init(x: 0, y: 1, z: 0)),
            .init(pieceID: "N", matrix: [0, -1, 0, 1, 0, 0, 0, 0, 1], translation: .init(x: 2, y: 0, z: 0)),
            .init(pieceID: "P", matrix: [0, -1, 0, 0, 0, -1, 1, 0, 0], translation: .init(x: 3, y: 4, z: 0)),
            .init(pieceID: "T", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 3, y: 1, z: 1)),
            .init(pieceID: "U", matrix: [0, 0, -1, -1, 0, 0, 0, 1, 0], translation: .init(x: 5, y: 0, z: 0)),
            .init(pieceID: "V", matrix: [1, 0, 0, 0, -1, 0, 0, 0, -1], translation: .init(x: 0, y: 1, z: 1)),
            .init(pieceID: "W", matrix: [1, 0, 0, 0, 1, 0, 0, 0, 1], translation: .init(x: 3, y: 1, z: 0)),
            .init(pieceID: "X", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 1, y: 2, z: 0)),
            .init(pieceID: "Y", matrix: [0, -1, 0, 1, 0, 0, 0, 0, 1], translation: .init(x: 0, y: 3, z: 1)),
            .init(pieceID: "Z", matrix: [0, -1, 0, 1, 0, 0, 0, 0, 1], translation: .init(x: 1, y: 1, z: 1)),
         ]),
        ("conway_cube_4x4x4", "Conway Cube 4×4×4", SpatialPuzzleFamily.conwayCubePacking, SpatialDifficulty.expert, LatticeDimension.threeD, 4, 4, 4, [],
         [
            try LatticePiece(id: "A1", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 0, z: 1), .init(x: 0, y: 0, z: 2), .init(x: 0, y: 0, z: 3), .init(x: 0, y: 1, z: 0), .init(x: 0, y: 1, z: 1), .init(x: 0, y: 1, z: 2), .init(x: 0, y: 1, z: 3)], orientationPolicy: .oneSided),
            try LatticePiece(id: "A2", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 0, z: 1), .init(x: 0, y: 0, z: 2), .init(x: 0, y: 0, z: 3), .init(x: 0, y: 1, z: 0), .init(x: 0, y: 1, z: 1), .init(x: 0, y: 1, z: 2), .init(x: 0, y: 1, z: 3)], orientationPolicy: .oneSided),
            try LatticePiece(id: "A3", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 0, z: 1), .init(x: 0, y: 0, z: 2), .init(x: 0, y: 0, z: 3), .init(x: 0, y: 1, z: 0), .init(x: 0, y: 1, z: 1), .init(x: 0, y: 1, z: 2), .init(x: 0, y: 1, z: 3)], orientationPolicy: .oneSided),
            try LatticePiece(id: "A4", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 0, z: 1), .init(x: 0, y: 0, z: 2), .init(x: 0, y: 0, z: 3), .init(x: 0, y: 1, z: 0), .init(x: 0, y: 1, z: 1), .init(x: 0, y: 1, z: 2), .init(x: 0, y: 1, z: 3)], orientationPolicy: .oneSided),
            try LatticePiece(id: "A5", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 0, z: 1), .init(x: 0, y: 0, z: 2), .init(x: 0, y: 0, z: 3), .init(x: 0, y: 1, z: 0), .init(x: 0, y: 1, z: 1), .init(x: 0, y: 1, z: 2), .init(x: 0, y: 1, z: 3)], orientationPolicy: .oneSided),
            try LatticePiece(id: "A6", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 0, z: 1), .init(x: 0, y: 0, z: 2), .init(x: 0, y: 0, z: 3), .init(x: 0, y: 1, z: 0), .init(x: 0, y: 1, z: 1), .init(x: 0, y: 1, z: 2), .init(x: 0, y: 1, z: 3)], orientationPolicy: .oneSided),
            try LatticePiece(id: "B1", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 0, z: 1), .init(x: 0, y: 0, z: 2)], orientationPolicy: .oneSided),
            try LatticePiece(id: "B2", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 0, z: 1), .init(x: 0, y: 0, z: 2)], orientationPolicy: .oneSided),
            try LatticePiece(id: "B3", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 0, z: 1), .init(x: 0, y: 0, z: 2)], orientationPolicy: .oneSided),
            try LatticePiece(id: "C1", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0), .init(x: 0, y: 1, z: 0), .init(x: 1, y: 0, z: 0), .init(x: 1, y: 1, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "U1", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "U2", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "U3", dimension: .threeD, cells: [.init(x: 0, y: 0, z: 0)], orientationPolicy: .oneSided),
         ],
         [
            .init(pieceID: "A1", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 0, y: 0, z: 0)),
            .init(pieceID: "A2", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 0, y: 2, z: 0)),
            .init(pieceID: "A3", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 1, y: 0, z: 0)),
            .init(pieceID: "A4", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 1, y: 2, z: 0)),
            .init(pieceID: "A5", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 2, y: 0, z: 0)),
            .init(pieceID: "A6", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 2, y: 2, z: 0)),
            .init(pieceID: "B1", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 3, y: 0, z: 0)),
            .init(pieceID: "B2", matrix: [-1, 0, 0, 0, 0, -1, 0, -1, 0], translation: .init(x: 3, y: 0, z: 3)),
            .init(pieceID: "B3", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 3, y: 3, z: 1)),
            .init(pieceID: "C1", matrix: [0, 0, -1, -1, 0, 0, 0, 1, 0], translation: .init(x: 3, y: 1, z: 0)),
            .init(pieceID: "U1", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 3, y: 3, z: 0)),
            .init(pieceID: "U2", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 3, y: 1, z: 2)),
            .init(pieceID: "U3", matrix: [-1, 0, 0, 0, -1, 0, 0, 0, 1], translation: .init(x: 3, y: 2, z: 2)),
         ]),
        ("pentomino_onesided_9x10", "18 One-Sided Pentominoes (9×10)", SpatialPuzzleFamily.oneSidedPentominoes, SpatialDifficulty.expert, LatticeDimension.twoD, 10, 9, 1, [],
         [
            try LatticePiece(id: "Fa", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 1)], orientationPolicy: .oneSided),
            try LatticePiece(id: "Fb", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 1)], orientationPolicy: .oneSided),
            try LatticePiece(id: "I", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 0, y: 3), .init(x: 0, y: 4)], orientationPolicy: .oneSided),
            try LatticePiece(id: "La", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 0, y: 3), .init(x: 1, y: 3)], orientationPolicy: .oneSided),
            try LatticePiece(id: "Lb", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 0, y: 3), .init(x: 1, y: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "Na", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 2, y: 1), .init(x: 3, y: 1)], orientationPolicy: .oneSided),
            try LatticePiece(id: "Nb", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 2), .init(x: 1, y: 3)], orientationPolicy: .oneSided),
            try LatticePiece(id: "Pa", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 0), .init(x: 1, y: 1)], orientationPolicy: .oneSided),
            try LatticePiece(id: "Pb", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 1), .init(x: 1, y: 2)], orientationPolicy: .oneSided),
            try LatticePiece(id: "T", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 1), .init(x: 2, y: 1)], orientationPolicy: .oneSided),
            try LatticePiece(id: "U", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 0), .init(x: 1, y: 2)], orientationPolicy: .oneSided),
            try LatticePiece(id: "V", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 1, y: 0), .init(x: 2, y: 0)], orientationPolicy: .oneSided),
            try LatticePiece(id: "W", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 2)], orientationPolicy: .oneSided),
            try LatticePiece(id: "X", dimension: .twoD, cells: [.init(x: 0, y: 1), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 1)], orientationPolicy: .oneSided),
            try LatticePiece(id: "Ya", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 0, y: 3), .init(x: 1, y: 2)], orientationPolicy: .oneSided),
            try LatticePiece(id: "Yb", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 0, y: 2), .init(x: 0, y: 3), .init(x: 1, y: 1)], orientationPolicy: .oneSided),
            try LatticePiece(id: "Za", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 1, y: 0), .init(x: 1, y: 1), .init(x: 1, y: 2), .init(x: 2, y: 2)], orientationPolicy: .oneSided),
            try LatticePiece(id: "Zb", dimension: .twoD, cells: [.init(x: 0, y: 0), .init(x: 0, y: 1), .init(x: 1, y: 1), .init(x: 2, y: 1), .init(x: 2, y: 2)], orientationPolicy: .oneSided),
         ],
         [
            .init(pieceID: "Fa", matrix: [1, 0, 0, 1], translation: .init(x: 0, y: 0)),
            .init(pieceID: "Fb", matrix: [0, -1, 1, 0], translation: .init(x: 0, y: 5)),
            .init(pieceID: "I", matrix: [0, -1, 1, 0], translation: .init(x: 1, y: 0)),
            .init(pieceID: "La", matrix: [1, 0, 0, 1], translation: .init(x: 0, y: 2)),
            .init(pieceID: "Lb", matrix: [0, 1, -1, 0], translation: .init(x: 0, y: 7)),
            .init(pieceID: "Na", matrix: [-1, 0, 0, -1], translation: .init(x: 2, y: 7)),
            .init(pieceID: "Nb", matrix: [1, 0, 0, 1], translation: .init(x: 6, y: 0)),
            .init(pieceID: "Pa", matrix: [-1, 0, 0, -1], translation: .init(x: 1, y: 2)),
            .init(pieceID: "Pb", matrix: [0, -1, 1, 0], translation: .init(x: 3, y: 1)),
            .init(pieceID: "T", matrix: [1, 0, 0, 1], translation: .init(x: 6, y: 5)),
            .init(pieceID: "U", matrix: [-1, 0, 0, -1], translation: .init(x: 8, y: 5)),
            .init(pieceID: "V", matrix: [0, -1, 1, 0], translation: .init(x: 7, y: 0)),
            .init(pieceID: "W", matrix: [1, 0, 0, 1], translation: .init(x: 3, y: 3)),
            .init(pieceID: "X", matrix: [1, 0, 0, 1], translation: .init(x: 4, y: 2)),
            .init(pieceID: "Ya", matrix: [0, -1, 1, 0], translation: .init(x: 6, y: 4)),
            .init(pieceID: "Yb", matrix: [0, 1, -1, 0], translation: .init(x: 6, y: 7)),
            .init(pieceID: "Za", matrix: [1, 0, 0, 1], translation: .init(x: 7, y: 1)),
            .init(pieceID: "Zb", matrix: [1, 0, 0, 1], translation: .init(x: 3, y: 5)),
         ]),
            ]
            return try raw.map { entry in
                let (id, title, family, diff, dim, width, height, depth, holeList, pieces, seeds) = entry
                let holeSet = Set(holeList)
                var usable: [GridCoordinate] = []
                for z in 0..<depth {
                    for y in 0..<height {
                        for x in 0..<width {
                            let coord = GridCoordinate(x: x, y: y, z: dim == .threeD ? z : 0)
                            if !holeSet.contains(coord) { usable.append(coord) }
                        }
                    }
                }
                let board = try BoardMask(id: "\(id)_board", dimension: dim, usableCells: usable)
                let problem = try PackingProblem(id: id, board: board, pieces: pieces)
                let pieceByID = Dictionary(uniqueKeysWithValues: pieces.map { ($0.id, $0) })
                let placements = try seeds.map { seed -> Placement in
                    guard let piece = pieceByID[seed.pieceID] else { throw GeometryError.invalidCertificate }
                    let transform = try LatticeTransform(dimension: dim, matrix: seed.matrix)
                    return try Placement.make(piece: piece, orientation: transform, translation: seed.translation)
                }
                let cert = try SolutionCertificate.make(problem: problem, placements: placements)
                guard cert.verifies(for: problem) else { throw GeometryError.invalidCertificate }
                let allowFlip = pieces.allSatisfy { $0.orientationPolicy == .free }
                return VerifiedPackingDefinition(
                    id: id,
                    title: title,
                    family: family,
                    difficulty: diff,
                    dimension: dim,
                    width: width,
                    height: height,
                    depth: depth,
                    holes: holeSet,
                    problem: problem,
                    certificate: cert,
                    allowReflection: allowFlip
                )
            }
        } catch {
            assertionFailure("Failed to build verified packing catalog: \(error)")
            return []
        }
    }()

    public static let macMahonDefinitions: [VerifiedMacMahonDefinition] = {
        do {
            let raw: [(String, String, SpatialDifficulty, Int, Int, MacMahonEdgeColor, [MacMahonTile])] = [

        ("macmahon_2x2", "MacMahon Intro (2×2)", SpatialDifficulty.beginner, 2, 2, .red, [
            try MacMahonTile(id: "M01", top: .red, right: .blue, bottom: .yellow, left: .red),
            try MacMahonTile(id: "M02", top: .red, right: .red, bottom: .blue, left: .blue),
            try MacMahonTile(id: "M03", top: .yellow, right: .yellow, bottom: .red, left: .red),
            try MacMahonTile(id: "M04", top: .blue, right: .red, bottom: .red, left: .yellow),
        ]),
        ("macmahon_2x3", "MacMahon Classic (2×3)", SpatialDifficulty.intermediate, 2, 3, .red, [
            try MacMahonTile(id: "M01", top: .red, right: .blue, bottom: .yellow, left: .red),
            try MacMahonTile(id: "M02", top: .red, right: .yellow, bottom: .blue, left: .blue),
            try MacMahonTile(id: "M03", top: .red, right: .red, bottom: .yellow, left: .yellow),
            try MacMahonTile(id: "M04", top: .yellow, right: .blue, bottom: .red, left: .red),
            try MacMahonTile(id: "M05", top: .blue, right: .yellow, bottom: .red, left: .blue),
            try MacMahonTile(id: "M06", top: .yellow, right: .red, bottom: .red, left: .yellow),
        ]),
            ]
            return try raw.map { id, title, diff, rows, cols, border, tiles in
                let cert = try MacMahonValidator.validate(rows: rows, columns: cols, tiles: tiles, uniformBorderColor: border)
                return VerifiedMacMahonDefinition(
                    id: id,
                    title: title,
                    difficulty: diff,
                    rows: rows,
                    columns: cols,
                    borderColor: border,
                    solvedTiles: tiles,
                    certificate: cert
                )
            }
        } catch {
            assertionFailure("Failed to build verified MacMahon catalog: \(error)")
            return []
        }
    }()

    public static let dissectionDefinitions: [VerifiedDissectionDefinition] = {
        do {
            let raw: [(String, String, SpatialPuzzleFamily, SpatialDifficulty, IntegerPolygon, [IntegerPolygon])] = [

        ("tangram_4x4", "Tangram (7 Pieces)", SpatialPuzzleFamily.tangram, SpatialDifficulty.beginner,
         try IntegerPolygon(id: "tangram_4x4_target", vertices: [.init(x: 0, y: 0), .init(x: 4, y: 0), .init(x: 4, y: 4), .init(x: 0, y: 4)]),
         [
            try IntegerPolygon(id: "LT1", vertices: [.init(x: 0, y: 0), .init(x: 4, y: 0), .init(x: 2, y: 2)]),
            try IntegerPolygon(id: "LT2", vertices: [.init(x: 0, y: 0), .init(x: 2, y: 2), .init(x: 0, y: 4)]),
            try IntegerPolygon(id: "MT", vertices: [.init(x: 4, y: 2), .init(x: 4, y: 4), .init(x: 2, y: 4)]),
            try IntegerPolygon(id: "PA", vertices: [.init(x: 3, y: 1), .init(x: 4, y: 0), .init(x: 4, y: 2), .init(x: 3, y: 3)]),
            try IntegerPolygon(id: "SQ", vertices: [.init(x: 1, y: 3), .init(x: 2, y: 2), .init(x: 3, y: 3), .init(x: 2, y: 4)]),
            try IntegerPolygon(id: "ST1", vertices: [.init(x: 2, y: 2), .init(x: 3, y: 1), .init(x: 3, y: 3)]),
            try IntegerPolygon(id: "ST2", vertices: [.init(x: 0, y: 4), .init(x: 1, y: 3), .init(x: 2, y: 4)]),
         ]),
        ("four_piece_square_8x8", "Four-Piece Pinwheel (8×8)", SpatialPuzzleFamily.fourTsDissection, SpatialDifficulty.beginner,
         try IntegerPolygon(id: "four_piece_square_8x8_target", vertices: [.init(x: 0, y: 0), .init(x: 8, y: 0), .init(x: 8, y: 8), .init(x: 0, y: 8)]),
         [
            try IntegerPolygon(id: "T1", vertices: [.init(x: 0, y: 0), .init(x: 6, y: 0), .init(x: 4, y: 4), .init(x: 0, y: 2)]),
            try IntegerPolygon(id: "T2", vertices: [.init(x: 6, y: 0), .init(x: 8, y: 0), .init(x: 8, y: 6), .init(x: 4, y: 4)]),
            try IntegerPolygon(id: "T3", vertices: [.init(x: 8, y: 6), .init(x: 8, y: 8), .init(x: 2, y: 8), .init(x: 4, y: 4)]),
            try IntegerPolygon(id: "T4", vertices: [.init(x: 2, y: 8), .init(x: 0, y: 8), .init(x: 0, y: 2), .init(x: 4, y: 4)]),
         ]),
        ("greek_cross_square_10x10", "Greek Cross to Square (4 Pieces)", SpatialPuzzleFamily.greekCrossToSquare, SpatialDifficulty.intermediate,
         try IntegerPolygon(id: "greek_cross_square_10x10_target", vertices: [.init(x: 0, y: 0), .init(x: 10, y: 0), .init(x: 10, y: 10), .init(x: 0, y: 10)]),
         [
            try IntegerPolygon(id: "Q1", vertices: [.init(x: 0, y: 0), .init(x: 7, y: 0), .init(x: 5, y: 5), .init(x: 0, y: 3)]),
            try IntegerPolygon(id: "Q2", vertices: [.init(x: 7, y: 0), .init(x: 10, y: 0), .init(x: 10, y: 7), .init(x: 5, y: 5)]),
            try IntegerPolygon(id: "Q3", vertices: [.init(x: 10, y: 7), .init(x: 10, y: 10), .init(x: 3, y: 10), .init(x: 5, y: 5)]),
            try IntegerPolygon(id: "Q4", vertices: [.init(x: 3, y: 10), .init(x: 0, y: 10), .init(x: 0, y: 3), .init(x: 5, y: 5)]),
         ]),
        ("stomachion_12x12", "Archimedes’ Stomachion (14 Pieces)", SpatialPuzzleFamily.stomachion, SpatialDifficulty.expert,
         try IntegerPolygon(id: "stomachion_12x12_target", vertices: [.init(x: 0, y: 0), .init(x: 12, y: 0), .init(x: 12, y: 12), .init(x: 0, y: 12)]),
         [
            try IntegerPolygon(id: "S01", vertices: [.init(x: 0, y: 0), .init(x: 6, y: 0), .init(x: 0, y: 6)]),
            try IntegerPolygon(id: "S02", vertices: [.init(x: 6, y: 0), .init(x: 6, y: 6), .init(x: 3, y: 3)]),
            try IntegerPolygon(id: "S03", vertices: [.init(x: 0, y: 6), .init(x: 3, y: 3), .init(x: 6, y: 6)]),
            try IntegerPolygon(id: "S04", vertices: [.init(x: 0, y: 6), .init(x: 6, y: 6), .init(x: 0, y: 12)]),
            try IntegerPolygon(id: "S05", vertices: [.init(x: 0, y: 12), .init(x: 6, y: 6), .init(x: 3, y: 12)]),
            try IntegerPolygon(id: "S06", vertices: [.init(x: 3, y: 12), .init(x: 6, y: 6), .init(x: 6, y: 12)]),
            try IntegerPolygon(id: "S07", vertices: [.init(x: 6, y: 0), .init(x: 12, y: 0), .init(x: 12, y: 6)]),
            try IntegerPolygon(id: "S08", vertices: [.init(x: 6, y: 0), .init(x: 10, y: 4), .init(x: 6, y: 6)]),
            try IntegerPolygon(id: "S09", vertices: [.init(x: 10, y: 4), .init(x: 12, y: 6), .init(x: 6, y: 6)]),
            try IntegerPolygon(id: "S10", vertices: [.init(x: 6, y: 6), .init(x: 12, y: 6), .init(x: 9, y: 9)]),
            try IntegerPolygon(id: "S11", vertices: [.init(x: 6, y: 6), .init(x: 9, y: 9), .init(x: 6, y: 12)]),
            try IntegerPolygon(id: "S12", vertices: [.init(x: 6, y: 12), .init(x: 9, y: 9), .init(x: 12, y: 12)]),
            try IntegerPolygon(id: "S13", vertices: [.init(x: 12, y: 6), .init(x: 12, y: 9), .init(x: 9, y: 9)]),
            try IntegerPolygon(id: "S14", vertices: [.init(x: 12, y: 9), .init(x: 12, y: 12), .init(x: 9, y: 9)]),
         ]),
            ]
            return try raw.map { id, title, family, diff, target, pieces in
                let cert = try PolygonDissectionValidator.validate(target: target, pieces: pieces)
                return VerifiedDissectionDefinition(
                    id: id,
                    title: title,
                    family: family,
                    difficulty: diff,
                    target: target,
                    solvedPieces: pieces,
                    certificate: cert
                )
            }
        } catch {
            assertionFailure("Failed to build verified dissection catalog: \(error)")
            return []
        }
    }()

    public static let certifiedFamilies: Set<SpatialPuzzleFamily> = {
        var families = Set(packingDefinitions.map(\.family))
        if !macMahonDefinitions.isEmpty { families.insert(.macmahonSquares) }
        families.formUnion(dissectionDefinitions.map(\.family))
        return families
    }()
}
