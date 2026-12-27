import Foundation
import Testing
@testable import LexiconKit
@testable import LexiconUI

@Suite("LexiconForge Core & ADA Invariants")
struct LexiconTests {
    @Test("Catalog includes 25 distinct copyright-safe games (17 Free + 8 Pro) without trademarked brands")
    func catalogIntegrity() {
        let games = WordGameCatalog.shared.allGames
        #expect(games.count == 25)
        #expect(Set(games.map(\.id)).count == 25)
        #expect(games.filter { $0.tier == .free }.count == 17)
        #expect(games.filter { $0.tier == .paid }.count == 8)
        #expect(WordGameCatalog.shared.games(in: .familyWorkshop).count == 5)
        let banned = ["scrabble", "boggle", "wordle", "strands"]
        for g in games {
            let text = (g.name + " " + g.tagline + " " + g.summary).lowercased()
            for b in banned {
                #expect(!text.contains(b))
            }
        }
    }

    @Test("EchoWord evaluates duplicate letters strictly via 2-pass multiset bag")
    func echoMultisetScoring() {
        // Secret HEART has one E and one R; guess GEESE has 3 E's -> only exact spot or 1 remaining
        let marks = EchoWordState.evaluateGuess("GEESE", against: "HEART")
        #expect(marks[1] == .exactGold) // E at index 1 matches H[E]ART
        #expect(marks[2] == .absentChar) // extra E must NOT be marked present!
        #expect(marks[4] == .absentChar)
    }

    @Test("Cipher Codeword enforces bijective 1-26 <-> A-Z mapping and blocks duplicate assignments")
    func cipherBijectionInvariant() {
        var game = CrosswordPuzzleState.make(variant: .cipher_codeword, stage: 1)
        // Code 1 & 2 are pre-assigned; find a cell with code 3
        var targetCoord: CellCoord?
        for r in 0..<game.rows {
            for c in 0..<game.cols where game.cipherNumbers[r][c] == 3 {
                targetCoord = CellCoord(r, c)
                break
            }
        }
        if let tc = targetCoord, let existingLetter = game.cipherAssignments[1] {
            let duplicateRejected = game.setLetter(existingLetter, at: tc.r, tc.c)
            #expect(!duplicateRejected)
            #expect(game.lastNotice != nil)
        }
    }

    @Test("Crossword ragged/out-of-bounds guards, intersecting clues, and Undo work safely")
    func crosswordGuardsAndUndo() {
        var game = CrosswordPuzzleState.make(variant: .american_crossword, stage: 1)
        let oob = game.setLetter("A", at: 99, 99)
        #expect(!oob)
        let blocked = game.setLetter("A", at: 0, 0) // # block
        #expect(!blocked)
        let placed = game.setLetter("C", at: 0, 1)
        #expect(placed)
        #expect(game.userEntries[0][1] == "C")
        let undone = game.undo()
        #expect(undone)
        #expect(game.userEntries[0][1].isEmpty)

        // Verify Beginner (5x5), Intermediate (7x7), and Expert (9x9) grids have authored clues across all stages
        for diff in LexiconDifficultyLevel.allCases {
            for s in 1...4 {
                let pz = CrosswordPuzzleState.make(variant: .american_crossword, stage: s, difficulty: diff)
                let expectedDim = diff == .beginner ? 5 : (diff == .intermediate ? 7 : 9)
                #expect(pz.rows == expectedDim && pz.cols == expectedDim)
                for clue in pz.clues {
                    #expect(!clue.prompt.hasPrefix("Classic "), "Missing clue for \(clue.answer)")
                }
            }
        }

        // Verify Nature, Science, History & Animals themed hunts + EchoWord difficulty lengths (4, 5, 6)
        let sciSearch = WordSearchState.make(stage: 1, difficulty: .expert, topic: .science)
        #expect(sciSearch.gridSize == 11)
        let bioEcho = EchoWordState.make(stage: 1, difficulty: .expert, topic: .science)
        #expect(bioEcho.wordLength == 6)
        let histPassages = CleanRoomLexicon.shared.themedPassages(topic: .history, difficulty: .intermediate)
        #expect(!histPassages.isEmpty)
        let usSearch = WordSearchState.make(stage: 1, difficulty: .intermediate, topic: .americana)
        #expect(usSearch.targets.count == 6)
        let euPassages = CleanRoomLexicon.shared.themedPassages(topic: .europe, difficulty: .expert)
        #expect(euPassages.first?.targets.count == 5)
    }

    @Test("Perimeter Side-Hop blocks consecutive same-side letter choices")
    func perimeterDistinctSides() {
        var box = PerimeterBoxState.make(stage: 1)
        let firstSideLetter = box.sides[0][0]
        let sameSideSecond = box.sides[0][1]
        #expect(box.canAppend(firstSideLetter, currentDraft: ""))
        #expect(!box.canAppend(sameSideSecond, currentDraft: firstSideLetter))
        let invalidSubmitted = box.submitWord(firstSideLetter + sameSideSecond + box.sides[1][0])
        #expect(!invalidSubmitted)
        #expect(box.lastNotice != nil)
    }

    @Test("Trie prefix validation supports fast Adjacent Rush hints and Word Ladder single-letter rules")
    func trieAndWordLadder() {
        let rush = AdjacentRushState.make(stage: 1)
        let hint = rush.sampleHintWord()
        #expect(hint != nil)

        var ladder = WordLadderState.make(stage: 1) // COLD -> WARM
        let badStep = ladder.pushRung("WARM") // differs by >1 letter
        #expect(!badStep)
        let goodStep = ladder.pushRung("CORD")
        #expect(goodStep)
    }

    @Test("Daily quota enforces 3 free plays and unlimited Pro plays, and Apple AI Coach formats nudges")
    func quotaAndAICoach() {
        let entry = WordGameCatalog.shared.allGames[0]
        let mgr = LexiconDailyQuotaManager(defaults: UserDefaults(suiteName: "LexiconQuotaTest.\(UUID().uuidString)")!)
        #expect(mgr.recordPlay(for: entry, entitlement: .free))
        #expect(mgr.recordPlay(for: entry, entitlement: .free))
        #expect(mgr.recordPlay(for: entry, entitlement: .free))
        #expect(!mgr.recordPlay(for: entry, entitlement: .free))
        #expect(mgr.recordPlay(for: entry, entitlement: .pro))

        let nudge = LexiconAppleAICoach.shared.semanticNudge(for: "GARDEN", category: "Botany")
        #expect(nudge.contains("6-letter"))
    }

    @Test("Family & Kids/Seniors games uphold solveability, Undo, and boundary invariants")
    func familyWorkshopInvariants() {
        // 1. Story Loom placement, Undo, and completion
        var story = StoryLoomState.make(stage: 1, difficulty: .beginner, topic: .americana)
        #expect(story.blanks.count == 3)
        #expect(story.wordBank.count == 3) // 0 decoys in beginner
        for i in 0..<story.blanks.count {
            let ok = story.place(story.blanks[i].answer, intoBlank: i)
            #expect(ok)
        }
        #expect(story.won)

        var storyUndo = StoryLoomState.make(stage: 1, difficulty: .intermediate, topic: .nature)
        #expect(storyUndo.blanks.count == 4)
        #expect(storyUndo.wordBank.count == 5) // 1 decoy
        let placed = storyUndo.place(storyUndo.blanks[0].answer, intoBlank: 0)
        #expect(placed)
        let storyUndone = storyUndo.undo()
        #expect(storyUndone)
        #expect(storyUndo.blanks[0].placedWord == nil)

        // 2. Syllable Bloom petal partition solves every target word cleanly
        var bloom = SyllableBloomState.make(stage: 1, difficulty: .intermediate, topic: .animals)
        for target in bloom.targetWords {
            var remaining = target
            while !remaining.isEmpty {
                let matchPetal = bloom.petals.first {
                    !$0.used && !bloom.draftPetalIDs.contains($0.id) && remaining.hasPrefix($0.text)
                }
                #expect(matchPetal != nil, "Missing syllable prefix for \(target) in \(remaining)")
                if let p = matchPetal {
                    bloom.togglePetal(id: p.id)
                    remaining.removeFirst(p.text.count)
                } else {
                    break
                }
            }
            let submitted = bloom.submitDraft()
            #expect(submitted == target)
        }
        #expect(bloom.won)

        // 3. Rhyme & Sound Twins pairing
        var twins = SoundTwinState.make(stage: 1, difficulty: .beginner, topic: .nature)
        #expect(twins.tiles.count == 8)
        let g0 = twins.tiles.filter { $0.groupID == 0 }
        let g1 = twins.tiles.filter { $0.groupID == 1 }
        let mismatch = twins.pairTiles(firstID: g0[0].id, secondID: g1[0].id)
        #expect(!mismatch)
        for gid in 0..<twins.totalPairs {
            let pair = twins.tiles.filter { $0.groupID == gid }
            #expect(pair.count == 2)
            let paired = twins.pairTiles(firstID: pair[0].id, secondID: pair[1].id)
            #expect(paired)
        }
        #expect(twins.won)

        // 4. Compass Word Trail navigation, bounds guard, and Undo
        var trail = CompassTrailState.make(stage: 1, difficulty: .beginner, topic: .nature)
        let oob = trail.step(dr: -1, dc: 0) // OOB North from (0,0)
        #expect(!oob)
        let stepped = trail.step(dr: 0, dc: 1) // Valid step East to first snake letter
        #expect(stepped)
        let trailUndone = trail.undo()
        #expect(trailUndone)
        #expect(trail.currentPos == CellCoord(0, 0))

        // 5. Picture Clue Rebus solvability & Expert decoys
        var rebus = PictureRebusState.make(stage: 1, difficulty: .expert, topic: .europe)
        #expect(rebus.items.count == 5)
        for _ in 0..<rebus.items.count {
            guard let item = rebus.currentItem else { break }
            for ch in item.answer {
                let target = String(ch)
                if let idx = rebus.letterPool.indices.first(where: { !rebus.pickedPoolIndices.contains($0) && rebus.letterPool[$0] == target }) {
                    rebus.togglePoolLetter(at: idx)
                }
            }
            let solved = rebus.submitCurrent()
            #expect(solved)
        }
        #expect(rebus.won)
    }
}
