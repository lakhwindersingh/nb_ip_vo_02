import Testing
@testable import SpatialPackingKit

@Suite("Polygon Dissection and MacMahon Validation")
struct DissectionAndMacMahonTests {
    @Test("Adjacent convex integer polygons exactly dissect a square")
    func validPolygonDissection() throws {
        let target = try polygon("square", [(0, 0), (4, 0), (4, 4), (0, 4)])
        let left = try polygon("left", [(0, 0), (2, 0), (2, 4), (0, 4)])
        let right = try polygon("right", [(2, 0), (4, 0), (4, 4), (2, 4)])

        let certificate = try PolygonDissectionValidator.validate(target: target, pieces: [left, right])

        #expect(certificate.targetID == "square")
        #expect(certificate.pieceIDs == ["left", "right"])
        #expect(certificate.targetAreaTwice == 32)
        #expect(certificate.certificateDigest.count == 16)
    }

    @Test("Equal area does not excuse overlapping dissection pieces")
    func overlappingPolygonsRejected() throws {
        let target = try polygon("square", [(0, 0), (4, 0), (4, 4), (0, 4)])
        let first = try polygon("first", [(0, 0), (2, 0), (2, 4), (0, 4)])
        let second = try polygon("second", [(1, 0), (3, 0), (3, 4), (1, 4)])

        #expect(throws: GeometryError.polygonsOverlap) {
            try PolygonDissectionValidator.validate(target: target, pieces: [first, second])
        }
    }

    @Test("Polygon validator rejects non-convex and out-of-board pieces")
    func invalidPolygonGeometryRejected() throws {
        #expect(throws: GeometryError.unsupportedNonConvexPolygon) {
            try polygon("concave", [(0, 0), (2, 0), (1, 1), (2, 2), (0, 2)])
        }
        let target = try polygon("unit-square", [(0, 0), (1, 0), (1, 1), (0, 1)])
        let outside = try polygon("outside", [(1, 0), (2, 0), (2, 1), (1, 1)])
        #expect(throws: GeometryError.polygonOutsideBoard) {
            try PolygonDissectionValidator.validate(target: target, pieces: [outside])
        }
    }

    @Test("Polygon dissection rejects area mismatch before issuing a certificate")
    func polygonAreaMismatchRejected() throws {
        let target = try polygon("target", [(0, 0), (2, 0), (2, 2), (0, 2)])
        let onlyHalf = try polygon("half", [(0, 0), (1, 0), (1, 2), (0, 2)])

        #expect(throws: GeometryError.areaMismatch(pieceAreaTwice: 4, boardAreaTwice: 8)) {
            try PolygonDissectionValidator.validate(target: target, pieces: [onlyHalf])
        }
    }

    @Test("MacMahon validator checks shape, adjacency, and border constraints")
    func macMahonConstraints() throws {
        let matchingPair = [
            try tile("left", top: .red, right: .blue, bottom: .green, left: .yellow),
            try tile("right", top: .green, right: .yellow, bottom: .red, left: .blue),
        ]
        let certificate = try MacMahonValidator.validate(rows: 1, columns: 2, tiles: matchingPair)
        #expect(certificate.tileIDs == ["left", "right"])

        let mismatch = [
            try tile("left", top: .red, right: .red, bottom: .green, left: .yellow),
            try tile("right", top: .green, right: .yellow, bottom: .red, left: .blue),
        ]
        #expect(throws: MacMahonValidationError.horizontalEdgeMismatch(row: 0, column: 0)) {
            try MacMahonValidator.validate(rows: 1, columns: 2, tiles: mismatch)
        }
        #expect(throws: MacMahonValidationError.tileCountMismatch(expected: 4, actual: 2)) {
            try MacMahonValidator.validate(rows: 2, columns: 2, tiles: matchingPair)
        }
    }

    @Test("MacMahon border requirement is validated independently")
    func macMahonBorderRequirement() throws {
        let singleTile = try tile("single", top: .red, right: .red, bottom: .red, left: .red)
        let certificate = try MacMahonValidator.validate(
            rows: 1,
            columns: 1,
            tiles: [singleTile],
            uniformBorderColor: .red,
        )
        #expect(certificate.borderColor == .red)

        let mismatched = try tile("single", top: .red, right: .blue, bottom: .red, left: .red)
        #expect(throws: MacMahonValidationError.borderMismatch(row: 0, column: 0)) {
            try MacMahonValidator.validate(rows: 1, columns: 1, tiles: [mismatched], uniformBorderColor: .red)
        }
    }

    private func polygon(_ id: String, _ points: [(Int, Int)]) throws -> IntegerPolygon {
        try IntegerPolygon(id: id, vertices: points.map { IntegerPoint2D(x: $0.0, y: $0.1) })
    }

    private func tile(
        _ id: String,
        top: MacMahonEdgeColor,
        right: MacMahonEdgeColor,
        bottom: MacMahonEdgeColor,
        left: MacMahonEdgeColor,
    ) throws -> MacMahonTile {
        try MacMahonTile(id: id, top: top, right: right, bottom: bottom, left: left)
    }
}
