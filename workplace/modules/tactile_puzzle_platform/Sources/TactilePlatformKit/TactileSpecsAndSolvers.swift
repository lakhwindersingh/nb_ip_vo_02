import Foundation

public struct SeededRandomGenerator: RandomNumberGenerator, Sendable {
    private var state: UInt64
    public init(seed: UInt64) { self.state = seed == 0 ? 0x9E37_79B9_7F4A_7C15 : seed }
    public mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}

public struct Point2D: Sendable, Hashable {
    public var x: Double
    public var y: Double
    public init(x: Double, y: Double) { self.x = x; self.y = y }
}

public struct EdgePair: Sendable, Hashable {
    public let u: Int
    public let v: Int
    public init(_ u: Int, _ v: Int) { self.u = min(u, v); self.v = max(u, v) }
}

// MARK: - 1. Planar & Topological Knot Spec
public struct UntangleSpec: Sendable {
    public let puzzleID: String
    public let nodeCount: Int
    public let initialPositions: [Point2D]
    public let solvedPositions: [Point2D]
    public let edges: [EdgePair]
}

// MARK: - 2. Tower & Binary Ring Spec
public struct TowerSpec: Sendable {
    public let puzzleID: String
    public let discCount: Int
    public let pegCount: Int
    public let initialPegs: [[Int]] // Used for Hanoi / Reve's
    public let initialRings: [Int]  // Used for Chinese Rings (1 = ON, 0 = OFF)
    public let parMoves: Int
}

// MARK: - 3. Sliding, Matrix & Grid Spec
public struct SlidingBlock: Sendable, Identifiable, Equatable {
    public let id: String
    public var row: Int
    public var col: Int
    public let height: Int
    public let width: Int
    public let isHero: Bool
    public let horizontalOnly: Bool
    public let verticalOnly: Bool
}

public struct TactileGridSpec: Sendable {
    public let puzzleID: String
    public let rows: Int
    public let cols: Int
    public let initialGrid: [[Int]]
    public let targetGrid: [[Int]]
    public let hintSequence: [(Int, Int)] // Used for Lights Out / Laser / Knight
    public let blocks: [SlidingBlock]     // Used for Klotski / Rush Hour
    public let exitRow: Int
    public let exitCol: Int
}

// MARK: - 4. Transfer & Crossing Spec
public struct TransferSpec: Sendable {
    public let puzzleID: String
    public let initialTubes: [[Int]] // Water Sort (1..K colors)
    public let tubeCapacity: Int
    public let passengerNames: [String] // River Crossing
    public let conflictPairs: [(Int, Int)]
    public let boatCapacity: Int
    public let initialFrogs: [Int] // Frog Leap: 1 = Right-facing, 2 = Left-facing, 0 = Empty
}

// MARK: - 5. Gear & Coupled-Dial Lock Spec
public struct DialLockSpec: Sendable {
    public let puzzleID: String
    public let dialCount: Int
    public let modulus: Int
    public let initialDials: [Int]
    public let couplingOffsets: [[Int]] // Turning dial i adds couplingOffsets[i][j] to dial j
    public let hintMoves: [Int]
}

// MARK: - Library & Solvable Generators

public enum TactileLibrary {
    private static func saltedSeed(_ seed: UInt64, level: DifficultyLevel) -> UInt64 {
        let salt: UInt64 = level == .beginner ? 0x1357_9BDF_2468_ACE0 : (level == .intermediate ? 0x2468_ACE0_1357_9BDF : 0x9E37_79B9_7F4A_7C15)
        return seed ^ salt
    }

    // 1. Planar & Topological Knot Engine
    public static func untangleSpec(for id: String, level: DifficultyLevel, seed: UInt64) -> UntangleSpec {
        var rng = SeededRandomGenerator(seed: saltedSeed(seed, level: level))
        let count: Int
        switch id {
        case "untangle_planarity": count = level == .beginner ? 6 : (level == .intermediate ? 9 : 12)
        case "knot_rope_unlink": count = level == .beginner ? 5 : (level == .intermediate ? 7 : 10)
        case "wire_loop_maze": count = level == .beginner ? 6 : (level == .intermediate ? 8 : 11)
        default: count = level == .beginner ? 6 : (level == .intermediate ? 8 : 10)
        }

        // Solved planar positions arranged cleanly on a convex polygon + inner chords
        let solved: [Point2D] = (0..<count).map { i in
            let ang = (2.0 * Double.pi * Double(i) / Double(count)) - Double.pi / 2.0
            let radius = (i % 2 == 0) ? 0.38 : 0.28
            return Point2D(x: 0.5 + radius * cos(ang), y: 0.5 + radius * sin(ang))
        }

        // Outerplanar triangulation edges -> guaranteed 0 crossings in `solved`!
        var edges: Set<EdgePair> = []
        for i in 0..<count {
            edges.insert(EdgePair(i, (i + 1) % count))
        }
        if count >= 6 {
            for i in stride(from: 0, to: count - 2, by: 2) {
                edges.insert(EdgePair(i, (i + 2) % count))
            }
        }

        // Scramble vertex positions around circle so edges cross
        var perm = Array(0..<count)
        perm.shuffle(using: &rng)
        if perm == Array(0..<count) { perm.swapAt(0, count / 2) }
        let initial = (0..<count).map { solved[perm[$0]] }

        return UntangleSpec(
            puzzleID: id,
            nodeCount: count,
            initialPositions: initial,
            solvedPositions: solved,
            edges: Array(edges).sorted { $0.u != $1.u ? $0.u < $1.u : $0.v < $1.v }
        )
    }

    public static func segmentsIntersect(_ p1: Point2D, _ p2: Point2D, _ p3: Point2D, _ p4: Point2D) -> Bool {
        func ccw(_ a: Point2D, _ b: Point2D, _ c: Point2D) -> Double {
            (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x)
        }
        let d1 = ccw(p3, p4, p1)
        let d2 = ccw(p3, p4, p2)
        let d3 = ccw(p1, p2, p3)
        let d4 = ccw(p1, p2, p4)
        return ((d1 > 1e-6 && d2 < -1e-6) || (d1 < -1e-6 && d2 > 1e-6)) &&
               ((d3 > 1e-6 && d4 < -1e-6) || (d3 < -1e-6 && d4 > 1e-6))
    }

    public static func countCrossings(positions: [Point2D], edges: [EdgePair]) -> Int {
        var count = 0
        for i in 0..<edges.count {
            for j in (i + 1)..<edges.count {
                let e1 = edges[i], e2 = edges[j]
                if e1.u == e2.u || e1.u == e2.v || e1.v == e2.u || e1.v == e2.v { continue }
                if segmentsIntersect(positions[e1.u], positions[e1.v], positions[e2.u], positions[e2.v]) {
                    count += 1
                }
            }
        }
        return count
    }

    // 2. Tower & Binary Ring Engine
    public static func towerSpec(for id: String, level: DifficultyLevel, seed: UInt64) -> TowerSpec {
        var rng = SeededRandomGenerator(seed: saltedSeed(seed, level: level))
        if id == "chinese_rings" {
            let n = level == .beginner ? 4 : (level == .intermediate ? 5 : 6)
            var rings = Array(repeating: 1, count: n)
            // Seeded variation: occasionally toggle ring 0
            if Bool.random(using: &rng) { rings[0] = 0 }
            let par = (1 << n) / 2
            return TowerSpec(puzzleID: id, discCount: n, pegCount: 1, initialPegs: [], initialRings: rings, parMoves: par)
        }
        let pegs = id == "reves_puzzle_4peg" ? 4 : 3
        let discs: Int
        if pegs == 4 {
            discs = level == .beginner ? 4 : (level == .intermediate ? 5 : 6)
        } else {
            discs = level == .beginner ? 3 : (level == .intermediate ? 4 : 5)
        }
        var pegArrays = Array(repeating: [Int](), count: pegs)
        pegArrays[0] = Array((1...discs).reversed())
        // Seeded starting peg rotation (A vs B) while target is always last peg
        let startPeg = Int.random(in: 0..<(pegs - 1), using: &rng)
        if startPeg != 0 {
            pegArrays[startPeg] = pegArrays[0]
            pegArrays[0] = []
        }
        let par = pegs == 3 ? ((1 << discs) - 1) : (discs * 2 + 3)
        return TowerSpec(puzzleID: id, discCount: discs, pegCount: pegs, initialPegs: pegArrays, initialRings: [], parMoves: par)
    }

    // 3. Sliding, Matrix & Grid Engine
    public static func gridSpec(for id: String, level: DifficultyLevel, seed: UInt64) -> TactileGridSpec {
        var rng = SeededRandomGenerator(seed: saltedSeed(seed, level: level))
        switch id {
        case "fifteen_puzzle":
            let size = level == .beginner ? 3 : 4
            var target = (0..<size).map { r in (0..<size).map { c in r * size + c + 1 } }
            target[size - 1][size - 1] = 0
            var board = target
            var br = size - 1, bc = size - 1
            let steps = level == .beginner ? 14 : (level == .intermediate ? 28 : 44)
            var prev: (Int, Int) = (-1, -1)
            for _ in 0..<steps {
                let nbrs = [(-1, 0), (1, 0), (0, -1), (0, 1)].compactMap { dr, dc -> (Int, Int)? in
                    let nr = br + dr, nc = bc + dc
                    guard (0..<size).contains(nr), (0..<size).contains(nc), (nr, nc) != prev else { return nil }
                    return (nr, nc)
                }
                if let pick = nbrs.randomElement(using: &rng) {
                    board[br][bc] = board[pick.0][pick.1]
                    board[pick.0][pick.1] = 0
                    prev = (br, bc)
                    br = pick.0; bc = pick.1
                }
            }
            return TactileGridSpec(puzzleID: id, rows: size, cols: size, initialGrid: board, targetGrid: target, hintSequence: [], blocks: [], exitRow: 0, exitCol: 0)

        case "lights_out_matrix":
            let size = level == .beginner ? 3 : (level == .intermediate ? 4 : 5)
            let empty = Array(repeating: Array(repeating: 0, count: size), count: size)
            var grid = empty
            let taps = level == .beginner ? 3 : (level == .intermediate ? 5 : 7)
            var seq: [(Int, Int)] = []
            var used = Set<Int>()
            while seq.count < taps {
                let r = Int.random(in: 0..<size, using: &rng)
                let c = Int.random(in: 0..<size, using: &rng)
                let code = r * size + c
                if used.insert(code).inserted {
                    seq.append((r, c))
                    for (dr, dc) in [(0,0),(-1,0),(1,0),(0,-1),(0,1)] {
                        let nr = r + dr, nc = c + dc
                        if (0..<size).contains(nr) && (0..<size).contains(nc) {
                            grid[nr][nc] ^= 1
                        }
                    }
                }
            }
            return TactileGridSpec(puzzleID: id, rows: size, cols: size, initialGrid: grid, targetGrid: empty, hintSequence: seq, blocks: [], exitRow: 0, exitCol: 0)

        case "peg_solitaire":
            // 5x5 Cross (-1 = invalid corner, 1 = peg, 0 = empty)
            var g = [
                [-1, 1, 1, 1, -1],
                [1,  1, 1, 1,  1],
                [1,  1, 0, 1,  1],
                [1,  1, 1, 1,  1],
                [-1, 1, 1, 1, -1],
            ]
            if level == .beginner {
                // Compact solvable cross with 6 pegs remaining
                g = [
                    [-1, 0, 0, 0, -1],
                    [0,  0, 1, 0,  0],
                    [0,  1, 0, 1,  0],
                    [0,  0, 1, 1,  0],
                    [-1, 0, 0, 0, -1],
                ]
                if Bool.random(using: &rng) { g = g.reversed() }
            } else if level == .intermediate {
                g = [
                    [-1, 0, 1, 0, -1],
                    [0,  1, 1, 1,  0],
                    [1,  1, 0, 1,  1],
                    [0,  1, 1, 1,  0],
                    [-1, 0, 1, 0, -1],
                ]
            }
            return TactileGridSpec(puzzleID: id, rows: 5, cols: 5, initialGrid: g, targetGrid: [], hintSequence: [], blocks: [], exitRow: 2, exitCol: 2)

        case "klotski_sliding_block":
            let blocks = [
                SlidingBlock(id: "Hero", row: 0, col: 1, height: 2, width: 2, isHero: true, horizontalOnly: false, verticalOnly: false),
                SlidingBlock(id: "V1", row: 0, col: 0, height: 2, width: 1, isHero: false, horizontalOnly: false, verticalOnly: false),
                SlidingBlock(id: "V2", row: 0, col: 3, height: 2, width: 1, isHero: false, horizontalOnly: false, verticalOnly: false),
                SlidingBlock(id: "H1", row: 2, col: 1, height: 1, width: 2, isHero: false, horizontalOnly: false, verticalOnly: false),
                SlidingBlock(id: "S1", row: 3, col: 0, height: 1, width: 1, isHero: false, horizontalOnly: false, verticalOnly: false),
                SlidingBlock(id: "S2", row: 3, col: 3, height: 1, width: 1, isHero: false, horizontalOnly: false, verticalOnly: false),
            ]
            let subset = level == .beginner ? Array(blocks.prefix(4)) : blocks
            return TactileGridSpec(puzzleID: id, rows: 5, cols: 4, initialGrid: [], targetGrid: [], hintSequence: [], blocks: subset, exitRow: 3, exitCol: 1)

        case "rush_hour_blocks":
            var cars = [
                SlidingBlock(id: "Red", row: 2, col: 0, height: 1, width: 2, isHero: true, horizontalOnly: true, verticalOnly: false),
                SlidingBlock(id: "B1", row: 0, col: 2, height: 3, width: 1, isHero: false, horizontalOnly: false, verticalOnly: true),
                SlidingBlock(id: "B2", row: 3, col: 2, height: 2, width: 1, isHero: false, horizontalOnly: false, verticalOnly: true),
                SlidingBlock(id: "B3", row: 1, col: 4, height: 3, width: 1, isHero: false, horizontalOnly: false, verticalOnly: true),
                SlidingBlock(id: "H1", row: 0, col: 3, height: 1, width: 2, isHero: false, horizontalOnly: true, verticalOnly: false),
            ]
            if level == .beginner { cars = Array(cars.prefix(3)) }
            return TactileGridSpec(puzzleID: id, rows: 6, cols: 6, initialGrid: [], targetGrid: [], hintSequence: [], blocks: cars, exitRow: 2, exitCol: 4)

        case "knights_tour_board":
            let size = level == .beginner ? 5 : (level == .intermediate ? 6 : 8)
            var g = Array(repeating: Array(repeating: 0, count: size), count: size)
            let startR = Int.random(in: 0..<size, using: &rng)
            let startC = Int.random(in: 0..<size, using: &rng)
            g[startR][startC] = 1
            return TactileGridSpec(puzzleID: id, rows: size, cols: size, initialGrid: g, targetGrid: [], hintSequence: [(startR, startC)], blocks: [], exitRow: startR, exitCol: startC)

        case "laser_mirror_grid":
            let size = level == .beginner ? 5 : 6
            // 0 = empty, 1 = '/' mirror, 2 = '\' mirror, 9 = sensor
            var g = Array(repeating: Array(repeating: 0, count: size), count: size)
            g[0][size - 1] = Bool.random(using: &rng) ? 1 : 2
            g[size - 1][size - 1] = 9
            return TactileGridSpec(puzzleID: id, rows: size, cols: size, initialGrid: g, targetGrid: [], hintSequence: [(0, size - 1)], blocks: [], exitRow: 0, exitCol: 0)

        default: // pentomino_packing
            let size = level == .beginner ? 4 : 5
            let target = Array(repeating: Array(repeating: 1, count: size), count: size)
            var initG = Array(repeating: Array(repeating: 0, count: size), count: size)
            initG[0][0] = 1; initG[0][1] = 1
            return TactileGridSpec(puzzleID: id, rows: size, cols: size, initialGrid: initG, targetGrid: target, hintSequence: [], blocks: [], exitRow: 0, exitCol: 0)
        }
    }

    // 4. Transfer & Crossing Engine
    public static func transferSpec(for id: String, level: DifficultyLevel, seed: UInt64) -> TransferSpec {
        var rng = SeededRandomGenerator(seed: saltedSeed(seed, level: level))
        switch id {
        case "water_sort_tubes":
            let colorCount = level == .beginner ? 3 : (level == .intermediate ? 4 : 5)
            var pool: [Int] = []
            for color in 1...colorCount {
                pool.append(contentsOf: Array(repeating: color, count: 4))
            }
            pool.shuffle(using: &rng)
            var tubes: [[Int]] = []
            for i in 0..<colorCount {
                tubes.append(Array(pool[(i * 4)..<((i + 1) * 4)]))
            }
            tubes.append([])
            tubes.append([])
            return TransferSpec(puzzleID: id, initialTubes: tubes, tubeCapacity: 4, passengerNames: [], conflictPairs: [], boatCapacity: 1, initialFrogs: [])

        case "river_crossing_logic":
            let names = ["Wolf", "Goat", "Cabbage"]
            let conflicts = [(0, 1), (1, 2)] // Wolf-Goat, Goat-Cabbage
            return TransferSpec(puzzleID: id, initialTubes: [], tubeCapacity: 0, passengerNames: names, conflictPairs: conflicts, boatCapacity: 1, initialFrogs: [])

        default: // frog_leap_swap
            let n = level == .beginner ? 2 : (level == .intermediate ? 3 : 4)
            let frogs = Array(repeating: 1, count: n) + [0] + Array(repeating: 2, count: n)
            return TransferSpec(puzzleID: id, initialTubes: [], tubeCapacity: 0, passengerNames: [], conflictPairs: [], boatCapacity: 1, initialFrogs: frogs)
        }
    }

    // 5. Gear & Coupled-Dial Lock Engine
    public static func dialLockSpec(for id: String, level: DifficultyLevel, seed: UInt64) -> DialLockSpec {
        var rng = SeededRandomGenerator(seed: saltedSeed(seed, level: level))
        let count = level == .beginner ? 3 : (level == .intermediate ? 4 : 5)
        let mod = level == .beginner ? 4 : (level == .intermediate ? 6 : 8)
        var couplings: [[Int]] = []
        for i in 0..<count {
            var row = Array(repeating: 0, count: count)
            row[i] = 1
            if i + 1 < count { row[i + 1] = 1 }
            couplings.append(row)
        }
        var dials = Array(repeating: 0, count: count)
        let scrambleSteps = level == .beginner ? 3 : (level == .intermediate ? 5 : 8)
        var undoTurns: [Int] = []
        for _ in 0..<scrambleSteps {
            let pick = Int.random(in: 0..<count, using: &rng)
            for j in 0..<count {
                dials[j] = (dials[j] + couplings[pick][j]) % mod
            }
            undoTurns.append(pick)
        }
        if dials.allSatisfy({ $0 == 0 }) {
            for j in 0..<count { dials[j] = (dials[j] + couplings[0][j]) % mod }
            undoTurns.append(0)
        }
        return DialLockSpec(puzzleID: id, dialCount: count, modulus: mod, initialDials: dials, couplingOffsets: couplings, hintMoves: undoTurns.reversed())
    }
}
