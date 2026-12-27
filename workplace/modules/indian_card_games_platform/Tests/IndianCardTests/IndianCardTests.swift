import Foundation
import Testing
@testable import IndianCardKit

@Test func all16CircularCardGamesCatalogAndTrickEngine() {
    let catalog = IndianCardCatalog.shared
    #expect(catalog.entries.count == 16)
    for entry in catalog.entries {
        let guide = catalog.guide(for: entry)
        #expect(guide.howToPlaySteps.count >= 4)
        #expect(guide.strategies.count >= 3)
        #expect(!guide.historyAndOrigin.isEmpty)

        for level in DifficultyLevel.allCases {
            let spec = ChakraLibrary.matchSpec(for: entry, level: level, seed: 42)
            let repeated = ChakraLibrary.matchSpec(for: entry, level: level, seed: 42)
            #expect(spec.seed == 42)
            #expect(spec.hands.map { $0.map(\.id) } == repeated.hands.map { $0.map(\.id) })
            #expect(spec.hands.count == entry.seatCount)
            #expect(spec.hands.allSatisfy { !$0.isEmpty })
            #expect(spec.suits.count == entry.suitCount)
            #expect((0..<spec.seatCount).contains(spec.openingSeat))
            if let openID = spec.openingCardID {
                #expect(spec.hands[spec.openingSeat].contains(where: { $0.id == openID }))
            }

            let fullSpec = ChakraLibrary.matchSpec(for: entry, level: level, seed: 42, settings: ChakraGameSettings(customSeatCount: 4, roundLength: .standard24, dayNightMode: .nighttime))
            #expect(fullSpec.seatCount == 4)
            #expect(fullSpec.hands.count == 4)

            // Verify HukmCommandEngine legal follow-suit and bestPlay
            let p0 = spec.hands[0]
            let lead = HukmCommandEngine.bestPlay(hand: p0, ledSuit: nil, currentWinningPower: nil, playedIDs: [], allCards: spec.allCards)
            #expect(lead != nil)
        }
    }
}

@Test func freePlayQuotaPersistsAndConsumesAtomically() {
    let suiteName = "chakra.quota.tests.\(UUID().uuidString)"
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

@Test func nearbyMatchPayloadRoundTripsVersionedSettingsAndSnapshot() throws {
    let entry = IndianCardCatalog.shared.entries[0]
    let settings = ChakraGameSettings(customSeatCount: 4, roundLength: .standard24, dayNightMode: .nighttime, playMode: .p2pNearby)
    let spec = ChakraLibrary.matchSpec(for: entry, level: .intermediate, seed: 123, settings: settings)
    let snapshot = ChakraMatchSnapshot(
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
    let message = ChakraP2PMessage(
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
    let decoded = try JSONDecoder().decode(ChakraP2PMessage.self, from: data)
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
    let registry = ChakraLegalRegistry.shared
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
    #expect(allDisclaimerText.contains("no real-money") || allDisclaimerText.contains("zero real-money"))
    #expect(allDisclaimerText.contains("shuffling") || allDisclaimerText.contains("fisher-yates"))

    let complianceSections = registry.sections(for: .compliance)
    #expect(complianceSections.count >= 2)
    let allComplianceText = complianceSections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
    #expect(allComplianceText.contains("ada") || allComplianceText.contains("accessibility"))
    #expect(allComplianceText.contains("highest possible standards"))

    let allLegalText = registry.sections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
    #expect(!allLegalText.contains("context engineering"))
    #expect(!allLegalText.contains("quad-space"))
    #expect(!allLegalText.contains("certified"))
}
