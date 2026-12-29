import Foundation

public enum AccessTier: String, Sendable, Codable, CaseIterable {
    case free = "free"
    case paid = "paid"
}

public enum DifficultyLevel: String, Sendable, Codable, CaseIterable, Identifiable {
    case beginner = "beginner"
    case intermediate = "intermediate"
    case expert = "expert"

    public var id: String { rawValue }
    public var displayName: String { rawValue.capitalized }
}

public enum TactileCategory: String, Sendable, Codable, CaseIterable {
    case knotsAndRopes = "knots_and_ropes"
    case towersAndBlocks = "towers_and_blocks"
    case sortingAndState = "sorting_and_state"
    case gearsAndLocks = "gears_and_locks"

    public var displayName: String {
        switch self {
        case .knotsAndRopes: "Knots, Ropes & Planarity"
        case .towersAndBlocks: "Towers, Pegs & Sliding Blocks"
        case .sortingAndState: "Sorting, Pouring & State Grids"
        case .gearsAndLocks: "Gears, Mirrors & Mechanical Locks"
        }
    }
}

public struct TactilePuzzleEntry: Sendable, Identifiable, Hashable {
    public let id: String
    public let name: String
    public let category: TactileCategory
    public let tier: AccessTier
    public let parSummary: String
    public let description: String

    public init(id: String, name: String, category: TactileCategory, tier: AccessTier, parSummary: String, description: String) {
        self.id = id
        self.name = name
        self.category = category
        self.tier = tier
        self.parSummary = parSummary
        self.description = description
    }
}

public struct TactileRulesSpec: Sendable {
    public let puzzleID: String
    public let name: String
    public let setup: String
    public let winConditions: [String]
    public let forbiddenMoves: [String]
    public let strategyTip: String
}

public struct TactileCatalog: Sendable {
    public static let shared = TactileCatalog()

    public let entries: [TactilePuzzleEntry]
    private let entriesByID: [String: TactilePuzzleEntry]
    private let rulesByID: [String: TactileRulesSpec]

    public init(entries: [TactilePuzzleEntry] = TactileCatalog.defaultEntries) {
        self.entries = entries
        self.entriesByID = Dictionary(uniqueKeysWithValues: entries.map { ($0.id, $0) })
        self.rulesByID = Dictionary(uniqueKeysWithValues: TactileCatalog.defaultRules.map { ($0.puzzleID, $0) })
    }

    public func entry(for id: String) -> TactilePuzzleEntry? { entriesByID[id] }
    public func rules(for id: String) -> TactileRulesSpec? { rulesByID[id] }
}

public extension TactileCatalog {
    static let defaultEntries: [TactilePuzzleEntry] = [
        // 1. Knots, Ropes & Planarity (5)
        TactilePuzzleEntry(id: "untangle_planarity", name: "Untangle (Planarity)", category: .knotsAndRopes, tier: .free, parSummary: "0 Crossings", description: "Drag graph vertices in 2D space until zero rope segments cross."),
        TactilePuzzleEntry(id: "knot_rope_unlink", name: "Knot & Rope Unlink", category: .knotsAndRopes, tier: .free, parSummary: "Reidemeister", description: "Flip over/under rope crossings to unlink intertwined loops cleanly."),
        TactilePuzzleEntry(id: "chinese_rings", name: "Chinese Rings (Baguenaudier)", category: .knotsAndRopes, tier: .paid, parSummary: "Gray Code", description: "Release all linked rings from the shuttle bar following binary ring parity."),
        TactilePuzzleEntry(id: "wire_loop_maze", name: "Wire-Loop Maze", category: .knotsAndRopes, tier: .free, parSummary: "Gate Graph", description: "Thread the ring through twisted wire nodes without tripping locked gates."),
        TactilePuzzleEntry(id: "cats_cradle_weave", name: "Cat's Cradle Weave", category: .knotsAndRopes, tier: .paid, parSummary: "Topology", description: "Transfer pinned string vertices to match the target planar weave."),

        // 2. Towers, Pegs & Sliding Blocks (5)
        TactilePuzzleEntry(id: "tower_of_hanoi", name: "Tower of Hanoi", category: .towersAndBlocks, tier: .free, parSummary: "2^N - 1 Moves", description: "Transfer graduated discs from Peg A to Peg C without placing larger over smaller."),
        TactilePuzzleEntry(id: "reves_puzzle_4peg", name: "Reve's Puzzle (4-Peg)", category: .towersAndBlocks, tier: .paid, parSummary: "Frame-Stewart", description: "Optimal 4-peg recursive disc transfer using intermediate staging pegs."),
        TactilePuzzleEntry(id: "peg_solitaire", name: "Peg Solitaire", category: .towersAndBlocks, tier: .free, parSummary: "1 Peg Left", description: "Jump pegs orthogonally over neighbors to clear the board down to a single peg."),
        TactilePuzzleEntry(id: "klotski_sliding_block", name: "Klotski (Huarong Dao)", category: .towersAndBlocks, tier: .paid, parSummary: "2×2 Exit", description: "Slide interlocked blocks inside the tray so the 2×2 hero block reaches the bottom exit."),
        TactilePuzzleEntry(id: "rush_hour_blocks", name: "Rush Hour", category: .towersAndBlocks, tier: .free, parSummary: "Clear Lane", description: "Slide lane-locked vehicles forward and back to clear the red car's exit path."),

        // 3. Sorting, Pouring & State Grids (5)
        TactilePuzzleEntry(id: "water_sort_tubes", name: "Water Sort", category: .sortingAndState, tier: .free, parSummary: "Pure Tubes", description: "Pour layered colors between tubes until each filled tube holds one pure color."),
        TactilePuzzleEntry(id: "fifteen_puzzle", name: "15-Puzzle", category: .sortingAndState, tier: .free, parSummary: "Ordered Grid", description: "Slide numbered tiles into the blank slot until sorted in ascending order."),
        TactilePuzzleEntry(id: "lights_out_matrix", name: "Lights Out", category: .sortingAndState, tier: .free, parSummary: "All Dark", description: "Tap cells to toggle a cross (+) of lights until the entire matrix is dark."),
        TactilePuzzleEntry(id: "river_crossing_logic", name: "River Crossing", category: .sortingAndState, tier: .paid, parSummary: "Safe Ferry", description: "Ferry incompatible passengers across the river without leaving predators unattended."),
        TactilePuzzleEntry(id: "frog_leap_swap", name: "Frog Leap Swap", category: .sortingAndState, tier: .paid, parSummary: "2N+1 Pads", description: "Swap left and right frog teams via single slides or single jumps without backing up."),

        // 4. Gears, Mirrors & Mechanical Locks (5)
        TactilePuzzleEntry(id: "gear_train_lock", name: "Gear Train Lock", category: .gearsAndLocks, tier: .paid, parSummary: "Target RPM", description: "Rotate coupled gear dials to match target direction and tooth-ratio alignment."),
        TactilePuzzleEntry(id: "laser_mirror_grid", name: "Laser & Mirror", category: .gearsAndLocks, tier: .paid, parSummary: "Hit Sensors", description: "Rotate 45° mirrors on a grid to route the laser beam to every target sensor."),
        TactilePuzzleEntry(id: "pentomino_packing", name: "Tangram / Pentomino", category: .gearsAndLocks, tier: .paid, parSummary: "Exact Cover", description: "Place and rotate polyomino tiles to fill the target silhouette without overlap."),
        TactilePuzzleEntry(id: "knights_tour_board", name: "Knight's Tour", category: .gearsAndLocks, tier: .paid, parSummary: "Visit All", description: "Move a chess knight to visit every square on the board exactly once."),
        TactilePuzzleEntry(id: "cryptex_dial_lock", name: "Cryptex Dial Lock", category: .gearsAndLocks, tier: .paid, parSummary: "Align Code", description: "Turn coupled mechanical rings (each shifts neighbor gears) until all align on 0."),
    ]

    static let defaultRules: [TactileRulesSpec] = defaultEntries.map { e in
        switch e.id {
        case "tower_of_hanoi", "reves_puzzle_4peg":
            return TactileRulesSpec(puzzleID: e.id, name: e.name, setup: "Graduated discs stacked on Peg A.", winConditions: ["All discs stacked in order on the target peg."], forbiddenMoves: ["Placing a larger disc onto a smaller disc."], strategyTip: "Recursively move the top N-1 discs to an auxiliary peg first.")
        case "chinese_rings":
            return TactileRulesSpec(puzzleID: e.id, name: e.name, setup: "Linked rings mounted on a shuttle bar.", winConditions: ["Set all rings to OFF (0)."], forbiddenMoves: ["Toggling ring k unless k-1 is ON and 0..k-2 are OFF (ring 0 toggles anytime)."], strategyTip: "Follow Gray-code order from the rightmost toggleable ring.")
        case "water_sort_tubes":
            return TactileRulesSpec(puzzleID: e.id, name: e.name, setup: "Glass tubes containing layered color segments plus empty buffer tubes.", winConditions: ["Every non-empty tube holds 4 segments of a single color."], forbiddenMoves: ["Pouring onto a different top color or into a full tube."], strategyTip: "Keep one buffer tube empty to uncover trapped bottom colors.")
        case "lights_out_matrix":
            return TactileRulesSpec(puzzleID: e.id, name: e.name, setup: "Grid of illuminated and dark toggle switches.", winConditions: ["Turn every light OFF."], forbiddenMoves: ["Exceeding 5 invalid solver-check attempts."], strategyTip: "Chase lights row-by-row downward; each tap toggles itself and 4 orthogonal neighbors.")
        case "knights_tour_board":
            return TactileRulesSpec(puzzleID: e.id, name: e.name, setup: "Chessboard with knight starting on a corner square.", winConditions: ["Visit every square on the board exactly once."], forbiddenMoves: ["Non-knight moves or revisiting an already visited square."], strategyTip: "Use Warnsdorff's rule: always jump to the square with the fewest onward exits.")
        default:
            return TactileRulesSpec(puzzleID: e.id, name: e.name, setup: e.description, winConditions: ["Reach the target configuration (\(e.parSummary))."], forbiddenMoves: ["Violating physical or topological constraints (5 mistakes = Game Over)."], strategyTip: "Use AI Optimal Hint (up to 5/game) to inspect the next shortest-path step.")
        }
    }
}

public extension TactileRulesSpec {
    func pieces(for entry: TactilePuzzleEntry) -> [String] {
        switch entry.category {
        case .knotsAndRopes:
            return ["Interactive graph vertices, rope segments / linked rings, and crossing/gate markers."]
        case .towersAndBlocks:
            return ["Graduated discs & pegs, hero & blocker sliding blocks, or shuttle rings."]
        case .sortingAndState:
            return ["Layered color tubes, numbered tiles, frogs/river travelers, light switches, or Knight piece."]
        case .gearsAndLocks:
            return ["Coupled rotating dial rings (0..modulus-1), laser emitters, mirrors, and mechanical neighbor-offset gears."]
        }
    }

    func lossAndParRules(for entry: TactilePuzzleEntry) -> [String] {
        [
            "Win: \(winConditions.joined(separator: " "))",
            "Par Benchmark: Aim to solve within \(entry.parSummary) for optimal mastery.",
            "Loss: Committing 5 illegal/mistake actions or exhausting all 5 AI Optimal Hints ends the match as a loss."
        ]
    }
}
