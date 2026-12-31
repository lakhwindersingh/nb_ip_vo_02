import Foundation
import Testing
@testable import LexiconKit
@testable import LexiconUI

@Suite("LexiconForge Core & ADA Invariants", .serialized)
struct LexiconTests {
    @Test("Catalog includes 30 distinct copyright-safe games (17 Free + 13 Pro) without trademarked brands")
    func catalogIntegrity() {
        let games = WordGameCatalog.shared.allGames
        #expect(games.count == 30)
        #expect(Set(games.map(\.id)).count == 30)
        #expect(games.filter { $0.tier == .free }.count == 17)
        #expect(games.filter { $0.tier == .paid }.count == 13)
        #expect(WordGameCatalog.shared.games(in: .crosswordGrids).count == 15)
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
            for c in 0..<diag.cols where diag.solution[r][c] == "#" && !diag.userBlocks[r][c] {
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

    @Test("The five specialist crossword variants are distinct Pro catalog entries")
    func advancedCrosswordCatalogEntries() {
        let variants = CognitiveCrosswordVariant.allCases
        #expect(variants.count == 5)
        let entries = Dictionary(uniqueKeysWithValues: WordGameCatalog.shared.allGames.map { ($0.id, $0) })
        #expect(entries.count == 30)
        for variant in variants {
            #expect(entries[variant.rawValue]?.tier == .paid)
            #expect(entries[variant.rawValue]?.pillar == .crosswordGrids)
        }
    }

    @Test("Puzzle result callbacks are claimable once per completed stage")
    func cognitiveCompletionIsExactlyOnce() {
        var gate = CognitiveCrosswordCompletionGate()
        let incompleteClaimed = gate.claimIfSolved(false)
        let firstCompletionClaimed = gate.claimIfSolved(true)
        let duplicateCompletionClaimed = gate.claimIfSolved(true)
        #expect(!incompleteClaimed)
        #expect(firstCompletionClaimed)
        #expect(!duplicateCompletionClaimed)
        gate = CognitiveCrosswordCompletionGate()
        let nextStageCompletionClaimed = gate.claimIfSolved(true)
        #expect(nextStageCompletionClaimed)
    }

    @Test("Rebus Relay validates a shared multi-letter crossing token and guards coordinates")
    func rebusRelayCrossingAndBounds() {
        var puzzle = RebusRelayCrosswordState.make(stage: 1, difficulty: .expert, seed: 0xC0FFEE)
        let outOfBoundsRejected = puzzle.setCellValue("IN", at: -1)
        let longRebusRejected = puzzle.setCellValue("TOO", at: puzzle.rebusIndex)
        let longLetterRejected = puzzle.setCellValue("SP", at: 0)
        #expect(!outOfBoundsRejected)
        #expect(!longRebusRejected)
        #expect(!longLetterRejected)
        var allCellsAccepted = true
        for index in puzzle.solutionTokens.indices where puzzle.solutionTokens[index] != "#" {
            allCellsAccepted = puzzle.setCellValue(puzzle.solutionTokens[index], at: index) && allCellsAccepted
        }
        #expect(allCellsAccepted)
        #expect(puzzle.isComplete)
        #expect(puzzle.acrossAnswer == puzzle.acrossClue.answer)
        #expect(puzzle.downAnswer == puzzle.downClue.answer)
        let undone = puzzle.undo()
        #expect(undone)
        #expect(!puzzle.isComplete)
    }

    @Test("Meta-Key gates the final answer on source clues and exact extraction")
    func metaKeyExtractionAndCompletion() {
        var puzzle = MetaKeyCrosswordState.make(stage: 2, difficulty: .intermediate, seed: 2026)
        #expect(CognitiveCrosswordClue(id: "bad_low", prompt: "", answer: "WORD", extractionIndex: 0).extractedCharacter == nil)
        #expect(CognitiveCrosswordClue(id: "bad_high", prompt: "", answer: "WORD", extractionIndex: 5).extractedCharacter == nil)
        let earlyFinalRejected = puzzle.submitMetaAnswer("ECHO")
        #expect(!earlyFinalRejected)
        for clue in puzzle.themeClues {
            let accepted = puzzle.submitThemeAnswer(clue.answer, for: clue.id)
            #expect(accepted)
        }
        #expect(puzzle.extractedKey == "ECHO")
        let wrongFinalRejected = puzzle.submitMetaAnswer("NOPE")
        let correctFinalAccepted = puzzle.submitMetaAnswer("ECHO")
        #expect(!wrongFinalRejected)
        #expect(correctFinalAccepted)
        #expect(puzzle.isComplete)
        let postWinEntryRejected = puzzle.submitThemeAnswer("EAGLE", for: puzzle.themeClues[0].id)
        #expect(!postWinEntryRejected)
    }

    @Test("Twin grids keep bridge rows synchronized and remain bounds-safe")
    func twinGridBridgeSyncAndUndo() {
        var puzzle = TwinGridInterlockState.make(stage: 1, difficulty: .expert, seed: 77)
        let outOfBoundsRejected = puzzle.setCellValue("A", board: 0, row: 4, column: 0)
        let bridgeAccepted = puzzle.setCellValue("A", board: 0, row: 1, column: 0)
        #expect(!outOfBoundsRejected)
        #expect(bridgeAccepted)
        #expect(puzzle.entries[1][1][0] == "A")
        let bridgeUndone = puzzle.undo()
        #expect(bridgeUndone)
        #expect(puzzle.entries[0][1][0].isEmpty)
        #expect(puzzle.entries[1][1][0].isEmpty)

        for board in 0..<2 {
            for row in 0..<4 {
                for column in 0..<4 {
                    let letter = Array(puzzle.solutions[board][row])[column]
                    let accepted = puzzle.setCellValue(String(letter), board: board, row: row, column: column)
                    #expect(accepted)
                }
            }
        }
        #expect(puzzle.isComplete)
        let solvedGridUndone = puzzle.undo()
        #expect(solvedGridUndone)
        #expect(!puzzle.isComplete)
    }

    @Test("Word squares enforce row-column symmetry and deterministic seeded layouts")
    func wordSquareSymmetryAndDeterminism() {
        var puzzle = WordSquareCrossState.make(stage: 3, difficulty: .expert, seed: 0xB411)
        let repeated = WordSquareCrossState.make(stage: 3, difficulty: .expert, seed: 0xB411)
        #expect(puzzle.solutionRows == repeated.solutionRows)
        #expect(puzzle.solutionRows.count == 4)
        #expect(puzzle.hasUniqueSolution)
        let ambiguousRowChoices = WordSquareCrossState.solutionCount(
            rowAnswerSets: [["BALL", "WALL"], ["AREA"], ["LEAD"], ["LADY"]],
            candidates: ["BALL", "WALL", "AREA", "LEAD", "LADY"]
        )
        #expect(ambiguousRowChoices == 2)
        let multipleLettersRejected = puzzle.setCellValue("AB", row: 0, column: 0)
        let outOfBoundsRejected = puzzle.setCellValue("A", row: 4, column: 0)
        #expect(!multipleLettersRejected)
        #expect(!outOfBoundsRejected)
        for row in 0..<puzzle.solutionRows.count {
            for (column, letter) in puzzle.solutionRows[row].enumerated() {
                let accepted = puzzle.setCellValue(String(letter), row: row, column: column)
                #expect(accepted)
            }
        }
        #expect(puzzle.isComplete)
        #expect(puzzle.columnAnswers == puzzle.solutionRows)
    }

    @Test("Chain-Link checks clue answers and each declared word transformation")
    func chainLinkTransformationsAndCompletion() {
        var puzzle = ChainLinkCrosswordState.make(stage: 1, difficulty: .expert, seed: 404)
        #expect(!CognitiveWordTransition(from: "CARE", to: "CART", change: .delete).isValid)
        #expect(!CognitiveWordTransition(from: "STAR", to: "START", change: .substitute).isValid)
        #expect(puzzle.transitions.count == 2)
        let transitionsAreValid = puzzle.transitions.allSatisfy { $0.isValid }
        let wrongAnswerRejected = puzzle.submitAnswer("WRONG", for: puzzle.themeClues[0].id)
        #expect(transitionsAreValid)
        #expect(!wrongAnswerRejected)
        for clue in puzzle.themeClues + puzzle.crossingClues {
            let accepted = puzzle.submitAnswer(clue.answer, for: clue.id)
            #expect(accepted)
        }
        #expect(puzzle.isComplete)
        #expect(puzzle.transitions.allSatisfy { $0.isValid })
    }

    @Test("All cognitive crossword stages remain deterministic and valid at each difficulty")
    func cognitiveCrosswordStageCoverage() {
        let seed: UInt64 = 0xDADA
        var stageWordSquares: Set<String> = []
        var stageRebusPairs: Set<String> = []
        var stageMetaSets: Set<String> = []
        var stageChains: Set<String> = []
        let lexicon = CleanRoomLexicon.shared
        for difficulty in LexiconDifficultyLevel.allCases {
            for stage in 1...10 {
                var rebus = RebusRelayCrosswordState.make(stage: stage, difficulty: difficulty, seed: seed)
                let repeatedRebus = RebusRelayCrosswordState.make(stage: stage, difficulty: difficulty, seed: seed)
                #expect(rebus.stage == stage)
                #expect(rebus.solutionTokens == repeatedRebus.solutionTokens)
                #expect(rebus.solutionTokens.count == 9)
                stageRebusPairs.insert("\(rebus.acrossClue.answer)/\(rebus.downClue.answer)")
                for index in rebus.solutionTokens.indices where rebus.solutionTokens[index] != "#" {
                    let accepted = rebus.setCellValue(rebus.solutionTokens[index], at: index)
                    #expect(accepted)
                }
                #expect(rebus.isComplete)

                var meta = MetaKeyCrosswordState.make(stage: stage, difficulty: difficulty, seed: seed)
                stageMetaSets.insert(meta.themeClues.map(\.answer).joined(separator: "/"))
                for clue in meta.themeClues {
                    let accepted = meta.submitThemeAnswer(clue.answer, for: clue.id)
                    #expect(accepted)
                }
                #expect(meta.extractedKey == "ECHO")
                let metaAccepted = meta.submitMetaAnswer("ECHO")
                #expect(metaAccepted)
                #expect(meta.isComplete)

                var twin = TwinGridInterlockState.make(stage: stage, difficulty: difficulty, seed: seed)
                #expect(twin.solutions.count == 2)
                #expect(twin.solutions[0][1] == twin.solutions[1][1])
                #expect(twin.solutions[0][2] == twin.solutions[1][2])
                #expect(twin.grids.allSatisfy { $0.cells.count == $0.rows * $0.columns })
                for board in 0..<2 {
                    for row in 0..<4 {
                        for (column, letter) in twin.solutions[board][row].enumerated() {
                            if twin.entries[board][row][column] == String(letter) { continue }
                            let accepted = twin.setCellValue(String(letter), board: board, row: row, column: column)
                            #expect(accepted)
                        }
                    }
                }
                #expect(twin.isComplete)

                var wordSquare = WordSquareCrossState.make(stage: stage, difficulty: difficulty, seed: seed)
                #expect(wordSquare.stage == stage)
                #expect(wordSquare.hasUniqueSolution)
                stageWordSquares.insert(wordSquare.solutionRows.joined(separator: "/"))
                for row in 0..<wordSquare.solutionRows.count {
                    for (column, letter) in wordSquare.solutionRows[row].enumerated() {
                        if wordSquare.entries[row][column] == String(letter) { continue }
                        let accepted = wordSquare.setCellValue(String(letter), row: row, column: column)
                        #expect(accepted)
                    }
                }
                #expect(wordSquare.isComplete)

                let chain = ChainLinkCrosswordState.make(stage: stage, difficulty: difficulty, seed: seed)
                #expect(chain.stage == stage)
                #expect(chain.transitions.count == 2)
                #expect(chain.transitions.allSatisfy { $0.isValid })
                stageChains.insert(chain.themeClues.map(\.answer).joined(separator: "/"))
                var completedChain = chain
                for clue in completedChain.themeClues + completedChain.crossingClues {
                    let accepted = completedChain.submitAnswer(clue.answer, for: clue.id)
                    #expect(accepted)
                }
                #expect(completedChain.isComplete)

                let authoredAnswers = [
                    rebus.acrossClue.answer,
                    rebus.downClue.answer,
                    meta.themeClues.map(\.answer).joined(separator: " "),
                    twin.solutions.flatMap { $0 }.joined(separator: " "),
                    wordSquare.solutionRows.joined(separator: " "),
                    chain.themeClues.map(\.answer).joined(separator: " "),
                    chain.crossingClues.map(\.answer).joined(separator: " ")
                ].flatMap { $0.split(separator: " ").map(String.init) }
                let missingAnswers = authoredAnswers.filter { !lexicon.isValidWord($0) }
                #expect(missingAnswers.isEmpty, "Unrecognized clean-room answers: \(missingAnswers)")
            }
        }
        #expect(stageRebusPairs.count == 10)
        #expect(stageMetaSets.count == 10)
        #expect(stageChains.count == 10)
        #expect(stageWordSquares.count == 4)
        #expect(RebusRelayCrosswordState.make(stage: 99, difficulty: .expert, seed: seed).stage == 10)
        #expect(WordSquareCrossState.make(stage: 99, difficulty: .expert, seed: seed).stage == 10)
    }

    @Test("Cipher Codeword undo & check keep bijection synchronized, PictureRebus clue switch rebuilds pool, and negative stages clamp safely")
    func boundaryAndBijectionRegressionTests() {
        var cipher = CrosswordPuzzleState.make(variant: .cipher_codeword, stage: 1, difficulty: .beginner, seed: 1234)
        var targetCoord: CellCoord?
        var targetCode = 0
        for r in 0..<cipher.rows where targetCoord == nil {
            for c in 0..<cipher.cols {
                let code = cipher.cipherNumbers[r][c]
                if code > 0 && cipher.cipherAssignments[code] == nil {
                    targetCoord = CellCoord(r, c)
                    targetCode = code
                    break
                }
            }
        }
        if let coord = targetCoord {
            let unusedLetter = (65...90).map { String(UnicodeScalar($0)!) }.first { !cipher.cipherAssignments.values.contains($0) }!
            let setAccepted = cipher.setLetter(unusedLetter, at: coord.r, coord.c)
            #expect(setAccepted)
            #expect(cipher.cipherAssignments[targetCode] == unusedLetter)
            let undoAccepted = cipher.undo()
            #expect(undoAccepted)
            #expect(cipher.cipherAssignments[targetCode] == nil)
        }

        var rebus = PictureRebusState.make(stage: 0, difficulty: .beginner, seed: 77)
        #expect(rebus.stage == 1)
        rebus.selectItem(at: 1)
        #expect(rebus.currentIndex == 1)
        if let item = rebus.currentItem {
            #expect(rebus.letterPool.count >= item.answer.count)
            #expect(Set(item.answer.map(String.init)).isSubset(of: Set(rebus.letterPool)))
        }

        let ws = WordSearchState.make(stage: -5, difficulty: .beginner, seed: 10)
        #expect(ws.grid.count == 7)
        let rush = AdjacentRushState.make(stage: -2, difficulty: .beginner, seed: 10)
        #expect(rush.gridSize == 4)
    }

    @Test("Challenge profiles rise by stage and difficulty and clamp unsafe ranges")
    func challengeProfileOrderingAndBounds() {
        let calibration = LexiconChallengeCalibrationRegistry.calibration(for: "american_crossword")!
        for difficulty in LexiconDifficultyLevel.allCases {
            let scores = (1...10).map { stage in
                let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: 10)
                #expect(profile.stage == stage)
                #expect(profile.maxStages == 10)
                return calibration.score(profile.targetSignature)
            }
            #expect(zip(scores, scores.dropFirst()).allSatisfy { $0.0 < $0.1 })
        }

        let sameStageScores = LexiconDifficultyLevel.allCases.map { difficulty in
            calibration.score(LexiconChallengeProfile.make(stage: 5, difficulty: difficulty, maxStages: 10).targetSignature)
        }
        #expect(zip(sameStageScores, sameStageScores.dropFirst()).allSatisfy { $0.0 < $0.1 })

        let belowRange = LexiconChallengeProfile.make(stage: Int.min, difficulty: .beginner, maxStages: 10)
        #expect(belowRange.stage == 1)
        #expect(belowRange.normalizedStageProgress == 0)
        let aboveRange = LexiconChallengeProfile.make(stage: Int.max, difficulty: .expert, maxStages: Int.max)
        #expect(aboveRange.stage == Int.max)
        #expect(aboveRange.normalizedStageProgress == 1)
        let singleStage = LexiconChallengeProfile.make(stage: 99, difficulty: .intermediate, maxStages: 0)
        #expect(singleStage.stage == 1)
        #expect(singleStage.maxStages == 1)
        #expect(singleStage.normalizedStageProgress == 0)
    }

    @Test("Challenge signatures normalize features and registry scores all catalog games deterministically")
    func challengeSignaturesAndCalibrationRegistry() {
        let signature = LexiconChallengeSignature(
            reasoningDepth: -0.5,
            branchingSearch: 1.5,
            constraintDensity: .nan,
            memorySequenceLoad: .infinity,
            scaffolding: 0.4
        )
        #expect(signature.reasoningDepth == 0)
        #expect(signature.branchingSearch == 1)
        #expect(signature.constraintDensity == 0)
        #expect(signature.memorySequenceLoad == 0)
        #expect(signature.scaffolding == 0.4)

        let catalog = WordGameCatalog.shared.allGames
        #expect(LexiconChallengeCalibrationRegistry.registeredGameIDs == Set(catalog.map(\.id)))
        for entry in catalog {
            guard let calibration = LexiconChallengeCalibrationRegistry.calibration(for: entry) else {
                #expect(Bool(false), "Missing calibration for \(entry.id)")
                continue
            }
            #expect((0.08...0.30).contains(calibration.tolerance))
            let weights = calibration.weights
            for weight in [weights.reasoningDepth, weights.branchingSearch, weights.constraintDensity,
                           weights.memorySequenceLoad, weights.scaffolding] {
                #expect(weight.isFinite && (0...1).contains(weight))
            }

            let first = LexiconChallengeProfile.make(stage: entry.maxStages, difficulty: .expert, maxStages: entry.maxStages)
            let repeated = LexiconChallengeProfile.make(stage: entry.maxStages, difficulty: .expert, maxStages: entry.maxStages)
            #expect(first == repeated)
            #expect(first.normalizedStageProgress == 1)
            #expect(first.targetBand(using: calibration).contains(calibration.score(first.targetSignature)))
            #expect(first.contains(first.targetSignature, using: calibration))
        }
        #expect(LexiconChallengeCalibrationRegistry.calibration(for: "unknown_game") == nil)

        let boundedWeights = LexiconChallengeFeatureWeights(
            reasoningDepth: -1,
            branchingSearch: 2,
            constraintDensity: .nan,
            memorySequenceLoad: .infinity,
            scaffolding: 0
        )
        #expect(boundedWeights.reasoningDepth == 0)
        #expect(boundedWeights.branchingSearch == 1)
        #expect(boundedWeights.constraintDensity == 0)
        #expect(boundedWeights.memorySequenceLoad == 0)
        let zeroWeightCalibration = LexiconChallengeCalibration(
            weights: LexiconChallengeFeatureWeights(
                reasoningDepth: 0,
                branchingSearch: 0,
                constraintDensity: 0,
                memorySequenceLoad: 0,
                scaffolding: 0
            ),
            tolerance: .infinity
        )
        #expect(zeroWeightCalibration.tolerance == 0.16)
        #expect(zeroWeightCalibration.score(signature) == signature.challengeIntensity)
    }

    @Test("All crossword variants calibrate monotonically across stages without invalid clue geometry")
    func crosswordChallengeCalibrationAcrossVariants() {
        let variants: [CrosswordVariant] = [
            .american_crossword, .cryptic_crossword, .lattice_crossword, .acrostic_quote,
            .arrowword_scandi, .criss_cross_fill_in, .cipher_codeword, .diagramless_grid,
            .skeleton_crossword, .spiral_crossword
        ]
        for variant in variants {
            guard let calibration = LexiconChallengeCalibrationRegistry.calibration(for: variant.rawValue) else {
                #expect(Bool(false), "Missing calibration for \(variant.rawValue)")
                continue
            }
            for difficulty in LexiconDifficultyLevel.allCases {
                var scores: [Double] = []
                for stage in 1...10 {
                    let puzzle = CrosswordPuzzleState.make(
                        variant: variant,
                        stage: stage,
                        difficulty: difficulty,
                        seed: 0xC0FFEE
                    )
                    let repeated = CrosswordPuzzleState.make(
                        variant: variant,
                        stage: stage,
                        difficulty: difficulty,
                        seed: 0xC0FFEE
                    )
                    #expect(puzzle.stage == stage)
                    #expect(puzzle.solution == repeated.solution)
                    #expect(puzzle.realizedChallengeSignature == repeated.realizedChallengeSignature)
                    scores.append(calibration.score(puzzle.realizedChallengeSignature))
                    for clue in puzzle.clues {
                        #expect(!clue.coords.isEmpty)
                        #expect(clue.coords.count == clue.answer.count)
                        #expect(clue.coords.allSatisfy { puzzle.isValidCoord($0.r, $0.c) })
                        #expect(String(clue.coords.map { puzzle.solution[$0.r][$0.c] }.joined()) == clue.answer)
                    }
                }
                #expect(zip(scores, scores.dropFirst()).allSatisfy { $0.0 <= $0.1 })
                #expect(scores.last! > scores.first!)
            }
        }
    }

    @Test("Cognitive crossword variants consume the shared stage profile and preserve their rule constraints")
    func cognitiveCrosswordChallengeCalibrationAcrossVariants() {
        func stateProfile(
            _ variant: CognitiveCrosswordVariant,
            stage: Int,
            difficulty: LexiconDifficultyLevel
        ) -> (LexiconChallengeProfile, LexiconChallengeSignature, Bool, Int) {
            switch variant {
            case .rebusRelay:
                let state = RebusRelayCrosswordState.make(stage: stage, difficulty: difficulty, seed: 0xC0FFEE)
                let givens = state.entries.filter { !$0.isEmpty && $0 != "#" }.count
                return (state.challengeProfile, state.realizedChallengeSignature, state.solutionTokens.count == 9, givens)
            case .metaKey:
                let state = MetaKeyCrosswordState.make(stage: stage, difficulty: difficulty, seed: 0xC0FFEE)
                let valid = state.themeClues.count == 4 && state.themeClues.allSatisfy { $0.extractedCharacter != nil }
                return (state.challengeProfile, state.realizedChallengeSignature, valid, state.themeClues.count)
            case .twinGridInterlock:
                let state = TwinGridInterlockState.make(stage: stage, difficulty: difficulty, seed: 0xC0FFEE)
                let givens = state.entries.flatMap { board in board.flatMap { row in row } }.filter { !$0.isEmpty }.count
                let valid = state.solutions.count == 2 && state.solutions.allSatisfy { $0.count == 4 && $0.allSatisfy { $0.count == 4 } }
                return (state.challengeProfile, state.realizedChallengeSignature, valid, givens)
            case .wordSquare:
                let state = WordSquareCrossState.make(stage: stage, difficulty: difficulty, seed: 0xC0FFEE)
                let givens = state.entries.flatMap { $0 }.filter { !$0.isEmpty }.count
                return (state.challengeProfile, state.realizedChallengeSignature, state.hasUniqueSolution, givens)
            case .chainLink:
                let state = ChainLinkCrosswordState.make(stage: stage, difficulty: difficulty, seed: 0xC0FFEE)
                let valid = state.transitions.count == 2 && state.transitions.allSatisfy(\.isValid)
                return (state.challengeProfile, state.realizedChallengeSignature, valid, state.transitions.count)
            }
        }

        for variant in CognitiveCrosswordVariant.allCases {
            guard let calibration = LexiconChallengeCalibrationRegistry.calibration(for: variant.rawValue) else {
                #expect(Bool(false), "Missing calibration for \(variant.rawValue)")
                continue
            }
            for difficulty in LexiconDifficultyLevel.allCases {
                var scores: [Double] = []
                var supportCounts: [Int] = []
                for stage in 1...10 {
                    let (profile, signature, mechanicsValid, supportCount) = stateProfile(variant, stage: stage, difficulty: difficulty)
                    #expect(profile.stage == stage)
                    #expect(profile.maxStages == 10)
                    #expect(mechanicsValid)
                    #expect(signature == profile.targetSignature)
                    scores.append(calibration.score(signature))
                    supportCounts.append(supportCount)
                }
                #expect(zip(scores, scores.dropFirst()).allSatisfy { $0.0 < $0.1 })
                if variant == .rebusRelay || variant == .twinGridInterlock || variant == .wordSquare {
                    #expect(zip(supportCounts, supportCounts.dropFirst()).allSatisfy { $0.0 >= $0.1 })
                }
            }
        }
    }

    @Test("Word Hunt and Family Workshop makers route every stage and difficulty through calibration")
    func wordHuntAndFamilyChallengeCalibrationAcrossCatalog() {
        func generate(
            entry: LexiconGameEntry,
            stage: Int,
            difficulty: LexiconDifficultyLevel
        ) -> (Int, LexiconChallengeProfile, LexiconChallengeSignature, Bool, String) {
            switch entry.id {
            case "classic_word_search":
                let state = WordSearchState.make(stage: stage, difficulty: difficulty, topic: .nature, seed: 0xC0FFEE, maxStages: entry.maxStages)
                let fingerprint = state.grid.map { $0.joined() }.joined(separator: "/")
                return (state.stage, state.challengeProfile, state.realizedChallengeSignature, state.grid.count == state.gridSize && !state.targets.isEmpty, fingerprint)
            case "theme_path_weave":
                let state = ThemePathWeaveState.make(stage: stage, difficulty: difficulty, topic: .nature, maxStages: entry.maxStages)
                let fingerprint = state.grid.map { $0.joined() }.joined(separator: "/")
                return (state.stage, state.challengeProfile, state.realizedChallengeSignature, state.targetWords.count == 4 && state.grid.flatMap { $0 }.count == 20, fingerprint)
            case "boggle_adjacent_rush":
                let state = AdjacentRushState.make(stage: stage, difficulty: difficulty, seed: 0xC0FFEE, maxStages: entry.maxStages)
                let fingerprint = state.grid.map { $0.joined() }.joined(separator: "/")
                return (state.stage, state.challengeProfile, state.realizedChallengeSignature, state.grid.count == state.gridSize && state.targetScore > 0, fingerprint)
            case "target_letter_wheel":
                let state = TargetWheelState.make(stage: stage, difficulty: difficulty, topic: .nature, maxStages: entry.maxStages)
                let validWheel = state.centerLetter.count == 1 && !state.outerLetters.isEmpty && state.outerLetters.allSatisfy { $0.count == 1 }
                return (state.stage, state.challengeProfile, state.realizedChallengeSignature, validWheel && state.targetWordCount > 0, state.centerLetter + state.outerLetters.joined() + "\(state.targetWordCount)")
            case "word_ladder":
                let state = WordLadderState.make(stage: stage, difficulty: difficulty, maxStages: entry.maxStages)
                return (state.stage, state.challengeProfile, state.realizedChallengeSignature, state.startWord.count == state.targetWord.count, "\(state.startWord)>\(state.targetWord)")
            case "anagram_pangram_hunt":
                let state = AnagramTwistState.make(stage: stage, difficulty: difficulty, topic: .nature, maxStages: entry.maxStages)
                return (state.stage, state.challengeProfile, state.realizedChallengeSignature, state.targetCount > 0 && !state.rackLetters.isEmpty, state.rackLetters.joined() + "\(state.targetCount)")
            case "shiritori_word_chain":
                let state = EndLinkChainState.make(stage: stage, difficulty: difficulty, maxStages: entry.maxStages)
                return (state.stage, state.challengeProfile, state.realizedChallengeSignature, state.targetLength >= state.chain.count, "\(state.chain.joined())\(state.targetLength)")
            case "hidden_passage_hunt":
                let state = HiddenPassageState.make(stage: stage, difficulty: difficulty, topic: .nature, maxStages: entry.maxStages)
                return (state.stage, state.challengeProfile, state.realizedChallengeSignature, !state.passage.isEmpty && !state.targets.isEmpty, state.passage + state.targets.joined())
            case "perimeter_chain_box":
                let state = PerimeterBoxState.make(stage: stage, difficulty: difficulty, maxStages: entry.maxStages)
                return (state.stage, state.challengeProfile, state.realizedChallengeSignature, state.sides.count == 4 && state.sides.allSatisfy { $0.count == 3 }, state.sides.flatMap { $0 }.joined() + "\(state.parWords)")
            case "logic_word_deduction":
                let state = EchoWordState.make(stage: stage, difficulty: difficulty, topic: .nature, maxStages: entry.maxStages)
                return (state.stage, state.challengeProfile, state.realizedChallengeSignature, state.secretWord.count == state.wordLength && state.maxAttempts >= 4, state.secretWord + "\(state.maxAttempts)")
            case "story_loom_blanks":
                let state = StoryLoomState.make(stage: stage, difficulty: difficulty, topic: .nature, seed: 0xC0FFEE, maxStages: entry.maxStages)
                return (state.stage, state.challengeProfile, state.realizedChallengeSignature, !state.blanks.isEmpty && state.wordBank.count >= state.blanks.count, state.title + state.blanks.map(\.answer).joined() + state.wordBank.joined())
            case "syllable_bloom_builder":
                let state = SyllableBloomState.make(stage: stage, difficulty: difficulty, topic: .nature, seed: 0xC0FFEE, maxStages: entry.maxStages)
                return (state.stage, state.challengeProfile, state.realizedChallengeSignature, !state.targetWords.isEmpty && !state.petals.isEmpty, state.targetWords.joined() + state.petals.map(\.text).joined())
            case "sound_twin_echo":
                let state = SoundTwinState.make(stage: stage, difficulty: difficulty, topic: .nature, seed: 0xC0FFEE, maxStages: entry.maxStages)
                let fingerprint = state.tiles.sorted { $0.id < $1.id }.map(\.word).joined()
                return (state.stage, state.challengeProfile, state.realizedChallengeSignature, state.totalPairs > 0 && state.tiles.count == state.totalPairs * 2, fingerprint)
            case "compass_word_maze":
                let state = CompassTrailState.make(stage: stage, difficulty: difficulty, topic: .nature, seed: 0xC0FFEE, maxStages: entry.maxStages)
                let letters = state.letterAt.sorted { lhs, rhs in
                    lhs.key.r == rhs.key.r ? lhs.key.c < rhs.key.c : lhs.key.r < rhs.key.r
                }.map { "\($0.key.r),\($0.key.c):\($0.value)" }.joined()
                return (state.stage, state.challengeProfile, state.realizedChallengeSignature, !state.targetWords.isEmpty && !state.letterAt.isEmpty, state.targetWords.joined() + letters)
            default:
                let state = PictureRebusState.make(stage: stage, difficulty: difficulty, topic: .nature, seed: 0xC0FFEE, maxStages: entry.maxStages)
                return (state.stage, state.challengeProfile, state.realizedChallengeSignature, !state.items.isEmpty && !state.letterPool.isEmpty, state.items.map(\.answer).joined() + state.letterPool.joined())
            }
        }

        let entries = WordGameCatalog.shared.allGames.filter { $0.pillar == .wordHunts || $0.pillar == .familyWorkshop }
        #expect(entries.count == 15)
        for entry in entries {
            guard let calibration = LexiconChallengeCalibrationRegistry.calibration(for: entry) else {
                #expect(Bool(false), "Missing calibration for \(entry.id)")
                continue
            }
            for difficulty in LexiconDifficultyLevel.allCases {
                var scores: [Double] = []
                for stage in 1...entry.maxStages {
                    let generated = generate(entry: entry, stage: stage, difficulty: difficulty)
                    #expect(generated.0 == stage)
                    #expect(generated.1.difficulty == difficulty)
                    #expect(generated.1.maxStages == entry.maxStages)
                    #expect(generated.2 == generated.1.targetSignature)
                    #expect(generated.3, "Invalid generated state for \(entry.id), stage \(stage), \(difficulty)")
                    scores.append(calibration.score(generated.2))
                    if stage == 1 {
                        #expect(generated.4 == generate(entry: entry, stage: stage, difficulty: difficulty).4)
                    }
                }
                #expect(zip(scores, scores.dropFirst()).allSatisfy { $0.0 < $0.1 })
                #expect(scores.last! > scores.first!)
            }
        }

        let allGames = WordGameCatalog.shared.allGames
        for stage in 1...10 {
            for difficulty in LexiconDifficultyLevel.allCases {
                let scores = allGames.compactMap { entry -> Double? in
                    guard let calibration = LexiconChallengeCalibrationRegistry.calibration(for: entry) else { return nil }
                    let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: entry.maxStages)
                    return calibration.score(profile.targetSignature)
                }
                #expect(scores.count == allGames.count)
                #expect((scores.max() ?? 0) - (scores.min() ?? 0) <= 0.05)
            }
        }
    }

    @Test("Challenge-reporting state decodes saves without optional profile metadata")
    func challengeReportingLegacyDecode() throws {
        let current = WordSearchState.make(stage: 4, difficulty: .expert, topic: .nature, seed: 0xC0FFEE)
        let encoded = try JSONEncoder().encode(current)
        var legacyObject = try #require(JSONSerialization.jsonObject(with: encoded) as? [String: Any])
        legacyObject.removeValue(forKey: "configuredDifficulty")
        legacyObject.removeValue(forKey: "configuredMaxStages")
        let legacyData = try JSONSerialization.data(withJSONObject: legacyObject)
        let restored = try JSONDecoder().decode(WordSearchState.self, from: legacyData)
        #expect(restored.stage == current.stage)
        #expect(restored.grid == current.grid)
        #expect(restored.configuredDifficulty == nil)
        #expect(restored.challengeProfile.difficulty == .intermediate)
    }

    @Test("TestPlan configurations cover free-tier catalog, stage bounds, and rules completeness")
    func testPlanFreeCountStagesAndRulesCompleteness() throws {
        let catalog = WordGameCatalog.shared
        let freeCount = catalog.allGames.filter { $0.tier == .free }.count
        #expect(freeCount == 17)
        #expect(catalog.allGames.count == 30)
        for entry in catalog.allGames {
            #expect(entry.maxStages >= 1)
            #expect(!entry.tagline.isEmpty)
            #expect(!entry.howToPlay.isEmpty)
            #expect(!entry.strategies.isEmpty)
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
}
