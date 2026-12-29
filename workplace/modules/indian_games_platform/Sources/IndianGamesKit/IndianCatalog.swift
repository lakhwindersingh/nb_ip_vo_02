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

public struct IndianGameStageProfile: Sendable, Equatable {
    public static let maximumStage = IndianGameCampaignProgress.maximumStage

    public let stage: Int

    public init(stage: Int) {
        self.stage = min(Self.maximumStage, max(1, stage))
    }

    public var strategyTier: Int { stage - 1 }

    public func effectiveDifficulty(for selected: DifficultyLevel) -> DifficultyLevel {
        selected
    }

    public func strategyTier(for selected: DifficultyLevel) -> Int {
        max(strategyTier, rank(selected))
    }

    public func opponentPieceCount(maximum: Int) -> Int {
        min(max(1, maximum), 1 + (stage - 1) / 3)
    }

    public var maximumRaceBonusRolls: Int { 3 + stage }

    public var carromCounterShotChance: Double {
        0.5 + Double(stage - 1) * (0.45 / Double(Self.maximumStage - 1))
    }

    public func carromCounterShotChance(for selected: DifficultyLevel) -> Double {
        min(0.98, carromCounterShotChance + Double(strategyTier(for: selected)) * 0.05)
    }

    private func rank(_ difficulty: DifficultyLevel) -> Int {
        switch difficulty {
        case .beginner: 0
        case .intermediate: 1
        case .expert: 2
        }
    }
}

public enum IndianGameCategory: String, Sendable, Codable, CaseIterable {
    case indianWarGames = "indian_war_games"
    case asymmetricHunt = "asymmetric_hunt"
    case chaturangaAndAlignment = "chaturanga_and_alignment"
    case raceMancalaAndKarma = "race_mancala_and_karma"

    public var displayName: String {
        switch self {
        case .indianWarGames: "Indian War Games (Leap-Capture)"
        case .asymmetricHunt: "Asymmetric Hunt (Tiger, Goat & Crow)"
        case .chaturangaAndAlignment: "Chaturanga & Alignment"
        case .raceMancalaAndKarma: "Cross-Circle Race, Mancala & Karma"
        }
    }
}

public struct IndianGameEntry: Sendable, Identifiable, Hashable {
    public let id: String
    public let name: String
    public let region: String
    public let category: IndianGameCategory
    public let tier: AccessTier
    public let summary: String
    public let historicalEvidence: String
    public let ambiguityResolution: String
    public let strategyTip: String
}

public struct IndianGameGuide: Sendable, Hashable {
    public let id: String
    public let historyAndOrigin: String
    public let pieces: [String]
    public let boardSetup: String
    public let howToPlaySteps: [String]
    public let winAndLossRules: [String]
    public let strategies: [String]
    public init(
        id: String,
        historyAndOrigin: String,
        pieces: [String] = [],
        boardSetup: String = "",
        howToPlaySteps: [String],
        winAndLossRules: [String] = [],
        strategies: [String]
    ) {
        self.id = id
        self.historyAndOrigin = historyAndOrigin
        self.pieces = pieces
        self.boardSetup = boardSetup
        self.howToPlaySteps = howToPlaySteps
        self.winAndLossRules = winAndLossRules
        self.strategies = strategies
    }
}

public struct IndianCatalog: Sendable {
    public static let shared = IndianCatalog()
    public let entries: [IndianGameEntry]
    private let byID: [String: IndianGameEntry]

    public init(entries: [IndianGameEntry] = IndianCatalog.defaultEntries) {
        self.entries = entries
        self.byID = Dictionary(uniqueKeysWithValues: entries.map { ($0.id, $0) })
    }

    public func entry(for id: String) -> IndianGameEntry? { byID[id] }

    public func guide(for entry: IndianGameEntry) -> IndianGameGuide {
        let base = Self.richGuides[entry.id] ?? IndianGameGuide(
            id: entry.id,
            historyAndOrigin: "\(entry.historicalEvidence) Recorded across \(entry.region) in traditional tabletop and stone-carved folk lineages.",
            howToPlaySteps: [
                "Setup: Place pieces on their traditional starting positions.",
                "Turn Flow: Follow legal steps or cowrie throws along marked paths.",
                "Interactions: Execute captures, safe-square rests, or chain combos.",
                "Victory: Fulfill the classical win condition before your opponent."
            ],
            strategies: [
                entry.strategyTip,
                "Control central intersections or safe squares early.",
                "Avoid leaving isolated single pieces vulnerable to leap-captures."
            ]
        )

        let derived = Self.piecesAndSetup(for: entry)
        return IndianGameGuide(
            id: base.id,
            historyAndOrigin: base.historyAndOrigin,
            pieces: base.pieces.isEmpty ? derived.pieces : base.pieces,
            boardSetup: base.boardSetup.isEmpty ? derived.setup : base.boardSetup,
            howToPlaySteps: base.howToPlaySteps,
            winAndLossRules: base.winAndLossRules.isEmpty ? derived.winLoss : base.winAndLossRules,
            strategies: base.strategies
        )
    }

    private static func piecesAndSetup(for entry: IndianGameEntry) -> (pieces: [String], setup: String, winLoss: [String]) {
        switch entry.id {
        case "lau_kata_kati":
            return (["9 Gold pawns (Player) vs. 9 Sapphire pawns (AI)."], "19-node dual-triangle board meeting at a shared central apex. All 9 Gold and 9 Sapphire pawns start on their triangles, leaving only the center apex empty.", ["Win: Capture all 9 opposing pawns or immobilize the opponent.", "Loss: Lose all pawns, have zero legal moves, or commit 5 illegal moves / 5 hints."])
        case "dash_guti":
            return (["10 Gold pawns vs. 10 Sapphire pawns."], "21-node bow-tie dual-triangle board. Both sides fill their 10 nodes with only the center node vacant.", ["Win: Capture all 10 opposing pawns or leave opponent with no moves.", "Loss: Lose all pawns, get immobilized, or reach 5 mistakes / 5 hints."])
        case "egara_guti":
            return (["11 Gold pawns vs. 11 Sapphire pawns."], "23-node connected dual-triangle lattice with internal cross-chords; center node begins empty.", ["Win: Capture all 11 opposing pawns or immobilize opponent.", "Loss: All pawns captured, no legal moves, or 5 mistakes / 5 hints."])
        case "pretwa":
            return (["9 Gold pawns vs. 9 Sapphire pawns."], "19-node circular board (3 concentric rings × 3 diameters). Pieces fill the rings on opposing sides, center vacant.", ["Win: Capture all 9 opposing pawns or leave opponent with no moves.", "Loss: Lose all pawns, get blocked, or reach 5 mistakes / 5 hints."])
        case "solah_seedhi":
            return (["16 Gold pawns vs. 16 Sapphire pawns."], "37-node 5×5 Alquerque core with top and bottom triangular wings; center node starts empty.", ["Win: Capture all 16 opposing pawns or immobilize opponent.", "Loss: Lose all pawns, get immobilized, or reach 5 mistakes / 5 hints."])
        case "terhuchu":
            return (["12 Gold pawns vs. 12 Sapphire pawns."], "25-node 5×5 orthogonal + diagonal grid with only the center node empty.", ["Win: Capture all 12 opposing pawns or leave opponent with no moves.", "Loss: All pawns captured, blocked, or 5 mistakes / 5 hints."])
        case "aadu_puli_aattam":
            return (["3 Tigers (AI, on board) vs. 15 Goats (Player, dropped from reserve)."], "23-node triangular apex + 4×4 grid. 3 Tigers start at the top apex; Goats enter 1 per turn onto empty nodes.", ["Win (Goats): Surround all 3 Tigers so none can step or jump.", "Loss (Goats): Tigers leap-capture 5 Goats, or 5 mistakes / 5 hints."])
        case "bagh_bandhi":
            return (["2 Tigers (AI) vs. 20 Goats (Player, dropped from reserve)."], "5×5 intersecting Alquerque grid. 2 Tigers start on board while Goats drop from reserve before sliding.", ["Win (Goats): Trap both Tigers with zero legal moves.", "Loss (Goats): Tigers capture the target Goat count, or 5 mistakes / 5 hints."])
        case "kaooa":
            return (["1 Vulture (AI) vs. 7 Crows (Player, dropped from reserve)."], "10-node 5-pointed pentagram star board. All 10 nodes start empty; Vulture enters after Crow 1.", ["Win (Crows): Surround the Vulture so it has zero legal step or star-chord jump moves.", "Loss (Crows): Vulture leap-captures 4 Crows, or 5 mistakes / 5 hints."])
        case "navakankari", "saat_gotiyan":
            let count = entry.id == "navakankari" ? 9 : 7
            return (["\(count) Gold pieces vs. \(count) Sapphire pieces."], "3-concentric-square 24-node board (or 2-ring variant) starting empty with \(count) pieces per player in reserve.", ["Win: Form 3-in-a-row mills to capture until opponent has 2 pieces or no moves.", "Loss: Reduced to 2 pieces, immobilized, or 5 mistakes / 5 hints."])
        case "tant_fant":
            return (["3 Gold pieces vs. 3 Sapphire pieces."], "3×3 grid with orthogonal and diagonal lines. Gold starts on bottom row, Sapphire on top row.", ["Win: First to align 3 pieces orthogonally or diagonally outside your starting home row.", "Loss: AI forms a non-home 3-in-a-row first, or 5 mistakes / 5 hints."])
        case "chaturanga":
            return (["16 Gold pieces vs. 16 Sapphire pieces (Raja, Mantri, 2 Ratha, 2 Gaja, 2 Ashwa, 8 Padati)."], "8×8 uncheckered Ashtapada grid with crossed safe castles; standard symmetrical Chaturanga back-rank + pawn setup.", ["Win: Capture the opposing Raja (King).", "Loss: Your Raja is captured or you commit 5 illegal moves / 5 hints."])
        case "ashtapada", "dasapada", "chomal_ishto", "dayakattai":
            let n = entry.id == "dasapada" ? 10 : (entry.id == "ashtapada" ? 8 : (entry.id == "dayakattai" ? 7 : 5))
            let dice = entry.id == "dayakattai" ? "2 brass 4-sided stick dice (0..3; 0+0 = 12)" : "4 Cowrie shells (1..4 mouths up, 0 up = 8 Ashta)"
            return (["\(entry.id == "dayakattai" ? 4 : 2) pieces per player (2–4 players).", dice], "\(n)×\(n) spiral track with crossed safe castle squares leading to the center sanctuary.", ["Win: First player to bring all pieces into the center sanctuary on exact throws.", "Loss: An opponent finishes all pieces first."])
        case "pachisi", "chaupar":
            let dice = entry.id == "pachisi" ? "6 Cowrie shells (0 up = 25, 1 up = 10, 6 up = 6)" : "3 four-sided Pasa stick dice (faces 1, 2, 5, 6)"
            return (["\(entry.id == "pachisi" ? 4 : 2) pawns per side (Gold vs. Sapphire).", dice], "68-square cruciform Charkoni board with crossed safe squares; pawns start in Charkoni reserve.", ["Win: First side to move all pawns around the Charkoni track into the center home on exact throws.", "Loss: Opponent completes all pawns first."])
        case "gyan_chauper":
            return (["1 Gold token (Player) vs. 1 Sapphire token (AI).", "6 Cowrie shells (1–4 mouths up = 1–4; 0, 5, or 6 up = 6 Chakka with bonus roll)."], "10×10 boustrophedon Moksha Patamu board (1–100) with Virtue Ladders and Karma Snakes. Tokens start at 1.", ["Win: First to reach square 100 (Moksha) on an exact cowrie throw.", "Loss: AI reaches square 100 first."])
        case "pallanguzhi":
            return (["56–84 tamarind seeds (4 per pit on Beginner, 6 per pit on Intermediate/Expert)."], "14-pit wooden board (7 Gold pits on your side, 7 Sapphire pits opposite).", ["Win: Finish with as many or more captured seeds than AI when the board clears to <= 4 seeds or a side runs out.", "Loss: AI finishes with strictly more captured seeds."])
        default: // carrom_strike
            return (["5 or 9 White Carrom men (Player), 5 or 9 Black men (AI), 1 Red Queen (+3 cover bonus), and 1 Striker."], "4-pocket square Carrom board with center circle and baseline arcs.", ["Win: Pocket all your White Carrom men before AI clears all Black men.", "Loss: AI clears all Black men first."])
        }
    }
}

public extension IndianCatalog {
    static let defaultEntries: [IndianGameEntry] = [
        // 1. Indian War Games (6)
        IndianGameEntry(
            id: "lau_kata_kati", name: "Lau Kata Kati", region: "Lower Bengal",
            category: .indianWarGames, tier: .free,
            summary: "9-piece dual-triangle leap-capture war game with vacant center opening.",
            historicalEvidence: "Two joined triangles meeting at a central apex (19 points: 9 Gold vs 9 Sapphire, center empty).",
            ambiguityResolution: "Chained multi-jumps along straight lines are enabled and optional; draw declared after 20 non-capture plies at 1v1.",
            strategyTip: "Control the central apex to threaten double-triangle captures."
        ),
        IndianGameEntry(
            id: "dash_guti", name: "Dash-guti", region: "Central Provinces",
            category: .indianWarGames, tier: .free,
            summary: "10-piece bow-tie triangular war game with straight-line leap captures.",
            historicalEvidence: "Modified triangular grid with 21 intersections (10 pieces per side, center vacant).",
            ambiguityResolution: "Outer wing diagonals connect symmetrically to the central axis for balanced capture lines.",
            strategyTip: "Keep rear wing defenders paired so opponents cannot fork your apex."
        ),
        IndianGameEntry(
            id: "egara_guti", name: "Egara-guti", region: "Central Provinces",
            category: .indianWarGames, tier: .paid,
            summary: "11-piece connected dual-triangle lattice with internal cross-lines.",
            historicalEvidence: "23-intersection dual-triangle board (11 pieces per side, center empty).",
            ambiguityResolution: "Added 20-ply non-capture draw rule when both sides drop to 1 piece.",
            strategyTip: "Use internal cross-chords to set up 2-step chain captures."
        ),
        IndianGameEntry(
            id: "pretwa", name: "Pretwa", region: "Bihar",
            category: .indianWarGames, tier: .free,
            summary: "3 concentric circles divided by 3 diameters (18 pieces + vacant center).",
            historicalEvidence: "Circular folk war board with 3 rings × 6 spokes (19 intersections total).",
            ambiguityResolution: "Standardized consensus allows 1-step moves on both arcs and diameters, and captures along straight diameters or contiguous 3-point arcs.",
            strategyTip: "Retreat threatened pieces along the outer ring while guarding radial spokes."
        ),
        IndianGameEntry(
            id: "gol_skuish", name: "Gol-skuish", region: "Central Provinces",
            category: .indianWarGames, tier: .paid,
            summary: "Large 4-ring concentric-circle war game with 6 radial diameters.",
            historicalEvidence: "Expanded concentric circular war board (4–7 rings) played in Central India.",
            ambiguityResolution: "Standardized to 4 rings × 6 spokes (25 intersections, 12v12 + center) with radial and arc captures.",
            strategyTip: "Occupy inner-ring intersections to pivot across multiple diameters."
        ),
        IndianGameEntry(
            id: "terhuchu", name: "Terhüchü", region: "Nagaland",
            category: .indianWarGames, tier: .paid,
            summary: "5×5 Alquerque core with 4 triangular wings (18 pieces per side).",
            historicalEvidence: "Traditional Naga war board combining a 5×5 Alquerque lattice with four outer triangles.",
            ambiguityResolution: "Wing entry follows straight orthogonal/diagonal extensions; optional multi-jump chains enabled.",
            strategyTip: "Lure enemy pieces into the triangular wings where mobility is restricted."
        ),

        // 2. Asymmetric Hunt Games (3)
        IndianGameEntry(
            id: "aadu_puli_aattam", name: "Aadu Puli Aattam", region: "Tamil Nadu",
            category: .asymmetricHunt, tier: .free,
            summary: "3 Tigers hunt 15 Goats on a 23-point triangular-apex board.",
            historicalEvidence: "23 intersections; 3 Tigers start at apex & inner row while 15 Goats drop 1 per turn.",
            ambiguityResolution: "Phase 1 drops Goats; Phase 2 slides Goats 1 step. Tigers win at 5 Goat captures; Goats win by trapping all 3 Tigers.",
            strategyTip: "Goats should build solid clusters from the bottom base upward; Tigers should split clusters early."
        ),
        IndianGameEntry(
            id: "bagh_bandhi", name: "Bagh-Bandhi", region: "Bengal",
            category: .asymmetricHunt, tier: .paid,
            summary: "2 Tigers vs 20 stacked Goats on a 5×5 Alquerque grid.",
            historicalEvidence: "5×5 grid with 20 Goats stacked in 4 groups of 5 and 2 Tigers in the center.",
            ambiguityResolution: "Goats unstack 1 piece per move; Tigers leap-capture the top Goat of an adjacent stack.",
            strategyTip: "Unstack Goats evenly to seal diagonal escape corridors."
        ),
        IndianGameEntry(
            id: "kaooa", name: "Kaooa", region: "Pan-India",
            category: .asymmetricHunt, tier: .free,
            summary: "1 Vulture vs 7 Crows on a 10-point pentagram star.",
            historicalEvidence: "5-pointed star board (10 intersections); Crows drop 1 per turn before sliding.",
            ambiguityResolution: "Vulture wins by capturing 4 Crows; Crows win by surrounding Vulture with zero legal steps or leaps.",
            strategyTip: "Crows should occupy outer star tips only after securing inner pentagon support."
        ),

        // 3. Chaturanga & Alignment Strategy (7)
        IndianGameEntry(
            id: "chaturanga", name: "Chaturanga", region: "Gupta Empire (~6th c.)",
            category: .chaturangaAndAlignment, tier: .free,
            summary: "Ancient 8×8 ancestor of chess with Ratha, Ashva, Gaja, Mantri & Raja.",
            historicalEvidence: "8×8 Ashtapada grid; 2-square diagonal Gaja leap, 1-square diagonal Mantri, no double pawn push.",
            ambiguityResolution: "Includes classical bare-king and stalemate victory alongside checkmate; Padati promotes to Mantri on 8th rank.",
            strategyTip: "Pair Gaja elephants on matching color-complexes to control long 2-step diagonals."
        ),
        IndianGameEntry(
            id: "ashtapada", name: "Ashtapada", region: "Vedic India",
            category: .chaturangaAndAlignment, tier: .paid,
            summary: "8×8 spiral race with cross-cut safe Castle squares and cowrie throws.",
            historicalEvidence: "8×8 board with marked cross-cut castles; pre-dates Chaturanga, exact rules lost.",
            ambiguityResolution: "Reconstructed per Murray/Bell: 4 cowries (0–4), clockwise outer-to-center spiral, Castle squares protect from capture.",
            strategyTip: "Park lead pawns on Castle squares while waiting for exact center entry."
        ),
        IndianGameEntry(
            id: "dasapada", name: "Daśapada", region: "Ancient India",
            category: .chaturangaAndAlignment, tier: .paid,
            summary: "10×10 ancient spiral cowrie-race board with 100 squares and cross-cut sanctuaries.",
            historicalEvidence: "Mentioned alongside Ashtapada in early Buddhist & Sanskrit texts (10×10 cross-cut grid).",
            ambiguityResolution: "2–4 players enter on a 1 with 4 cowries (all-backs = 8), spiraling counterclockwise inward with twin protection.",
            strategyTip: "Bank 1s and 8s during bonus rolls to sprint past exposed outer-ring corners."
        ),
        IndianGameEntry(
            id: "chomal_ishto", name: "Chomal Ishto", region: "Gujarat",
            category: .chaturangaAndAlignment, tier: .free,
            summary: "Compact 5×5 Gujarati cowrie-shell spiral race with cross-cut safe squares.",
            historicalEvidence: "Traditional 5×5 Gujarati tabletop race played with 4 cowrie shells and marked safe squares.",
            ambiguityResolution: "2–4 players spiral counterclockwise from their side center to the central (2,2) sanctuary; twins resist single captures.",
            strategyTip: "Pair your two pieces into a twin early on the center cross-cut to block rivals."
        ),
        IndianGameEntry(
            id: "tant_fant", name: "Tant Fant", region: "India",
            category: .chaturangaAndAlignment, tier: .free,
            summary: "3×3 alignment strategy: form 3-in-a-row outside your starting row.",
            historicalEvidence: "3×3 grid with diagonals; 3 pieces per player starting on opposite rows.",
            ambiguityResolution: "Home-row 3-in-a-row is excluded from victory so players must advance and contest the center.",
            strategyTip: "Seize the center intersection (1,1) to threaten two winning lines at once."
        ),
        IndianGameEntry(
            id: "siru_kattam", name: "Siru Kattam", region: "Tamil Nadu",
            category: .chaturangaAndAlignment, tier: .free,
            summary: "Three-piece alignment variant with a placement phase followed by connected moves.",
            historicalEvidence: "A New Indian Express account describes Kattam Vilayattu as a three-piece game that continues from placement into movement; this entry documents one 3×3 digital variant. Reference: https://www.newindianexpress.com/cities/chennai/2026/Sep/07/the-enduring-charm-of-three-in-a-row .",
            ambiguityResolution: "Starts empty; each player places three pieces, then slides one piece along a drawn edge; three in a row wins, with threefold repetition treated as a draw.",
            strategyTip: "Use the center to connect two threats, and track repeated board positions during the sliding phase."
        ),
        IndianGameEntry(
            id: "panch_kone_solitaire", name: "Panch Kone Solitaire", region: "Tamil Nadu",
            category: .chaturangaAndAlignment, tier: .free,
            summary: "A five-point-star peg puzzle: jump counters until one remains.",
            historicalEvidence: "The Centre for Contemporary Folklore and Madras Musings describe Panch Kone/Nakshatra Vilayattu as a single-player star-board game; Kreeda lists a nine-piece set. Surviving local rules vary. References: https://centreforcontemporaryfolklore.org/2025/05/02/traditional-games-of-tamil-nadu , https://madrasmusings.com/vol-32-no-20/lost-leisure-the-mystery-of-the-pink-granite-stone-with-the-game-of-panch-kone-kapaleeshwarar-temple , and https://kreedagames.com/products/kreeda-punch-kone .",
            ambiguityResolution: "Uses a ten-intersection star graph and nine counters; its two-link jump routes and solver-verified starting point are this app's explicit digital rules, not a claim about the sole historical arrangement.",
            strategyTip: "Plan jumps that preserve access to both inner and outer star points."
        ),

        // 4. Cross-Circle Race, Mancala & Karma (7)
        IndianGameEntry(
            id: "pachisi", name: "Pachisi", region: "North India",
            category: .raceMancalaAndKarma, tier: .free,
            summary: "Royal cross-and-circle race played with cowrie shells and Charkoni castles.",
            historicalEvidence: "4-arm cross board with safe castle squares and cowrie throws (6/10/25 = grace + extra turn).",
            ambiguityResolution: "Exact throw required to enter central Charkoni; captures grant bonus cowrie throw.",
            strategyTip: "Spread pawns onto safe castles to avoid costly resets."
        ),
        IndianGameEntry(
            id: "chaupar", name: "Chaupar / Chopat", region: "Mughal India",
            category: .raceMancalaAndKarma, tier: .paid,
            summary: "Cross race using stick dice (pasa) and invulnerable stacked jodi pairs.",
            historicalEvidence: "Two 4-sided stick dice; pawns landing on own pawn form a paired jodi.",
            ambiguityResolution: "Jodi pairs move together and can only be captured by an opposing jodi.",
            strategyTip: "Form a jodi early on your home arm to march safely through enemy territory."
        ),
        IndianGameEntry(
            id: "chaupar_team", name: "Chaupar — Charkoni Teams", region: "India and Pakistan",
            category: .raceMancalaAndKarma, tier: .paid,
            summary: "Four players race in two teams on the four-arm Charkoni board with three long dice.",
            historicalEvidence: "Masters of Games documents the four-player team setup, 6/7/23/24 starting squares, three long dice, split moves, and stack capture; W. Norman Brown's Penn Museum account confirms three long dice. References: https://www.mastersofgames.com/rules/pachisi-rules.htm and https://www.penn.museum/sites/expedition/the-indian-games-of-pachisi-chaupar-and-chausar/ .",
            ambiguityResolution: "Separate four-seat ruleset: three 1/2/5/6 dice, split movement, no safe castles, stack-based capture immunity, and ordered partner finishing; existing Chaupar remains unchanged.",
            strategyTip: "Coordinate captures and leave your partner's finish lane available before attempting to bear off."
        ),
        IndianGameEntry(
            id: "dayakattai", name: "Dayakattai", region: "Tamil Nadu",
            category: .raceMancalaAndKarma, tier: .paid,
            summary: "South Indian cross race unlocked by rolling Dayam (1) on brass stick dice.",
            historicalEvidence: "Brass 4-sided long dice where rolling 1 (Dayam), 5, 6, or 12 grants bonus rolls.",
            ambiguityResolution: "Pawns require an initial Dayam (1) to enter the track; safe malai squares prevent capture.",
            strategyTip: "Chain bonus rolls on 1/5/6/12 to clear danger zones in one turn."
        ),
        IndianGameEntry(
            id: "pallanguzhi", name: "Pallanguzhi", region: "Tamil Nadu",
            category: .raceMancalaAndKarma, tier: .free,
            summary: "2×7 wooden mancala with relay sowing, gap-captures, and 4-seed Pasu claims.",
            historicalEvidence: "14 pits (7 per player) seeded with 6 tamarind seeds each.",
            ambiguityResolution: "Relay sowing continues from the next pit; landing before an empty pit captures the pit beyond it; 4-seed Pasu pits are claimed.",
            strategyTip: "Set up 3-seed pits on your side so your next pass triggers a 4-seed Pasu claim."
        ),
        IndianGameEntry(
            id: "gyan_chauper", name: "Gyan Chauper", region: "Classical India",
            category: .raceMancalaAndKarma, tier: .paid,
            summary: "Moral karma board (Moksha Patamu) with virtue ladders and vice snakes.",
            historicalEvidence: "Precursor to Snakes & Ladders mapping spiritual virtues (ladders) and vices (snakes) to Moksha.",
            ambiguityResolution: "Exact cowrie throw reaches square 100 (Vaikuntha); overshoots hold position.",
            strategyTip: "Aim for Dharma (28→84) while avoiding Ahankara (87→24)."
        ),
        IndianGameEntry(
            id: "carrom_strike", name: "Carrom", region: "South Asia",
            category: .raceMancalaAndKarma, tier: .paid,
            summary: "4-pocket tabletop strike game with Queen + immediate cover rule.",
            historicalEvidence: "Square board with 9 white, 9 black, 1 red Queen, and heavy striker.",
            ambiguityResolution: "Potting Queen requires potting an own piece on the same or next shot; foul returns 1 potted piece.",
            strategyTip: "Leave an easy pocketed follow-up before attempting the Queen."
        ),
    ]

    static let richGuides: [String: IndianGameGuide] = [
        "lau_kata_kati": IndianGameGuide(
            id: "lau_kata_kati",
            historyAndOrigin: "Documented in Lower Bengal by 19th–20th century ethnographers (and cataloged in H.J.R. Murray's 'A History of Board-Games Other Than Chess'), Lau Kata Kati ('cutting the gourd') is etched into village courtyards as two opposing triangles joined at a central waist.",
            howToPlaySteps: [
                "Setup: 9 Gold and 9 Sapphire pieces occupy the two opposing 3×3 triangular wings; the central apex (point 1) begins empty.",
                "Move: On your turn, tap a Gold piece and slide it 1 step along any dashed line to an adjacent empty intersection.",
                "Leap-Capture: Jump straight over an adjacent Sapphire piece into an empty point directly beyond it to remove it.",
                "Victory: Capture all 9 opposing pieces (or immobilize the opponent) to win."
            ],
            strategies: [
                "Seize or guard the central apex early—it is the sole bridge between both triangles and unlocks double-direction leaps.",
                "Advance rear-rank pieces in pairs so any enemy jump into your wing meets an immediate counter-capture.",
                "In 1v1 endgames, herd the lone enemy piece toward a wing corner where lines converge."
            ]
        ),
        "dash_guti": IndianGameGuide(
            id: "dash_guti",
            historyAndOrigin: "Played across the Central Provinces and eastern India, Dash-guti ('ten pieces') expands the Lau Kata Kati bow-tie by adding an outer flank point to each wing, creating asymmetric ambush corridors.",
            howToPlaySteps: [
                "Setup: 10 Gold vs 10 Sapphire pieces fill all outer wing points; only the central apex begins vacant.",
                "Move: Slide any friendly piece 1 step along a connected dashed edge to an empty point.",
                "Leap-Capture: Hop straight over an adjacent enemy piece onto an empty collinear point beyond it.",
                "Victory: Eliminate all 10 opposing pieces."
            ],
            strategies: [
                "Use the extra outer wing point as a staging sanctuary to flank an overextended opponent.",
                "Keep your central tier 1 points supported from behind before opening the center.",
                "Force trades when ahead in material to simplify into an unstoppable wing push."
            ]
        ),
        "egara_guti": IndianGameGuide(
            id: "egara_guti",
            historyAndOrigin: "A 23-intersection expansion of the Bengal/Central Indian triangular war family ('eleven pieces'), Egara-guti adds twin outer wing extensions on both sides for deeper tactical forks.",
            howToPlaySteps: [
                "Setup: 11 Gold vs 11 Sapphire pieces occupy both wings, leaving the central apex empty.",
                "Move: Slide 1 step along any line to a vacant point.",
                "Capture: Leap over an adjacent opponent piece onto the empty point immediately opposite.",
                "Victory: Capture all 11 enemy pieces."
            ],
            strategies: [
                "Control both wing-entry necks simultaneously to trap enemy pieces on the outer flanks.",
                "Look for 2-move setups where sacrificing one pawn opens a cross-axis leap.",
                "Avoid clustering too many pieces on one flank while leaving the opposite wing undefended."
            ]
        ),
        "pretwa": IndianGameGuide(
            id: "pretwa",
            historyAndOrigin: "Recorded in Bihar and eastern Uttar Pradesh, Pretwa belongs to India's circular Alquerque family—3 concentric rings intersected by 3 diameters (19 points total), often scratched onto flat stone slabs.",
            howToPlaySteps: [
                "Setup: 9 Gold and 9 Sapphire pieces fill the 3 concentric rings on opposite halves; the center point starts empty.",
                "Move: Slide 1 step along either a circular arc or a radial diameter line.",
                "Capture: Jump over an adjacent enemy piece along a diameter or contiguous 3-point arc into a vacant point.",
                "Victory: Capture all opposing pieces."
            ],
            strategies: [
                "Pivot through the center intersection to switch flanks faster than an opponent marching around the outer ring.",
                "Keep at least two pieces guarding the inner ring so the enemy cannot sweep radial captures.",
                "Use outer-ring arcs to retreat threatened pieces while threatening a back-rank fork."
            ]
        ),
        "gol_skuish": IndianGameGuide(
            id: "gol_skuish",
            historyAndOrigin: "From Central India, Gol-skuish ('round-circle') scales Pretwa up to 4 concentric rings and 6 radial spokes (25 intersections), creating a 12-versus-12 strategic encirclement battle.",
            howToPlaySteps: [
                "Setup: 12 Gold and 12 Sapphire pieces occupy the 4 rings; the central hub is vacant.",
                "Move: Step 1 intersection along any ring arc or radial spoke.",
                "Capture: Leap over an adjacent opponent piece along a spoke or ring arc to an empty point.",
                "Victory: Eliminate all 12 opposing pieces."
            ],
            strategies: [
                "Occupy the innermost ring early to command 6 radial lines at once.",
                "Maintain radial chains of 2–3 pieces so any enemy leap is immediately recaptured.",
                "Pin isolated enemy pieces on the outermost ring where they have fewer escape spokes."
            ]
        ),
        "terhuchu": IndianGameGuide(
            id: "terhuchu",
            historyAndOrigin: "Traditional to Nagaland in Northeast India, Terhüchü grafts four triangular 'horns' onto a 5×5 Alquerque core (33 intersections, 18v18), blending hillside horn-traps with classic diagonal grid warfare.",
            howToPlaySteps: [
                "Setup: 18 Gold vs 18 Sapphire pieces fill opposite halves of the 5×5 core and wings, leaving the center empty.",
                "Move: Slide 1 step along any orthogonal or diagonal grid line.",
                "Capture: Leap straight over an adjacent enemy piece onto an empty point beyond it.",
                "Victory: Capture all opposing pieces."
            ],
            strategies: [
                "Contest the central 3×3 square—pieces trapped in the triangular wings have limited exit angles.",
                "Bait enemy attackers into a triangular wing tip and seal the neck behind them.",
                "Keep diagonal lines protected; the 5×5 Alquerque core rewards diagonal control."
            ]
        ),
        "aadu_puli_aattam": IndianGameGuide(
            id: "aadu_puli_aattam",
            historyAndOrigin: "Carved into the stone floors of South Indian temples (notably in Tamil Nadu and Karnataka) for centuries, Aadu Puli Aattam ('Goats and Tigers') is one of India's most famous asymmetric hunt games.",
            howToPlaySteps: [
                "Setup: 3 Tigers start at the apex and inner row; Goats hold 15 pieces in reserve.",
                "Phase 1 (Drop): Tap any empty point to place 1 Goat per turn until all 15 Goats are on the board.",
                "Phase 2 (Slide): Once all 15 Goats are placed, slide Goats 1 step along lines to close off Tiger escapes.",
                "Victory: Goats win by immobilizing all 3 Tigers; Tigers win by leap-capturing 5 Goats."
            ],
            strategies: [
                "As Goats, build solid contiguous walls from the bottom base upward rather than dropping isolated bait near Tigers.",
                "Always leave a Goat backing behind any Goat placed adjacent to a Tiger so it cannot be leaped.",
                "Corner one Tiger on the upper flanks first, then tighten the net around the remaining two."
            ]
        ),
        "bagh_bandhi": IndianGameGuide(
            id: "bagh_bandhi",
            historyAndOrigin: "Played across Bengal and eastern India, Bagh-Bandhi ('Tigers Trapped') pits 2 agile Tigers against 20 Goats stacked in 4 defensive clusters of 5 on a 5×5 Alquerque lattice.",
            howToPlaySteps: [
                "Setup: 2 Tigers occupy central points while Goats drop/unstack onto the 5×5 grid.",
                "Move: Tigers and Goats slide 1 step along orthogonal or diagonal lines.",
                "Capture: Tigers leap over an adjacent Goat onto an empty point beyond; Goats cannot capture.",
                "Victory: Trap both Tigers with no legal step or leap; Tigers win by reaching 5 captures."
            ],
            strategies: [
                "Unstack and advance Goats evenly across both halves so Tigers cannot slip into an empty quadrant.",
                "Guard the main diagonals of the 5×5 grid—Tigers rely on long diagonal hops to escape.",
                "Form double-layered phalanxes so every front-line Goat is protected from behind."
            ]
        ),
        "kaooa": IndianGameGuide(
            id: "kaooa",
            historyAndOrigin: "Found across North and Central India, Kaooa ('Crow and Vulture') uses a 10-point pentagram (five-pointed star) where 7 nimble Crows attempt to corner 1 predatory Vulture.",
            howToPlaySteps: [
                "Setup: 1 Vulture starts on a star point; Crows hold 7 pieces in reserve.",
                "Drop & Move: Drop 1 Crow per turn onto empty points; once all 7 are placed, slide Crows 1 step along star chords.",
                "Vulture Leap: The Vulture can leap straight over an adjacent Crow along any star chord to capture it.",
                "Victory: Surround the Vulture so it has no legal move; Vulture wins at 4 Crow captures."
            ],
            strategies: [
                "Occupy the inner pentagon points early—controlling the inner ring denies the Vulture long star-chord leaps.",
                "Never leave a single Crow on an inner ring point with an empty outer tip directly behind it.",
                "Coordinate 3 Crows around a single outer tip to pin the Vulture against the star's edge."
            ]
        ),
        "chaturanga": IndianGameGuide(
            id: "chaturanga",
            historyAndOrigin: "Originating in Gupta-era India (c. 6th century CE) and cited in Bāṇabhaṭṭa's 'Harṣacarita', Chaturanga ('four divisions of the army'—Infantry, Cavalry, Elephants, Chariots) is the direct ancestor of modern Chess.",
            howToPlaySteps: [
                "Setup: 8×8 Ashtapada board with Raja (King), Mantri (Minister), Gaja (Elephant), Ashva (Horse), Ratha (Chariot), and 8 Padati (Pawns).",
                "Piece Moves: Raja steps 1 square any direction; Mantri steps 1 diagonal; Gaja leaps exactly 2 diagonals; Ashva leaps in an L-shape; Ratha slides orthogonally; Padati advances 1 forward and captures 1 diagonally forward.",
                "Promotion: Padati reaching the far rank promotes to Mantri.",
                "Victory: Capture the opposing Raja to win."
            ],
            strategies: [
                "Develop your Ashvas (Knights) and Rathas (Chariots) toward the central 4 castle squares early.",
                "Remember Gaja leaps exactly 2 squares diagonally (it can jump over intervening pieces!).",
                "Guard your Raja's diagonal approaches—Mantri and Gaja work together to spring sudden diagonal traps."
            ]
        ),
        "ashtapada": IndianGameGuide(
            id: "ashtapada",
            historyAndOrigin: "Predating Chaturanga and mentioned in Patanjali's 'Mahābhāshya' (2nd century BCE) and early Buddhist texts, Ashtapada ('eight-footed') is an 8×8 cross-cut spiral race played with 4 cowrie shells.",
            howToPlaySteps: [
                "Setup: Choose 2, 3, or 4 players. Each player starts with 2 pieces in reserve outside their side-center entry.",
                "Cowrie Throw: Throw 4 cowries (1–4 mouths up = 1–4; all 4 backs up = 8 Ashta). Rolling 1, 4, or 8 grants a bonus roll; 2 or 3 ends rolling.",
                "Enter & Spiral: A 1 enters a piece onto your side center. Advance counterclockwise around the outer ring, then inward to the central sanctuary.",
                "Captures & Twins: Landing on a single rival outside a ✕ safe square sends it back to reserve; friendly stacks form immune ×2 twins. First to get all pieces home wins!"
            ],
            strategies: [
                "Use bonus rolls (1/4/8) to enter both pieces and immediately pair them into an immune ×2 twin.",
                "Park lead pieces on ✕ cross-cut safe squares whenever opponents are within 1–4 steps behind.",
                "Save an exact 1 or 2 from your banked throws to land squarely on the central sanctuary."
            ]
        ),
        "dasapada": IndianGameGuide(
            id: "dasapada",
            historyAndOrigin: "Cited in early Buddhist lists alongside Ashtapada, Daśapada ('ten-footed') expands the classical cross-cut spiral race onto a grand 10×10 board of 100 squares.",
            howToPlaySteps: [
                "Setup: Select 2–4 players on the 10×10 grid with marked ✕ corner, side-center, and central safe squares.",
                "Cowrie Throw: Roll 4 cowries (1–4, or 8 on all-backs). 1, 4, and 8 grant bonus rolls.",
                "Spiral Race: Enter on a 1 and spiral counterclockwise from the outer 36-square ring inward to the central sanctuary.",
                "Victory: First player to bring all pieces safely into the center wins."
            ],
            strategies: [
                "Because the outer ring is 36 squares long, prioritize forming a ×2 twin before crossing rival entry zones.",
                "Target the corner ✕ safe squares as mid-ring rest stops between sprints.",
                "Use banked 8s to leap past congested inner rings."
            ]
        ),
        "chomal_ishto": IndianGameGuide(
            id: "chomal_ishto",
            historyAndOrigin: "Beloved across Gujarat (also called Chomal Eshto or Kodis), this compact 5×5 cowrie-shell race uses cross-cut safe squares and fast counterclockwise inward spirals.",
            howToPlaySteps: [
                "Setup: Select 2–4 players on the 5×5 board; each side enters from its mid-edge ✕ square.",
                "Cowrie Throw: Roll 4 cowries (1–4, or 8). Rolling 1/4/8 grants another roll; 2 or 3 switches to Move.",
                "Race & Capture: Enter on 1 and spiral counterclockwise to (2,2). Single rivals outside ✕ squares can be captured.",
                "Victory: First player to land all pieces on the central (2,2) sanctuary wins."
            ],
            strategies: [
                "On a compact 5×5 board, opponents are always close—park on the 4 corner ✕ squares whenever exposed.",
                "Form a ×2 twin on your entry square if you roll multiple 1s in one turn.",
                "Hold a 1 or 2 in your banked throws for exact entry into (2,2)."
            ]
        ),
        "tant_fant": IndianGameGuide(
            id: "tant_fant",
            historyAndOrigin: "A classic 3×3 alignment game from Bengal and eastern India (related to Three Men's Morris), played on a 9-point grid with diagonals.",
            howToPlaySteps: [
                "Setup: 3 Gold pieces start on your bottom row; 3 Sapphire pieces start on the top row.",
                "Move: Slide any friendly piece 1 step along a horizontal, vertical, or diagonal line to an empty point.",
                "Rule: Your starting home row (bottom row) does not count as a win—you must advance onto the board.",
                "Victory: Align all 3 of your pieces in any other row, column, or diagonal."
            ],
            strategies: [
                "Contest the central intersection (row 2, col 2) on your opening move—it participates in 4 winning lines.",
                "Create dual threats where moving 1 piece threatens two different 3-in-a-row completions.",
                "Avoid trapping your own pieces in opposite corners without central support."
            ]
        ),
        "siru_kattam": IndianGameGuide(
            id: "siru_kattam",
            historyAndOrigin: "A New Indian Express account describes Kattam Vilayattu as a three-piece game that continues after placement into sliding play. Siru Kattam is presented here as one explicit 3×3 digital variant; regional rules vary. Reference: https://www.newindianexpress.com/cities/chennai/2026/Sep/07/the-enduring-charm-of-three-in-a-row .",
            howToPlaySteps: [
                "Setup: The board begins empty. You and the opponent each have three pieces in reserve.",
                "Placement: Alternate placing one piece on an empty intersection until all six are placed.",
                "Sliding: Then move one of your pieces to an adjacent empty intersection along a drawn line.",
                "Victory: Make three in a row horizontally, vertically, or diagonally. A repeated position three times or 100 plies without a win is a draw."
            ],
            strategies: [
                "Place toward the center when it supports more than one possible line.",
                "Block an opponent's two-piece line before beginning a slower setup.",
                "During sliding play, avoid repeating a position that gives the opponent the same threat."
            ]
        ),
        "panch_kone_solitaire": IndianGameGuide(
            id: "panch_kone_solitaire",
            historyAndOrigin: "Panch Kone (also called Nakshatra Vilayattu in some descriptions) is a single-player game associated with a five-point-star board; Kreeda lists nine game pieces. Historical setups vary; this app uses a solver-verified digital starting arrangement and documents its own two-link jump rules rather than claiming a universal form. References: https://centreforcontemporaryfolklore.org/2025/05/02/traditional-games-of-tamil-nadu , https://madrasmusings.com/vol-32-no-20/lost-leisure-the-mystery-of-the-pink-granite-stone-with-the-game-of-panch-kone-kapaleeshwarar-temple , and https://kreedagames.com/products/kreeda-punch-kone .",
            howToPlaySteps: [
                "Setup: Ten intersections form the star; nine counters are placed and one marked starting point is empty.",
                "Move: Jump a counter over one adjacent counter to an empty intersection two connected links away.",
                "Capture: Each jump removes the counter that was jumped over; no non-jump move is allowed.",
                "Victory: Continue until exactly one counter remains. The selected starting layout has a verified solution."
            ],
            strategies: [
                "Look for a sequence that preserves at least one jump from the inner pentagon to an outer point.",
                "Avoid clearing an entire branch before its pieces can be used as jump supports.",
                "Work backward from a final counter that can be reached by the last available jump."
            ]
        ),
        "pachisi": IndianGameGuide(
            id: "pachisi",
            historyAndOrigin: "Known as the royal 'National Game of India' ('Pachis' = 25) and played by Emperor Akbar at Fatehpur Sikri, Pachisi uses 6 cowrie shells on a 4-arm cruciform board with Castle safe squares and the central Charkoni.",
            howToPlaySteps: [
                "Six Cowrie Shells: 0 mouths up = 25 (bonus roll), 1 up = 10 (bonus roll), 2–5 up = 2–5, 6 up = 6 (bonus roll).",
                "Grace Entry: Roll a 6, 10, or 25 to exit the central Charkoni onto square 1.",
                "Safe Castles & Captures: Marked Castle squares protect from capture; landing on an opponent elsewhere sends them back to Charkoni and grants a bonus roll.",
                "Victory: First player to return to square 68 (central Charkoni) on an exact throw wins."
            ],
            strategies: [
                "Aim to land on safe Charkoni castle squares during mid-race.",
                "Use high throws (10 and 25) to surge past contested arm junctions.",
                "Track your rival's distance behind you before leaving a safe castle."
            ]
        ),
        "chaupar": IndianGameGuide(
            id: "chaupar",
            historyAndOrigin: "Celebrated in the Mahābhārata and Mughal court chronicles, Chaupar (Chopat) is an older, higher-skill relative of Pachisi played with long 4-sided stick dice (pasa) and invulnerable paired 'jodi' pieces.",
            howToPlaySteps: [
                "Setup: Both players race around the 36-square cruciform cross toward the central sanctuary.",
                "Stick Dice: Tap Roll to cast pasa stick dice (1, 2, 5, or 6).",
                "Jodi Safety: Paired pieces move together and resist single-piece captures.",
                "Victory: Reach square 36 first to claim victory."
            ],
            strategies: [
                "Advance steadily through the cross arms rather than stalling.",
                "Time your safe-square stops so your opponent cannot overtake on a 5 or 6.",
                "Keep track of exact distance remaining to enter square 36 cleanly."
            ]
        ),
        "chaupar_team": IndianGameGuide(
            id: "chaupar_team",
            historyAndOrigin: "This separate digital Chaupar team variant follows the published Masters of Games rules summary; board and dice context are also described by the Penn Museum's W. Norman Brown account. Chaupar has regional variations, so this entry documents one ruleset. References: https://www.mastersofgames.com/rules/pachisi-rules.htm and https://www.penn.museum/sites/expedition/the-indian-games-of-pachisi-chaupar-and-chausar/ .",
            howToPlaySteps: [
                "Setup: Four seats form two opposite-seat teams, with four pieces per seat on the 3×8-arm Charkoni board.",
                "Throw: Roll three long dice; each shows 1, 2, 5, or 6. Chaupar has no bonus throws.",
                "Move: Use any non-empty subset of the rolled values for one piece, or split the dice across multiple pieces during the same turn.",
                "Capture: No castle is safe. A stack can capture only a stack of equal or smaller size; captured pieces return to Charkoni.",
                "Finish: Capture at least one opponent piece before finishing. The first partner must finish all four pieces before the second partner can finish; the first team to bring all eight home wins."
            ],
            strategies: [
                "Coordinate dice splits so both partners can use their pieces efficiently.",
                "Build a stack when crossing an exposed lane, but remember that an equal-or-larger enemy stack can capture it.",
                "Secure a capture before moving a piece into its exact finish position."
            ]
        ),
        "dayakattai": IndianGameGuide(
            id: "dayakattai",
            historyAndOrigin: "A beloved South Indian (Tamil Nadu) spiral-board race game played on a 7×7 (49-square) grid with a pair of 4-sided brass long dice marked 0, 1, 2, 3. Rolling 1 (Daayam), 5, 6, or 12 (double-zero) grants bonus rolls.",
            howToPlaySteps: [
                "Setup: Each player starts with 4 pieces in reserve off the 7×7 spiral board.",
                "Brass Dice: Roll the two 4-sided stick dice ({0,1,2,3} each). Rolling 1 (Daayam), 5, 6, or 12 (0+0) grants an extra roll.",
                "Entry & Safe X Squares: A roll of 1 (Daayam) is required to enter a piece onto your side-center start square. Marked X squares are safe from capture.",
                "Capturing & Pazham: Landing on a single rival outside an X square sends it back to reserve. First to bring all pieces to the central Pazham square wins."
            ],
            strategies: [
                "Use 12-rolls to leap entire cross arms in a single turn.",
                "Anchor on safe malai squares when your opponent is within 1–6 steps.",
                "Stay patient near the finish—exact step calculation wins close endgames."
            ]
        ),
        "pallanguzhi": IndianGameGuide(
            id: "pallanguzhi",
            historyAndOrigin: "A treasured Tamil and South Indian wooden mancala game played on a folding 2×7 board of 14 pits (Kuzhi) with tamarind seeds or cowrie shells, traditionally passed down through family households.",
            howToPlaySteps: [
                "Setup: 14 circular pits (7 Gold on your row, 7 Sapphire on AI's row), each seeded with 4 or 6 tamarind seeds.",
                "Sow: Tap any non-empty Gold pit on your row to pick up its seeds and drop them 1-by-1 counter-clockwise.",
                "Pasu & Capture: Any pit reaching exactly 4 seeds ('Pasu') is claimed by that side's owner; landing just before an empty pit captures the seeds in the pit beyond it!",
                "Victory: When 4 or fewer seeds remain on the board, the player with the higher seed score wins."
            ],
            strategies: [
                "Set up 3-seed pits on your row so your next sow triggers an automatic 4-seed Pasu claim.",
                "Aim to end a sow in a pit followed by an empty pit to sweep a rich opposite-side capture.",
                "Avoid feeding large seed piles into your opponent's 3-seed pits."
            ]
        ),
        "gyan_chauper": IndianGameGuide(
            id: "gyan_chauper",
            historyAndOrigin: "Created in classical India as 'Moksha Patamu' (Game of Knowledge / Karma), Gyan Chauper is the original spiritual precursor to Snakes & Ladders, mapping virtues (Vidya, Dharma) to ladders and vices (Krodha, Ahankara) to snakes.",
            howToPlaySteps: [
                "Setup: Both players start at 0 off the 10×10 boustrophedon board (1 at bottom-left, snaking up to 100 Moksha).",
                "Roll: Tap Roll to cast cowries (1, 2, 3, 4, or 6) and advance square-by-square.",
                "Karma Paths: Landing at the base of a dashed gold Virtue Ladder climbs up; landing on a Karma Snake head slides down.",
                "Victory: Reach square 100 (Vaikuntha / Moksha) on an exact throw first."
            ],
            strategies: [
                "Hope for early climbs on square 4→25 and 13→46 to skip the lower vice belt.",
                "Watch out for the treacherous upper snakes at 87→24 and 97→78.",
                "Near square 96–99, only exact throws advance onto 100."
            ]
        ),
        "carrom_strike": IndianGameGuide(
            id: "carrom_strike",
            historyAndOrigin: "Popularized across the Indian subcontinent in the 18th–20th centuries (with origins linked to Maharajas' courts in Patiala), Carrom is a tabletop strike-and-pocket game played with wooden discs, a red Queen, and a heavy striker.",
            howToPlaySteps: [
                "Setup: Clear your White Carrom men plus the central red Queen (worth 3 points when covered).",
                "Shoot: Tap 'Pocket White' to sink a White disc, or 'Pot Queen' when ready to claim the red Queen.",
                "Cover Rule: After potting the Queen, pocket a White disc to cover and lock in the 3-point bonus.",
                "Victory: Clear all remaining men to win the board."
            ],
            strategies: [
                "Pocket at least a few White discs first to open clear lanes before attempting the Queen.",
                "Always pair your Queen attempt with an immediate White follow-up to secure the cover.",
                "Manage your remaining disc count cleanly to finish without fouls."
            ]
        ),
    ]
}
