import Foundation

public enum LatticeDimension: Int, Codable, CaseIterable, Hashable, Sendable {
    case twoD = 2
    case threeD = 3
}

public struct GridCoordinate: Codable, Hashable, Comparable, Sendable {
    public let x: Int
    public let y: Int
    public let z: Int

    public init(x: Int, y: Int, z: Int = 0) {
        self.x = x
        self.y = y
        self.z = z
    }

    public static func < (lhs: GridCoordinate, rhs: GridCoordinate) -> Bool {
        if lhs.x != rhs.x { return lhs.x < rhs.x }
        if lhs.y != rhs.y { return lhs.y < rhs.y }
        return lhs.z < rhs.z
    }

    public func adding(_ other: GridCoordinate) throws -> GridCoordinate {
        let (x, xOverflow) = x.addingReportingOverflow(other.x)
        let (y, yOverflow) = y.addingReportingOverflow(other.y)
        let (z, zOverflow) = z.addingReportingOverflow(other.z)
        guard !xOverflow, !yOverflow, !zOverflow else { throw GeometryError.coordinateOverflow }
        return GridCoordinate(x: x, y: y, z: z)
    }
}

public enum PieceOrientationPolicy: String, Codable, Hashable, Sendable {
    case free
    case oneSided
}

public enum GeometryError: Error, Equatable, Sendable {
    case emptyIdentifier
    case emptyPiece
    case emptyBoard
    case duplicateCell
    case invalidDimension
    case coordinateOutOfBounds
    case coordinateOverflow
    case invalidOrientation
    case dimensionMismatch
    case duplicatePieceIdentifier
    case invalidProblemVersion
    case volumeMismatch(pieceCells: Int, boardCells: Int)
    case placementLimitExceeded
    case invalidSearchBudget
    case invalidCertificate
    case invalidPolygon
    case unsupportedNonConvexPolygon
    case areaMismatch(pieceAreaTwice: Int64, boardAreaTwice: Int64)
    case polygonOutsideBoard
    case polygonsOverlap
}

public struct LatticeTransform: Codable, Hashable, Comparable, Sendable {
    public let dimension: LatticeDimension
    public let matrix: [Int]

    public init(dimension: LatticeDimension, matrix: [Int]) throws {
        guard matrix.count == dimension.rawValue * dimension.rawValue else {
            throw GeometryError.invalidOrientation
        }
        guard matrix.allSatisfy({ (-1...1).contains($0) }) else {
            throw GeometryError.invalidOrientation
        }

        let size = dimension.rawValue
        for index in 0..<size {
            let row = (0..<size).reduce(0) { $0 + abs(matrix[index * size + $1]) }
            let column = (0..<size).reduce(0) { $0 + abs(matrix[$1 * size + index]) }
            guard row == 1, column == 1 else { throw GeometryError.invalidOrientation }
        }
        let determinant = Self.determinant(matrix, size: size)
        guard determinant == 1 || determinant == -1 else { throw GeometryError.invalidOrientation }

        self.dimension = dimension
        self.matrix = matrix
    }

    private enum CodingKeys: String, CodingKey {
        case dimension
        case matrix
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let dimension = try container.decode(LatticeDimension.self, forKey: .dimension)
        let matrix = try container.decode([Int].self, forKey: .matrix)
        do {
            try self.init(dimension: dimension, matrix: matrix)
        } catch {
            throw DecodingError.dataCorruptedError(
                forKey: .matrix,
                in: container,
                debugDescription: "The orientation matrix is invalid.",
            )
        }
    }

    public var determinant: Int {
        Self.determinant(matrix, size: dimension.rawValue)
    }

    public var stableKey: String {
        "\(dimension.rawValue):" + matrix.map(String.init).joined(separator: ",")
    }

    public func applying(to coordinate: GridCoordinate) throws -> GridCoordinate {
        guard dimension == .threeD || coordinate.z == 0 else { throw GeometryError.dimensionMismatch }
        let values = [coordinate.x, coordinate.y, coordinate.z]
        var transformed = [Int](repeating: 0, count: dimension.rawValue)
        for row in 0..<dimension.rawValue {
            var total = 0
            for column in 0..<dimension.rawValue {
                let (product, productOverflow) = matrix[row * dimension.rawValue + column]
                    .multipliedReportingOverflow(by: values[column])
                let (next, sumOverflow) = total.addingReportingOverflow(product)
                guard !productOverflow, !sumOverflow else { throw GeometryError.coordinateOverflow }
                total = next
            }
            transformed[row] = total
        }
        return GridCoordinate(
            x: transformed[0],
            y: transformed[1],
            z: dimension == .threeD ? transformed[2] : 0,
        )
    }

    public static func < (lhs: LatticeTransform, rhs: LatticeTransform) -> Bool {
        lhs.stableKey < rhs.stableKey
    }

    public static func twoDimensional(allowReflections: Bool) throws -> [LatticeTransform] {
        var transforms: Set<LatticeTransform> = []
        for permutation in [[0, 1], [1, 0]] {
            for firstSign in [-1, 1] {
                for secondSign in [-1, 1] {
                    let signs = [firstSign, secondSign]
                    var matrix = [Int](repeating: 0, count: 4)
                    matrix[permutation[0]] = signs[0]
                    matrix[2 + permutation[1]] = signs[1]
                    let transform = try LatticeTransform(dimension: .twoD, matrix: matrix)
                    if allowReflections || transform.determinant == 1 {
                        transforms.insert(transform)
                    }
                }
            }
        }
        return transforms.sorted()
    }

    public static func properCubeRotations() throws -> [LatticeTransform] {
        let permutations = [
            [0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0],
        ]
        var transforms: Set<LatticeTransform> = []
        for permutation in permutations {
            let permutationSign = Self.permutationSign(permutation)
            for sx in [-1, 1] {
                for sy in [-1, 1] {
                    for sz in [-1, 1] {
                        guard permutationSign * sx * sy * sz == 1 else { continue }
                        var matrix = [Int](repeating: 0, count: 9)
                        matrix[permutation[0]] = sx
                        matrix[3 + permutation[1]] = sy
                        matrix[6 + permutation[2]] = sz
                        transforms.insert(try LatticeTransform(dimension: .threeD, matrix: matrix))
                    }
                }
            }
        }
        return transforms.sorted()
    }

    private static func permutationSign(_ values: [Int]) -> Int {
        var inversions = 0
        for left in values.indices {
            for right in values.indices where right > left && values[left] > values[right] {
                inversions += 1
            }
        }
        return inversions.isMultiple(of: 2) ? 1 : -1
    }

    private static func determinant(_ matrix: [Int], size: Int) -> Int {
        if size == 2 {
            return matrix[0] * matrix[3] - matrix[1] * matrix[2]
        }
        return matrix[0] * (matrix[4] * matrix[8] - matrix[5] * matrix[7])
            - matrix[1] * (matrix[3] * matrix[8] - matrix[5] * matrix[6])
            + matrix[2] * (matrix[3] * matrix[7] - matrix[4] * matrix[6])
    }
}

public struct LatticePiece: Codable, Hashable, Sendable, Identifiable {
    public let id: String
    public let dimension: LatticeDimension
    public let cells: [GridCoordinate]
    public let orientationPolicy: PieceOrientationPolicy

    public init(
        id: String,
        dimension: LatticeDimension,
        cells: [GridCoordinate],
        orientationPolicy: PieceOrientationPolicy = .free,
    ) throws {
        guard !id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw GeometryError.emptyIdentifier
        }
        guard !cells.isEmpty else { throw GeometryError.emptyPiece }
        guard Set(cells).count == cells.count else { throw GeometryError.duplicateCell }
        guard cells.allSatisfy({ Self.isValid($0, dimension: dimension) }) else {
            throw GeometryError.coordinateOutOfBounds
        }

        let minimumX = cells.map(\.x).min() ?? 0
        let minimumY = cells.map(\.y).min() ?? 0
        let minimumZ = cells.map(\.z).min() ?? 0
        let normalized = try cells.map { cell -> GridCoordinate in
            let (x, xOverflow) = cell.x.subtractingReportingOverflow(minimumX)
            let (y, yOverflow) = cell.y.subtractingReportingOverflow(minimumY)
            let (z, zOverflow) = cell.z.subtractingReportingOverflow(minimumZ)
            guard !xOverflow, !yOverflow, !zOverflow else { throw GeometryError.coordinateOverflow }
            return GridCoordinate(x: x, y: y, z: z)
        }
        guard normalized.allSatisfy({ Self.isValid($0, dimension: dimension) }) else {
            throw GeometryError.coordinateOutOfBounds
        }

        self.id = id
        self.dimension = dimension
        self.cells = normalized.sorted()
        self.orientationPolicy = orientationPolicy
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case dimension
        case cells
        case orientationPolicy
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        do {
            try self.init(
                id: container.decode(String.self, forKey: .id),
                dimension: container.decode(LatticeDimension.self, forKey: .dimension),
                cells: container.decode([GridCoordinate].self, forKey: .cells),
                orientationPolicy: container.decode(PieceOrientationPolicy.self, forKey: .orientationPolicy),
            )
        } catch {
            throw DecodingError.dataCorruptedError(
                forKey: .cells,
                in: container,
                debugDescription: "Piece geometry is invalid.",
            )
        }
    }

    public var legalOrientations: [LatticeTransform] {
        get throws {
            switch dimension {
            case .twoD:
                try LatticeTransform.twoDimensional(allowReflections: orientationPolicy == .free)
            case .threeD:
                try LatticeTransform.properCubeRotations()
            }
        }
    }

    public func orientedCells(using transform: LatticeTransform) throws -> [GridCoordinate] {
        guard transform.dimension == dimension else { throw GeometryError.dimensionMismatch }
        if dimension == .threeD && transform.determinant != 1 { throw GeometryError.invalidOrientation }
        if dimension == .twoD && orientationPolicy == .oneSided && transform.determinant != 1 {
            throw GeometryError.invalidOrientation
        }
        let transformed = try cells.map { try transform.applying(to: $0) }
        let minimumX = transformed.map(\.x).min() ?? 0
        let minimumY = transformed.map(\.y).min() ?? 0
        let minimumZ = transformed.map(\.z).min() ?? 0
        return try transformed.map { cell in
            let (x, xOverflow) = cell.x.subtractingReportingOverflow(minimumX)
            let (y, yOverflow) = cell.y.subtractingReportingOverflow(minimumY)
            let (z, zOverflow) = cell.z.subtractingReportingOverflow(minimumZ)
            guard !xOverflow, !yOverflow, !zOverflow else { throw GeometryError.coordinateOverflow }
            return GridCoordinate(x: x, y: y, z: z)
        }.sorted()
    }

    static func isValid(_ coordinate: GridCoordinate, dimension: LatticeDimension) -> Bool {
        guard (-maximumCoordinate...maximumCoordinate).contains(coordinate.x),
              (-maximumCoordinate...maximumCoordinate).contains(coordinate.y),
              (-maximumCoordinate...maximumCoordinate).contains(coordinate.z) else {
            return false
        }
        return dimension == .threeD || coordinate.z == 0
    }

    private static let maximumCoordinate = 1_000_000
}

public struct BoardMask: Codable, Hashable, Sendable, Identifiable {
    public let id: String
    public let dimension: LatticeDimension
    public let usableCells: [GridCoordinate]

    public init(id: String, dimension: LatticeDimension, usableCells: [GridCoordinate]) throws {
        guard !id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw GeometryError.emptyIdentifier
        }
        guard !usableCells.isEmpty else { throw GeometryError.emptyBoard }
        guard Set(usableCells).count == usableCells.count else { throw GeometryError.duplicateCell }
        guard usableCells.allSatisfy({ LatticePiece.isValid($0, dimension: dimension) }) else {
            throw GeometryError.coordinateOutOfBounds
        }
        guard usableCells.count <= 512 else { throw GeometryError.placementLimitExceeded }
        self.id = id
        self.dimension = dimension
        self.usableCells = usableCells.sorted()
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case dimension
        case usableCells
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        do {
            try self.init(
                id: container.decode(String.self, forKey: .id),
                dimension: container.decode(LatticeDimension.self, forKey: .dimension),
                usableCells: container.decode([GridCoordinate].self, forKey: .usableCells),
            )
        } catch {
            throw DecodingError.dataCorruptedError(
                forKey: .usableCells,
                in: container,
                debugDescription: "Board mask geometry is invalid.",
            )
        }
    }
}

public struct PackingProblem: Codable, Hashable, Sendable, Identifiable {
    public let id: String
    public let version: Int
    public let board: BoardMask
    public let pieces: [LatticePiece]

    public init(id: String, version: Int = 1, board: BoardMask, pieces: [LatticePiece]) throws {
        guard !id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw GeometryError.emptyIdentifier
        }
        guard version > 0 else { throw GeometryError.invalidProblemVersion }
        guard !pieces.isEmpty else { throw GeometryError.emptyPiece }
        guard Set(pieces.map(\.id)).count == pieces.count else {
            throw GeometryError.duplicatePieceIdentifier
        }
        guard pieces.allSatisfy({ $0.dimension == board.dimension }) else {
            throw GeometryError.dimensionMismatch
        }
        let (total, overflow) = pieces.reduce(into: (0, false)) { result, piece in
            let (next, didOverflow) = result.0.addingReportingOverflow(piece.cells.count)
            result = (next, result.1 || didOverflow)
        }
        guard !overflow else { throw GeometryError.coordinateOverflow }
        guard total == board.usableCells.count else {
            throw GeometryError.volumeMismatch(pieceCells: total, boardCells: board.usableCells.count)
        }
        guard pieces.count <= 64 else { throw GeometryError.placementLimitExceeded }

        self.id = id
        self.version = version
        self.board = board
        self.pieces = pieces.sorted { $0.id < $1.id }
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case version
        case board
        case pieces
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        do {
            try self.init(
                id: container.decode(String.self, forKey: .id),
                version: container.decode(Int.self, forKey: .version),
                board: container.decode(BoardMask.self, forKey: .board),
                pieces: container.decode([LatticePiece].self, forKey: .pieces),
            )
        } catch {
            throw DecodingError.dataCorruptedError(
                forKey: .pieces,
                in: container,
                debugDescription: "Packing problem geometry is invalid.",
            )
        }
    }

    public var canonicalDescription: String {
        let boardCells = board.usableCells.map(\.description).joined(separator: ";")
        let pieceDescriptions = pieces.map { piece in
            let cells = piece.cells.map(\.description).joined(separator: ";")
            return "\(piece.id)|\(piece.dimension.rawValue)|\(piece.orientationPolicy.rawValue)|\(cells)"
        }.joined(separator: "||")
        return "\(id)|\(version)|\(board.dimension.rawValue)|\(boardCells)||\(pieceDescriptions)"
    }

    public var stableDigest: String { StableDigest.hex(canonicalDescription) }

    public func validatesPartialPlacements(_ placements: [Placement]) -> Bool {
        PackingValidator.isValidPartial(placements: placements, for: self)
    }
}

extension GridCoordinate: CustomStringConvertible {
    public var description: String { "\(x),\(y),\(z)" }
}

enum StableDigest {
    static func hex(_ value: String) -> String {
        var hash: UInt64 = 14_695_981_039_346_656_037
        for byte in value.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 1_099_511_628_211
        }
        return String(format: "%016llx", hash)
    }
}
