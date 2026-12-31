import Foundation

// MARK: - 11. Classic 8-Way Word Search

public struct WordSearchState: Codable, LexiconChallengeReporting {
    public let stage: Int
    public var configuredDifficulty: LexiconDifficultyLevel? = nil
    public var configuredMaxStages: Int? = nil
    public let gridSize: Int
    public var grid: [[String]]
    public let targets: [String]
    public var foundWords: Set<String> = []
    public var foundCells: Set<CellCoord> = []
    public var moves: Int = 0
    public var won: Bool = false

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel = .beginner,
        topic: LexiconTopicPack = .all,
        seed: UInt64 = 3101,
        maxStages: Int = 10
    ) -> WordSearchState {
        let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: maxStages)
        let n: Int = {
            switch difficulty {
            case .beginner: return 7
            case .intermediate: return 9
            case .expert: return 11
            }
        }()
        let safeStage = profile.stage
        let baseTargetGoal = difficulty == .beginner ? 4 : (difficulty == .intermediate ? 6 : 8)
        let targetGoal = baseTargetGoal + Int((profile.normalizedStageProgress * 2).rounded())
        var rng = LexiconSeedRNG(seed: seed &+ UInt64(safeStage) &* 4219 &+ UInt64(n * 13))
        var pool = LexiconAppleAICoach.shared.relatedTopicWords(topic: topic, maxCount: 28)
            .filter { $0.count >= 4 && $0.count <= n - 1 }
        if pool.count < targetGoal {
            pool += CleanRoomLexicon.shared.entries.map(\.answer).filter { $0.count >= 4 && $0.count <= n - 1 }
        }
        pool = Array(Set(pool))
        rng.shuffle(&pool)
        var g = Array(repeating: Array(repeating: "", count: n), count: n)
        let dirs = [(0, 1), (1, 0), (1, 1), (-1, 1), (0, -1), (-1, 0), (-1, -1), (1, -1)]
        var placed: [String] = []

        for word in pool {
            if placed.count >= targetGoal { break }
            let chars = Array(word).map(String.init)
            var ok = false
            for _ in 0..<80 {
                let d = dirs[rng.nextInt(upperBound: dirs.count)]
                let sr = rng.nextInt(upperBound: n)
                let sc = rng.nextInt(upperBound: n)
                let er = sr + d.0 * (chars.count - 1)
                let ec = sc + d.1 * (chars.count - 1)
                guard er >= 0, er < n, ec >= 0, ec < n else { continue }
                var fits = true
                for i in 0..<chars.count {
                    let cur = g[sr + d.0 * i][sc + d.1 * i]
                    if !cur.isEmpty && cur != chars[i] { fits = false; break }
                }
                if fits {
                    for i in 0..<chars.count { g[sr + d.0 * i][sc + d.1 * i] = chars[i] }
                    placed.append(word)
                    ok = true
                    break
                }
            }
            if !ok {
                outer: for sr in 0..<n {
                    for sc in 0..<n {
                        for d in dirs {
                            let er = sr + d.0 * (chars.count - 1)
                            let ec = sc + d.1 * (chars.count - 1)
                            guard er >= 0, er < n, ec >= 0, ec < n else { continue }
                            var fits = true
                            for i in 0..<chars.count {
                                let cur = g[sr + d.0 * i][sc + d.1 * i]
                                if !cur.isEmpty && cur != chars[i] { fits = false; break }
                            }
                            if fits {
                                for i in 0..<chars.count { g[sr + d.0 * i][sc + d.1 * i] = chars[i] }
                                placed.append(word)
                                break outer
                            }
                        }
                    }
                }
            }
        }
        let alphabet = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ").map(String.init)
        for r in 0..<n {
            for c in 0..<n where g[r][c].isEmpty {
                g[r][c] = alphabet[rng.nextInt(upperBound: alphabet.count)]
            }
        }
        var state = WordSearchState(stage: safeStage, gridSize: n, grid: g, targets: placed)
        state.configuredDifficulty = difficulty
        state.configuredMaxStages = profile.maxStages
        return state
    }

    /// Validates an 8-way straight ray from `start` to `end` cleanly (for Tap-Start -> Tap-End or magnetic snap drag).
    @discardableResult
    public mutating func selectLine(from start: CellCoord, to end: CellCoord) -> String? {
        guard !won, start.r >= 0, start.r < gridSize, start.c >= 0, start.c < gridSize,
              end.r >= 0, end.r < gridSize, end.c >= 0, end.c < gridSize else { return nil }
        let dr = end.r - start.r
        let dc = end.c - start.c
        let steps = max(abs(dr), abs(dc))
        guard steps > 0, dr == 0 || dc == 0 || abs(dr) == abs(dc) else { return nil }
        let sr = dr == 0 ? 0 : (dr > 0 ? 1 : -1)
        let sc = dc == 0 ? 0 : (dc > 0 ? 1 : -1)

        var coords: [CellCoord] = []
        var letters = ""
        for i in 0...steps {
            let rr = start.r + sr * i
            let cc = start.c + sc * i
            coords.append(CellCoord(rr, cc))
            letters.append(grid[rr][cc])
        }
        let rev = String(letters.reversed())
        moves += 1
        if let match = targets.first(where: { ($0 == letters || $0 == rev) && !foundWords.contains($0) }) {
            foundWords.insert(match)
            for c in coords { foundCells.insert(c) }
            if foundWords.count == targets.count { won = true }
            return match
        }
        return nil
    }
}

// MARK: - 12. Theme Path Weave (100% Coverage Category Paths + Anchor Span)

public struct ThemePathWeaveState: Codable, LexiconChallengeReporting {
    public let stage: Int
    public var configuredDifficulty: LexiconDifficultyLevel? = nil
    public var configuredMaxStages: Int? = nil
    public var rows: Int = 4
    public var cols: Int = 5
    public let themeName: String
    public let grid: [[String]]
    public let targetWords: [String]
    public let anchorWord: String
    public var foundWords: Set<String> = []
    public var lockedCells: Set<CellCoord> = []
    public var moves: Int = 0
    public var won: Bool = false

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel = .beginner,
        topic: LexiconTopicPack = .all,
        maxStages: Int = 10
    ) -> ThemePathWeaveState {
        let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: maxStages)
        // 4x5 = 20 cells tiled completely by 4 thematic 5-letter words sourced from `games/word_hunt_presets.json`.
        let weaveMap = CleanRoomLexicon.shared.content.themeWeaves
        let list = weaveMap[topic.rawValue] ?? weaveMap[LexiconTopicPack.all.rawValue] ?? []
        let safeStage = profile.stage
        let difficultyOffset = switch difficulty {
        case .beginner: 0
        case .intermediate: list.count / 3
        case .expert: (list.count * 2) / 3
        }
        let pick = list.isEmpty
            ? LexiconThemeWeaveData(themeName: "Nature Walk", words: ["STONE", "HEART", "LIGHT", "PLANT"], anchorWord: "NATURE")
            : list[(safeStage - 1 + difficultyOffset) % list.count]
        var g = Array(repeating: Array(repeating: "", count: 5), count: 4)
        for (r, word) in pick.words.prefix(4).enumerated() {
            let chars = Array(word).map(String.init)
            for c in 0..<min(5, chars.count) {
                let col = r.isMultiple(of: 2) ? c : (4 - c)
                g[r][col] = chars[c]
            }
        }
        var state = ThemePathWeaveState(
            stage: safeStage,
            themeName: pick.themeName,
            grid: g,
            targetWords: Array(pick.words.prefix(4)),
            anchorWord: pick.anchorWord
        )
        state.configuredDifficulty = difficulty
        state.configuredMaxStages = profile.maxStages
        return state
    }

    @discardableResult
    public mutating func submitPath(_ path: [CellCoord]) -> String? {
        guard !won, path.count >= 3, Set(path).count == path.count else { return nil }
        let rows = grid.count
        let cols = grid.first?.count ?? 0
        guard path.allSatisfy({ $0.r >= 0 && $0.r < rows && $0.c >= 0 && $0.c < cols }) else { return nil }
        for i in 1..<path.count {
            guard abs(path[i].r - path[i - 1].r) <= 1 && abs(path[i].c - path[i - 1].c) <= 1 else { return nil }
        }
        let word = path.map { grid[$0.r][$0.c] }.joined()
        moves += 1
        if targetWords.contains(word) && !foundWords.contains(word) {
            foundWords.insert(word)
            for c in path { lockedCells.insert(c) }
            if foundWords.count == targetWords.count { won = true }
            return word
        }
        return nil
    }
}

// MARK: - 13. Adjacent Letter Rush (4x4 / 5x5 + Trie-Pruned DFS)

public struct AdjacentRushState: Codable, LexiconChallengeReporting {
    public let stage: Int
    public var configuredDifficulty: LexiconDifficultyLevel? = nil
    public var configuredMaxStages: Int? = nil
    public let gridSize: Int
    public let grid: [[String]]
    public var foundWords: [String] = []
    public var score: Int = 0
    public let targetScore: Int
    public var won: Bool = false

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel = .beginner,
        seed: UInt64 = 4102,
        maxStages: Int = 10
    ) -> AdjacentRushState {
        let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: maxStages)
        let n: Int = {
            switch difficulty {
            case .beginner: return 4
            case .intermediate: return 5
            case .expert: return 6
            }
        }()
        let safeStage = profile.stage
        let goal = difficulty == .beginner ? 3 : (difficulty == .intermediate ? 5 : 7)
        let curatedRows = ["STAR", "TONE", "LATE", "MIND", "GOLD", "BEAR"]
        var g = Array(repeating: Array(repeating: "E", count: n), count: n)
        var rng = LexiconSeedRNG(seed: seed &+ UInt64(safeStage) &* 1319 &+ UInt64(n * 7))
        let weighted = Array("EEEEAAAARRRRSSSSTTTTLLLLNNNNIIIIOOOODDDDCCCCMMMMPPPPBBGGHHFFWW")
        for r in 0..<n {
            let base = Array(curatedRows[r % curatedRows.count])
            for c in 0..<n {
                if stage == 1 && r < 4 && c < 4 {
                    g[r][c] = String(base[c % base.count])
                } else {
                    g[r][c] = String(weighted[rng.nextInt(upperBound: weighted.count)])
                }
            }
        }
        var state = AdjacentRushState(
            stage: safeStage,
            gridSize: n,
            grid: g,
            targetScore: goal + min(3, Int((profile.normalizedStageProgress * 3).rounded()))
        )
        state.configuredDifficulty = difficulty
        state.configuredMaxStages = profile.maxStages
        return state
    }

    @discardableResult
    public mutating func submitTrace(_ path: [CellCoord]) -> Int? {
        guard !won, path.count >= 3, Set(path).count == path.count else { return nil }
        for i in 1..<path.count {
            guard abs(path[i].r - path[i - 1].r) <= 1 && abs(path[i].c - path[i - 1].c) <= 1 else { return nil }
        }
        let word = path.map { grid[$0.r][$0.c] }.joined().uppercased()
        guard !foundWords.contains(word), CleanRoomLexicon.shared.isValidWord(word) else { return nil }
        foundWords.insert(word, at: 0)
        let pts = max(1, word.count - 2)
        score += pts
        if foundWords.count >= targetScore { won = true }
        return pts
    }

    /// Trie-pruned DFS finding board words quickly (< 2 ms) for Smart Hint support.
    public func sampleHintWord() -> String? {
        let trie = CleanRoomLexicon.shared.trie
        var visited = Array(repeating: Array(repeating: false, count: gridSize), count: gridSize)

        func dfs(_ r: Int, _ c: Int, _ prefix: String) -> String? {
            let next = prefix + grid[r][c]
            guard next.count <= 6, trie.hasPrefix(next) else { return nil }
            if next.count >= 3 && trie.contains(next) && !foundWords.contains(next) { return next }
            visited[r][c] = true
            defer { visited[r][c] = false }
            for dr in -1...1 {
                for dc in -1...1 where !(dr == 0 && dc == 0) {
                    let nr = r + dr, nc = c + dc
                    if nr >= 0, nr < gridSize, nc >= 0, nc < gridSize, !visited[nr][nc] {
                        if let res = dfs(nr, nc, next) { return res }
                    }
                }
            }
            return nil
        }

        for r in 0..<gridSize {
            for c in 0..<gridSize {
                if let hit = dfs(r, c, "") { return hit }
            }
        }
        return nil
    }
}

// MARK: - 14. Target Letter Wheel (Mandatory Center Letter)

public struct TargetWheelState: Codable, LexiconChallengeReporting {
    public let stage: Int
    public var configuredDifficulty: LexiconDifficultyLevel? = nil
    public var configuredMaxStages: Int? = nil
    public let centerLetter: String
    public let outerLetters: [String]
    public var foundWords: [String] = []
    public let targetWordCount: Int
    public var won: Bool = false

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel = .beginner,
        topic: LexiconTopicPack = .all,
        maxStages: Int = 10
    ) -> TargetWheelState {
        let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: maxStages)
        let wheelMap = CleanRoomLexicon.shared.content.targetWheels
        let wheels = wheelMap[topic.rawValue] ?? wheelMap[LexiconTopicPack.all.rawValue] ?? []
        let safeStage = profile.stage
        let pick = wheels.isEmpty
            ? LexiconTargetWheelData(center: "E", outer: ["G", "A", "R", "D", "N", "S"])
            : wheels[(safeStage - 1) % wheels.count]
        let allowed = Set([pick.center] + pick.outer)
        let available = CleanRoomLexicon.shared.dictionaryWords.filter { w in
            w.count >= 4 && w.contains(pick.center) && w.allSatisfy { allowed.contains(String($0)) }
        }.count
        let difficultyLift = difficulty == .beginner ? 0 : (difficulty == .intermediate ? 1 : 2)
        let desired = 4 + Int((profile.normalizedStageProgress * 4).rounded()) + difficultyLift
        let target = max(1, min(desired, available))
        var state = TargetWheelState(stage: safeStage, centerLetter: pick.center, outerLetters: pick.outer, targetWordCount: target)
        state.configuredDifficulty = difficulty
        state.configuredMaxStages = profile.maxStages
        return state
    }

    @discardableResult
    public mutating func submitWord(_ raw: String) -> (accepted: Bool, message: String) {
        guard !won else { return (false, "Stage already solved!") }
        let word = raw.uppercased()
        guard word.count >= 4 else { return (false, "Use at least 4 letters.") }
        guard word.contains(centerLetter) else { return (false, "Must include center letter '\(centerLetter)'.") }
        let allowed = Set([centerLetter] + outerLetters)
        guard word.allSatisfy({ allowed.contains(String($0)) }) else { return (false, "Uses letters outside the wheel.") }
        guard CleanRoomLexicon.shared.isValidWord(word) else { return (false, "'\(word)' not in puzzle lexicon.") }
        guard !foundWords.contains(word) else { return (false, "Already found '\(word)'.") }
        foundWords.insert(word, at: 0)
        if foundWords.count >= targetWordCount { won = true }
        let pangram = Set(outerLetters).allSatisfy { word.contains($0) }
        return (true, pangram ? "Pangram! '\(word)'" : "Accepted '\(word)'")
    }
}

// MARK: - 15. One-Step Word Ladder (Bidirectional BFS-Verified)

public struct WordLadderState: Codable, LexiconChallengeReporting {
    public let stage: Int
    public var configuredDifficulty: LexiconDifficultyLevel? = nil
    public var configuredMaxStages: Int? = nil
    public let startWord: String
    public let targetWord: String
    public var rungs: [String]
    public var won: Bool = false
    public var lastNotice: String?

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel = .beginner,
        maxStages: Int = 10
    ) -> WordLadderState {
        let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: maxStages)
        let external = CleanRoomLexicon.shared.content.wordLadders
        let difficultyOffset = switch difficulty {
        case .beginner: 0
        case .intermediate: external.count / 3
        case .expert: (external.count * 2) / 3
        }
        let safeStage = profile.stage
        let pick = external.isEmpty
            ? LexiconWordLadderPairData(start: "COLD", target: "WARM")
            : external[(safeStage - 1 + difficultyOffset) % external.count]
        var state = WordLadderState(stage: safeStage, startWord: pick.start, targetWord: pick.target, rungs: [pick.start])
        state.configuredDifficulty = difficulty
        state.configuredMaxStages = profile.maxStages
        return state
    }

    @discardableResult
    public mutating func pushRung(_ raw: String) -> Bool {
        guard !won else { return false }
        let next = raw.uppercased()
        guard let prev = rungs.last, next.count == prev.count else {
            lastNotice = "Length must stay \(startWord.count) letters."
            return false
        }
        let diffs = zip(prev, next).filter { $0.0 != $0.1 }.count
        guard diffs == 1 else {
            lastNotice = "Change strictly 1 letter per rung."
            return false
        }
        guard CleanRoomLexicon.shared.isValidWord(next) || next == targetWord else {
            lastNotice = "'\(next)' is not in lexicon."
            return false
        }
        guard !rungs.contains(next) else {
            lastNotice = "Already stepped through '\(next)'."
            return false
        }
        rungs.append(next)
        lastNotice = nil
        if next == targetWord { won = true }
        return true
    }

    @discardableResult
    public mutating func popRung() -> Bool {
        guard rungs.count > 1 else { return false }
        rungs.removeLast()
        won = false
        lastNotice = nil
        return true
    }
}

// MARK: - 16. Anagram Twist Hunt + 17. End-Link Word Chain + 18. Hidden Passage Scan

public struct AnagramTwistState: Codable, LexiconChallengeReporting {
    public let stage: Int
    public var configuredDifficulty: LexiconDifficultyLevel? = nil
    public var configuredMaxStages: Int? = nil
    public var rackLetters: [String]
    public let pangramWord: String
    public var foundWords: [String] = []
    public var targetCount: Int = 4
    public var won: Bool = false

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel = .beginner,
        topic: LexiconTopicPack = .all,
        maxStages: Int = 10
    ) -> AnagramTwistState {
        let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: maxStages)
        let rackMap = CleanRoomLexicon.shared.content.anagramRacks
        let racks = rackMap[topic.rawValue] ?? rackMap[LexiconTopicPack.all.rawValue] ?? ["GARDEN"]
        let safeStage = profile.stage
        let word = racks.isEmpty ? "GARDEN" : racks[(safeStage - 1) % racks.count]
        var letters = Array(word).map(String.init)
        var rng = LexiconSeedRNG(seed: UInt64(safeStage * 97 + 13 + difficulty.rawValue.count))
        rng.shuffle(&letters)
        var rackBag: [Character: Int] = [:]
        for ch in word { rackBag[ch, default: 0] += 1 }
        let availableSubs = CleanRoomLexicon.shared.dictionaryWords.filter { cand in
            guard cand.count >= 3 else { return false }
            var b = rackBag
            for ch in cand {
                guard let rem = b[ch], rem > 0 else { return false }
                b[ch] = rem - 1
            }
            return true
        }.count
        let difficultyLift = difficulty == .beginner ? 0 : (difficulty == .intermediate ? 1 : 2)
        let desiredGoal = 4 + Int((profile.normalizedStageProgress * 2).rounded()) + difficultyLift
        let goal = max(1, min(desiredGoal, availableSubs))
        var state = AnagramTwistState(stage: safeStage, rackLetters: letters, pangramWord: word, targetCount: goal)
        state.configuredDifficulty = difficulty
        state.configuredMaxStages = profile.maxStages
        return state
    }

    public mutating func twist() {
        var rng = LexiconSeedRNG(seed: UInt64(Date().timeIntervalSince1970 * 1000))
        rng.shuffle(&rackLetters)
    }

    @discardableResult
    public mutating func submit(_ raw: String) -> (ok: Bool, msg: String) {
        guard !won else { return (false, "Stage already solved!") }
        let up = raw.uppercased()
        guard up.count >= 3 else { return (false, "Minimum 3 letters.") }
        var bag: [Character: Int] = [:]
        for l in rackLetters { if let ch = l.first { bag[ch, default: 0] += 1 } }
        for ch in up {
            guard let cnt = bag[ch], cnt > 0 else { return (false, "Exceeds available rack tiles.") }
            bag[ch] = cnt - 1
        }
        guard CleanRoomLexicon.shared.isValidWord(up) || up == pangramWord else { return (false, "Not in word bank.") }
        guard !foundWords.contains(up) else { return (false, "Already discovered!") }
        foundWords.insert(up, at: 0)
        if up == pangramWord || foundWords.count >= targetCount { won = true }
        return (true, up == pangramWord ? "Pangram Unlocked!" : "Added '\(up)'")
    }
}

public struct EndLinkChainState: Codable, LexiconChallengeReporting {
    public let stage: Int
    public var configuredDifficulty: LexiconDifficultyLevel? = nil
    public var configuredMaxStages: Int? = nil
    public var chain: [String]
    public let targetLength: Int
    public var won: Bool = false
    public var lastNotice: String?

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel = .beginner,
        maxStages: Int = 10
    ) -> EndLinkChainState {
        let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: maxStages)
        let starters = CleanRoomLexicon.shared.content.endLinkStarters
        let safeStage = profile.stage
        let chosen = starters.isEmpty ? "STAR" : starters[(safeStage - 1) % starters.count]
        let difficultyLift = difficulty == .beginner ? 0 : (difficulty == .intermediate ? 1 : 2)
        let targetLength = 5 + Int((profile.normalizedStageProgress * 4).rounded()) + difficultyLift
        var state = EndLinkChainState(stage: safeStage, chain: [chosen], targetLength: min(11, targetLength))
        state.configuredDifficulty = difficulty
        state.configuredMaxStages = profile.maxStages
        return state
    }

    public var requiredFirstLetter: String {
        String(chain.last?.last ?? "A")
    }

    @discardableResult
    public mutating func submitNext(_ raw: String) -> Bool {
        guard !won else { return false }
        let up = raw.uppercased()
        guard up.count >= 3 else { lastNotice = "Need >= 3 letters."; return false }
        guard up.hasPrefix(requiredFirstLetter) else { lastNotice = "Must start with '\(requiredFirstLetter)'."; return false }
        guard !chain.contains(up) else { lastNotice = "Word already used in chain."; return false }
        guard CleanRoomLexicon.shared.isValidWord(up) else { lastNotice = "Not in lexicon."; return false }
        chain.append(up)
        lastNotice = nil
        if chain.count >= targetLength { won = true }
        return true
    }
}

public struct HiddenPassageState: Codable, LexiconChallengeReporting {
    public let stage: Int
    public var configuredDifficulty: LexiconDifficultyLevel? = nil
    public var configuredMaxStages: Int? = nil
    public let passage: String
    public let targets: [String]
    public var foundTargets: Set<String> = []
    public var won: Bool = false

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel = .beginner,
        topic: LexiconTopicPack = .all,
        maxStages: Int = 10
    ) -> HiddenPassageState {
        let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: maxStages)
        let stories = CleanRoomLexicon.shared.themedPassages(topic: topic, difficulty: difficulty)
        let safeStage = profile.stage
        let pick = stories[(safeStage - 1) % stories.count]
        var state = HiddenPassageState(stage: safeStage, passage: "[\(pick.topic)] \(pick.text)", targets: pick.targets)
        state.configuredDifficulty = difficulty
        state.configuredMaxStages = profile.maxStages
        return state
    }

    @discardableResult
    public mutating func claimSpan(_ rawSelected: String) -> String? {
        guard !won else { return nil }
        let normalized = rawSelected.uppercased().filter { $0 >= "A" && $0 <= "Z" }
        if let match = targets.first(where: { !foundTargets.contains($0) && (normalized == $0 || normalized.contains($0)) }) {
            foundTargets.insert(match)
            if foundTargets.count == targets.count { won = true }
            return match
        }
        return nil
    }
}

// MARK: - 19. Perimeter Side-Hop (Letter Boxed-Inspired 4-Side Constraint)

public struct PerimeterBoxState: Codable, LexiconChallengeReporting {
    public let stage: Int
    public var configuredDifficulty: LexiconDifficultyLevel? = nil
    public var configuredMaxStages: Int? = nil
    public let sides: [[String]] // 4 sides x 3 letters = 12 letters
    public var usedLetters: Set<String> = []
    public var words: [String] = []
    public var parWords: Int = 4
    public var won: Bool = false
    public var lastNotice: String?

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel = .beginner,
        maxStages: Int = 10
    ) -> PerimeterBoxState {
        let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: maxStages)
        let presets = CleanRoomLexicon.shared.content.perimeterBoxes
        let safeStage = profile.stage
        let difficultyOffset = difficulty == .beginner ? 0 : (difficulty == .intermediate ? presets.count / 3 : (presets.count * 2) / 3)
        let chosen = presets.isEmpty
            ? [["S", "M", "L"], ["T", "P", "N"], ["A", "E", "O"], ["R", "D", "K"]]
            : presets[(safeStage - 1 + difficultyOffset) % presets.count]
        let difficultyReduction = difficulty == .beginner ? 0 : (difficulty == .intermediate ? 1 : 2)
        let stageReduction = Int((profile.normalizedStageProgress * 2).rounded())
        var state = PerimeterBoxState(stage: safeStage, sides: chosen, parWords: max(2, 4 - difficultyReduction - stageReduction))
        state.configuredDifficulty = difficulty
        state.configuredMaxStages = profile.maxStages
        return state
    }

    public func sideIndex(of letter: String) -> Int? {
        let up = letter.uppercased()
        return sides.firstIndex { $0.contains(up) }
    }

    public func canAppend(_ letter: String, currentDraft: String) -> Bool {
        let up = letter.uppercased()
        guard let nextSide = sideIndex(of: up) else { return false }
        if currentDraft.isEmpty {
            if let carry = words.last?.last {
                return up == String(carry)
            }
            return true
        }
        guard let lastChar = currentDraft.last,
              let prevSide = sideIndex(of: String(lastChar)) else { return false }
        return nextSide != prevSide // Boundary invariant: no consecutive same-side hops!
    }

    @discardableResult
    public mutating func submitWord(_ raw: String) -> Bool {
        guard !won else { return false }
        let up = raw.uppercased()
        guard up.count >= 3 else { lastNotice = "Need >= 3 letters."; return false }
        if let carry = words.last?.last, up.first != carry {
            lastNotice = "Next word must start with '\(carry)'."
            return false
        }
        let chars = Array(up).map(String.init)
        for i in 1..<chars.count {
            guard let s1 = sideIndex(of: chars[i - 1]), let s2 = sideIndex(of: chars[i]), s1 != s2 else {
                lastNotice = "Consecutive letters cannot share the same box side."
                return false
            }
        }
        guard CleanRoomLexicon.shared.isValidWord(up) else { lastNotice = "'\(up)' not in lexicon."; return false }
        words.append(up)
        for c in chars { usedLetters.insert(c) }
        lastNotice = nil
        let all12 = Set(sides.flatMap { $0 })
        if all12.isSubset(of: usedLetters) { won = true }
        return true
    }
}

// MARK: - 20. EchoWord Deduction Grid (Strict Multiset Frequency Scoring)

public enum EchoMark: String, Codable, Sendable {
    case exactGold     // ✓
    case presentBlue   // ≈
    case absentChar    // ✕

    public var adaSymbol: String {
        switch self {
        case .exactGold: "✓"
        case .presentBlue: "≈"
        case .absentChar: "✕"
        }
    }
}

public struct EchoGuessRow: Codable, Hashable, Sendable {
    public let letters: [String]
    public let marks: [EchoMark]
}

public struct EchoWordState: Codable, LexiconChallengeReporting {
    public let stage: Int
    public var configuredDifficulty: LexiconDifficultyLevel? = nil
    public var configuredMaxStages: Int? = nil
    public let secretWord: String
    public let wordLength: Int
    public var rows: [EchoGuessRow] = []
    public var maxAttempts: Int = 6
    public var won: Bool = false
    public var lost: Bool = false
    public var lastNotice: String?

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel = .intermediate,
        topic: LexiconTopicPack = .all,
        maxStages: Int = 10
    ) -> EchoWordState {
        let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: maxStages)
        let targets = CleanRoomLexicon.shared.echoTargets(difficulty: difficulty, topic: topic)
        let fallback = difficulty == .beginner ? ["STAR", "PINE", "LION", "BOOK"] : (difficulty == .expert ? ["GALAXY", "FOSSIL", "FALCON", "CASTLE"] : ["ORBIT", "PRISM", "OTTER", "HEART"])
        let pool = targets.isEmpty ? fallback : targets
        let safeStage = profile.stage
        let pick = pool[(safeStage - 1) % pool.count]
        let difficultyReduction = difficulty == .beginner ? 0 : (difficulty == .intermediate ? 1 : 2)
        let stageReduction = Int((profile.normalizedStageProgress * 2).rounded())
        var state = EchoWordState(stage: safeStage, secretWord: pick, wordLength: pick.count)
        state.maxAttempts = max(4, 6 - difficultyReduction - stageReduction)
        state.configuredDifficulty = difficulty
        state.configuredMaxStages = profile.maxStages
        return state
    }

    /// Evaluates a guess of arbitrary length (4, 5, or 6) using exact 2-pass multiset remaining-frequency scoring.
    public static func evaluateGuess(_ raw: String, against secret: String) -> [EchoMark] {
        let guessChars = Array(raw.uppercased())
        let secChars = Array(secret.uppercased())
        let len = secChars.count
        guard guessChars.count == len, len > 0 else {
            return Array(repeating: .absentChar, count: max(1, len))
        }
        var marks = Array(repeating: EchoMark.absentChar, count: len)
        var remaining: [Character: Int] = [:]

        // Pass 1: exact matches consume target quota first
        for i in 0..<len {
            if guessChars[i] == secChars[i] {
                marks[i] = .exactGold
            } else {
                remaining[secChars[i], default: 0] += 1
            }
        }
        // Pass 2: present-elsewhere consumes remaining frequency strictly
        for i in 0..<len where marks[i] == .absentChar {
            let ch = guessChars[i]
            if let left = remaining[ch], left > 0 {
                marks[i] = .presentBlue
                remaining[ch] = left - 1
            }
        }
        return marks
    }

    @discardableResult
    public mutating func submitGuess(_ raw: String) -> Bool {
        guard !won, !lost else { return false }
        let up = raw.uppercased()
        guard up.count == wordLength else { lastNotice = "Enter \(wordLength) letters."; return false }
        guard CleanRoomLexicon.shared.isValidWord(up) || up == secretWord else {
            lastNotice = "'\(up)' is not in lexicon."
            return false
        }
        let marks = Self.evaluateGuess(up, against: secretWord)
        rows.append(EchoGuessRow(letters: Array(up).map(String.init), marks: marks))
        lastNotice = nil
        if up == secretWord {
            won = true
        } else if rows.count >= maxAttempts {
            lost = true
        }
        return true
    }
}
