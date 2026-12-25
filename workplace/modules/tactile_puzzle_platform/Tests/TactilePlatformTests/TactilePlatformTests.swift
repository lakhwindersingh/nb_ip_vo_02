import Foundation
import Testing
@testable import TactilePlatformKit

@Test func all20TactileGamesThreeLevelsAndSolvability() {
    let catalog = TactileCatalog.shared
    #expect(catalog.entries.count == 20)
    for entry in catalog.entries {
        #expect(catalog.rules(for: entry.id) != nil)
        for level in DifficultyLevel.allCases {
            switch entry.id {
            case "untangle_planarity", "knot_rope_unlink", "wire_loop_maze", "cats_cradle_weave":
                let spec = TactileLibrary.untangleSpec(for: entry.id, level: level, seed: 42)
                #expect(TactileLibrary.countCrossings(positions: spec.solvedPositions, edges: spec.edges) == 0)
            case "tower_of_hanoi", "reves_puzzle_4peg", "chinese_rings":
                let spec = TactileLibrary.towerSpec(for: entry.id, level: level, seed: 42)
                #expect(spec.discCount >= 3)
            case "water_sort_tubes", "river_crossing_logic", "frog_leap_swap":
                let spec = TactileLibrary.transferSpec(for: entry.id, level: level, seed: 42)
                #expect(!spec.puzzleID.isEmpty)
            case "gear_train_lock", "cryptex_dial_lock":
                let spec = TactileLibrary.dialLockSpec(for: entry.id, level: level, seed: 42)
                #expect(!spec.initialDials.allSatisfy { $0 == 0 })
            default:
                let spec = TactileLibrary.gridSpec(for: entry.id, level: level, seed: 42)
                #expect(spec.rows >= 3 && spec.cols >= 3)
            }
        }
    }
}

@Test func quotaAndReRandomizationAcrossLevels() {
    let f1 = TactileLibrary.gridSpec(for: "fifteen_puzzle", level: .beginner, seed: 10)
    let f2 = TactileLibrary.gridSpec(for: "fifteen_puzzle", level: .beginner, seed: 99)
    #expect(f1.initialGrid != f2.initialGrid)

    let lBeg = TactileLibrary.gridSpec(for: "lights_out_matrix", level: .beginner, seed: 10)
    let lInt = TactileLibrary.gridSpec(for: "lights_out_matrix", level: .intermediate, seed: 10)
    #expect(lBeg.rows != lInt.rows)
}
