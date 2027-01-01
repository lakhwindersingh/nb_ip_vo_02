import Foundation

public struct IntegerPoint2D: Codable, Hashable, Comparable, Sendable {
    public let x: Int
    public let y: Int

    public init(x: Int, y: Int) {
        self.x = x
        self.y = y
    }

    public static func < (lhs: IntegerPoint2D, rhs: IntegerPoint2D) -> Bool {
        lhs.x == rhs.x ? lhs.y < rhs.y : lhs.x < rhs.x
    }
}

public struct IntegerPolygon: Codable, Hashable, Sendable, Identifiable {
    public let id: String
    public let vertices: [IntegerPoint2D]
    public let signedAreaTwice: Int64

    public init(id: String, vertices: [IntegerPoint2D]) throws {
        guard !id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              vertices.count >= 3,
              vertices.count <= 128,
              vertices.allSatisfy(Self.isWithinBounds) else {
            throw GeometryError.invalidPolygon
        }
        guard Set(vertices).count == vertices.count else { throw GeometryError.invalidPolygon }

        let area = try Self.signedTwiceArea(vertices)
        guard area != 0 else { throw GeometryError.invalidPolygon }
        try Self.validateConvexAndSimple(vertices)
        self.id = id
        self.vertices = vertices
        self.signedAreaTwice = area
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case vertices
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        do {
            try self.init(
                id: container.decode(String.self, forKey: .id),
                vertices: container.decode([IntegerPoint2D].self, forKey: .vertices),
            )
        } catch {
            throw DecodingError.dataCorruptedError(
                forKey: .vertices,
                in: container,
                debugDescription: "Polygon vertices must define a bounded simple convex polygon.",
            )
        }
    }

    public var areaTwice: Int64 { signedAreaTwice < 0 ? -signedAreaTwice : signedAreaTwice }

    fileprivate static func signedTwiceArea(_ vertices: [IntegerPoint2D]) throws -> Int64 {
        var total: Int64 = 0
        for index in vertices.indices {
            let current = vertices[index]
            let next = vertices[(index + 1) % vertices.count]
            let (left, leftOverflow) = Int64(current.x).multipliedReportingOverflow(by: Int64(next.y))
            let (right, rightOverflow) = Int64(current.y).multipliedReportingOverflow(by: Int64(next.x))
            let (edge, edgeOverflow) = left.subtractingReportingOverflow(right)
            let (nextTotal, sumOverflow) = total.addingReportingOverflow(edge)
            guard !leftOverflow, !rightOverflow, !edgeOverflow, !sumOverflow else {
                throw GeometryError.coordinateOverflow
            }
            total = nextTotal
        }
        return total
    }

    fileprivate static func cross(
        _ first: IntegerPoint2D,
        _ second: IntegerPoint2D,
        _ third: IntegerPoint2D,
    ) -> Int64 {
        let abX = Int64(second.x - first.x)
        let abY = Int64(second.y - first.y)
        let acX = Int64(third.x - first.x)
        let acY = Int64(third.y - first.y)
        return abX * acY - abY * acX
    }

    fileprivate static func isWithinBounds(_ point: IntegerPoint2D) -> Bool {
        (-maximumCoordinate...maximumCoordinate).contains(point.x)
            && (-maximumCoordinate...maximumCoordinate).contains(point.y)
    }

    private static func validateConvexAndSimple(_ vertices: [IntegerPoint2D]) throws {
        var turnSign = 0
        for index in vertices.indices {
            let value = cross(vertices[index], vertices[(index + 1) % vertices.count], vertices[(index + 2) % vertices.count])
            guard value != 0 else { continue }
            let sign = value > 0 ? 1 : -1
            if turnSign != 0 && turnSign != sign { throw GeometryError.unsupportedNonConvexPolygon }
            turnSign = sign
        }
        guard turnSign != 0 else { throw GeometryError.invalidPolygon }

        for first in vertices.indices {
            let firstNext = (first + 1) % vertices.count
            for second in vertices.indices where second > first {
                let secondNext = (second + 1) % vertices.count
                if first == second || firstNext == second || secondNext == first { continue }
                if segmentsIntersect(vertices[first], vertices[firstNext], vertices[second], vertices[secondNext]) {
                    throw GeometryError.invalidPolygon
                }
            }
        }
    }

    private static func segmentsIntersect(
        _ firstStart: IntegerPoint2D,
        _ firstEnd: IntegerPoint2D,
        _ secondStart: IntegerPoint2D,
        _ secondEnd: IntegerPoint2D,
    ) -> Bool {
        let firstSide = cross(firstStart, firstEnd, secondStart)
        let secondSide = cross(firstStart, firstEnd, secondEnd)
        let thirdSide = cross(secondStart, secondEnd, firstStart)
        let fourthSide = cross(secondStart, secondEnd, firstEnd)
        if oppositeSigns(firstSide, secondSide) || oppositeSigns(thirdSide, fourthSide) { return true }
        return (firstSide == 0 && liesOnSegment(secondStart, firstStart, firstEnd))
            || (secondSide == 0 && liesOnSegment(secondEnd, firstStart, firstEnd))
            || (thirdSide == 0 && liesOnSegment(firstStart, secondStart, secondEnd))
            || (fourthSide == 0 && liesOnSegment(firstEnd, secondStart, secondEnd))
    }

    private static func oppositeSigns(_ first: Int64, _ second: Int64) -> Bool {
        (first < 0 && second > 0) || (first > 0 && second < 0)
    }

    private static func liesOnSegment(
        _ point: IntegerPoint2D,
        _ start: IntegerPoint2D,
        _ end: IntegerPoint2D,
    ) -> Bool {
        (min(start.x, end.x)...max(start.x, end.x)).contains(point.x)
            && (min(start.y, end.y)...max(start.y, end.y)).contains(point.y)
    }

    private static let maximumCoordinate = 1_000_000
}

public struct PolygonDissectionCertificate: Hashable, Sendable {
    public let targetID: String
    public let pieceIDs: [String]
    public let targetAreaTwice: Int64
    public let certificateDigest: String
}

public enum PolygonDissectionValidator {
    public static func validate(
        target: IntegerPolygon,
        pieces: [IntegerPolygon],
    ) throws -> PolygonDissectionCertificate {
        guard !pieces.isEmpty, Set(pieces.map(\.id)).count == pieces.count else {
            throw GeometryError.invalidPolygon
        }
        var pieceArea: Int64 = 0
        for piece in pieces {
            let (sum, overflow) = pieceArea.addingReportingOverflow(piece.areaTwice)
            guard !overflow else { throw GeometryError.coordinateOverflow }
            pieceArea = sum
            guard piece.vertices.allSatisfy({ Self.contains($0, in: target) }) else {
                throw GeometryError.polygonOutsideBoard
            }
        }
        guard pieceArea == target.areaTwice else {
            throw GeometryError.areaMismatch(pieceAreaTwice: pieceArea, boardAreaTwice: target.areaTwice)
        }

        let sortedPieces = pieces.sorted { $0.id < $1.id }
        for left in sortedPieces.indices {
            for right in sortedPieces.indices where right > left {
                if Self.interiorsOverlap(sortedPieces[left], sortedPieces[right]) {
                    throw GeometryError.polygonsOverlap
                }
            }
        }
        let canonical = target.id + "|" + target.vertices.map(Self.pointKey).joined(separator: ";")
            + "||" + sortedPieces.map { "\($0.id):" + $0.vertices.map(Self.pointKey).joined(separator: ";") }.joined(separator: "||")
        return PolygonDissectionCertificate(
            targetID: target.id,
            pieceIDs: sortedPieces.map(\.id),
            targetAreaTwice: target.areaTwice,
            certificateDigest: StableDigest.hex(canonical),
        )
    }

    private static func contains(_ point: IntegerPoint2D, in polygon: IntegerPolygon) -> Bool {
        let orientation = polygon.signedAreaTwice > 0 ? 1 : -1
        return polygon.vertices.indices.allSatisfy { index in
            let cross = IntegerPolygon.cross(
                polygon.vertices[index],
                polygon.vertices[(index + 1) % polygon.vertices.count],
                point,
            )
            return orientation > 0 ? cross >= 0 : cross <= 0
        }
    }

    private static func interiorsOverlap(_ first: IntegerPolygon, _ second: IntegerPolygon) -> Bool {
        !hasSeparatingAxis(first, second) && !hasSeparatingAxis(second, first)
    }

    private static func hasSeparatingAxis(_ source: IntegerPolygon, _ other: IntegerPolygon) -> Bool {
        for index in source.vertices.indices {
            let start = source.vertices[index]
            let end = source.vertices[(index + 1) % source.vertices.count]
            let axisX = end.y - start.y
            let axisY = start.x - end.x
            let sourceProjection = source.vertices.map { Int64($0.x * axisX + $0.y * axisY) }
            let otherProjection = other.vertices.map { Int64($0.x * axisX + $0.y * axisY) }
            guard let sourceMin = sourceProjection.min(), let sourceMax = sourceProjection.max(),
                  let otherMin = otherProjection.min(), let otherMax = otherProjection.max() else {
                return true
            }
            if sourceMax <= otherMin || otherMax <= sourceMin { return true }
        }
        return false
    }

    private static func pointKey(_ point: IntegerPoint2D) -> String {
        "\(point.x),\(point.y)"
    }
}
