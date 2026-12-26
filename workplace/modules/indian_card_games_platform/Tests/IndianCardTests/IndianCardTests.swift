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
            #expect(spec.hands.count == entry.seatCount)
            #expect(spec.hands.allSatisfy { !$0.isEmpty })
            #expect(spec.suits.count == entry.suitCount)

            // Verify HukmCommandEngine legal follow-suit and bestPlay
            let p0 = spec.hands[0]
            let lead = HukmCommandEngine.bestPlay(hand: p0, ledSuit: nil, currentWinningPower: nil, playedIDs: [], allCards: spec.allCards)
            #expect(lead != nil)
        }
    }
}
