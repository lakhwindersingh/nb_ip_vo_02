import Foundation

public enum PatraChakraStandardSuit: String, CaseIterable, Sendable, Codable, Hashable {
    case clubs
    case diamonds
    case hearts
    case spades
    case joker

    public var symbol: String {
        switch self {
        case .clubs: "♣"
        case .diamonds: "♦"
        case .hearts: "♥"
        case .spades: "♠"
        case .joker: "★"
        }
    }

    public var isRed: Bool { self == .diamonds || self == .hearts }
}

public struct PatraChakraStandardCard: Sendable, Hashable, Identifiable {
    public let suit: PatraChakraStandardSuit
    public let rank: Int
    public let deckIndex: Int
    public let copyIndex: Int

    public init(suit: PatraChakraStandardSuit, rank: Int, deckIndex: Int = 0, copyIndex: Int = 0) {
        self.suit = suit
        self.rank = rank
        self.deckIndex = deckIndex
        self.copyIndex = copyIndex
    }

    public var id: String { "\(deckIndex)-\(suit.rawValue)-\(rank)-\(copyIndex)" }
    public var isJoker: Bool { suit == .joker }

    public var rankLabel: String {
        switch rank {
        case 0: "Joker"
        case 11: "J"
        case 12: "Q"
        case 13: "K"
        case 14: "A"
        default: "\(rank)"
        }
    }

    public var displayName: String {
        isJoker ? "Joker" : "\(rankLabel) of \(suit.rawValue.capitalized)"
    }
}

public enum PatraChakraStandardDeck {
    public static let suits: [PatraChakraStandardSuit] = [.clubs, .diamonds, .hearts, .spades]
    private static let maximumGeneratedCards = 4_096

    public static func make(deckCount: Int = 1, jokersPerDeck: Int = 0) -> [PatraChakraStandardCard] {
        guard deckCount > 0, jokersPerDeck >= 0,
              jokersPerDeck <= maximumGeneratedCards - 52 else { return [] }
        let cardsPerDeck = 52 + jokersPerDeck
        guard deckCount <= maximumGeneratedCards / cardsPerDeck else { return [] }
        var cards: [PatraChakraStandardCard] = []
        cards.reserveCapacity(deckCount * cardsPerDeck)
        for deckIndex in 0..<deckCount {
            for suit in suits {
                for rank in 2...14 {
                    cards.append(PatraChakraStandardCard(suit: suit, rank: rank, deckIndex: deckIndex))
                }
            }
            for copyIndex in 0..<jokersPerDeck {
                cards.append(PatraChakraStandardCard(suit: .joker, rank: 0, deckIndex: deckIndex, copyIndex: copyIndex))
            }
        }
        return cards
    }

    public static func deal(seed: UInt64, seats: Int = 4, cardsPerSeat: Int = 13) -> [[PatraChakraStandardCard]] {
        guard seats > 0, cardsPerSeat > 0 else { return [] }
        var deck = make()
        guard cardsPerSeat <= deck.count, seats <= deck.count / cardsPerSeat else { return [] }
        let cardsToDeal = seats * cardsPerSeat
        var rng = SeededRandomGenerator(seed: seed)
        deck.shuffle(using: &rng)
        var hands = Array(repeating: [PatraChakraStandardCard](), count: seats)
        for index in 0..<cardsToDeal {
            hands[index % seats].append(deck[index])
        }
        return hands
    }
}

public struct PatraChakraTrickPlay: Sendable, Hashable {
    public let seat: Int
    public let card: PatraChakraStandardCard

    public init(seat: Int, card: PatraChakraStandardCard) {
        self.seat = seat
        self.card = card
    }
}

public struct PatraChakraPartnershipTrickDeal: Sendable, Hashable {
    public let hands: [[PatraChakraStandardCard]]
    public let trumpIndicatorCard: PatraChakraStandardCard?

    public init(hands: [[PatraChakraStandardCard]], trumpIndicatorCard: PatraChakraStandardCard?) {
        self.hands = hands
        self.trumpIndicatorCard = trumpIndicatorCard
    }
}

public enum PatraChakraTrickEngine {
    public static func partnershipDeal(seed: UInt64, revealedTrumpIndicator: Bool) -> PatraChakraPartnershipTrickDeal? {
        var rng = SeededRandomGenerator(seed: seed)
        var deck = PatraChakraStandardDeck.make()
        deck.shuffle(using: &rng)
        let indicator = revealedTrumpIndicator ? deck.removeFirst() : nil
        if let indicator {
            deck.append(indicator)
            deck.shuffle(using: &rng)
        }

        var hands = Array(repeating: [PatraChakraStandardCard](), count: 4)
        for batchSize in [5, 4, 4] {
            for _ in 0..<batchSize {
                for seat in hands.indices {
                    hands[seat].append(deck.removeFirst())
                }
            }
        }
        return PatraChakraPartnershipTrickDeal(hands: hands, trumpIndicatorCard: indicator)
    }

    public static func legalCards(in hand: [PatraChakraStandardCard], ledSuit: PatraChakraStandardSuit?) -> [PatraChakraStandardCard] {
        guard let ledSuit else { return hand }
        let following = hand.filter { $0.suit == ledSuit }
        return following.isEmpty ? hand : following
    }

    public static func winningPlay(in plays: [PatraChakraTrickPlay], trumpSuit: PatraChakraStandardSuit?) -> PatraChakraTrickPlay? {
        guard let ledSuit = plays.first?.card.suit else { return nil }
        let trumps = trumpSuit.map { suit in plays.filter { $0.card.suit == suit } } ?? []
        let contenders = trumps.isEmpty ? plays.filter { $0.card.suit == ledSuit } : trumps
        return contenders.max { $0.card.rank < $1.card.rank }
    }

    public static func courtPieceDealWinner(trickCounts: [Int]) -> Int? {
        guard trickCounts.count == 4, trickCounts.allSatisfy({ (0...13).contains($0) }) else { return nil }
        let teamOne = trickCounts[0] + trickCounts[2]
        let teamTwo = trickCounts[1] + trickCounts[3]
        guard teamOne + teamTwo == 13 else { return nil }
        return teamOne == teamTwo ? nil : (teamOne > teamTwo ? 0 : 1)
    }

    public static func mendikotDealWinner(tensByTeam: [Int], tricksByTeam: [Int]) -> Int? {
        guard tensByTeam.count == 2, tricksByTeam.count == 2,
              tensByTeam.allSatisfy({ (0...4).contains($0) }),
              tensByTeam.reduce(0, +) == 4,
              tricksByTeam.allSatisfy({ (0...13).contains($0) }),
              tricksByTeam.reduce(0, +) == 13 else { return nil }
        if tensByTeam[0] >= 3 { return 0 }
        if tensByTeam[1] >= 3 { return 1 }
        guard tensByTeam == [2, 2] else { return nil }
        if tricksByTeam[0] == tricksByTeam[1] { return nil }
        return tricksByTeam[0] > tricksByTeam[1] ? 0 : 1
    }
}

public enum TeenPattiHandCategory: Int, Sendable, Codable, Comparable {
    case highCard
    case pair
    case colour
    case sequence
    case pureSequence
    case trail

    public static func < (lhs: TeenPattiHandCategory, rhs: TeenPattiHandCategory) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    public var label: String {
        switch self {
        case .highCard: "High Card"
        case .pair: "Pair"
        case .colour: "Colour"
        case .sequence: "Sequence"
        case .pureSequence: "Pure Sequence"
        case .trail: "Trail"
        }
    }
}

public struct TeenPattiHandRank: Sendable, Equatable, Comparable {
    public let category: TeenPattiHandCategory
    public let tieBreakers: [Int]

    public init(category: TeenPattiHandCategory, tieBreakers: [Int]) {
        self.category = category
        self.tieBreakers = tieBreakers
    }

    public static func < (lhs: TeenPattiHandRank, rhs: TeenPattiHandRank) -> Bool {
        if lhs.category != rhs.category { return lhs.category < rhs.category }
        return lhs.tieBreakers.lexicographicallyPrecedes(rhs.tieBreakers)
    }
}

public enum TeenPattiEngine {
    public static func rank(_ hand: [PatraChakraStandardCard]) -> TeenPattiHandRank? {
        guard hand.count == 3, Set(hand.map(\.id)).count == 3, hand.allSatisfy({ !$0.isJoker }) else { return nil }
        let ranks = hand.map(\.rank).sorted()
        let isTrail = ranks[0] == ranks[2]
        let isColour = Set(hand.map(\.suit)).count == 1
        let isA23 = ranks == [2, 3, 14]
        let isSequence = isA23 || (ranks[1] == ranks[0] + 1 && ranks[2] == ranks[1] + 1)
        let runHigh = isA23 ? 15 : ranks[2]

        if isTrail { return TeenPattiHandRank(category: .trail, tieBreakers: [ranks[2]]) }
        if isSequence && isColour {
            return TeenPattiHandRank(category: .pureSequence, tieBreakers: [runHigh])
        }
        if isSequence { return TeenPattiHandRank(category: .sequence, tieBreakers: [runHigh]) }
        if isColour { return TeenPattiHandRank(category: .colour, tieBreakers: ranks.reversed()) }
        if ranks[0] == ranks[1] {
            return TeenPattiHandRank(category: .pair, tieBreakers: [ranks[0], ranks[2]])
        }
        if ranks[1] == ranks[2] {
            return TeenPattiHandRank(category: .pair, tieBreakers: [ranks[1], ranks[0]])
        }
        return TeenPattiHandRank(category: .highCard, tieBreakers: ranks.reversed())
    }
}

public struct IndianRummyDeal: Sendable {
    public let hands: [[PatraChakraStandardCard]]
    public let stock: [PatraChakraStandardCard]
    public let discardPile: [PatraChakraStandardCard]
    public let indicatorCard: PatraChakraStandardCard
    public let wildRank: Int

    public init(hands: [[PatraChakraStandardCard]], stock: [PatraChakraStandardCard], discardPile: [PatraChakraStandardCard], indicatorCard: PatraChakraStandardCard, wildRank: Int) {
        self.hands = hands
        self.stock = stock
        self.discardPile = discardPile
        self.indicatorCard = indicatorCard
        self.wildRank = wildRank
    }
}

public enum IndianRummyEngine {
    private struct MeldCandidate {
        let mask: UInt16
        let isSequence: Bool
        let isPureSequence: Bool
    }

    public static func deal(seed: UInt64, seats: Int = 4) -> IndianRummyDeal? {
        guard (2...6).contains(seats) else { return nil }
        var rng = SeededRandomGenerator(seed: seed)
        var deck = PatraChakraStandardDeck.make(deckCount: 2, jokersPerDeck: 1)
        deck.shuffle(using: &rng)
        guard let indicator = deck.first else { return nil }
        deck.removeFirst()
        let wildRank = indicator.isJoker ? 14 : indicator.rank
        var hands = Array(repeating: [PatraChakraStandardCard](), count: seats)
        for index in 0..<(seats * 13) {
            hands[index % seats].append(deck[index])
        }
        deck.removeFirst(seats * 13)
        guard let openingDiscard = deck.first else { return nil }
        deck.removeFirst()
        return IndianRummyDeal(hands: hands, stock: deck, discardPile: [openingDiscard], indicatorCard: indicator, wildRank: wildRank)
    }

    public static func isWild(_ card: PatraChakraStandardCard, wildRank: Int) -> Bool {
        card.isJoker || card.rank == wildRank
    }

    public static func isValidDeclaration(_ hand: [PatraChakraStandardCard], wildRank: Int) -> Bool {
        guard hand.count == 13, Set(hand.map(\.id)).count == hand.count else { return false }
        let fullMask = UInt16((1 << hand.count) - 1)
        var candidatesByCard = Array(repeating: [MeldCandidate](), count: hand.count)

        for rawMask in 0...Int(fullMask) {
            let mask = UInt16(rawMask)
            let count = mask.nonzeroBitCount
            guard count >= 3 else { continue }
            let group = hand.indices.compactMap { index in mask & (1 << index) == 0 ? nil : hand[index] }
            let wildCount = group.filter { isWild($0, wildRank: wildRank) }.count
            let natural = group.filter { !isWild($0, wildRank: wildRank) }
            let nonJoker = group.filter { !$0.isJoker }
            let pureSequence = nonJoker.count == count && isSequence(nonJoker, wildCount: 0, totalCount: count)
            let sequence = pureSequence || isSequence(natural, wildCount: wildCount, totalCount: count)
            let set = isSet(natural, totalCount: count)
            guard sequence || set else { continue }
            let candidate = MeldCandidate(mask: mask, isSequence: sequence, isPureSequence: pureSequence)
            for index in hand.indices where mask & (1 << index) != 0 {
                candidatesByCard[index].append(candidate)
            }
        }

        var failedStates: Set<Int> = []
        func partition(_ remaining: UInt16, sequenceCount: Int, hasPureSequence: Bool) -> Bool {
            if remaining == 0 { return sequenceCount >= 2 && hasPureSequence }
            let key = (Int(remaining) << 3) | (min(sequenceCount, 2) << 1) | (hasPureSequence ? 1 : 0)
            if failedStates.contains(key) { return false }
            let firstIndex = remaining.trailingZeroBitCount
            for candidate in candidatesByCard[firstIndex] where candidate.mask & remaining == candidate.mask {
                let nextSequenceCount = sequenceCount + (candidate.isSequence ? 1 : 0)
                if partition(
                    remaining ^ candidate.mask,
                    sequenceCount: min(nextSequenceCount, 2),
                    hasPureSequence: hasPureSequence || candidate.isPureSequence
                ) { return true }
            }
            failedStates.insert(key)
            return false
        }

        return partition(fullMask, sequenceCount: 0, hasPureSequence: false)
    }

    public static func shouldTakeDiscard(_ card: PatraChakraStandardCard, into hand: [PatraChakraStandardCard], wildRank: Int) -> Bool {
        if isWild(card, wildRank: wildRank) { return true }
        return hand.contains { other in
            guard !other.isJoker else { return false }
            if other.rank == card.rank && other.suit != card.suit { return true }
            if other.suit == card.suit {
                let cardRanks = card.rank == 14 ? [1, 14] : [card.rank]
                let otherRanks = other.rank == 14 ? [1, 14] : [other.rank]
                return cardRanks.contains { cr in
                    otherRanks.contains { or in cr != or && abs(cr - or) <= 2 }
                }
            }
            return false
        }
    }

    public static func recommendedDiscardIndex(in hand: [PatraChakraStandardCard], wildRank: Int, excluding excludedIDs: Set<String> = []) -> Int? {
        let candidates = hand.indices.filter { !excludedIDs.contains(hand[$0].id) }
        guard !candidates.isEmpty else { return nil }
        return candidates.min { left, right in
            let leftSupport = supportCount(for: hand[left], in: hand, wildRank: wildRank)
            let rightSupport = supportCount(for: hand[right], in: hand, wildRank: wildRank)
            if leftSupport != rightSupport { return leftSupport < rightSupport }
            return deadwoodValue(hand[left], wildRank: wildRank) > deadwoodValue(hand[right], wildRank: wildRank)
        }
    }

    private static func isSequence(_ natural: [PatraChakraStandardCard], wildCount: Int, totalCount: Int) -> Bool {
        guard totalCount >= 3, totalCount <= 14, natural.count + wildCount == totalCount,
              Set(natural.map(\.suit)).count <= 1 else { return false }
        for start in 1...14 {
            let end = start + totalCount - 1
            guard end <= 14, !(start == 1 && end == 14) else { continue }
            var positions: Set<Int> = []
            var valid = true
            for card in natural {
                let possibleRanks = card.rank == 14 ? [1, 14] : [card.rank]
                guard let position = possibleRanks.first(where: { ($0 >= start && $0 <= end) && !positions.contains($0) }) else {
                    valid = false
                    break
                }
                positions.insert(position)
            }
            if valid && positions.count == natural.count { return true }
        }
        return false
    }

    private static func isSet(_ natural: [PatraChakraStandardCard], totalCount: Int) -> Bool {
        guard (3...4).contains(totalCount), natural.count <= totalCount else { return false }
        guard Set(natural.map(\.rank)).count <= 1,
              Set(natural.map(\.suit)).count == natural.count else { return false }
        return true
    }

    private static func supportCount(for card: PatraChakraStandardCard, in hand: [PatraChakraStandardCard], wildRank: Int) -> Int {
        if isWild(card, wildRank: wildRank) { return 100 }
        return hand.filter { other in
            other.id != card.id && !isWild(other, wildRank: wildRank) &&
            (other.rank == card.rank || (other.suit == card.suit && abs(other.rank - card.rank) <= 2))
        }.count
    }

    private static func deadwoodValue(_ card: PatraChakraStandardCard, wildRank: Int) -> Int {
        if isWild(card, wildRank: wildRank) { return 0 }
        return card.rank >= 10 ? 10 : card.rank
    }
}
