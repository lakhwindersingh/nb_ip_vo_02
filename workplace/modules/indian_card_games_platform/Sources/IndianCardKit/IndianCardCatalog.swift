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

    public var displayName: String {
        switch self {
        case .mughalAndImperial: "Mughal & Imperial Ganjifa (8 Suits)"
        case .dashabatarBishnupur: "Dashabatar Cards (10 Suits)"
        case .odishanGanjapa: "Odishan Ganjapa (8–16 Suits)"
        case .regionalAndSpecialty: "Regional Court & Specialty Variants"
        }
    }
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
}

public struct IndianCardGuide: Sendable, Hashable {
    public let id: String
    public let historyAndOrigin: String
    public let howToPlaySteps: [String]
    public let strategies: [String]
    public init(id: String, historyAndOrigin: String, howToPlaySteps: [String], strategies: [String]) {
        self.id = id; self.historyAndOrigin = historyAndOrigin; self.howToPlaySteps = howToPlaySteps; self.strategies = strategies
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
            historyAndOrigin: "Recorded in \(entry.region) circular Ganjifa craft and court traditions (\(entry.suitCount) suits × 12 cards).",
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
    ]
}
