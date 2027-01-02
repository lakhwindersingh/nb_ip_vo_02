import SwiftUI
import LexiconKit

private enum CognitiveCrosswordInput: Hashable {
    case gridLetter
    case rebus
    case answer(String)
    case finalMeta
}

public struct CognitiveCrosswordSuiteGameView: View {
    public let entry: LexiconGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    @State private var difficulty: LexiconDifficultyLevel
    @State private var rebusPuzzle: RebusRelayCrosswordState
    @State private var metaPuzzle: MetaKeyCrosswordState
    @State private var twinPuzzle: TwinGridInterlockState
    @State private var wordSquarePuzzle: WordSquareCrossState
    @State private var chainPuzzle: ChainLinkCrosswordState
    @State private var generationSeed: UInt64
    @State private var selectedBoard = 0
    @State private var selectedCell = 4
    @State private var letterInput = ""
    @FocusState private var focusedInput: CognitiveCrosswordInput?
    @State private var answerDrafts: [String: String] = [:]
    @State private var finalMetaDraft = ""
    @State private var rebusDraft = ""
    @State private var transientNotice: String?
    @State private var startDate = Date()
    @State private var completionGate = CognitiveCrosswordCompletionGate()
    @State private var showRules = false
    @State private var completionSummary: LexiconStageCompletionSummary?
    @State private var showCompletionBanner = false
    @State private var bannerPulse = false
    @State private var advanceTask: Task<Void, Never>?

    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("lexicon_theme") private var themeRaw = LexiconBoardTheme.editorialIvory.rawValue
    private var theme: LexiconBoardTheme { LexiconBoardTheme(rawValue: themeRaw) ?? .editorialIvory }
    private var variant: CognitiveCrosswordVariant { CognitiveCrosswordVariant(rawValue: entry.id) ?? .rebusRelay }

    public init(
        entry: LexiconGameEntry,
        initialStage: Int = 1,
        difficulty: LexiconDifficultyLevel = .intermediate,
        onResult: @escaping (Int, Bool, Int) -> Void
    ) {
        self.entry = entry
        self.initialStage = initialStage
        self.onResult = onResult
        let seed = UInt64.random(in: 1...UInt64.max)
        let stage = min(max(initialStage, 1), entry.maxStages)
        _difficulty = State(initialValue: difficulty)
        _generationSeed = State(initialValue: seed)
        _rebusPuzzle = State(initialValue: .make(stage: stage, difficulty: difficulty, seed: seed, maxStages: entry.maxStages))
        _metaPuzzle = State(initialValue: .make(stage: stage, difficulty: difficulty, seed: seed, maxStages: entry.maxStages))
        _twinPuzzle = State(initialValue: .make(stage: stage, difficulty: difficulty, seed: seed, maxStages: entry.maxStages))
        _wordSquarePuzzle = State(initialValue: .make(stage: stage, difficulty: difficulty, seed: seed, maxStages: entry.maxStages))
        _chainPuzzle = State(initialValue: .make(stage: stage, difficulty: difficulty, seed: seed, maxStages: entry.maxStages))
    }

    private var currentStage: Int {
        switch variant {
        case .rebusRelay: rebusPuzzle.stage
        case .metaKey: metaPuzzle.stage
        case .twinGridInterlock: twinPuzzle.stage
        case .wordSquare: wordSquarePuzzle.stage
        case .chainLink: chainPuzzle.stage
        }
    }

    private var isComplete: Bool {
        switch variant {
        case .rebusRelay: rebusPuzzle.isComplete
        case .metaKey: metaPuzzle.isComplete
        case .twinGridInterlock: twinPuzzle.isComplete
        case .wordSquare: wordSquarePuzzle.isComplete
        case .chainLink: chainPuzzle.isComplete
        }
    }

    private var statusText: String {
        if isComplete { return "Solved! The puzzle's crossing rules are verified." }
        if let transientNotice { return transientNotice }
        return switch variant {
        case .rebusRelay: rebusPuzzle.notice
        case .metaKey: metaPuzzle.notice
        case .twinGridInterlock: twinPuzzle.notice
        case .wordSquare: wordSquarePuzzle.notice
        case .chainLink: chainPuzzle.notice
        }
    }

    private var usesGridKeyboard: Bool {
        variant == .rebusRelay || variant == .twinGridInterlock || variant == .wordSquare
    }

    public var body: some View {
        ZStack(alignment: .top) {
        ScrollView {
            VStack(spacing: 12) {
                LexiconGameplayHUD(
                    title: entry.name,
                    stage: currentStage,
                    maxStages: entry.maxStages,
                    status: statusText,
                    difficulty: $difficulty,
                    topic: nil,
                    onPrevStage: { reload(stage: max(1, currentStage - 1)) },
                    onNextStage: { reload(stage: min(entry.maxStages, currentStage + 1)) },
                    onNew: { reload(stage: currentStage) },
                    onUndo: undoPuzzle,
                    onCheck: checkPuzzle,
                    onHint: revealHint,
                    onSpeak: { LexiconAppleAICoach.shared.speak(statusText) },
                    onGuide: { showRules = true }
                )
                .onChange(of: difficulty) { _, _ in reload(stage: currentStage) }

                puzzleContent
                    .padding(.horizontal)

                if usesGridKeyboard {
                    if variant == .rebusRelay && selectedCell == rebusPuzzle.rebusIndex {
                        rebusInput
                    } else {
                        HStack(spacing: 8) {
                            TextField("Type a letter", text: $letterInput)
                                #if os(iOS)
                                .textInputAutocapitalization(.characters)
                                .autocorrectionDisabled()
                                .keyboardType(.asciiCapable)
                                #endif
                                .font(.title3.bold().monospaced())
                                .textFieldStyle(.roundedBorder)
                                .focused($focusedInput, equals: .gridLetter)
                                .contentShape(Rectangle())
                                .onTapGesture { focusedInput = .gridLetter }
                                .disabled(isComplete)
                                .accessibilityLabel("Enter a letter for the selected square")
                                .accessibilityHint("Uses the standard Apple keyboard.")
                                .onChange(of: letterInput) { _, value in handleNativeLetterInput(value) }

                            Button {
                                clearSelectedCell()
                            } label: {
                                Label("Delete", systemImage: "delete.left.fill")
                            }
                            .buttonStyle(LexiconSecondaryButtonStyle(tint: LexiconDesignTokens.accentHazard))
                            .disabled(isComplete)
                        }
                        .padding(.horizontal, 4)
                    }
                }
            }
            .padding(.vertical)
        }
        .allowsHitTesting(!showCompletionBanner)
        if showCompletionBanner, let completionSummary {
            LexiconStageCompletionBanner(summary: completionSummary, isPulsing: bannerPulse) {
                advanceFromBanner()
            }
            .padding(.top, 12)
            .zIndex(2)
            .transition(.move(edge: .top).combined(with: .opacity))
        }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.82), value: showCompletionBanner)
        .sheet(isPresented: $showRules) { LexiconRulesGuideSheet(entry: entry) }
        .onChange(of: isComplete) { _, solved in
            if solved { reportCompletion() }
        }
        .onDisappear {
            advanceTask?.cancel()
            advanceTask = nil
        }
    }

    @ViewBuilder
    private var puzzleContent: some View {
        switch variant {
        case .rebusRelay:
            adaptiveGridLayout([rebusPuzzle.grid])
        case .metaKey:
            metaKeyPanel
        case .twinGridInterlock:
            adaptiveGridLayout(twinPuzzle.grids)
        case .wordSquare:
            adaptiveGridLayout([wordSquarePuzzle.grid])
        case .chainLink:
            chainLinkPanel
        }
    }

    @ViewBuilder
    private func adaptiveGridLayout(_ grids: [CognitiveCrosswordGrid]) -> some View {
        if variant == .twinGridInterlock, sizeClass == .regular {
            HStack(alignment: .top, spacing: 16) {
                ForEach(Array(grids.enumerated()), id: \.element.id) { index, grid in
                    gridCard(grid, boardIndex: index)
                        .frame(maxWidth: 420)
                }
            }
            .frame(maxWidth: 900)
        } else if let grid = grids.first, sizeClass == .regular {
            HStack(alignment: .top, spacing: 18) {
                gridCard(grid, boardIndex: 0)
                    .frame(maxWidth: 440)
                gridCluesPanel(grid)
                    .frame(maxWidth: 400)
            }
            .frame(maxWidth: 900)
        } else {
            VStack(spacing: 12) {
                ForEach(Array(grids.enumerated()), id: \.element.id) { index, grid in
                    gridCard(grid, boardIndex: index)
                }
                if grids.count == 1, let grid = grids.first {
                    gridCluesPanel(grid)
                }
            }
        }
    }

    private func gridCard(_ grid: CognitiveCrosswordGrid, boardIndex: Int) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(grid.title, systemImage: variant == .twinGridInterlock ? "square.grid.2x2" : "square.grid.3x3")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: grid.columns), spacing: 4) {
                ForEach(0..<(grid.rows * grid.columns), id: \.self) { index in
                    let isBlocked = grid.blockedCells.contains(index)
                    let isSelected = selectedBoard == boardIndex && selectedCell == index
                    let isRebus = grid.rebusCells.contains(index)
                    let value = grid.cells.indices.contains(index) ? grid.cells[index] : ""
                    Button {
                        selectedBoard = boardIndex
                        selectedCell = index
                        transientNotice = nil
                        let nextFocus: CognitiveCrosswordInput = (variant == .rebusRelay && isRebus) ? .rebus : .gridLetter
                        DispatchQueue.main.async {
                            focusedInput = nextFocus
                        }
                    } label: {
                        ZStack(alignment: .topTrailing) {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(cellFill(isBlocked: isBlocked, isSelected: isSelected, isRebus: isRebus))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .strokeBorder(isSelected ? LexiconDesignTokens.accentGold : Color.primary.opacity(isBlocked ? 0.10 : 0.28), lineWidth: isSelected ? 3 : 1)
                                }
                            if !isBlocked {
                                Text(value.isEmpty ? " " : value)
                                    .font(value.count > 1 ? .caption.bold() : .title3.bold())
                                    .minimumScaleFactor(0.65)
                                    .lineLimit(1)
                                    .foregroundStyle(isSelected ? Color.white : Color.primary)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                if isRebus {
                                    Text("R")
                                        .font(.system(size: 9, weight: .black, design: .rounded))
                                        .foregroundStyle(isSelected ? .white : LexiconDesignTokens.accentGold)
                                        .padding(3)
                                }
                            }
                        }
                        .frame(minWidth: 48, minHeight: 48)
                        .aspectRatio(1, contentMode: .fit)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(isBlocked || isComplete)
                    .accessibilityLabel(cellAccessibilityLabel(grid: grid, index: index, boardIndex: boardIndex, value: value, isBlocked: isBlocked, isRebus: isRebus))
                    .accessibilityHint(isBlocked ? "Blocked square." : isRebus ? "Enter the shared multi-letter rebus token." : "Select this crossword square to enter a letter.")
                    .accessibilityIdentifier("cognitive_\(grid.id)_cell_\(index)")
                }
            }
            .padding(10)
            .background {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(theme.boardSurface(isDark: colorScheme == .dark).opacity(0.72))
                    .overlay {
                        LexiconBoardBackdrop(theme: theme)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .opacity(colorScheme == .dark ? 0.22 : 0.30)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            if variant == .twinGridInterlock {
                Text("Paired bridge rows mirror letters between the two grids.")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                gridCluesPanel(grid)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.secondary.opacity(0.07)))
    }

    private func gridCluesPanel(_ grid: CognitiveCrosswordGrid) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            clueList(title: "Across", clues: grid.rowClues)
            clueList(title: "Down", clues: grid.columnClues)
            if variant == .twinGridInterlock {
                Label("Bridge rows: 2 and 3", systemImage: "point.3.connected.trianglepath.dotted")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(LexiconDesignTokens.accentGold)
                    .accessibilityLabel("Bridge rows two and three are shared between the twin grids.")
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color.secondary.opacity(0.08)))
    }

    private func clueList(title: String, clues: [String]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.subheadline.bold())
            ForEach(Array(clues.enumerated()), id: \.offset) { index, clue in
                Text("\(index + 1). \(clue)")
                    .font(.body)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityLabel("\(title), \(index + 1): \(clue)")
            }
        }
    }

    private var rebusInput: some View {
        HStack(spacing: 10) {
            TextField("Shared rebus", text: $rebusDraft)
                #if os(iOS)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .keyboardType(.asciiCapable)
                #endif
                .font(.title3.bold().monospaced())
                .padding(.horizontal, 12)
                .frame(minHeight: LexiconDesignTokens.minTapTarget)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color.secondary.opacity(0.12)))
                .focused($focusedInput, equals: .rebus)
                .contentShape(Rectangle())
                .onTapGesture { focusedInput = .rebus }
                .accessibilityLabel("Rebus token input")
                .accessibilityHint("Enter the exact shared two-letter sequence for the marked square.")
                .submitLabel(.done)
                .onSubmit(setRebusToken)
            Button("Set Rebus", action: setRebusToken)
                .buttonStyle(LexiconPrimaryButtonStyle(tint: LexiconDesignTokens.accentEmerald))
        }
        .padding(.horizontal)
    }

    private var metaKeyPanel: some View {
        let extractedKeyText = metaPuzzle.extractedKey.map { String($0) } ?? "_ _ _ _"
        return VStack(alignment: .leading, spacing: 12) {
            Text("Theme Entries")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            ForEach(metaPuzzle.themeClues) { clue in
                answerEntryRow(clue, submittedAnswer: metaPuzzle.submittedAnswers[clue.id]) { answer in
                    let accepted = metaPuzzle.submitThemeAnswer(answer, for: clue.id)
                    handleAnswerSubmission(accepted, clueID: clue.id, answer: answer, notice: metaPuzzle.notice)
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("Extracted Key: \(extractedKeyText)")
                    .font(.headline.monospaced())
                    .accessibilityLabel(metaPuzzle.extractedKey.map { "Extracted key: \($0)" } ?? "Extracted key: four letters hidden")
                Text(metaPuzzle.finalMetaPrompt)
                    .font(.body)
                HStack {
                    TextField("Final answer", text: $finalMetaDraft)
                        #if os(iOS)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .keyboardType(.asciiCapable)
                        #endif
                        .font(.title3.bold().monospaced())
                        .padding(.horizontal, 12)
                        .frame(minHeight: LexiconDesignTokens.minTapTarget)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.secondary.opacity(0.12)))
                        .focused($focusedInput, equals: .finalMeta)
                        .contentShape(Rectangle())
                        .onTapGesture { focusedInput = .finalMeta }
                        .disabled(metaPuzzle.extractedKey == nil || metaPuzzle.isComplete)
                        .accessibilityLabel("Final meta answer")
                        .accessibilityHint(metaPuzzle.extractedKey == nil ? "Solve all theme entries to unlock this answer field." : "Enter the answer to the final meta clue.")
                        .submitLabel(.done)
                        .onSubmit(submitFinalMetaAnswer)
                    Button("Solve Meta") {
                        submitFinalMetaAnswer()
                    }
                    .buttonStyle(LexiconPrimaryButtonStyle(tint: LexiconDesignTokens.accentGold))
                    .disabled(metaPuzzle.extractedKey == nil || metaPuzzle.isComplete)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 14).fill(LexiconDesignTokens.accentGold.opacity(0.12)))
        }
        .padding(14)
        .frame(maxWidth: 820, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.secondary.opacity(0.07)))
    }

    private var chainLinkPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Linked Theme Entries")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            ForEach(Array(chainPuzzle.transitions.enumerated()), id: \.offset) { index, transition in
                Label("Entry \(index + 1) → \(index + 2): \(transition.change.rawValue) one letter", systemImage: transition.isValid ? "arrow.left.arrow.right" : "exclamationmark.triangle")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(LexiconDesignTokens.accentBrandLight)
                    .accessibilityLabel("Between theme entries \(index + 1) and \(index + 2), \(transition.change.rawValue) exactly one letter.")
            }
            ForEach(chainPuzzle.themeClues) { clue in
                answerEntryRow(clue, submittedAnswer: chainPuzzle.submittedAnswers[clue.id]) { answer in
                    let accepted = chainPuzzle.submitAnswer(answer, for: clue.id)
                    handleAnswerSubmission(accepted, clueID: clue.id, answer: answer, notice: chainPuzzle.notice)
                }
            }
            Divider()
            Text("Crossing Clues")
                .font(.subheadline.bold())
            ForEach(chainPuzzle.crossingClues) { clue in
                answerEntryRow(clue, submittedAnswer: chainPuzzle.submittedAnswers[clue.id]) { answer in
                    let accepted = chainPuzzle.submitAnswer(answer, for: clue.id)
                    handleAnswerSubmission(accepted, clueID: clue.id, answer: answer, notice: chainPuzzle.notice)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: 820, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.secondary.opacity(0.07)))
    }

    private func answerEntryRow(
        _ clue: CognitiveCrosswordClue,
        submittedAnswer: String?,
        onSubmit: @escaping (String) -> Void
    ) -> some View {
        let solved = submittedAnswer == clue.answer
        let binding = Binding(
            get: { answerDrafts[clue.id] ?? "" },
            set: { answerDrafts[clue.id] = String($0.uppercased().prefix(12)) }
        )
        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top, spacing: 8) {
                Text(clue.prompt)
                    .font(.body.weight(.medium))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("\(clue.answer.count) letters")
                    .font(.caption.monospacedDigit().weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            HStack(spacing: 8) {
                TextField("Answer", text: binding)
                    #if os(iOS)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .keyboardType(.asciiCapable)
                    #endif
                    .font(.title3.bold().monospaced())
                    .padding(.horizontal, 12)
                    .frame(minHeight: LexiconDesignTokens.minTapTarget)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.secondary.opacity(0.12)))
                    .focused($focusedInput, equals: .answer(clue.id))
                    .contentShape(Rectangle())
                    .onTapGesture { focusedInput = .answer(clue.id) }
                    .disabled(solved || isComplete)
                    .accessibilityLabel("Answer for clue: \(clue.prompt)")
                    .accessibilityHint("Enter the answer, then submit it with the Check button or keyboard action.")
                    .submitLabel(.done)
                    .onSubmit { onSubmit(binding.wrappedValue) }
                Button(solved ? "Solved" : "Check") {
                    onSubmit(binding.wrappedValue)
                }
                .buttonStyle(LexiconSecondaryButtonStyle(tint: solved ? LexiconDesignTokens.accentEmerald : LexiconDesignTokens.accentBrandLight))
                .disabled(solved || isComplete)
            }
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 12).fill(solved ? LexiconDesignTokens.accentEmerald.opacity(0.10) : Color.secondary.opacity(0.06)))
    }

    private func cellFill(isBlocked: Bool, isSelected: Bool, isRebus: Bool) -> Color {
        if isBlocked { return Color.primary.opacity(colorScheme == .dark ? 0.50 : 0.14) }
        if isSelected { return LexiconDesignTokens.accentBrandLight }
        if isRebus { return LexiconDesignTokens.accentGold.opacity(colorScheme == .dark ? 0.32 : 0.22) }
        return theme.boardSurface(isDark: colorScheme == .dark).opacity(colorScheme == .dark ? 0.88 : 0.80)
    }

    private func cellAccessibilityLabel(grid: CognitiveCrosswordGrid, index: Int, boardIndex: Int, value: String, isBlocked: Bool, isRebus: Bool) -> String {
        let row = index / grid.columns + 1
        let column = index % grid.columns + 1
        let boardName = variant == .twinGridInterlock ? "Grid \(boardIndex + 1), " : ""
        if isBlocked { return "\(boardName)blocked square, row \(row), column \(column)" }
        if isRebus { return "\(boardName)shared rebus square, row \(row), column \(column), \(value.isEmpty ? "empty" : "token \(value)")" }
        return "\(boardName)row \(row), column \(column), \(value.isEmpty ? "empty" : "letter \(value)")"
    }

    private func enterLetter(_ letter: String) {
        guard !isComplete else { return }
        let accepted: Bool
        switch variant {
        case .rebusRelay:
            accepted = rebusPuzzle.setCellValue(letter, at: selectedCell)
        case .metaKey:
            accepted = false
        case .twinGridInterlock:
            accepted = twinPuzzle.setCellValue(letter, board: selectedBoard, row: selectedCell / 4, column: selectedCell % 4)
        case .wordSquare:
            accepted = wordSquarePuzzle.setCellValue(letter, row: selectedCell / 4, column: selectedCell % 4)
        case .chainLink:
            accepted = false
        }
        transientNotice = accepted ? nil : "Select an open letter square before typing."
        reportCompletionIfNeeded()
    }

    private func handleNativeLetterInput(_ input: String) {
        guard !input.isEmpty else { return }
        letterInput = ""
        for character in input.uppercased() where character >= "A" && character <= "Z" {
            guard !isComplete else { break }
            enterLetter(String(character))
        }
    }

    private func clearSelectedCell() {
        guard !isComplete else { return }
        switch variant {
        case .rebusRelay: _ = rebusPuzzle.setCellValue("", at: selectedCell)
        case .twinGridInterlock: _ = twinPuzzle.setCellValue("", board: selectedBoard, row: selectedCell / 4, column: selectedCell % 4)
        case .wordSquare: _ = wordSquarePuzzle.setCellValue("", row: selectedCell / 4, column: selectedCell % 4)
        case .metaKey, .chainLink: break
        }
        transientNotice = nil
    }

    private func setRebusToken() {
        guard rebusPuzzle.setCellValue(rebusDraft, at: rebusPuzzle.rebusIndex) else {
            transientNotice = "Enter the exact two-letter token shown by the crossing clues."
            return
        }
        rebusDraft = ""
        transientNotice = nil
        reportCompletionIfNeeded()
    }

    private func checkPuzzle() {
        switch variant {
        case .rebusRelay:
            let cleared = rebusPuzzle.checkIncorrectEntries()
            transientNotice = rebusPuzzle.notice
            if cleared == 0 { transientNotice = nil }
        case .twinGridInterlock:
            for board in 0..<2 {
                for row in 0..<4 {
                    for column in 0..<4 where !twinPuzzle.entries[board][row][column].isEmpty && twinPuzzle.entries[board][row][column] != String(Array(twinPuzzle.solutions[board][row])[column]) {
                        _ = twinPuzzle.setCellValue("", board: board, row: row, column: column)
                    }
                }
            }
            transientNotice = twinPuzzle.notice
        case .wordSquare:
            let cleared = wordSquarePuzzle.checkIncorrectEntries()
            transientNotice = wordSquarePuzzle.notice
            if cleared == 0 { transientNotice = nil }
        case .metaKey, .chainLink:
            transientNotice = "Use Check on each clue row to validate that answer."
        }
        reportCompletionIfNeeded()
    }

    private func revealHint() {
        let revealed: Bool
        switch variant {
        case .rebusRelay: revealed = rebusPuzzle.revealOneCell()
        case .metaKey: revealed = metaPuzzle.revealHint()
        case .twinGridInterlock: revealed = twinPuzzle.revealOneCell()
        case .wordSquare: revealed = wordSquarePuzzle.revealOneCell()
        case .chainLink: revealed = chainPuzzle.revealHint()
        }
        transientNotice = revealed ? "Hint revealed one cell or checked entry." : "No hint is available for this completed puzzle."
        reportCompletionIfNeeded()
    }

    private func undoPuzzle() {
        guard !isComplete else { return }
        let undone: Bool
        switch variant {
        case .rebusRelay: undone = rebusPuzzle.undo()
        case .metaKey: undone = metaPuzzle.undo()
        case .twinGridInterlock: undone = twinPuzzle.undo()
        case .wordSquare: undone = wordSquarePuzzle.undo()
        case .chainLink: undone = chainPuzzle.undo()
        }
        transientNotice = undone ? nil : "There is no entry to undo."
    }

    private func handleAnswerSubmission(_ accepted: Bool, clueID: String, answer: String, notice: String) {
        if accepted {
            answerDrafts[clueID] = answer.uppercased()
            transientNotice = nil
            focusedInput = nil
        } else {
            transientNotice = notice
        }
        reportCompletionIfNeeded()
    }

    private func submitFinalMetaAnswer() {
        let accepted = metaPuzzle.submitMetaAnswer(finalMetaDraft)
        if accepted {
            transientNotice = nil
            focusedInput = nil
        } else {
            transientNotice = metaPuzzle.notice
        }
        reportCompletionIfNeeded()
    }

    private func reportCompletionIfNeeded() {
        guard completionGate.claimIfSolved(isComplete) else { return }
        focusedInput = nil
        let elapsed = max(1, Int(Date().timeIntervalSince(startDate)))
        onResult(currentStage, true, elapsed)
        let nextStage = currentStage < entry.maxStages ? currentStage + 1 : nil
        completionSummary = LexiconStageCompletionSummary(
            gameName: entry.name,
            stage: currentStage,
            maximumStage: entry.maxStages,
            elapsedSeconds: elapsed,
            nextStage: nextStage
        )
        bannerPulse = false
        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
            showCompletionBanner = true
        }
        advanceTask?.cancel()
        advanceTask = Task { @MainActor in
            if !reduceMotion {
                withAnimation(.easeInOut(duration: 0.28).repeatCount(6, autoreverses: true)) {
                    bannerPulse = true
                }
            }
            do {
                try await Task.sleep(for: .seconds(2.4))
            } catch {
                return
            }
            guard !Task.isCancelled else { return }
            advanceFromBanner()
        }
    }

    private func advanceFromBanner() {
        let nextStage = completionSummary?.nextStage
        advanceTask?.cancel()
        advanceTask = nil
        withAnimation(.easeOut(duration: 0.2)) {
            showCompletionBanner = false
            bannerPulse = false
        }
        if let nextStage {
            reload(stage: nextStage)
        }
    }

    private func reportCompletion() {
        reportCompletionIfNeeded()
    }

    private func reload(stage: Int) {
        advanceTask?.cancel()
        advanceTask = nil
        showCompletionBanner = false
        bannerPulse = false
        completionSummary = nil
        generationSeed &+= 1
        let safeStage = min(max(stage, 1), entry.maxStages)
        rebusPuzzle = .make(stage: safeStage, difficulty: difficulty, seed: generationSeed, maxStages: entry.maxStages)
        metaPuzzle = .make(stage: safeStage, difficulty: difficulty, seed: generationSeed, maxStages: entry.maxStages)
        twinPuzzle = .make(stage: safeStage, difficulty: difficulty, seed: generationSeed, maxStages: entry.maxStages)
        wordSquarePuzzle = .make(stage: safeStage, difficulty: difficulty, seed: generationSeed, maxStages: entry.maxStages)
        chainPuzzle = .make(stage: safeStage, difficulty: difficulty, seed: generationSeed, maxStages: entry.maxStages)
        selectedBoard = 0
        selectedCell = variant == .rebusRelay ? rebusPuzzle.rebusIndex : 0
        letterInput = ""
        focusedInput = nil
        answerDrafts = [:]
        finalMetaDraft = ""
        rebusDraft = ""
        transientNotice = nil
        startDate = Date()
        completionGate = CognitiveCrosswordCompletionGate()
    }
}
