import Foundation

public enum MacMahonEdgeColor: String, Codable, CaseIterable, Hashable, Sendable {
    case red
    case blue
    case yellow
    case green
}

public enum MacMahonValidationError: Error, Equatable, Sendable {
    case invalidDimensions
    case tileCountMismatch(expected: Int, actual: Int)
    case invalidTileIdentifier
    case duplicateTileIdentifier
    case horizontalEdgeMismatch(row: Int, column: Int)
    case verticalEdgeMismatch(row: Int, column: Int)
    case borderMismatch(row: Int, column: Int)
}

public struct MacMahonTile: Codable, Hashable, Sendable, Identifiable {
    public let id: String
    public let top: MacMahonEdgeColor
    public let right: MacMahonEdgeColor
    public let bottom: MacMahonEdgeColor
    public let left: MacMahonEdgeColor

    public init(
        id: String,
        top: MacMahonEdgeColor,
        right: MacMahonEdgeColor,
        bottom: MacMahonEdgeColor,
        left: MacMahonEdgeColor,
    ) throws {
        guard !id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw GeometryError.emptyIdentifier
        }
        self.id = id
        self.top = top
        self.right = right
        self.bottom = bottom
        self.left = left
    }
}

public struct MacMahonCertificate: Hashable, Sendable {
    public let rows: Int
    public let columns: Int
    public let tileIDs: [String]
    public let borderColor: MacMahonEdgeColor?
    public let digest: String
}

public enum MacMahonValidator {
    public static func validate(
        rows: Int,
        columns: Int,
        tiles: [MacMahonTile],
        uniformBorderColor: MacMahonEdgeColor? = nil,
    ) throws -> MacMahonCertificate {
        guard rows > 0, columns > 0 else { throw MacMahonValidationError.invalidDimensions }
        let (expected, overflow) = rows.multipliedReportingOverflow(by: columns)
        guard !overflow, expected <= 512 else { throw MacMahonValidationError.invalidDimensions }
        guard tiles.count == expected else {
            throw MacMahonValidationError.tileCountMismatch(expected: expected, actual: tiles.count)
        }
        guard Set(tiles.map(\.id)).count == tiles.count else {
            throw MacMahonValidationError.duplicateTileIdentifier
        }
        guard tiles.allSatisfy({ !$0.id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) else {
            throw MacMahonValidationError.invalidTileIdentifier
        }

        for row in 0..<rows {
            for column in 0..<columns {
                let tile = tiles[row * columns + column]
                if column + 1 < columns, tile.right != tiles[row * columns + column + 1].left {
                    throw MacMahonValidationError.horizontalEdgeMismatch(row: row, column: column)
                }
                if row + 1 < rows, tile.bottom != tiles[(row + 1) * columns + column].top {
                    throw MacMahonValidationError.verticalEdgeMismatch(row: row, column: column)
                }
                if let uniformBorderColor {
                    let isOuterEdge = (row == 0 && tile.top != uniformBorderColor)
                        || (column == 0 && tile.left != uniformBorderColor)
                        || (row == rows - 1 && tile.bottom != uniformBorderColor)
                        || (column == columns - 1 && tile.right != uniformBorderColor)
                    if isOuterEdge { throw MacMahonValidationError.borderMismatch(row: row, column: column) }
                }
            }
        }

        let canonical = "\(rows)x\(columns)|\(uniformBorderColor?.rawValue ?? "none")|"
            + tiles.map { "\($0.id):\($0.top.rawValue),\($0.right.rawValue),\($0.bottom.rawValue),\($0.left.rawValue)" }
                .joined(separator: "||")
        return MacMahonCertificate(
            rows: rows,
            columns: columns,
            tileIDs: tiles.map(\.id),
            borderColor: uniformBorderColor,
            digest: StableDigest.hex(canonical),
        )
    }
}
