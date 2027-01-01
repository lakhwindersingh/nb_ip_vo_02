import Foundation
import Testing
@testable import TactilePlatformKit

private struct RiverState: Hashable {
    let leftMask: Int
    let farmerOnLeft: Bool
}

private func frogPuzzleIsSolvable(_ initial: [Int]) -> Bool {
    let groupSize = (initial.count - 1) / 2
    let goal = Array(repeating: 2, count: groupSize) + [0] + Array(repeating: 1, count: groupSize)
    var queue = [initial]
    var visited: Set<[Int]> = [initial]
    var cursor = 0
    while cursor < queue.count {
        let state = queue[cursor]
        cursor += 1
        if state == goal { return true }
        for from in state.indices where state[from] != 0 {
            let step = state[from] == 1 ? 1 : -1
            for distance in [1, 2] {
                let to = from + step * distance
                guard state.indices.contains(to), state[to] == 0,
                      distance == 1 || state.indices.contains(from + step) && state[from + step] != 0 else { continue }
                var next = state
                next[to] = next[from]
                next[from] = 0
                if visited.insert(next).inserted { queue.append(next) }
            }
        }
    }
    return false
}

private func riverPuzzleIsSolvable(_ conflicts: [(Int, Int)]) -> Bool {
    func isSafe(_ state: RiverState) -> Bool {
        let unattendedMask = state.farmerOnLeft ? (~state.leftMask & 0b111) : state.leftMask
        return !conflicts.contains { unattendedMask & (1 << $0.0) != 0 && unattendedMask & (1 << $0.1) != 0 }
    }
    let initial = RiverState(leftMask: 0b111, farmerOnLeft: true)
    var queue = [initial]
    var visited: Set<RiverState> = [initial]
    var cursor = 0
    while cursor < queue.count {
        let state = queue[cursor]
        cursor += 1
        if state.leftMask == 0 && !state.farmerOnLeft { return true }
        var nextStates: [RiverState] = []
        for passenger in 0..<3 where (state.leftMask & (1 << passenger) != 0) == state.farmerOnLeft {
            let leftMask = state.farmerOnLeft ? state.leftMask & ~(1 << passenger) : state.leftMask | (1 << passenger)
            nextStates.append(RiverState(leftMask: leftMask, farmerOnLeft: !state.farmerOnLeft))
        }
        nextStates.append(RiverState(leftMask: state.leftMask, farmerOnLeft: !state.farmerOnLeft))
        for next in nextStates where isSafe(next) && visited.insert(next).inserted { queue.append(next) }
    }
    return false
}

private func hanoiIsSolvable(_ spec: TowerSpec) -> Bool {
    guard spec.initialPegs.count == spec.pegCount else { return false }
    var initial = Array(repeating: -1, count: spec.discCount)
    for (peg, stack) in spec.initialPegs.enumerated() {
        for disc in stack where (1...spec.discCount).contains(disc) { initial[disc - 1] = peg }
    }
    guard initial.allSatisfy({ $0 >= 0 }) else { return false }
    let goalPeg = spec.pegCount - 1
    var queue = [initial]
    var visited: Set<[Int]> = [initial]
    var cursor = 0
    while cursor < queue.count {
        let state = queue[cursor]
        cursor += 1
        if state.allSatisfy({ $0 == goalPeg }) { return true }
        for from in 0..<spec.pegCount {
            guard let disc = state.indices.first(where: { state[$0] == from }) else { continue }
            for to in 0..<spec.pegCount where to != from {
                let topAtDestination = state.indices.first(where: { state[$0] == to })
                guard topAtDestination == nil || disc < topAtDestination! else { continue }
                var next = state
                next[disc] = to
                if visited.insert(next).inserted { queue.append(next) }
            }
        }
    }
    return false
}

private func slidingBlocksCanReachExit(_ spec: TactileGridSpec) -> Bool {
    guard let heroIndex = spec.blocks.firstIndex(where: \.isHero) else { return false }
    let initial = spec.blocks.flatMap { [$0.row, $0.col] }
    func occupiedCells(_ state: [Int], excluding excluded: Int? = nil) -> Set<Int> {
        var occupied = Set<Int>()
        for index in spec.blocks.indices where index != excluded {
            let block = spec.blocks[index]
            for row in state[index * 2]..<(state[index * 2] + block.height) {
                for col in state[index * 2 + 1]..<(state[index * 2 + 1] + block.width) {
                    occupied.insert(row * spec.cols + col)
                }
            }
        }
        return occupied
    }
    var queue = [initial]
    var visited: Set<[Int]> = [initial]
    var cursor = 0
    while cursor < queue.count {
        let state = queue[cursor]
        cursor += 1
        if state[heroIndex * 2] == spec.exitRow && state[heroIndex * 2 + 1] == spec.exitCol { return true }
        let allOccupied = occupiedCells(state)
        for index in spec.blocks.indices {
            let block = spec.blocks[index]
            let directions: [(Int, Int)]
            if block.horizontalOnly { directions = [(0, -1), (0, 1)] } else if block.verticalOnly { directions = [(-1, 0), (1, 0)] } else { directions = [(-1, 0), (1, 0), (0, -1), (0, 1)] }
            for (dr, dc) in directions {
                let row = state[index * 2] + dr
                let col = state[index * 2 + 1] + dc
                guard row >= 0, col >= 0, row + block.height <= spec.rows, col + block.width <= spec.cols else { continue }
                var cells = Set<Int>()
                for r in row..<(row + block.height) {
                    for c in col..<(col + block.width) { cells.insert(r * spec.cols + c) }
                }
                let oldCells = occupiedCells(state, excluding: index)
                guard cells.isDisjoint(with: oldCells) else { continue }
                var next = state
                next[index * 2] = row
                next[index * 2 + 1] = col
                if spec.blocks[index].isHero && row == spec.exitRow && col == spec.exitCol { return true }
                if visited.insert(next).inserted { queue.append(next) }
            }
        }
        _ = allOccupied
    }
    return false
}

private func laserReachesSensor(_ grid: [[Int]]) -> Bool {
    guard !grid.isEmpty, grid.allSatisfy({ $0.count == grid.count }), grid.count >= 2 else { return false }
    var row = 0, col = 0, dr = 0, dc = 1
    var seen = Set<String>()
    while grid.indices.contains(row), grid[row].indices.contains(col) {
        let state = "\(row),\(col),\(dr),\(dc)"
        guard seen.insert(state).inserted else { return false }
        let cell = grid[row][col]
        if cell == 9 { return true }
        if cell == 1 {
            switch (dr, dc) {
            case (0, 1): (dr, dc) = (-1, 0)
            case (0, -1): (dr, dc) = (1, 0)
            case (-1, 0): (dr, dc) = (0, 1)
            case (1, 0): (dr, dc) = (0, -1)
            default: return false
            }
        } else if cell == 2 {
            switch (dr, dc) {
            case (0, 1): (dr, dc) = (1, 0)
            case (0, -1): (dr, dc) = (-1, 0)
            case (-1, 0): (dr, dc) = (0, -1)
            case (1, 0): (dr, dc) = (0, 1)
            default: return false
            }
        } else if cell == -1 {
            return false
        }
        row += dr
        col += dc
    }
    return false
}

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
                if entry.id == "chinese_rings" {
                    #expect(spec.initialRings.count == spec.discCount)
                    #expect(spec.initialRings.contains(1))
                } else {
                    #expect(hanoiIsSolvable(spec))
                }
            case "water_sort_tubes", "river_crossing_logic", "frog_leap_swap":
                let spec = TactileLibrary.transferSpec(for: entry.id, level: level, seed: 42)
                #expect(!spec.puzzleID.isEmpty)
                if entry.id == "water_sort_tubes" {
                    var tubes = spec.initialTubes
                    for move in spec.solutionMoves {
                        #expect(tubes.indices.contains(move.from) && tubes.indices.contains(move.to))
                        guard tubes.indices.contains(move.from), tubes.indices.contains(move.to),
                              let color = tubes[move.from].last,
                              tubes[move.to].count < spec.tubeCapacity,
                              tubes[move.to].last == nil || tubes[move.to].last == color else {
                            Issue.record("Invalid water-sort solution move for \(level).")
                            continue
                        }
                        tubes[move.from].removeLast()
                        tubes[move.to].append(color)
                    }
                    #expect(tubes.allSatisfy { $0.isEmpty || ($0.count == spec.tubeCapacity && Set($0).count == 1) })
                } else if entry.id == "frog_leap_swap" {
                    #expect(frogPuzzleIsSolvable(spec.initialFrogs))
                } else {
                    #expect(riverPuzzleIsSolvable(spec.conflictPairs))
                }
            case "gear_train_lock", "cryptex_dial_lock":
                let spec = TactileLibrary.dialLockSpec(for: entry.id, level: level, seed: 42)
                #expect(!spec.initialDials.allSatisfy { $0 == 0 })
            default:
                let spec = TactileLibrary.gridSpec(for: entry.id, level: level, seed: 42)
                #expect(spec.rows >= 3 && spec.cols >= 3)
                if entry.id == "klotski_sliding_block" || entry.id == "rush_hour_blocks" {
                    #expect(slidingBlocksCanReachExit(spec))
                } else if entry.id == "laser_mirror_grid" {
                    #expect(laserReachesSensor(spec.targetGrid))
                } else if entry.id == "knights_tour_board" {
                    let populatedCellCount = spec.initialGrid.reduce(0) { count, row in
                        count + row.filter { $0 == 1 }.count
                    }
                    #expect(populatedCellCount == 1)
                }
            }
        }
    }
}

@Test func generatedFifteenPuzzleAndLightsOutHaveReplayableSolutions() {
    for level in DifficultyLevel.allCases {
        let sliding = TactileLibrary.gridSpec(for: "fifteen_puzzle", level: level, seed: 42)
        var grid = sliding.initialGrid
        for (row, col) in sliding.hintSequence {
            guard grid.indices.contains(row), grid[row].indices.contains(col),
                  let blankRow = grid.firstIndex(where: { $0.contains(0) }),
                  let blankCol = grid[blankRow].firstIndex(of: 0),
                  abs(blankRow - row) + abs(blankCol - col) == 1 else {
                Issue.record("Invalid fifteen-puzzle solution step.")
                continue
            }
            grid[blankRow][blankCol] = grid[row][col]
            grid[row][col] = 0
        }
        #expect(grid == sliding.targetGrid)

        let lights = TactileLibrary.gridSpec(for: "lights_out_matrix", level: level, seed: 42)
        var lightsGrid = lights.initialGrid
        for (row, col) in lights.hintSequence {
            for (dr, dc) in [(0, 0), (-1, 0), (1, 0), (0, -1), (0, 1)] {
                let r = row + dr, c = col + dc
                if lightsGrid.indices.contains(r), lightsGrid[r].indices.contains(c) { lightsGrid[r][c] ^= 1 }
            }
        }
        #expect(lightsGrid == lights.targetGrid)
    }
}

@Test func coupledDialLockHintsReachTheSolvedState() {
    for level in DifficultyLevel.allCases {
        let spec = TactileLibrary.dialLockSpec(for: "gear_train_lock", level: level, seed: 42)
        var dials = spec.initialDials
        for index in spec.hintMoves {
            for dial in 0..<spec.dialCount {
                dials[dial] = (dials[dial] + spec.couplingOffsets[index][dial] * (spec.modulus - 1)) % spec.modulus
            }
        }
        #expect(dials.allSatisfy { $0 == 0 })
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

@Test func privacyAndDisclaimersInvariants() {
    let registry = KnotasLegalRegistry.shared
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
    #expect(allDisclaimerText.contains("third-party names") || allDisclaimerText.contains("respective owners"))
    #expect(allDisclaimerText.contains("haptic") || allDisclaimerText.contains("ergonomics") || allDisclaimerText.contains("sensory"))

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

@Test func all20TactileGamesGenerateValidBoundsAcrossMultipleSeeds() {
    for entry in TactileCatalog.shared.entries {
        #expect(!entry.id.isEmpty)
        for seed in [UInt64(17), UInt64(99)] {
            switch entry.id {
            case "untangle_planarity", "knot_rope_unlink", "wire_loop_maze", "cats_cradle_weave":
                let spec = TactileLibrary.untangleSpec(for: entry.id, level: .intermediate, seed: seed)
                #expect(spec.solvedPositions.count == spec.initialPositions.count)
                #expect(TactileLibrary.countCrossings(positions: spec.solvedPositions, edges: spec.edges) == 0)
            case "tower_of_hanoi", "reves_puzzle_4peg", "chinese_rings":
                let spec = TactileLibrary.towerSpec(for: entry.id, level: .intermediate, seed: seed)
                #expect(spec.discCount >= 3)
            case "water_sort_tubes", "river_crossing_logic", "frog_leap_swap":
                let spec = TactileLibrary.transferSpec(for: entry.id, level: .intermediate, seed: seed)
                #expect(!spec.puzzleID.isEmpty)
            case "gear_train_lock", "cryptex_dial_lock":
                let spec = TactileLibrary.dialLockSpec(for: entry.id, level: .intermediate, seed: seed)
                #expect(spec.dialCount >= 3 && spec.modulus >= 3)
                #expect(spec.initialDials.count == spec.dialCount)
            default:
                let spec = TactileLibrary.gridSpec(for: entry.id, level: .intermediate, seed: seed)
                #expect(spec.rows >= 3 && spec.cols >= 3)
                if !spec.initialGrid.isEmpty {
                    #expect(spec.initialGrid.count == spec.rows)
                }
                if !spec.targetGrid.isEmpty {
                    #expect(spec.targetGrid.count == spec.rows)
                }
                if !spec.blocks.isEmpty {
                    let hasHero = spec.blocks.contains { $0.isHero }
                    #expect(hasHero)
                }
            }
        }
    }
}
