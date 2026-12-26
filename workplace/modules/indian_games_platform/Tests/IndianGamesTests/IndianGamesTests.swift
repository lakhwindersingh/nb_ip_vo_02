import Foundation
import Testing
@testable import IndianGamesKit

@Test func all20IndianGamesCatalogAndSpecs() {
    let catalog = IndianCatalog.shared
    #expect(catalog.entries.count == 20)
    for entry in catalog.entries {
        #expect(!entry.historicalEvidence.isEmpty)
        #expect(!entry.ambiguityResolution.isEmpty)
        let guide = catalog.guide(for: entry)
        #expect(guide.howToPlaySteps.count >= 4)
        #expect(guide.strategies.count >= 3)
        #expect(!guide.historyAndOrigin.isEmpty)
        for level in DifficultyLevel.allCases {
            switch entry.id {
            case "chaturanga":
                let spec = IndianGamesLibrary.board8x8Spec(for: entry.id, level: level, seed: 42)
                #expect(spec.initialBoard.count == 8)
            case "ashtapada", "dasapada", "chomal_ishto":
                let spec = IndianGamesLibrary.spiralRaceSpec(for: entry.id, level: level, seed: 42)
                #expect(spec.playerPaths.count == 4)
                #expect(spec.playerPaths[0].count == spec.gridSize * spec.gridSize)
            case "pachisi", "chaupar", "dayakattai", "gyan_chauper":
                let spec = IndianGamesLibrary.raceSpec(for: entry.id, level: level, seed: 42)
                #expect(spec.trackLength >= 36)
            case "pallanguzhi", "carrom_strike":
                let spec = IndianGamesLibrary.mancalaCarromSpec(for: entry.id, level: level, seed: 42)
                #expect(spec.initialPits.count == 14)
            default:
                let spec = IndianGamesLibrary.graphWarSpec(for: entry.id, level: level, seed: 42)
                #expect(!spec.nodes.isEmpty && !spec.edges.isEmpty)
                if entry.category == .indianWarGames {
                    // Historical invariant: center node 0 (or 12 for 5x5) starts vacant!
                    let center = entry.id == "terhuchu" ? 12 : 0
                    #expect(spec.initialOwners[center] == 0)
                }
            }
        }
    }
}
