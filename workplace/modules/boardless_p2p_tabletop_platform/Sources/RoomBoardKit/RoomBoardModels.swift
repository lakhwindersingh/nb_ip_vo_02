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
    public let howToPlaySteps: [String]
    public let strategies: [String]
    public let winCondition: String

    public init(
        id: RoomGameID,
        title: String,
        subtitle: String,
        origin: String,
        minPlayers: Int,
        maxPlayers: Int,
        tileAssetName: String,
        howToPlaySteps: [String],
        strategies: [String],
        winCondition: String
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.origin = origin
        self.minPlayers = minPlayers
        self.maxPlayers = maxPlayers
        self.tileAssetName = tileAssetName
        self.howToPlaySteps = howToPlaySteps
        self.strategies = strategies
        self.winCondition = winCondition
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
            howToPlaySteps: [
                "Each player starts with 10 marbles in one triangle of the 121-cell star board.",
                "On your turn, move one marble either 1 step to an adjacent empty hex OR chain-hop over any single marble into an empty hex beyond it.",
                "You may combine multiple hops in a single turn using your own or opponents' marbles as stepping stones."
            ],
            strategies: [
                "Build central 'ladder' bridges so rear marbles can chain-hop 4 to 6 spaces in one turn.",
                "Advance your back-row marbles early so none get stranded far behind.",
                "Block opponent hop lanes in the center star without trapping your own pieces."
            ],
            winCondition: "First player to move all 10 marbles into the opposite star triangle wins."
        ),
        RoomGameMetadata(
            id: .ludo,
            title: "Ludo",
            subtitle: "Cross-and-Circle Dice Race",
            origin: "Derived from ancient Indian Pachisi — Public Domain",
            minPlayers: 2,
            maxPlayers: 4,
            tileAssetName: "Tile_ludo",
            howToPlaySteps: [
                "Roll the 6-sided die on your turn. Rolling a 6 lets you bring a token out of your yard onto your start square (and grants a bonus roll).",
                "Advance one token clockwise along the 52-square outer track, then up your colored home column.",
                "Landing on an opponent token on a non-safe square sends it back to its yard."
            ],
            strategies: [
                "Keep tokens on safe star squares whenever possible.",
                "Spread 2 active tokens to create capture threats while keeping one safe near home.",
                "Use exact rolls to enter the home column safely away from chasers."
            ],
            winCondition: "First player to bring all 4 tokens into the center home triangle wins."
        ),
        RoomGameMetadata(
            id: .snakesAndLadders,
            title: "Snakes & Ladders",
            subtitle: "10×10 Climb & Chute Race",
            origin: "Traditional Indian Moksha Patam — Public Domain",
            minPlayers: 2,
            maxPlayers: 6,
            tileAssetName: "Tile_snakes_and_ladders",
            howToPlaySteps: [
                "All players begin off-board before square 1 and take turns rolling a 6-sided die.",
                "Landing at the base of a ladder climbs you directly to its top square.",
                "Landing on a snake's head slides you down to its tail square."
            ],
            strategies: [
                "Pure luck & social suspense — great for Center-Table + Controller mode.",
                "Track the exact roll needed to hit square 100 without overshooting.",
                "Use P2P synchronized rolls so every phone sees the climb/slide animation together."
            ],
            winCondition: "First player to reach square 100 on an exact roll wins."
        ),
        RoomGameMetadata(
            id: .nineMensMorris,
            title: "Nine Men's Morris",
            subtitle: "3-Ring Mill & Capture",
            origin: "Roman & Medieval Europe (Mills / Navakankari) — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_nine_mens_morris",
            howToPlaySteps: [
                "Phase 1 (Placement): Alternate placing your 9 pieces onto any empty intersection.",
                "Phase 2 (Movement): Slide any piece along a line to an adjacent empty intersection.",
                "Whenever you form 3-in-a-row (a Mill), remove 1 opponent piece (preferring pieces not in a mill)."
            ],
            strategies: [
                "Control the 4 middle-ring cross intersections early for maximum mobility.",
                "Set up a 'double mill' shuttle where one piece toggles between two mills every turn.",
                "Block opponent 2-in-a-row threats before completing your own non-urgent lines."
            ],
            winCondition: "Reduce your opponent to 2 pieces or leave them with no legal moves."
        ),
        RoomGameMetadata(
            id: .halma,
            title: "Halma",
            subtitle: "10×10 Corner-to-Corner Hop",
            origin: "George Howard Monks (1883) — Public Domain",
            minPlayers: 2,
            maxPlayers: 4,
            tileAssetName: "Tile_halma",
            howToPlaySteps: [
                "Each player begins with 10 pieces in their corner camp.",
                "Move 1 piece to any adjacent empty square (orthogonal or diagonal), OR chain-hop over adjacent pieces.",
                "Hops do not capture pieces; they simply propel you across the board."
            ],
            strategies: [
                "Create diagonal stepping-stone pairs across the center of the board.",
                "Move your back-corner pieces early so they don't lag behind.",
                "Occupy key entry squares of the target camp to slow your rival."
            ],
            winCondition: "First player to fill the opposite corner camp with all of their pieces wins."
        ),
        RoomGameMetadata(
            id: .mancala,
            title: "Mancala (Kalah)",
            subtitle: "Pit Sowing & Store Capture",
            origin: "Ancient African & Asian Count-and-Capture — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_mancala",
            howToPlaySteps: [
                "Each player owns 6 pits (4 seeds each) and 1 right-hand Store.",
                "Pick up all seeds from one of your pits and sow them counter-clockwise 1 per pit (skipping your opponent's Store).",
                "Landing your last seed in your own Store grants an extra turn; landing in an empty own pit captures all opposite seeds."
            ],
            strategies: [
                "Open with the pit 4 steps from your Store to score an immediate extra turn.",
                "Keep a low-count pit empty to threaten high-value opposite-pit captures.",
                "Starve your opponent when ahead so remaining seeds sweep into your Store."
            ],
            winCondition: "When one side's 6 pits are empty, the other player collects their remaining seeds; highest Store total wins."
        ),
        RoomGameMetadata(
            id: .reversi,
            title: "Reversi",
            subtitle: "8×8 Outflank Disk Flip",
            origin: "Lewis Waterman & John Mollett (1883) — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_reversi",
            howToPlaySteps: [
                "Play starts with 4 alternating disks in the center 2×2 squares.",
                "Place a disk so it brackets 1 or more opponent disks in a straight line (horizontal, vertical, or diagonal).",
                "All bracketed opponent disks flip to your color. If you have no legal move, your turn passes."
            ],
            strategies: [
                "Corners can never be flipped — prioritize securing corners and stable edges.",
                "Avoid X-squares (diagonally adjacent to corners) unless you already hold the corner.",
                "Play 'quietly' early (flipping fewer disks) to limit your opponent's legal moves."
            ],
            winCondition: "Player with the most disks on the board when neither player can move wins."
        ),
        RoomGameMetadata(
            id: .fourInARow,
            title: "Four-in-a-Row",
            subtitle: "7×6 Gravity Drop Grid",
            origin: "Traditional Captain's Mistress — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_four_in_a_row",
            howToPlaySteps: [
                "Players alternate dropping 1 colored token into any of the 7 columns.",
                "Gravity pulls the token to the lowest unoccupied row in that column.",
                "Watch for horizontal, vertical, and diagonal 4-in-a-row threats."
            ],
            strategies: [
                "Control the center column (Column 4) — every horizontal 4 passes through it.",
                "Build '7-trap' double threats where two winning squares sit on different rows.",
                "Pay attention to odd/even row parity so your threats land on your turn."
            ],
            winCondition: "First player to align 4 of their tokens horizontally, vertically, or diagonally wins."
        ),
        RoomGameMetadata(
            id: .dotsAndBoxes,
            title: "Dots & Boxes",
            subtitle: "Edge-Drawing Box Capture",
            origin: "Édouard Lucas (1889) — Public Domain",
            minPlayers: 2,
            maxPlayers: 4,
            tileAssetName: "Tile_dots_and_boxes",
            howToPlaySteps: [
                "Take turns tapping an unclaimed horizontal or vertical edge between two adjacent dots.",
                "Completing the 4th side of any 1×1 box claims that box for 1 point and grants you a bonus turn.",
                "Play continues until all edges on the 4×4 box grid are drawn."
            ],
            strategies: [
                "Avoid drawing the 3rd side of any box early, or your opponent will claim it.",
                "Count long chains of 3-sided boxes before opening one.",
                "Use the 'double-cross' sacrifice (leave 2 boxes at the end of a chain) to keep control of the next chain."
            ],
            winCondition: "Player who captures the most boxes when all edges are filled wins."
        ),
        RoomGameMetadata(
            id: .checkers,
            title: "Checkers (Draughts)",
            subtitle: "8×8 Diagonal Jump & King",
            origin: "Traditional Draughts — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_checkers",
            howToPlaySteps: [
                "Move a piece diagonally forward 1 square onto an empty dark square.",
                "Jump diagonally over an adjacent opponent piece into an empty square beyond to capture it.",
                "Reaching the opponent's back row promotes your piece to a King, able to move and jump diagonally backward too."
            ],
            strategies: [
                "Keep your back-row pieces anchored as long as possible to block opponent Kings.",
                "Control the center 4 squares with paired triangles that protect each other.",
                "Force 1-for-1 trades whenever you hold a piece advantage."
            ],
            winCondition: "Capture all opponent pieces or leave them with no legal moves."
        ),
        RoomGameMetadata(
            id: .backgammon,
            title: "Backgammon",
            subtitle: "24-Point Race & Bearing Off",
            origin: "Ancient Tables / Nard — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_backgammon",
            howToPlaySteps: [
                "Roll 2 dice each turn (doubles grant 4 moves of that value). Move checkers toward your home quadrant.",
                "Landing on a single opponent checker (a 'blot') sends it to the Bar; it must re-enter before other moves.",
                "Once all 15 of your checkers are in your home quadrant, bear them off the board."
            ],
            strategies: [
                "Stack 2+ checkers on key points (especially your 5-point and bar-point) to build a prime blockade.",
                "Avoid leaving single exposed blots within 6 pips of opponent checkers.",
                "Switch to a pure race when ahead in pip count."
            ],
            winCondition: "First player to bear off all 15 checkers wins."
        ),
        RoomGameMetadata(
            id: .foxAndGeese,
            title: "Fox & Geese",
            subtitle: "Asymmetric Cross-Board Hunt",
            origin: "Medieval Norse Halatafl — Public Domain",
            minPlayers: 2,
            maxPlayers: 2,
            tileAssetName: "Tile_fox_and_geese",
            howToPlaySteps: [
                "Seat 1 plays the 13 Geese (advancing forward or sideways 1 step on the 33-point cross board).",
                "Seat 2 plays the single Fox, which can move 1 step in any connected direction OR jump over an adjacent Goose to capture it.",
                "Players alternate turns until the Fox is trapped or too few Geese remain."
            ],
            strategies: [
                "Geese: March as a solid horizontal wall without leaving isolated gaps behind you.",
                "Fox: Probe the flanks to force a Goose out of formation and open multi-jump lanes.",
                "Geese: Herd the Fox into a 3-point arm of the cross where escape directions vanish."
            ],
            winCondition: "Geese win by leaving the Fox with zero legal moves; Fox wins by reducing Geese to 3 or fewer."
        )
    ]
}
