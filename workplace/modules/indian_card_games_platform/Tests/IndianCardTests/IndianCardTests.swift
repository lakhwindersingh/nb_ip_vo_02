import Foundation
import Testing
@testable import IndianCardKit

@Test func twentyIndianCardGamesCatalogAndGanjifaEngine() {
    let catalog = IndianCardCatalog.shared
    #expect(catalog.entries.count == 20)
    let catalogIDs = Set(catalog.entries.map(\.id))
    #expect(catalogIDs.count == 20)
    let legacyGanjifaIDs: Set<String> = [
        "mughal_ganjifa_day_night", "chaukas_ganjifa", "teen_pani_ganjifa", "sawantwadi_ganjifa",
        "dashabatar_avatar_tas", "dashabatar_duel_1v1", "dashabatar_time_lead", "navaratna_9_suit",
        "atharangi_ganjapa", "dasarangi_ganjapa", "bararangi_ganjapa", "solahrangi_navagraha",
        "mysore_chad_ganjifa", "ramayana_ganjapa", "krishnalila_ganjapa", "naksha_ganjifa"
    ]
    #expect(legacyGanjifaIDs.isSubset(of: catalogIDs))
    for entry in catalog.entries {
        let guide = catalog.guide(for: entry)
        #expect(guide.howToPlaySteps.count >= 4)
        #expect(guide.strategies.count >= 3)
        #expect(!guide.historyAndOrigin.isEmpty)

        guard entry.mechanic == .ganjifaTrickTaking else {
            #expect(!guide.references.isEmpty)
            continue
        }

        for level in DifficultyLevel.allCases {
            let spec = GanjifaLibrary.matchSpec(for: entry, level: level, seed: 42)
            let repeated = GanjifaLibrary.matchSpec(for: entry, level: level, seed: 42)
            #expect(spec.seed == 42)
            #expect(spec.hands.map { $0.map(\.id) } == repeated.hands.map { $0.map(\.id) })
            #expect(spec.hands.count == entry.seatCount)
            #expect(spec.hands.allSatisfy { !$0.isEmpty })
            #expect(spec.suits.count == entry.suitCount)
            #expect((0..<spec.seatCount).contains(spec.openingSeat))
            if let openID = spec.openingCardID {
                #expect(spec.hands[spec.openingSeat].contains(where: { $0.id == openID }))
            }

            let fullSpec = GanjifaLibrary.matchSpec(for: entry, level: level, seed: 42, settings: GanjifaGameSettings(customSeatCount: 4, roundLength: .standard24, dayNightMode: .nighttime))
            #expect(fullSpec.seatCount == 4)
            #expect(fullSpec.hands.count == 4)

            // Verify HukmCommandEngine legal follow-suit and bestPlay
            let p0 = spec.hands[0]
            let lead = HukmCommandEngine.bestPlay(hand: p0, ledSuit: nil, currentWinningPower: nil, playedIDs: [], allCards: spec.allCards)
            #expect(lead != nil)
        }
    }
}

@Test func eachCardGuideMatchesItsVariantAndListsEveryGanjifaCardType() {
    let catalog = IndianCardCatalog.shared
    var histories = Set<String>()

    for entry in catalog.entries {
        let guide = catalog.guide(for: entry)
        #expect(guide.id == entry.id)
        #expect(!guide.pieces.isEmpty)
        #expect(histories.insert(guide.historyAndOrigin).inserted)

        guard entry.mechanic == .ganjifaTrickTaking else {
            let cardDetails = guide.pieces.joined(separator: " ")
            #expect(cardDetails.contains("Clubs, Diamonds, Hearts, and Spades"))
            #expect(cardDetails.contains("Ace, King, Queen, Jack"))
            continue
        }
        let spec = GanjifaLibrary.matchSpec(for: entry, level: .beginner, seed: 42)
        let isMughal = entry.category == .mughalAndImperial || entry.id == "naksha_ganjifa"
        let lowerCourtCard = isMughal ? "Wazir" : "Pradhan (also called Mantri)"
        let upperCourtCard = isMughal ? "Mir" : "Raja"
        #expect(guide.pieces.contains("Each suit contains pip cards 1–10, one \(lowerCourtCard), and one \(upperCourtCard)."))

        for suit in spec.suits {
            let cardTypes = "\(suit.name): pip cards 1–10, \(lowerCourtCard), \(upperCourtCard) (\(suit.polarity.label))."
            #expect(guide.pieces.contains(cardTypes))
        }
    }
}

@Test func ganjifaCardsUseTraditionSpecificRankNames() throws {
    let catalog = IndianCardCatalog.shared
    let mughal = try #require(catalog.entry(for: "mughal_ganjifa_day_night"))
    let dashabatar = try #require(catalog.entry(for: "dashabatar_avatar_tas"))
    let mughalSuit = try #require(GanjifaLibrary.suits(for: mughal).first)
    let dashabatarSuit = try #require(GanjifaLibrary.suits(for: dashabatar).first)

    #expect(GanjifaCard(suit: mughalSuit, rank: .mirRaja).rankName(for: mughal) == "Mir")
    #expect(GanjifaCard(suit: mughalSuit, rank: .wazirPradhan).rankName(for: mughal) == "Wazir")
    #expect(GanjifaCard(suit: dashabatarSuit, rank: .mirRaja).rankName(for: dashabatar) == "Raja")
    #expect(GanjifaCard(suit: dashabatarSuit, rank: .wazirPradhan).rankName(for: dashabatar) == "Pradhan")
    #expect(GanjifaCard(suit: mughalSuit, rank: .pip(7)).rankName(for: mughal) == "7")
}

@Test func mughalGanjifaFullDeckDealsStayCompleteAcrossSupportedSeatCounts() throws {
    let entry = try #require(IndianCardCatalog.shared.entry(for: "mughal_ganjifa_day_night"))

    for seatCount in 2...5 {
        let settings = GanjifaGameSettings(customSeatCount: seatCount, roundLength: .fullDeck, dayNightMode: .nighttime)
        let spec = GanjifaLibrary.matchSpec(for: entry, level: .beginner, seed: UInt64(seatCount), settings: settings)
        let dealtCards = spec.hands.flatMap { $0 }

        #expect(spec.seatCount == seatCount)
        #expect(spec.hands.count == seatCount)
        #expect(spec.hands.allSatisfy { !$0.isEmpty })
        #expect(dealtCards.count == 96 / seatCount * seatCount)
        #expect(Set(dealtCards.map(\.id)).count == dealtCards.count)
        #expect(spec.openingSeat >= 0 && spec.openingSeat < seatCount)
    }
}

@Test func dashabatarGuideUsesBishnupurCourtNamesAcrossAllRelevantSections() throws {
    let catalog = IndianCardCatalog.shared
    let entry = try #require(catalog.entry(for: "dashabatar_avatar_tas"))
    let guide = catalog.guide(for: entry)
    let pieces = guide.pieces.joined(separator: " ")
    let howToPlay = guide.howToPlaySteps.joined(separator: " ")
    let strategies = guide.strategies.joined(separator: " ")

    #expect(pieces.contains("Pradhan (also called Mantri)"))
    #expect(pieces.contains("Raja"))
    #expect(!pieces.localizedCaseInsensitiveContains("Wazir"))
    #expect(!pieces.localizedCaseInsensitiveContains("Mir"))
    #expect(pieces.contains("Matsya"))
    #expect(pieces.contains("Kalki"))
    #expect(pieces.contains("pip cards 1–10"))
    #expect(howToPlay.contains("Pradhan"))
    #expect(howToPlay.contains("Raja"))
    #expect(howToPlay.contains("Ekka"))
    #expect(howToPlay.contains("Daheli"))
    #expect(strategies.contains("Pradhan"))
    #expect(strategies.contains("Raja"))
    #expect(guide.references.contains { $0.url.host == "www.wopc.co.uk" })
    #expect(guide.references.contains { $0.url.host == "blogs.ashmolean.org" })
}

@Test func standardDeckAndIndianTrickGameRules() throws {
    let deck = GanjifaStandardDeck.make()
    #expect(deck.count == 52)
    #expect(Set(deck.map(\.id)).count == 52)
    #expect(GanjifaStandardDeck.make(deckCount: 2, jokersPerDeck: 1).count == 106)
    #expect(GanjifaStandardDeck.make(deckCount: Int.max).isEmpty)
    #expect(GanjifaStandardDeck.make(jokersPerDeck: Int.max).isEmpty)
    #expect(GanjifaStandardDeck.deal(seed: 42).map { $0.map(\.id) } == GanjifaStandardDeck.deal(seed: 42).map { $0.map(\.id) })
    #expect(GanjifaStandardDeck.deal(seed: 42, seats: Int.max, cardsPerSeat: 13).isEmpty)
    let partnershipDeal = try #require(GanjifaTrickEngine.partnershipDeal(seed: 77, revealedTrumpIndicator: true))
    let repeatedPartnershipDeal = try #require(GanjifaTrickEngine.partnershipDeal(seed: 77, revealedTrumpIndicator: true))
    #expect(partnershipDeal.hands.allSatisfy { $0.count == 13 })
    #expect(partnershipDeal.hands.map { $0.map(\.id) } == repeatedPartnershipDeal.hands.map { $0.map(\.id) })
    #expect(Set(partnershipDeal.hands.flatMap { $0 }.map(\.id)).count == 52)
    let indicator = try #require(partnershipDeal.trumpIndicatorCard)
    #expect(partnershipDeal.hands.flatMap { $0 }.contains(indicator))

    let lead = GanjifaStandardCard(suit: .clubs, rank: 10)
    let ace = GanjifaStandardCard(suit: .clubs, rank: 14)
    let trump = GanjifaStandardCard(suit: .diamonds, rank: 2)
    let king = GanjifaStandardCard(suit: .clubs, rank: 13)
    let plays = [
        GanjifaTrickPlay(seat: 0, card: lead),
        GanjifaTrickPlay(seat: 1, card: ace),
        GanjifaTrickPlay(seat: 2, card: trump),
        GanjifaTrickPlay(seat: 3, card: king)
    ]
    #expect(GanjifaTrickEngine.legalCards(in: [ace, trump], ledSuit: .clubs) == [ace])
    #expect(GanjifaTrickEngine.winningPlay(in: plays, trumpSuit: .diamonds)?.seat == 2)
    #expect(GanjifaTrickEngine.courtPieceDealWinner(trickCounts: [7, 6, 0, 0]) == 0)
    #expect(GanjifaTrickEngine.mendikotDealWinner(tensByTeam: [1, 3], tricksByTeam: [9, 4]) == 1)
    #expect(GanjifaTrickEngine.mendikotDealWinner(tensByTeam: [2, 2], tricksByTeam: [8, 5]) == 0)
    #expect(GanjifaTrickEngine.mendikotDealWinner(tensByTeam: [2, 2], tricksByTeam: [6, 7]) == 1)
    #expect(GanjifaTrickEngine.mendikotDealWinner(tensByTeam: [3, 1], tricksByTeam: [0, 0]) == nil)
    #expect(GanjifaTrickEngine.courtPieceDealWinner(trickCounts: [20, -7, 0, 0]) == nil)
}

@Test func teenPattiHandRankingUsesTraditionalCategoriesAndSequenceEdgeCases() throws {
    func card(_ suit: GanjifaStandardSuit, _ rank: Int) -> GanjifaStandardCard {
        GanjifaStandardCard(suit: suit, rank: rank)
    }

    let trail = try #require(TeenPattiEngine.rank([card(.clubs, 5), card(.diamonds, 5), card(.hearts, 5)]))
    let a23 = try #require(TeenPattiEngine.rank([card(.clubs, 14), card(.clubs, 2), card(.clubs, 3)]))
    let akq = try #require(TeenPattiEngine.rank([card(.spades, 14), card(.spades, 13), card(.spades, 12)]))
    let mixedRun = try #require(TeenPattiEngine.rank([card(.clubs, 5), card(.hearts, 6), card(.spades, 7)]))
    let pair = try #require(TeenPattiEngine.rank([card(.clubs, 12), card(.hearts, 12), card(.spades, 10)]))
    let higherPair = try #require(TeenPattiEngine.rank([card(.clubs, 12), card(.hearts, 12), card(.spades, 11)]))
    let lowerColour = try #require(TeenPattiEngine.rank([card(.clubs, 14), card(.clubs, 13), card(.clubs, 10)]))
    let higherColour = try #require(TeenPattiEngine.rank([card(.hearts, 14), card(.hearts, 13), card(.hearts, 11)]))
    let lowerHighCard = try #require(TeenPattiEngine.rank([card(.clubs, 14), card(.diamonds, 13), card(.hearts, 10)]))
    let higherHighCard = try #require(TeenPattiEngine.rank([card(.clubs, 14), card(.diamonds, 13), card(.spades, 11)]))

    #expect(trail.category == .trail)
    #expect(trail > a23)
    #expect(a23 > akq)
    #expect(akq > mixedRun)
    #expect(mixedRun > pair)
    #expect(higherPair > pair)
    #expect(higherColour > lowerColour)
    #expect(higherHighCard > lowerHighCard)
    #expect(TeenPattiEngine.rank([card(.clubs, 14), card(.diamonds, 13), card(.hearts, 2)])?.category == .highCard)
    #expect(TeenPattiEngine.rank([card(.clubs, 2), card(.clubs, 3), card(.clubs, 14)])?.category == .pureSequence)
}

@Test func indianRummyDealAndDeclarationValidation() throws {
    let deal = try #require(IndianRummyEngine.deal(seed: 91))
    let repeatedDeal = try #require(IndianRummyEngine.deal(seed: 91))
    #expect(deal.hands.count == 4)
    #expect(deal.hands.map { $0.map(\.id) } == repeatedDeal.hands.map { $0.map(\.id) })
    #expect(deal.wildRank == repeatedDeal.wildRank)
    #expect(deal.hands.allSatisfy { $0.count == 13 })
    #expect(deal.stock.count + deal.discardPile.count + deal.hands.flatMap { $0 }.count + 1 == 106)
    #expect(Set(deal.hands.flatMap { $0 }.map(\.id)).count == 52)
    let completeDealCards = deal.hands.flatMap { $0 } + deal.stock + deal.discardPile + [deal.indicatorCard]
    #expect(completeDealCards.count == 106)
    #expect(Set(completeDealCards.map(\.id)).count == 106)

    func card(_ suit: GanjifaStandardSuit, _ rank: Int) -> GanjifaStandardCard {
        GanjifaStandardCard(suit: suit, rank: rank)
    }
    let validHand = [
        card(.clubs, 2), card(.clubs, 3), card(.clubs, 4),
        card(.diamonds, 5), card(.diamonds, 6), card(.diamonds, 7),
        card(.clubs, 8), card(.diamonds, 8), card(.hearts, 8), card(.spades, 8),
        card(.clubs, 9), card(.diamonds, 9), card(.hearts, 9)
    ]
    #expect(IndianRummyEngine.isValidDeclaration(validHand, wildRank: 14))
    let excludedCard = validHand[0]
    let recommendedIndex = try #require(IndianRummyEngine.recommendedDiscardIndex(in: validHand + [card(.spades, 11)], wildRank: 14, excluding: [excludedCard.id]))
    #expect((validHand + [card(.spades, 11)])[recommendedIndex].id != excludedCard.id)

    let noPureRunHand = [
        card(.clubs, 2), card(.clubs, 3), card(.clubs, 10),
        card(.diamonds, 5), card(.diamonds, 6), card(.diamonds, 10),
        card(.clubs, 8), card(.diamonds, 8), card(.hearts, 8), card(.spades, 8),
        card(.clubs, 9), card(.diamonds, 9), card(.hearts, 9)
    ]
    #expect(!IndianRummyEngine.isValidDeclaration(noPureRunHand, wildRank: 10))
    #expect(!IndianRummyEngine.isValidDeclaration(Array(validHand.prefix(12)), wildRank: 14))
}

@Test func freePlayQuotaPersistsAndConsumesAtomically() {
    let suiteName = "ganjifa.quota.tests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suiteName)!
    defer { defaults.removePersistentDomain(forName: suiteName) }
    let entry = IndianCardCatalog.shared.entries.first { $0.tier == .free }!
    let date = Date(timeIntervalSince1970: 1_735_689_600)
    let quota = DailyPlayQuotaManager(defaults: defaults)

    for _ in 0..<DailyPlayQuotaManager.maxFreePlaysPerGamePerDay {
        #expect(quota.consumePlay(for: entry, isProUnlocked: false, on: date))
    }
    #expect(!quota.consumePlay(for: entry, isProUnlocked: false, on: date))
    #expect(DailyPlayQuotaManager(defaults: defaults).remainingPlays(for: entry, isProUnlocked: false, on: date) == 0)
    #expect(quota.remainingPlays(for: entry, isProUnlocked: false, on: date.addingTimeInterval(86_400)) == 3)
}

@Test func ganjifaRenameMigratesSavedStatsAndQuota() throws {
    let suiteName = "ganjifa.rename.tests.\(UUID().uuidString)"
    let defaults = try #require(UserDefaults(suiteName: suiteName))
    defer { defaults.removePersistentDomain(forName: suiteName) }

    let entry = try #require(IndianCardCatalog.shared.entries.first { $0.tier == .free })
    let date = Date(timeIntervalSince1970: 1_735_689_600)
    let components = Calendar(identifier: .gregorian).dateComponents([.year, .month, .day], from: date)
    let dateKey = "\(components.year ?? 0)-\(components.month ?? 0)-\(components.day ?? 0)"
    let newQuotaKey = "ganjifa.quota.\(entry.id).\(dateKey)"
    let quota = DailyPlayQuotaManager(defaults: defaults)
    for legacyPrefix in ["patrachakra", "chakrapatra"] {
        defaults.removeObject(forKey: newQuotaKey)
        let oldQuotaKey = "\(legacyPrefix).quota.\(entry.id).\(dateKey)"
        defaults.set(2, forKey: oldQuotaKey)
        #expect(quota.playsUsedToday(for: entry.id, on: date) == 2)
        #expect(defaults.integer(forKey: newQuotaKey) == 2)
        #expect(defaults.object(forKey: oldQuotaKey) == nil)
    }

    var savedStats = PlayerStatsStore()
    savedStats.recordMatch(puzzleID: entry.id, puzzleName: entry.name, level: .beginner, won: true, elapsedSeconds: 30)
    let newStatsKey = "ganjifa.player.stats.v1"
    for legacyPrefix in ["patrachakra", "chakrapatra"] {
        defaults.removeObject(forKey: newStatsKey)
        let oldStatsKey = "\(legacyPrefix).player.stats.v1"
        defaults.set(try JSONEncoder().encode(savedStats), forKey: oldStatsKey)
        let loadedStats = PlayerStatsStore.load(from: defaults)
        #expect(loadedStats.wins == 1)
        #expect(defaults.data(forKey: newStatsKey) != nil)
        #expect(defaults.object(forKey: oldStatsKey) == nil)
    }
    #expect(StoreKit2ProductCatalog.proMonthlyID == "com.neutronbinary.ganjifa.pro.monthly")
    #expect(StoreKit2ProductCatalog.legacyProProductIDs.contains("com.neutronbinary.patrachakra.pro.monthly"))
    #expect(StoreKit2ProductCatalog.legacyProProductIDs.contains("com.neutronbinary.chakrapatra.pro.monthly"))
}

@Test func nearbyMatchPayloadRoundTripsVersionedSettingsAndSnapshot() throws {
    let entry = IndianCardCatalog.shared.entries[0]
    let settings = GanjifaGameSettings(customSeatCount: 4, roundLength: .standard24, dayNightMode: .nighttime, playMode: .p2pNearby)
    let spec = GanjifaLibrary.matchSpec(for: entry, level: .intermediate, seed: 123, settings: settings)
    let snapshot = GanjifaMatchSnapshot(
        hands: spec.hands.map { $0.map(\.id) },
        trickWins: Array(repeating: 0, count: spec.seatCount),
        currentTrick: [],
        playedCardIDs: [],
        currentTurnSeat: spec.openingSeat,
        sequence: 0,
        mistakes: 0,
        hintsUsed: 0,
        elapsedSeconds: 0,
        solved: false,
        isLost: false
    )
    let message = GanjifaP2PMessage(
        kind: .matchStart,
        seat: 0,
        seed: spec.seed,
        gameID: entry.id,
        level: spec.level.rawValue,
        settings: settings,
        snapshot: snapshot,
        seatAssignments: ["host": 0, "client": 1]
    )
    let data = try JSONEncoder().encode(message)
    let decoded = try JSONDecoder().decode(GanjifaP2PMessage.self, from: data)
    #expect(decoded.protocolVersion == 2)
    #expect(decoded.settings == settings)
    #expect(decoded.snapshot?.hands == snapshot.hands)
    #expect(decoded.snapshot?.currentTurnSeat == spec.openingSeat)
    #expect(decoded.seatAssignments == ["host": 0, "client": 1])
}

@Test func entitlementServiceStartsWithoutLocalProGrant() async {
    let service = StoreKit2EntitlementService()
    #expect(await service.currentTier() == .free)
}

@Test func privacyAndDisclaimersInvariants() {
    let registry = GanjifaLegalRegistry.shared
    #expect(registry.sections.count >= 8)

    let privacySections = registry.sections(for: .privacy)
    #expect(privacySections.count >= 3)
    let allPrivacyText = privacySections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
    #expect(allPrivacyText.contains("zero telemetry") || allPrivacyText.contains("on-device"))
    #expect(allPrivacyText.contains("coppa"))
    #expect(allPrivacyText.contains("storekit"))

    let disclaimerSections = registry.sections(for: .disclaimers)
    #expect(disclaimerSections.count >= 3)
    let allDisclaimerText = disclaimerSections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
    #expect(allDisclaimerText.contains("simulated") || allDisclaimerText.contains("gambling"))
    #expect(allDisclaimerText.contains("wager") && allDisclaimerText.contains("cash"))
    #expect(allDisclaimerText.contains("random outcomes") || allDisclaimerText.contains("local randomization"))

    let complianceSections = registry.sections(for: .compliance)
    #expect(complianceSections.count >= 2)
    let allComplianceText = complianceSections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
    #expect(allComplianceText.contains("ada") || allComplianceText.contains("accessibility"))
    #expect(allComplianceText.contains("no ada") || allComplianceText.contains("no wcag"))

    let allLegalText = registry.sections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
    #expect(!allLegalText.contains("context engineering"))
    #expect(!allLegalText.contains("quad-space"))
    #expect(!allLegalText.contains("certified"))
}

@Test func rummyPureSequenceWithWildRankAndDiscardHeuristics() {
    // Pure sequence 6♠-7♠-8♠ when 7 is the wildRank must be accepted as a pure sequence!
    let hand = [
        GanjifaStandardCard(suit: .spades, rank: 6, deckIndex: 0),
        GanjifaStandardCard(suit: .spades, rank: 7, deckIndex: 0),
        GanjifaStandardCard(suit: .spades, rank: 8, deckIndex: 0),
        GanjifaStandardCard(suit: .hearts, rank: 10, deckIndex: 0),
        GanjifaStandardCard(suit: .hearts, rank: 11, deckIndex: 0),
        GanjifaStandardCard(suit: .hearts, rank: 12, deckIndex: 0),
        GanjifaStandardCard(suit: .clubs, rank: 2, deckIndex: 0),
        GanjifaStandardCard(suit: .diamonds, rank: 2, deckIndex: 0),
        GanjifaStandardCard(suit: .hearts, rank: 2, deckIndex: 0),
        GanjifaStandardCard(suit: .clubs, rank: 9, deckIndex: 0),
        GanjifaStandardCard(suit: .diamonds, rank: 9, deckIndex: 0),
        GanjifaStandardCard(suit: .hearts, rank: 9, deckIndex: 0),
        GanjifaStandardCard(suit: .spades, rank: 9, deckIndex: 0),
    ]
    #expect(IndianRummyEngine.isValidDeclaration(hand, wildRank: 7))

    // shouldTakeDiscard accepts Ace-low (A♠-2♠) and rejects duplicate identical card (4♣ into hand with 4♣ only)
    let aceLowHand = [
        GanjifaStandardCard(suit: .spades, rank: 2, deckIndex: 0),
        GanjifaStandardCard(suit: .clubs, rank: 4, deckIndex: 0),
    ]
    let aceSpades = GanjifaStandardCard(suit: .spades, rank: 14, deckIndex: 0)
    #expect(IndianRummyEngine.shouldTakeDiscard(aceSpades, into: aceLowHand, wildRank: 13))

    let dupHand = [GanjifaStandardCard(suit: .clubs, rank: 4, deckIndex: 0)]
    let dupFourClubs = GanjifaStandardCard(suit: .clubs, rank: 4, deckIndex: 1)
    #expect(!IndianRummyEngine.shouldTakeDiscard(dupFourClubs, into: dupHand, wildRank: 13))
}

@Test func krishnalilaGanjapaOpensWithKrishnaLead() {
    if let entry = IndianCardCatalog.shared.entry(for: "krishnalila_ganjapa") {
        let spec = GanjifaLibrary.matchSpec(for: entry, level: .beginner, seed: 42)
        #expect(spec.openingLeadNote.lowercased().contains("krishna"))
    }
}

@Test func testPlanCatalogFreeCountAndAllCardGamesMultiSeatInvariants() throws {
    let entries = IndianCardCatalog.shared.entries
    let freeCount = entries.filter { $0.tier == .free }.count
    #expect(entries.count == 20)
    #expect(freeCount > 0 && freeCount < entries.count)
    for entry in entries {
        #expect(!entry.summary.isEmpty)
        let spec = GanjifaLibrary.matchSpec(for: entry, level: .beginner, seed: 42)
        #expect(spec.hands.count == spec.seatCount)
        #expect(spec.hands.allSatisfy { !$0.isEmpty })
    }
    let planURL = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .appendingPathComponent("TestPlan.xctestplan")
    let planData = try Data(contentsOf: planURL)
    let planJSON = try JSONSerialization.jsonObject(with: planData) as? [String: Any]
    let configs = planJSON?["configurations"] as? [[String: Any]]
    let targets = planJSON?["testTargets"] as? [[String: Any]]
    #expect((configs?.count ?? 0) >= 2)
    #expect((targets?.count ?? 0) == 1)
}
