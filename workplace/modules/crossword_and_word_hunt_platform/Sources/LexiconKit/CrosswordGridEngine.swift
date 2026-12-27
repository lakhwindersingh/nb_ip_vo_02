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
        topic: LexiconTopicPack = .all
    ) -> CrosswordPuzzleState {
        let bank = puzzleTemplates(for: difficulty)
        let template = bank[abs(stage - 1) % bank.count]
        let rows = template.grid.count
        let cols = template.grid.first?.count ?? 0

        var sol: [[String]] = []
        var entries: [[String]] = []
        var blocks: [[Bool]] = []
        for r in 0..<rows {
            var sRow: [String] = []
            var eRow: [String] = []
            var bRow: [Bool] = []
            let rowChars = Array(template.grid[r])
            for c in 0..<cols {
                let ch = String(rowChars[c])
                sRow.append(ch)
                if variant == .diagramless_grid {
                    eRow.append("")
                    bRow.append(false)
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
                            prompt: variant == .skeleton_crossword ? "\(ans.count) letters — \(meta?.straightClue ?? promptText)" : promptText,
                            crypticBreakdown: "Category: \(meta?.category ?? "General") • Length: \(ans.count)",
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
                            prompt: variant == .skeleton_crossword ? "\(ans.count) letters — \(meta?.straightClue ?? promptText)" : promptText,
                            crypticBreakdown: "Category: \(meta?.category ?? "General") • Length: \(ans.count)",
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
            let starterLimit = difficulty == .beginner ? 3 : (difficulty == .intermediate ? 2 : 1)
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

        let quote: String = {
            switch topic {
            case .nature: return "DEEP FORESTS NURTURE WILD RIVERS"
            case .science: return "DISTANT STARS GUIDE CURIOUS MINDS"
            case .history: return "ANCIENT SCROLLS PRESERVE HUMAN MEMORY"
            case .animals: return "EAGLES SOAR ABOVE ROCKY CANYONS"
            case .americana: return "MAPLE TRAILS LEAD ACROSS WIDE PRAIRIES"
            case .europe: return "ALPINE VALLEYS ECHO WITH CLASSICAL MUSIC"
            case .asiaPacific: return "QUIET TEMPLE GARDENS BLOSSOM BESIDE LOTUS PONDS"
            case .africa: return "GOLDEN SAVANNAS ECHO WITH ANCIENT DRUMS"
            case .latinAmerica: return "HIGH ANDEAN PEAKS WATCH OVER GREEN VALLEYS"
            case .silkRoad: return "STARLIT CARAVANS CARRY SPICES ACROSS GOLDEN DUNES"
            case .all: return "CURIOUS MINDS EXPLORE NATURE AND STARS"
            }
        }()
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
            quoteRevealMask: Array(repeating: false, count: quote.count)
        )
    }

    public func isValidCoord(_ r: Int, _ c: Int) -> Bool {
        r >= 0 && r < rows && c >= 0 && c < cols
    }

    /// Sets a letter safely while guarding ragged coordinates and enforcing 1–26 cipher bijection.
    @discardableResult
    public mutating func setLetter(_ raw: String, at r: Int, _ c: Int) -> Bool {
        guard !won, isValidCoord(r, c) else { return false }
        let letter = raw.uppercased()
        guard letter.count == 1, letter >= "A", letter <= "Z" else { return false }
        if variant != .diagramless_grid && solution[r][c] == "#" { return false }
        if variant == .diagramless_grid && userBlocks[r][c] { return false }

        lastNotice = nil
        history.append(userEntries)
        if history.count > 30 { history.removeFirst() }

        if variant == .cipher_codeword {
            let code = cipherNumbers[r][c]
            guard code > 0 else { return false }
            // Boundary invariant: reject duplicate letter mapped to a different cipher code!
            if let existingCode = cipherAssignments.first(where: { $0.value == letter && $0.key != code })?.key {
                lastNotice = "Letter \(letter) is already assigned to Cipher #\(existingCode)."
                _ = history.popLast()
                return false
            }
            cipherAssignments[code] = letter
            for rr in 0..<rows {
                for cc in 0..<cols where cipherNumbers[rr][cc] == code {
                    userEntries[rr][cc] = letter
                }
            }
        } else {
            userEntries[r][c] = letter
        }
        moves += 1
        evaluateVictory()
        return true
    }

    public mutating func clearCell(at r: Int, _ c: Int) {
        guard !won, isValidCoord(r, c) else { return }
        if variant != .diagramless_grid && solution[r][c] == "#" { return }
        history.append(userEntries)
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
        history.append(userEntries)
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
        history.append(userEntries)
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
                if expected != "#" && !cur.isEmpty && cur != expected {
                    userEntries[r][c] = ""
                    wrong += 1
                }
            }
        }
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

    /// Validated 180-degree symmetrical Beginner (5x5), Intermediate (7x7), and Expert (9x9) grids.
    private static func puzzleTemplates(for difficulty: LexiconDifficultyLevel) -> [Template] {
        switch difficulty {
        case .beginner:
            return [
                Template(grid: [
                    "#CAST",
                    "CATER",
                    "ATONE",
                    "SENSE",
                    "TREE#"
                ]),
                Template(grid: [
                    "#EAST",
                    "ELDER",
                    "ADORE",
                    "SERVE",
                    "TREE#"
                ]),
                Template(grid: [
                    "GLASS",
                    "LADEN",
                    "ADORE",
                    "SERVE",
                    "SNEER"
                ]),
                Template(grid: [
                    "#EAST",
                    "ENTER",
                    "ATONE",
                    "SENSE",
                    "TREE#"
                ])
            ]
        case .intermediate:
            return [
                Template(grid: [
                    "BRIG###",
                    "LONE###",
                    "OTTO###",
                    "BIOLOGY",
                    "###OGLE",
                    "###GREW",
                    "###YENS"
                ]),
                Template(grid: [
                    "HUSH###",
                    "ANTI###",
                    "IDES###",
                    "REPTILE",
                    "###ODOR",
                    "###REAR",
                    "###YAMS"
                ])
            ]
        case .expert:
            return [
                Template(grid: [
                    "BASS#####",
                    "ATOP#####",
                    "ROAR#####",
                    "EMPIRE###",
                    "###NUT###",
                    "###GNAWER",
                    "#####LANE",
                    "#####ODDS",
                    "#####NEST"
                ]),
                Template(grid: [
                    "BARE#####",
                    "ATOM#####",
                    "SOAP#####",
                    "SPRING###",
                    "###RUN###",
                    "###ETALON",
                    "#####WADE",
                    "#####ENDS",
                    "#####REST"
                ])
            ]
        }
    }
}
