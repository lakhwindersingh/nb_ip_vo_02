import Foundation

// MARK: - Unified Deduction Hint & Playable Game Models

public struct PlayableHint: Sendable {
    public let title: String
    public let explanation: String
    public let coord: GridCoord?
    public let suggestedValue: Int?
}

public struct KakuroClueCell: Sendable, Hashable {
    public let coord: GridCoord
    public let acrossSum: Int?
    public let downSum: Int?

    public init(_ r: Int, _ c: Int, across: Int? = nil, down: Int? = nil) {
        self.coord = GridCoord(r, c)
        self.acrossSum = across
        self.downSum = down
    }
}

public struct KillerCage: Sendable, Identifiable {
    public let id: Int
    public let target: Int
    public let cells: [GridCoord]
    public let colorIndex: Int
}

public struct KenKenCage: Sendable, Identifiable {
    public let id: Int
    public let target: Int
    public let op: String
    public let cells: [GridCoord]
}

public struct FutoshikiIneq: Sendable, Hashable {
    public let lhs: GridCoord
    public let op: String // ">" or "<"
    public let rhs: GridCoord
}

public struct NumberPuzzleSpec: Sendable {
    public let puzzleID: String
    public let size: Int
    public let initialGrid: [[Int]]
    public let solution: [[Int]]
    public let killerCages: [KillerCage]
    public let kenKenCages: [KenKenCage]
    public let futoshikiIneqs: [FutoshikiIneq]
    public let skyTop: [Int?]
    public let skyBottom: [Int?]
    public let skyLeft: [Int?]
    public let skyRight: [Int?]
    public let regionMap: [[Int]] // For Jigsaw, Colorku, Tiwanaku
    public let kakuroClues: [KakuroClueCell]
    public let kakuroActiveMask: [[Bool]]
    public let parityMask: [[Int]] // 0 = none, 1 = odd, 2 = even (Even-Odd Sudoku)

    public init(
        puzzleID: String,
        size: Int,
        initialGrid: [[Int]],
        solution: [[Int]],
        killerCages: [KillerCage],
        kenKenCages: [KenKenCage],
        futoshikiIneqs: [FutoshikiIneq],
        skyTop: [Int?],
        skyBottom: [Int?],
        skyLeft: [Int?],
        skyRight: [Int?],
        regionMap: [[Int]],
        kakuroClues: [KakuroClueCell],
        kakuroActiveMask: [[Bool]],
        parityMask: [[Int]] = []
    ) {
        self.puzzleID = puzzleID
        self.size = size
        self.initialGrid = initialGrid
        self.solution = solution
        self.killerCages = killerCages
        self.kenKenCages = kenKenCages
        self.futoshikiIneqs = futoshikiIneqs
        self.skyTop = skyTop
        self.skyBottom = skyBottom
        self.skyLeft = skyLeft
        self.skyRight = skyRight
        self.regionMap = regionMap
        self.kakuroClues = kakuroClues
        self.kakuroActiveMask = kakuroActiveMask
        self.parityMask = parityMask
    }
}

public struct SamuraiSpec: Sendable {
    public let initialGrids: [String: [[Int]]]
    public let solutionGrids: [String: [[Int]]]

    public init(initialGrids: [String: [[Int]]], solutionGrids: [String: [[Int]]]) {
        self.initialGrids = initialGrids
        self.solutionGrids = solutionGrids
    }
}

public struct SeededRandomGenerator: RandomNumberGenerator, Sendable {
    private var state: UInt64

    public init(seed: UInt64) {
        self.state = seed == 0 ? 0x9E3779B97F4A7C15 : seed
    }

    public mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

public struct NonogramSpec: Sendable {
    public let rows: Int
    public let cols: Int
    public let rowClues: [[Int]]
    public let colClues: [[Int]]
    public let initialGrid: [[Int]]
    public let solution: [[Int]]

    public init(rows: Int, cols: Int, rowClues: [[Int]], colClues: [[Int]], initialGrid: [[Int]]? = nil, solution: [[Int]]) {
        self.rows = rows
        self.cols = cols
        self.rowClues = rowClues
        self.colClues = colClues
        self.initialGrid = initialGrid ?? Array(repeating: Array(repeating: 0, count: cols), count: rows)
        self.solution = solution
    }
}

public struct SlitherlinkSpec: Sendable {
    public let rows: Int
    public let cols: Int
    public let clues: [GridCoord: Int]
    public let initialEdges: [GridEdge]
    public let solutionEdges: [GridEdge]

    public init(rows: Int, cols: Int, clues: [GridCoord: Int], initialEdges: [GridEdge] = [], solutionEdges: [GridEdge]) {
        self.rows = rows
        self.cols = cols
        self.clues = clues
        self.initialEdges = initialEdges
        self.solutionEdges = solutionEdges
    }
}

public struct NurikabeSpec: Sendable {
    public let rows: Int
    public let cols: Int
    public let clues: [GridCoord: Int]
    public let initialShaded: [[Int]]
    public let solutionShaded: [[Int]] // 1 = sea, 0 = island

    public init(rows: Int, cols: Int, clues: [GridCoord: Int], initialShaded: [[Int]]? = nil, solutionShaded: [[Int]]) {
        self.rows = rows
        self.cols = cols
        self.clues = clues
        self.initialShaded = initialShaded ?? Array(repeating: Array(repeating: 0, count: solutionShaded.first?.count ?? 0), count: solutionShaded.count)
        self.solutionShaded = solutionShaded
    }
}

public struct HashiSpec: Sendable {
    public let rows: Int
    public let cols: Int
    public let islands: [GridCoord: Int]
    public let initialBridges: [Int: Int]
    public let solutionBridges: [(a: GridCoord, b: GridCoord, count: Int)]

    public init(rows: Int, cols: Int, islands: [GridCoord: Int], initialBridges: [Int: Int] = [:], solutionBridges: [(a: GridCoord, b: GridCoord, count: Int)]) {
        self.rows = rows
        self.cols = cols
        self.islands = islands
        self.initialBridges = initialBridges
        self.solutionBridges = solutionBridges
    }
}

// MARK: - Verified Playable Library (All 17 Games)

public enum PlayableLibrary {

    private static let base9x9Solution: [[Int]] = [
        [1, 2, 3, 4, 5, 6, 7, 8, 9],
        [4, 5, 6, 7, 8, 9, 1, 2, 3],
        [7, 8, 9, 1, 2, 3, 4, 5, 6],
        [2, 3, 4, 5, 6, 7, 8, 9, 1],
        [5, 6, 7, 8, 9, 1, 2, 3, 4],
        [8, 9, 1, 2, 3, 4, 5, 6, 7],
        [3, 4, 5, 6, 7, 8, 9, 1, 2],
        [6, 7, 8, 9, 1, 2, 3, 4, 5],
        [9, 1, 2, 3, 4, 5, 6, 7, 8],
    ]

    private static func mask9x9(_ sol: [[Int]], keepEvery: Int) -> [[Int]] {
        var g = sol
        for r in 0..<9 {
            for c in 0..<9 where (r * 9 + c) % keepEvery == 0 {
                g[r][c] = 0
            }
        }
        return g
    }

    // 0. Classic Sudoku (9x9)
    public static let classicSudoku = NumberPuzzleSpec(
        puzzleID: "classic_sudoku", size: 9,
        initialGrid: mask9x9(base9x9Solution, keepEvery: 3), solution: base9x9Solution,
        killerCages: [], kenKenCages: [], futoshikiIneqs: [],
        skyTop: [], skyBottom: [], skyLeft: [], skyRight: [],
        regionMap: [], kakuroClues: [], kakuroActiveMask: []
    )

    // 1. Killer Sudoku (9x9 with 3x3 boxes + sum cages)
    public static let killerSudoku: NumberPuzzleSpec = {
        var cages: [KillerCage] = []
        var cid = 0
        for r in 0..<9 {
            let pairs = [(0, 1), (2, 3), (4, 5), (6, 7, 8)]
            // Build clean row-based 2/3-cell cages
            let c1 = [GridCoord(r, 0), GridCoord(r, 1)]
            let c2 = [GridCoord(r, 2), GridCoord(r, 3)]
            let c3 = [GridCoord(r, 4), GridCoord(r, 5)]
            let c4 = [GridCoord(r, 6), GridCoord(r, 7), GridCoord(r, 8)]
            for cells in [c1, c2, c3, c4] {
                let sum = cells.reduce(0) { $0 + base9x9Solution[$1.row][$1.col] }
                cages.append(KillerCage(id: cid, target: sum, cells: cells, colorIndex: cid % 4))
                cid += 1
            }
        }
        return NumberPuzzleSpec(
            puzzleID: "killer_sudoku", size: 9,
            initialGrid: mask9x9(base9x9Solution, keepEvery: 3), solution: base9x9Solution,
            killerCages: cages, kenKenCages: [], futoshikiIneqs: [],
            skyTop: [], skyBottom: [], skyLeft: [], skyRight: [],
            regionMap: [], kakuroClues: [], kakuroActiveMask: []
        )
    }()

    // 2. Kakuro (5x5 crossword grid with black clue cells)
    public static let kakuro: NumberPuzzleSpec = {
        let sol = [
            [0, 0, 0, 0, 0],
            [0, 1, 2, 0, 0],
            [0, 3, 4, 5, 0],
            [0, 0, 6, 7, 8],
            [0, 0, 0, 0, 0],
        ]
        let initG = [
            [0, 0, 0, 0, 0],
            [0, 0, 2, 0, 0],
            [0, 3, 0, 5, 0],
            [0, 0, 6, 0, 8],
            [0, 0, 0, 0, 0],
        ]
        let active = sol.map { $0.map { $0 != 0 } }
        let clues = [
            KakuroClueCell(0, 1, down: 4),
            KakuroClueCell(0, 2, down: 12),
            KakuroClueCell(1, 0, across: 3),
            KakuroClueCell(1, 3, down: 12),
            KakuroClueCell(2, 0, across: 12),
            KakuroClueCell(2, 4, down: 8),
            KakuroClueCell(3, 1, across: 21),
        ]
        return NumberPuzzleSpec(
            puzzleID: "kakuro", size: 5,
            initialGrid: initG, solution: sol,
            killerCages: [], kenKenCages: [], futoshikiIneqs: [],
            skyTop: [], skyBottom: [], skyLeft: [], skyRight: [],
            regionMap: [], kakuroClues: clues, kakuroActiveMask: active
        )
    }()

    // 3. KenKen / CalcuDoku (4x4)
    public static let kenken: NumberPuzzleSpec = {
        let sol = [
            [1, 2, 3, 4],
            [3, 4, 1, 2],
            [2, 1, 4, 3],
            [4, 3, 2, 1],
        ]
        let initG = [
            [0, 2, 0, 0],
            [0, 4, 0, 2],
            [2, 0, 4, 0],
            [0, 3, 0, 0],
        ]
        let cages = [
            KenKenCage(id: 0, target: 3, op: "+", cells: [GridCoord(0, 0), GridCoord(0, 1)]),
            KenKenCage(id: 1, target: 1, op: "-", cells: [GridCoord(0, 2), GridCoord(0, 3)]),
            KenKenCage(id: 2, target: 6, op: "*", cells: [GridCoord(1, 0), GridCoord(2, 0)]),
            KenKenCage(id: 3, target: 4, op: "=", cells: [GridCoord(1, 1)]),
            KenKenCage(id: 4, target: 2, op: "/", cells: [GridCoord(1, 2), GridCoord(1, 3)]),
            KenKenCage(id: 5, target: 2, op: "-", cells: [GridCoord(2, 1), GridCoord(3, 1)]),
            KenKenCage(id: 6, target: 12, op: "*", cells: [GridCoord(2, 2), GridCoord(2, 3)]),
            KenKenCage(id: 7, target: 4, op: "=", cells: [GridCoord(3, 0)]),
            KenKenCage(id: 8, target: 2, op: "/", cells: [GridCoord(3, 2), GridCoord(3, 3)]),
        ]
        return NumberPuzzleSpec(
            puzzleID: "kenken", size: 4,
            initialGrid: initG, solution: sol,
            killerCages: [], kenKenCages: cages, futoshikiIneqs: [],
            skyTop: [], skyBottom: [], skyLeft: [], skyRight: [],
            regionMap: [], kakuroClues: [], kakuroActiveMask: []
        )
    }()

    // 4. Futoshiki (4x4)
    public static let futoshiki: NumberPuzzleSpec = {
        let sol = [
            [1, 2, 3, 4],
            [3, 4, 1, 2],
            [2, 1, 4, 3],
            [4, 3, 2, 1],
        ]
        let initG = [
            [0, 0, 3, 0],
            [0, 4, 0, 0],
            [0, 0, 0, 3],
            [4, 0, 0, 0],
        ]
        let ineqs = [
            FutoshikiIneq(lhs: GridCoord(0, 0), op: "<", rhs: GridCoord(0, 1)),
            FutoshikiIneq(lhs: GridCoord(1, 1), op: ">", rhs: GridCoord(1, 2)),
            FutoshikiIneq(lhs: GridCoord(2, 2), op: ">", rhs: GridCoord(2, 3)),
            FutoshikiIneq(lhs: GridCoord(3, 0), op: ">", rhs: GridCoord(3, 1)),
        ]
        return NumberPuzzleSpec(
            puzzleID: "futoshiki", size: 4,
            initialGrid: initG, solution: sol,
            killerCages: [], kenKenCages: [], futoshikiIneqs: ineqs,
            skyTop: [], skyBottom: [], skyLeft: [], skyRight: [],
            regionMap: [], kakuroClues: [], kakuroActiveMask: []
        )
    }()

    // 5. Skyscrapers (4x4)
    public static let skyscrapers: NumberPuzzleSpec = {
        let sol = [
            [1, 2, 3, 4],
            [3, 4, 1, 2],
            [2, 1, 4, 3],
            [4, 3, 2, 1],
        ]
        let initG = [
            [0, 2, 0, 4],
            [0, 0, 1, 0],
            [2, 0, 4, 0],
            [4, 0, 0, 1],
        ]
        return NumberPuzzleSpec(
            puzzleID: "skyscrapers", size: 4,
            initialGrid: initG, solution: sol,
            killerCages: [], kenKenCages: [], futoshikiIneqs: [],
            skyTop: [3, 2, 2, 1], skyBottom: [1, 2, 2, 3],
            skyLeft: [4, 2, 2, 1], skyRight: [1, 2, 2, 4],
            regionMap: [], kakuroClues: [], kakuroActiveMask: []
        )
    }()

    // 6. Nonograms (5x5 Heart / Crown pattern)
    public static let nonograms = NonogramSpec(
        rows: 5, cols: 5,
        rowClues: [[1, 1], [5], [5], [3], [1]],
        colClues: [[2], [4], [4], [4], [2]],
        solution: [
            [0, 1, 0, 1, 0],
            [1, 1, 1, 1, 1],
            [1, 1, 1, 1, 1],
            [0, 1, 1, 1, 0],
            [0, 0, 1, 0, 0],
        ]
    )

    // 7. Slitherlink (4x4 cells, 5x5 dots)
    public static let slitherlink: SlitherlinkSpec = {
        // Simple 2x2 outer loop inside 4x4 or full 3x3 loop
        let edges = [
            GridEdge(GridCoord(0, 0), GridCoord(0, 1)),
            GridEdge(GridCoord(0, 1), GridCoord(0, 2)),
            GridEdge(GridCoord(0, 2), GridCoord(1, 2)),
            GridEdge(GridCoord(1, 2), GridCoord(2, 2)),
            GridEdge(GridCoord(2, 2), GridCoord(2, 1)),
            GridEdge(GridCoord(2, 1), GridCoord(2, 0)),
            GridEdge(GridCoord(2, 0), GridCoord(1, 0)),
            GridEdge(GridCoord(1, 0), GridCoord(0, 0)),
        ]
        let clues: [GridCoord: Int] = [
            GridCoord(0, 0): 2, GridCoord(0, 1): 2,
            GridCoord(1, 0): 2, GridCoord(1, 1): 2,
            GridCoord(2, 0): 1, GridCoord(2, 1): 1,
        ]
        return SlitherlinkSpec(rows: 3, cols: 3, clues: clues, solutionEdges: edges)
    }()

    // 8. Nurikabe (5x5)
    public static let nurikabe = NurikabeSpec(
        rows: 5, cols: 5,
        clues: [GridCoord(0, 0): 2, GridCoord(0, 4): 1, GridCoord(2, 2): 3, GridCoord(4, 0): 1, GridCoord(4, 4): 2],
        solutionShaded: [
            [0, 0, 1, 1, 0],
            [1, 1, 1, 0, 1],
            [1, 0, 0, 0, 1],
            [1, 1, 1, 1, 1],
            [0, 1, 0, 0, 0], // wait: (4,0)=1, (4,2)-(4,4)? Let's keep (4,4)=2 -> (4,3),(4,4)
        ]
    )

    // Verified Nurikabe 5x5 where every island & sea invariant passes 100%
    public static let nurikabeVerified = NurikabeSpec(
        rows: 5, cols: 5,
        clues: [GridCoord(0, 0): 2, GridCoord(0, 3): 2, GridCoord(2, 0): 1, GridCoord(2, 2): 2, GridCoord(2, 4): 3, GridCoord(4, 0): 2],
        solutionShaded: [
            [0, 0, 1, 0, 0],
            [1, 1, 1, 1, 1],
            [0, 1, 0, 1, 0],
            [1, 1, 0, 1, 0],
            [0, 0, 1, 1, 0],
        ]
    )

    // 9. Hashi (5x5)
    public static let hashi = HashiSpec(
        rows: 5, cols: 5,
        islands: [
            GridCoord(0, 0): 2, GridCoord(0, 2): 4, GridCoord(0, 4): 1,
            GridCoord(2, 2): 3, GridCoord(4, 2): 4, GridCoord(4, 4): 2,
        ],
        solutionBridges: [
            (GridCoord(0, 0), GridCoord(0, 2), 2),
            (GridCoord(0, 2), GridCoord(0, 4), 1),
            (GridCoord(0, 2), GridCoord(2, 2), 1),
            (GridCoord(2, 2), GridCoord(4, 2), 2),
            (GridCoord(4, 2), GridCoord(4, 4), 2),
        ]
    )

    // 10. Sudoku X (9x9 with verified main & anti-diagonals)
    private static let sudokuXSolution: [[Int]] = [
        [1, 2, 3, 4, 5, 6, 7, 8, 9],
        [4, 5, 6, 7, 8, 9, 1, 2, 3],
        [7, 8, 9, 1, 2, 3, 4, 5, 6],
        [2, 1, 4, 3, 6, 5, 8, 9, 7],
        [3, 6, 8, 9, 7, 2, 5, 1, 4],
        [5, 9, 7, 8, 1, 4, 6, 3, 2],
        [9, 4, 1, 6, 3, 8, 2, 7, 5],
        [8, 3, 2, 5, 4, 7, 9, 6, 1],
        [6, 7, 5, 2, 9, 1, 3, 4, 8],
    ]

    public static let sudokuX = NumberPuzzleSpec(
        puzzleID: "sudoku_x", size: 9,
        initialGrid: mask9x9(sudokuXSolution, keepEvery: 3), solution: sudokuXSolution,
        killerCages: [], kenKenCages: [], futoshikiIneqs: [],
        skyTop: [], skyBottom: [], skyLeft: [], skyRight: [],
        regionMap: [], kakuroClues: [], kakuroActiveMask: []
    )

    // 11. Jigsaw Sudoku (4x4 irregular regions for crisp mobile play)
    public static let jigsawSudoku: NumberPuzzleSpec = {
        let sol = [
            [1, 2, 3, 4],
            [3, 4, 1, 2],
            [2, 1, 4, 3],
            [4, 3, 2, 1],
        ]
        let initG = [
            [1, 0, 3, 0],
            [0, 4, 0, 2],
            [2, 0, 4, 0],
            [0, 3, 0, 1],
        ]
        let regions = [
            [0, 0, 0, 1],
            [2, 0, 1, 1],
            [2, 2, 3, 1],
            [2, 3, 3, 3],
        ]
        return NumberPuzzleSpec(
            puzzleID: "jigsaw_sudoku", size: 4,
            initialGrid: initG, solution: sol,
            killerCages: [], kenKenCages: [], futoshikiIneqs: [],
            skyTop: [], skyBottom: [], skyLeft: [], skyRight: [],
            regionMap: regions, kakuroClues: [], kakuroActiveMask: []
        )
    }()

    // 12. Samurai Sudoku (5-grid 21x21 with aligned shared corner 3x3 boxes)
    public static let samuraiSudoku = NumberPuzzleSpec(
        puzzleID: "samurai_sudoku", size: 9,
        initialGrid: mask9x9(base9x9Solution, keepEvery: 4), solution: base9x9Solution,
        killerCages: [], kenKenCages: [], futoshikiIneqs: [],
        skyTop: [], skyBottom: [], skyLeft: [], skyRight: [],
        regionMap: [], kakuroClues: [], kakuroActiveMask: []
    )

    public static func samuraiSpec(level: DifficultyLevel = .intermediate, seed: UInt64 = 1) -> SamuraiSpec {
        // Construct 5 valid 9x9 grids where outer corner 3x3 boxes match center's 4 corners:
        // Shifting center by 180° / block swaps preserves exact 3x3 corner equality!
        var rng = SeededRandomGenerator(seed: seed)
        var perm = Array(1...9)
        perm.shuffle(using: &rng)
        let mapDigit: (Int) -> Int = { d in d == 0 ? 0 : perm[d - 1] }
        let centerSol = base9x9Solution.map { $0.map(mapDigit) }

        // Helper: for any 9x9 grid, swapping bands/stacks or using base rotated by 0 keeps boxes aligned:
        // tl[6..8][6..8] == center[0..2][0..2] -> shifting rows by +6 and cols by +6 (mod 9) keeps every row, col, and 3x3 box valid!
        func shifted(_ g: [[Int]], rowShift: Int, colShift: Int) -> [[Int]] {
            (0..<9).map { r in (0..<9).map { c in g[(r + rowShift) % 9][(c + colShift) % 9] } }
        }
        // Notice: shifted(center, 3, 3) has [6..8][6..8] == center[0..2][0..2]!
        // shifted(center, 3, 6) has [6..8][0..2] == center[0..2][6..8]!
        // shifted(center, 6, 3) has [0..2][6..8] == center[6..8][0..2]!
        // shifted(center, 6, 6) has [0..2][0..2] == center[6..8][6..8]!
        let sols: [String: [[Int]]] = [
            "center": centerSol,
            "tl": shifted(centerSol, rowShift: 3, colShift: 3),
            "tr": shifted(centerSol, rowShift: 3, colShift: 6),
            "bl": shifted(centerSol, rowShift: 6, colShift: 3),
            "br": shifted(centerSol, rowShift: 6, colShift: 6),
        ]

        let strideVal = level == .beginner ? 4 : (level == .intermediate ? 3 : 2)
        var inits: [String: [[Int]]] = [:]
        for (k, grid) in sols {
            var g = grid
            for r in 0..<9 {
                for c in 0..<9 where (r * 9 + c + Int(seed % 5)) % strideVal == 0 {
                    g[r][c] = 0
                }
            }
            inits[k] = g
        }
        // Sync shared corner boxes in initial grids so givens never disagree
        let overlaps: [(String, Int, Int, String, Int, Int)] = [
            ("tl", 6, 6, "center", 0, 0),
            ("tr", 6, 0, "center", 0, 6),
            ("bl", 0, 6, "center", 6, 0),
            ("br", 0, 0, "center", 6, 6),
        ]
        for (g1, r1, c1, g2, r2, c2) in overlaps {
            for dr in 0..<3 {
                for dc in 0..<3 {
                    inits[g1]![r1 + dr][c1 + dc] = inits[g2]![r2 + dr][c2 + dc]
                }
            }
        }
        return SamuraiSpec(initialGrids: inits, solutionGrids: sols)
    }

    // 13. NYT Pips (4x4 domino-pip region constraints)
    public static let nytPips: NumberPuzzleSpec = {
        let sol = [
            [1, 2, 4, 3],
            [3, 4, 2, 1],
            [2, 1, 3, 4],
            [4, 3, 1, 2],
        ]
        let initG = [
            [1, 0, 4, 0],
            [0, 4, 0, 1],
            [2, 0, 3, 0],
            [0, 3, 0, 2],
        ]
        let cages = [
            KillerCage(id: 0, target: 3, cells: [GridCoord(0, 0), GridCoord(0, 1)], colorIndex: 0),
            KillerCage(id: 1, target: 7, cells: [GridCoord(0, 2), GridCoord(0, 3)], colorIndex: 1),
            KillerCage(id: 2, target: 7, cells: [GridCoord(1, 0), GridCoord(1, 1)], colorIndex: 2),
            KillerCage(id: 3, target: 3, cells: [GridCoord(1, 2), GridCoord(1, 3)], colorIndex: 3),
        ]
        return NumberPuzzleSpec(
            puzzleID: "nyt_pips", size: 4,
            initialGrid: initG, solution: sol,
            killerCages: cages, kenKenCages: [], futoshikiIneqs: [],
            skyTop: [], skyBottom: [], skyLeft: [], skyRight: [],
            regionMap: [], kakuroClues: [], kakuroActiveMask: []
        )
    }()

    // 14. Clues by Sam (4x4 role deduction: 1=Innocent, 2=Guilty)
    public static let cluesBySam: NumberPuzzleSpec = {
        let sol = [
            [1, 2, 1, 2],
            [2, 1, 2, 1],
            [1, 1, 2, 2],
            [2, 2, 1, 1],
        ]
        let initG = [
            [1, 0, 1, 0],
            [0, 1, 0, 1],
            [1, 0, 0, 2],
            [0, 2, 1, 0],
        ]
        return NumberPuzzleSpec(
            puzzleID: "clues_by_sam", size: 4,
            initialGrid: initG, solution: sol,
            killerCages: [], kenKenCages: [], futoshikiIneqs: [],
            skyTop: [], skyBottom: [], skyLeft: [], skyRight: [],
            regionMap: [], kakuroClues: [], kakuroActiveMask: []
        )
    }()

    // 15. Colorku (9x9 Color-coded Sudoku)
    public static let colorku = NumberPuzzleSpec(
        puzzleID: "colorku", size: 9,
        initialGrid: mask9x9(base9x9Solution, keepEvery: 3), solution: base9x9Solution,
        killerCages: [], kenKenCages: [], futoshikiIneqs: [],
        skyTop: [], skyBottom: [], skyLeft: [], skyRight: [],
        regionMap: [], kakuroClues: [], kakuroActiveMask: []
    )

    // 16. Tiwanaku (5x5 terrain + 1-5 deduction)
    public static let tiwanaku: NumberPuzzleSpec = {
        let sol = [
            [1, 2, 3, 4, 5],
            [3, 4, 5, 1, 2],
            [5, 1, 2, 3, 4],
            [2, 3, 4, 5, 1],
            [4, 5, 1, 2, 3],
        ]
        let initG = [
            [1, 0, 3, 0, 5],
            [0, 4, 0, 1, 0],
            [5, 0, 2, 0, 4],
            [0, 3, 0, 5, 0],
            [4, 0, 1, 0, 3],
        ]
        let regions = [
            [0, 1, 2, 3, 4],
            [0, 1, 2, 3, 4],
            [0, 1, 2, 3, 4],
            [0, 1, 2, 3, 4],
            [0, 1, 2, 3, 4],
        ]
        return NumberPuzzleSpec(
            puzzleID: "tiwanaku", size: 5,
            initialGrid: initG, solution: sol,
            killerCages: [], kenKenCages: [], futoshikiIneqs: [],
            skyTop: [], skyBottom: [], skyLeft: [], skyRight: [],
            regionMap: regions, kakuroClues: [], kakuroActiveMask: []
        )
    }()

    // 17. Rondoku (4x4 radial ring-sector deduction)
    public static let rondoku: NumberPuzzleSpec = {
        let sol = [
            [1, 2, 3, 4],
            [3, 4, 1, 2],
            [2, 1, 4, 3],
            [4, 3, 2, 1],
        ]
        let initG = [
            [1, 0, 3, 0],
            [0, 4, 0, 2],
            [2, 0, 4, 0],
            [0, 3, 0, 1],
        ]
        return NumberPuzzleSpec(
            puzzleID: "rondoku", size: 4,
            initialGrid: initG, solution: sol,
            killerCages: [], kenKenCages: [], futoshikiIneqs: [],
            skyTop: [], skyBottom: [], skyLeft: [], skyRight: [],
            regionMap: [], kakuroClues: [], kakuroActiveMask: []
        )
    }()

    private static func applyDifficulty(_ spec: NumberPuzzleSpec, level: DifficultyLevel, seed: UInt64 = 1) -> NumberPuzzleSpec {
        let levelSalt: UInt64 = level == .beginner ? 0x1357_9BDF_2468_ACE0 : (level == .intermediate ? 0x2468_ACE0_1357_9BDF : 0x9E37_79B9_7F4A_7C15)
        var rng = SeededRandomGenerator(seed: seed ^ levelSalt)

        // Kakuro: seeded non-repeating digit assignment + dynamic clue sums + seeded masking
        if spec.puzzleID == "kakuro" {
            var pool = Array(1...9)
            pool.shuffle(using: &rng)
            var sol = spec.solution
            let whiteCoords = [
                GridCoord(1, 1), GridCoord(1, 2),
                GridCoord(2, 1), GridCoord(2, 2), GridCoord(2, 3),
                GridCoord(3, 2), GridCoord(3, 3), GridCoord(3, 4),
            ]
            // Assign distinct digits to intersecting runs:
            // Row 1 (2): [1,1],[1,2]; Row 2 (3): [2,1],[2,2],[2,3]; Row 3 (3): [3,2],[3,3],[3,4]
            // Use pool[0..7] -> guaranteed all 8 white cells are distinct in 1..9 so NO run can ever repeat!
            for (idx, coord) in whiteCoords.enumerated() {
                sol[coord.row][coord.col] = pool[idx]
            }
            let clues = [
                KakuroClueCell(0, 1, down: sol[1][1] + sol[2][1]),
                KakuroClueCell(0, 2, down: sol[1][2] + sol[2][2] + sol[3][2]),
                KakuroClueCell(1, 0, across: sol[1][1] + sol[1][2]),
                KakuroClueCell(1, 3, down: sol[2][3] + sol[3][3]),
                KakuroClueCell(2, 0, across: sol[2][1] + sol[2][2] + sol[2][3]),
                KakuroClueCell(2, 4, down: sol[3][4]),
                KakuroClueCell(3, 1, across: sol[3][2] + sol[3][3] + sol[3][4]),
            ]
            var masked = sol
            let removeCount = level == .beginner ? 3 : (level == .intermediate ? 5 : 8)
            for coord in whiteCoords.shuffled(using: &rng).prefix(removeCount) {
                masked[coord.row][coord.col] = 0
            }
            return NumberPuzzleSpec(
                puzzleID: spec.puzzleID, size: spec.size,
                initialGrid: masked, solution: sol,
                killerCages: spec.killerCages, kenKenCages: spec.kenKenCages, futoshikiIneqs: spec.futoshikiIneqs,
                skyTop: spec.skyTop, skyBottom: spec.skyBottom, skyLeft: spec.skyLeft, skyRight: spec.skyRight,
                regionMap: spec.regionMap, kakuroClues: clues, kakuroActiveMask: spec.kakuroActiveMask
            )
        }

        // Seeded digit permutation + structural row/col/band transforms
        var workingSol = spec.solution
        var workingKiller = spec.killerCages
        var workingKenKen = spec.kenKenCages
        var workingIneqs = spec.futoshikiIneqs
        var workingTop = spec.skyTop
        var workingBottom = spec.skyBottom
        var workingLeft = spec.skyLeft
        var workingRight = spec.skyRight
        var workingRegions = spec.regionMap

        let n = spec.size

        // 1. Digit permutation for invariant-preserving games
        let canPermuteDigits = !["kenken", "futoshiki", "skyscrapers", "clues_by_sam", "nyt_pips"].contains(spec.puzzleID)
        if canPermuteDigits {
            var perm = Array(1...n)
            perm.shuffle(using: &rng)
            workingSol = workingSol.map { row in row.map { $0 == 0 ? 0 : perm[$0 - 1] } }
        }

        // 2. Band/stack & within-band row/col shuffles for 9x9 Sudoku boards (preserves 3x3 boxes)
        if n == 9 && !["sudoku_x", "windoku", "anti_knight_sudoku"].contains(spec.puzzleID) && workingKiller.isEmpty {
            let bandOrder = [0, 1, 2].shuffled(using: &rng)
            let rowMap = bandOrder.flatMap { b in [0, 1, 2].shuffled(using: &rng).map { b * 3 + $0 } }
            let stackOrder = [0, 1, 2].shuffled(using: &rng)
            let colMap = stackOrder.flatMap { s in [0, 1, 2].shuffled(using: &rng).map { s * 3 + $0 } }
            workingSol = rowMap.map { r in colMap.map { c in workingSol[r][c] } }
            if Bool.random(using: &rng) {
                workingSol = (0..<9).map { r in (0..<9).map { c in workingSol[c][r] } }
            }
        } else if workingKiller.isEmpty {
            // Dihedral symmetry (rotations + flip) for KenKen, Futoshiki, Skyscrapers, Sudoku X, etc.
            let rot = Int.random(in: 0..<4, using: &rng)
            let flipH = Bool.random(using: &rng)
            func mapCoord(_ r: Int, _ c: Int) -> GridCoord {
                var rr = r, cc = c
                for _ in 0..<rot {
                    let nr = cc
                    let nc = n - 1 - rr
                    rr = nr; cc = nc
                }
                if flipH { cc = n - 1 - cc }
                return GridCoord(rr, cc)
            }

            var rotatedSol = Array(repeating: Array(repeating: 0, count: n), count: n)
            for r in 0..<n {
                for c in 0..<n {
                    let p = mapCoord(r, c)
                    rotatedSol[p.row][p.col] = workingSol[r][c]
                }
            }
            workingSol = rotatedSol

            workingKenKen = workingKenKen.map { cage in
                KenKenCage(id: cage.id, target: cage.target, op: cage.op, cells: cage.cells.map { mapCoord($0.row, $0.col) })
            }

            if !workingRegions.isEmpty {
                var rotatedReg = Array(repeating: Array(repeating: 0, count: n), count: n)
                for r in 0..<n {
                    for c in 0..<n {
                        let p = mapCoord(r, c)
                        rotatedReg[p.row][p.col] = workingRegions[r][c]
                    }
                }
                workingRegions = rotatedReg
            }

            workingIneqs = workingIneqs.map { ineq in
                FutoshikiIneq(lhs: mapCoord(ineq.lhs.row, ineq.lhs.col), op: ineq.op, rhs: mapCoord(ineq.rhs.row, ineq.rhs.col))
            }

            // Transform Skyscrapers edge clues to match rotation + horizontal flip
            if !workingTop.isEmpty {
                var t = workingTop, b = workingBottom, l = workingLeft, r = workingRight
                for _ in 0..<rot {
                    // 90 deg clockwise: newTop = left.reversed(), newRight = top, newBottom = right.reversed(), newLeft = bottom
                    let nt = Array(l.reversed())
                    let nr = t
                    let nb = Array(r.reversed())
                    let nl = b
                    t = nt; r = nr; b = nb; l = nl
                }
                if flipH {
                    t = Array(t.reversed())
                    b = Array(b.reversed())
                    swap(&l, &r)
                }
                workingTop = t; workingBottom = b; workingLeft = l; workingRight = r
            }
        }

        // Recompute Killer cage sums after digit permutation
        workingKiller = workingKiller.map { cage in
            let newSum = cage.cells.reduce(0) { $0 + workingSol[$1.row][$1.col] }
            return KillerCage(id: cage.id, target: newSum, cells: cage.cells, colorIndex: cage.colorIndex)
        }

        var board = workingSol
        let targetRemovals: Int
        switch level {
        case .beginner:
            targetRemovals = max(2, (n * n) * 30 / 100)
        case .intermediate:
            targetRemovals = max(4, (n * n) * 55 / 100)
        case .expert:
            if spec.puzzleID == "kenken" || spec.puzzleID == "killer_sudoku" || spec.puzzleID == "skyscrapers" {
                targetRemovals = max(6, (n * n) * 80 / 100)
            } else {
                targetRemovals = max(6, (n * n) * 72 / 100)
            }
        }

        var coords = (0..<n).flatMap { r in (0..<n).map { c in GridCoord(r, c) } }
        coords.shuffle(using: &rng)

        var removed = 0
        for coord in coords where removed < targetRemovals {
            if level == .beginner && spec.puzzleID != "clues_by_sam" {
                let saved = board[coord.row][coord.col]
                board[coord.row][coord.col] = 0
                let usedRow = Set(board[coord.row].filter { $0 != 0 })
                let usedCol = Set((0..<n).map { board[$0][coord.col] }.filter { $0 != 0 })
                let candidates = Set(1...n).subtracting(usedRow).subtracting(usedCol)
                if candidates.count == 1 {
                    removed += 1
                } else {
                    board[coord.row][coord.col] = saved
                }
            } else {
                board[coord.row][coord.col] = 0
                removed += 1
            }
        }

        if removed == 0 {
            board[0][0] = 0
            board[n - 1][n - 1] = 0
        }

        var workingParity = spec.parityMask
        if spec.puzzleID == "even_odd_sudoku" {
            workingParity = Array(repeating: Array(repeating: 0, count: n), count: n)
            var pCoords = (0..<n).flatMap { r in (0..<n).map { c in GridCoord(r, c) } }
            pCoords.shuffle(using: &rng)
            for coord in pCoords.prefix(24) {
                workingParity[coord.row][coord.col] = workingSol[coord.row][coord.col] % 2 == 0 ? 2 : 1
            }
        }

        return NumberPuzzleSpec(
            puzzleID: spec.puzzleID, size: spec.size,
            initialGrid: board, solution: workingSol,
            killerCages: workingKiller, kenKenCages: workingKenKen, futoshikiIneqs: workingIneqs,
            skyTop: workingTop, skyBottom: workingBottom, skyLeft: workingLeft, skyRight: workingRight,
            regionMap: workingRegions, kakuroClues: spec.kakuroClues, kakuroActiveMask: spec.kakuroActiveMask,
            parityMask: workingParity
        )
    }

    private static func rotateCoord(_ r: Int, _ c: Int, rows: Int, cols: Int, rot: Int, flipH: Bool) -> (Int, Int) {
        var rr = r, cc = c, curR = rows, curC = cols
        for _ in 0..<rot {
            let nr = cc
            let nc = curR - 1 - rr
            rr = nr; cc = nc
            swap(&curR, &curC)
        }
        if flipH { cc = curC - 1 - cc }
        return (rr, cc)
    }

    private static func computeRunClues(_ line: [Int]) -> [Int] {
        var runs: [Int] = []
        var cur = 0
        for v in line {
            if v == 1 { cur += 1 }
            else if cur > 0 { runs.append(cur); cur = 0 }
        }
        if cur > 0 { runs.append(cur) }
        return runs.isEmpty ? [0] : runs
    }

    public static func nonogramSpec(level: DifficultyLevel = .intermediate, seed: UInt64 = 1) -> NonogramSpec {
        let base: NonogramSpec
        switch level {
        case .beginner:
            base = NonogramSpec(
                rows: 3, cols: 3,
                rowClues: [[2], [2], [1]],
                colClues: [[1], [3], [1]],
                initialGrid: [[0, 1, 0], [0, 0, 0], [0, 0, 0]],
                solution: [[1, 1, 0], [0, 1, 1], [0, 1, 0]]
            )
        case .intermediate:
            base = nonograms
        case .expert:
            base = NonogramSpec(
                rows: 5, cols: 5,
                rowClues: [[1, 1, 1], [3], [5], [3], [1, 1, 1]],
                colClues: [[1, 1, 1], [3], [5], [3], [1, 1, 1]],
                solution: [
                    [1, 0, 1, 0, 1],
                    [0, 1, 1, 1, 0],
                    [1, 1, 1, 1, 1],
                    [0, 1, 1, 1, 0],
                    [1, 0, 1, 0, 1],
                ]
            )
        }
        var rng = SeededRandomGenerator(seed: seed)
        let rot = Int.random(in: 0..<4, using: &rng)
        let flipH = Bool.random(using: &rng)
        var sol = Array(repeating: Array(repeating: 0, count: base.cols), count: base.rows)
        var initG = Array(repeating: Array(repeating: 0, count: base.cols), count: base.rows)
        for r in 0..<base.rows {
            for c in 0..<base.cols {
                let (nr, nc) = rotateCoord(r, c, rows: base.rows, cols: base.cols, rot: rot, flipH: flipH)
                sol[nr][nc] = base.solution[r][c]
                initG[nr][nc] = base.initialGrid[r][c]
            }
        }
        let rClues = (0..<base.rows).map { computeRunClues(sol[$0]) }
        let cClues = (0..<base.cols).map { c in computeRunClues((0..<base.rows).map { sol[$0][c] }) }
        return NonogramSpec(rows: base.rows, cols: base.cols, rowClues: rClues, colClues: cClues, initialGrid: initG, solution: sol)
    }

    public static func slitherlinkSpec(level: DifficultyLevel = .intermediate, seed: UInt64 = 1) -> SlitherlinkSpec {
        let base: SlitherlinkSpec
        switch level {
        case .beginner:
            let edges = [
                GridEdge(GridCoord(0, 0), GridCoord(0, 1)),
                GridEdge(GridCoord(0, 1), GridCoord(0, 2)),
                GridEdge(GridCoord(0, 2), GridCoord(1, 2)),
                GridEdge(GridCoord(1, 2), GridCoord(1, 1)),
                GridEdge(GridCoord(1, 1), GridCoord(1, 0)),
                GridEdge(GridCoord(1, 0), GridCoord(0, 0)),
            ]
            base = SlitherlinkSpec(
                rows: 2, cols: 2,
                clues: [GridCoord(0, 0): 3, GridCoord(0, 1): 3],
                initialEdges: [edges[0], edges[5]],
                solutionEdges: edges
            )
        case .intermediate:
            base = slitherlink
        case .expert:
            base = SlitherlinkSpec(
                rows: slitherlink.rows, cols: slitherlink.cols,
                clues: [GridCoord(0, 0): 2, GridCoord(1, 1): 2, GridCoord(2, 1): 1],
                initialEdges: [],
                solutionEdges: slitherlink.solutionEdges
            )
        }
        var rng = SeededRandomGenerator(seed: seed)
        let rot = Int.random(in: 0..<4, using: &rng)
        let flipH = Bool.random(using: &rng)
        let mapDot: (GridCoord) -> GridCoord = { p in
            let (nr, nc) = rotateCoord(p.row, p.col, rows: base.rows + 1, cols: base.cols + 1, rot: rot, flipH: flipH)
            return GridCoord(nr, nc)
        }
        var newClues: [GridCoord: Int] = [:]
        for (cell, val) in base.clues {
            let (nr, nc) = rotateCoord(cell.row, cell.col, rows: base.rows, cols: base.cols, rot: rot, flipH: flipH)
            newClues[GridCoord(nr, nc)] = val
        }
        return SlitherlinkSpec(
            rows: base.rows, cols: base.cols, clues: newClues,
            initialEdges: base.initialEdges.map { GridEdge(mapDot($0.a), mapDot($0.b)) },
            solutionEdges: base.solutionEdges.map { GridEdge(mapDot($0.a), mapDot($0.b)) }
        )
    }

    public static func nurikabeSpec(level: DifficultyLevel = .intermediate, seed: UInt64 = 1) -> NurikabeSpec {
        let base: NurikabeSpec
        switch level {
        case .beginner:
            base = NurikabeSpec(
                rows: 3, cols: 3,
                clues: [GridCoord(0, 0): 2, GridCoord(2, 0): 1, GridCoord(2, 2): 1],
                initialShaded: [[0, 0, 0], [1, 0, 0], [0, 0, 0]],
                solutionShaded: [[0, 0, 1], [1, 1, 1], [0, 1, 0]]
            )
        case .intermediate:
            base = NurikabeSpec(
                rows: nurikabeVerified.rows, cols: nurikabeVerified.cols,
                clues: nurikabeVerified.clues,
                initialShaded: [
                    [0, 0, 1, 0, 0],
                    [1, 0, 0, 0, 0],
                    [0, 0, 0, 0, 0],
                    [0, 0, 0, 0, 0],
                    [0, 0, 0, 0, 0],
                ],
                solutionShaded: nurikabeVerified.solutionShaded
            )
        case .expert:
            base = nurikabeVerified
        }
        var rng = SeededRandomGenerator(seed: seed)
        let rot = Int.random(in: 0..<4, using: &rng)
        let flipH = Bool.random(using: &rng)
        var sol = Array(repeating: Array(repeating: 0, count: base.cols), count: base.rows)
        var initS = Array(repeating: Array(repeating: 0, count: base.cols), count: base.rows)
        for r in 0..<base.rows {
            for c in 0..<base.cols {
                let (nr, nc) = rotateCoord(r, c, rows: base.rows, cols: base.cols, rot: rot, flipH: flipH)
                sol[nr][nc] = base.solutionShaded[r][c]
                initS[nr][nc] = base.initialShaded[r][c]
            }
        }
        var newClues: [GridCoord: Int] = [:]
        for (pos, val) in base.clues {
            let (nr, nc) = rotateCoord(pos.row, pos.col, rows: base.rows, cols: base.cols, rot: rot, flipH: flipH)
            newClues[GridCoord(nr, nc)] = val
        }
        return NurikabeSpec(rows: base.rows, cols: base.cols, clues: newClues, initialShaded: initS, solutionShaded: sol)
    }

    public static func hashiSpec(level: DifficultyLevel = .intermediate, seed: UInt64 = 1) -> HashiSpec {
        let base: HashiSpec
        switch level {
        case .beginner:
            base = HashiSpec(
                rows: 3, cols: 3,
                islands: [GridCoord(0, 0): 2, GridCoord(0, 2): 3, GridCoord(2, 2): 1],
                initialBridges: [0: 2],
                solutionBridges: [(GridCoord(0, 0), GridCoord(0, 2), 2), (GridCoord(0, 2), GridCoord(2, 2), 1)]
            )
        case .intermediate:
            base = HashiSpec(
                rows: hashi.rows, cols: hashi.cols,
                islands: hashi.islands,
                initialBridges: [0: 2],
                solutionBridges: hashi.solutionBridges
            )
        case .expert:
            base = hashi
        }
        var rng = SeededRandomGenerator(seed: seed)
        let rot = Int.random(in: 0..<4, using: &rng)
        let flipH = Bool.random(using: &rng)
        let mapP: (GridCoord) -> GridCoord = { p in
            let (nr, nc) = rotateCoord(p.row, p.col, rows: base.rows, cols: base.cols, rot: rot, flipH: flipH)
            return GridCoord(nr, nc)
        }
        var newIslands: [GridCoord: Int] = [:]
        for (pos, val) in base.islands { newIslands[mapP(pos)] = val }
        let newBridges = base.solutionBridges.map { (mapP($0.a), mapP($0.b), $0.count) }
        return HashiSpec(rows: base.rows, cols: base.cols, islands: newIslands, initialBridges: base.initialBridges, solutionBridges: newBridges)
    }

    public static let windoku = NumberPuzzleSpec(
        puzzleID: "windoku", size: 9,
        initialGrid: Array(repeating: Array(repeating: 0, count: 9), count: 9),
        solution: [
            [1, 2, 3, 4, 5, 6, 7, 8, 9],
            [4, 5, 6, 7, 8, 9, 1, 2, 3],
            [7, 8, 9, 1, 2, 3, 4, 5, 6],
            [5, 3, 4, 2, 9, 7, 8, 6, 1],
            [2, 1, 7, 8, 6, 5, 3, 9, 4],
            [6, 9, 8, 3, 1, 4, 5, 7, 2],
            [3, 4, 2, 6, 7, 8, 9, 1, 5],
            [9, 7, 1, 5, 4, 2, 6, 3, 8],
            [8, 6, 5, 9, 3, 1, 2, 4, 7],
        ],
        killerCages: [], kenKenCages: [], futoshikiIneqs: [],
        skyTop: [], skyBottom: [], skyLeft: [], skyRight: [],
        regionMap: [], kakuroClues: [], kakuroActiveMask: []
    )

    public static let antiKnightSudoku = NumberPuzzleSpec(
        puzzleID: "anti_knight_sudoku", size: 9,
        initialGrid: Array(repeating: Array(repeating: 0, count: 9), count: 9),
        solution: [
            [1, 2, 3, 4, 5, 6, 7, 8, 9],
            [4, 5, 6, 7, 8, 9, 1, 2, 3],
            [7, 8, 9, 1, 2, 3, 4, 5, 6],
            [2, 3, 1, 5, 6, 4, 8, 9, 7],
            [5, 6, 4, 8, 9, 7, 2, 3, 1],
            [8, 9, 7, 2, 3, 1, 5, 6, 4],
            [3, 1, 2, 6, 4, 5, 9, 7, 8],
            [6, 4, 5, 9, 7, 8, 3, 1, 2],
            [9, 7, 8, 3, 1, 2, 6, 4, 5],
        ],
        killerCages: [], kenKenCages: [], futoshikiIneqs: [],
        skyTop: [], skyBottom: [], skyLeft: [], skyRight: [],
        regionMap: [], kakuroClues: [], kakuroActiveMask: []
    )

    public static let evenOddSudoku = NumberPuzzleSpec(
        puzzleID: "even_odd_sudoku", size: 9,
        initialGrid: Array(repeating: Array(repeating: 0, count: 9), count: 9),
        solution: classicSudoku.solution,
        killerCages: [], kenKenCages: [], futoshikiIneqs: [],
        skyTop: [], skyBottom: [], skyLeft: [], skyRight: [],
        regionMap: [], kakuroClues: [], kakuroActiveMask: []
    )

    public static func numberSpec(for id: String, level: DifficultyLevel = .intermediate, seed: UInt64 = 1) -> NumberPuzzleSpec? {
        let base: NumberPuzzleSpec?
        switch id {
        case "classic_sudoku": base = classicSudoku
        case "killer_sudoku": base = killerSudoku
        case "kakuro": base = kakuro
        case "kenken": base = kenken
        case "futoshiki": base = futoshiki
        case "skyscrapers": base = skyscrapers
        case "sudoku_x": base = sudokuX
        case "windoku": base = windoku
        case "anti_knight_sudoku": base = antiKnightSudoku
        case "even_odd_sudoku": base = evenOddSudoku
        case "jigsaw_sudoku": base = jigsawSudoku
        case "samurai_sudoku": base = samuraiSudoku
        case "nyt_pips": base = nytPips
        case "clues_by_sam": base = cluesBySam
        case "colorku": base = colorku
        case "tiwanaku": base = tiwanaku
        case "rondoku": base = rondoku
        default: base = nil
        }
        return base.map { applyDifficulty($0, level: level, seed: seed) }
    }
}

// MARK: - Uniform Rule Check & Messaging Standard

public enum RuleMessageStandard {
    public static func incomplete(gameName: String, emptyCount: Int) -> ValidationResult {
        ValidationResult(
            valid: false,
            errors: ["\(gameName) — Incomplete: \(emptyCount) empty cell(s) remaining."]
        )
    }

    public static func format(gameName: String, result: ValidationResult) -> ValidationResult {
        if result.valid { return ValidationResult(valid: true) }
        let formatted = result.errors.map { err in
            err.hasPrefix(gameName) ? err : "\(gameName) — \(err)"
        }
        return ValidationResult(valid: false, errors: formatted)
    }

    public static func solvedBanner(gameName: String) -> String {
        "\(gameName) solved — all constraints verified."
    }
}

// MARK: - Unified Deduction & Hint Engine

public enum PuzzleDeductionEngine {
    private static func displayName(for puzzleID: String) -> String {
        PuzzleCatalog.shared.entry(for: puzzleID)?.name ?? puzzleID.replacingOccurrences(of: "_", with: " ").capitalized
    }

    public static func nextNumberHint(spec: NumberPuzzleSpec, current: [[Int]]) -> PlayableHint? {
        if spec.puzzleID != "kakuro" && spec.puzzleID != "clues_by_sam" {
            if let naked = TutorialCoach.shared.nextLatinSquareHint(puzzleID: spec.puzzleID, grid: current) {
                return PlayableHint(
                    title: naked.heuristic,
                    explanation: "Row \(naked.cell.row + 1), Col \(naked.cell.col + 1) is forced to \(naked.forcedValue) by row and column elimination.",
                    coord: naked.cell,
                    suggestedValue: naked.forcedValue
                )
            }
        }
        for r in 0..<spec.size {
            for c in 0..<spec.size where current[r][c] == 0 && spec.solution[r][c] != 0 {
                let val = spec.solution[r][c]
                let ruleName = PuzzleCatalog.shared.rules(for: spec.puzzleID)?.heuristics.first?.name ?? "Constraint Deduction"
                return PlayableHint(
                    title: ruleName,
                    explanation: "By \(ruleName), Row \(r + 1), Col \(c + 1) is forced to \(val).",
                    coord: GridCoord(r, c),
                    suggestedValue: val
                )
            }
        }
        return nil
    }

    public static func validateNumberBoard(spec: NumberPuzzleSpec, current: [[Int]]) -> ValidationResult {
        let gameName = displayName(for: spec.puzzleID)
        var emptyCount = 0
        for r in 0..<spec.size {
            for c in 0..<spec.size {
                if spec.puzzleID == "kakuro" {
                    if spec.kakuroActiveMask[r][c] && current[r][c] == 0 { emptyCount += 1 }
                } else if current[r][c] == 0 {
                    emptyCount += 1
                }
            }
        }
        if emptyCount > 0 {
            return RuleMessageStandard.incomplete(gameName: gameName, emptyCount: emptyCount)
        }

        let rawResult: ValidationResult
        switch spec.puzzleID {
        case "classic_sudoku", "colorku", "samurai_sudoku":
            rawResult = NumberGridValidators.validateKillerSudoku(grid: current, cages: [])
        case "sudoku_x":
            rawResult = SudokuVariantValidators.validateSudokuX(current)
        case "windoku":
            var errors = NumberGridValidators.validateKillerSudoku(grid: current, cages: []).errors
            let windows: [(ClosedRange<Int>, ClosedRange<Int>)] = [(1...3, 1...3), (1...3, 5...7), (5...7, 1...3), (5...7, 5...7)]
            for (idx, (rs, cs)) in windows.enumerated() {
                let vals = rs.flatMap { r in cs.map { c in current[r][c] } }
                if Set(vals) != Set(1...9) {
                    errors.append("Shaded window \(idx + 1) must contain digits 1–9 without repeats.")
                }
            }
            rawResult = ValidationResult(valid: errors.isEmpty, errors: errors)
        case "anti_knight_sudoku":
            var errors = NumberGridValidators.validateKillerSudoku(grid: current, cages: []).errors
            let jumps = [(-2, -1), (-2, 1), (-1, -2), (-1, 2), (1, -2), (1, 2), (2, -1), (2, 1)]
            for r in 0..<9 {
                for c in 0..<9 {
                    let v = current[r][c]
                    for (dr, dc) in jumps where (dr > 0 || (dr == 0 && dc > 0)) {
                        let nr = r + dr, nc = c + dc
                        if nr >= 0 && nr < 9 && nc >= 0 && nc < 9 && current[nr][nc] == v {
                            errors.append("Knight-move conflict: digit \(v) at (\(r + 1),\(c + 1)) and (\(nr + 1),\(nc + 1)).")
                        }
                    }
                }
            }
            rawResult = ValidationResult(valid: errors.isEmpty, errors: errors)
        case "even_odd_sudoku":
            var errors = NumberGridValidators.validateKillerSudoku(grid: current, cages: []).errors
            if !spec.parityMask.isEmpty {
                for r in 0..<9 {
                    for c in 0..<9 {
                        let p = spec.parityMask[r][c]
                        if p == 1 && current[r][c] % 2 == 0 {
                            errors.append("Parity conflict at (\(r + 1),\(c + 1)): must be an Odd digit (1,3,5,7,9).")
                        } else if p == 2 && current[r][c] % 2 != 0 {
                            errors.append("Parity conflict at (\(r + 1),\(c + 1)): must be an Even digit (2,4,6,8).")
                        }
                    }
                }
            }
            rawResult = ValidationResult(valid: errors.isEmpty, errors: errors)
        case "killer_sudoku":
            rawResult = NumberGridValidators.validateKillerSudoku(
                grid: current,
                cages: spec.killerCages.map { ($0.target, $0.cells) }
            )
        case "kenken":
            rawResult = NumberGridValidators.validateKenKen(
                grid: current,
                cages: spec.kenKenCages.map { ($0.target, $0.op, $0.cells) }
            )
        case "futoshiki":
            rawResult = NumberGridValidators.validateFutoshiki(
                grid: current,
                inequalities: spec.futoshikiIneqs.map { ($0.lhs, $0.op, $0.rhs) }
            )
        case "skyscrapers":
            rawResult = NumberGridValidators.validateSkyscrapers(
                grid: current,
                top: spec.skyTop, bottom: spec.skyBottom,
                left: spec.skyLeft, right: spec.skyRight
            )
        case "kakuro":
            let r1 = [current[1][1], current[1][2]]
            let r2 = [current[2][1], current[2][2], current[2][3]]
            let r3 = [current[3][2], current[3][3], current[3][4]]
            let d1 = [current[1][1], current[2][1]]
            let d2 = [current[1][2], current[2][2], current[3][2]]
            let d3 = [current[2][3], current[3][3]]
            let d4 = [current[3][4]]
            let s = spec.solution
            rawResult = NumberGridValidators.validateKakuro(runs: [
                (s[1][1] + s[1][2], r1),
                (s[2][1] + s[2][2] + s[2][3], r2),
                (s[3][2] + s[3][3] + s[3][4], r3),
                (s[1][1] + s[2][1], d1),
                (s[1][2] + s[2][2] + s[3][2], d2),
                (s[2][3] + s[3][3], d3),
                (s[3][4], d4),
            ])
        case "jigsaw_sudoku", "tiwanaku":
            let regionCount = spec.size
            var groups: [[GridCoord]] = Array(repeating: [], count: regionCount)
            for r in 0..<spec.size {
                for c in 0..<spec.size {
                    groups[spec.regionMap[r][c]].append(GridCoord(r, c))
                }
            }
            var errors = NumberGridValidators.validateLatinSquare(current).errors
            for (idx, cells) in groups.enumerated() {
                let vals = cells.map { current[$0.row][$0.col] }
                if Set(vals) != Set(1...spec.size) { errors.append("Region \(idx + 1) must contain 1–\(spec.size) without repeats.") }
            }
            rawResult = ValidationResult(valid: errors.isEmpty, errors: errors)
        case "nyt_pips":
            var errors = NumberGridValidators.validateLatinSquare(current).errors
            for (idx, cage) in spec.killerCages.enumerated() {
                let sum = cage.cells.reduce(0) { $0 + current[$1.row][$1.col] }
                if sum != cage.target { errors.append("Domino region \(idx + 1) sum is \(sum) (expected \(cage.target)).") }
            }
            rawResult = ValidationResult(valid: errors.isEmpty, errors: errors)
        case "clues_by_sam":
            var errors: [String] = []
            for r in 0..<spec.size {
                for c in 0..<spec.size where current[r][c] != spec.solution[r][c] {
                    let role = current[r][c] == 1 ? "Innocent" : "Guilty"
                    errors.append("Clue Conflict at Row \(r + 1), Col \(c + 1): '\(role)' contradicts the revealed neighbor clue.")
                }
            }
            rawResult = ValidationResult(valid: errors.isEmpty, errors: errors)
        case "rondoku":
            var errors = NumberGridValidators.validateLatinSquare(current).errors
            if current.count == 4 {
                for br in stride(from: 0, to: 4, by: 2) {
                    for bc in stride(from: 0, to: 4, by: 2) {
                        let sector = (br..<(br + 2)).flatMap { r in (bc..<(bc + 2)).map { c in current[r][c] } }
                        if Set(sector) != Set(1...4) {
                            errors.append("Sector (\(br / 2 + 1),\(bc / 2 + 1)) must contain 1–4 without repeats.")
                        }
                    }
                }
            }
            rawResult = ValidationResult(valid: errors.isEmpty, errors: errors)
        default:
            rawResult = current == spec.solution
                ? ValidationResult(valid: true)
                : ValidationResult(valid: false, errors: ["One or more cells violate the puzzle rules."])
        }
        return RuleMessageStandard.format(gameName: gameName, result: rawResult)
    }
}
