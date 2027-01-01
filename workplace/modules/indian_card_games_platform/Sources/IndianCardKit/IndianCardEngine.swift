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
            let clamped = min(max(n, 1), 10)
            return polarity == .strongHigh10 ? clamped : (11 - clamped)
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

    public func rankName(for entry: IndianCardGameEntry) -> String {
        let usesMughalNames = entry.category == .mughalAndImperial || entry.id == "naksha_ganjifa"
        switch rank {
        case .mirRaja:
            return usesMughalNames ? "Mir" : "Raja"
        case .wazirPradhan:
            return usesMughalNames ? "Wazir" : "Pradhan"
        case .pip(let value):
            return String(value)
        }
    }

    public var power: Int { rank.effectivePower(polarity: suit.polarity) }
}

public enum GanjifaRoundLength: String, CaseIterable, Identifiable, Sendable, Codable {
    case quick12 = "Quick (12)"
    case standard24 = "Standard (24)"
    case fullDeck = "Full Deck"
    public var id: String { rawValue }
}

public enum GanjifaDayNightMode: String, CaseIterable, Identifiable, Sendable, Codable {
    case auto = "Auto"
    case daytime = "Day (Surkh)"
    case nighttime = "Night (Safed)"
    public var id: String { rawValue }
}

public enum GanjifaPlayMode: String, CaseIterable, Identifiable, Sendable, Codable {
    case vsAI = "Vs AI"
    case passAndPlay = "Pass & Play"
    case p2pNearby = "P2P Nearby"
    public var id: String { rawValue }
}

public struct GanjifaGameSettings: Sendable, Equatable, Codable {
    public var customSeatCount: Int?
    public var roundLength: GanjifaRoundLength
    public var dayNightMode: GanjifaDayNightMode
    public var playMode: GanjifaPlayMode
    public var showHukmBadges: Bool
    public var dimIllegalCards: Bool
    public var strictRevokeGuard: Bool

    public init(
        customSeatCount: Int? = nil,
        roundLength: GanjifaRoundLength = .quick12,
        dayNightMode: GanjifaDayNightMode = .auto,
        playMode: GanjifaPlayMode = .vsAI,
        showHukmBadges: Bool = true,
        dimIllegalCards: Bool = true,
        strictRevokeGuard: Bool = true
    ) {
        self.customSeatCount = customSeatCount
        self.roundLength = roundLength
        self.dayNightMode = dayNightMode
        self.playMode = playMode
        self.showHukmBadges = showHukmBadges
        self.dimIllegalCards = dimIllegalCards
        self.strictRevokeGuard = strictRevokeGuard
    }
}

public struct GanjifaMatchSpec: Sendable {
    public let puzzleID: String
    public let level: DifficultyLevel
    public let seed: UInt64
    public let suits: [GanjifaSuit]
    public let allCards: [GanjifaCard]
    public let hands: [[GanjifaCard]]
    public let seatCount: Int
    public let isPartnership: Bool
    public let openingLeadNote: String
    public let openingSeat: Int
    public let openingCardID: String?
}

public enum GanjifaLibrary {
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

    public static func suits(for entry: IndianCardGameEntry) -> [GanjifaSuit] {
        switch entry.id {
        case "mughal_ganjifa_day_night", "chaukas_ganjifa", "teen_pani_ganjifa", "sawantwadi_ganjifa":
            return mughalSuits
        case "naksha_ganjifa":
            return [mughalSuits[0], mughalSuits[2], mughalSuits[4], mughalSuits[5]]
        case "dashabatar_duel_1v1":
            return Array(dashabatarSuits.prefix(3)) + Array(dashabatarSuits.suffix(3))
        case "atharangi_ganjapa":
            return Array(dashabatarSuits.prefix(4)) + Array(dashabatarSuits.suffix(4))
        case "navaratna_9_suit":
            return Array(dashabatarSuits.prefix(9))
        case "dashabatar_avatar_tas", "dashabatar_time_lead", "dasarangi_ganjapa", "ramayana_ganjapa":
            return dashabatarSuits
        case "krishnalila_ganjapa":
            return dashabatarSuits + Array(extraGanjapaSuits.prefix(2))
        case "bararangi_ganjapa", "mysore_chad_ganjifa":
            return dashabatarSuits + Array(extraGanjapaSuits.prefix(2))
        case "solahrangi_navagraha":
            return dashabatarSuits + extraGanjapaSuits
        default:
            return dashabatarSuits
        }
    }

    public static func matchSpec(for entry: IndianCardGameEntry, level: DifficultyLevel, seed: UInt64, settings: GanjifaGameSettings = GanjifaGameSettings()) -> GanjifaMatchSpec {
        let salt: UInt64 = level == .beginner ? 0x1357_9BDF_2468_ACE0 : (level == .intermediate ? 0x2468_ACE0_1357_9BDF : 0x9E37_79B9_7F4A_7C15)
        var rng = SeededRandomGenerator(seed: seed ^ salt)

        let fullSuits = suits(for: entry)
        let openingNote: String
        let preferredLeadSuitID: String
        switch entry.id {
        case "mughal_ganjifa_day_night", "chaukas_ganjifa", "teen_pani_ganjifa", "sawantwadi_ganjifa":
            let hour = Calendar.current.component(.hour, from: Date())
            let isDay: Bool
            switch settings.dayNightMode {
            case .daytime: isDay = true
            case .nighttime: isDay = false
            case .auto: isDay = (6..<18).contains(hour)
            }
            preferredLeadSuitID = isDay ? "surkh" : "safed"
            openingNote = isDay ? "Daytime Lead: Surkh (Solar) Mir opens." : "Nighttime Lead: Safed (Lunar) Mir opens."
        case "naksha_ganjifa":
            preferredLeadSuitID = "taj"
            openingNote = "Quick-Play 4-Suit: Taj Mir opens."
        case "dashabatar_duel_1v1":
            preferredLeadSuitID = "rama"
            openingNote = "1v1 Duel (6 Suits): Rama Raja opens."
        case "atharangi_ganjapa":
            preferredLeadSuitID = "matsya"
            openingNote = "Atharangi (8 Suits): Matsya Raja opens."
        case "navaratna_9_suit":
            preferredLeadSuitID = "matsya"
            openingNote = "Navaratna (9 Suits): Matsya Raja opens."
        case "dashabatar_time_lead":
            let hour = Calendar.current.component(.hour, from: Date())
            if hour >= 6 && hour < 12 {
                preferredLeadSuitID = "rama"
                openingNote = "Morning Time Lead: Rama Raja opens."
            } else if hour >= 12 && hour < 18 {
                preferredLeadSuitID = "narasimha"
                openingNote = "Afternoon Time Lead: Narasimha Raja opens."
            } else {
                preferredLeadSuitID = "matsya"
                openingNote = "Evening/Night Time Lead: Matsya Raja opens."
            }
        case "krishnalila_ganjapa":
            preferredLeadSuitID = "krishna"
            openingNote = "Krishnalila (12 Suits): Krishna Raja opens."
        case "bararangi_ganjapa", "mysore_chad_ganjifa":
            preferredLeadSuitID = "ganesha"
            openingNote = "12-Suit Royal Deal: Ganesha Raja opens."
        case "solahrangi_navagraha":
            preferredLeadSuitID = "surya"
            openingNote = "16-Suit Navagraha: Surya Raja opens."
        default:
            preferredLeadSuitID = "rama"
            openingNote = "Time Lead: Rama Raja opens."
        }

        let seats = max(2, min(5, settings.customSeatCount ?? entry.seatCount))

        // For Quick (12) on large 8..16-suit decks, deal a balanced subset containing the lead suit so players get rich follow-suit battles
        let activeSuits: [GanjifaSuit]
        if settings.roundLength == .quick12 && fullSuits.count > 6 {
            let leadSuit = fullSuits.first(where: { $0.id == preferredLeadSuitID }) ?? fullSuits[0]
            let others = fullSuits.filter { $0.id != leadSuit.id }
            activeSuits = [leadSuit] + Array(others.prefix(max(3, seats)))
        } else {
            activeSuits = fullSuits
        }

        var deck: [GanjifaCard] = []
        for s in activeSuits {
            deck.append(GanjifaCard(suit: s, rank: .mirRaja))
            deck.append(GanjifaCard(suit: s, rank: .wazirPradhan))
            for p in 1...10 {
                deck.append(GanjifaCard(suit: s, rank: .pip(p)))
            }
        }
        deck.shuffle(using: &rng)

        let targetCap: Int = switch settings.roundLength {
        case .quick12: 12
        case .standard24: 24
        case .fullDeck: deck.count / seats
        }
        let cardsPerSeat = max(1, min(targetCap, deck.count / seats))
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

        // Assign openingSeat dynamically to whichever seat actually holds the opening Mir/Raja
        let targetOpeningID = "\(preferredLeadSuitID)_R"
        var resolvedOpeningSeat = 0
        var resolvedCardID: String?
        for s in 0..<seats where hands[s].contains(where: { $0.id == targetOpeningID }) {
            resolvedOpeningSeat = s
            resolvedCardID = targetOpeningID
            break
        }

        let finalNote = resolvedCardID == nil
            ? "\(openingNote) (Short deal — Seat 1 leads.)"
            : openingNote

        return GanjifaMatchSpec(
            puzzleID: entry.id,
            level: level,
            seed: seed,
            suits: fullSuits,
            allCards: dealtCards,
            hands: hands,
            seatCount: seats,
            isPartnership: entry.id == "chaukas_ganjifa" && seats == 4,
            openingLeadNote: finalNote,
            openingSeat: resolvedOpeningSeat,
            openingCardID: resolvedCardID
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
            // Void in led suit: slough lowest overall card (preferring Weak-suit only on equal or lower power)
            let overallMin = legal.min(by: { $0.power < $1.power })
            if let weakLow = legal.filter({ $0.suit.polarity == .weakHigh1 }).min(by: { $0.power < $1.power }),
               let minCard = overallMin, weakLow.power <= minCard.power {
                return weakLow
            }
            return overallMin
        }

        // Leading: prefer guaranteed Hukm card, otherwise highest court card
        if let hukm = legal.first(where: { isHukm($0, playedIDs: playedIDs, allCards: allCards) }) {
            return hukm
        }
        return legal.max(by: { $0.power < $1.power })
    }
}
