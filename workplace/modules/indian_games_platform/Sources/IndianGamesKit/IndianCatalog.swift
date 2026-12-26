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

public struct IndianCatalog: Sendable {
    public static let shared = IndianCatalog()
    public let entries: [IndianGameEntry]
    private let byID: [String: IndianGameEntry]

    public init(entries: [IndianGameEntry] = IndianCatalog.defaultEntries) {
        self.entries = entries
        self.byID = Dictionary(uniqueKeysWithValues: entries.map { ($0.id, $0) })
    }

    public func entry(for id: String) -> IndianGameEntry? { byID[id] }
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
            ambiguityResolution: "Deduced consensus allows 1-step moves on both arcs and diameters, and captures along straight diameters or contiguous 3-point arcs.",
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

        // 3. Chaturanga & Alignment Strategy (3)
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

        // 4. Cross-Circle Race, Mancala & Karma (6)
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
}
