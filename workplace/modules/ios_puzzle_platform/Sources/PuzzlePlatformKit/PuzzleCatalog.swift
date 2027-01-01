import Foundation
import SiriFoundationKit
#if canImport(AppIntents)
import AppIntents
#endif

public enum AccessTier: String, Sendable, Codable, CaseIterable, Hashable {
    case free
    case paid
}

public enum DifficultyLevel: String, Sendable, Codable, CaseIterable, Identifiable, Hashable {
    case beginner
    case intermediate
    case expert

    public var id: String { rawValue }
    public var displayName: String { rawValue.capitalized }
}

public enum PuzzleCategory: String, Sendable, Codable, CaseIterable, Hashable {
    case closestNumberGridCousins = "closest_number_grid_cousins"
    case visualLoopLogicGrids = "visual_loop_logic_grids"
    case sudokuVariants = "sudoku_variants"
    case dailyWebRoutines = "daily_web_routines"
    case tabletopAndIndies = "tabletop_and_indies"
}

public enum PuzzleVibe: String, Sendable, Codable, CaseIterable, Hashable {
    case pureMathSums = "pure_math_sums"
    case visualShading = "visual_shading"
    case loopDrawing = "loop_drawing"
    case tabletop = "tabletop"
    case spatialVariants = "spatial_variants"

    public var displayName: String {
        switch self {
        case .pureMathSums: "Pure Math Sums"
        case .visualShading: "Visual Shading"
        case .loopDrawing: "Loop Drawing"
        case .tabletop: "Tabletop"
        case .spatialVariants: "Spatial Variants"
        }
    }
}

public enum GridSizePace: String, Sendable, Codable, CaseIterable, Hashable {
    case quick5MinDaily = "quick_5min_daily"
    case medium15Min = "medium_15min"
    case deepMultiStep = "deep_multi_step"

    public var displayName: String {
        switch self {
        case .quick5MinDaily: "5-Min Daily"
        case .medium15Min: "15-Min Logic"
        case .deepMultiStep: "Deep Multi-Step"
        }
    }
}

public enum PlayFormat: String, Sendable, Codable, CaseIterable, Hashable {
    case browser = "browser"
    case mobileApp = "mobile_app"
    case physical = "physical"

    public var displayName: String {
        switch self {
        case .browser: "Browser"
        case .mobileApp: "Mobile App"
        case .physical: "Physical"
        }
    }
}

public struct DeductionHeuristic: Sendable, Hashable {
    public let name: String
    public let description: String

    public init(name: String, description: String) {
        self.name = name
        self.description = description
    }
}

public struct GameRulesSpec: Sendable, Hashable {
    public let puzzleID: String
    public let name: String
    public let gridSetup: String
    public let winConditions: [String]
    public let forbiddenStates: [String]
    public let heuristics: [DeductionHeuristic]

    public init(
        puzzleID: String,
        name: String,
        gridSetup: String,
        winConditions: [String],
        forbiddenStates: [String],
        heuristics: [DeductionHeuristic]
    ) {
        self.puzzleID = puzzleID
        self.name = name
        self.gridSetup = gridSetup
        self.winConditions = winConditions
        self.forbiddenStates = forbiddenStates
        self.heuristics = heuristics
    }
}

public struct PuzzleEntry: VaultedEntity, Hashable {
    public let id: String
    public let name: String
    public let category: PuzzleCategory
    public let vibes: [PuzzleVibe]
    public let paces: [GridSizePace]
    public let formats: [PlayFormat]
    public let typicalGridSizes: [String]
    public let noGuessing: Bool
    public let tier: AccessTier
    public let portals: [String]
    public let description: String

    public var displayTitle: String { name }

    public init(
        id: String,
        name: String,
        category: PuzzleCategory,
        vibes: [PuzzleVibe],
        paces: [GridSizePace],
        formats: [PlayFormat],
        typicalGridSizes: [String],
        noGuessing: Bool,
        tier: AccessTier = .free,
        portals: [String],
        description: String
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.vibes = vibes
        self.paces = paces
        self.formats = formats
        self.typicalGridSizes = typicalGridSizes
        self.noGuessing = noGuessing
        self.tier = tier
        self.portals = portals
        self.description = description
    }
}

#if canImport(AppIntents)
@available(iOS 16.0, macOS 13.0, *)
extension PuzzleEntry {
    public static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Logic Puzzle")
    public static let defaultQuery = PuzzleEntryEntityQuery()

    public var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", subtitle: "\(description)")
    }
}

@available(iOS 16.0, macOS 13.0, *)
public struct PuzzleEntryEntityQuery: EntityQuery, Sendable {
    public init() {}

    public func entities(for identifiers: [String]) async throws -> [PuzzleEntry] {
        let requested = Set(identifiers)
        return PuzzleCatalog.shared.entries.filter { requested.contains($0.id) }
    }

    public func suggestedEntities() async throws -> [PuzzleEntry] {
        PuzzleCatalog.shared.entries
    }
}
#endif

public struct PuzzleCatalog: Sendable {
    public static let shared = PuzzleCatalog()

    public let entries: [PuzzleEntry]
    public let rulesByID: [String: GameRulesSpec]
    private let entriesByID: [String: PuzzleEntry]

    public init(
        entries: [PuzzleEntry] = PuzzleCatalog.defaultEntries,
        rulesByID: [String: GameRulesSpec] = PuzzleCatalog.defaultRules
    ) {
        self.entries = entries
        self.rulesByID = rulesByID
        self.entriesByID = Dictionary(uniqueKeysWithValues: entries.map { ($0.id, $0) })
    }

    public func entry(for id: String) -> PuzzleEntry? {
        entriesByID[id]
    }

    public func rules(for id: String) -> GameRulesSpec? {
        rulesByID[id]
    }
}

public extension PuzzleCatalog {
    static let defaultEntries: [PuzzleEntry] = [
        PuzzleEntry(id: "classic_sudoku", name: "Classic Sudoku", category: .closestNumberGridCousins, vibes: [.spatialVariants, .pureMathSums], paces: [.quick5MinDaily, .medium15Min, .deepMultiStep], formats: [.browser, .mobileApp, .physical], typicalGridSizes: ["9x9"], noGuessing: true, tier: .free, portals: ["conceptis_puzzles", "mind_games"], description: "Standard 9x9 grid where every row, column, and 3x3 box contains digits 1-9 without repeating."),
        PuzzleEntry(id: "killer_sudoku", name: "Killer Sudoku", category: .closestNumberGridCousins, vibes: [.pureMathSums], paces: [.medium15Min, .deepMultiStep], formats: [.browser, .mobileApp, .physical], typicalGridSizes: ["9x9"], noGuessing: true, tier: .free, portals: ["mind_games"], description: "Classic Sudoku plus dashed cages summing to a target with no repeating digits inside a cage."),
        PuzzleEntry(id: "kakuro", name: "Kakuro", category: .closestNumberGridCousins, vibes: [.pureMathSums], paces: [.quick5MinDaily, .medium15Min, .deepMultiStep], formats: [.browser, .mobileApp, .physical], typicalGridSizes: ["8x8", "10x10"], noGuessing: true, tier: .free, portals: ["conceptis_puzzles"], description: "Number crossword: fill empty cells so rows and columns hit clue totals without repeating digits."),
        PuzzleEntry(id: "kenken", name: "KenKen / CalcuDoku", category: .closestNumberGridCousins, vibes: [.pureMathSums], paces: [.quick5MinDaily, .medium15Min], formats: [.browser, .mobileApp, .physical], typicalGridSizes: ["4x4", "6x6", "9x9"], noGuessing: true, tier: .free, portals: ["puzzlemix"], description: "Math cages (+, -, *, /) and Latin-square row/column rules on compact grids."),
        PuzzleEntry(id: "futoshiki", name: "Futoshiki", category: .closestNumberGridCousins, vibes: [.pureMathSums, .spatialVariants], paces: [.quick5MinDaily, .medium15Min], formats: [.browser, .mobileApp, .physical], typicalGridSizes: ["4x4", "5x5", "7x7"], noGuessing: true, tier: .free, portals: ["puzzlemix"], description: "Compact number grid where rows/columns cannot repeat and > / < signs constrain neighbors."),
        PuzzleEntry(id: "skyscrapers", name: "Skyscrapers", category: .closestNumberGridCousins, vibes: [.spatialVariants, .pureMathSums], paces: [.quick5MinDaily, .medium15Min], formats: [.browser, .mobileApp, .physical], typicalGridSizes: ["4x4", "5x5", "6x6"], noGuessing: true, tier: .paid, portals: ["puzzlemix"], description: "Edge clues tell you how many buildings (digits) are visible looking down a row or column."),
        PuzzleEntry(id: "nonograms", name: "Nonograms (Picross)", category: .visualLoopLogicGrids, vibes: [.visualShading], paces: [.quick5MinDaily, .medium15Min, .deepMultiStep], formats: [.browser, .mobileApp, .physical], typicalGridSizes: ["5x5", "10x10", "15x15"], noGuessing: true, tier: .free, portals: ["conceptis_puzzles", "mind_games"], description: "Row and column run-length clues shade cells to reveal pixel art."),
        PuzzleEntry(id: "slitherlink", name: "Slitherlink", category: .visualLoopLogicGrids, vibes: [.loopDrawing], paces: [.medium15Min, .deepMultiStep], formats: [.browser, .mobileApp, .physical], typicalGridSizes: ["5x5", "10x10", "15x15"], noGuessing: true, tier: .free, portals: ["conceptis_puzzles"], description: "Connects dots into a single non-crossing loop using numbered clues around cells."),
        PuzzleEntry(id: "nurikabe", name: "Nurikabe", category: .visualLoopLogicGrids, vibes: [.visualShading, .spatialVariants], paces: [.medium15Min, .deepMultiStep], formats: [.browser, .mobileApp, .physical], typicalGridSizes: ["7x7", "10x10"], noGuessing: true, tier: .paid, portals: ["conceptis_puzzles"], description: "Separates numbered islands of unshaded cells with a connected sea of shaded cells."),
        PuzzleEntry(id: "hashi", name: "Hashi", category: .visualLoopLogicGrids, vibes: [.loopDrawing, .spatialVariants], paces: [.quick5MinDaily, .medium15Min], formats: [.browser, .mobileApp, .physical], typicalGridSizes: ["7x7", "10x10"], noGuessing: true, tier: .paid, portals: ["conceptis_puzzles"], description: "Connects numbered islands with orthogonal bridges without crossing lines."),
        PuzzleEntry(id: "sudoku_x", name: "Sudoku X", category: .sudokuVariants, vibes: [.spatialVariants], paces: [.medium15Min], formats: [.browser, .mobileApp, .physical], typicalGridSizes: ["9x9"], noGuessing: true, tier: .paid, portals: ["puzzlemix", "mind_games"], description: "Classic Sudoku plus uniqueness on both main diagonals."),
        PuzzleEntry(id: "windoku", name: "Windoku (Hyper)", category: .sudokuVariants, vibes: [.spatialVariants], paces: [.medium15Min, .deepMultiStep], formats: [.browser, .mobileApp, .physical], typicalGridSizes: ["9x9"], noGuessing: true, tier: .free, portals: [], description: "Classic Sudoku plus four shaded 3x3 interior windows that must each contain 1-9."),
        PuzzleEntry(id: "anti_knight_sudoku", name: "Anti-Knight Sudoku", category: .sudokuVariants, vibes: [.spatialVariants], paces: [.medium15Min, .deepMultiStep], formats: [.browser, .mobileApp], typicalGridSizes: ["9x9"], noGuessing: true, tier: .paid, portals: [], description: "Classic Sudoku where no two cells a chess knight's move apart may hold the same digit."),
        PuzzleEntry(id: "even_odd_sudoku", name: "Even-Odd Sudoku", category: .sudokuVariants, vibes: [.spatialVariants, .pureMathSums], paces: [.quick5MinDaily, .medium15Min], formats: [.browser, .mobileApp, .physical], typicalGridSizes: ["9x9"], noGuessing: true, tier: .free, portals: [], description: "Classic Sudoku with parity-shaded cells restricted to even (2,4,6,8) or odd (1,3,5,7,9) digits."),
        PuzzleEntry(id: "jigsaw_sudoku", name: "Jigsaw Sudoku", category: .sudokuVariants, vibes: [.spatialVariants], paces: [.medium15Min, .deepMultiStep], formats: [.browser, .mobileApp, .physical], typicalGridSizes: ["9x9"], noGuessing: true, tier: .paid, portals: ["puzzlemix"], description: "Sudoku with irregular polyomino regions instead of 3x3 boxes."),
        PuzzleEntry(id: "samurai_sudoku", name: "Samurai Sudoku", category: .sudokuVariants, vibes: [.spatialVariants], paces: [.deepMultiStep], formats: [.browser, .mobileApp, .physical], typicalGridSizes: ["21x21"], noGuessing: true, tier: .paid, portals: ["conceptis_puzzles"], description: "Five overlapping 9x9 Sudoku grids sharing corner 3x3 boxes."),
        PuzzleEntry(id: "nyt_pips", name: "NYT Pips", category: .dailyWebRoutines, vibes: [.pureMathSums, .spatialVariants], paces: [.quick5MinDaily], formats: [.browser, .mobileApp], typicalGridSizes: ["daily_compact"], noGuessing: true, tier: .free, portals: ["nyt_games"], description: "Quick daily NYT domino/pip placement logic puzzle."),
        PuzzleEntry(id: "clues_by_sam", name: "Clues by Sam", category: .dailyWebRoutines, vibes: [.spatialVariants], paces: [.quick5MinDaily], formats: [.browser], typicalGridSizes: ["4x5"], noGuessing: true, tier: .free, portals: ["clues_by_sam"], description: "Daily browser relational deduction grid without guessing."),
        PuzzleEntry(id: "colorku", name: "Colorku", category: .tabletopAndIndies, vibes: [.tabletop, .spatialVariants], paces: [.medium15Min], formats: [.physical], typicalGridSizes: ["9x9"], noGuessing: true, tier: .paid, portals: [], description: "Physical 9-color marble adaptation of classic Sudoku."),
        PuzzleEntry(id: "tiwanaku", name: "Tiwanaku", category: .tabletopAndIndies, vibes: [.tabletop, .spatialVariants], paces: [.medium15Min, .deepMultiStep], formats: [.physical], typicalGridSizes: ["5x5", "5x9"], noGuessing: true, tier: .paid, portals: [], description: "Tabletop terrain and number-grid deduction board game."),
        PuzzleEntry(id: "rondoku", name: "Rondoku", category: .tabletopAndIndies, vibes: [.spatialVariants], paces: [.quick5MinDaily, .medium15Min], formats: [.browser, .mobileApp], typicalGridSizes: ["ring_4x8"], noGuessing: true, tier: .paid, portals: [], description: "Newer digital twist featuring ring-based number placement."),
    ]

    static let defaultRules: [String: GameRulesSpec] = {
        let specs: [GameRulesSpec] = [
            GameRulesSpec(puzzleID: "classic_sudoku", name: "Classic Sudoku", gridSetup: "9x9 grid divided into nine 3x3 boxes with given digits.", winConditions: ["Every row, column, and 3x3 box contains 1-9 without repeats."], forbiddenStates: ["Repeated digit in any row, column, or 3x3 box."], heuristics: [DeductionHeuristic(name: "Hidden & Naked Singles", description: "Eliminate candidates by row, column, and 3x3 box until only one digit fits.")]),
            GameRulesSpec(puzzleID: "killer_sudoku", name: "Killer Sudoku", gridSetup: "9x9 grid with 3x3 boxes and dashed sum cages.", winConditions: ["Every row, column, and 3x3 box contains 1-9 once.", "Every cage sums to its target without repeated digits."], forbiddenStates: ["Repeated digit in row, col, box, or cage."], heuristics: [DeductionHeuristic(name: "Rule of 45", description: "Any complete row, column, or 3x3 box sums to 45; subtract known cages to isolate innies/outies.")]),
            GameRulesSpec(puzzleID: "kakuro", name: "Kakuro", gridSetup: "Crossword-style grid of black clue cells and white entry cells.", winConditions: ["Each across/down run sums to its clue using 1-9 without repeats."], forbiddenStates: ["Repeated digit in a run or sum mismatch."], heuristics: [DeductionHeuristic(name: "Unique Run Partitions", description: "Use fixed digit sets like 2-cell 3={1,2} and 3-cell 24={7,8,9}.")]),
            GameRulesSpec(puzzleID: "kenken", name: "KenKen / CalcuDoku", gridSetup: "NxN grid with arithmetic cages (+, -, *, /).", winConditions: ["Latin-square uniqueness (1..N) plus arithmetic cage targets."], forbiddenStates: ["Repeated digit in row/column or cage arithmetic mismatch."], heuristics: [DeductionHeuristic(name: "Single-Cell Freebies", description: "Fill 1-cell cages first; digits may repeat inside a cage if in different rows/columns.")]),
            GameRulesSpec(puzzleID: "futoshiki", name: "Futoshiki", gridSetup: "NxN grid with > / < inequality signs between neighbors.", winConditions: ["Latin-square uniqueness plus all > / < inequalities."], forbiddenStates: ["Repeated digit in row/col or violated inequality."], heuristics: [DeductionHeuristic(name: "Inequality Chain Propagation", description: "1 cannot sit on the '>' side; N cannot sit on the '<' side.")]),
            GameRulesSpec(puzzleID: "skyscrapers", name: "Skyscrapers", gridSetup: "NxN grid with edge building visibility clues.", winConditions: ["Latin-square uniqueness plus exact visible building counts."], forbiddenStates: ["Visibility count mismatch or row/col repeat."], heuristics: [DeductionHeuristic(name: "Clue 1 & Clue N Anchors", description: "Clue 1 forces N adjacent; clue N forces 1..N ascending.")]),
            GameRulesSpec(puzzleID: "nonograms", name: "Nonograms (Picross)", gridSetup: "RxC grid with ordered run-length clues.", winConditions: ["Every row/col shaded run sequence matches its clues."], forbiddenStates: ["Run-length mismatch."], heuristics: [DeductionHeuristic(name: "Overlap (Mercury) Rule", description: "For clue k > N/2, the middle 2k - N cells are always shaded.")]),
            GameRulesSpec(puzzleID: "slitherlink", name: "Slitherlink", gridSetup: "Dot lattice with cell edge clues 0-3.", winConditions: ["Single continuous non-crossing closed loop matching all cell clues."], forbiddenStates: ["Branching vertex (degree != 0,2) or disconnected loops."], heuristics: [DeductionHeuristic(name: "Zero & Corner 3 Patterns", description: "0 eliminates all 4 edges; corner 3 forces both outer corner edges.")]),
            GameRulesSpec(puzzleID: "nurikabe", name: "Nurikabe", gridSetup: "RxC grid with numbered island cells.", winConditions: ["Each number k forms an island of area k; sea is one connected region with no 2x2 blocks."], forbiddenStates: ["2x2 shaded sea block or disconnected sea."], heuristics: [DeductionHeuristic(name: "Island-1 Surround & 2x2 Avoidance", description: "Surround 1s with sea immediately and leave 4th cell of potential 2x2 sea unshaded.")]),
            GameRulesSpec(puzzleID: "hashi", name: "Hashi (Bridges)", gridSetup: "Grid of numbered islands (1-8).", winConditions: ["1-2 orthogonal non-crossing bridges per pair; total matches island number; single connected graph."], forbiddenStates: ["Crossing bridges or disconnected subgraphs."], heuristics: [DeductionHeuristic(name: "Capacity Saturation", description: "Corner 4s, edge 6s, and interior 8s saturate all available directions with 2 bridges.")]),
            GameRulesSpec(puzzleID: "sudoku_x", name: "Sudoku X", gridSetup: "9x9 Sudoku with main diagonals.", winConditions: ["Standard 9x9 Sudoku plus 1-9 on both main diagonals."], forbiddenStates: ["Repeat on row, col, box, or diagonal."], heuristics: [DeductionHeuristic(name: "Diagonal Intersection", description: "Center cell (4,4) constrains both diagonals simultaneously.")]),
            GameRulesSpec(puzzleID: "windoku", name: "Windoku (Hyper)", gridSetup: "9x9 Sudoku with four shaded interior 3x3 windows at rows/cols 2-4 and 6-8.", winConditions: ["Standard 9x9 Sudoku plus 1-9 without repeats in each of the 4 shaded windows."], forbiddenStates: ["Repeat in any row, col, box, or shaded 3x3 window."], heuristics: [DeductionHeuristic(name: "Window Slice Overlap", description: "Compare a row or band intersection with a shaded window to force hidden singles in the remaining 3 cells.")]),
            GameRulesSpec(puzzleID: "anti_knight_sudoku", name: "Anti-Knight Sudoku", gridSetup: "9x9 Sudoku with chess knight-move exclusion.", winConditions: ["Standard 9x9 Sudoku plus no matching digits a knight's move ((±1,±2) or (±2,±1)) apart."], forbiddenStates: ["Repeat in row, col, box, or any chess knight's jump."], heuristics: [DeductionHeuristic(name: "Knight Ring Elimination", description: "A placed digit eliminates up to 8 extra knight-jump cells across adjacent 3x3 boxes.")]),
            GameRulesSpec(puzzleID: "even_odd_sudoku", name: "Even-Odd Sudoku", gridSetup: "9x9 Sudoku with Even (E) and Odd (O) parity-shaded cells.", winConditions: ["Standard 9x9 Sudoku plus E cells hold even digits (2,4,6,8) and O cells hold odd digits (1,3,5,7,9)."], forbiddenStates: ["Repeat in row, col, box, or parity mismatch on shaded cells."], heuristics: [DeductionHeuristic(name: "Parity Count Split", description: "Every house has exactly 4 even digits and 5 odd digits; marking 4 evens forces all remaining cells in that house odd.")]),
            GameRulesSpec(puzzleID: "jigsaw_sudoku", name: "Jigsaw Sudoku", gridSetup: "9x9 grid with 9 irregular polyomino regions.", winConditions: ["1-9 in every row, col, and irregular region."], forbiddenStates: ["Repeat in row, col, or region."], heuristics: [DeductionHeuristic(name: "Law of Leftovers", description: "Compare k rows against covered regions to equate protruding and excluded cells.")]),
            GameRulesSpec(puzzleID: "samurai_sudoku", name: "Samurai Sudoku", gridSetup: "Five overlapping 9x9 grids.", winConditions: ["All five grids satisfy standard Sudoku rules."], forbiddenStates: ["Conflict in any grid or shared corner box."], heuristics: [DeductionHeuristic(name: "Cross-Grid Box Propagation", description: "Propagate digits through shared corner 3x3 boxes.")]),
            GameRulesSpec(puzzleID: "nyt_pips", name: "NYT Pips", gridSetup: "Daily domino/pip region grid.", winConditions: ["All dominoes satisfy region pip constraints."], forbiddenStates: ["Duplicate domino or region constraint violation."], heuristics: [DeductionHeuristic(name: "Extreme Sum Regions", description: "Anchor 0-sum or double-6 regions first.")]),
            GameRulesSpec(puzzleID: "clues_by_sam", name: "Clues by Sam", gridSetup: "Compact daily character deduction grid.", winConditions: ["All cells deduced without guessing."], forbiddenStates: ["Contradiction with revealed clues."], heuristics: [DeductionHeuristic(name: "Neighborhood Parity", description: "Resolve definitive row/neighbor counts before conditional chains.")]),
            GameRulesSpec(puzzleID: "colorku", name: "Colorku", gridSetup: "Physical 9x9 9-color marble Sudoku.", winConditions: ["All 9 colors once per row, col, and box."], forbiddenStates: ["Repeated color in any house."], heuristics: [DeductionHeuristic(name: "Color-to-Digit Mapping", description: "Apply standard Sudoku hidden singles visually by color.")]),
            GameRulesSpec(puzzleID: "tiwanaku", name: "Tiwanaku", gridSetup: "Tabletop terrain & number-grid deduction.", winConditions: ["Deduce terrain and crop numbers 1-5 without adjacent repeats."], forbiddenStates: ["Adjacent identical numbers in a region."], heuristics: [DeductionHeuristic(name: "Region Size Bounds", description: "A terrain region of size k contains digits 1..k.")]),
            GameRulesSpec(puzzleID: "rondoku", name: "Rondoku", gridSetup: "Concentric ring-based number grid.", winConditions: ["Each ring, sector, and arc has valid non-repeating digits."], forbiddenStates: ["Repeat in ring, sector, or arc."], heuristics: [DeductionHeuristic(name: "Radial Sector Cross-Checking", description: "Track wrap-around ring continuities across sectors.")]),
        ]
        return Dictionary(uniqueKeysWithValues: specs.map { ($0.puzzleID, $0) })
    }()
}

public extension GameRulesSpec {
    func pieces(for entry: PuzzleEntry) -> [String] {
        switch entry.id {
        case "nonograms":
            return ["Shaded fill cells (■), Crossed empty markers (✕), and row/column run-length clues."]
        case "slitherlink":
            return ["Toggleable horizontal & vertical loop edges around numbered clue cells (0–3)."]
        case "nurikabe":
            return ["Shaded ocean cells (■), unshaded island dots (•), and numbered island-size clues."]
        case "hashi":
            return ["Numbered island nodes (1–8) and orthogonal single/double bridges."]
        case "nyt_pips":
            return ["Domino pip tiles (0–6) placed across sum/parity region cages."]
        case "colorku":
            return ["9 distinct color marbles mapped 1-to-1 to digits 1–9."]
        default:
            return [
                "Digits 1–N matching the grid size (\(entry.typicalGridSizes.joined(separator: " / "))).",
                "Fixed starter givens (locked) and optional pencil-mark candidate notes."
            ]
        }
    }

    var lossRules: [String] {
        [
            "Win: Satisfy every row, column, region, and constraint with zero empty cells (\(winConditions.joined(separator: " "))).",
            "Loss / Mistake Limit: Exceeding the match mistake or hint limit (5 mistakes or 5 hints in strict mode) ends the attempt; use Undo and Notes freely."
        ]
    }
}
