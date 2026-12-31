import Foundation

// MARK: - 21. Story Loom (Interactive Storybook Fill-in-the-Blanks)

public struct StoryLoomBlank: Identifiable, Hashable, Codable, Sendable {
    public let id: Int
    public let answer: String
    public let hint: String
    public var placedWord: String?

    public init(id: Int, answer: String, hint: String, placedWord: String? = nil) {
        self.id = id
        self.answer = answer.uppercased()
        self.hint = hint
        self.placedWord = placedWord
    }
}

public struct StoryLoomState: Codable, LexiconChallengeReporting {
    public let stage: Int
    public var configuredDifficulty: LexiconDifficultyLevel? = nil
    public var configuredMaxStages: Int? = nil
    public let topicLabel: String
    public let title: String
    public let segments: [String]
    public var blanks: [StoryLoomBlank]
    public let wordBank: [String]
    public var undoHistory: [[String?]] = []
    public var lastNotice: String?
    public var won: Bool = false

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel = .intermediate,
        topic: LexiconTopicPack = .all,
        seed: UInt64 = 7101,
        maxStages: Int = 10
    ) -> StoryLoomState {
        let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: maxStages)
        let allTemplates = CleanRoomLexicon.shared.content.stories
        let filtered = topic == .all ? allTemplates : allTemplates.filter { $0.topic.lowercased() == topic.rawValue.lowercased() }
        let fallback = LexiconStoryTemplateData(
            topic: "Nature",
            title: "Morning in the Cedar Valley",
            segments: ["At ", ", mist drifted above the ", " beside tall ", " needles."],
            answers: [
                LexiconStoryAnswerData(word: "DAWN", hint: "First light of day"),
                LexiconStoryAnswerData(word: "LAKE", hint: "Inland fresh water"),
                LexiconStoryAnswerData(word: "PINE", hint: "Evergreen tree")
            ],
            decoys: ["SAND", "WAVE"]
        )
        let pool = filtered.isEmpty ? (allTemplates.isEmpty ? [fallback] : allTemplates) : filtered
        let safeStage = profile.stage
        let chosen = pool[(safeStage - 1) % pool.count]

        let baseBlankLimit = difficulty == .beginner ? 3 : (difficulty == .intermediate ? 4 : 5)
        let blankLimit = min(chosen.answers.count, baseBlankLimit + Int((profile.normalizedStageProgress * 2).rounded()))
        var builtSegments: [String] = []
        var builtBlanks: [StoryLoomBlank] = []
        for idx in 0..<blankLimit {
            builtSegments.append(chosen.segments[idx])
            let item = chosen.answers[idx]
            builtBlanks.append(StoryLoomBlank(id: idx, answer: item.word, hint: item.hint))
        }
        var tail = ""
        for idx in blankLimit..<chosen.answers.count {
            tail += chosen.answers[idx].word.lowercased() + chosen.segments[idx + 1]
        }
        if blankLimit == chosen.answers.count {
            tail = chosen.segments[chosen.answers.count]
        } else {
            tail = chosen.segments[blankLimit] + tail
        }
        builtSegments.append(tail)

        let baseDecoyCount = difficulty == .beginner ? 0 : (difficulty == .intermediate ? 1 : 2)
        let decoyCount = min(chosen.decoys.count, baseDecoyCount + Int((profile.normalizedStageProgress * 2).rounded()))
        var bank = builtBlanks.map(\.answer) + Array(chosen.decoys.prefix(decoyCount))
        var rng = LexiconSeedRNG(seed: seed &+ UInt64(safeStage) &* 131 &+ UInt64(blankLimit * 19))
        rng.shuffle(&bank)

        var state = StoryLoomState(
            stage: safeStage,
            topicLabel: chosen.topic,
            title: chosen.title,
            segments: builtSegments,
            blanks: builtBlanks,
            wordBank: bank
        )
        state.configuredDifficulty = difficulty
        state.configuredMaxStages = profile.maxStages
        return state
    }

    public var completedStoryText: String {
        var text = ""
        for i in 0..<blanks.count {
            text += segments[i]
            text += blanks[i].placedWord ?? "____"
        }
        if let lastSeg = segments.last {
            text += lastSeg
        }
        return text
    }

    public var usedWords: Set<String> {
        Set(blanks.compactMap(\.placedWord))
    }

    @discardableResult
    public mutating func place(_ word: String, intoBlank index: Int) -> Bool {
        guard !won, index >= 0, index < blanks.count else { return false }
        let up = word.uppercased()
        guard wordBank.contains(up) else { return false }
        undoHistory.append(blanks.map(\.placedWord))
        for i in 0..<blanks.count where blanks[i].placedWord == up {
            blanks[i].placedWord = nil
        }
        blanks[index].placedWord = up
        lastNotice = nil
        evaluateIfFilled()
        return true
    }

    public mutating func clearBlank(_ index: Int) {
        guard !won, index >= 0, index < blanks.count, blanks[index].placedWord != nil else { return }
        undoHistory.append(blanks.map(\.placedWord))
        blanks[index].placedWord = nil
        lastNotice = nil
    }

    @discardableResult
    public mutating func undo() -> Bool {
        guard !won, let prev = undoHistory.popLast(), prev.count == blanks.count else { return false }
        for i in 0..<blanks.count {
            blanks[i].placedWord = prev[i]
        }
        lastNotice = "Restored previous story weave."
        return true
    }

    private mutating func evaluateIfFilled() {
        guard blanks.allSatisfy({ $0.placedWord != nil }) else { return }
        if blanks.allSatisfy({ $0.placedWord == $0.answer }) {
            won = true
            lastNotice = "Story woven cleanly! Tap Read Story to listen together."
        } else {
            let wrongCount = blanks.filter { $0.placedWord != $0.answer }.count
            lastNotice = "\(wrongCount) blank\(wrongCount == 1 ? "" : "s") need a warmer fit — tap a word or Undo to swap."
        }
    }
}

// MARK: - 22. Syllable Bloom (Botanical Syllable Petal Assembler)

public struct SyllablePetal: Identifiable, Hashable, Codable, Sendable {
    public let id: Int
    public let text: String
    public var used: Bool = false

    public init(id: Int, text: String, used: Bool = false) {
        self.id = id
        self.text = text.uppercased()
        self.used = used
    }
}

public struct SyllableBloomState: Codable, LexiconChallengeReporting {
    public let stage: Int
    public var configuredDifficulty: LexiconDifficultyLevel? = nil
    public var configuredMaxStages: Int? = nil
    public let topicLabel: String
    public let targetWords: [String]
    public var petals: [SyllablePetal]
    public var draftPetalIDs: [Int] = []
    public var foundWords: Set<String> = []
    public var lastNotice: String?
    public var won: Bool = false

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel = .intermediate,
        topic: LexiconTopicPack = .all,
        seed: UInt64 = 7202,
        maxStages: Int = 10
    ) -> SyllableBloomState {
        let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: maxStages)
        let allPresets = CleanRoomLexicon.shared.content.syllablePresets
        let filtered = topic == .all ? allPresets : allPresets.filter { $0.topic.lowercased() == topic.rawValue.lowercased() }
        let fallback = LexiconSyllablePresetData(topic: "Nature", words: [
            LexiconSyllableWordData(word: "MAPLE", parts: ["MA", "PLE"]),
            LexiconSyllableWordData(word: "FOREST", parts: ["FOR", "EST"]),
            LexiconSyllableWordData(word: "MEADOW", parts: ["MEA", "DOW"]),
            LexiconSyllableWordData(word: "CANOPY", parts: ["CA", "NO", "PY"])
        ])
        let pool = filtered.isEmpty ? (allPresets.isEmpty ? [fallback] : allPresets) : filtered
        let safeStage = profile.stage
        let chosen = pool[(safeStage - 1) % pool.count]

        let baseWordCount = difficulty == .beginner ? 4 : (difficulty == .intermediate ? 5 : 6)
        let wordCount = min(chosen.words.count, baseWordCount + Int((profile.normalizedStageProgress * 2).rounded()))
        let activeEntries = chosen.words.prefix(wordCount).filter { $0.parts.count >= 2 }
        let selected = activeEntries.count >= 3 ? Array(activeEntries) : Array(chosen.words.prefix(wordCount))

        var rawParts: [String] = []
        for entry in selected { rawParts.append(contentsOf: entry.parts) }
        var rng = LexiconSeedRNG(seed: seed &+ UInt64(safeStage) &* 251 &+ UInt64(wordCount * 17))
        rng.shuffle(&rawParts)

        let petals = rawParts.enumerated().map { SyllablePetal(id: $0.offset, text: $0.element) }
        var state = SyllableBloomState(
            stage: safeStage,
            topicLabel: chosen.topic,
            targetWords: selected.map(\.word),
            petals: petals
        )
        state.configuredDifficulty = difficulty
        state.configuredMaxStages = profile.maxStages
        return state
    }

    public var draftWord: String {
        draftPetalIDs.compactMap { pid in petals.first(where: { $0.id == pid })?.text }.joined()
    }

    public mutating func togglePetal(id: Int) {
        guard !won, let p = petals.first(where: { $0.id == id }), !p.used else { return }
        if let idx = draftPetalIDs.firstIndex(of: id) {
            draftPetalIDs.remove(at: idx)
        } else if draftPetalIDs.count < 5 {
            draftPetalIDs.append(id)
        }
        lastNotice = nil
    }

    @discardableResult
    public mutating func undoPetal() -> Bool {
        guard !draftPetalIDs.isEmpty else { return false }
        draftPetalIDs.removeLast()
        return true
    }

    public mutating func clearDraft() {
        draftPetalIDs.removeAll()
        lastNotice = nil
    }

    public mutating func shuffleAvailablePetals() {
        let seed = UInt64(draftPetalIDs.count + foundWords.count * 31 + stage * 97 + 17)
        var rng = LexiconSeedRNG(seed: seed)
        rng.shuffle(&petals)
    }

    @discardableResult
    public mutating func submitDraft() -> String? {
        guard !won else { return nil }
        let assembled = draftWord
        guard !assembled.isEmpty else { return nil }
        if targetWords.contains(assembled) && !foundWords.contains(assembled) {
            foundWords.insert(assembled)
            let pickedSet = Set(draftPetalIDs)
            for i in 0..<petals.count where pickedSet.contains(petals[i].id) {
                petals[i].used = true
            }
            draftPetalIDs.removeAll()
            if foundWords.count == targetWords.count {
                won = true
                lastNotice = "Full Bloom! All \(targetWords.count) words assembled."
            } else {
                lastNotice = "Bloomed '\(assembled)'!"
            }
            return assembled
        }
        lastNotice = "'\(assembled)' isn't a remaining target bloom — tap petals or Clear to rearrange."
        return nil
    }
}

// MARK: - 23. Rhyme & Sound Twins (Phonetic Word-Family Pair Mosaic)

public struct SoundTwinTile: Identifiable, Hashable, Codable, Sendable {
    public let id: Int
    public let word: String
    public let groupID: Int
    public let familyTag: String
    public let symbol: String
    public var matched: Bool = false
}

public struct SoundTwinState: Codable, LexiconChallengeReporting {
    public let stage: Int
    public var configuredDifficulty: LexiconDifficultyLevel? = nil
    public var configuredMaxStages: Int? = nil
    public let topicLabel: String
    public var tiles: [SoundTwinTile]
    public let totalPairs: Int
    public var matchedPairs: Int = 0
    public var attempts: Int = 0
    public var lastNotice: String?
    public var won: Bool = false

    private static let symbols = ["★", "♦", "♣", "▲", "●", "■", "✦", "❖"]

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel = .intermediate,
        topic: LexiconTopicPack = .all,
        seed: UInt64 = 7303,
        maxStages: Int = 10
    ) -> SoundTwinState {
        let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: maxStages)
        let banks = CleanRoomLexicon.shared.content.rhymeBanksByTopic
        let resolvedTopic: LexiconTopicPack = {
            if topic != .all { return topic }
            let ordered: [LexiconTopicPack] = [.nature, .animals, .science, .history, .americana, .europe, .asiaPacific, .africa, .latinAmerica, .silkRoad]
            return ordered[abs(stage - 1) % ordered.count]
        }()
        let source = banks[resolvedTopic.rawValue]
            ?? banks[LexiconTopicPack.nature.rawValue]
            ?? [LexiconSoundTwinPairData(first: "STAR", second: "JAR", family: "-AR")]
        let basePairCount = difficulty == .beginner ? 4 : (difficulty == .intermediate ? 6 : 8)
        let pairCount = min(source.count, basePairCount + Int((profile.normalizedStageProgress * 2).rounded()))
        var list = source
        let safeStage = profile.stage
        var rng = LexiconSeedRNG(seed: seed &+ UInt64(safeStage) &* 313 &+ UInt64(pairCount * 23))
        rng.shuffle(&list)
        let chosenPairs = Array(list.prefix(pairCount))

        var rawTiles: [SoundTwinTile] = []
        var nextID = 0
        for (idx, pair) in chosenPairs.enumerated() {
            let sym = symbols[idx % symbols.count]
            rawTiles.append(SoundTwinTile(id: nextID, word: pair.first, groupID: idx, familyTag: pair.family, symbol: sym))
            nextID += 1
            rawTiles.append(SoundTwinTile(id: nextID, word: pair.second, groupID: idx, familyTag: pair.family, symbol: sym))
            nextID += 1
        }
        rng.shuffle(&rawTiles)
        var state = SoundTwinState(stage: safeStage, topicLabel: resolvedTopic.rawValue, tiles: rawTiles, totalPairs: chosenPairs.count)
        state.configuredDifficulty = difficulty
        state.configuredMaxStages = profile.maxStages
        return state
    }

    @discardableResult
    public mutating func pairTiles(firstID: Int, secondID: Int) -> Bool {
        guard !won, firstID != secondID,
              let i = tiles.firstIndex(where: { $0.id == firstID }),
              let j = tiles.firstIndex(where: { $0.id == secondID }),
              !tiles[i].matched, !tiles[j].matched else { return false }
        attempts += 1
        if tiles[i].groupID == tiles[j].groupID {
            tiles[i].matched = true
            tiles[j].matched = true
            matchedPairs += 1
            lastNotice = "Twin Rhyme! \(tiles[i].word) & \(tiles[j].word) (\(tiles[i].familyTag))"
            if matchedPairs >= totalPairs {
                won = true
                lastNotice = "All \(totalPairs) Sound Twins paired!"
            }
            return true
        }
        lastNotice = "\(tiles[i].word) and \(tiles[j].word) don't share the same ending sound."
        return false
    }
}

// MARK: - 24. Compass Word Trail (Spatial Direction + Letter-Gem Maze)

public struct CompassTrailState: Codable, LexiconChallengeReporting {
    public let stage: Int
    public var configuredDifficulty: LexiconDifficultyLevel? = nil
    public var configuredMaxStages: Int? = nil
    public let gridSize: Int
    public let topicLabel: String
    public let walls: Set<CellCoord>
    public let letterAt: [CellCoord: String]
    public let targetWords: [String]
    public var currentPos: CellCoord
    public var trail: [CellCoord]
    public var collectedCoords: [CellCoord] = []
    public var wordIndex: Int = 0
    public var letterIndex: Int = 0
    public var completedWords: [String] = []
    public var won: Bool = false
    public var lastNotice: String?

    private struct TrailSnapshot: Codable, Sendable {
        let pos: CellCoord
        let collectedCount: Int
        let wordIndex: Int
        let letterIndex: Int
        let completedCount: Int
    }
    private var undoStack: [TrailSnapshot] = []

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel = .intermediate,
        topic: LexiconTopicPack = .all,
        seed: UInt64 = 7404,
        maxStages: Int = 10
    ) -> CompassTrailState {
        let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: maxStages)
        let safeStage = profile.stage
        let n = difficulty == .beginner ? 4 : (difficulty == .intermediate ? 5 : 6)
        let baseWordGoalCount = difficulty == .beginner ? 2 : (difficulty == .intermediate ? 2 : 3)
        let wordGoalCount = baseWordGoalCount + Int((profile.normalizedStageProgress * 1).rounded())
        let maxWordLen = difficulty == .beginner ? 4 : (difficulty == .intermediate ? 5 : 5)

        var rng = LexiconSeedRNG(seed: seed &+ UInt64(safeStage) &* 419 &+ UInt64(n * 29))
        var candidates = CleanRoomLexicon.shared.clues(for: topic).map(\.answer)
            .filter { $0.count >= 3 && $0.count <= maxWordLen }
        if candidates.count < wordGoalCount {
            candidates += CleanRoomLexicon.shared.entries.map(\.answer).filter { $0.count >= 3 && $0.count <= maxWordLen }
        }
        candidates = Array(Set(candidates)).sorted()
        rng.shuffle(&candidates)

        var picked: [String] = []
        var totalLetters = 0
        let budget = max(6, (n * n) - (n == 4 ? 3 : 6))
        for w in candidates {
            if picked.count < wordGoalCount && (totalLetters + w.count) <= budget {
                picked.append(w)
                totalLetters += w.count
            }
        }
        if picked.isEmpty { picked = ["STAR", "OAK"] }

        var snakePath: [CellCoord] = []
        if safeStage % 2 == 1 {
            for r in 0..<n {
                if r % 2 == 0 {
                    for c in 0..<n { snakePath.append(CellCoord(r, c)) }
                } else {
                    for c in stride(from: n - 1, through: 0, by: -1) { snakePath.append(CellCoord(r, c)) }
                }
            }
        } else {
            for c in 0..<n {
                if c % 2 == 0 {
                    for r in 0..<n { snakePath.append(CellCoord(r, c)) }
                } else {
                    for r in stride(from: n - 1, through: 0, by: -1) { snakePath.append(CellCoord(r, c)) }
                }
            }
        }
        let flattened = picked.joined().map(String.init)
        var letters: [CellCoord: String] = [:]
        var pathCursor = 1
        for ch in flattened where pathCursor < snakePath.count {
            letters[snakePath[pathCursor]] = ch
            pathCursor += 1
        }
        var wallSet: Set<CellCoord> = []
        for idx in (pathCursor + 1)..<snakePath.count where rng.nextInt(upperBound: 100) < 42 {
            wallSet.insert(snakePath[idx])
        }

        let start = snakePath[0]
        var state = CompassTrailState(
            stage: safeStage,
            gridSize: n,
            topicLabel: topic.rawValue,
            walls: wallSet,
            letterAt: letters,
            targetWords: picked,
            currentPos: start,
            trail: [start]
        )
        state.configuredDifficulty = difficulty
        state.configuredMaxStages = profile.maxStages
        return state
    }

    public var currentTargetWord: String? {
        guard wordIndex < targetWords.count else { return nil }
        return targetWords[wordIndex]
    }

    public var nextExpectedLetter: String? {
        guard let w = currentTargetWord else { return nil }
        let chars = Array(w)
        guard letterIndex < chars.count else { return nil }
        return String(chars[letterIndex])
    }

    @discardableResult
    public mutating func step(dr: Int, dc: Int) -> Bool {
        guard !won else { return false }
        let nr = currentPos.r + dr
        let nc = currentPos.c + dc
        let next = CellCoord(nr, nc)
        guard nr >= 0, nr < gridSize, nc >= 0, nc < gridSize else {
            lastNotice = "Edge of the map — steer another compass direction."
            return false
        }
        guard !walls.contains(next) else {
            lastNotice = "Stone boulder blocks that tile — steer around it!"
            return false
        }

        undoStack.append(TrailSnapshot(
            pos: currentPos,
            collectedCount: collectedCoords.count,
            wordIndex: wordIndex,
            letterIndex: letterIndex,
            completedCount: completedWords.count
        ))

        currentPos = next
        trail.append(next)

        if let expected = nextExpectedLetter,
           let tileChar = letterAt[next],
           tileChar == expected,
           !collectedCoords.contains(next) {
            collectedCoords.append(next)
            letterIndex += 1
            if let curWord = currentTargetWord, letterIndex >= curWord.count {
                completedWords.append(curWord)
                wordIndex += 1
                letterIndex = 0
                if wordIndex >= targetWords.count {
                    won = true
                    lastNotice = "Expedition Complete! All trail words collected."
                } else {
                    lastNotice = "Completed '\(curWord)'! Next word: \(targetWords[wordIndex])"
                }
            } else {
                lastNotice = "Collected '\(tileChar)'!"
            }
        } else {
            lastNotice = nil
        }
        return true
    }

    @discardableResult
    public mutating func stepToNeighbor(_ coord: CellCoord) -> Bool {
        let dr = coord.r - currentPos.r
        let dc = coord.c - currentPos.c
        guard abs(dr) + abs(dc) == 1 else { return false }
        return step(dr: dr, dc: dc)
    }

    @discardableResult
    public mutating func undo() -> Bool {
        guard !won, let snap = undoStack.popLast(), trail.count > 1 else { return false }
        currentPos = snap.pos
        trail.removeLast()
        while collectedCoords.count > snap.collectedCount { collectedCoords.removeLast() }
        wordIndex = snap.wordIndex
        letterIndex = snap.letterIndex
        while completedWords.count > snap.completedCount { completedWords.removeLast() }
        lastNotice = "Stepped back 1 tile."
        return true
    }
}

// MARK: - 25. Picture Clue Rebus (Visual Compound & Pictograph Riddles)

public struct PictureRebusItem: Identifiable, Hashable, Codable, Sendable {
    public let id: Int
    public let leftEmoji: String
    public let leftLabel: String
    public let rightEmoji: String
    public let rightLabel: String
    public let answer: String
    public let category: String
    public let riddleHint: String
    public var solved: Bool = false
}

public struct PictureRebusState: Codable, LexiconChallengeReporting {
    public let stage: Int
    public var configuredDifficulty: LexiconDifficultyLevel? = nil
    public var configuredMaxStages: Int? = nil
    public let topicLabel: String
    public var items: [PictureRebusItem]
    public var currentIndex: Int = 0
    public var letterPool: [String] = []
    public var pickedPoolIndices: [Int] = []
    public var lastNotice: String?
    public var won: Bool = false

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel = .intermediate,
        topic: LexiconTopicPack = .all,
        seed: UInt64 = 7505,
        maxStages: Int = 10
    ) -> PictureRebusState {
        let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: maxStages)
        let safeStage = profile.stage
        let fallback = LexiconRebusData(leftEmoji: "☀️", leftLabel: "SUN", rightEmoji: "🌸", rightLabel: "FLOWER", answer: "SUNFLOWER", category: "Nature", riddleHint: "Golden bloom")
        let allRiddles = CleanRoomLexicon.shared.content.rebusRiddles.isEmpty ? [fallback] : CleanRoomLexicon.shared.content.rebusRiddles
        let scoped = topic == .all ? allRiddles : allRiddles.filter { $0.category.lowercased() == topic.rawValue.lowercased() }
        var pool = scoped.count >= 2 ? scoped : allRiddles
        let baseCount = difficulty == .beginner ? 3 : (difficulty == .intermediate ? 4 : 5)
        let count = min(allRiddles.count, baseCount + Int((profile.normalizedStageProgress * 2).rounded()))
        var rng = LexiconSeedRNG(seed: seed &+ UInt64(safeStage) &* 521 &+ UInt64(count * 31))
        rng.shuffle(&pool)

        var chosen = Array(pool.prefix(count))
        if chosen.count < count {
            let existing = Set(chosen.map(\.answer))
            var extras = allRiddles.filter { !existing.contains($0.answer) }
            rng.shuffle(&extras)
            chosen.append(contentsOf: extras.prefix(count - chosen.count))
        }

        let items = chosen.enumerated().map { idx, row in
            PictureRebusItem(
                id: idx,
                leftEmoji: row.leftEmoji,
                leftLabel: row.leftLabel,
                rightEmoji: row.rightEmoji,
                rightLabel: row.rightLabel,
                answer: row.answer,
                category: row.category,
                riddleHint: row.riddleHint
            )
        }
        var state = PictureRebusState(stage: safeStage, topicLabel: topic.rawValue, items: items)
        let baseDecoyCount = difficulty == .expert ? 2 : 0
        let decoyCount = min(5, baseDecoyCount + Int((profile.normalizedStageProgress * 2).rounded()))
        state.rebuildLetterPool(seed: seed &+ UInt64(safeStage) &* 97, decoyCount: decoyCount)
        state.configuredDifficulty = difficulty
        state.configuredMaxStages = profile.maxStages
        return state
    }

    public var currentItem: PictureRebusItem? {
        guard currentIndex >= 0, currentIndex < items.count else { return nil }
        return items[currentIndex]
    }

    public var draftWord: String {
        pickedPoolIndices.compactMap { idx in (idx >= 0 && idx < letterPool.count) ? letterPool[idx] : nil }.joined()
    }

    private mutating func rebuildLetterPool(seed: UInt64, decoyCount: Int) {
        pickedPoolIndices.removeAll()
        guard let item = currentItem else { letterPool = []; return }
        var chars = Array(item.answer).map(String.init)
        let decoys = ["X", "Q", "Z", "J", "M"]
        for i in 0..<decoyCount where i < decoys.count {
            chars.append(decoys[i])
        }
        var rng = LexiconSeedRNG(seed: seed &+ UInt64(currentIndex * 73 + 11))
        rng.shuffle(&chars)
        letterPool = chars
    }

    public mutating func selectItem(at index: Int) {
        guard !won, items.indices.contains(index), !items[index].solved, index != currentIndex else { return }
        let prevTargetCount = currentItem?.answer.count ?? 0
        let decoys = letterPool.count > prevTargetCount ? (letterPool.count - prevTargetCount) : 0
        currentIndex = index
        rebuildLetterPool(seed: UInt64(max(1, stage) * 991 + index * 43), decoyCount: decoys)
        lastNotice = nil
    }

    public mutating func togglePoolLetter(at index: Int) {
        guard !won, index >= 0, index < letterPool.count else { return }
        if let existing = pickedPoolIndices.firstIndex(of: index) {
            pickedPoolIndices.remove(at: existing)
        } else if let ansLen = currentItem?.answer.count, pickedPoolIndices.count < ansLen {
            pickedPoolIndices.append(index)
        }
        lastNotice = nil
    }

    @discardableResult
    public mutating func undoLetter() -> Bool {
        guard !pickedPoolIndices.isEmpty else { return false }
        pickedPoolIndices.removeLast()
        return true
    }

    public mutating func clearDraft() {
        pickedPoolIndices.removeAll()
        lastNotice = nil
    }

    @discardableResult
    public mutating func submitCurrent() -> Bool {
        guard !won, currentIndex >= 0, currentIndex < items.count else { return false }
        let target = items[currentIndex].answer
        if draftWord == target {
            items[currentIndex].solved = true
            let nextUnsolved = items.indices.first(where: { !items[$0].solved })
            if let nextIdx = nextUnsolved {
                currentIndex = nextIdx
                let decoys = letterPool.count > target.count ? (letterPool.count - target.count) : 0
                rebuildLetterPool(seed: UInt64(max(1, stage) * 991 + nextIdx * 43), decoyCount: decoys)
                lastNotice = "Cracked '\(target)'! Next picture clue awaits."
            } else {
                won = true
                pickedPoolIndices.removeAll()
                lastNotice = "All \(items.count) Picture Clues solved!"
            }
            return true
        }
        lastNotice = "'\(draftWord)' isn't quite right — check the two picture halves!"
        return false
    }
}
