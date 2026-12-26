import Foundation

public struct SeededRandomGenerator: RandomNumberGenerator, Sendable {
    private var state: UInt64
    public init(seed: UInt64) { self.state = seed == 0 ? 0x9E37_79B9_7F4A_7C15 : seed }
    public mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}

public enum GanjifaPolarity: String, Sendable, Codable, Hashable {
    /// 10 > 9 > ... > 1 below Mir & Wazir (Mughal Strong / Dashabatar Daheli)
    case strongHigh10 = "▲"
    /// 1 > 2 > ... > 10 below Mir & Wazir (Mughal Weak / Dashabatar Ekka)
    case weakHigh1 = "▼"

    public var label: String { self == .strongHigh10 ? "▲ 10>1" : "▼ 1>10" }
}

public struct GanjifaSuit: Sendable, Hashable, Identifiable {
    public let id: String
    public let name: String
    public let emblemAsset: String
    public let polarity: GanjifaPolarity
    public let accentIndex: Int

    public init(id: String, name: String, emblemAsset: String, polarity: GanjifaPolarity, accentIndex: Int) {
        self.id = id
        self.name = name
        self.emblemAsset = emblemAsset
        self.polarity = polarity
        self.accentIndex = accentIndex
    }
}

public enum GanjifaRank: Sendable, Hashable {
    case mirRaja
    case wazirPradhan
    case pip(Int) // 1...10

    public var shortLabel: String {
        switch self {
        case .mirRaja: "R"
        case .wazirPradhan: "P"
        case .pip(let n): "\(n)"
        }
    }

    public var displayName: String {
        switch self {
        case .mirRaja: "Mir / Raja"
        case .wazirPradhan: "Wazir / Pradhan"
        case .pip(let n): "\(n)"
        }
    }

    public func effectivePower(polarity: GanjifaPolarity) -> Int {
        switch self {
        case .mirRaja: return 100
        case .wazirPradhan: return 90
        case .pip(let n):
            return polarity == .strongHigh10 ? n : (11 - n)
        }
    }
}

public struct GanjifaCard: Sendable, Hashable, Identifiable {
    public let id: String
    public let suit: GanjifaSuit
    public let rank: GanjifaRank

    public init(suit: GanjifaSuit, rank: GanjifaRank) {
        self.id = "\(suit.id)_\(rank.shortLabel)"
        self.suit = suit
        self.rank = rank
    }

    public var power: Int { rank.effectivePower(polarity: suit.polarity) }
}

public struct ChakraMatchSpec: Sendable {
    public let puzzleID: String
    public let suits: [GanjifaSuit]
    public let allCards: [GanjifaCard]
    public let hands: [[GanjifaCard]]
    public let seatCount: Int
    public let isPartnership: Bool
    public let openingLeadNote: String
    public let openingSeat: Int
}

public enum ChakraLibrary {
    private static let mughalSuits: [GanjifaSuit] = [
        GanjifaSuit(id: "taj", name: "Taj", emblemAsset: "InGame_Suit_Taj", polarity: .strongHigh10, accentIndex: 0),
        GanjifaSuit(id: "safed", name: "Safed", emblemAsset: "InGame_Suit_Safed", polarity: .strongHigh10, accentIndex: 1),
        GanjifaSuit(id: "shamsher", name: "Shamsher", emblemAsset: "InGame_Suit_Shamsher", polarity: .strongHigh10, accentIndex: 2),
        GanjifaSuit(id: "ghulam", name: "Ghulam", emblemAsset: "InGame_Suit_Taj", polarity: .strongHigh10, accentIndex: 3),
        GanjifaSuit(id: "surkh", name: "Surkh", emblemAsset: "InGame_Suit_Surkh", polarity: .weakHigh1, accentIndex: 4),
        GanjifaSuit(id: "chang", name: "Chang", emblemAsset: "InGame_Suit_Surkh", polarity: .weakHigh1, accentIndex: 5),
        GanjifaSuit(id: "barat", name: "Barat", emblemAsset: "InGame_Suit_Safed", polarity: .weakHigh1, accentIndex: 6),
        GanjifaSuit(id: "qomash", name: "Qomash", emblemAsset: "InGame_Suit_Taj", polarity: .weakHigh1, accentIndex: 7),
    ]

    private static let dashabatarSuits: [GanjifaSuit] = [
        GanjifaSuit(id: "matsya", name: "Matsya", emblemAsset: "InGame_Suit_Matsya", polarity: .weakHigh1, accentIndex: 0),
        GanjifaSuit(id: "kurma", name: "Kurma", emblemAsset: "InGame_Suit_Matsya", polarity: .weakHigh1, accentIndex: 1),
        GanjifaSuit(id: "varaha", name: "Varaha", emblemAsset: "InGame_Suit_Ganesha", polarity: .weakHigh1, accentIndex: 2),
        GanjifaSuit(id: "narasimha", name: "Narasimha", emblemAsset: "InGame_Suit_Shamsher", polarity: .weakHigh1, accentIndex: 3),
        GanjifaSuit(id: "vamana", name: "Vamana", emblemAsset: "InGame_Suit_Safed", polarity: .weakHigh1, accentIndex: 4),
        GanjifaSuit(id: "parashurama", name: "Parashurama", emblemAsset: "InGame_Suit_Shamsher", polarity: .strongHigh10, accentIndex: 5),
        GanjifaSuit(id: "rama", name: "Rama", emblemAsset: "InGame_Suit_Rama", polarity: .strongHigh10, accentIndex: 6),
        GanjifaSuit(id: "krishna", name: "Krishna", emblemAsset: "InGame_Suit_Rama", polarity: .strongHigh10, accentIndex: 7),
        GanjifaSuit(id: "jagannath", name: "Jagannath", emblemAsset: "InGame_Suit_Ganesha", polarity: .strongHigh10, accentIndex: 8),
        GanjifaSuit(id: "kalki", name: "Kalki", emblemAsset: "InGame_Suit_Taj", polarity: .strongHigh10, accentIndex: 9),
    ]

    private static let extraGanjapaSuits: [GanjifaSuit] = [
        GanjifaSuit(id: "ganesha", name: "Ganesha", emblemAsset: "InGame_Suit_Ganesha", polarity: .strongHigh10, accentIndex: 10),
        GanjifaSuit(id: "kartikeya", name: "Kartikeya", emblemAsset: "InGame_Suit_Rama", polarity: .weakHigh1, accentIndex: 11),
        GanjifaSuit(id: "surya", name: "Surya", emblemAsset: "InGame_Suit_Navagraha", polarity: .strongHigh10, accentIndex: 12),
        GanjifaSuit(id: "chandra", name: "Chandra", emblemAsset: "InGame_Suit_Safed", polarity: .weakHigh1, accentIndex: 13),
        GanjifaSuit(id: "mangala", name: "Mangala", emblemAsset: "InGame_Suit_Surkh", polarity: .strongHigh10, accentIndex: 14),
        GanjifaSuit(id: "budha", name: "Budha", emblemAsset: "InGame_Suit_Navagraha", polarity: .weakHigh1, accentIndex: 15),
    ]

    public static func matchSpec(for entry: IndianCardGameEntry, level: DifficultyLevel, seed: UInt64) -> ChakraMatchSpec {
        let salt: UInt64 = level == .beginner ? 0x1357_9BDF_2468_ACE0 : (level == .intermediate ? 0x2468_ACE0_1357_9BDF : 0x9E37_79B9_7F4A_7C15)
        var rng = SeededRandomGenerator(seed: seed ^ salt)

        let suits: [GanjifaSuit]
        let openingNote: String
        switch entry.id {
        case "mughal_ganjifa_day_night", "chaukas_ganjifa", "teen_pani_ganjifa", "sawantwadi_ganjifa":
            suits = mughalSuits
            let hour = Calendar.current.component(.hour, from: Date())
            let isDay = (6..<18).contains(hour)
            openingNote = isDay ? "Daytime Lead: Surkh (Solar) Mir opens." : "Nighttime Lead: Safed (Lunar) Mir opens."
        case "naksha_ganjifa":
            suits = [mughalSuits[0], mughalSuits[2], mughalSuits[4], mughalSuits[5]]
            openingNote = "Quick-Play 4-Suit: Taj Mir opens."
        case "dashabatar_duel_1v1":
            suits = Array(dashabatarSuits.prefix(3)) + Array(dashabatarSuits.suffix(3))
            openingNote = "1v1 Duel (6 Suits): Rama Raja opens."
        case "atharangi_ganjapa":
            suits = Array(dashabatarSuits.prefix(4)) + Array(dashabatarSuits.suffix(4))
            openingNote = "Atharangi (8 Suits): Matsya / Rama opens."
        case "navaratna_9_suit":
            suits = Array(dashabatarSuits.prefix(9))
            openingNote = "Navaratna (9 Suits): Matsya Raja opens."
        case "bararangi_ganjapa", "mysore_chad_ganjifa", "krishnalila_ganjapa":
            suits = dashabatarSuits + Array(extraGanjapaSuits.prefix(2))
            openingNote = "12-Suit Royal Deal: Ganesha / Krishna opens."
        case "solahrangi_navagraha":
            suits = dashabatarSuits + extraGanjapaSuits
            openingNote = "16-Suit Navagraha: Surya Raja opens."
        default:
            suits = dashabatarSuits
            openingNote = "Time Lead: Rama / Matsya Raja opens."
        }

        var deck: [GanjifaCard] = []
        for s in suits {
            deck.append(GanjifaCard(suit: s, rank: .mirRaja))
            deck.append(GanjifaCard(suit: s, rank: .wazirPradhan))
            for p in 1...10 {
                deck.append(GanjifaCard(suit: s, rank: .pip(p)))
            }
        }
        deck.shuffle(using: &rng)

        let seats = max(2, entry.seatCount)
        let cardsPerSeat = min(12, deck.count / seats) // Deal clean 12-trick mobile rounds (full hand parity)
        var hands: [[GanjifaCard]] = Array(repeating: [], count: seats)
        for idx in 0..<(seats * cardsPerSeat) {
            hands[idx % seats].append(deck[idx])
        }
        for s in 0..<seats {
            hands[s].sort { a, b in
                if a.suit.id != b.suit.id { return a.suit.name < b.suit.name }
                return a.power > b.power
            }
        }
        let dealtCards = Array(deck.prefix(seats * cardsPerSeat))

        return ChakraMatchSpec(
            puzzleID: entry.id,
            suits: suits,
            allCards: dealtCards,
            hands: hands,
            seatCount: seats,
            isPartnership: entry.id == "chaukas_ganjifa",
            openingLeadNote: openingNote,
            openingSeat: 0
        )
    }
}

public enum HukmCommandEngine {
    public static func legalCards(in hand: [GanjifaCard], ledSuit: GanjifaSuit?) -> [GanjifaCard] {
        guard let ledSuit else { return hand }
        let matching = hand.filter { $0.suit.id == ledSuit.id }
        return matching.isEmpty ? hand : matching
    }

    public static func isHukm(_ card: GanjifaCard, playedIDs: Set<String>, allCards: [GanjifaCard]) -> Bool {
        let higherRemaining = allCards.contains { other in
            other.suit.id == card.suit.id && !playedIDs.contains(other.id) && other.power > card.power
        }
        return !higherRemaining
    }

    public static func bestPlay(
        hand: [GanjifaCard],
        ledSuit: GanjifaSuit?,
        currentWinningPower: Int?,
        playedIDs: Set<String>,
        allCards: [GanjifaCard]
    ) -> GanjifaCard? {
        let legal = legalCards(in: hand, ledSuit: ledSuit)
        guard !legal.isEmpty else { return nil }

        if let ledSuit, let winPow = currentWinningPower {
            let following = legal.filter { $0.suit.id == ledSuit.id }
            if !following.isEmpty {
                // Economical win: lowest card that beats current trick winner
                if let winner = following.filter({ $0.power > winPow }).min(by: { $0.power < $1.power }) {
                    return winner
                }
                // Cannot win: slough lowest in led suit
                return following.min(by: { $0.power < $1.power })
            }
            // Void in led suit: slough lowest Weak-suit card
            if let weakLow = legal.filter({ $0.suit.polarity == .weakHigh1 }).min(by: { $0.power < $1.power }) {
                return weakLow
            }
            return legal.min(by: { $0.power < $1.power })
        }

        // Leading: prefer guaranteed Hukm card, otherwise highest court card
        if let hukm = legal.first(where: { isHukm($0, playedIDs: playedIDs, allCards: allCards) }) {
            return hukm
        }
        return legal.max(by: { $0.power < $1.power })
    }
}
