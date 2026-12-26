import Foundation

public struct HexCoord: Hashable, Sendable {
    public let q: Int
    public let r: Int
    public init(_ q: Int, _ r: Int) { self.q = q; self.r = r }
}

public struct GridPoint: Hashable, Sendable {
    public let x: Int
    public let y: Int
    public init(_ x: Int, _ y: Int) { self.x = x; self.y = y }
}

public enum RoomBoardLayouts {
    // MARK: - 1. Chinese Checkers (121-cell 6-pointed star)
    public static let chineseCheckersCoords: [HexCoord] = {
        var coords: [HexCoord] = []
        for r in -8...8 {
            for q in -8...8 {
                let s = -q - r
                let inTop = (r >= -8 && r <= -5) && (q >= 1 && q <= 4) && (s >= 1 && s <= 4)
                let inBot = (r >= 5 && r <= 8) && (q >= -4 && q <= -1) && (s >= -4 && s <= -1)
                // Standard 121-cell Sternhalma star: union of two inverted equilateral triangles of side 13 (radius 4 center)
                let maxAbs = max(abs(q), abs(r), abs(s))
                let inHex = maxAbs <= 4
                let inPoint0 = (r < -4 && q >= 1 && s >= 1 && r >= -8)
                let inPoint3 = (r > 4 && q <= -1 && s <= -1 && r <= 8)
                let inPoint1 = (q > 4 && r <= -1 && s <= -1 && q <= 8)
                let inPoint4 = (q < -4 && r >= 1 && s >= 1 && q >= -8)
                let inPoint2 = (s < -4 && q >= 1 && r >= 1 && s >= -8)
                let inPoint5 = (s > 4 && q <= -1 && r <= -1 && s <= 8)
                _ = inTop; _ = inBot
                if inHex || inPoint0 || inPoint1 || inPoint2 || inPoint3 || inPoint4 || inPoint5 {
                    coords.append(HexCoord(q, r))
                }
            }
        }
        return coords
    }()

    public static let chineseCheckersIndex: [HexCoord: Int] = {
        var dict: [HexCoord: Int] = [:]
        for (i, c) in chineseCheckersCoords.enumerated() { dict[c] = i }
        return dict
    }()

    public static func chineseCheckersTriangle(point: Int) -> [Int] {
        chineseCheckersCoords.enumerated().compactMap { idx, c in
            let s = -c.q - c.r
            switch point {
            case 0: return (c.r < -4 && c.q >= 1 && s >= 1) ? idx : nil      // Top
            case 1: return (c.q > 4 && c.r <= -1 && s <= -1) ? idx : nil     // Top-Right
            case 2: return (s < -4 && c.q >= 1 && c.r >= 1) ? idx : nil      // Bottom-Right
            case 3: return (c.r > 4 && c.q <= -1 && s <= -1) ? idx : nil     // Bottom
            case 4: return (c.q < -4 && c.r >= 1 && s >= 1) ? idx : nil      // Bottom-Left
            case 5: return (s > 4 && c.q <= -1 && c.r <= -1) ? idx : nil     // Top-Left
            default: return nil
            }
        }
    }

    public static func chineseCheckersSeatPoints(seatCount: Int) -> [(start: Int, target: Int)] {
        switch seatCount {
        case 2: return [(3, 0), (0, 3)]
        case 3: return [(3, 0), (5, 2), (1, 4)]
        case 4: return [(4, 1), (5, 2), (1, 4), (2, 5)]
        default: return [(3, 0), (4, 1), (5, 2), (0, 3), (1, 4), (2, 5)]
        }
    }

    // MARK: - 2. Snakes & Ladders (1...100)
    public static let snakesAndLaddersLadders: [Int: Int] = [
        4: 25, 13: 46, 33: 49, 42: 63, 50: 69, 62: 81, 74: 92
    ]
    public static let snakesAndLaddersSnakes: [Int: Int] = [
        27: 5, 40: 3, 43: 18, 54: 31, 66: 45, 76: 58, 89: 53, 99: 41
    ]

    // MARK: - 3. Ludo (52-track + 6-step home lane)
    public static let ludoSafeTrackSquares: Set<Int> = [0, 8, 13, 21, 26, 34, 39, 47]
    public static let ludoStartSquares: [Int] = [0, 13, 26, 39]

    // MARK: - 4. Nine Men's Morris (24 nodes on 7x7 grid)
    public static let morrisPoints: [GridPoint] = [
        // Outer ring (0..7)
        GridPoint(0, 0), GridPoint(3, 0), GridPoint(6, 0),
        GridPoint(6, 3), GridPoint(6, 6), GridPoint(3, 6),
        GridPoint(0, 6), GridPoint(0, 3),
        // Middle ring (8..15)
        GridPoint(1, 1), GridPoint(3, 1), GridPoint(5, 1),
        GridPoint(5, 3), GridPoint(5, 5), GridPoint(3, 5),
        GridPoint(1, 5), GridPoint(1, 3),
        // Inner ring (16..23)
        GridPoint(2, 2), GridPoint(3, 2), GridPoint(4, 2),
        GridPoint(4, 3), GridPoint(4, 4), GridPoint(3, 4),
        GridPoint(2, 4), GridPoint(2, 3)
    ]

    public static let morrisAdjacency: [[Int]] = [
        [1, 7],       [0, 2, 9],    [1, 3],       [2, 4, 11],
        [3, 5],       [4, 6, 13],   [5, 7],       [0, 6, 15],
        [9, 15],      [1, 8, 10, 17], [9, 11],    [3, 10, 12, 19],
        [11, 13],     [5, 12, 14, 21], [13, 15],  [7, 8, 14, 23],
        [17, 23],     [9, 16, 18],  [17, 19],     [11, 18, 20],
        [19, 21],     [13, 20, 22], [21, 23],     [15, 16, 22]
    ]

    public static let morrisMills: [[Int]] = [
        [0, 1, 2], [2, 3, 4], [4, 5, 6], [6, 7, 0],
        [8, 9, 10], [10, 11, 12], [12, 13, 14], [14, 15, 8],
        [16, 17, 18], [18, 19, 20], [20, 21, 22], [22, 23, 16],
        [1, 9, 17], [3, 11, 19], [5, 13, 21], [7, 15, 23]
    ]

    // MARK: - 5. Halma (10x10 grid, 10-piece triangular corner camps)
    public static func halmaCamp(corner: Int) -> [Int] {
        var cells: [Int] = []
        for r in 0..<4 {
            for c in 0..<(4 - r) {
                switch corner {
                case 0: cells.append((9 - r) * 10 + c)         // Bottom-Left
                case 1: cells.append(r * 10 + (9 - c))         // Top-Right
                case 2: cells.append(r * 10 + c)               // Top-Left
                default: cells.append((9 - r) * 10 + (9 - c))  // Bottom-Right
                }
            }
        }
        return cells
    }

    // MARK: - 6. Fox & Geese (33-cell cross board)
    public static let foxCrossPoints: [GridPoint] = {
        var pts: [GridPoint] = []
        for y in 0..<7 {
            for x in 0..<7 {
                let inCorner = (x < 2 || x > 4) && (y < 2 || y > 4)
                if !inCorner { pts.append(GridPoint(x, y)) }
            }
        }
        return pts
    }()

    public static let foxCrossIndex: [GridPoint: Int] = {
        var dict: [GridPoint: Int] = [:]
        for (i, p) in foxCrossPoints.enumerated() { dict[p] = i }
        return dict
    }()

    public static func foxCrossNeighbors(of idx: Int) -> [Int] {
        guard idx >= 0 && idx < foxCrossPoints.count else { return [] }
        let p = foxCrossPoints[idx]
        let allowDiag = ((p.x + p.y) % 2 == 0)
        var res: [Int] = []
        for dx in -1...1 {
            for dy in -1...1 {
                if dx == 0 && dy == 0 { continue }
                if !allowDiag && dx != 0 && dy != 0 { continue }
                if let n = foxCrossIndex[GridPoint(p.x + dx, p.y + dy)] {
                    res.append(n)
                }
            }
        }
        return res
    }
}
