import Foundation

public enum RoomGameID: String, CaseIterable, Codable, Identifiable, Sendable {
    case chineseCheckers = "chinese_checkers"
    case ludo = "ludo"
    case snakesAndLadders = "snakes_and_ladders"
    case nineMensMorris = "nine_mens_morris"
    case halma = "halma"
    case mancala = "mancala"
    case reversi = "reversi"
    case fourInARow = "four_in_a_row"
    case dotsAndBoxes = "dots_and_boxes"
    case checkers = "checkers"
    case backgammon = "backgammon"
    case foxAndGeese = "fox_and_geese"

    public var id: String { rawValue }
}

public enum RoomTopology: String, CaseIterable, Codable, Identifiable, Sendable {
    case syncedMirror = "Synced Mirror Board"
    case centerTable = "Center-Table + Controller"
    case passAndPlay = "Pass & Play"
    case vsAI = "Vs AI"

    public var id: String { rawValue }
}

public enum RoomBoardTheme: String, CaseIterable, Codable, Identifiable, Sendable {
    case beechwood = "Warm Beechwood"
    case slateMarble = "Slate Marble"
    case midnightFelt = "Midnight Felt"

    public var id: String { rawValue }
}

public struct RoomPlayerSeat: Codable, Identifiable, Equatable, Sendable {
    public let seatIndex: Int
    public var name: String
    public var colorHex: String
    public var isAI: Bool
    public var isLocal: Bool

    public var id: Int { seatIndex }

    public init(seatIndex: Int, name: String, colorHex: String, isAI: Bool = false, isLocal: Bool = true) {
        self.seatIndex = seatIndex
        self.name = name
        self.colorHex = colorHex
        self.isAI = isAI
        self.isLocal = isLocal
    }
}

public struct RoomMove: Codable, Equatable, Sendable {
    public let seat: Int
    public let from: Int?
    public let to: Int?
    public let diceRoll: Int?
    public let edgeKey: String?
    public let sequence: UInt64

    public init(seat: Int, from: Int? = nil, to: Int? = nil, diceRoll: Int? = nil, edgeKey: String? = nil, sequence: UInt64 = 0) {
        self.seat = seat
        self.from = from
        self.to = to
        self.diceRoll = diceRoll
        self.edgeKey = edgeKey
        self.sequence = sequence
    }
}

public struct RoomStateSnapshot: Codable, Equatable, Sendable {
    public var gameID: RoomGameID
    public var seed: UInt64
    public var seatCount: Int
    public var currentSeat: Int
    public var turnSequence: UInt64
    public var winnerSeat: Int?
    public var statusMessage: String
    public var lastDice: [Int]
    public var boardCells: [Int]
    public var extraData: [String: Int]
    public var edgeOwners: [String: Int]
    public var isDraw: Bool

    public init(
        gameID: RoomGameID,
        seed: UInt64,
        seatCount: Int,
        currentSeat: Int,
        turnSequence: UInt64,
        winnerSeat: Int?,
        isDraw: Bool = false,
        statusMessage: String,
        lastDice: [Int],
        boardCells: [Int],
        extraData: [String: Int],
        edgeOwners: [String: Int]
    ) {
        self.gameID = gameID
        self.seed = seed
        self.seatCount = seatCount
        self.currentSeat = currentSeat
        self.turnSequence = turnSequence
        self.winnerSeat = winnerSeat
        self.isDraw = isDraw
        self.statusMessage = statusMessage
        self.lastDice = lastDice
        self.boardCells = boardCells
        self.extraData = extraData
        self.edgeOwners = edgeOwners
    }

    public var isFinished: Bool { winnerSeat != nil || isDraw }

    /// Stable non-cryptographic fingerprint for comparing complete, versioned snapshots.
    public var stateHash: String {
        var hash: UInt64 = 14695981039346656037
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        var data = Data("RoomStateSnapshot/v2\0".utf8)
        guard let encoded = try? encoder.encode(self) else { return "unavailable" }
        data.append(encoded)
        for byte in data {
            hash ^= UInt64(byte)
            hash = hash &* 1099511628211
        }
        return String(format: "%016llx", hash)
    }
}

public struct RoomGameMetadata: Identifiable, Sendable {
    public let id: RoomGameID
    public let title: String
    public let subtitle: String
    public let origin: String
    public let minPlayers: Int
    public let maxPlayers: Int
    public let tileAssetName: String
    public let pieces: [String]
    public let boardSetup: String
    public let howToPlaySteps: [String]
    public let strategies: [String]
    public let winCondition: String
    public let lossAndDrawRules: [String]

    public init(
        id: RoomGameID,
        title: String,
        subtitle: String,
        origin: String,
        minPlayers: Int,
        maxPlayers: Int,
        tileAssetName: String,
        pieces: [String] = [],
        boardSetup: String = "",
        howToPlaySteps: [String],
        strategies: [String],
        winCondition: String,
        lossAndDrawRules: [String] = []
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.origin = origin
        self.minPlayers = minPlayers
        self.maxPlayers = maxPlayers
        self.tileAssetName = tileAssetName
        self.pieces = pieces
        self.boardSetup = boardSetup
        self.howToPlaySteps = howToPlaySteps
        self.strategies = strategies
        self.winCondition = winCondition
        self.lossAndDrawRules = lossAndDrawRules
    }
}

public enum RoomGameCatalog {
    public static let seatColors: [String] = [
        "#D9383A", // Crimson
        "#2563EB", // Cobalt
        "#16A34A", // Emerald
        "#D97706", // Amber
        "#7C3AED", // Plum
        "#0F766E"  // Deep Teal
    ]

    public static let seatNames: [String] = [
        "Crimson", "Cobalt", "Emerald", "Amber", "Plum", "Teal"
    ]

    public static func metadata(for id: RoomGameID) -> RoomGameMetadata {
        allGames.first { $0.id == id } ?? allGames[0]
    }

    public static let allGames: [RoomGameMetadata] = [
        RoomGameMetadata(
            id: .chineseCheckers,
            title: "Chinese Checkers",
            subtitle: "6-Pointed Star Hex Hop Race",
            origin: "Sternhalma (1892, Germany) — Public Domain",
            minPlayers: 2,
            maxPlayers: 6,
            tileAssetName: "Tile_chinese_checkers",
            pieces: [
                "10 colored marbles per player (20–60 total depending on 2–6 player seat count).",
                "No dice or cards — pure deterministic spatial hopping."
            ],
            boardSetup: "121-cell 6-pointed hexagram star board. Each player places all 10 marbles in their starting outer triangle facing directly across the center hexagon toward their target triangle.",
            howToPlaySteps: [
                "Seat 1 (Crimson) opens; turns proceed clockwise around active seats.",
                "Select one of your marbles by tapping it on the star grid.",
                "Step 1 space to any adjacent empty hex cell, OR hop over a single adjacent marble (yours or an opponent's) into the empty cell directly beyond it.",
                "Chain multiple hops in a single turn as long as each hop jumps over 1 marble into an empty landing cell.",
                "Hops never capture or remove marbles — all pieces remain on the board."
            ],
            strategies: [
                "Build central 'ladder' bridges so rear marbles can chain-hop 4 to 6 spaces in one turn.",
                "Advance your back-row marbles early so none get stranded far behind.",
                "Block opponent hop lanes in the center star without trapping your own pieces."
            ],
            winCondition: "First player to move all 10 marbles into the opposite star triangle wins.",
            lossAndDrawRules: [
                "Loss: Any other player fills their target triangle before you do.",
                "Hint Forfeit: Using all 5 Coach Hints in a match ends the match as a loss."
            ]
        ),
        RoomGameMetadata(
            id: .ludo,
            title: "Ludo",
            subtitle: "Cross-and-Circle Dice Race",
            origin: "Derived from ancient Indian Pachisi — Public Domain",
            minPlayers: 2,
            maxPlayers: 4,
            tileAssetName: "Tile_ludo",
            pieces: [
                "4 colored tokens per player (up to 16 tokens total).",
                "1 six-sided die (1–6)."
            ],
            boardSetup: "52-square cruciform outer track with 4 corner yards, 8 safe star squares, and four 6-step colored home columns leading to the center sanctuary. All 4 tokens begin inside each player's corner yard.",
            howToPlaySteps: [
                "Tap Roll Die to cast 1–6 on your turn.",
                "Roll a 6 to deploy a token from your corner yard onto your colored entry square (and earn a bonus roll).",
                "Tap any active token to advance it clockwise by the rolled pip count.",
                "Landing on a single opponent token on an unmarked square captures it back to its yard and grants a bonus roll.",
                "Enter your colored home column and reach the center triangle by exact count."
            ],
            strategies: [
                "Keep tokens on safe star squares whenever possible.",
                "Spread 2 active tokens to create capture threats while keeping one safe near home.",
                "Use exact rolls to enter the home column safely away from chasers."
            ],
            winCondition: "First player to bring all 4 tokens into the center home triangle wins.",
            lossAndDrawRules: [
                "Loss: An opponent finishes all 4 tokens first, or you forfeit by exhausting all 5 Coach Hints.",
                "No-Move Turn: If no token can legally move or deploy, the turn automatically passes."
            ]
        ),
        RoomGameMetadata(
            id: .snakesAndLadders,
            title: "Snakes & Ladders",
            subtitle: "10×10 Climb & Chute Race",
            origin: "Traditional Indian Moksha Patam — Public Domain",
            minPlayers: 2,
            maxPlayers: 6,
            tileAssetName: "Tile_snakes_and_ladders",
            pieces: [
                "1 player token per seat (2–6 tokens).",
                "1 six-sided die (1–6)."
            ],
            boardSetup: "10×10 boustrophedon (zig-zag) grid numbered 1 to 100 with fixed virtue ladders (climbing up) and snake chutes (sliding down). All players start off-board at position 0.",
            howToPlaySteps: [
                "Roll the 6-sided die when your seat is active.",
                "Your token advances square-by-square along the 1–100 zig-zag path.",
                "Landing at the bottom of a ladder immediately climbs you to its top square.",
                "Landing on a snake's head immediately slides you down to its tail square.",
                "Near square 100, rolls that overshoot 100 hold your token in place until an exact roll lands on 100."
            ],
            strategies: [
                "Pure luck & social suspense — great for Center-Table + Controller mode.",
                "Track the exact roll needed to hit square 100 without overshooting.",
                "Use P2P synchronized rolls so every phone sees the climb/slide animation together."
            ],
            winCondition: "First player to reach square 100 on an exact roll wins.",
            lossAndDrawRules: [
                "Loss: Any rival reaches square 100 first, or you use all 5 Coach Hints.",
                "Overshoot Rule: Rolling past 100 keeps your token on its current square and passes the turn."
            ]
        ),
        RoomGameMetadata(
            id: .nineMensMorris,
            title: "Nine Men's Morris",
            subtitle: "3-Ring Mill & Capture",
            origin: "Roman & Medieval Europe (Mills / Navakankari) — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_nine_mens_morris",
            pieces: [
                "9 Crimson pieces (Seat 1) and 9 Cobalt pieces (Seat 2)."
            ],
            boardSetup: "24-intersection 3-concentric-square board connected by 4 radial cross-lines. All 24 intersections begin empty with 9 pieces in each player's reserve.",
            howToPlaySteps: [
                "Phase 1 (Drop): Alternate placing 1 piece from your reserve onto any empty intersection until all 18 pieces are placed.",
                "Phase 2 (Slide): Alternate sliding 1 of your board pieces along a drawn line to an adjacent empty intersection.",
                "Phase 3 (Flying): When reduced to exactly 3 pieces, your pieces may jump to any empty intersection.",
                "Forming a Mill (3-in-a-row along a line) lets you remove 1 opponent piece (non-mill pieces must be chosen first if any exist)."
            ],
            strategies: [
                "Control the 4 middle-ring cross intersections early for maximum mobility.",
                "Set up a 'double mill' shuttle where one piece toggles between two mills every turn.",
                "Block opponent 2-in-a-row threats before completing your own non-urgent lines."
            ],
            winCondition: "Reduce your opponent to 2 pieces or leave them with no legal moves.",
            lossAndDrawRules: [
                "Loss: You are reduced to 2 pieces, immobilized with no legal slide/fly move, or exhaust all 5 Coach Hints.",
                "Draw: Repeating identical board positions without captures resolves cleanly via rematch."
            ]
        ),
        RoomGameMetadata(
            id: .halma,
            title: "Halma",
            subtitle: "10×10 Corner-to-Corner Hop",
            origin: "George Howard Monks (1883) — Public Domain",
            minPlayers: 2,
            maxPlayers: 4,
            tileAssetName: "Tile_halma",
            pieces: [
                "10 pieces per player on the 10×10 grid (20–40 pieces total)."
            ],
            boardSetup: "10×10 square grid. Each player starts with 10 pieces packed into their corner triangular camp, aiming for the diagonally opposite corner camp.",
            howToPlaySteps: [
                "Select one of your pieces on your turn.",
                "Move 1 square orthogonally or diagonally into any adjacent empty square, OR hop over an adjacent piece into the empty square immediately beyond.",
                "Chain multiple orthogonal/diagonal hops in a single turn over any pieces.",
                "Hops never capture pieces; all pieces remain in play."
            ],
            strategies: [
                "Create diagonal stepping-stone pairs across the center of the board.",
                "Move your back-corner pieces early so they don't lag behind.",
                "Occupy key entry squares of the target camp to slow your rival."
            ],
            winCondition: "First player to fill the opposite corner camp with all of their pieces wins.",
            lossAndDrawRules: [
                "Loss: Another player fills their opposite camp before you do, or you exhaust all 5 Coach Hints.",
                "No-Capture Rule: Pieces are never removed from the board."
            ]
        ),
        RoomGameMetadata(
            id: .mancala,
            title: "Mancala (Kalah)",
            subtitle: "Pit Sowing & Store Capture",
            origin: "Ancient African & Asian Count-and-Capture — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_mancala",
            pieces: [
                "48 seeds total (4 seeds in each of the 12 small pits at start)."
            ],
            boardSetup: "Two rows of 6 pits (your 6 bottom pits and opponent's 6 top pits) flanked by 2 large scoring Stores (your Store is on the right). Both Stores start at 0.",
            howToPlaySteps: [
                "Tap any non-empty pit on your side to pick up all its seeds.",
                "Sow seeds counter-clockwise, dropping 1 seed into each subsequent pit and your own Store (skipping your opponent's Store).",
                "If your last seed lands in your own Store, take an immediate bonus turn.",
                "If your last seed lands in an empty pit on your side and the opposite pit has seeds, capture both into your Store.",
                "When all 6 pits on either side become empty, the game ends and the other side sweeps their remaining pits into their Store."
            ],
            strategies: [
                "Open with the pit 4 steps from your Store to score an immediate extra turn.",
                "Keep a low-count pit empty to threaten high-value opposite-pit captures.",
                "Starve your opponent when ahead so remaining seeds sweep into your Store."
            ],
            winCondition: "When one side's 6 pits are empty, the other player collects their remaining seeds; highest Store total wins.",
            lossAndDrawRules: [
                "Loss: Your Store has fewer seeds at game end, or you exhaust all 5 Coach Hints.",
                "Draw: Equal 24–24 Store totals are recorded as a draw."
            ]
        ),
        RoomGameMetadata(
            id: .reversi,
            title: "Reversi",
            subtitle: "8×8 Outflank Disk Flip",
            origin: "Lewis Waterman & John Mollett (1883) — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_reversi",
            pieces: [
                "64 two-sided disks (Crimson vs. Cobalt) shared across the board."
            ],
            boardSetup: "8×8 grid starting with 4 disks in the center 2×2 squares in a diagonal cross pattern (2 Crimson, 2 Cobalt). Remaining 60 squares begin empty.",
            howToPlaySteps: [
                "Tap any highlighted legal square that brackets one or more opponent disks in a straight line (row, column, or diagonal).",
                "Your placed disk flips every bracketed opponent disk between it and your existing disk to your color.",
                "If you have no legal bracketing move, your turn automatically passes to your opponent.",
                "Play ends when the board is full or neither player has a legal move."
            ],
            strategies: [
                "Corners can never be flipped — prioritize securing corners and stable edges.",
                "Avoid X-squares (diagonally adjacent to corners) unless you already hold the corner.",
                "Play 'quietly' early (flipping fewer disks) to limit your opponent's legal moves."
            ],
            winCondition: "Player with the most disks on the board when neither player can move wins.",
            lossAndDrawRules: [
                "Loss: You finish with fewer disks than your opponent, or exhaust all 5 Coach Hints.",
                "Draw: Equal disk counts (e.g., 32–32) are recorded as a draw."
            ]
        ),
        RoomGameMetadata(
            id: .fourInARow,
            title: "Four-in-a-Row",
            subtitle: "7×6 Gravity Drop Grid",
            origin: "Traditional Captain's Mistress — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_four_in_a_row",
            pieces: [
                "21 Crimson tokens and 21 Cobalt tokens (42 total)."
            ],
            boardSetup: "Vertical 7-column × 6-row gravity grid starting completely empty.",
            howToPlaySteps: [
                "Tap any column (1–7) that still has at least one empty top cell.",
                "Your token drops straight down to the lowest unoccupied row in that column.",
                "Alternate turns trying to connect 4 tokens in a row horizontally, vertically, or diagonally while blocking your rival."
            ],
            strategies: [
                "Control the center column (Column 4) — every horizontal 4 passes through it.",
                "Build '7-trap' double threats where two winning squares sit on different rows.",
                "Pay attention to odd/even row parity so your threats land on your turn."
            ],
            winCondition: "First player to align 4 of their tokens horizontally, vertically, or diagonally wins.",
            lossAndDrawRules: [
                "Loss: Your opponent completes a 4-in-a-row line first, or you exhaust all 5 Coach Hints.",
                "Draw: All 42 cells are filled with no 4-in-a-row line."
            ]
        ),
        RoomGameMetadata(
            id: .dotsAndBoxes,
            title: "Dots & Boxes",
            subtitle: "Edge-Drawing Box Capture",
            origin: "Édouard Lucas (1889) — Public Domain",
            minPlayers: 2,
            maxPlayers: 4,
            tileAssetName: "Tile_dots_and_boxes",
            pieces: [
                "40 drawable edges (horizontal & vertical) forming 16 claimable 1×1 boxes."
            ],
            boardSetup: "5×5 dot lattice (4×4 grid of boxes) with all 40 edges unclaimed and all 16 boxes open.",
            howToPlaySteps: [
                "Tap any unclaimed horizontal or vertical edge between two adjacent dots.",
                "If your edge completes the 4th side of a 1×1 box, you claim that box (+1 point) and immediately take a bonus turn.",
                "Completing two boxes with one shared edge claims both boxes and still grants a bonus turn.",
                "Play continues until all 40 edges are claimed."
            ],
            strategies: [
                "Avoid drawing the 3rd side of any box early, or your opponent will claim it.",
                "Count long chains of 3-sided boxes before opening one.",
                "Use the 'double-cross' sacrifice (leave 2 boxes at the end of a chain) to keep control of the next chain."
            ],
            winCondition: "Player who captures the most boxes when all edges are filled wins.",
            lossAndDrawRules: [
                "Loss: Another player claims more boxes than you when all 16 boxes are filled, or you exhaust all 5 Coach Hints.",
                "Draw: Tied top box counts are recorded as a draw."
            ]
        ),
        RoomGameMetadata(
            id: .checkers,
            title: "Checkers (Draughts)",
            subtitle: "8×8 Diagonal Jump & King",
            origin: "Traditional Draughts — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_checkers",
            pieces: [
                "12 Crimson checkers (Seat 1) and 12 Cobalt checkers (Seat 2); promoted pieces become Kings."
            ],
            boardSetup: "8×8 checkerboard using only the 32 dark squares. Each player places 12 pieces on the first 3 rows of dark squares on their side, leaving the middle 2 rows empty.",
            howToPlaySteps: [
                "Tap one of your pieces, then tap a diagonally forward empty dark square to step 1 space.",
                "Jump diagonally over an adjacent opponent piece into an empty square beyond to capture and remove it.",
                "Chain multiple jumps in one turn if another capture is available from the landing square.",
                "Reaching your opponent's back rank promotes your piece to a King, unlocking backward diagonal moves and jumps."
            ],
            strategies: [
                "Keep your back-row pieces anchored as long as possible to block opponent Kings.",
                "Control the center 4 squares with paired triangles that protect each other.",
                "Force 1-for-1 trades whenever you hold a piece advantage."
            ],
            winCondition: "Capture all opponent pieces or leave them with no legal moves.",
            lossAndDrawRules: [
                "Loss: All your pieces are captured, you are left with zero legal moves, or you exhaust all 5 Coach Hints."
            ]
        ),
        RoomGameMetadata(
            id: .backgammon,
            title: "Backgammon",
            subtitle: "24-Point Race & Bearing Off",
            origin: "Ancient Tables / Nard — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_backgammon",
            pieces: [
                "15 Crimson checkers and 15 Cobalt checkers.",
                "2 six-sided dice (doubles grant 4 moves of that die value)."
            ],
            boardSetup: "24 narrow triangular points divided into 4 quadrants plus a central Bar. Each player places 2 checkers on point 24, 5 on point 13, 3 on point 8, and 5 on point 6.",
            howToPlaySteps: [
                "Roll 2 dice at the start of your turn.",
                "If you have any checkers on the Bar, you must re-enter them into the opponent's home quadrant before moving other checkers.",
                "Tap a checker to advance it by one die value toward your home quadrant (points 1–6).",
                "You cannot land on a point occupied by 2 or more opponent checkers; landing on a single opponent checker ('blot') sends it to the Bar.",
                "Once all 15 of your checkers are inside your home quadrant, bear them off the board."
            ],
            strategies: [
                "Stack 2+ checkers on key points (especially your 5-point and bar-point) to build a prime blockade.",
                "Avoid leaving single exposed blots within 6 pips of opponent checkers.",
                "Switch to a pure race when ahead in pip count."
            ],
            winCondition: "First player to bear off all 15 checkers wins.",
            lossAndDrawRules: [
                "Loss: Your opponent bears off all 15 checkers first, or you exhaust all 5 Coach Hints.",
                "Blocked Turn: Unused dice that have no legal destination are forfeited."
            ]
        ),
        RoomGameMetadata(
            id: .foxAndGeese,
            title: "Fox & Geese",
            subtitle: "Asymmetric Cross-Board Hunt",
            origin: "Medieval Norse Halatafl — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_fox_and_geese",
            pieces: [
                "13 Geese (Seat 1) and 1 Fox (Seat 2)."
            ],
            boardSetup: "33-intersection cross-shaped board. The 13 Geese occupy the top/side ranks while the lone Fox starts on the center intersection.",
            howToPlaySteps: [
                "Seat 1 (Geese) moves 1 Goose per turn 1 step forward or sideways along a drawn line into an empty intersection.",
                "Seat 2 (Fox) moves 1 step in ANY connected direction, OR jumps over an adjacent Goose into an empty intersection beyond to capture it.",
                "The Fox can chain multiple captures in a single turn if available.",
                "Play alternates until the Fox is trapped or the Geese are too few to form a trap."
            ],
            strategies: [
                "Geese: March as a solid horizontal wall without leaving isolated gaps behind you.",
                "Fox: Probe the flanks to force a Goose out of formation and open multi-jump lanes.",
                "Geese: Herd the Fox into a 3-point arm of the cross where escape directions vanish."
            ],
            winCondition: "Geese win by leaving the Fox with zero legal moves; Fox wins by reducing Geese to 3 or fewer.",
            lossAndDrawRules: [
                "Geese Lose: Reduced to 3 or fewer Geese (insufficient to trap the Fox).",
                "Fox Loses: Surrounded with zero legal step or jump moves.",
                "Hint Forfeit: Exhausting all 5 Coach Hints ends the match as a loss."
            ]
        )
    ]
}
