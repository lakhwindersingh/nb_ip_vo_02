import Foundation
import Testing
@testable import LexiconKit
@testable import LexiconUI

@Suite("LexiconForge Core & ADA Invariants", .serialized)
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
        var game = CrosswordPuzzleState.make(
            variant: .american_crossword,
            stage: 1,
            difficulty: .beginner,
            topic: .nature,
            seed: 0xA11
        )
        let oob = game.setLetter("A", at: 99, 99)
        #expect(!oob)
        let block = game.solution.indices.lazy.flatMap { r in
            game.solution[r].indices.lazy.map { CellCoord(r, $0) }
        }.first { game.solution[$0.r][$0.c] == "#" }
        #expect(block != nil)
        if let block {
            let blocked = game.setLetter("A", at: block.r, block.c)
            #expect(!blocked)
        }
        let openCell = game.solution.indices.lazy.flatMap { r in
            game.solution[r].indices.lazy.map { CellCoord(r, $0) }
        }.first { game.solution[$0.r][$0.c] != "#" }
        #expect(openCell != nil)
        guard let openCell else { return }
        let placed = game.setLetter("C", at: openCell.r, openCell.c)
        #expect(placed)
        #expect(game.userEntries[openCell.r][openCell.c] == "C")
        let undone = game.undo()
        #expect(undone)
        #expect(game.userEntries[openCell.r][openCell.c].isEmpty)

        // Verify Beginner (5x5), Intermediate (7x7), and Expert (9x9) grids have authored clues across all stages
        for diff in LexiconDifficultyLevel.allCases {
            for s in 1...4 {
                let pz = CrosswordPuzzleState.make(
                    variant: .american_crossword,
                    stage: s,
                    difficulty: diff,
                    seed: UInt64(s * 10 + diff.rawValue.count)
                )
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
        #expect(usSearch.targets.count >= 5)
        let euPassages = CleanRoomLexicon.shared.themedPassages(topic: .europe, difficulty: .expert)
        #expect(euPassages.first?.targets.count == 5)
    }

    @Test("Crossword stages vary their topic-specific fills")
    func crosswordTopicStageVariety() {
        let solutions = (1...8).map { stage in
            CrosswordPuzzleState.make(
                variant: .american_crossword,
                stage: stage,
                difficulty: .beginner,
                topic: .nature,
                seed: 0xC0FFEE
            )
        }

        let solutionStrings = solutions.map { $0.solution.map { $0.joined() }.joined(separator: "/") }
        #expect(Set(solutionStrings).count > 1)
        #expect(zip(solutionStrings, solutionStrings.dropFirst()).allSatisfy { $0 != $1 })
        let repeatedShapeHasFreshFill = Dictionary(grouping: solutions) { puzzle in
            puzzle.solution.map { row in row.map { $0 == "#" ? "#" : "." }.joined() }.joined(separator: "/")
        }.values.contains { Set($0.map { $0.solution.map { $0.joined() }.joined(separator: "/") }).count > 1 }
        #expect(repeatedShapeHasFreshFill)
        let lexicon = CleanRoomLexicon.shared
        let allClueWords = Set(lexicon.entries.map(\.answer))
        let natureWords = Set(lexicon.clues(for: .nature).map(\.answer))
        for puzzle in solutions {
            let topicalCount = puzzle.clues.filter { natureWords.contains($0.answer) }.count
            #expect(puzzle.clues.allSatisfy { allClueWords.contains($0.answer) })
            #expect(topicalCount >= 1)
        }

        let repeated = CrosswordPuzzleState.make(
            variant: .american_crossword,
            stage: 3,
            difficulty: .beginner,
            topic: .nature,
            seed: 0xC0FFEE
        )
        #expect(solutions[2].solution == repeated.solution)
    }

    @Test("Crossword topics and difficulty levels use multiple seeded fills")
    func crosswordTopicAndDifficultyVariety() {
        for topic in LexiconTopicPack.allCases where topic != .all {
            let topicWords = Set(CleanRoomLexicon.shared.clues(for: topic).map(\.answer))
            #expect(!topicWords.isEmpty)

            for difficulty in LexiconDifficultyLevel.allCases {
                let puzzles = [11, 29, 47, 83].map { seed in
                    CrosswordPuzzleState.make(
                        variant: .american_crossword,
                        stage: 1,
                        difficulty: difficulty,
                        topic: topic,
                        seed: UInt64(seed)
                    )
                }
                let solutions = puzzles.map { $0.solution.map { $0.joined() }.joined(separator: "/") }
                #expect(Set(solutions).count > 1, "No seeded variety for \(topic.rawValue) / \(difficulty.rawValue)")
                #expect(puzzles.allSatisfy { [5, 7, 9].contains($0.rows) && $0.rows == $0.cols })
                #expect(
                    puzzles.allSatisfy { $0.clues.contains { topicWords.contains($0.answer) } },
                    "Missing themed clue for \(topic.rawValue) / \(difficulty.rawValue)"
                )
                let dictionaryWords = Set(CleanRoomLexicon.shared.entries.map(\.answer))
                #expect(puzzles.allSatisfy { puzzle in
                    puzzle.clues.allSatisfy { dictionaryWords.contains($0.answer) }
                }, "Generated unsupported clue for \(topic.rawValue) / \(difficulty.rawValue)")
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

    @Test("Global geography topics, distinct Expert grids, Diagramless block invariant, and 100% WordHunt solvability")
    func globalAuditInvariants() {
        // 1. Distinct Expert 9x9 grids & Diagramless requires black blocks to win
        let exp1 = CrosswordPuzzleState.make(variant: .american_crossword, stage: 1, difficulty: .expert, seed: 0xE7)
        let exp2 = CrosswordPuzzleState.make(variant: .american_crossword, stage: 2, difficulty: .expert, seed: 0xE7)
        #expect(exp1.solution != exp2.solution)
        for diff in LexiconDifficultyLevel.allCases {
            for s in 1...4 {
                let pz = CrosswordPuzzleState.make(variant: .american_crossword, stage: s, difficulty: diff)
                for clue in pz.clues {
                    #expect(!clue.prompt.hasPrefix("Classic "), "Fallback clue in \(diff) stage \(s): \(clue.answer)")
                }
            }
        }
        var diag = CrosswordPuzzleState.make(
            variant: .diagramless_grid,
            stage: 1,
            difficulty: .beginner,
            topic: .nature,
            seed: 0xD1A
        )
        for r in 0..<diag.rows {
            for c in 0..<diag.cols where diag.solution[r][c] != "#" {
                _ = diag.setLetter(diag.solution[r][c], at: r, c)
            }
        }
        #expect(!diag.won, "Diagramless must NOT win until all black barrier blocks are placed!")
        for r in 0..<diag.rows {
            for c in 0..<diag.cols where diag.solution[r][c] == "#" {
                _ = diag.toggleDiagramlessBlock(at: r, c)
            }
        }
        #expect(diag.won)

        // 2. Every Topic across Global Geography works across stages 1..2 & produces solvable TargetWheel, Anagram, StoryLoom, SyllableBloom, SoundTwin, Rebus, ThemeWeave
        for topic in LexiconTopicPack.allCases {
            for stageNum in 1...2 {
                let wheel = TargetWheelState.make(stage: stageNum, topic: topic)
                let allowed = Set([wheel.centerLetter] + wheel.outerLetters)
                let validWheelWords = CleanRoomLexicon.shared.dictionaryWords.filter {
                    $0.count >= 4 && $0.contains(wheel.centerLetter) && $0.allSatisfy { ch in allowed.contains(String(ch)) }
                }
                #expect(validWheelWords.count >= wheel.targetWordCount, "Unsolvable wheel for topic \(topic.rawValue) stage \(stageNum)")

                let anagram = AnagramTwistState.make(stage: stageNum, topic: topic)
                var rackBag: [Character: Int] = [:]
                for l in anagram.rackLetters { if let ch = l.first { rackBag[ch, default: 0] += 1 } }
                let validAnagrams = CleanRoomLexicon.shared.dictionaryWords.filter { cand in
                    guard cand.count >= 3 else { return false }
                    var b = rackBag
                    for ch in cand {
                        guard let rem = b[ch], rem > 0 else { return false }
                        b[ch] = rem - 1
                    }
                    return true
                }
                #expect(validAnagrams.count >= anagram.targetCount, "Unsolvable anagram for topic \(topic.rawValue) stage \(stageNum)")

                let story = StoryLoomState.make(stage: stageNum, difficulty: .expert, topic: topic)
                #expect(story.blanks.count == 5)
                let bloom = SyllableBloomState.make(stage: stageNum, difficulty: .expert, topic: topic)
                #expect(bloom.targetWords.count == 6)
                let twin = SoundTwinState.make(stage: stageNum, difficulty: .expert, topic: topic)
                #expect(twin.tiles.count == 16)
                let rebus = PictureRebusState.make(stage: stageNum, difficulty: .expert, topic: topic)
                #expect(rebus.items.count == 5)
                let weave = ThemePathWeaveState.make(stage: stageNum, topic: topic)
                #expect(weave.targetWords.allSatisfy { $0.count == 5 && CleanRoomLexicon.shared.isValidWord($0) })
            }
            #expect(!CleanRoomLexicon.shared.themedPassages(topic: topic, difficulty: .intermediate).isEmpty)
        }

        // 3. Verify all 30 WordLadder stages have a valid <= 8 step BFS path
        let dictByLen4 = Array(CleanRoomLexicon.shared.dictionaryWords).filter { $0.count == 4 }
        for s in 1...30 {
            let l = WordLadderState.make(stage: s)
            var queue: [[String]] = [[l.startWord]]
            var visited: Set<String> = [l.startWord]
            var foundPath: [String]?
            while !queue.isEmpty {
                let path = queue.removeFirst()
                let cur = path.last!
                if cur == l.targetWord { foundPath = path; break }
                if path.count >= 8 { continue }
                for cand in dictByLen4 where !visited.contains(cand) && zip(cur, cand).filter({ $0.0 != $0.1 }).count == 1 {
                    visited.insert(cand)
                    queue.append(path + [cand])
                }
            }
            #expect(foundPath != nil, "No BFS ladder path found for stage \(s): \(l.startWord) -> \(l.targetWord)")
        }

        // 4. Verify all global themes & TestTierMode enum cases exist
        #expect(LexiconBoardTheme.allCases.count == 8)
        #expect(LexiconTestTierMode.allCases.count == 3)
    }

    @Test("Externalized JSON asset packs load from Bundle.module and support runtime drop-in enrichment")
    func externalizedAssetsAndEnrichment() throws {
        #expect(LexiconAssetLoader.bundledDataDirectory() != nil)
        let content = CleanRoomLexicon.shared.content
        #expect(content.clues.count >= 1100)
        #expect(content.stories.count >= 100)
        #expect(content.passages.count >= 150)
        #expect(content.syllablePresets.count >= 100)
        #expect(content.rebusRiddles.count >= 180)
        #expect(content.wordLadders.count == 30)
        #expect(content.perimeterBoxes.count == 15)
        #expect(content.endLinkStarters.count >= 25)
        #expect(content.templatesByDifficulty.count == 3)

        let tmpRoot = FileManager.default.temporaryDirectory.appendingPathComponent("LexiconEnrichTest-\(UUID().uuidString)", isDirectory: true)
        let cluesDir = tmpRoot.appendingPathComponent("clues", isDirectory: true)
        let vocabDir = tmpRoot.appendingPathComponent("vocabulary", isDirectory: true)
        try FileManager.default.createDirectory(at: cluesDir, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: vocabDir, withIntermediateDirectories: true)
        defer {
            CleanRoomLexicon.shared.resetToBundledContent(includeDefaultExternal: false)
            try? FileManager.default.removeItem(at: tmpRoot)
        }

        let customClueJSON = """
        {
          "topic": "Science",
          "entries": [
            {
              "answer": "EXOPLANET",
              "straightClue": "Planet orbiting a star outside the solar system",
              "crypticClue": "Distant world detected beyond our sun (9)",
              "category": "Science"
            }
          ]
        }
        """
        let customVocabJSON = """
        { "custom_expansion": ["SUPERNOVA", "PARSEC"] }
        """
        try customClueJSON.write(to: cluesDir.appendingPathComponent("custom_space.json"), atomically: true, encoding: .utf8)
        try customVocabJSON.write(to: vocabDir.appendingPathComponent("space_words.json"), atomically: true, encoding: .utf8)

        #expect(!CleanRoomLexicon.shared.isValidWord("EXOPLANET"))
        CleanRoomLexicon.shared.enrichFromExternalDirectory(tmpRoot)
        #expect(CleanRoomLexicon.shared.isValidWord("EXOPLANET"))
        #expect(CleanRoomLexicon.shared.isValidWord("SUPERNOVA"))
        #expect(CleanRoomLexicon.shared.clues(for: .science).contains { $0.answer == "EXOPLANET" })
    }

    @Test("Privacy policy and legal disclaimers cover on-device zero-telemetry, COPPA, health, and clean-room invariants")
    func privacyAndDisclaimersInvariants() {
        let registry = LexiconLegalRegistry.shared
        #expect(registry.sections.count >= 10)

        // 1. Privacy Categories & Zero Telemetry
        let privacySections = registry.sections(for: .privacy)
        #expect(privacySections.count >= 4)
        let allPrivacyText = privacySections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
        #expect(allPrivacyText.contains("zero telemetry") || allPrivacyText.contains("on-device"))
        #expect(allPrivacyText.contains("coppa"))
        #expect(allPrivacyText.contains("storekit"))
        #expect(allPrivacyText.contains("apple intelligence") || allPrivacyText.contains("ai coach"))

        // 2. Disclaimers: Clean-Room & Trademark Non-Affiliation
        let disclaimerSections = registry.sections(for: .disclaimers)
        #expect(disclaimerSections.count >= 3)
        let allDisclaimerText = disclaimerSections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
        #expect(allDisclaimerText.contains("clean-room"))
        #expect(allDisclaimerText.contains("not affiliated with") || allDisclaimerText.contains("trademark"))
        #expect(allDisclaimerText.contains("hasbro") || allDisclaimerText.contains("scrabble") || allDisclaimerText.contains("new york times"))

        // 3. Health & Non-Medical Cognitive Wellness
        #expect(allDisclaimerText.contains("not a medical device"))
        #expect(allDisclaimerText.contains("dementia") || allDisclaimerText.contains("alzheimer"))

        // 4. ADA & Accessibility Standards
        let complianceSections = registry.sections(for: .compliance)
        #expect(complianceSections.count >= 2)
        let allComplianceText = complianceSections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
        #expect(allComplianceText.contains("ada") || allComplianceText.contains("accessibility"))
        #expect(allComplianceText.contains("44x44") || allComplianceText.contains("wcag"))
        #expect(allComplianceText.contains("highest possible standards"))

        // 5. Verify no context engineering or certified jargon in user-facing legal registry
        let allLegalText = registry.sections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
        #expect(!allLegalText.contains("context engineering"))
        #expect(!allLegalText.contains("quad-space"))
        #expect(!allLegalText.contains("certified"))
    }

    @Test("Crossword templates provide global topic diversity and prevent Biology defaulting")
    func crosswordTopicDiversityInvariants() {
        let content = CleanRoomLexicon.shared.content
        #expect(content.templatesByTopic.count >= 10)

        let allTopicStages = [1, 2].map { stage in
            CrosswordPuzzleState.make(
                variant: .american_crossword,
                stage: stage,
                difficulty: .intermediate,
                topic: .all,
                seed: 0xD1CE
            )
        }
        #expect(allTopicStages[0].solution != allTopicStages[1].solution)

        for topic in LexiconTopicPack.allCases where topic != .all {
            let pz = CrosswordPuzzleState.make(
                variant: .american_crossword,
                stage: 1,
                difficulty: .intermediate,
                topic: topic,
                seed: 0xD1CE
            )
            let topicWords = Set(CleanRoomLexicon.shared.clues(for: topic).map(\.answer))
            #expect(pz.clues.contains { topicWords.contains($0.answer) }, "Missing themed answer for \(topic.rawValue)")
            let repeated = CrosswordPuzzleState.make(
                variant: .american_crossword,
                stage: 1,
                difficulty: .intermediate,
                topic: topic,
                seed: 0xD1CE
            )
            #expect(pz.solution == repeated.solution)
            for clue in pz.clues {
                #expect(!clue.prompt.hasPrefix("Classic "), "Fallback clue in \(topic.rawValue): \(clue.answer)")
            }
        }
    }
}
