import Foundation

public enum CognitiveCrosswordVariant: String, CaseIterable, Sendable {
    case rebusRelay = "rebus_relay_crossword"
    case metaKey = "meta_key_crossword"
    case twinGridInterlock = "twin_grid_interlock"
    case wordSquare = "word_square_cross"
    case chainLink = "chain_link_crossword"
}

public struct CognitiveCrosswordCompletionGate: Sendable {
    public private(set) var didReport = false

    public init() {}

    public mutating func claimIfSolved(_ isSolved: Bool) -> Bool {
        guard isSolved, !didReport else { return false }
        didReport = true
        return true
    }
}

public struct CognitiveCrosswordClue: Hashable, Identifiable, Sendable {
    public let id: String
    public let prompt: String
    public let answer: String
    public let extractionIndex: Int?

    public var extractedCharacter: Character? {
        guard let extractionIndex, extractionIndex > 0, extractionIndex <= answer.count else { return nil }
        return answer[answer.index(answer.startIndex, offsetBy: extractionIndex - 1)]
    }

    public init(id: String, prompt: String, answer: String, extractionIndex: Int? = nil) {
        self.id = id
        self.prompt = prompt
        self.answer = answer.uppercased()
        self.extractionIndex = extractionIndex
    }
}

public struct CognitiveCrosswordGrid: Sendable {
    public let id: String
    public let title: String
    public let rows: Int
    public let columns: Int
    public let cells: [String]
    public let blockedCells: Set<Int>
    public let rebusCells: Set<Int>
    public let rowClues: [String]
    public let columnClues: [String]

    public init(
        id: String,
        title: String,
        rows: Int,
        columns: Int,
        cells: [String],
        blockedCells: Set<Int> = [],
        rebusCells: Set<Int> = [],
        rowClues: [String] = [],
        columnClues: [String] = []
    ) {
        self.id = id
        self.title = title
        self.rows = rows
        self.columns = columns
        self.cells = cells
        self.blockedCells = blockedCells
        self.rebusCells = rebusCells
        self.rowClues = rowClues
        self.columnClues = columnClues
    }
}

private struct RebusRelayTemplate: Sendable {
    let acrossAnswer: String
    let acrossClue: String
    let downAnswer: String
    let downClue: String
    let token: String
}

private struct MetaKeyTemplateEntry {
    let beginnerPrompt: String
    let expertPrompt: String
    let answer: String
    let extractionIndex: Int
}

private struct ChainLinkTemplate {
    let theme: [(beginnerPrompt: String, expertPrompt: String, answer: String)]
    let crossings: [(prompt: String, answer: String)]
    let changes: [CognitiveWordChange]
}

public struct RebusRelayCrosswordState: Sendable {
    public let stage: Int
    public let challengeProfile: LexiconChallengeProfile
    public var realizedChallengeSignature: LexiconChallengeSignature { challengeProfile.targetSignature }
    public let rows = 3
    public let columns = 3
    public let rebusIndex = 4
    public let solutionTokens: [String]
    public let acrossClue: CognitiveCrosswordClue
    public let downClue: CognitiveCrosswordClue
    public private(set) var entries: [String]
    public private(set) var notice = "Fill the crossing entries and share the marked rebus token."
    private var history: [[String]] = []
    private static let templatePool = buildTemplatePool()

    public var acrossAnswer: String { [entries[3], entries[4], entries[5]].joined() }
    public var downAnswer: String { [entries[1], entries[4], entries[7]].joined() }
    public var isComplete: Bool { entries == solutionTokens }

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel,
        seed: UInt64,
        maxStages: Int = 10
    ) -> RebusRelayCrosswordState {
        let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: maxStages)
        let safeStage = profile.stage
        let templateIndex = ((safeStage - 1) + Int(seed % UInt64(templatePool.count))) % templatePool.count
        let template = templatePool[templateIndex]
        let acrossClue = CognitiveCrosswordClue(
            id: "across",
            prompt: difficulty == .expert || profile.normalizedStageProgress >= 0.5
                ? "\(template.acrossClue) (four letters)"
                : template.acrossClue,
            answer: template.acrossAnswer
        )
        let downClue = CognitiveCrosswordClue(
            id: "down",
            prompt: difficulty == .expert || profile.normalizedStageProgress >= 0.5
                ? "\(template.downClue) (four letters)"
                : template.downClue,
            answer: template.downAnswer
        )
        let acrossLetters = Array(template.acrossAnswer)
        let downLetters = Array(template.downAnswer)
        let cells = ["#", String(downLetters[0]), "#", String(acrossLetters[0]), template.token, String(acrossLetters[3]), "#", String(downLetters[3]), "#"]
        var entries = cells.map { $0 == "#" ? "#" : "" }
        if difficulty == .beginner && profile.normalizedStageProgress < 0.35 {
            entries[3] = String(acrossLetters[0])
        }
        return RebusRelayCrosswordState(
            stage: safeStage,
            challengeProfile: profile,
            solutionTokens: cells,
            acrossClue: acrossClue,
            downClue: downClue,
            entries: entries
        )
    }

    private static func buildTemplatePool() -> [RebusRelayTemplate] {
        var templates = [
            RebusRelayTemplate(acrossAnswer: "PINT", acrossClue: "A customary liquid measure", downAnswer: "MINT", downClue: "A fragrant herb", token: "IN"),
            RebusRelayTemplate(acrossAnswer: "BARK", acrossClue: "A tree's outer covering", downAnswer: "FARM", downClue: "Land used for growing crops and raising animals", token: "AR"),
            RebusRelayTemplate(acrossAnswer: "NEAT", acrossClue: "Tidy and orderly", downAnswer: "MEAT", downClue: "Food from an animal", token: "EA"),
            RebusRelayTemplate(acrossAnswer: "HARM", acrossClue: "Injury or damage", downAnswer: "WARM", downClue: "Having a comfortably high temperature", token: "AR"),
            RebusRelayTemplate(acrossAnswer: "BURN", acrossClue: "To consume by fire", downAnswer: "TURN", downClue: "To rotate or change direction", token: "UR"),
            RebusRelayTemplate(acrossAnswer: "COLD", acrossClue: "Having a low temperature", downAnswer: "GOLD", downClue: "A valuable yellow metal", token: "OL"),
            RebusRelayTemplate(acrossAnswer: "SEND", acrossClue: "To dispatch", downAnswer: "LEND", downClue: "To give something temporarily", token: "EN"),
            RebusRelayTemplate(acrossAnswer: "MATH", acrossClue: "The study of numbers", downAnswer: "PATH", downClue: "A route for walking", token: "AT"),
            RebusRelayTemplate(acrossAnswer: "RAIN", acrossClue: "Water falling from clouds", downAnswer: "PAIN", downClue: "An unpleasant physical feeling", token: "AI"),
            RebusRelayTemplate(acrossAnswer: "BEAR", acrossClue: "A large wild mammal", downAnswer: "PEAR", downClue: "A sweet fruit with a rounded base", token: "EA")
        ]
        var seenPairs = Set(templates.map { "\($0.acrossAnswer)|\($0.downAnswer)" })
        let entries = CleanRoomLexicon.shared.entries
            .filter { $0.answer.count == 4 && !$0.straightClue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .sorted { $0.answer < $1.answer }
        let grouped = Dictionary(grouping: entries, by: { String(Array($0.answer)[1...2]) })
        for token in grouped.keys.sorted() {
            let candidates = grouped[token] ?? []
            for firstIndex in candidates.indices {
                for secondIndex in candidates.indices where secondIndex > firstIndex {
                    let across = candidates[firstIndex]
                    let down = candidates[secondIndex]
                    let acrossLetters = Array(across.answer)
                    let downLetters = Array(down.answer)
                    let pairKey = "\(across.answer)|\(down.answer)"
                    guard acrossLetters[0] != downLetters[0], acrossLetters[3] != downLetters[3], seenPairs.insert(pairKey).inserted else { continue }
                    templates.append(RebusRelayTemplate(
                        acrossAnswer: across.answer,
                        acrossClue: across.straightClue,
                        downAnswer: down.answer,
                        downClue: down.straightClue,
                        token: token
                    ))
                    if templates.count == 100 { return templates }
                }
            }
        }
        return templates
    }

    @discardableResult
    public mutating func setCellValue(_ rawValue: String, at index: Int) -> Bool {
        guard !isComplete, solutionTokens.indices.contains(index), solutionTokens[index] != "#" else { return false }
        let trimmed = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        let value = trimmed.isEmpty ? "" : normalizedLetters(trimmed)
        guard let value, value.isEmpty || value.count == solutionTokens[index].count else { return false }
        rememberHistory()
        entries[index] = value
        notice = isComplete ? "Both crossing entries are correct. Puzzle solved!" : "Rebus relay updated. Keep checking both crossings."
        return true
    }

    @discardableResult
    public mutating func undo() -> Bool {
        guard let previous = history.popLast() else { return false }
        entries = previous
        notice = "Last square entry undone."
        return true
    }

    @discardableResult
    public mutating func revealOneCell() -> Bool {
        guard let index = solutionTokens.indices.first(where: { solutionTokens[$0] != "#" && entries[$0] != solutionTokens[$0] }) else { return false }
        return setCellValue(solutionTokens[index], at: index)
    }

    @discardableResult
    public mutating func checkIncorrectEntries() -> Int {
        var cleared = 0
        for index in solutionTokens.indices where solutionTokens[index] != "#" && !entries[index].isEmpty && entries[index] != solutionTokens[index] {
            rememberHistory()
            entries[index] = ""
            cleared += 1
        }
        notice = cleared == 0 ? "No incorrect squares found." : "Cleared \(cleared) incorrect square(s)."
        return cleared
    }

    public var grid: CognitiveCrosswordGrid {
        CognitiveCrosswordGrid(
            id: "rebus",
            title: "Shared Rebus Grid",
            rows: rows,
            columns: columns,
            cells: entries,
            blockedCells: [0, 2, 6, 8],
            rebusCells: [rebusIndex],
            rowClues: [acrossClue.prompt],
            columnClues: [downClue.prompt]
        )
    }

    private mutating func rememberHistory() {
        history.append(entries)
        if history.count > 30 { history.removeFirst() }
    }
}

public struct MetaKeyCrosswordState: Sendable {
    public let stage: Int
    public let challengeProfile: LexiconChallengeProfile
    public var realizedChallengeSignature: LexiconChallengeSignature { challengeProfile.targetSignature }
    public let themeClues: [CognitiveCrosswordClue]
    public let finalMetaPrompt: String
    public let finalMetaAnswer: String
    public private(set) var submittedAnswers: [String: String] = [:]
    public private(set) var didSolveMeta = false
    public private(set) var notice = "Solve the four theme entries to reveal their ordered key."
    private var history: [([String: String], Bool)] = []

    public var extractedKey: String? {
        guard themeClues.allSatisfy({ submittedAnswers[$0.id] == $0.answer }) else { return nil }
        let extracted = themeClues.compactMap(\.extractedCharacter)
        return extracted.count == themeClues.count ? String(extracted) : nil
    }

    public var isComplete: Bool { didSolveMeta && extractedKey == finalMetaAnswer }

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel,
        seed: UInt64,
        maxStages: Int = 10
    ) -> MetaKeyCrosswordState {
        let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: maxStages)
        let safeStage = profile.stage
        let templates: [[MetaKeyTemplateEntry]] = [
            [
                .init(beginnerPrompt: "A large bird known for keen eyesight", expertPrompt: "A keen-eyed raptor", answer: "EAGLE", extractionIndex: 1),
                .init(beginnerPrompt: "A vast body of salt water", expertPrompt: "The largest kind of saltwater body", answer: "OCEAN", extractionIndex: 2),
                .init(beginnerPrompt: "A small bell-like musical instrument", expertPrompt: "A small percussion instrument", answer: "CHIME", extractionIndex: 2),
                .init(beginnerPrompt: "A tiny fungal reproductive particle", expertPrompt: "Fungal reproductive cell", answer: "SPORE", extractionIndex: 3)
            ],
            [
                .init(beginnerPrompt: "A small tree with smooth gray bark", expertPrompt: "A tree with a three-letter name", answer: "ELM", extractionIndex: 1),
                .init(beginnerPrompt: "The place or view of an event", expertPrompt: "A view or setting", answer: "SCENE", extractionIndex: 2),
                .init(beginnerPrompt: "A hard covering around a nut or animal", expertPrompt: "Protective outer covering", answer: "SHELL", extractionIndex: 2),
                .init(beginnerPrompt: "A tiny unit that can grow into a fungus", expertPrompt: "Fungal reproductive unit", answer: "SPORE", extractionIndex: 3)
            ],
            [
                .init(beginnerPrompt: "A glowing piece from a fire", expertPrompt: "A small glowing fragment", answer: "EMBER", extractionIndex: 1),
                .init(beginnerPrompt: "A hanging piece of frozen water", expertPrompt: "A tapered frozen formation", answer: "ICICLE", extractionIndex: 2),
                .init(beginnerPrompt: "A sweet substance made by bees", expertPrompt: "A bee-produced sweetener", answer: "HONEY", extractionIndex: 1),
                .init(beginnerPrompt: "A hard material used in buildings", expertPrompt: "A durable mineral material", answer: "STONE", extractionIndex: 3)
            ],
            [
                .init(beginnerPrompt: "A period in history", expertPrompt: "A distinct historical era", answer: "EPOCH", extractionIndex: 1),
                .init(beginnerPrompt: "A nut from an oak tree", expertPrompt: "The fruit of an oak", answer: "ACORN", extractionIndex: 2),
                .init(beginnerPrompt: "A sweet substance made by bees", expertPrompt: "A bee-produced sweetener", answer: "HONEY", extractionIndex: 1),
                .init(beginnerPrompt: "A decorative head covering", expertPrompt: "A royal headpiece", answer: "CROWN", extractionIndex: 3)
            ],
            [
                .init(beginnerPrompt: "A large bird known for keen eyesight", expertPrompt: "A keen-eyed raptor", answer: "EAGLE", extractionIndex: 1),
                .init(beginnerPrompt: "The place or view of an event", expertPrompt: "A view or setting", answer: "SCENE", extractionIndex: 2),
                .init(beginnerPrompt: "A small stringed instrument", expertPrompt: "A plucked string instrument", answer: "HARP", extractionIndex: 1),
                .init(beginnerPrompt: "A fragrant flower", expertPrompt: "A thorned flowering shrub", answer: "ROSE", extractionIndex: 2)
            ],
            [
                .init(beginnerPrompt: "An older person", expertPrompt: "One advanced in years", answer: "ELDER", extractionIndex: 1),
                .init(beginnerPrompt: "A sour-tasting liquid", expertPrompt: "A corrosive compound in solution", answer: "ACID", extractionIndex: 2),
                .init(beginnerPrompt: "A long-eared hopping animal", expertPrompt: "A hare-like mammal", answer: "HARE", extractionIndex: 1),
                .init(beginnerPrompt: "A strong cord made from fibers", expertPrompt: "A length of twisted fiber", answer: "ROPE", extractionIndex: 2)
            ],
            [
                .init(beginnerPrompt: "The direction where the sun rises", expertPrompt: "A cardinal direction", answer: "EAST", extractionIndex: 1),
                .init(beginnerPrompt: "A smell or scent", expertPrompt: "A distinctive odor", answer: "SCENT", extractionIndex: 2),
                .init(beginnerPrompt: "Relating to people", expertPrompt: "Of or characteristic of humankind", answer: "HUMAN", extractionIndex: 1),
                .init(beginnerPrompt: "Water covering land after heavy rain", expertPrompt: "An overflowing of water", answer: "FLOOD", extractionIndex: 3)
            ],
            [
                .init(beginnerPrompt: "The same in amount or value", expertPrompt: "Identical in quantity or status", answer: "EQUAL", extractionIndex: 1),
                .init(beginnerPrompt: "Land along the edge of a sea", expertPrompt: "A stretch of land bordering the sea", answer: "COAST", extractionIndex: 1),
                .init(beginnerPrompt: "A place where eggs hatch", expertPrompt: "A sheltered place for young", answer: "HATCH", extractionIndex: 1),
                .init(beginnerPrompt: "A fragrant dried flower bud", expertPrompt: "A clove-scented spice", answer: "CLOVE", extractionIndex: 3)
            ],
            [
                .init(beginnerPrompt: "A board used by an artist", expertPrompt: "A wooden painting surface", answer: "EASEL", extractionIndex: 1),
                .init(beginnerPrompt: "To show contempt or disapproval", expertPrompt: "A scornful attitude", answer: "SCORN", extractionIndex: 2),
                .init(beginnerPrompt: "A small stringed instrument", expertPrompt: "A plucked string instrument", answer: "HARP", extractionIndex: 1),
                .init(beginnerPrompt: "A hard material used in buildings", expertPrompt: "A durable mineral material", answer: "STONE", extractionIndex: 3)
            ],
            [
                .init(beginnerPrompt: "A large duck-like water bird", expertPrompt: "A northern sea duck", answer: "EIDER", extractionIndex: 1),
                .init(beginnerPrompt: "A small savory baked roll", expertPrompt: "A round bread roll", answer: "SCONE", extractionIndex: 2),
                .init(beginnerPrompt: "A sheltered place for boats", expertPrompt: "A protected port", answer: "HARBOR", extractionIndex: 1),
                .init(beginnerPrompt: "A stretch of coast", expertPrompt: "A coastal strip", answer: "SHORE", extractionIndex: 3)
            ]
        ]
        let templateIndex = ((safeStage - 1) + Int(seed % UInt64(templates.count))) % templates.count
        let clues = templates[templateIndex].enumerated().map { index, item in
            CognitiveCrosswordClue(
                id: "theme_\(index + 1)",
                prompt: difficulty == .expert || profile.normalizedStageProgress >= 0.5
                    ? item.expertPrompt
                    : item.beginnerPrompt,
                answer: item.answer,
                extractionIndex: item.extractionIndex
            )
        }
        return MetaKeyCrosswordState(
            stage: safeStage,
            challengeProfile: profile,
            themeClues: clues,
            finalMetaPrompt: "A sound that returns after reflecting from a surface",
            finalMetaAnswer: "ECHO"
        )
    }

    @discardableResult
    public mutating func submitThemeAnswer(_ rawAnswer: String, for clueID: String) -> Bool {
        guard !isComplete, let clue = themeClues.first(where: { $0.id == clueID }), let answer = normalizedLetters(rawAnswer) else { return false }
        guard answer == clue.answer else {
            notice = "That entry does not fit this clue yet."
            return false
        }
        rememberHistory()
        submittedAnswers[clueID] = answer
        notice = extractedKey.map { "Theme entries solved. Your ordered key is \($0)." } ?? "Correct. Solve the remaining theme entries."
        return true
    }

    @discardableResult
    public mutating func submitMetaAnswer(_ rawAnswer: String) -> Bool {
        guard !isComplete, extractedKey == finalMetaAnswer, let answer = normalizedLetters(rawAnswer) else {
            notice = "Solve all four source entries before entering the final answer."
            return false
        }
        guard answer == finalMetaAnswer else {
            notice = "The final answer does not match the extracted key."
            return false
        }
        rememberHistory()
        didSolveMeta = true
        notice = "Meta-Key complete! Puzzle solved."
        return true
    }

    @discardableResult
    public mutating func undo() -> Bool {
        guard let previous = history.popLast() else { return false }
        submittedAnswers = previous.0
        didSolveMeta = previous.1
        notice = "Last answer undone."
        return true
    }

    @discardableResult
    public mutating func revealHint() -> Bool {
        guard let clue = themeClues.first(where: { submittedAnswers[$0.id] != $0.answer }) else { return false }
        return submitThemeAnswer(clue.answer, for: clue.id)
    }

    private mutating func rememberHistory() {
        history.append((submittedAnswers, didSolveMeta))
        if history.count > 30 { history.removeFirst() }
    }
}

public struct TwinGridInterlockState: Sendable {
    public let stage: Int
    public let challengeProfile: LexiconChallengeProfile
    public var realizedChallengeSignature: LexiconChallengeSignature { challengeProfile.targetSignature }
    public let solutions: [[String]]
    public let bridgeRows: Set<Int> = [1, 2]
    public private(set) var entries: [[[String]]]
    public private(set) var notice = "Solve either grid; paired bridge rows mirror letters across both boards."
    private var history: [[[[String]]]] = []

    public var isComplete: Bool {
        guard solutions.count == entries.count else { return false }
        return solutions.indices.allSatisfy { board in
            solutions[board].indices.allSatisfy { row in entries[board][row].joined() == solutions[board][row] }
        }
    }

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel,
        seed: UInt64,
        maxStages: Int = 10
    ) -> TwinGridInterlockState {
        let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: maxStages)
        let safeStage = profile.stage
        let first = [["BALL", "AREA", "LEAD", "LADY"], ["WALL", "AREA", "LEAD", "LADY"]]
        let second = [["HARD", "AREA", "REAR", "DARE"], ["WARD", "AREA", "REAR", "DARE"]]
        let solutions = ((safeStage - 1 + Int(seed & 1)) % 2 == 0) ? first : second
        var entries = Array(repeating: Array(repeating: Array(repeating: "", count: 4), count: 4), count: 2)
        let basePrefillCount = difficulty == .beginner ? 6 : (difficulty == .intermediate ? 3 : 0)
        let prefillCount = max(0, basePrefillCount - Int((profile.normalizedStageProgress * Double(basePrefillCount)).rounded()))
        let prefillCells = [(0, 0), (1, 0), (2, 0), (3, 3), (0, 1), (3, 2)]
        for board in 0..<2 {
            for (row, column) in prefillCells.prefix(prefillCount) {
                entries[board][row][column] = String(Array(solutions[board][row])[column])
            }
        }
        return TwinGridInterlockState(stage: safeStage, challengeProfile: profile, solutions: solutions, entries: entries)
    }

    @discardableResult
    public mutating func setCellValue(_ rawValue: String, board: Int, row: Int, column: Int) -> Bool {
        guard !isComplete, entries.indices.contains(board), entries[board].indices.contains(row), entries[board][row].indices.contains(column) else { return false }
        let trimmed = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        let value = trimmed.isEmpty ? "" : normalizedLetters(trimmed)
        guard let value, value.isEmpty || value.count == 1 else { return false }
        rememberHistory()
        entries[board][row][column] = value
        if bridgeRows.contains(row) {
            entries[1 - board][row][column] = value
        }
        notice = isComplete ? "Both interlocked grids are complete! Puzzle solved." : "Grid updated; bridge entries stay synchronized."
        return true
    }

    @discardableResult
    public mutating func undo() -> Bool {
        guard let previous = history.popLast() else { return false }
        entries = previous
        notice = "Last grid entry undone on both boards."
        return true
    }

    @discardableResult
    public mutating func revealOneCell() -> Bool {
        for board in solutions.indices {
            for row in solutions[board].indices {
                for (column, character) in solutions[board][row].enumerated() where entries[board][row][column] != String(character) {
                    return setCellValue(String(character), board: board, row: row, column: column)
                }
            }
        }
        return false
    }

    public var grids: [CognitiveCrosswordGrid] {
        solutions.indices.map { board in
            let clueWords = charsByWord(for: board)
            return CognitiveCrosswordGrid(
                id: "twin_\(board + 1)",
                title: "Grid \(board + 1)",
                rows: 4,
                columns: 4,
                cells: entries[board].flatMap { $0 },
                rowClues: clueWords,
                columnClues: clueWords
            )
        }
    }

    public func clueText(for answer: String) -> String { wordClue(for: answer) }

    private func charsByWord(for board: Int) -> [String] { solutions[board].map(wordClue) }

    private mutating func rememberHistory() {
        history.append(entries)
        if history.count > 30 { history.removeFirst() }
    }
}

public struct WordSquareCrossState: Sendable {
    public let stage: Int
    public let challengeProfile: LexiconChallengeProfile
    public var realizedChallengeSignature: LexiconChallengeSignature { challengeProfile.targetSignature }
    public let solutionRows: [String]
    public let rowClues: [String]
    public let columnClues: [String]
    public private(set) var entries: [[String]]
    public private(set) var notice = "Every row and column must match its clue."
    private var history: [[[String]]] = []

    public var columnAnswers: [String] {
        guard entries.count == solutionRows.count, entries.allSatisfy({ $0.count == solutionRows.count }) else { return [] }
        return (0..<solutionRows.count).map { column in entries.map { $0[column] }.joined() }
    }

    public var isComplete: Bool {
        entries.map { $0.joined() } == solutionRows && columnAnswers == solutionRows
    }

    public var hasUniqueSolution: Bool {
        let candidates: Set<String> = ["BALL", "WALL", "AREA", "LEAD", "LADY", "HARD", "WARD", "REAR", "DARE"]
        return Self.solutionCount(rowAnswerSets: solutionRows.map { [$0] }, candidates: candidates) == 1
    }

    public static func solutionCount(rowAnswerSets: [[String]], candidates: Set<String>) -> Int {
        let dimension = rowAnswerSets.count
        guard dimension > 0,
              rowAnswerSets.allSatisfy({ !$0.isEmpty && $0.allSatisfy { $0.count == dimension } }),
              candidates.allSatisfy({ $0.count == dimension }) else { return 0 }
        var solutionCount = 0

        func search(_ rows: [String]) {
            guard solutionCount < 2 else { return }
            if rows.count == dimension {
                let columns = (0..<dimension).map { column in
                    rows.map { row in String(row[row.index(row.startIndex, offsetBy: column)]) }.joined()
                }
                if columns == rows { solutionCount += 1 }
                return
            }
            for word in rowAnswerSets[rows.count].sorted() where candidates.contains(word) {
                let partialRows = rows + [word]
                let prefixesFit = (0..<dimension).allSatisfy { column in
                    let prefix = partialRows.map { row in String(row[row.index(row.startIndex, offsetBy: column)]) }.joined()
                    return candidates.contains { $0.hasPrefix(prefix) }
                }
                if prefixesFit { search(partialRows) }
            }
        }

        search([])
        return solutionCount
    }

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel,
        seed: UInt64,
        maxStages: Int = 10
    ) -> WordSquareCrossState {
        let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: maxStages)
        let safeStage = profile.stage
        let templates = [
            ["BALL", "AREA", "LEAD", "LADY"],
            ["WALL", "AREA", "LEAD", "LADY"],
            ["HARD", "AREA", "REAR", "DARE"],
            ["WARD", "AREA", "REAR", "DARE"]
        ]
        let templateIndex = ((safeStage - 1) + Int(seed % UInt64(templates.count))) % templates.count
        let solutions = templates[templateIndex]
        var entries = Array(repeating: Array(repeating: "", count: 4), count: 4)
        let basePrefillCount = difficulty == .beginner ? 4 : (difficulty == .intermediate ? 2 : 0)
        let prefillCount = max(0, basePrefillCount - Int((profile.normalizedStageProgress * Double(basePrefillCount)).rounded()))
        for index in 0..<prefillCount {
            entries[index][index] = String(solutions[index][solutions[index].index(solutions[index].startIndex, offsetBy: index)])
        }
        return WordSquareCrossState(
            stage: safeStage,
            challengeProfile: profile,
            solutionRows: solutions,
            rowClues: solutions.map(wordClue),
            columnClues: solutions.map(wordClue),
            entries: entries
        )
    }

    @discardableResult
    public mutating func setCellValue(_ rawValue: String, row: Int, column: Int) -> Bool {
        guard !isComplete, entries.indices.contains(row), entries[row].indices.contains(column) else { return false }
        let trimmed = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        let value = trimmed.isEmpty ? "" : normalizedLetters(trimmed)
        guard let value, value.isEmpty || value.count == 1 else { return false }
        rememberHistory()
        entries[row][column] = value
        notice = isComplete ? "Every row and column matches. Puzzle solved!" : "Square updated; check both directions."
        return true
    }

    @discardableResult
    public mutating func undo() -> Bool {
        guard let previous = history.popLast() else { return false }
        entries = previous
        notice = "Last square entry undone."
        return true
    }

    @discardableResult
    public mutating func revealOneCell() -> Bool {
        for row in solutionRows.indices {
            for (column, character) in solutionRows[row].enumerated() where entries[row][column] != String(character) {
                return setCellValue(String(character), row: row, column: column)
            }
        }
        return false
    }

    @discardableResult
    public mutating func checkIncorrectEntries() -> Int {
        var cleared = 0
        for row in solutionRows.indices {
            for (column, character) in solutionRows[row].enumerated() where !entries[row][column].isEmpty && entries[row][column] != String(character) {
                rememberHistory()
                entries[row][column] = ""
                cleared += 1
            }
        }
        notice = cleared == 0 ? "No incorrect squares found." : "Cleared \(cleared) incorrect square(s)."
        return cleared
    }

    public var grid: CognitiveCrosswordGrid {
        CognitiveCrosswordGrid(
            id: "word_square",
            title: "Word Square",
            rows: 4,
            columns: 4,
            cells: entries.flatMap { $0 },
            rowClues: rowClues,
            columnClues: columnClues
        )
    }

    private mutating func rememberHistory() {
        history.append(entries)
        if history.count > 30 { history.removeFirst() }
    }
}

public enum CognitiveWordChange: String, Sendable {
    case insert
    case delete
    case substitute
}

public struct CognitiveWordTransition: Sendable {
    public let from: String
    public let to: String
    public let change: CognitiveWordChange

    public var isValid: Bool {
        let source = Array(from)
        let target = Array(to)
        switch change {
        case .insert:
            return target.count == source.count + 1 && Self.removingOneCharacter(from: target, equals: source)
        case .delete:
            return source.count == target.count + 1 && Self.removingOneCharacter(from: source, equals: target)
        case .substitute:
            return source.count == target.count && zip(source, target).filter { $0 != $1 }.count == 1
        }
    }

    private static func removingOneCharacter(from longer: [Character], equals shorter: [Character]) -> Bool {
        var shortIndex = 0
        var skipped = false
        for character in longer {
            if shortIndex < shorter.count && character == shorter[shortIndex] {
                shortIndex += 1
            } else if skipped {
                return false
            } else {
                skipped = true
            }
        }
        return shortIndex == shorter.count
    }
}

public struct ChainLinkCrosswordState: Sendable {
    public let stage: Int
    public let challengeProfile: LexiconChallengeProfile
    public var realizedChallengeSignature: LexiconChallengeSignature { challengeProfile.targetSignature }
    public let themeClues: [CognitiveCrosswordClue]
    public let crossingClues: [CognitiveCrosswordClue]
    public let transitions: [CognitiveWordTransition]
    private let crossingPairs: [[String]]
    public private(set) var submittedAnswers: [String: String] = [:]
    public private(set) var notice = "Solve the linked entries and their crossing fragments."
    private var history: [[String: String]] = []

    public var isComplete: Bool {
        let clues = themeClues + crossingClues
        guard clues.allSatisfy({ submittedAnswers[$0.id] == $0.answer }), transitions.allSatisfy(\.isValid) else { return false }
        return crossingClues.indices.allSatisfy { index in
            guard crossingPairs.indices.contains(index), crossingPairs[index].count == 2,
                  let left = themeClues.first(where: { $0.id == crossingPairs[index][0] }),
                  let right = themeClues.first(where: { $0.id == crossingPairs[index][1] }) else { return false }
            let fragment = crossingClues[index].answer
            return left.answer.contains(fragment) && right.answer.contains(fragment)
        }
    }

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel,
        seed: UInt64,
        maxStages: Int = 10
    ) -> ChainLinkCrosswordState {
        let profile = LexiconChallengeProfile.make(stage: stage, difficulty: difficulty, maxStages: maxStages)
        let safeStage = profile.stage
        let templates: [ChainLinkTemplate] = [
            .init(
                theme: [("Look after someone", "Attend to; provide for", "CARE"), ("A two-wheeled vehicle", "Two-wheeled carrier", "CART"), ("Creative expression", "Artistic expression", "ART")],
                crossings: [("A road vehicle", "CAR"), ("A form of creative expression", "ART")],
                changes: [.substitute, .delete]
            ),
            .init(
                theme: [("A bright point in the night sky", "A distant sun", "STAR"), ("To begin something", "Commence", "START"), ("A small pie with an open top", "A small open pastry", "TART")],
                crossings: [("Sticky black material once used on roads", "TAR"), ("A small open pastry", "TART")],
                changes: [.insert, .delete]
            ),
            .init(
                theme: [("Having a low temperature", "Not warm", "COLD"), ("A valuable yellow metal", "A precious yellow metal", "GOLD"), ("No longer new", "Old-fashioned or aged", "OLD")],
                crossings: [("No longer new", "OLD"), ("Aged; not recent", "OLD")],
                changes: [.substitute, .delete]
            ),
            .init(
                theme: [("A long garment worn around the neck", "A neck wrap", "SCARF"), ("To frighten someone", "Cause alarm", "SCARE"), ("Look after someone", "Attend to; provide for", "CARE")],
                crossings: [("A mark left by a healed wound", "SCAR"), ("Look after someone", "CARE")],
                changes: [.substitute, .delete]
            ),
            .init(
                theme: [("To frighten someone", "Cause alarm", "SCARE"), ("To divide or distribute", "Share something with others", "SHARE"), ("A long-eared hopping animal", "A hare-like mammal", "HARE")],
                crossings: [("They ___ present", "ARE"), ("A long-eared hopping animal", "HARE")],
                changes: [.substitute, .delete]
            ),
            .init(
                theme: [("A flying vehicle with wings", "An aircraft", "PLANE"), ("More than one plan", "A set of proposals", "PLANS"), ("A scheme or intention", "A method or design", "PLAN")],
                crossings: [("A scheme or intention", "PLAN"), ("A method or design", "PLAN")],
                changes: [.substitute, .delete]
            ),
            .init(
                theme: [("A vital organ that pumps blood", "The body's blood-pumping organ", "HEART"), ("Understood or learned", "Recognized as true", "HEARD"), ("To perceive sound", "Listen", "HEAR")],
                crossings: [("To perceive sound", "HEAR"), ("Listen", "HEAR")],
                changes: [.substitute, .delete]
            ),
            .init(
                theme: [("To begin something", "Commence", "START"), ("Clever or intelligent", "Quick-witted", "SMART"), ("A place where goods are sold", "A market stall", "MART")],
                crossings: [("A work of creativity", "ART"), ("A place where goods are sold", "MART")],
                changes: [.substitute, .delete]
            ),
            .init(
                theme: [("Bare; uncovered", "Without covering", "BARE"), ("A tree's outer covering", "Outer covering of a tree", "BARK"), ("A large vessel from a biblical story", "Noah's vessel", "ARK")],
                crossings: [("A place that serves drinks", "BAR"), ("A large vessel from a biblical story", "ARK")],
                changes: [.substitute, .delete]
            ),
            .init(
                theme: [("To dispatch", "Send away", "SEND"), ("To curve or flex", "Bend out of shape", "BEND"), ("The final part or boundary", "An extremity", "END")],
                crossings: [("The final part or boundary", "END"), ("An extremity", "END")],
                changes: [.substitute, .delete]
            )
        ]
        let templateIndex = ((safeStage - 1) + Int(seed % UInt64(templates.count))) % templates.count
        let template = templates[templateIndex]
        let theme = template.theme.enumerated().map { index, clue in
            CognitiveCrosswordClue(
                id: "theme_\(index + 1)",
                prompt: difficulty == .expert || profile.normalizedStageProgress >= 0.5
                    ? clue.expertPrompt
                    : clue.beginnerPrompt,
                answer: clue.answer
            )
        }
        let crossing = template.crossings.enumerated().map { index, clue in
            CognitiveCrosswordClue(id: "crossing_\(index + 1)", prompt: clue.prompt, answer: clue.answer)
        }
        let pairs = [["theme_1", "theme_2"], ["theme_2", "theme_3"]]
        let transitions = zip(theme, theme.dropFirst()).enumerated().map { index, pair in
            CognitiveWordTransition(from: pair.0.answer, to: pair.1.answer, change: template.changes[index])
        }
        return ChainLinkCrosswordState(
            stage: safeStage,
            challengeProfile: profile,
            themeClues: theme,
            crossingClues: crossing,
            transitions: transitions,
            crossingPairs: pairs
        )
    }

    @discardableResult
    public mutating func submitAnswer(_ rawAnswer: String, for clueID: String) -> Bool {
        guard !isComplete,
              let clue = (themeClues + crossingClues).first(where: { $0.id == clueID }),
              let answer = normalizedLetters(rawAnswer) else { return false }
        guard answer == clue.answer else {
            notice = "That word does not match this clue or crossing."
            return false
        }
        rememberHistory()
        submittedAnswers[clueID] = answer
        notice = isComplete ? "Every crossing and word link is correct. Puzzle solved!" : "Correct entry. Check its neighboring word link."
        return true
    }

    @discardableResult
    public mutating func undo() -> Bool {
        guard let previous = history.popLast() else { return false }
        submittedAnswers = previous
        notice = "Last linked entry undone."
        return true
    }

    @discardableResult
    public mutating func revealHint() -> Bool {
        guard let clue = (themeClues + crossingClues).first(where: { submittedAnswers[$0.id] != $0.answer }) else { return false }
        return submitAnswer(clue.answer, for: clue.id)
    }

    private mutating func rememberHistory() {
        history.append(submittedAnswers)
        if history.count > 30 { history.removeFirst() }
    }
}

private func normalizedLetters(_ rawValue: String) -> String? {
    let value = rawValue.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
    guard !value.isEmpty, value.unicodeScalars.allSatisfy({ (65...90).contains(Int($0.value)) }) else { return nil }
    return value
}

private func wordClue(for answer: String) -> String {
    switch answer {
    case "BALL": "A round object used in many games"
    case "WALL": "An upright barrier that encloses or divides"
    case "HARD": "Firm; not soft"
    case "WARD": "A district or a person under protection"
    case "AREA": "A region or extent of space"
    case "LEAD": "To guide; also a heavy metal"
    case "LADY": "A woman, especially one treated with respect"
    case "REAR": "The back part of something"
    case "DARE": "To challenge someone to do something"
    default: "A clued word of \(answer.count) letters"
    }
}
