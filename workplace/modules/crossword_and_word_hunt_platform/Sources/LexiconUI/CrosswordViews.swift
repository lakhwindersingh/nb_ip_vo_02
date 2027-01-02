import SwiftUI
import LexiconKit

/// Renders all 10 Crossword Grid variants with device-adaptive split layout on 13-inch iPad,
/// Large-Print high-contrast matte tiles, VoiceOver cell descriptors, and Apple NL Coach hints.
public struct CrosswordSuiteGameView: View {
    public let entry: LexiconGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    @State private var difficulty: LexiconDifficultyLevel
    @State private var topic: LexiconTopicPack
    @State private var puzzle: CrosswordPuzzleState
    @State private var selectedCell: CellCoord = CellCoord(0, 0)
    @State private var letterInput = ""
    @FocusState private var letterInputFocused: Bool
    @State private var acrossDirection: Bool = true
    @State private var blockStampMode: Bool = false // For Diagramless Mystery Grid
    @State private var aiHintMessage: String?
    @State private var lookupTerm: String?
    @State private var startDate = Date()
    @State private var showRules = false
    @State private var reportedWonStage: Int?
    @State private var completionSummary: LexiconStageCompletionSummary?
    @State private var showCompletionBanner = false
    @State private var bannerPulse = false
    @State private var advanceTask: Task<Void, Never>?

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("lexicon_theme") private var themeRaw = LexiconBoardTheme.editorialIvory.rawValue
    @AppStorage("lexicon_large_print") private var largePrint = false
    private var theme: LexiconBoardTheme { LexiconBoardTheme(rawValue: themeRaw) ?? .editorialIvory }

    public init(
        entry: LexiconGameEntry,
        initialStage: Int = 1,
        difficulty: LexiconDifficultyLevel = .intermediate,
        topic: LexiconTopicPack = .all,
        onResult: @escaping (Int, Bool, Int) -> Void
    ) {
        self.entry = entry
        self.initialStage = initialStage
        self.onResult = onResult
        _difficulty = State(initialValue: difficulty)
        _topic = State(initialValue: topic)
        let variant = CrosswordVariant(rawValue: entry.id) ?? .american_crossword
        let initial = CrosswordPuzzleState.make(
            variant: variant,
            stage: initialStage,
            difficulty: difficulty,
            topic: topic,
            maxStages: entry.maxStages
        )
        _puzzle = State(initialValue: initial)
        if let first = initial.clues.first?.coords.first {
            _selectedCell = State(initialValue: first)
        }
    }

    private var activeClue: CrosswordClue? {
        if let exact = puzzle.clues.first(where: { $0.isAcross == acrossDirection && $0.coords.contains(selectedCell) }) {
            return exact
        }
        return puzzle.clues.first { $0.coords.contains(selectedCell) } ?? puzzle.clues.first
    }

    public var body: some View {
        ScrollViewReader { proxy in
        ZStack(alignment: .top) {
        ScrollView {
            VStack(spacing: 12) {
                LexiconGameplayHUD(
                    title: entry.name,
                    stage: puzzle.stage,
                    maxStages: entry.maxStages,
                    status: entry.id == "criss_cross_fill_in" ? statusText : "",
                    difficulty: $difficulty,
                    topic: $topic,
                    onPrevStage: { reload(stage: max(1, puzzle.stage - 1)) },
                    onNextStage: { reload(stage: min(entry.maxStages, puzzle.stage + 1)) },
                    onNew: { reload(stage: puzzle.stage) },
                    onUndo: { _ = puzzle.undo() },
                    onCheck: { _ = puzzle.checkIncorrectEntries() },
                    onHint: {
                        if let cur = activeClue {
                            aiHintMessage = LexiconAppleAICoach.shared.semanticNudge(for: cur.answer)
                        }
                        _ = puzzle.revealOneLetter(near: selectedCell)
                        handleStageWonIfNeeded()
                    },
                    onSpeak: { LexiconAppleAICoach.shared.speak(statusText) },
                    onGuide: { showRules = true },
                    contextualContent: contextualHUDContent
                )
                .onChange(of: difficulty) { _, _ in reload(stage: puzzle.stage) }
                .onChange(of: topic) { _, _ in reload(stage: puzzle.stage) }

                // Device-adaptive split: Side-by-side Grid + Clue Drawer on 13-inch iPad; stacked on iPhone
                if sizeClass == .regular {
                    HStack(alignment: .top, spacing: 20) {
                        crosswordGridCard
                            .frame(maxWidth: 460)
                            .id("grid")
                        clueOrWordBankPanel
                            .frame(maxWidth: 420)
                    }
                    .padding(.horizontal)
                } else {
                    VStack(spacing: 12) {
                        crosswordGridCard
                            .id("grid")
                        clueOrWordBankPanel
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
        .onChange(of: selectedCell) {
            withAnimation { proxy.scrollTo("grid", anchor: .top) }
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
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if entry.id != "criss_cross_fill_in" {
                VStack(spacing: 6) {
                    Text(statusText)
                        .font(.footnote.weight(.semibold))
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 8)
                    HStack(spacing: 8) {
                        TextField("Type a letter", text: $letterInput)
                            #if os(iOS)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                            .keyboardType(.asciiCapable)
                            #endif
                            .font(.title3.bold().monospaced())
                            .textFieldStyle(.roundedBorder)
                            .focused($letterInputFocused)
                            .contentShape(Rectangle())
                            .onTapGesture { letterInputFocused = true }
                            .disabled(puzzle.won || (entry.id == "diagramless_grid" && blockStampMode))
                            .accessibilityLabel("Enter a letter for the selected crossword square")
                            .accessibilityHint("Uses the standard Apple keyboard.")
                            .onChange(of: letterInput) { _, value in handleNativeLetterInput(value) }

                        Button {
                            handleBackspace()
                        } label: {
                            Label("Delete", systemImage: "delete.left.fill")
                        }
                        .buttonStyle(LexiconSecondaryButtonStyle(tint: LexiconDesignTokens.accentHazard))
                        .disabled(puzzle.won || (entry.id == "diagramless_grid" && blockStampMode))
                    }
                    .padding(.horizontal, 4)
                }
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .background(.bar)
            }
        }
        .onAppear {
            if entry.id != "criss_cross_fill_in" && !puzzle.won {
                requestKeyboardFocus()
            }
        }
        .onChange(of: puzzle.won) { _, won in
            if won { handleStageWonIfNeeded() }
        }
        .onDisappear {
            advanceTask?.cancel()
            advanceTask = nil
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.82), value: showCompletionBanner)
        .sheet(isPresented: $showRules) { LexiconRulesGuideSheet(entry: entry) }
        #if canImport(UIKit)
        .sheet(isPresented: Binding(get: { lookupTerm != nil }, set: { if !$0 { lookupTerm = nil } })) {
            if let term = lookupTerm {
                LexiconAppleDictionarySheet(term: term)
            }
        }
        #endif
    }

    private var statusText: String {
        puzzle.won ? "Solved! Every cell verified accurately." : (aiHintMessage ?? puzzle.lastNotice ?? activeClueBannerText)
    }

    private var contextualHUDContent: AnyView? {
        if entry.id == "diagramless_grid" {
            return AnyView(
                Picker("Diagramless Tool", selection: $blockStampMode) {
                    Text("Letter Mode").tag(false)
                    Text("Place Block (■)").tag(true)
                }
                .pickerStyle(.segmented)
                .onChange(of: blockStampMode) { _, isBlockMode in
                    if isBlockMode {
                        letterInputFocused = false
                        letterInput = ""
                    }
                }
            )
        }
        if entry.id == "acrostic_quote" {
            return AnyView(acrosticQuoteBanner)
        }
        return nil
    }

    private var activeClueBannerText: String {
        if puzzle.variant == .cipher_codeword {
            let code = puzzle.isValidCoord(selectedCell.r, selectedCell.c) ? puzzle.cipherNumbers[selectedCell.r][selectedCell.c] : 0
            if code > 0 {
                let mapped = puzzle.cipherAssignments[code] ?? "?"
                return "Cipher #\(code) (assigned: \(mapped)) — Deduce unique A–Z mapping with zero clues"
            }
            return "Tap any numbered square to decode Cipher #1–26"
        }
        guard let cur = activeClue else { return "Select a white square to begin." }
        let dir = cur.isAcross ? "Across" : "Down"
        let prefix = puzzle.variant == .skeleton_crossword ? "Clue" : "\(cur.number) \(dir)"
        if puzzle.variant == .cryptic_crossword {
            return "\(prefix): \(cur.prompt) • \(cur.crypticBreakdown)"
        }
        return "\(prefix): \(cur.prompt)"
    }

    private var acrosticQuoteBanner: some View {
        let solvedCount = puzzle.solvedLetterCount
        return VStack(alignment: .leading, spacing: 4) {
            Text("Emerging Quote Transfer (\(solvedCount) verified letters transferred)")
                .font(.caption.bold())
                .foregroundStyle(LexiconDesignTokens.accentGold)
            Text(puzzle.acrosticQuote.enumerated().map { idx, ch in
                if ch == " " { return "  " }
                return idx < solvedCount ? String(ch) : "_"
            }.joined(separator: " "))
            .font(largePrint ? .title3.monospaced().bold() : .subheadline.monospaced().bold())
        }
        .padding(.vertical, 2)
    }

    private var crosswordGridCard: some View {
        let spiralOrder = Dictionary(uniqueKeysWithValues: puzzle.spiralOrderCoords.enumerated().map { ($0.element, $0.offset + 1) })
        let activeCoords = Set(activeClue?.coords ?? [])

        return GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let cell = side / CGFloat(max(1, puzzle.cols))

            VStack(spacing: 2) {
                ForEach(0..<puzzle.rows, id: \.self) { r in
                    HStack(spacing: 2) {
                        ForEach(0..<puzzle.cols, id: \.self) { c in
                            let coord = CellCoord(r, c)
                            let isBlock = puzzle.variant == .diagramless_grid ? puzzle.userBlocks[r][c] : (puzzle.solution[r][c] == "#")
                            let isSelected = coord == selectedCell
                            let inActiveRun = activeCoords.contains(coord)
                            let isUnchecked = puzzle.variant == .lattice_crossword && !puzzle.checkedCells.contains(coord)
                            let val = puzzle.userEntries[r][c]

                            Button {
                                if blockStampMode && puzzle.variant == .diagramless_grid {
                                    _ = puzzle.toggleDiagramlessBlock(at: r, c)
                                    handleStageWonIfNeeded()
                                } else if !isBlock {
                                    if coord == selectedCell {
                                        acrossDirection.toggle()
                                    } else {
                                        selectedCell = coord
                                    }
                                    requestKeyboardFocus()
                                }
                            } label: {
                                ZStack {
                                    if isBlock {
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(colorScheme == .dark ? Color.black : Color(red: 0.14, green: 0.16, blue: 0.20))
                                        if let arrowClue = puzzle.clues.first(where: { $0.arrowSource == coord }) {
                                            Text(arrowClue.isAcross ? "→" : "↓")
                                                .font(.caption.bold())
                                                .foregroundStyle(LexiconDesignTokens.accentGoldBright)
                                        }
                                    } else {
                                        let cellFill: Color = {
                                            if isSelected { return LexiconDesignTokens.accentGold.opacity(0.32) }
                                            if inActiveRun { return LexiconDesignTokens.accentBrandLight.opacity(0.16) }
                                            if isUnchecked { return Color.secondary.opacity(0.14) }
                                            return colorScheme == .dark ? Color(red: 0.16, green: 0.18, blue: 0.22) : Color.white
                                        }()
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(cellFill)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 6)
                                                    .strokeBorder(
                                                        isSelected ? LexiconDesignTokens.accentGold : (isUnchecked ? Color.secondary : Color.primary.opacity(0.28)),
                                                        style: isUnchecked ? StrokeStyle(lineWidth: 1.4, dash: [3, 2]) : StrokeStyle(lineWidth: isSelected ? 2.6 : 1)
                                                    )
                                            )

                                        // Top-left clue / cipher / spiral badge
                                        if puzzle.variant == .cipher_codeword, puzzle.cipherNumbers[r][c] > 0 {
                                            Text("\(puzzle.cipherNumbers[r][c])")
                                                .font(.system(size: max(10, cell * 0.22), weight: .bold, design: .monospaced))
                                                .foregroundStyle(.secondary)
                                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                                                .padding(3)
                                        } else if puzzle.variant == .spiral_crossword, let sNum = spiralOrder[coord] {
                                            Text("\(sNum)")
                                                .font(.system(size: max(10, cell * 0.20), weight: .bold, design: .monospaced))
                                                .foregroundStyle(LexiconDesignTokens.accentGold)
                                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                                                .padding(3)
                                        } else if let num = puzzle.cellNumbers[coord] {
                                            Text("\(num)")
                                                .font(.system(size: max(10, cell * 0.22), weight: .bold, design: .monospaced))
                                                .foregroundStyle(.secondary)
                                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                                                .padding(3)
                                        }

                                        Text(val == "#" ? "" : val)
                                            .font(.system(size: max(16, cell * (largePrint ? 0.54 : 0.46)), weight: .heavy, design: .rounded))
                                            .foregroundStyle(.primary)
                                            .scaleEffect(isSelected && !reduceMotion ? 1.06 : 1.0)
                                    }
                                }
                                .frame(width: cell - 2, height: cell - 2)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(isBlock ? "Row \(r + 1), Column \(c + 1), blocked" : "Row \(r + 1), Column \(c + 1), \(val.isEmpty ? "blank" : val)")
                        }
                    }
                }
            }
            .padding(6)
            .background(LexiconBoardBackdrop(theme: theme))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(LexiconDesignTokens.accentGold.opacity(0.5), lineWidth: 2))
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private var sortedWordBank: [String] {
        Array(Set(puzzle.clues.map(\.answer))).sorted { a, b in
            a.count == b.count ? (a < b) : (a.count < b.count)
        }
    }

    @ViewBuilder
    private var clueOrWordBankPanel: some View {
        if entry.id == "criss_cross_fill_in" {
            VStack(alignment: .leading, spacing: 8) {
                Text("Word Bank (Tap active slot then tap matching word)")
                    .font(.subheadline.bold())
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 8)], spacing: 8) {
                    ForEach(sortedWordBank, id: \.self) { w in
                        Button("\(w) (\(w.count))") {
                            if let cur = activeClue {
                                _ = puzzle.fillWord(w, into: cur)
                                handleStageWonIfNeeded()
                            }
                        }
                        .buttonStyle(LexiconSecondaryButtonStyle(tint: LexiconDesignTokens.accentEmerald))
                    }
                }
            }
            .padding()
            .background(RoundedRectangle(cornerRadius: 14).fill(Color.secondary.opacity(0.08)))
        } else if puzzle.variant == .cipher_codeword {
            let maxCode = puzzle.cipherNumbers.flatMap { $0 }.max() ?? 1
            VStack(alignment: .leading, spacing: 10) {
                Text("Cipher Key (1–\(maxCode) • No Clues)")
                    .font(.subheadline.bold())
                Text("Tap a cipher number or board square to assign each unique A–Z letter across every matching cell.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 74), spacing: 6)], spacing: 6) {
                    ForEach(1...max(1, maxCode), id: \.self) { code in
                        let assigned = puzzle.cipherAssignments[code] ?? "?"
                        let isSelectedCode = puzzle.isValidCoord(selectedCell.r, selectedCell.c)
                            ? puzzle.cipherNumbers[selectedCell.r][selectedCell.c] == code
                            : false
                        Button {
                            for rr in 0..<puzzle.rows {
                                for cc in 0..<puzzle.cols where puzzle.cipherNumbers[rr][cc] == code {
                                    selectedCell = CellCoord(rr, cc)
                                    requestKeyboardFocus()
                                    return
                                }
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Text("#\(code)")
                                    .font(.caption.bold().monospacedDigit())
                                    .foregroundStyle(.secondary)
                                Text(assigned)
                                    .font(.subheadline.bold().monospaced())
                                    .foregroundStyle(assigned == "?" ? Color.secondary : LexiconDesignTokens.accentEmerald)
                            }
                            .frame(maxWidth: .infinity, minHeight: 40)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(isSelectedCode ? LexiconDesignTokens.accentGold.opacity(0.24) : Color.secondary.opacity(0.10))
                                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(isSelectedCode ? LexiconDesignTokens.accentGold : Color.clear, lineWidth: 1.5))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding()
            .background(RoundedRectangle(cornerRadius: 14).fill(Color.secondary.opacity(0.06)))
        } else {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Clues")
                        .font(.subheadline.bold())
                    Spacer()
                    #if canImport(UIKit)
                    if let cur = activeClue, puzzle.isClueSolved(cur) || puzzle.won {
                        Button("Define Solved") {
                            lookupTerm = cur.answer
                        }
                        .font(.caption.bold())
                    }
                    #endif
                }
                ForEach(puzzle.clues) { clue in
                    let isSelectedClue = clue.id == activeClue?.id
                    Button {
                        if let first = clue.coords.first {
                            selectedCell = first
                            acrossDirection = clue.isAcross
                            requestKeyboardFocus()
                        }
                    } label: {
                        HStack(alignment: .top, spacing: 8) {
                            Text(puzzle.variant == .skeleton_crossword ? "[\(clue.answer.count)]" : "\(clue.number)\(clue.isAcross ? "A" : "D")")
                                .font(.caption.bold().monospacedDigit())
                                .foregroundStyle(isSelectedClue ? .white : LexiconDesignTokens.accentGold)
                                .padding(.horizontal, 6).padding(.vertical, 3)
                                .background(Capsule().fill(isSelectedClue ? LexiconDesignTokens.accentGold : LexiconDesignTokens.accentGold.opacity(0.16)))
                            Text(clue.prompt)
                                .font(largePrint ? .body : .subheadline)
                                .foregroundStyle(.primary)
                                .multilineTextAlignment(.leading)
                            Spacer()
                        }
                        .padding(8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 10).fill(isSelectedClue ? LexiconDesignTokens.accentBrandLight.opacity(0.14) : Color.secondary.opacity(0.08)))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
            .background(RoundedRectangle(cornerRadius: 14).fill(Color.secondary.opacity(0.06)))
        }
    }

    private func handleType(_ letter: String) {
        if puzzle.setLetter(letter, at: selectedCell.r, selectedCell.c) {
            LexiconAppleAICoach.shared.playSoftFeedback(success: true)
            if puzzle.won {
                handleStageWonIfNeeded()
                return
            }
            // Auto-advance cursor along active clue coords cleanly
            if let cur = activeClue, let idx = cur.coords.firstIndex(of: selectedCell), idx + 1 < cur.coords.count {
                selectedCell = cur.coords[idx + 1]
            }
        }
    }

    private func handleBackspace() {
        if puzzle.userEntries[selectedCell.r][selectedCell.c].isEmpty {
            if let cur = activeClue, let idx = cur.coords.firstIndex(of: selectedCell), idx > 0 {
                selectedCell = cur.coords[idx - 1]
            }
        }
        puzzle.clearCell(at: selectedCell.r, selectedCell.c)
    }

    private func requestKeyboardFocus() {
        DispatchQueue.main.async {
            letterInputFocused = true
        }
    }

    private func handleNativeLetterInput(_ input: String) {
        guard !input.isEmpty else { return }
        letterInput = ""
        for character in input.uppercased() where character >= "A" && character <= "Z" {
            guard !puzzle.won else { break }
            handleType(String(character))
        }
    }

    private func handleStageWonIfNeeded() {
        guard puzzle.won, reportedWonStage != puzzle.stage else { return }
        reportedWonStage = puzzle.stage
        letterInputFocused = false
        let elapsed = max(1, Int(Date().timeIntervalSince(startDate)))
        onResult(puzzle.stage, true, elapsed)
        let nextStage = puzzle.stage < entry.maxStages ? puzzle.stage + 1 : nil
        completionSummary = LexiconStageCompletionSummary(
            gameName: entry.name,
            stage: puzzle.stage,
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

    private func reload(stage s: Int) {
        advanceTask?.cancel()
        advanceTask = nil
        showCompletionBanner = false
        bannerPulse = false
        completionSummary = nil
        reportedWonStage = nil
        let variant = CrosswordVariant(rawValue: entry.id) ?? .american_crossword
        let nextPuzzle = CrosswordPuzzleState.make(
            variant: variant,
            stage: s,
            difficulty: difficulty,
            topic: topic,
            maxStages: entry.maxStages
        )
        puzzle = nextPuzzle
        selectedCell = nextPuzzle.clues.first?.coords.first ?? CellCoord(0, 0)
        letterInput = ""
        letterInputFocused = false
        aiHintMessage = nil
        startDate = Date()
    }
}
