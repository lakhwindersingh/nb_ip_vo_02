import Foundation

public enum AccessTier: String, Sendable, Codable, CaseIterable {
    case free
    case paid
}

public enum DifficultyLevel: String, Sendable, Codable, CaseIterable, Identifiable {
    case beginner
    case intermediate
    case expert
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
    public let pieces: [String]
    public let boardSetup: String
    public let howToPlaySteps: [String]
    public let winAndLossRules: [String]
    public let strategies: [String]
    public let references: [IndianCardSource]

    public init(
        id: String,
        historyAndOrigin: String,
        pieces: [String] = [],
        boardSetup: String = "",
        howToPlaySteps: [String],
        winAndLossRules: [String] = [],
        strategies: [String],
        references: [IndianCardSource] = []
    ) {
        self.id = id
        self.historyAndOrigin = historyAndOrigin
        self.pieces = pieces
        self.boardSetup = boardSetup
        self.howToPlaySteps = howToPlaySteps
        self.winAndLossRules = winAndLossRules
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

    private static func courtCardTitles(for entry: IndianCardGameEntry) -> (lower: String, upper: String) {
        if entry.category == .mughalAndImperial || entry.id == "naksha_ganjifa" {
            return ("Wazir", "Mir")
        }
        return ("Pradhan (also called Mantri)", "Raja")
    }

    public func guide(for entry: IndianCardGameEntry) -> IndianCardGuide {
        let courtCards = Self.courtCardTitles(for: entry)
        let base = Self.richGuides[entry.id] ?? IndianCardGuide(
            id: entry.id,
            historyAndOrigin: Self.variantHistory[entry.id] ?? "\(entry.name) is presented as a \(entry.region) card-game profile. Historical decks and local rules varied; the card inventory and playable conventions below describe this app's implementation rather than a single universal ruleset.",
            howToPlaySteps: [
                "Deal: Distribute cards evenly across \(entry.seatCount) seats counter-clockwise.",
                "Opening Lead: The designated \(courtCards.upper) holder leads the opening card.",
                "Follow Suit: Players must follow the led suit if holding one, respecting ▲ (Strong 10>1) and ▼ (Weak 1>10) polarity.",
                "Winning Tricks: Highest-ranking card of the led suit wins the trick and leads next.",
                "Hukm Sweep: Once all remaining cards in your hand are guaranteed top Hukm winners, claim a Hukm Sweep.",
                "Round End: Total captured tricks are compared across all seats or partnerships.",
                "Variant conventions: \(entry.playableRulesSummary)"
            ],
            strategies: [
                "Track played \(courtCards.upper)s and \(courtCards.lower)s to identify surviving Hukm winners.",
                "Slough low-ranking Weak-suit cards when void in the led suit.",
                "Lead long suits only after drawing out rival \(courtCards.lower) cards."
            ]
        )

        let derivedPieces: [String]
        let derivedSetup: String
        let derivedWinLoss: [String]
        let standardDeckTypes = [
            "Suits: Clubs, Diamonds, Hearts, and Spades.",
            "Each suit has 13 ranks: Ace, King, Queen, Jack, and 10 down through 2."
        ]
        let courtCardDetails = entry.category == .dashabatarBishnupur
            ? "Dashabatar court cards: Pradhan (also called Mantri) is the minister/counsellor; Raja is the king. Both depict the suit's avatar."
            : (entry.category == .mughalAndImperial || entry.id == "naksha_ganjifa"
                ? "Mughal court cards: Wazir is the minister and Mir is the king."
                : "This app's court-card labels for the variant are \(courtCards.lower) and \(courtCards.upper); regional traditions may differ.")

        switch entry.mechanic {
        case .teenPatti:
            derivedPieces = [
                "Standard 52-card deck; Ace is high and 2 is low."
            ] + standardDeckTypes + [
                "Practice-only point chips (1 point Blind, 2 points Seen; no real-money stakes)."
            ]
            derivedSetup = "4 seats around the table. Each seat posts 1 ante point into the practice pot and receives 3 face-down cards."
            derivedWinLoss = [
                "Win: Hold the highest 3-card hand at Showdown (Trail > Pure Sequence > Sequence > Colour > Pair > High Card), or be the last active seat after rivals fold.",
                "Loss: Folding forfeits your pot contribution; losing a Showdown awards the pot to the highest hand."
            ]
        case .indianRummy:
            derivedPieces = [
                "Two standard 52-card decks plus 2 printed Jokers (106 cards total).",
                "Each pack contains Clubs, Diamonds, Hearts, and Spades, with Ace, King, Queen, Jack, and 10 down through 2 in each suit.",
                "1 randomly cut Wild Rank indicator card (all cards of that rank act as wilds)."
            ]
            derivedSetup = "4 seats dealt 13 cards each. Remaining cards form the face-down stock with 1 face-up card starting the discard pile."
            derivedWinLoss = [
                "Win: First player to declare all 13 cards grouped into valid runs/sets, including at least 2 sequences and 1 Pure Sequence (no printed jokers).",
                "Loss: An opponent declares a valid 13-card hand first, or stock play resolves against your deadwood."
            ]
        case .courtPiece:
            derivedPieces = [
                "Standard 52-card deck; Ace is high and 2 is low."
            ] + standardDeckTypes + [
                "Trump Suit (Rang) token selected by Seat 1 from their opening 5 cards."
            ]
            derivedSetup = "4 seats in 2 fixed partnerships (Seats 1 & 3 vs. Seats 2 & 4). First batch of 5 cards is dealt so Seat 1 chooses Trump, then 8 more cards per seat (13 each)."
            derivedWinLoss = [
                "Win: Your partnership captures 7 or more of the 13 tricks.",
                "Loss: The opposing partnership reaches 7 or more tricks first."
            ]
        case .mendikot:
            derivedPieces = [
                "Standard 52-card deck; Ace is high and 2 is low."
            ] + standardDeckTypes + [
                "The four 10s are the named Mendikot scoring cards (one in each suit).",
                "1 cut trump indicator card."
            ]
            derivedSetup = "4 seats in 2 partnerships (Seats 1 & 3 vs. Seats 2 & 4), dealt 13 cards each with trump determined by the cut indicator."
            derivedWinLoss = [
                "Win: Your partnership captures 3 or 4 Tens (or wins 7+ tricks if Tens split 2–2).",
                "Loss: Opponents capture 3+ Tens, or take more tricks on a 2–2 Ten split."
            ]
        case .ganjifaTrickTaking:
            let cardTotal = entry.suitCount * 12
            let perSeat = cardTotal / max(1, entry.seatCount)
            derivedPieces = [
                "Full deck: \(cardTotal) circular Ganjifa cards across \(entry.suitCount) suits.",
                "Each suit contains pip cards 1–10, one \(courtCards.lower), and one \(courtCards.upper).",
                courtCardDetails,
                "Suit inventory and pip-card polarity in this playable variant:"
            ] + GanjifaLibrary.suits(for: entry).map { suit in
                "\(suit.name): pip cards 1–10, \(courtCards.lower), \(courtCards.upper) (\(suit.polarity.label))."
            }
            derivedSetup = "\(entry.seatCount) seats around the circular mat, dealt \(perSeat) cards per seat counter-clockwise. \(entry.id == "chaukas_ganjifa" ? "Opposite seats play as 2v2 partners." : "Each seat plays individually.")"
            derivedWinLoss = [
                "Win: Capture strictly more tricks than any rival seat\(entry.id == "chaukas_ganjifa" ? " (or opposing partnership)" : ""), or claim a guaranteed Hukm Sweep.",
                "Loss: Finish behind on tricks, commit 5 revoke mistakes under Strict Revoke Guard, or tie without outscoring opponents."
            ]
        }

        return IndianCardGuide(
            id: base.id,
            historyAndOrigin: base.historyAndOrigin,
            pieces: base.pieces.isEmpty ? derivedPieces : base.pieces,
            boardSetup: base.boardSetup.isEmpty ? derivedSetup : base.boardSetup,
            howToPlaySteps: base.howToPlaySteps,
            winAndLossRules: base.winAndLossRules.isEmpty ? derivedWinLoss : base.winAndLossRules,
            strategies: base.strategies,
            references: base.references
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

    static let variantHistory: [String: String] = [
        "chaukas_ganjifa": "Chaukas is presented here as a four-seat partnership adaptation of an eight-suit Ganjifa deck. Regional Ganjifa rules varied; the opposite-seat teams and this app's lead convention describe this digital ruleset, not a single historically universal Chaukas standard.",
        "teen_pani_ganjifa": "Teen Pani is represented as a three-player Ganjifa deal using the eight-suit court-card family. The title and three-seat format identify this app's variant; a separate historical rules standard is not asserted.",
        "sawantwadi_ganjifa": "Sawantwadi in Maharashtra is associated with a continuing tradition of hand-painted Ganjifa cards. This app's Sawantwadi profile uses its eight-suit digital deck and adapted trick rules; local deck art and play conventions have varied.",
        "dashabatar_duel_1v1": "Dashabatar cards are associated with the Bishnupur tradition and depict Vishnu's avatar forms. This app's two-player mode is a six-suit digital subset of that family, rather than a claim that six suits define a historical Dashabatar deck.",
        "dashabatar_time_lead": "Dashabatar Ganjifa is associated with circular cards depicting Vishnu's avatars. The time-based opening lead is this app's playable adaptation layered onto a ten-suit avatar deck, not a claim about a universally documented historical rule.",
        "navaratna_9_suit": "Navaratna means nine gems. This app's nine-suit mode is a Navaratna-themed digital adaptation that currently uses nine suits from its Dashabatar family; it does not assert a standardized historical nine-gem suit inventory.",
        "atharangi_ganjapa": "Atharangi is presented as an eight-suit Odishan Ganjapa profile. The app selects eight suits from its avatar-family inventory; historical Ganjapa decks and suit counts differ by place and maker.",
        "dasarangi_ganjapa": "Dasarangi is presented as a ten-suit Odishan Ganjapa profile using the app's Dashabatar suit family. The digital deck description below records its implemented cards without claiming every historical deck followed this exact inventory.",
        "bararangi_ganjapa": "Bararangi is represented here as a twelve-suit Ganjapa adaptation: the ten avatar-family suits plus Ganesha and Kartikeya. This is the app's playable composition; regional painted decks may use different suit sets.",
        "solahrangi_navagraha": "Solahrangi Navagraha is presented as a sixteen-suit digital Ganjapa adaptation. Its implemented inventory combines ten avatar-family suits with Ganesha, Kartikeya, Surya, Chandra, Mangala, and Budha; it is not asserted as a canonical historical Navagraha deck.",
        "mysore_chad_ganjifa": "Mysore Chad is presented as a Karnataka-inspired Ganjifa profile. The current digital ruleset uses the ten avatar-family suits plus Ganesha and Kartikeya; the app does not claim that this is a definitive historical Mysore Chad deck.",
        "ramayana_ganjapa": "Ramayana Ganjapa is presented as an epic-themed digital card profile with Rama as its opening lead. The current engine uses the ten-suit Dashabatar inventory, so the suit list below reflects the implementation rather than a separate historically standardized Ramayana deck.",
        "krishnalila_ganjapa": "Krishnalila Ganjapa is presented as a Krishna-themed narrative profile. Its implemented twelve-suit deck combines the ten avatar-family suits with Ganesha and Kartikeya, and uses Krishna as the opening lead; regional card traditions vary."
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
            historyAndOrigin: "Bishnupur Dashabatar Tash is an ancient Bengali form of Ganjifa associated with the town's card-making tradition. This app presents a 120-card, ten-suit profile depicting Vishnu's avatars; historical decks and local play conventions can vary.",
            howToPlaySteps: [
                "Deal: All 120 cards are dealt evenly (24 cards each to 5 players).",
                "Court rank: Raja is the highest card in a suit, Pradhan (also called Mantri) is next, then the ten pip cards follow that suit's Ekka or Daheli order.",
                "Opening Lead: This app's Dashabatar Avatar Tas profile opens with Rama Raja.",
                "Dual Polarity: Matsya–Vamana use Ekka polarity (1 beats 10 ▼); Parashurama–Kalki use Daheli polarity (10 beats 1 ▲).",
                "Victory: Highest trick count at the end of 24 tricks wins."
            ],
            strategies: [
                "Memorize which 5 suits are Ekka (1 is strong) vs Daheli (10 is strong).",
                "Track the Raja and Pradhan/Mantri in each suit; cash a Raja lead before 5-player suit voids appear.",
                "Slough losing Daheli 1s and Ekka 10s whenever void."
            ],
            references: [
                IndianCardSource(title: "The World of Playing Cards: Bengali Dashavatar Ganjifa", url: URL(string: "https://www.wopc.co.uk/india/dashabatar-tash")!),
                IndianCardSource(title: "Ashmolean Museum: Persian and Indian Playing Cards", url: URL(string: "https://blogs.ashmolean.org/easternart/2017/11/02/persian-and-indian-playing-cards/")!)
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
            historyAndOrigin: "Teen Patti (literally, three cards), also called Flush or Flash, is a widely played Indian card game related to Three Card Brag. The cited rules describe a wagering game; Ganjifa is a simplified, no-money practice adaptation and its points have no cash value.",
            howToPlaySteps: [
                "Deal: Each seat receives three cards from a standard 52-card deck.",
                "Choose: Continue blind, look at your cards and continue as seen, or fold. Ganjifa uses fixed simulated contributions for up to three rounds rather than the full traditional staking procedure.",
                "Show: When two seats remain, request a showdown; the higher Teen Patti hand wins. Ganjifa splits simulated points on a tie.",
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
            historyAndOrigin: "Indian Rummy, also known as Paplu, is popular in India, especially Maharashtra. Regional and house rules vary; Ganjifa follows the cited 13-card convention with two standard packs plus two printed jokers and uses no wagering.",
            howToPlaySteps: [
                "Deal: Use two standard packs plus two printed jokers. Each seat receives 13 cards; all cards matching the turned-up indicator rank and printed jokers are wild. If the indicator is a joker, Ganjifa uses a published variation that makes Aces wild.",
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
            historyAndOrigin: "Court Piece (also Coat Piece, Rang, or Rung) is popular across India and Pakistan. Its precise origin is uncertain, so Ganjifa describes the regional tradition without claiming a single point of origin.",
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
            historyAndOrigin: "Mendikot is a four-player partnership game played especially in Gujarat and Maharashtra. The cited description notes several trump-selection methods and that published rules may be incomplete; Ganjifa uses one documented method that shows a random card to set trump, returns it to the pack, and deals afterward.",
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
