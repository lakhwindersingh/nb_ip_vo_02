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
    case hnefatafl = "hnefatafl"
    case royalGameOfUr = "royal_game_of_ur"
    case senet = "senet"
    case fanorona = "fanorona"
    case surakarta = "surakarta"
    case konane = "konane"
    case seega = "seega"
    case goNine = "go_nine"
    case dominoes = "dominoes"
    case yacht = "yacht"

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
    case marble = "Marble"
    case sandalwood = "Sandalwood"
    case jade = "Jade"
    case editorialIvory = "Editorial Ivory"
    case midnightInk = "Midnight Ink"
    case espressoLinen = "Espresso Linen"
    case sageLibrary = "Sage Library"
    case obsidianSlate = "Obsidian Slate"
    case warmParchment = "Warm Parchment"
    case cyberGrid = "Cyber Grid"
    case frostedIce = "Frosted Ice"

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
        ),
        RoomGameMetadata(
            id: .hnefatafl,
            title: "Hnefatafl",
            subtitle: "11×11 Viking King's Table",
            origin: "Norse Tafl (400–1100 CE) — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_hnefatafl",
            pieces: [
                "Seat 1 (Attackers): 24 Crimson warriors arranged in 4 edge T-formations.",
                "Seat 2 (Defenders): 12 Cobalt guards + 1 Golden Viking King."
            ],
            boardSetup: "11×11 grid with 4 corner Throne squares and 1 center Throne (5 restricted squares where only the King may stop). King starts at center surrounded by 12 Defenders.",
            howToPlaySteps: [
                "Attackers (Seat 1) move first; every piece slides orthogonally any number of empty squares without jumping.",
                "Sandwich an opponent piece orthogonally between two of your pieces (or one piece + an empty Throne) to capture it.",
                "The King is captured only when surrounded on all 4 orthogonal sides by Attackers (or 3 Attackers + Center Throne).",
                "Defenders try to clear an unobstructed path for the King to reach any of the 4 corner Thrones."
            ],
            strategies: [
                "Defenders: Open a flank corridor early and threaten two different corner escapes simultaneously.",
                "Attackers: Build an unbroken outer cordon along rank/file 2 before tightening around the center.",
                "Watch for corner-throne custodian traps where an Attacker uses the empty corner as an anvil."
            ],
            winCondition: "Defenders win if the King reaches any corner Throne; Attackers win by capturing the King.",
            lossAndDrawRules: [
                "Defenders Lose: King is captured on 4 sides or Defenders have zero legal moves.",
                "Attackers Lose: King escapes to any of the 4 corner Thrones.",
                "Hint Forfeit: Exhausting all 5 Coach Hints ends the match as a loss."
            ]
        ),
        RoomGameMetadata(
            id: .royalGameOfUr,
            title: "Royal Game of Ur",
            subtitle: "20-Square Ancient Race",
            origin: "Mesopotamia (c. 2600 BCE) — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_royal_game_of_ur",
            pieces: [
                "7 Crimson tokens (Seat 1) and 7 Cobalt tokens (Seat 2).",
                "4 binary tetrahedral dice (scores 0 to 4)."
            ],
            boardSetup: "20-square asymmetric track: 4-square private entry lanes, 8-square shared central war spine, and 2-square private exit lanes with 5 Rosette safe/bonus squares.",
            howToPlaySteps: [
                "Tap Roll Dice to cast 4 tetrahedral dice (0–4). Rolling 0 passes your turn.",
                "Tap one of your tokens (or Deploy from reserve) to advance by exact dice count.",
                "Landing on an opponent token in the shared war lane sends it back to reserve—except on the central Rosette, which is safe.",
                "Landing on any Rosette grants an immediate bonus roll; bear off all 7 tokens by exact count."
            ],
            strategies: [
                "Camp on the central Rosette (square 8) to control the war lane safely.",
                "Keep a reserve token ready to deploy on a 4 to hit the entry Rosette for a free reroll.",
                "Avoid clustering tokens on consecutive war-lane squares where 2s and 3s are common."
            ],
            winCondition: "First player to bear off all 7 tokens past square 14 wins.",
            lossAndDrawRules: [
                "Loss: Your opponent bears off all 7 tokens first, or you exhaust all 5 Coach Hints.",
                "Zero Roll / Blocked: Rolling 0 or having no exact move passes the turn."
            ]
        ),
        RoomGameMetadata(
            id: .senet,
            title: "Senet",
            subtitle: "3×10 Egyptian Passage Race",
            origin: "Ancient Egypt (c. 3100 BCE) — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_senet",
            pieces: [
                "5 Crimson tokens (Seat 1) and 5 Cobalt tokens (Seat 2).",
                "4 binary throw-sticks (scores 1–5; 1, 4, 5 grant bonus roll)."
            ],
            boardSetup: "3×10 boustrophedon (zig-zag) track numbered 1–30. Tokens start alternating on squares 1–10. Square 15 is Rebirth, 26 is Happiness, and 27 is the House of Water.",
            howToPlaySteps: [
                "Tap Roll Dice to cast the 4 throw-sticks (1–5). Rolls of 1, 4, or 5 grant a bonus throw.",
                "Tap one of your tokens to advance it along squares 1→30.",
                "Landing on an unprotected single enemy token swaps its position with yours; 2+ adjacent friendly tokens are protected, and 3 form an impassable blockade.",
                "Landing on Square 27 (House of Water) sends your token back to Square 15 (Rebirth)."
            ],
            strategies: [
                "Pair your tokens on adjacent squares to protect them from swap-captures.",
                "Build a 3-token blockade ahead of rival tokens to trap them.",
                "Time your rolls near 26–30 so you leap cleanly over Square 27."
            ],
            winCondition: "First player to exit all 5 tokens past square 30 wins.",
            lossAndDrawRules: [
                "Loss: Opponent exits all 5 tokens first, or you exhaust all 5 Coach Hints.",
                "Backward Rule: If no forward move is legal, a legal backward step must be played if available."
            ]
        ),
        RoomGameMetadata(
            id: .fanorona,
            title: "Fanorona",
            subtitle: "9×5 Approach & Withdrawal",
            origin: "Madagascar (17th Century) — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_fanorona",
            pieces: [
                "22 Crimson stones (Seat 1) and 22 Cobalt stones (Seat 2)."
            ],
            boardSetup: "9×5 intersecting lattice (45 nodes) with strong (orthogonal + diagonal) and weak (orthogonal only) intersections. All nodes filled except center (2,4).",
            howToPlaySteps: [
                "Slide 1 piece along a drawn line to an adjacent empty node.",
                "Moving directly toward an enemy piece (Approach) or directly away from one (Withdrawal) captures that piece and all contiguous enemy pieces along that line.",
                "Captures are mandatory when available.",
                "Chain additional captures with the same piece by changing direction without revisiting a node."
            ],
            strategies: [
                "Favor strong intersections (even row+col) where 8 movement rays are available.",
                "Set up multi-direction zig-zag capture chains across the central ranks.",
                "Break up long contiguous lines of your own pieces so one rival move cannot sweep 4+ stones."
            ],
            winCondition: "Capture all 22 opponent stones or leave your opponent with no legal moves.",
            lossAndDrawRules: [
                "Loss: All your stones are captured, you have no legal move, or 5 Coach Hints are used.",
                "Draw: 40 consecutive non-capture plies resolve as a draw."
            ]
        ),
        RoomGameMetadata(
            id: .surakarta,
            title: "Surakarta",
            subtitle: "6×6 Corner-Loop Capture",
            origin: "Java, Indonesia — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_surakarta",
            pieces: [
                "12 Crimson pebbles (Seat 1) and 12 Cobalt pebbles (Seat 2)."
            ],
            boardSetup: "6×6 grid surrounded by 4 circular outer corner-loop tracks. Seat 1 occupies rows 1–2, Seat 2 occupies rows 5–6, center rows 3–4 empty.",
            howToPlaySteps: [
                "Non-Capturing Move: Select a piece and step 1 space in any of the 8 directions to an empty cell.",
                "Loop Capture: Slide orthogonally into an outer corner loop, travel around at least one corner loop over empty cells, and land on the first enemy piece on that ray to capture it.",
                "Highlighted green targets automatically show both 1-step moves and legal loop-capture targets."
            ],
            strategies: [
                "Control the inner loop lanes (rows/columns 2, 3, 4, 5) to threaten long-range loop captures.",
                "Keep edge pieces backed up so enemy loop attacks face immediate counter-captures.",
                "Double-loop captures can strike deep behind opponent lines."
            ],
            winCondition: "Capture all 12 opponent pieces (or hold more pieces after 30 non-capture plies).",
            lossAndDrawRules: [
                "Loss: Lose all 12 pieces, trail in piece count at 30 non-capture plies, or use 5 Coach Hints.",
                "Draw: Equal piece counts at 30 non-capture plies."
            ]
        ),
        RoomGameMetadata(
            id: .konane,
            title: "Konane",
            subtitle: "Hawaiian Jump-Only Checkers",
            origin: "Ancient Hawaii — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_konane",
            pieces: [
                "32 Black basalt stones (Seat 1) and 32 White coral stones (Seat 2)."
            ],
            boardSetup: "8×8 checkerboard filled with alternating Black and White stones. Two adjacent center stones are removed to open the board.",
            howToPlaySteps: [
                "Every turn must be an orthogonal jump over an adjacent enemy stone into an empty square immediately beyond it.",
                "The jumped enemy stone is captured and removed.",
                "After a jump, the same stone may continue chain-jumping orthogonally in a straight line if another enemy stone sits ahead.",
                "No non-jumping step moves exist."
            ],
            strategies: [
                "Create single-jump vs. double-jump parity traps where your opponent is forced to open a lane for you.",
                "Preserve isolated pairs on the flanks as guaranteed late-game extra moves.",
                "Avoid clearing all stones in your home quadrant early."
            ],
            winCondition: "Last player able to make a legal jump wins (opponent has zero legal jumps).",
            lossAndDrawRules: [
                "Loss: No legal orthogonal jump remains on your turn, or 5 Coach Hints are used."
            ]
        ),
        RoomGameMetadata(
            id: .seega,
            title: "Seega",
            subtitle: "5×5 Drop & Custodian Capture",
            origin: "Ancient Egypt & Nubia — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_seega",
            pieces: [
                "12 Crimson pieces (Seat 1) and 12 Cobalt pieces (Seat 2)."
            ],
            boardSetup: "5×5 grid starting empty with the center square (3,3) marked as a Safe Sanctuary. Players drop 24 pieces in Phase 1, leaving only the center empty.",
            howToPlaySteps: [
                "Phase 1 (Drop): Alternate placing 2 pieces per turn onto any empty non-center squares until 24 pieces are placed.",
                "Phase 2 (Slide): Seat 2 opens movement. Slide 1 piece 1 square orthogonally into an empty cell.",
                "Sandwiching an enemy piece orthogonally between two friendly pieces captures it (center square is immune).",
                "Captures grant an immediate bonus move with the same piece if another capture is available."
            ],
            strategies: [
                "In Phase 1, place flanking pairs around the center square to control opening slides.",
                "Use the center Safe Sanctuary as a staging shield before striking.",
                "Avoid stepping between two opposing pieces."
            ],
            winCondition: "Capture all opponent pieces or reduce your opponent to 1 piece.",
            lossAndDrawRules: [
                "Loss: Reduced to 1 or 0 pieces, or 5 Coach Hints are used.",
                "Draw: 30 consecutive non-capture plies."
            ]
        ),
        RoomGameMetadata(
            id: .goNine,
            title: "Go (9×9 Weiqi)",
            subtitle: "Territory & Liberty Capture",
            origin: "Ancient China (Weiqi) — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_go_nine",
            pieces: [
                "Black slate stones (Seat 1, plays first) and White clamshell stones (Seat 2, +6.5 komi)."
            ],
            boardSetup: "9×9 intersection board with 5 Star Points (hoshi), starting completely empty.",
            howToPlaySteps: [
                "Players alternate placing 1 stone on any empty intersection (or tapping Pass).",
                "Connected orthogonal groups share liberties (adjacent empty points). Reducing an enemy group to 0 liberties captures it.",
                "Suicide (placing with 0 liberties without capturing) and Simple Ko (immediately repeating the prior board) are illegal.",
                "Two consecutive passes end the match and compute area score (stones + surrounded territory + 6.5 komi for White)."
            ],
            strategies: [
                "Open near the 3rd or 4th line star points to balance corner territory and center influence.",
                "Connect weak stones into single groups with two distinct eyes so they cannot be captured.",
                "Watch Atari warnings (groups down to 1 liberty) before playing elsewhere."
            ],
            winCondition: "Higher Tromp-Taylor area score (stones + surrounded territory, +6.5 komi for White) after two consecutive passes wins.",
            lossAndDrawRules: [
                "Loss: Lower area score when both players pass, or 5 Coach Hints used."
            ]
        ),
        RoomGameMetadata(
            id: .dominoes,
            title: "Double-Six Dominoes",
            subtitle: "Hidden-Hand Chain & All Fives",
            origin: "Traditional Tabletop — Public Domain",
            minPlayers: 2,
            maxPlayers: 4,
            tileAssetName: "Tile_dominoes",
            pieces: [
                "28 ivory Double-Six domino tiles (0–0 through 6–6).",
                "Private handheld racks per player + shared Center-Table chain."
            ],
            boardSetup: "Each player is dealt 7 tiles (2P) or 5 tiles (3–4P) into their private rack; remaining tiles form the Boneyard.",
            howToPlaySteps: [
                "Seat 1 plays any opening tile (or highest double) to start the chain.",
                "Match either open Left or Right end of the chain with a tile sharing that pip count.",
                "If unable to play, tap Draw to pull from the Boneyard (or Pass if empty).",
                "Whenever the sum of both open ends is a multiple of 5, you score those points immediately (All Fives bonus)."
            ],
            strategies: [
                "Play high-pip doubles early so you aren't caught holding heavy pips if the board locks.",
                "Track which pip numbers are scarce on the table to force opponent passes.",
                "Aim open ends to sum to 5, 10, 15, or 20 for All Fives bonuses."
            ],
            winCondition: "First player to empty their rack ('Domino!') wins (or lowest remaining pip total if all players pass).",
            lossAndDrawRules: [
                "Loss: Another player empties their rack first, finishes with fewer pips on a blocked board, or 5 Coach Hints are used.",
                "Draw: Identical lowest pip totals on a locked board."
            ]
        ),
        RoomGameMetadata(
            id: .yacht,
            title: "Yacht (5-Dice Poker)",
            subtitle: "12-Round Hold & Category Scorer",
            origin: "Public Domain (1938 Precursor)",
            minPlayers: 2,
            maxPlayers: 6,
            tileAssetName: "Tile_yacht",
            pieces: [
                "5 six-sided carved ivory dice with Hold/Unlock toggles.",
                "12-category scorecard per player."
            ],
            boardSetup: "All 2–6 players start with 0 points and 12 open scoring categories (Ones–Sixes, Choice, 4-of-a-Kind, Full House, Little/Big Straight, Yacht).",
            howToPlaySteps: [
                "Tap Roll Dice to cast all 5 dice on your turn.",
                "Tap any dice to Hold (lock) them, then Roll Dice up to 2 more times (3 rolls max per turn).",
                "Tap any unused category on your scorecard to lock in its points and advance the turn.",
                "After 12 rounds per seat, the match ends automatically."
            ],
            strategies: [
                "Hold pairs/triples early for Full House, Four of a Kind, or 50-point Yacht.",
                "Use Choice as a dump category only when a bad roll misses upper numbers.",
                "Prioritize Little Straight (1–5) or Big Straight (2–6) when holding 4 sequential dice."
            ],
            winCondition: "Highest total score across all 12 categories after Round 12 wins.",
            lossAndDrawRules: [
                "Loss: Finish behind the top scorer after 12 rounds, or exhaust all 5 Coach Hints.",
                "Draw: Tied highest final scores."
            ]
        )
    ]
}
