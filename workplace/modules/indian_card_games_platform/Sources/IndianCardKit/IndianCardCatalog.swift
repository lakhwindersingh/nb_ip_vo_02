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

public enum CardTraditionCategory: String, Sendable, Codable, CaseIterable {
    case mughalAndImperial = "mughal_and_imperial"
    case dashabatarBishnupur = "dashabatar_bishnupur"
    case odishanGanjapa = "odishan_ganjapa"
    case regionalAndSpecialty = "regional_and_specialty"
    case modernIndian = "modern_indian"

    public var displayName: String {
        switch self {
        case .mughalAndImperial: "Mughal & Imperial Ganjifa (8 Suits)"
        case .dashabatarBishnupur: "Dashabatar Cards (10 Suits)"
        case .odishanGanjapa: "Odishan Ganjapa (8–16 Suits)"
        case .regionalAndSpecialty: "Regional Court & Specialty Variants"
        case .modernIndian: "Popular Indian Card Games"
        }
    }
}

public enum IndianCardGameMechanic: String, Sendable, Codable, Hashable {
    case ganjifaTrickTaking
    case courtPiece
    case mendikot
    case teenPatti
    case indianRummy
}

public struct IndianCardGameEntry: Sendable, Identifiable, Hashable {
    public let id: String
    public let name: String
    public let region: String
    public let suitCount: Int
    public let seatCount: Int
    public let category: CardTraditionCategory
    public let tier: AccessTier
    public let summary: String
    public let playableRulesSummary: String
    public let mechanic: IndianCardGameMechanic

    public init(
        id: String,
        name: String,
        region: String,
        suitCount: Int,
        seatCount: Int,
        category: CardTraditionCategory,
        tier: AccessTier,
        summary: String,
        playableRulesSummary: String,
        mechanic: IndianCardGameMechanic = .ganjifaTrickTaking
    ) {
        self.id = id
        self.name = name
        self.region = region
        self.suitCount = suitCount
        self.seatCount = seatCount
        self.category = category
        self.tier = tier
        self.summary = summary
        self.playableRulesSummary = playableRulesSummary
        self.mechanic = mechanic
    }
}

public struct IndianCardSource: Sendable, Hashable, Identifiable {
    public let title: String
    public let url: URL
    public var id: String { url.absoluteString }

    public init(title: String, url: URL) {
        self.title = title
        self.url = url
    }
}

public struct IndianCardGuide: Sendable, Hashable {
    public let id: String
    public let historyAndOrigin: String
    public let howToPlaySteps: [String]
    public let strategies: [String]
    public let references: [IndianCardSource]

    public init(id: String, historyAndOrigin: String, howToPlaySteps: [String], strategies: [String], references: [IndianCardSource] = []) {
        self.id = id
        self.historyAndOrigin = historyAndOrigin
        self.howToPlaySteps = howToPlaySteps
        self.strategies = strategies
        self.references = references
    }
}

public struct IndianCardCatalog: Sendable {
    public static let shared = IndianCardCatalog()
    public let entries: [IndianCardGameEntry]
    private let byID: [String: IndianCardGameEntry]

    public init(entries: [IndianCardGameEntry] = IndianCardCatalog.defaultEntries) {
        self.entries = entries
        self.byID = Dictionary(uniqueKeysWithValues: entries.map { ($0.id, $0) })
    }

    public func entry(for id: String) -> IndianCardGameEntry? { byID[id] }

    public func guide(for entry: IndianCardGameEntry) -> IndianCardGuide {
        Self.richGuides[entry.id] ?? IndianCardGuide(
            id: entry.id,
            historyAndOrigin: "A ChakraPatra digital deck/rules variant associated with \(entry.region). Historical card formats and local rules varied; this entry's playable conventions are stated separately.",
            howToPlaySteps: [
                "Deal: Distribute cards evenly across \(entry.seatCount) seats.",
                "Opening Lead: The designated Mir/Raja leads to open the round.",
                "Follow Suit: Play counter-clockwise following the led suit and ▲/▼ pip polarity.",
                "Victory: Capture the majority of tricks or trigger a Hukm Sweep."
            ],
            strategies: [
                "Track played Mirs and Wazirs to identify surviving Hukm winners.",
                "Slough low-ranking Weak-suit cards when void in the led suit.",
                "Lead long suits only after drawing out rival court cards."
            ]
        )
    }
}

public extension IndianCardCatalog {
    static let defaultEntries: [IndianCardGameEntry] = [
        // 1. Mughal & Imperial Ganjifa (4)
        IndianCardGameEntry(id: "mughal_ganjifa_day_night", name: "Mughal Ganjifa (Day & Night)", region: "Imperial Delhi", suitCount: 8, seatCount: 3, category: .mughalAndImperial, tier: .free, summary: "96-card 8-suit court trick-taker with Surkh (Day) and Safed (Night) Mir opening leads.", playableRulesSummary: "8 suits × 12 cards (4 Strong ▲, 4 Weak ▼); follow suit counter-clockwise; 5-mistake revoke guard."),
        IndianCardGameEntry(id: "chaukas_ganjifa", name: "Chaukas 4-Player Ganjifa", region: "Deccan & North India", suitCount: 8, seatCount: 4, category: .mughalAndImperial, tier: .paid, summary: "4-seat partnership Ganjifa (2v2 across opposite seats) with shared trick counting.", playableRulesSummary: "24 cards per seat; opposite seats partner; Mir+low 2-card lead; majority of 24 tricks wins."),
        IndianCardGameEntry(id: "teen_pani_ganjifa", name: "Teen Pani Ganjifa", region: "Mughal Courts", suitCount: 8, seatCount: 3, category: .mughalAndImperial, tier: .free, summary: "3-player 96-card court deal (32 cards each) with rapid Hukm void counting.", playableRulesSummary: "32 cards per seat; Strong suits rank 10>1 ▲ while Weak suits rank 1>10 ▼."),
        IndianCardGameEntry(id: "sawantwadi_ganjifa", name: "Sawantwadi Ganjifa", region: "Konkan, Maharashtra", suitCount: 8, seatCount: 3, category: .mughalAndImperial, tier: .paid, summary: "Chitari-lacquered circular deck with royal Bhonsle court iconography.", playableRulesSummary: "8 suits × 12 cards; strict follow-suit counter-clockwise; Hukm Sweep concedes remaining tricks."),

        // 2. Dashabatar Cards (4)
        IndianCardGameEntry(id: "dashabatar_avatar_tas", name: "Dashabatar Avatar Tas", region: "Bishnupur, Bengal", suitCount: 10, seatCount: 5, category: .dashabatarBishnupur, tier: .free, summary: "120-card 10-avatar Vishnu deck (Matsya to Kalki) for 5-player trick-taking.", playableRulesSummary: "10 suits × 12 cards (5 Ekka ▼, 5 Daheli ▲); 24 cards per seat; counter-clockwise play."),
        IndianCardGameEntry(id: "dashabatar_duel_1v1", name: "Dashabatar 1v1 Duel", region: "Bishnupur, Bengal", suitCount: 6, seatCount: 2, category: .dashabatarBishnupur, tier: .free, summary: "Head-to-head tactical Dashabatar deal with full-visibility Hukm counting.", playableRulesSummary: "6 avatar suits (3 Ekka ▼, 3 Daheli ▲); 18 cards each; 10+ tricks or Hukm Sweep wins."),
        IndianCardGameEntry(id: "dashabatar_time_lead", name: "Dashabatar Time & Weather Lead", region: "Bishnupur, Bengal", suitCount: 10, seatCount: 4, category: .dashabatarBishnupur, tier: .paid, summary: "Dynamic almanac lead shifts with solar hour (Rama noon, Narasimha dusk, Matsya night).", playableRulesSummary: "Active time-of-day suit Raja opens; mixed Ekka/Daheli pip polarity."),
        IndianCardGameEntry(id: "navaratna_9_suit", name: "Navaratna 9-Suit Bengal", region: "Bengal", suitCount: 9, seatCount: 3, category: .dashabatarBishnupur, tier: .paid, summary: "108-card 9-gemstone court deck dealt evenly (36 cards each) to 3 players.", playableRulesSummary: "9 suits × 12 cards; clean 36-card hands; highest trick total wins."),

        // 3. Odishan Ganjapa (4)
        IndianCardGameEntry(id: "atharangi_ganjapa", name: "Atharangi Ganjapa (8-Suit)", region: "Raghurajpur, Odisha", suitCount: 8, seatCount: 3, category: .odishanGanjapa, tier: .free, summary: "Bold Pattachitra mineral-pigment 8-suit Odishan circular trick-taker.", playableRulesSummary: "8 suits × 12 cards; alternating ▲/▼ polarity; follow suit counter-clockwise."),
        IndianCardGameEntry(id: "dasarangi_ganjapa", name: "Dasarangi Ganjapa (10-Suit)", region: .init("Raghurajpur, Odisha"), suitCount: 10, seatCount: 4, category: .odishanGanjapa, tier: .paid, summary: "120-card Odishan Dashavatara Pattachitra deck with crimson-ochre rims.", playableRulesSummary: "10 suits × 12 cards; 4-seat deal (30 cards each); Hukm Sweep supported."),
        IndianCardGameEntry(id: "bararangi_ganjapa", name: "Bararangi Ganjapa (12-Suit)", region: "Odisha", suitCount: 12, seatCount: 4, category: .odishanGanjapa, tier: .paid, summary: "144-card 12-suit deck adding Ganesha & Kartikeya alongside the 10 avatars.", playableRulesSummary: "12 suits × 12 cards; Ganesha Raja opens; strict follow-suit rule."),
        IndianCardGameEntry(id: "solahrangi_navagraha", name: "Solahrangi Navagraha (16-Suit)", region: "Odisha", suitCount: 16, seatCount: 4, category: .odishanGanjapa, tier: .paid, summary: "Grand 192-card ceremonial deck with Navagraha planetary suits.", playableRulesSummary: "16 suits × 12 cards; Surya Raja opens; long-suit void management."),

        // 4. Regional Court & Specialty Variants (4)
        IndianCardGameEntry(id: "mysore_chad_ganjifa", name: "Mysore Chad Ganjifa", region: "Mysore, Karnataka", suitCount: 12, seatCount: 4, category: .regionalAndSpecialty, tier: .paid, summary: "Wodeyar royal court Chad deck condensed into 12 richly gilded suits.", playableRulesSummary: "12 suits × 12 cards; Chamundeshwari court conventions; majority tricks wins."),
        IndianCardGameEntry(id: "ramayana_ganjapa", name: "Ramayana Ganjapa", region: "Odisha", suitCount: 10, seatCount: 4, category: .regionalAndSpecialty, tier: .free, summary: "Narrative 10-suit epic deck featuring Rama, Lakshmana, Hanuman & Ravana.", playableRulesSummary: "10 suits × 12 cards; Rama Raja opens; Ekka/Daheli pip polarity."),
        IndianCardGameEntry(id: "krishnalila_ganjapa", name: "Krishnalila Ganjapa", region: "Odisha & Bengal", suitCount: 12, seatCount: 4, category: .regionalAndSpecialty, tier: .paid, summary: "144-card Vrindavan narrative trick-taker with flute & lotus motifs.", playableRulesSummary: "12 suits × 12 cards; Krishna Raja opens; Hukm Sweep enabled."),
        IndianCardGameEntry(id: "naksha_ganjifa", name: "Naksha Quick-Play (4-Suit)", region: "Pan-India", suitCount: 4, seatCount: 3, category: .regionalAndSpecialty, tier: .free, summary: "Streamlined 48-card 4-suit Ganjifa built for brisk 10-minute mobile play.", playableRulesSummary: "4 suits × 12 cards (Taj ▲, Shamsher ▲, Surkh ▼, Chang ▼); 16 cards per seat."),

        // 5. Popular Indian card games with distinct rules (4)
        IndianCardGameEntry(id: "teen_patti", name: "Teen Patti (Practice)", region: "India & South Asia", suitCount: 4, seatCount: 4, category: .modernIndian, tier: .free, summary: "Three-card hand-ranking game with blind/seen choices and practice-only points.", playableRulesSummary: "3 cards per seat; Trail > pure sequence > sequence > colour > pair > high card; no real-money stakes.", mechanic: .teenPatti),
        IndianCardGameEntry(id: "indian_rummy_paplu", name: "Indian Rummy (Paplu)", region: "India, especially Maharashtra", suitCount: 4, seatCount: 4, category: .modernIndian, tier: .free, summary: "Thirteen-card draw-and-discard game built around runs, sets, and a pure sequence.", playableRulesSummary: "Draw and discard; declare with all 13 cards grouped, at least two runs, and one pure run; simulated points only.", mechanic: .indianRummy),
        IndianCardGameEntry(id: "court_piece_rang", name: "Court Piece (Rang)", region: "South Asia", suitCount: 4, seatCount: 4, category: .modernIndian, tier: .free, summary: "Four-player partnership trick-taking with a trump suit chosen from the caller's first five cards.", playableRulesSummary: "Opposite seats partner; follow suit; trump beats led suit; a team takes the deal with 7 or more tricks.", mechanic: .courtPiece),
        IndianCardGameEntry(id: "mendikot", name: "Mendikot", region: "Gujarat & Maharashtra", suitCount: 4, seatCount: 4, category: .modernIndian, tier: .free, summary: "Partnership trick-taking where the four tens decide the deal.", playableRulesSummary: "Opposite seats partner; follow suit; capture 3+ tens to win, or win more tricks if tens split 2–2.", mechanic: .mendikot),
    ]

    static let richGuides: [String: IndianCardGuide] = [
        "mughal_ganjifa_day_night": IndianCardGuide(
            id: "mughal_ganjifa_day_night",
            historyAndOrigin: "Brought to India in the 16th century under Babur and Akbar (cited in Ain-i-Akbari and Humayun-nama), Mughal Ganjifa uses 96 circular cards in 8 Persian court suits.",
            howToPlaySteps: [
                "Deal: Distribute the 96-card deck evenly counter-clockwise across the seats.",
                "Day/Night Lead: Daytime opens with Surkh Mir; Nighttime opens with Safed Mir.",
                "Follow Suit: Players must follow the led suit; Strong suits rank 10>1 (▲) and Weak suits rank 1>10 (▼).",
                "Victory: Capture the majority of tricks or win all remaining tricks via Hukm Sweep."
            ],
            strategies: [
                "Track played Mirs and Wazirs to identify surviving Hukm winners.",
                "Slough low-ranking Weak-suit cards when void in the led suit.",
                "Save your Wazir to trap an opponent's unguarded top pip."
            ]
        ),
        "dashabatar_avatar_tas": IndianCardGuide(
            id: "dashabatar_avatar_tas",
            historyAndOrigin: "Originated at the Malla royal court of Bishnupur (West Bengal, late 16th–17th century) and hand-painted by the Fouzdar family across 120 circular cards depicting Vishnu's 10 avatars.",
            howToPlaySteps: [
                "Deal: All 120 cards are dealt evenly (24 cards each to 5 players).",
                "Opening Lead: Time-of-day suit Raja leads (Rama noon, Narasimha dusk, Matsya night).",
                "Dual Polarity: Matsya–Vamana use Ekka polarity (1 beats 10 ▼); Parashurama–Kalki use Daheli polarity (10 beats 1 ▲).",
                "Victory: Highest trick count at the end of 24 tricks wins."
            ],
            strategies: [
                "Memorize which 5 suits are Ekka (1 is strong) vs Daheli (10 is strong).",
                "Cash Raja leads early before 5-player suit voids appear.",
                "Slough losing Daheli 1s and Ekka 10s whenever void."
            ]
        ),
        "naksha_ganjifa": IndianCardGuide(
            id: "naksha_ganjifa",
            historyAndOrigin: "A condensed 4-suit, 48-card Ganjifa adaptation preserving Taj, Shamsher, Surkh, and Chang for brisk 10-minute tabletop and mobile sessions.",
            howToPlaySteps: [
                "Deal: 48 cards are dealt (16 cards each to 3 players).",
                "Opening Lead: Holder of Taj Mir leads first.",
                "Polarity: Taj & Shamsher rank 10>1 (▲); Surkh & Chang rank 1>10 (▼).",
                "Victory: Capture 9+ tricks or complete a Hukm Sweep."
            ],
            strategies: [
                "With only 4 suits, count all 4 Mirs and Wazirs from trick 1.",
                "Draw out rival Taj cards before cashing Shamsher.",
                "Use Surkh 1 and Chang 1 as surprise Ekka trick winners."
            ]
        ),
        "teen_patti": IndianCardGuide(
            id: "teen_patti",
            historyAndOrigin: "Teen Patti (literally, three cards), also called Flush or Flash, is a widely played Indian card game related to Three Card Brag. The cited rules describe a wagering game; ChakraPatra is a simplified, no-money practice adaptation and its points have no cash value.",
            howToPlaySteps: [
                "Deal: Each seat receives three cards from a standard 52-card deck.",
                "Choose: Continue blind, look at your cards and continue as seen, or fold. ChakraPatra uses fixed simulated contributions for up to three rounds rather than the full traditional staking procedure.",
                "Show: When two seats remain, request a showdown; the higher Teen Patti hand wins. ChakraPatra splits simulated points on a tie.",
                "Rank: Trail, pure sequence, sequence, colour, pair, then high card. A-2-3 is the highest sequence; 2-A-K is not a sequence."
            ],
            strategies: [
                "A trail outranks every sequence, even the highest A-2-3.",
                "Blind play conceals your hand but keeps the simulated contribution lower.",
                "Compare all three ranks when hands share the same category."
            ],
            references: [IndianCardSource(title: "Pagat: Teen Patti", url: URL(string: "https://www.pagat.com/vying/teen_patti.html")!)]
        ),
        "indian_rummy_paplu": IndianCardGuide(
            id: "indian_rummy_paplu",
            historyAndOrigin: "Indian Rummy, also known as Paplu, is popular in India, especially Maharashtra. Regional and house rules vary; ChakraPatra follows the cited 13-card convention with two standard packs plus two printed jokers and uses no wagering.",
            howToPlaySteps: [
                "Deal: Use two standard packs plus two printed jokers. Each seat receives 13 cards; all cards matching the turned-up indicator rank and printed jokers are wild. If the indicator is a joker, ChakraPatra uses a published variation that makes Aces wild.",
                "Turn: Draw one card from the stock or discard pile, then discard one card.",
                "Declare: Group all 13 cards into runs and sets, with at least two runs and at least one pure run using no wild substitute.",
                "End: If the stock is exhausted without a valid declaration, the hand is a draw."
            ],
            strategies: [
                "Complete a pure run early because wild cards cannot replace it.",
                "Keep cards that extend a run or complete a same-rank set.",
                "Track the wild rank and avoid discarding a card that completes an opponent's visible pick."
            ],
            references: [IndianCardSource(title: "Pagat: Indian Rummy / Paplu", url: URL(string: "https://www.pagat.com/rummy/indian.html")!)]
        ),
        "court_piece_rang": IndianCardGuide(
            id: "court_piece_rang",
            historyAndOrigin: "Court Piece (also Coat Piece, Rang, or Rung) is popular across India and Pakistan. Its precise origin is uncertain, so ChakraPatra describes the regional tradition without claiming a single point of origin.",
            howToPlaySteps: [
                "Teams: Four players form two partnerships, seated opposite one another.",
                "Choose trump: The caller chooses a trump suit after seeing their first five cards; the remaining cards are then available to play.",
                "Play: Follow the led suit when possible; otherwise play any card. The highest trump, or highest card of the led suit if no trump is played, wins.",
                "Win: The team that takes at least seven of the thirteen tricks wins this practice deal."
            ],
            strategies: [
                "Choose trump with your long suit and high cards in mind.",
                "Remember which trumps and aces have been played.",
                "Use a low card to avoid overtaking your partner when they are already winning."
            ],
            references: [IndianCardSource(title: "Pagat: Court Piece / Rang", url: URL(string: "https://www.pagat.com/whist/rang.html")!)]
        ),
        "mendikot": IndianCardGuide(
            id: "mendikot",
            historyAndOrigin: "Mendikot is a four-player partnership game played especially in Gujarat and Maharashtra. The cited description notes several trump-selection methods and that published rules may be incomplete; ChakraPatra uses one documented method that shows a random card to set trump, returns it to the pack, and deals afterward.",
            howToPlaySteps: [
                "Teams: Four players form two partnerships, seated opposite one another.",
                "Trump and deal: Show a random card to set trump, return it to the pack, shuffle, then deal thirteen cards to each seat.",
                "Play: Follow suit if possible. The highest trump wins, otherwise the highest card of the led suit takes the trick.",
                "Win: Capture at least three of the four tens. If each team captures two tens, the team with seven or more tricks wins."
            ],
            strategies: [
                "Track the four tens as well as the trump suit.",
                "Preserve trump cards to protect or capture a ten-bearing trick.",
                "If the tens split evenly, use trick count as the tiebreaker."
            ],
            references: [IndianCardSource(title: "Pagat: Mendikot", url: URL(string: "https://www.pagat.com/pointtrk/mendikot.html")!)]
        ),
    ]
}
