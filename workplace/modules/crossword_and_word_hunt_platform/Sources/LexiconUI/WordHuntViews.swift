import Combine
import SwiftUI
import LexiconKit

private enum WordHuntTextInput: Hashable {
    case ladderLetter
    case chainWord
    case passageWord
    case echoWord
}

/// Renders all 10 Word-Hunt & Letter-Connection games with Tap-or-Drag ADA parity,
/// Untimed Comfort Mode, high-contrast color+symbol feedback, and AI nudges.
public struct WordHuntSuiteGameView: View {
    public let entry: LexiconGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    @State private var difficulty: LexiconDifficultyLevel
    @State private var topic: LexiconTopicPack
    @State private var wordSearch: WordSearchState
    @State private var searchStartTap: CellCoord?
    @State private var themeWeave: ThemePathWeaveState
    @State private var weavePath: [CellCoord] = []
    @State private var rush: AdjacentRushState
    @State private var rushPath: [CellCoord] = []
    @State private var untimedComfort: Bool = true
    @State private var rushSecondsLeft: Int = 90
    @State private var wheel: TargetWheelState
    @State private var wheelDraft: String = ""
    @State private var ladder: WordLadderState
    @State private var ladderDraft: String = ""
    @State private var ladderLetterInput = ""
    @State private var selectedLadderSlot: Int = 0
    @FocusState private var focusedTextInput: WordHuntTextInput?
    @State private var anagram: AnagramTwistState
    @State private var anagramPickedIndices: [Int] = []
    @State private var chain: EndLinkChainState
    @State private var chainDraft: String = ""
    @State private var passage: HiddenPassageState
    @State private var passageDraft: String = ""
    @State private var perimeter: PerimeterBoxState
    @State private var perimeterDraft: String = ""
    @State private var echo: EchoWordState
    @State private var echoDraft: String = ""

    @State private var hintMessage: String?
    @State private var startDate = Date()
    @State private var showRules = false
    @State private var reportedWonStage: Int?
    @State private var completionSummary: LexiconStageCompletionSummary?
    @State private var showCompletionBanner = false
    @State private var bannerPulse = false
    @State private var advanceTask: Task<Void, Never>?

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("lexicon_theme") private var themeRaw = LexiconBoardTheme.editorialIvory.rawValue
    @AppStorage("lexicon_large_print") private var largePrint = false
    private var theme: LexiconBoardTheme { LexiconBoardTheme(rawValue: themeRaw) ?? .editorialIvory }
    private let secondTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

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
        _wordSearch = State(initialValue: WordSearchState.make(stage: initialStage, difficulty: difficulty, topic: topic, maxStages: entry.maxStages))
        _themeWeave = State(initialValue: ThemePathWeaveState.make(stage: initialStage, difficulty: difficulty, topic: topic, maxStages: entry.maxStages))
        _rush = State(initialValue: AdjacentRushState.make(stage: initialStage, difficulty: difficulty, maxStages: entry.maxStages))
        _wheel = State(initialValue: TargetWheelState.make(stage: initialStage, difficulty: difficulty, topic: topic, maxStages: entry.maxStages))
        let initLadder = WordLadderState.make(stage: initialStage, difficulty: difficulty, maxStages: entry.maxStages)
        _ladder = State(initialValue: initLadder)
        _ladderDraft = State(initialValue: initLadder.startWord)
        _anagram = State(initialValue: AnagramTwistState.make(stage: initialStage, difficulty: difficulty, topic: topic, maxStages: entry.maxStages))
        let initChain = EndLinkChainState.make(stage: initialStage, difficulty: difficulty, maxStages: entry.maxStages)
        _chain = State(initialValue: initChain)
        _chainDraft = State(initialValue: initChain.requiredFirstLetter)
        _passage = State(initialValue: HiddenPassageState.make(stage: initialStage, difficulty: difficulty, topic: topic, maxStages: entry.maxStages))
        _perimeter = State(initialValue: PerimeterBoxState.make(stage: initialStage, difficulty: difficulty, maxStages: entry.maxStages))
        _echo = State(initialValue: EchoWordState.make(stage: initialStage, difficulty: difficulty, topic: topic, maxStages: entry.maxStages))
    }

    private var currentStage: Int {
        switch entry.id {
        case "classic_word_search": wordSearch.stage
        case "theme_path_weave": themeWeave.stage
        case "boggle_adjacent_rush": rush.stage
        case "target_letter_wheel": wheel.stage
        case "word_ladder": ladder.stage
        case "anagram_pangram_hunt": anagram.stage
        case "shiritori_word_chain": chain.stage
        case "hidden_passage_hunt": passage.stage
        case "perimeter_chain_box": perimeter.stage
        default: echo.stage
        }
    }

    private var currentWon: Bool {
        switch entry.id {
        case "classic_word_search": wordSearch.won
        case "theme_path_weave": themeWeave.won
        case "boggle_adjacent_rush": rush.won
        case "target_letter_wheel": wheel.won
        case "word_ladder": ladder.won
        case "anagram_pangram_hunt": anagram.won
        case "shiritori_word_chain": chain.won
        case "hidden_passage_hunt": passage.won
        case "perimeter_chain_box": perimeter.won
        default: echo.won
        }
    }

    private var currentStatus: String {
        if let hintMessage { return hintMessage }
        switch entry.id {
        case "classic_word_search":
            return wordSearch.won ? "All target words found!" : "Found \(wordSearch.foundWords.count)/\(wordSearch.targets.count) • Tap Start letter then End letter (or swipe)"
        case "theme_path_weave":
            return themeWeave.won ? "Theme Solved!" : "Theme: \(themeWeave.themeName) • Found \(themeWeave.foundWords.count)/\(themeWeave.targetWords.count)"
        case "boggle_adjacent_rush":
            return rush.won ? "Goal Reached!" : "\(untimedComfort ? "Untimed Comfort" : "\(rushSecondsLeft)s") • Found \(rush.foundWords.count)/\(rush.targetScore)"
        case "target_letter_wheel":
            return wheel.won ? "Wheel Mastered!" : "Center Mandatory: '\(wheel.centerLetter)' • Words \(wheel.foundWords.count)/\(wheel.targetWordCount)"
        case "word_ladder":
            return ladder.won ? "Ladder Complete!" : (ladder.lastNotice ?? "Morph \(ladder.startWord) → \(ladder.targetWord) changing 1 letter per rung")
        case "anagram_pangram_hunt":
            return anagram.won ? "Anagram Cleared!" : "Words found: \(anagram.foundWords.count)/\(anagram.targetCount)"
        case "shiritori_word_chain":
            return chain.won ? "Chain Complete!" : (chain.lastNotice ?? "Next word must start with '\(chain.requiredFirstLetter)' (\(chain.chain.count)/\(chain.targetLength))")
        case "hidden_passage_hunt":
            return passage.won ? "All hidden words spotted!" : "Found \(passage.foundTargets.count)/\(passage.targets.count) hidden words in story"
        case "perimeter_chain_box":
            return perimeter.won ? "All 12 Perimeter Letters Used!" : (perimeter.lastNotice ?? "Used \(perimeter.usedLetters.count)/12 letters • Par: \(perimeter.parWords) words • No consecutive same-side hops")
        default:
            if echo.won { return "Solved Secret Word '\(echo.secretWord)'!" }
            if echo.lost { return "Out of guesses — Secret was '\(echo.secretWord)'." }
            return echo.lastNotice ?? "Deduce the \(echo.wordLength)-letter word (✓ Exact Gold, ≈ Present Sapphire)"
        }
    }

    public var body: some View {
        ZStack(alignment: .top) {
        ScrollView {
            VStack(spacing: 12) {
                LexiconGameplayHUD(
                    title: entry.name,
                    stage: currentStage,
                    maxStages: entry.maxStages,
                    status: currentStatus,
                    difficulty: $difficulty,
                    topic: $topic,
                    onPrevStage: { reload(stage: max(1, currentStage - 1)) },
                    onNextStage: { reload(stage: min(entry.maxStages, currentStage + 1)) },
                    onNew: { reload(stage: currentStage) },
                    onUndo: entry.id == "word_ladder" ? { _ = ladder.popRung(); ladderDraft = ladder.rungs.last ?? "" } : nil,
                    onHint: { triggerAINudge() },
                    onGuide: { showRules = true }
                )
                .onChange(of: difficulty) { _, _ in reload(stage: currentStage) }
                .onChange(of: topic) { _, _ in reload(stage: currentStage) }

                activeGameBody
                    .frame(maxWidth: 620)
                    .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .onReceive(secondTimer) { _ in
            if entry.id == "boggle_adjacent_rush" && !untimedComfort && !rush.won && rushSecondsLeft > 0 {
                rushSecondsLeft -= 1
                if rushSecondsLeft == 0 {
                    onResult(rush.stage, false, max(1, Int(Date().timeIntervalSince(startDate))))
                }
            }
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
        .onChange(of: currentWon) { _, won in
            if won { finish(won: true) }
        }
        .onDisappear {
            advanceTask?.cancel()
            advanceTask = nil
        }
        .sheet(isPresented: $showRules) { LexiconRulesGuideSheet(entry: entry) }
    }

    @ViewBuilder
    private var activeGameBody: some View {
        switch entry.id {
        case "classic_word_search": wordSearchView
        case "theme_path_weave": themeWeaveView
        case "boggle_adjacent_rush": adjacentRushView
        case "target_letter_wheel": targetWheelView
        case "word_ladder": wordLadderView
        case "anagram_pangram_hunt": anagramView
        case "shiritori_word_chain": chainView
        case "hidden_passage_hunt": passageView
        case "perimeter_chain_box": perimeterView
        default: echoWordView
        }
    }

    // MARK: 11. Classic Word Search
    private var wordSearchView: some View {
        VStack(spacing: 12) {
            GeometryReader { geo in
                let n = wordSearch.gridSize
                let cell = min(geo.size.width, geo.size.height) / CGFloat(n)
                VStack(spacing: 2) {
                    ForEach(0..<n, id: \.self) { r in
                        HStack(spacing: 2) {
                            ForEach(0..<n, id: \.self) { c in
                                let coord = CellCoord(r, c)
                                let isFound = wordSearch.foundCells.contains(coord)
                                let isStart = searchStartTap == coord
                                Button {
                                    if let start = searchStartTap {
                                        if start == coord {
                                            searchStartTap = nil
                                        } else {
                                            if wordSearch.selectLine(from: start, to: coord) != nil {
                                                LexiconAppleAICoach.shared.playSoftFeedback(success: true)
                                                if wordSearch.won { finish(won: true) }
                                            }
                                            searchStartTap = nil
                                        }
                                    } else {
                                        searchStartTap = coord
                                    }
                                } label: {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(isStart ? LexiconDesignTokens.accentGold.opacity(0.45) : (isFound ? LexiconDesignTokens.accentEmerald.opacity(0.32) : Color.secondary.opacity(0.12)))
                                        Text(wordSearch.grid[r][c])
                                            .font(.system(size: max(14, cell * (largePrint ? 0.56 : 0.46)), weight: .bold, design: .rounded))
                                    }
                                    .frame(width: cell - 2, height: cell - 2)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(6)
                .background(LexiconBoardBackdrop(theme: theme))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .aspectRatio(1, contentMode: .fit)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 110))], spacing: 8) {
                ForEach(wordSearch.targets, id: \.self) { w in
                    let done = wordSearch.foundWords.contains(w)
                    Text(done ? "✓ \(w)" : w)
                        .font(.subheadline.bold())
                        .strikethrough(done)
                        .foregroundStyle(done ? LexiconDesignTokens.accentEmerald : .primary)
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(Capsule().fill(Color.secondary.opacity(0.12)))
                }
            }
        }
    }

    // MARK: 12. Theme Path Weave
    private var themeWeaveView: some View {
        VStack(spacing: 12) {
            Text("Draft: \(weavePath.map { themeWeave.grid[$0.r][$0.c] }.joined())")
                .font(.title3.bold().monospaced())
            VStack(spacing: 4) {
                ForEach(0..<themeWeave.rows, id: \.self) { r in
                    HStack(spacing: 4) {
                        ForEach(0..<themeWeave.cols, id: \.self) { c in
                            let coord = CellCoord(r, c)
                            let locked = themeWeave.lockedCells.contains(coord)
                            let picked = weavePath.contains(coord)
                            Button {
                                if weavePath.last == coord {
                                    weavePath.removeLast()
                                } else if !locked && !picked {
                                    if let last = weavePath.last {
                                        if abs(last.r - r) <= 1 && abs(last.c - c) <= 1 { weavePath.append(coord) }
                                    } else {
                                        weavePath.append(coord)
                                    }
                                }
                            } label: {
                                Text(themeWeave.grid[r][c])
                                    .font(.title2.bold())
                                    .frame(maxWidth: horizontalSizeClass == .regular ? 74 : 62, minHeight: horizontalSizeClass == .regular ? 66 : 58)
                                    .background(RoundedRectangle(cornerRadius: 10).fill(locked ? LexiconDesignTokens.accentEmerald.opacity(0.35) : (picked ? LexiconDesignTokens.accentGold.opacity(0.4) : Color.secondary.opacity(0.14))))
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            HStack(spacing: 12) {
                Button("Clear") { weavePath.removeAll() }.buttonStyle(LexiconSecondaryButtonStyle())
                Button("Submit Path") {
                    if themeWeave.submitPath(weavePath) != nil && themeWeave.won { finish(won: true) }
                    weavePath.removeAll()
                }.buttonStyle(LexiconPrimaryButtonStyle(tint: LexiconDesignTokens.accentEmerald))
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 110))], spacing: 8) {
                ForEach(themeWeave.targetWords, id: \.self) { w in
                    let done = themeWeave.foundWords.contains(w)
                    Text(done ? "✓ \(w)" : (themeWeave.challengeProfile.targetSignature.scaffolding > 0.55 ? "\(w.count)-letter path" : "Theme path"))
                        .font(.subheadline.bold())
                        .foregroundStyle(done ? LexiconDesignTokens.accentEmerald : .secondary)
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(Capsule().fill(Color.secondary.opacity(0.12)))
                }
            }
        }
    }

    // MARK: 13. Adjacent Letter Rush
    private var adjacentRushView: some View {
        VStack(spacing: 12) {
            Toggle("Untimed Comfort Mode (No Timer Pressure)", isOn: $untimedComfort)
                .font(.subheadline.bold())
            Text("Word: \(rushPath.map { rush.grid[$0.r][$0.c] }.joined())")
                .font(.title3.bold().monospaced())

            VStack(spacing: 4) {
                ForEach(0..<rush.gridSize, id: \.self) { r in
                    HStack(spacing: 4) {
                        ForEach(0..<rush.gridSize, id: \.self) { c in
                            let coord = CellCoord(r, c)
                            let picked = rushPath.contains(coord)
                            Button {
                                if rushPath.last == coord {
                                    rushPath.removeLast()
                                } else if !picked {
                                    if let last = rushPath.last {
                                        if abs(last.r - r) <= 1 && abs(last.c - c) <= 1 { rushPath.append(coord) }
                                    } else {
                                        rushPath.append(coord)
                                    }
                                }
                            } label: {
                                Text(rush.grid[r][c])
                                    .font(.title2.bold())
                                    .frame(maxWidth: horizontalSizeClass == .regular ? 74 : 62, minHeight: horizontalSizeClass == .regular ? 66 : 58)
                                    .background(RoundedRectangle(cornerRadius: 10).fill(picked ? LexiconDesignTokens.accentGold.opacity(0.45) : Color.secondary.opacity(0.14)))
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            HStack(spacing: 12) {
                Button("Clear") { rushPath.removeAll() }.buttonStyle(LexiconSecondaryButtonStyle())
                Button("Submit Word") {
                    if rush.submitTrace(rushPath) != nil && rush.won { finish(won: true) }
                    rushPath.removeAll()
                }.buttonStyle(LexiconPrimaryButtonStyle(tint: LexiconDesignTokens.accentEmerald))
            }
            if !rush.foundWords.isEmpty {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 92))], spacing: 6) {
                    ForEach(rush.foundWords, id: \.self) { w in
                        Text("✓ \(w)")
                            .font(.caption.bold())
                            .foregroundStyle(LexiconDesignTokens.accentEmerald)
                            .padding(.horizontal, 8).padding(.vertical, 4)
                            .background(Capsule().fill(Color.secondary.opacity(0.12)))
                    }
                }
            }
        }
    }

    // MARK: 14. Target Letter Wheel
    private var targetWheelView: some View {
        VStack(spacing: 14) {
            Text(wheelDraft.isEmpty ? "Tap spoke letters + center '\(wheel.centerLetter)'" : wheelDraft)
                .font(.title2.bold().monospaced())
                .frame(minHeight: 36)

            let wheelSide: CGFloat = horizontalSizeClass == .regular ? 290 : 260
            ZStack {
                #if canImport(UIKit)
                if UIImage(named: "LexBoard_WheelRing") != nil {
                    Image("LexBoard_WheelRing").resizable().scaledToFit().frame(width: wheelSide, height: wheelSide)
                }
                #endif
                Button {
                    wheelDraft.append(wheel.centerLetter)
                } label: {
                    Text(wheel.centerLetter)
                        .font(.title.bold())
                        .frame(width: wheelSide * 0.255, height: wheelSide * 0.255)
                        .background(Circle().fill(LexiconDesignTokens.accentGold))
                        .contentShape(Circle())
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)

                ForEach(Array(wheel.outerLetters.enumerated()), id: \.offset) { idx, letter in
                    let angle = Double(idx) * (2.0 * .pi / Double(wheel.outerLetters.count)) - .pi / 2
                    let r: CGFloat = wheelSide * 0.355
                    Button {
                        wheelDraft.append(letter)
                    } label: {
                        Text(letter)
                            .font(.title2.bold())
                            .frame(width: wheelSide * 0.208, height: wheelSide * 0.208)
                            .background(Circle().fill(LexiconDesignTokens.accentBrandLight))
                            .contentShape(Circle())
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                    .offset(x: cos(angle) * r, y: sin(angle) * r)
                }
            }
            .frame(height: wheelSide)

            HStack(spacing: 10) {
                Button("Back") { if !wheelDraft.isEmpty { wheelDraft.removeLast() } }.buttonStyle(LexiconSecondaryButtonStyle())
                Button("Clear") { wheelDraft = "" }.buttonStyle(LexiconSecondaryButtonStyle(tint: LexiconDesignTokens.accentHazard))
                Button("Enter") {
                    let res = wheel.submitWord(wheelDraft)
                    hintMessage = res.message
                    wheelDraft = ""
                    if wheel.won { finish(won: true) }
                }.buttonStyle(LexiconPrimaryButtonStyle(tint: LexiconDesignTokens.accentEmerald))
            }
            if !wheel.foundWords.isEmpty {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 96))], spacing: 6) {
                    ForEach(wheel.foundWords, id: \.self) { w in
                        Text("✓ \(w)")
                            .font(.caption.bold())
                            .foregroundStyle(LexiconDesignTokens.accentEmerald)
                            .padding(.horizontal, 8).padding(.vertical, 4)
                            .background(Capsule().fill(Color.secondary.opacity(0.12)))
                    }
                }
            }
        }
    }

    // MARK: 15. Word Ladder
    private var wordLadderView: some View {
        let draftChars = Array(ladderDraft).map(String.init)
        return VStack(spacing: 12) {
            VStack(spacing: 6) {
                ForEach(ladder.rungs, id: \.self) { rung in
                    Text(rung)
                        .font(.title3.monospaced().bold())
                        .padding(.horizontal, 18).padding(.vertical, 6)
                        .background(RoundedRectangle(cornerRadius: 8).fill(rung == ladder.targetWord ? LexiconDesignTokens.accentEmerald.opacity(0.25) : Color.secondary.opacity(0.12)))
                }
                Text("Goal: \(ladder.targetWord)")
                    .font(.headline.monospaced())
                    .foregroundStyle(LexiconDesignTokens.accentGold)
            }

            HStack(spacing: 8) {
                ForEach(0..<ladder.startWord.count, id: \.self) { idx in
                    let ch = idx < draftChars.count ? draftChars[idx] : " "
                    let isSel = idx == selectedLadderSlot
                    Button {
                        selectedLadderSlot = idx
                        focusedTextInput = .ladderLetter
                    } label: {
                        Text(ch)
                            .font(.title2.monospaced().bold())
                            .frame(width: 52, height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(isSel ? LexiconDesignTokens.accentGold : Color.secondary.opacity(0.15))
                                    .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(isSel ? LexiconDesignTokens.accentGoldBright : Color.clear, lineWidth: 2))
                            )
                            .foregroundStyle(isSel ? .white : .primary)
                    }
                    .buttonStyle(.plain)
                }
            }
            Text("Tap a letter slot above, then type its replacement")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                TextField("Replacement letter", text: $ladderLetterInput)
                    #if os(iOS)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .keyboardType(.asciiCapable)
                    #endif
                    .font(.title3.bold().monospaced())
                    .textFieldStyle(.roundedBorder)
                    .focused($focusedTextInput, equals: .ladderLetter)
                    .contentShape(Rectangle())
                    .onTapGesture { focusedTextInput = .ladderLetter }
                    .accessibilityLabel("Replacement letter for slot \(selectedLadderSlot + 1)")
                    .accessibilityHint("Changes stay in the draft until you submit the rung.")
                    .onChange(of: ladderLetterInput) { _, value in handleLadderLetterInput(value) }
                    .submitLabel(.done)
                    .onSubmit(submitLadderDraft)

                Button("Step Rung", action: submitLadderDraft)
                    .buttonStyle(LexiconPrimaryButtonStyle(tint: LexiconDesignTokens.accentEmerald))
                Button("Reset") {
                    ladderDraft = ladder.rungs.last ?? ladder.startWord
                }
                .buttonStyle(LexiconSecondaryButtonStyle())
            }
        }
    }

    // MARK: 16. Anagram Twist Hunt
    private var currentAnagramDraft: String {
        anagramPickedIndices.compactMap { idx in
            (idx >= 0 && idx < anagram.rackLetters.count) ? anagram.rackLetters[idx] : nil
        }.joined()
    }

    private var anagramView: some View {
        VStack(spacing: 12) {
            Text(currentAnagramDraft.isEmpty ? "Tap tiles below" : currentAnagramDraft)
                .font(.title2.bold().monospaced())
                .frame(minHeight: 36)
            HStack(spacing: 8) {
                ForEach(Array(anagram.rackLetters.enumerated()), id: \.offset) { idx, ch in
                    let used = anagramPickedIndices.contains(idx)
                    Button {
                        if let existing = anagramPickedIndices.firstIndex(of: idx) {
                            anagramPickedIndices.remove(at: existing)
                        } else {
                            anagramPickedIndices.append(idx)
                        }
                    } label: {
                        Text(ch)
                            .font(.title2.bold())
                            .frame(width: 50, height: 54)
                            .background(RoundedRectangle(cornerRadius: 10).fill(used ? LexiconDesignTokens.accentGold : LexiconDesignTokens.accentGold.opacity(0.22)))
                            .foregroundStyle(used ? .white : .primary)
                    }
                    .buttonStyle(.plain)
                }
            }
            HStack(spacing: 8) {
                Button("Twist") {
                    anagramPickedIndices.removeAll()
                    anagram.twist()
                }.buttonStyle(LexiconSecondaryButtonStyle(tint: LexiconDesignTokens.accentGold))
                Button("Back") {
                    if !anagramPickedIndices.isEmpty { anagramPickedIndices.removeLast() }
                }.buttonStyle(LexiconSecondaryButtonStyle())
                Button("Clear") { anagramPickedIndices.removeAll() }.buttonStyle(LexiconSecondaryButtonStyle())
                Button("Submit") {
                    let res = anagram.submit(currentAnagramDraft)
                    hintMessage = res.msg
                    anagramPickedIndices.removeAll()
                    if anagram.won { finish(won: true) }
                }.buttonStyle(LexiconPrimaryButtonStyle(tint: LexiconDesignTokens.accentEmerald))
            }
            if !anagram.foundWords.isEmpty {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 96))], spacing: 6) {
                    ForEach(anagram.foundWords, id: \.self) { w in
                        Text("✓ \(w)")
                            .font(.caption.bold())
                            .foregroundStyle(LexiconDesignTokens.accentEmerald)
                            .padding(.horizontal, 8).padding(.vertical, 4)
                            .background(Capsule().fill(Color.secondary.opacity(0.12)))
                    }
                }
            }
        }
    }

    // MARK: 17. End-Link Word Chain
    private var chainView: some View {
        VStack(spacing: 12) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(chain.chain, id: \.self) { word in
                        Text(word)
                            .font(.subheadline.bold())
                            .padding(.horizontal, 10).padding(.vertical, 6)
                            .background(Capsule().fill(LexiconDesignTokens.accentGold.opacity(0.22)))
                    }
                }
            }
            Text("Draft: \(chainDraft)")
                .font(.title2.bold().monospaced())
            HStack(spacing: 8) {
                TextField("Type a word", text: $chainDraft)
                    #if os(iOS)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .keyboardType(.asciiCapable)
                    #endif
                    .font(.title3.bold().monospaced())
                    .textFieldStyle(.roundedBorder)
                    .focused($focusedTextInput, equals: .chainWord)
                    .contentShape(Rectangle())
                    .onTapGesture { focusedTextInput = .chainWord }
                    .accessibilityLabel("Next word, beginning with \(chain.requiredFirstLetter)")
                    .accessibilityHint("The first letter is fixed; enter the remaining letters.")
                    .onChange(of: chainDraft) { _, value in
                        let letters = normalizedLetters(value)
                        let required = chain.requiredFirstLetter
                        let normalized = required + String(letters.dropFirst())
                        if normalized != chainDraft { chainDraft = normalized }
                    }
                    .submitLabel(.done)
                    .onSubmit(submitChainWord)

                Button("Link Word", action: submitChainWord)
                    .buttonStyle(LexiconPrimaryButtonStyle(tint: LexiconDesignTokens.accentEmerald))
            }
        }
    }

    // MARK: 18. Hidden Passage Scan
    private var passageView: some View {
        VStack(spacing: 12) {
            Text(passage.passage)
                .font(largePrint ? .title3 : .body)
                .padding()
                .background(RoundedRectangle(cornerRadius: 12).fill(Color.secondary.opacity(0.1)))

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 108))], spacing: 8) {
                ForEach(passage.targets, id: \.self) { w in
                    let done = passage.foundTargets.contains(w)
                    Text(done ? "✓ \(w)" : w)
                        .font(.subheadline.bold())
                        .strikethrough(done)
                        .foregroundStyle(done ? LexiconDesignTokens.accentEmerald : .primary)
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(Capsule().fill(Color.secondary.opacity(0.12)))
                }
            }

            HStack(spacing: 8) {
                TextField("Type word spotted in passage", text: $passageDraft)
                    #if os(iOS)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .keyboardType(.asciiCapable)
                    #endif
                    .font(.title3.bold().monospaced())
                    .textFieldStyle(.roundedBorder)
                    .focused($focusedTextInput, equals: .passageWord)
                    .contentShape(Rectangle())
                    .onTapGesture { focusedTextInput = .passageWord }
                    .accessibilityLabel("Word found in the passage")
                    .onChange(of: passageDraft) { _, value in
                        let normalized = normalizedLetters(value)
                        if normalized != passageDraft { passageDraft = normalized }
                    }
                    .submitLabel(.done)
                    .onSubmit(claimPassageWord)

                Button("Claim Word", action: claimPassageWord)
                    .buttonStyle(LexiconPrimaryButtonStyle(tint: LexiconDesignTokens.accentEmerald))
            }
        }
    }

    // MARK: 19. Perimeter Side-Hop
    private var perimeterView: some View {
        VStack(spacing: 12) {
            Text("Draft: \(perimeterDraft.isEmpty ? "Tap any glowing edge letter" : perimeterDraft)")
                .font(.title3.bold().monospaced())

            VStack(spacing: 14) {
                ForEach(0..<4, id: \.self) { sideIdx in
                    HStack(spacing: 12) {
                        Text("Side \(sideIdx + 1)").font(.caption.bold()).foregroundStyle(.secondary)
                        ForEach(perimeter.sides[sideIdx], id: \.self) { letter in
                            let allowed = perimeter.canAppend(letter, currentDraft: perimeterDraft)
                            let used = perimeter.usedLetters.contains(letter)
                            Button {
                                if allowed { perimeterDraft.append(letter) }
                            } label: {
                                HStack(spacing: 3) {
                                    Text(letter).font(.headline.bold())
                                    if !allowed { Text("✕").font(.caption2.bold()) }
                                }
                                .frame(width: 56, height: 48)
                                .background(RoundedRectangle(cornerRadius: 10).fill(used ? LexiconDesignTokens.accentEmerald.opacity(0.32) : (allowed ? LexiconDesignTokens.accentGold.opacity(0.24) : Color.secondary.opacity(0.12))))
                            }
                            .buttonStyle(.plain)
                            .disabled(!allowed)
                        }
                    }
                }
            }
            HStack(spacing: 10) {
                Button("Back") {
                    let minCount = perimeter.words.isEmpty ? 0 : 1
                    if perimeterDraft.count > minCount { perimeterDraft.removeLast() }
                }.buttonStyle(LexiconSecondaryButtonStyle())
                Button("Clear") {
                    perimeterDraft = perimeter.words.last.map { String($0.suffix(1)) } ?? ""
                }.buttonStyle(LexiconSecondaryButtonStyle())
                Button("Submit") {
                    if perimeter.submitWord(perimeterDraft) {
                        perimeterDraft = perimeter.words.last.map { String($0.suffix(1)) } ?? ""
                        if perimeter.won { finish(won: true) }
                    }
                }.buttonStyle(LexiconPrimaryButtonStyle(tint: LexiconDesignTokens.accentEmerald))
            }
            if !perimeter.words.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(perimeter.words, id: \.self) { w in
                            Text("✓ \(w)")
                                .font(.caption.bold())
                                .foregroundStyle(LexiconDesignTokens.accentEmerald)
                                .padding(.horizontal, 8).padding(.vertical, 4)
                                .background(Capsule().fill(Color.secondary.opacity(0.12)))
                        }
                    }
                }
            }
        }
    }

    // MARK: 20. EchoWord Deduction Grid
    private var echoWordView: some View {
        return VStack(spacing: 12) {
            VStack(spacing: 6) {
                ForEach(0..<echo.maxAttempts, id: \.self) { rowIdx in
                    HStack(spacing: 6) {
                        ForEach(0..<echo.wordLength, id: \.self) { colIdx in
                            let submittedRow = rowIdx < echo.rows.count ? echo.rows[rowIdx] : nil
                            let ch: String = {
                                if let submittedRow, colIdx < submittedRow.letters.count { return submittedRow.letters[colIdx] }
                                if rowIdx == echo.rows.count && colIdx < echoDraft.count {
                                    return String(Array(echoDraft)[colIdx])
                                }
                                return ""
                            }()
                            let mark = (submittedRow != nil && colIdx < (submittedRow?.marks.count ?? 0)) ? submittedRow?.marks[colIdx] : nil
                            let bg: Color = {
                                switch mark {
                                case .exactGold: return LexiconDesignTokens.accentGold
                                case .presentBlue: return LexiconDesignTokens.accentBrandLight
                                case .absentChar: return Color.secondary.opacity(0.35)
                                case nil: return Color.secondary.opacity(0.10)
                                }
                            }()
                            ZStack(alignment: .bottomTrailing) {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(bg)
                                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Color.primary.opacity(0.22), lineWidth: 1.2))
                                Text(ch)
                                    .font(.title2.bold())
                                    .foregroundStyle(mark == .exactGold || mark == .presentBlue ? Color.white : Color.primary)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                                if let mark {
                                    Text(mark.adaSymbol)
                                        .font(.caption2.weight(.black))
                                        .foregroundStyle(.white)
                                        .padding(3)
                                }
                            }
                            .frame(width: 52, height: 52)
                            .animation(reduceMotion ? nil : .spring(response: 0.25, dampingFraction: 0.78), value: echo.rows.count)
                        }
                    }
                }
            }

            HStack(spacing: 8) {
                TextField("Enter \(echo.wordLength)-letter guess", text: $echoDraft)
                    #if os(iOS)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .keyboardType(.asciiCapable)
                    #endif
                    .font(.title3.bold().monospaced())
                    .textFieldStyle(.roundedBorder)
                    .focused($focusedTextInput, equals: .echoWord)
                    .contentShape(Rectangle())
                    .onTapGesture { focusedTextInput = .echoWord }
                    .disabled(echo.won || echo.lost)
                    .accessibilityLabel("Guess the secret word")
                    .onChange(of: echoDraft) { _, value in
                        let normalized = String(normalizedLetters(value).prefix(echo.wordLength))
                        if normalized != echoDraft { echoDraft = normalized }
                    }
                    .submitLabel(.done)
                    .onSubmit(submitEchoGuess)

                Button("Guess", action: submitEchoGuess)
                    .buttonStyle(LexiconPrimaryButtonStyle(tint: LexiconDesignTokens.accentEmerald))
                    .disabled(echoDraft.count != echo.wordLength || echo.won || echo.lost)
            }
        }
    }

    private func triggerAINudge() {
        switch entry.id {
        case "classic_word_search":
            if let rem = wordSearch.targets.first(where: { !wordSearch.foundWords.contains($0) }) {
                hintMessage = LexiconAppleAICoach.shared.semanticNudge(for: rem)
            }
        case "theme_path_weave":
            if let rem = themeWeave.targetWords.first(where: { !themeWeave.foundWords.contains($0) }) {
                hintMessage = LexiconAppleAICoach.shared.semanticNudge(for: rem, category: themeWeave.themeName)
            }
        case "boggle_adjacent_rush":
            if let w = rush.sampleHintWord() { hintMessage = LexiconAppleAICoach.shared.semanticNudge(for: w) }
        case "logic_word_deduction":
            hintMessage = LexiconAppleAICoach.shared.semanticNudge(for: echo.secretWord)
        default:
            hintMessage = "Tip: \(entry.strategies.first ?? "Try common vowels first.")"
        }
    }

    private func normalizedLetters(_ input: String) -> String {
        String(input.uppercased().filter { $0 >= "A" && $0 <= "Z" })
    }

    private func handleLadderLetterInput(_ input: String) {
        guard let letter = normalizedLetters(input).first else {
            ladderLetterInput = ""
            return
        }
        ladderLetterInput = ""
        let currentDraft = ladderDraft.isEmpty ? (ladder.rungs.last ?? ladder.startWord) : ladderDraft
        var characters = Array(currentDraft).map(String.init)
        guard characters.indices.contains(selectedLadderSlot) else { return }
        characters[selectedLadderSlot] = String(letter)
        ladderDraft = characters.joined()
    }

    private func submitLadderDraft() {
        guard ladder.pushRung(ladderDraft) else { return }
        hintMessage = nil
        ladderDraft = ladder.rungs.last ?? ladder.startWord
        if ladder.won { finish(won: true) }
    }

    private func submitChainWord() {
        guard chain.submitNext(chainDraft) else { return }
        chainDraft = chain.requiredFirstLetter
        if chain.won { finish(won: true) }
    }

    private func claimPassageWord() {
        if passage.claimSpan(passageDraft) != nil && passage.won { finish(won: true) }
        passageDraft = ""
    }

    private func submitEchoGuess() {
        guard echo.submitGuess(echoDraft) else { return }
        echoDraft = ""
        if echo.won || echo.lost { finish(won: echo.won) }
    }

    private func finish(won: Bool) {
        guard !won || reportedWonStage != currentStage else { return }
        let elapsed = max(1, Int(Date().timeIntervalSince(startDate)))
        if won {
            reportedWonStage = currentStage
            focusedTextInput = nil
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
        } else {
            onResult(currentStage, false, elapsed)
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
        hintMessage = nil
        startDate = Date()
        focusedTextInput = nil
        switch entry.id {
        case "classic_word_search": wordSearch = WordSearchState.make(stage: s, difficulty: difficulty, topic: topic, maxStages: entry.maxStages); searchStartTap = nil
        case "theme_path_weave": themeWeave = ThemePathWeaveState.make(stage: s, difficulty: difficulty, topic: topic, maxStages: entry.maxStages); weavePath = []
        case "boggle_adjacent_rush": rush = AdjacentRushState.make(stage: s, difficulty: difficulty, maxStages: entry.maxStages); rushPath = []; rushSecondsLeft = 90
        case "target_letter_wheel": wheel = TargetWheelState.make(stage: s, difficulty: difficulty, topic: topic, maxStages: entry.maxStages); wheelDraft = ""
        case "word_ladder": ladder = WordLadderState.make(stage: s, difficulty: difficulty, maxStages: entry.maxStages); ladderDraft = ladder.startWord; ladderLetterInput = ""; selectedLadderSlot = 0
        case "anagram_pangram_hunt": anagram = AnagramTwistState.make(stage: s, difficulty: difficulty, topic: topic, maxStages: entry.maxStages); anagramPickedIndices = []
        case "shiritori_word_chain": chain = EndLinkChainState.make(stage: s, difficulty: difficulty, maxStages: entry.maxStages); chainDraft = chain.requiredFirstLetter
        case "hidden_passage_hunt": passage = HiddenPassageState.make(stage: s, difficulty: difficulty, topic: topic, maxStages: entry.maxStages); passageDraft = ""
        case "perimeter_chain_box": perimeter = PerimeterBoxState.make(stage: s, difficulty: difficulty, maxStages: entry.maxStages); perimeterDraft = ""
        default: echo = EchoWordState.make(stage: s, difficulty: difficulty, topic: topic, maxStages: entry.maxStages); echoDraft = ""
        }
    }
}
