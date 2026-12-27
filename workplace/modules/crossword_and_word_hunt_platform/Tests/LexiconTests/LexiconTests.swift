import Foundation
import Testing
@testable import LexiconKit
@testable import LexiconUI

@Suite("LexiconForge Core & ADA Invariants")
struct LexiconTests {
    @Test("Catalog includes 20 distinct copyright-safe games (14 Free + 6 Pro) without trademarked brands")
    func catalogIntegrity() {
        let games = WordGameCatalog.shared.allGames
        #expect(games.count == 20)
        #expect(Set(games.map(\.id)).count == 20)
        #expect(games.filter { $0.tier == .free }.count == 14)
        #expect(games.filter { $0.tier == .paid }.count == 6)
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

        // Verify all Across & Down clues across all 4 stages have authored real-word clues
        for s in 1...4 {
            let pz = CrosswordPuzzleState.make(variant: .american_crossword, stage: s)
            for clue in pz.clues {
                #expect(!clue.prompt.hasPrefix("Classic "), "Missing clue for \(clue.answer)")
            }
        }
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
}
