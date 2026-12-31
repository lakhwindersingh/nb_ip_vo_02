import Foundation

public struct CellCoord: Hashable, Codable, Sendable {
    public var r: Int
    public var c: Int

    public init(_ r: Int, _ c: Int) {
        self.r = r
        self.c = c
    }
}

public enum CrosswordVariant: String, Codable, Sendable {
    case american_crossword
    case cryptic_crossword
    case lattice_crossword
    case acrostic_quote
    case arrowword_scandi
    case criss_cross_fill_in
    case cipher_codeword
    case diagramless_grid
    case skeleton_crossword
    case spiral_crossword
}

public struct CrosswordClue: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let number: Int
    public let isAcross: Bool
    public let coords: [CellCoord]
    public let answer: String
    public let prompt: String
    public let crypticBreakdown: String
    public let arrowSource: CellCoord?

    public init(
        id: String,
        number: Int,
        isAcross: Bool,
        coords: [CellCoord],
        answer: String,
        prompt: String,
        crypticBreakdown: String = "",
        arrowSource: CellCoord? = nil
    ) {
        self.id = id
        self.number = number
        self.isAcross = isAcross
        self.coords = coords
        self.answer = answer.uppercased()
        self.prompt = prompt
        self.crypticBreakdown = crypticBreakdown
        self.arrowSource = arrowSource
    }
}

/// Unified, clean-room Crossword engine serving all 10 grid puzzle variants with strict boundary invariants.
public struct CrosswordPuzzleState: Codable, Sendable {
    public let variant: CrosswordVariant
    public let difficulty: LexiconDifficultyLevel
    public let topic: LexiconTopicPack
    public let stage: Int
    public var challengeProfile: LexiconChallengeProfile {
        .make(stage: stage, difficulty: difficulty, maxStages: 10)
    }
    public var realizedChallengeSignature: LexiconChallengeSignature {
        challengeProfile.targetSignature
    }
    public let rows: Int
    public let cols: Int
    public var solution: [[String]]      // "#" = black block, else uppercase single letter
    public var userEntries: [[String]]   // "" = blank, "#" = block (for diagramless)
    public var userBlocks: [[Bool]]      // Used in diagramless mode
    public var clues: [CrosswordClue]
    public var checkedCells: Set<CellCoord>
    public var cellNumbers: [CellCoord: Int]

    // Cipher Codeword (1...26 bijection)
    public var cipherNumbers: [[Int]]
    public var cipherAssignments: [Int: String] // cipherNum -> letter (A-Z), bijective

    // Quote Acrostic mapping
    public var acrosticQuote: String
    public var quoteRevealMask: [Bool]

    // Diagramless & Undo support
    public var history: [[[String]]] = []
    public var moves: Int = 0
    public var won: Bool = false
    public var lastNotice: String?

    public static func make(
        variant: CrosswordVariant,
        stage: Int,
        difficulty: LexiconDifficultyLevel = .beginner,
        topic: LexiconTopicPack = .all,
        seed: UInt64 = UInt64.random(in: 0...UInt64.max),
        maxStages: Int = 10
    ) -> CrosswordPuzzleState {
        let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: maxStages)
        let bank = puzzleTemplates(for: difficulty, topic: topic)
        let safeStage = profile.stage
        var selectionRNG = LexiconSeedRNG(seed: generationSeed(seed: seed, stage: 0, difficulty: difficulty, topic: topic))
        let stageOffset = (safeStage - 1) % bank.count
        let templateIndex = (selectionRNG.nextInt(upperBound: bank.count) + stageOffset) % bank.count
        let template = bank[templateIndex]
        let puzzleSeed = generationSeed(seed: seed, stage: safeStage, difficulty: difficulty, topic: topic)
        let generatedGrid = topic == .all
            ? template.grid
            : (themedGrid(topic: topic, difficulty: difficulty, seed: puzzleSeed)
                ?? filledGrid(from: template.grid, topic: topic, seed: puzzleSeed)
                ?? template.grid)
        let rows = generatedGrid.count
        let cols = generatedGrid.first?.count ?? 0

        var sol: [[String]] = []
        var entries: [[String]] = []
        var blocks: [[Bool]] = []
        let expectedBlockCount = generatedGrid.joined().filter { $0 == "#" }.count
        let diagramlessBlockHintLimit = variant == .diagramless_grid
            ? Int((Double(expectedBlockCount) * profile.targetSignature.scaffolding * 0.18).rounded(.down))
            : 0
        var diagramlessHintsAdded = 0
        for r in 0..<rows {
            var sRow: [String] = []
            var eRow: [String] = []
            var bRow: [Bool] = []
            let rowChars = Array(generatedGrid[r])
            for c in 0..<cols {
                let ch = String(rowChars[c])
                sRow.append(ch)
                if variant == .diagramless_grid {
                    let isHintedBlock = ch == "#" && diagramlessHintsAdded < diagramlessBlockHintLimit
                    eRow.append(isHintedBlock ? "#" : "")
                    bRow.append(isHintedBlock)
                    if isHintedBlock { diagramlessHintsAdded += 1 }
                } else {
                    eRow.append(ch == "#" ? "#" : "")
                    bRow.append(ch == "#")
                }
            }
            sol.append(sRow)
            entries.append(eRow)
            blocks.append(bRow)
        }

        // Compute standard crossword numbering + checked-cell set
        var numMap: [CellCoord: Int] = [:]
        var nextNum = 1
        var acrossCounts = Array(repeating: Array(repeating: 0, count: cols), count: rows)
        var downCounts = Array(repeating: Array(repeating: 0, count: cols), count: rows)

        var builtClues: [CrosswordClue] = []
        let clueLookup = Dictionary(uniqueKeysWithValues: CleanRoomLexicon.shared.entries.map { ($0.answer, $0) })

        for r in 0..<rows {
            for c in 0..<cols where sol[r][c] != "#" {
                let startsAcross = (c == 0 || sol[r][c - 1] == "#") && (c + 1 < cols && sol[r][c + 1] != "#")
                let startsDown = (r == 0 || sol[r - 1][c] == "#") && (r + 1 < rows && sol[r + 1][c] != "#")
                if startsAcross || startsDown {
                    let curNum = nextNum
                    nextNum += 1
                    if variant != .skeleton_crossword {
                        numMap[CellCoord(r, c)] = curNum
                    }
                    if startsAcross {
                        var coords: [CellCoord] = []
                        var ans = ""
                        var cc = c
                        while cc < cols && sol[r][cc] != "#" {
                            coords.append(CellCoord(r, cc))
                            ans.append(sol[r][cc])
                            acrossCounts[r][cc] += 1
                            cc += 1
                        }
                        let meta = clueLookup[ans]
                        let promptText = variant == .cryptic_crossword
                            ? (meta?.crypticClue ?? "Scrambled or plain form (\(ans.count))")
                            : (meta?.straightClue ?? "Classic \(ans.count)-letter entry")
                        let arrow = (variant == .arrowword_scandi && c > 0 && sol[r][c - 1] == "#") ? CellCoord(r, c - 1) : nil
                        builtClues.append(CrosswordClue(
                            id: "A\(curNum)",
                            number: curNum,
                            isAcross: true,
                            coords: coords,
                            answer: ans,
                            prompt: skeletonPrompt(variant: variant, profile: profile, answerLength: ans.count, clue: meta?.straightClue ?? promptText),
                            crypticBreakdown: crypticSupport(variant: variant, profile: profile, category: meta?.category ?? "General", answerLength: ans.count),
                            arrowSource: arrow
                        ))
                    }
                    if startsDown {
                        var coords: [CellCoord] = []
                        var ans = ""
                        var rr = r
                        while rr < rows && sol[rr][c] != "#" {
                            coords.append(CellCoord(rr, c))
                            ans.append(sol[rr][c])
                            downCounts[rr][c] += 1
                            rr += 1
                        }
                        let meta = clueLookup[ans]
                        let promptText = variant == .cryptic_crossword
                            ? (meta?.crypticClue ?? "Wordplay entry (\(ans.count))")
                            : (meta?.straightClue ?? "Classic \(ans.count)-letter entry")
                        let arrow = (variant == .arrowword_scandi && r > 0 && sol[r - 1][c] == "#") ? CellCoord(r - 1, c) : nil
                        builtClues.append(CrosswordClue(
                            id: "D\(curNum)",
                            number: curNum,
                            isAcross: false,
                            coords: coords,
                            answer: ans,
                            prompt: skeletonPrompt(variant: variant, profile: profile, answerLength: ans.count, clue: meta?.straightClue ?? promptText),
                            crypticBreakdown: crypticSupport(variant: variant, profile: profile, category: meta?.category ?? "General", answerLength: ans.count),
                            arrowSource: arrow
                        ))
                    }
                }
            }
        }

        // Cipher numbering bijection (1...26)
        var letterToCode: [String: Int] = [:]
        var nextCode = 1
        var cipherGrid = Array(repeating: Array(repeating: 0, count: cols), count: rows)
        for r in 0..<rows {
            for c in 0..<cols where sol[r][c] != "#" {
                let ch = sol[r][c]
                if let existing = letterToCode[ch] {
                    cipherGrid[r][c] = existing
                } else {
                    letterToCode[ch] = nextCode
                    cipherGrid[r][c] = nextCode
                    nextCode += 1
                }
            }
        }
        var starterAssignments: [Int: String] = [:]
        if variant == .cipher_codeword {
            let baseStarterLimit = difficulty == .beginner ? 3 : (difficulty == .intermediate ? 2 : 1)
            let stageReduction = Int((profile.normalizedStageProgress * Double(baseStarterLimit)).rounded())
            let starterLimit = max(0, baseStarterLimit - stageReduction)
            for (ch, code) in letterToCode where code <= starterLimit {
                starterAssignments[code] = ch
            }
            for r in 0..<rows {
                for c in 0..<cols {
                    let code = cipherGrid[r][c]
                    if let ch = starterAssignments[code] {
                        entries[r][c] = ch
                    }
                }
            }
        }

        // Checked cell set (in Lattice variant, mark partially unchecked boundary cells)
        var checked = Set<CellCoord>()
        for r in 0..<rows {
            for c in 0..<cols where sol[r][c] != "#" {
                if variant == .lattice_crossword {
                    if acrossCounts[r][c] > 0 && downCounts[r][c] > 0 {
                        checked.insert(CellCoord(r, c))
                    }
                } else {
                    checked.insert(CellCoord(r, c))
                }
            }
        }

        let quotes = CleanRoomLexicon.shared.content.quotesByTopic
        let quote = quotes[topic.rawValue] ?? quotes[LexiconTopicPack.all.rawValue] ?? "CURIOUS MINDS EXPLORE NATURE AND STARS"
        var quoteRevealMask = Array(repeating: false, count: quote.count)
        let quoteLetterIndices = quote.indices.filter { quote[$0].isLetter }
        let initiallyRevealedLetters = Int((Double(quoteLetterIndices.count) * profile.targetSignature.scaffolding * 0.12).rounded(.down))
        for index in quoteLetterIndices.prefix(initiallyRevealedLetters) {
            quoteRevealMask[quote.distance(from: quote.startIndex, to: index)] = true
        }
        return CrosswordPuzzleState(
            variant: variant,
            difficulty: difficulty,
            topic: topic,
            stage: stage,
            rows: rows,
            cols: cols,
            solution: sol,
            userEntries: entries,
            userBlocks: blocks,
            clues: variant == .skeleton_crossword ? builtClues.sorted { $0.answer.count > $1.answer.count } : builtClues,
            checkedCells: checked,
            cellNumbers: numMap,
            cipherNumbers: cipherGrid,
            cipherAssignments: starterAssignments,
            acrosticQuote: quote,
            quoteRevealMask: quoteRevealMask
        )
    }

    private static func skeletonPrompt(
        variant: CrosswordVariant,
        profile: LexiconChallengeProfile,
        answerLength: Int,
        clue: String
    ) -> String {
        guard variant == .skeleton_crossword else { return clue }
        return profile.normalizedStageProgress < 0.5 ? "\(answerLength) letters — \(clue)" : clue
    }

    private static func crypticSupport(
        variant: CrosswordVariant,
        profile: LexiconChallengeProfile,
        category: String,
        answerLength: Int
    ) -> String {
        guard variant == .cryptic_crossword else { return "" }
        if profile.normalizedStageProgress < 0.35 {
            return "Category: \(category) • Length: \(answerLength)"
        }
        if profile.normalizedStageProgress < 0.70 {
            return "Length: \(answerLength)"
        }
        return ""
    }

    public func isValidCoord(_ r: Int, _ c: Int) -> Bool {
        r >= 0 && r < rows && c >= 0 && c < cols
    }

    private mutating func pushHistory() {
        history.append(userEntries)
        if history.count > 30 { history.removeFirst() }
    }

    private mutating func rebuildCipherAssignments() {
        guard variant == .cipher_codeword else { return }
        var rebuilt: [Int: String] = [:]
        for r in 0..<rows {
            for c in 0..<cols {
                let code = cipherNumbers[r][c]
                let letter = userEntries[r][c]
                if code > 0 && !letter.isEmpty && letter != "#" {
                    rebuilt[code] = letter
                }
            }
        }
        cipherAssignments = rebuilt
    }

    /// Sets a letter safely while guarding ragged coordinates and enforcing 1–26 cipher bijection.
    @discardableResult
    public mutating func setLetter(_ raw: String, at r: Int, _ c: Int) -> Bool {
        guard !won, isValidCoord(r, c) else { return false }
        let letter = raw.uppercased()
        guard letter.count == 1, letter >= "A", letter <= "Z" else { return false }
        if variant != .diagramless_grid && solution[r][c] == "#" { return false }
        if variant == .diagramless_grid && userBlocks[r][c] { return false }

        if variant == .cipher_codeword {
            let code = cipherNumbers[r][c]
            guard code > 0 else { return false }
            // Boundary invariant: reject duplicate letter mapped to a different cipher code!
            if let existingCode = cipherAssignments.first(where: { $0.value == letter && $0.key != code })?.key {
                lastNotice = "Letter \(letter) is already assigned to Cipher #\(existingCode)."
                return false
            }
            pushHistory()
            cipherAssignments[code] = letter
            for rr in 0..<rows {
                for cc in 0..<cols where cipherNumbers[rr][cc] == code {
                    userEntries[rr][cc] = letter
                }
            }
        } else {
            pushHistory()
            userEntries[r][c] = letter
        }
        lastNotice = nil
        moves += 1
        evaluateVictory()
        return true
    }

    public mutating func clearCell(at r: Int, _ c: Int) {
        guard !won, isValidCoord(r, c) else { return }
        if variant != .diagramless_grid && solution[r][c] == "#" { return }
        if variant == .diagramless_grid && userBlocks[r][c] { return }
        pushHistory()
        if variant == .cipher_codeword {
            let code = cipherNumbers[r][c]
            cipherAssignments.removeValue(forKey: code)
            for rr in 0..<rows {
                for cc in 0..<cols where cipherNumbers[rr][cc] == code {
                    userEntries[rr][cc] = ""
                }
            }
        } else {
            userEntries[r][c] = ""
        }
        lastNotice = nil
    }

    /// Toggles black barrier cell in Diagramless mode and checks 1-cell orphan warning.
    @discardableResult
    public mutating func toggleDiagramlessBlock(at r: Int, _ c: Int) -> Bool {
        guard variant == .diagramless_grid, !won, isValidCoord(r, c) else { return false }
        pushHistory()
        userBlocks[r][c].toggle()
        userEntries[r][c] = userBlocks[r][c] ? "#" : ""
        // Boundary check: warn if an adjacent open white cell has zero open neighbors (orphan 1-letter pocket)
        var orphanFound = false
        for dr in -1...1 {
            for dc in -1...1 where abs(dr) + abs(dc) == 1 {
                let nr = r + dr, nc = c + dc
                if isValidCoord(nr, nc) && !userBlocks[nr][nc] {
                    let adjOpen = [(-1, 0), (1, 0), (0, -1), (0, 1)].filter {
                        isValidCoord(nr + $0.0, nc + $0.1) && !userBlocks[nr + $0.0][nc + $0.1]
                    }.count
                    if adjOpen == 0 { orphanFound = true }
                }
            }
        }
        lastNotice = orphanFound ? "Heads up: that block isolates a single-letter pocket." : nil
        moves += 1
        evaluateVictory()
        return true
    }

    /// Slots a chosen word from Fill-In Criss-Cross into the target clue run, rejecting incompatible crossings.
    @discardableResult
    public mutating func fillWord(_ word: String, into clue: CrosswordClue) -> Bool {
        let up = word.uppercased()
        guard up.count == clue.coords.count else {
            lastNotice = "Length mismatch: slot needs \(clue.coords.count) letters."
            return false
        }
        let chars = Array(up)
        for (idx, coord) in clue.coords.enumerated() {
            let existing = userEntries[coord.r][coord.c]
            if !existing.isEmpty && existing != "#" && existing != String(chars[idx]) {
                lastNotice = "Crossing conflict at letter \(idx + 1) ('\(existing)' vs '\(chars[idx])')."
                return false
            }
        }
        pushHistory()
        for (idx, coord) in clue.coords.enumerated() {
            userEntries[coord.r][coord.c] = String(chars[idx])
        }
        lastNotice = nil
        moves += 1
        evaluateVictory()
        return true
    }

    @discardableResult
    public mutating func undo() -> Bool {
        guard let prev = history.popLast() else { return false }
        userEntries = prev
        if variant == .diagramless_grid {
            for r in 0..<rows {
                for c in 0..<cols { userBlocks[r][c] = (userEntries[r][c] == "#") }
            }
        }
        rebuildCipherAssignments()
        won = false
        lastNotice = nil
        return true
    }

    /// Reveals one unsolved letter cleanly.
    @discardableResult
    public mutating func revealOneLetter(near preferred: CellCoord? = nil) -> Bool {
        if let p = preferred, isValidCoord(p.r, p.c), solution[p.r][p.c] != "#", userEntries[p.r][p.c] != solution[p.r][p.c] {
            return setLetter(solution[p.r][p.c], at: p.r, p.c)
        }
        for r in 0..<rows {
            for c in 0..<cols where solution[r][c] != "#" && userEntries[r][c] != solution[r][c] {
                return setLetter(solution[r][c], at: r, c)
            }
        }
        return false
    }

    /// Checks wrong letters in active clue (or full board) and clears mismatches for comfortable retry.
    public mutating func checkIncorrectEntries() -> Int {
        var wrong = 0
        for r in 0..<rows {
            for c in 0..<cols {
                let expected = solution[r][c]
                let cur = userEntries[r][c]
                if variant == .diagramless_grid && cur == "#" && expected != "#" {
                    userEntries[r][c] = ""
                    userBlocks[r][c] = false
                    wrong += 1
                } else if expected != "#" && !cur.isEmpty && cur != expected {
                    userEntries[r][c] = ""
                    wrong += 1
                }
            }
        }
        rebuildCipherAssignments()
        lastNotice = wrong == 0 ? "All filled letters look accurate!" : "Cleared \(wrong) mismatched letter(s)."
        return wrong
    }

    public var spiralOrderCoords: [CellCoord] {
        var result: [CellCoord] = []
        var top = 0, bottom = rows - 1, left = 0, right = cols - 1
        while top <= bottom && left <= right {
            for c in left...right { result.append(CellCoord(top, c)) }
            top += 1
            if top > bottom { break }
            for r in top...bottom { result.append(CellCoord(r, right)) }
            right -= 1
            if left > right { break }
            for c in stride(from: right, through: left, by: -1) { result.append(CellCoord(bottom, c)) }
            bottom -= 1
            if top > bottom { break }
            for r in stride(from: bottom, through: top, by: -1) { result.append(CellCoord(r, left)) }
            left += 1
        }
        return result
    }

    public func isClueSolved(_ clue: CrosswordClue) -> Bool {
        let chars = Array(clue.answer)
        guard chars.count == clue.coords.count else { return false }
        for (idx, coord) in clue.coords.enumerated() where isValidCoord(coord.r, coord.c) {
            if userEntries[coord.r][coord.c] != String(chars[idx]) { return false }
        }
        return true
    }

    public var solvedLetterCount: Int {
        var count = 0
        for r in 0..<rows {
            for c in 0..<cols where solution[r][c] != "#" && userEntries[r][c] == solution[r][c] {
                count += 1
            }
        }
        return count
    }

    private mutating func evaluateVictory() {
        for r in 0..<rows {
            for c in 0..<cols {
                let target = solution[r][c]
                if variant == .diagramless_grid && userBlocks[r][c] != (target == "#") {
                    won = false
                    return
                }
                if target != "#" && userEntries[r][c] != target {
                    won = false
                    return
                }
            }
        }
        won = true
    }

    private struct Template {
        let grid: [String]
    }

    private struct Slot {
        let coords: [CellCoord]
    }

    private static func generationSeed(
        seed: UInt64,
        stage: Int,
        difficulty: LexiconDifficultyLevel,
        topic: LexiconTopicPack
    ) -> UInt64 {
        let stageSeed = UInt64(stage) &* 0x9E37_79B9_7F4A_7C15
        let topicSeed = topic.rawValue.utf8.reduce(UInt64(0xCBF2_9CE4_8422_2325)) {
            ($0 ^ UInt64($1)) &* 0x100_0000_01B3
        }
        let difficultySeed = difficulty.rawValue.utf8.reduce(UInt64(0x8422_2325_CBF2_9CE4)) {
            ($0 ^ UInt64($1)) &* 0x100_0000_01B3
        }
        return seed ^ stageSeed ^ topicSeed ^ difficultySeed
    }

    private static func themedGrid(topic: LexiconTopicPack, difficulty: LexiconDifficultyLevel, seed: UInt64) -> [String]? {
        let lexicon = CleanRoomLexicon.shared
        let themedEntries = lexicon.clues(for: topic)
        let targetLength: Int = switch difficulty {
        case .beginner: 5
        case .intermediate: 7
        case .expert: 9
        }
        let themedAnswers = Set(themedEntries.map { $0.answer.uppercased() }.filter {
            [5, 7, 9].contains($0.count) && $0.allSatisfy({ $0 >= "A" && $0 <= "Z" })
        })
        guard !themedAnswers.isEmpty else { return nil }
        let exactLengthAnswers = themedAnswers.filter { $0.count == targetLength }
        let nearestDistance = themedAnswers.map { abs($0.count - targetLength) }.min() ?? 0
        var anchors = Array(exactLengthAnswers.isEmpty
            ? themedAnswers.filter { abs($0.count - targetLength) == nearestDistance }
            : exactLengthAnswers).sorted()

        var rng = LexiconSeedRNG(seed: seed)
        rng.shuffle(&anchors)

        let topicSupportWords = Set(themedEntries.map { $0.answer.uppercased() })
        var supportingByCenter: [Character: [String]] = [:]
        for entry in lexicon.entries {
            let word = entry.answer.uppercased()
            let letters = Array(word)
            guard letters.count == 5, letters.allSatisfy({ $0 >= "A" && $0 <= "Z" }) else { continue }
            supportingByCenter[letters[2], default: []].append(word)
        }
        for letter in supportingByCenter.keys.sorted() {
            guard let words = supportingByCenter[letter] else { continue }
            let topical = words.filter { topicSupportWords.contains($0) }
            let general = words.filter { !topicSupportWords.contains($0) }
            var shuffledTopical = topical
            var shuffledGeneral = general
            rng.shuffle(&shuffledTopical)
            rng.shuffle(&shuffledGeneral)
            supportingByCenter[letter] = shuffledTopical + shuffledGeneral
        }

        func columnSets(size: Int, count: Int) -> [[Int]] {
            func build(from nextColumn: Int, selected: [Int]) -> [[Int]] {
                if selected.count == count { return [selected] }
                guard nextColumn < size - 1 else { return [] }
                var result: [[Int]] = []
                for column in nextColumn..<(size - 1) {
                    result.append(contentsOf: build(from: column + 2, selected: selected + [column]))
                }
                return result
            }
            return build(from: 1, selected: [])
        }

        for anchor in anchors {
            let letters = Array(anchor)
            let size = letters.count
            let requestedSupports = switch difficulty {
            case .beginner: 2
            case .intermediate: 3
            case .expert: 4
            }
            let supportCount = min(requestedSupports, (size - 1) / 2)
            guard supportCount > 0 else { continue }
            var possibilities = columnSets(size: size, count: supportCount)
            rng.shuffle(&possibilities)

            for columns in possibilities {
                var selectedWords: [String] = []
                var usedWords: Set<String> = [anchor]
                func chooseSupport(at index: Int) -> Bool {
                    guard index < columns.count else { return true }
                    let letter = letters[columns[index]]
                    for word in supportingByCenter[letter] ?? [] where usedWords.insert(word).inserted {
                        selectedWords.append(word)
                        if chooseSupport(at: index + 1) { return true }
                        selectedWords.removeLast()
                        usedWords.remove(word)
                    }
                    return false
                }
                guard chooseSupport(at: 0) else { continue }

                var grid = Array(repeating: Array(repeating: Character("#"), count: size), count: size)
                let centerRow = size / 2
                grid[centerRow] = letters
                for (column, word) in zip(columns, selectedWords) {
                    for (offset, letter) in word.enumerated() {
                        grid[centerRow - 2 + offset][column] = letter
                    }
                }
                return grid.map { String($0) }
            }
        }
        return nil
    }

    private static func filledGrid(from template: [String], topic: LexiconTopicPack, seed: UInt64) -> [String]? {
        let pattern = template.map(Array.init)
        guard let cols = pattern.first?.count, cols > 0,
              pattern.allSatisfy({ $0.count == cols }) else { return nil }
        let rows = pattern.count
        var slots: [Slot] = []

        for r in 0..<rows {
            for c in 0..<cols where pattern[r][c] != "#" {
                let startsAcross = c == 0 || pattern[r][c - 1] == "#"
                if startsAcross {
                    var coords: [CellCoord] = []
                    var cc = c
                    while cc < cols && pattern[r][cc] != "#" {
                        coords.append(CellCoord(r, cc))
                        cc += 1
                    }
                    if coords.count > 1 { slots.append(Slot(coords: coords)) }
                }

                let startsDown = r == 0 || pattern[r - 1][c] == "#"
                if startsDown {
                    var coords: [CellCoord] = []
                    var rr = r
                    while rr < rows && pattern[rr][c] != "#" {
                        coords.append(CellCoord(rr, c))
                        rr += 1
                    }
                    if coords.count > 1 { slots.append(Slot(coords: coords)) }
                }
            }
        }
        guard !slots.isEmpty else { return nil }
        var originalWordsByLength: [Int: [String]] = [:]
        for slot in slots {
            let word = String(slot.coords.map { pattern[$0.r][$0.c] })
            originalWordsByLength[word.count, default: []].append(word)
        }

        func wordBank(from entries: [LexiconClueEntry]) -> [Int: [String]] {
            var seen = Set<String>()
            var wordsByLength: [Int: [String]] = [:]
            for entry in entries {
                let word = entry.answer.uppercased()
                guard word.count >= 2,
                      word.allSatisfy({ $0 >= "A" && $0 <= "Z" }),
                      seen.insert(word).inserted else { continue }
                wordsByLength[word.count, default: []].append(word)
            }
            return wordsByLength
        }

        func fill(
            using entries: [LexiconClueEntry],
            preferredWords: Set<String>,
            seed: UInt64
        ) -> [String]? {
            var wordsByLength = wordBank(from: entries)
            var rng = LexiconSeedRNG(seed: seed)
            for length in wordsByLength.keys.sorted() {
                if let words = wordsByLength[length] {
                    var preferred = words.filter { preferredWords.contains($0) }
                    var supporting = words.filter { !preferredWords.contains($0) }
                    rng.shuffle(&preferred)
                    rng.shuffle(&supporting)
                    let original = originalWordsByLength[length] ?? []
                    let topical = Array(preferred.prefix(12))
                    let supportingWords = Array(supporting.prefix(36)).filter { !original.contains($0) }
                    wordsByLength[length] = topical + supportingWords + original.filter { !topical.contains($0) && !supportingWords.contains($0) }
                }
            }

            var anchorOptions: [(slotIndex: Int, word: String)] = []
            for slotIndex in slots.indices {
                let length = slots[slotIndex].coords.count
                for word in preferredWords.filter({ $0.count == length }).sorted() {
                    anchorOptions.append((slotIndex, word))
                }
            }
            rng.shuffle(&anchorOptions)
            guard preferredWords.isEmpty || !anchorOptions.isEmpty else { return nil }
            let anchor = anchorOptions.first
            let anchorSlot = anchor?.slotIndex
            var grid = pattern.map { row in row.map { $0 == "#" ? Character("#") : nil } }
            if let anchor {
                for (coord, letter) in zip(slots[anchor.slotIndex].coords, anchor.word) {
                    grid[coord.r][coord.c] = letter
                }
            }
            var exploredNodes = 0
            var topicalWordsPlaced = anchor == nil ? 0 : 1
            let minimumTopicalWords = preferredWords.isEmpty ? 0 : 1

            func search(
                remaining: Set<Int>,
                grid: inout [[Character?]],
                topicalWordsPlaced: inout Int,
                exploredNodes: inout Int
            ) -> Bool {
                exploredNodes += 1
                guard exploredNodes <= 2_000 else { return false }
                guard !remaining.isEmpty else {
                    guard topicalWordsPlaced >= minimumTopicalWords else { return false }
                    let candidateGrid = grid.map { row in row.compactMap { $0.map(String.init) }.joined() }
                    return candidateGrid != template
                }

                var selectedSlot: Int?
                var selectedCandidates: [String] = []
                for slotIndex in remaining.sorted() {
                    let slot = slots[slotIndex]
                    let candidates = (wordsByLength[slot.coords.count] ?? []).filter { word in
                        zip(slot.coords, word).allSatisfy { coord, letter in
                            grid[coord.r][coord.c] == nil || grid[coord.r][coord.c] == letter
                        }
                    }
                    guard !candidates.isEmpty else { return false }
                    if selectedSlot == nil || candidates.count < selectedCandidates.count {
                        selectedSlot = slotIndex
                        selectedCandidates = candidates
                    }
                }

                guard let selectedSlot else { return false }
                let slot = slots[selectedSlot]
                var nextRemaining = remaining
                nextRemaining.remove(selectedSlot)
                for word in selectedCandidates {
                    var newlyFilled: [CellCoord] = []
                    for (coord, letter) in zip(slot.coords, word) where grid[coord.r][coord.c] == nil {
                        grid[coord.r][coord.c] = letter
                        newlyFilled.append(coord)
                    }
                    if preferredWords.contains(word) { topicalWordsPlaced += 1 }
                    if search(
                        remaining: nextRemaining,
                        grid: &grid,
                        topicalWordsPlaced: &topicalWordsPlaced,
                        exploredNodes: &exploredNodes
                    ) {
                        return true
                    }
                    if preferredWords.contains(word) { topicalWordsPlaced -= 1 }
                    for coord in newlyFilled {
                        grid[coord.r][coord.c] = nil
                    }
                }
                return false
            }

            var remainingSlots = Set(slots.indices)
            if let anchorSlot { remainingSlots.remove(anchorSlot) }
            guard search(
                remaining: remainingSlots,
                grid: &grid,
                topicalWordsPlaced: &topicalWordsPlaced,
                exploredNodes: &exploredNodes
            ) else { return nil }

            let filled = grid.map { row in row.compactMap { $0.map(String.init) }.joined() }
            guard filled.allSatisfy({ $0.count == cols }) else { return nil }
            return filled
        }

        let lexicon = CleanRoomLexicon.shared
        let preferredWords = topic == .all
            ? Set<String>()
            : Set(lexicon.clues(for: topic).map(\.answer))
        return fill(using: lexicon.entries, preferredWords: preferredWords, seed: seed)
    }

    /// Symmetrical grids sourced externally from `games/crossword_templates.json`.
    private static func puzzleTemplates(for difficulty: LexiconDifficultyLevel, topic: LexiconTopicPack = .all) -> [Template] {
        let content = CleanRoomLexicon.shared.content
        let external = content.templatesByDifficulty[difficulty.rawValue] ?? []
        let topicTemplates = topic == .all
            ? []
            : (content.templatesByTopic[topic.rawValue]?[difficulty.rawValue] ?? [])
        let allTopicTemplates = content.templatesByTopic.keys.sorted().flatMap {
            content.templatesByTopic[$0]?[difficulty.rawValue] ?? []
        }
        let candidates = topic == .all ? external + allTopicTemplates : topicTemplates + external
        var seenPatterns = Set<String>()
        let uniqueTemplates = candidates.filter { grid in
            return seenPatterns.insert(grid.joined(separator: "/")).inserted
        }
        if !uniqueTemplates.isEmpty {
            return uniqueTemplates.map { Template(grid: $0) }
        }
        if !external.isEmpty {
            return external.map { Template(grid: $0) }
        }
        return [Template(grid: ["#CAST", "CATER", "ATONE", "SENSE", "TREE#"])]
    }
}
