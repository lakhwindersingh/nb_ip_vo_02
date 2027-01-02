import SwiftUI
import PuzzlePlatformKit

// MARK: - Unified Game Host

public struct PlayableGameHostView: View {
    public let entry: PuzzleEntry
    @State private var level: DifficultyLevel
    @State private var puzzleSeed: UInt64 = UInt64.random(in: 2...UInt64.max)
    @State private var showCompletionBanner = false
    @State private var completionElapsedSeconds = 0
    @State private var bannerPulse = false
    @State private var advanceTask: Task<Void, Never>?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    public let onMatchComplete: ((DifficultyLevel, Bool, Int) -> Void)?

    public init(
        entry: PuzzleEntry,
        level: DifficultyLevel = .beginner,
        onMatchComplete: ((DifficultyLevel, Bool, Int) -> Void)? = nil
    ) {
        self.entry = entry
        _level = State(initialValue: level)
        self.onMatchComplete = onMatchComplete
    }

    private func cancelBanner() {
        advanceTask?.cancel()
        advanceTask = nil
        showCompletionBanner = false
        bannerPulse = false
    }

    private func startNewPuzzle() {
        cancelBanner()
        puzzleSeed = UInt64.random(in: 2...UInt64.max)
    }

    private func handlePuzzleComplete(won: Bool, secs: Int) {
        onMatchComplete?(level, won, secs)
        guard won, !showCompletionBanner else { return }
        completionElapsedSeconds = secs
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
            startNewPuzzle()
        }
    }

    public var body: some View {
        ZStack(alignment: .top) {
        VStack(spacing: 0) {
            Group {
                if entry.id == "nonograms" {
                    NonogramGameView(spec: PlayableLibrary.nonogramSpec(level: level, seed: puzzleSeed)) { won, secs in
                        handlePuzzleComplete(won: won, secs: secs)
                    } onNewGame: { startNewPuzzle() }
                    .id("nonograms-\(level.rawValue)-\(puzzleSeed)")
                } else if entry.id == "slitherlink" {
                    SlitherlinkGameView(spec: PlayableLibrary.slitherlinkSpec(level: level, seed: puzzleSeed)) { won, secs in
                        handlePuzzleComplete(won: won, secs: secs)
                    } onNewGame: { startNewPuzzle() }
                    .id("slitherlink-\(level.rawValue)-\(puzzleSeed)")
                } else if entry.id == "nurikabe" {
                    NurikabeGameView(spec: PlayableLibrary.nurikabeSpec(level: level, seed: puzzleSeed)) { won, secs in
                        handlePuzzleComplete(won: won, secs: secs)
                    } onNewGame: { startNewPuzzle() }
                    .id("nurikabe-\(level.rawValue)-\(puzzleSeed)")
                } else if entry.id == "hashi" {
                    HashiGameView(spec: PlayableLibrary.hashiSpec(level: level, seed: puzzleSeed)) { won, secs in
                        handlePuzzleComplete(won: won, secs: secs)
                    } onNewGame: { startNewPuzzle() }
                    .id("hashi-\(level.rawValue)-\(puzzleSeed)")
                } else if entry.id == "samurai_sudoku" {
                    SamuraiSudokuGameView(spec: PlayableLibrary.samuraiSpec(level: level, seed: puzzleSeed)) { won, secs in
                        handlePuzzleComplete(won: won, secs: secs)
                    } onNewGame: { startNewPuzzle() }
                    .id("samurai-\(level.rawValue)-\(puzzleSeed)")
                } else if let spec = PlayableLibrary.numberSpec(for: entry.id, level: level, seed: puzzleSeed) {
                    NumberGridGameView(entry: entry, spec: spec) { won, secs in
                        handlePuzzleComplete(won: won, secs: secs)
                    } onNewGame: { startNewPuzzle() }
                    .id("\(entry.id)-\(level.rawValue)-\(puzzleSeed)")
                } else {
                    Text("Unsupported puzzle: \(entry.name)")
                }
            }
        }
        .allowsHitTesting(!showCompletionBanner)

        if showCompletionBanner {
            Button(action: startNewPuzzle) {
                VStack(spacing: 5) {
                    HStack(spacing: 8) {
                        Image(systemName: "sparkles")
                            .foregroundStyle(PuzzleDesignTokens.accentGoldBright)
                        Text("Puzzle Complete!")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.primary)
                    }
                    Text("\(entry.name) · \(level.displayName)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text(String(format: "Winner: You · Time %d:%02d", max(0, completionElapsedSeconds) / 60, max(0, completionElapsedSeconds) % 60))
                        .font(.caption.weight(.medium).monospacedDigit())
                        .foregroundStyle(.secondary)
                    Text("Tap for next puzzle")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(PuzzleDesignTokens.accentGold)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .frame(minWidth: 260, minHeight: 48)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(PuzzleDesignTokens.accentGoldBright.opacity(0.85), lineWidth: 1.5))
                .shadow(color: .black.opacity(0.18), radius: 12, y: 5)
                .scaleEffect(!reduceMotion && bannerPulse ? 1.04 : 1.0)
            }
            .buttonStyle(.plain)
            .padding(.top, 12)
            .padding(.horizontal, 18)
            .zIndex(2)
            .transition(.move(edge: .top).combined(with: .opacity))
            .accessibilityElement(children: .combine)
            .accessibilityHint("Double tap to load the next puzzle immediately.")
        }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.82), value: showCompletionBanner)
        .onDisappear { cancelBanner() }
        .environment(\.playableDifficultySelection, $level)
        .environment(\.playablePuzzleDescription, entry.description)
        .onChange(of: level) { _, _ in
            startNewPuzzle()
        }
        .navigationTitle(entry.name)
        #if os(iOS)
        .toolbar(.hidden, for: .tabBar)
        #endif
    }
}

// MARK: - 1. Mature Number & Variant Grid View (13 Games)

enum NumberGridCellAccessibility {
    static func label(row: Int, column: Int, value: Int, isGiven: Bool, isSelected: Bool, puzzleID: String, context: String? = nil) -> String {
        var description = context.map { "\($0), " } ?? ""
        description += "Row \(row + 1), column \(column + 1)"
        if value > 0 {
            let valueName: String
            if puzzleID == "colorku" {
                let colors = ["", "red", "orange", "yellow", "green", "cyan", "blue", "magenta", "violet", "charcoal"]
                valueName = "number \(value), \(colors.indices.contains(value) ? colors[value] : "colored") marble"
            } else if puzzleID == "clues_by_sam" {
                valueName = value == 1 ? "Innocent" : "Guilty"
            } else {
                valueName = "number \(value)"
            }
            description += isGiven ? ", given \(valueName)" : ", entered \(valueName)"
        } else {
            description += ", empty"
        }
        if isSelected { description += ", selected" }
        return description
    }

    static func hint(isGiven: Bool) -> String {
        isGiven ? "This given clue cannot be changed." : "Select this cell, then choose a value from the input buttons."
    }
}

public struct NumberGridGameView: View {
    public let entry: PuzzleEntry
    public let spec: NumberPuzzleSpec
    public let onComplete: ((Bool, Int) -> Void)?
    public let onNewGame: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var grid: [[Int]]
    @State private var undoStack: [[[Int]]] = []
    @State private var notes: [[Set<Int>]]
    @State private var selectedCell: GridCoord?
    @State private var pencilMode = false
    @State private var highContrast = false
    @State private var statusBanner: String = "Tap any empty cell and enter a value, or tap Hint."
    @State private var isSolved = false
    @State private var isLost = false
    @State private var hasRecordedOutcome = false
    @State private var hintsUsed = 0
    @State private var mistakes = 0
    private let maxHints = 5
    private let maxMistakes = 5
    @State private var gameStartDate = Date()
    @State private var frozenElapsedSeconds: Int?

    private let killerColorByCoord: [GridCoord: Int]
    private let killerTargetByStart: [GridCoord: String]
    private let kenKenLabelByStart: [GridCoord: String]
    private let futoshikiBadgeByStart: [GridCoord: String]
    private let kakuroClueByCoord: [GridCoord: KakuroClueCell]

    private static let regionPalette: [Color] = [.teal, .orange, .purple, .blue, .green]
    private static let killerPalette: [Color] = [.teal, .amberFallback, .indigo, .pink]
    private static let colorkuColors: [Color] = [
        .clear,
        Color(red: 0.863, green: 0.149, blue: 0.149), // 1: Crimson Red
        Color(red: 0.918, green: 0.345, blue: 0.047), // 2: Tangerine Orange
        Color(red: 0.980, green: 0.800, blue: 0.082), // 3: Canary Gold
        Color(red: 0.086, green: 0.639, blue: 0.290), // 4: Emerald Green
        Color(red: 0.024, green: 0.714, blue: 0.831), // 5: Sky Cyan
        Color(red: 0.114, green: 0.306, blue: 0.847), // 6: Royal Cobalt
        Color(red: 0.925, green: 0.282, blue: 0.600), // 7: Vivid Magenta
        Color(red: 0.486, green: 0.227, blue: 0.929), // 8: Royal Violet
        Color(red: 0.216, green: 0.255, blue: 0.318), // 9: Charcoal Slate
    ]

    @ViewBuilder
    private func colorkuMarble(color: Color, size: CGFloat) -> some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.white.opacity(0.88), color, color.opacity(0.85)],
                        center: UnitPoint(x: 0.32, y: 0.28),
                        startRadius: size * 0.04,
                        endRadius: size * 0.68
                    )
                )
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.clear, Color.black.opacity(0.28)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            Circle()
                .strokeBorder(Color.white.opacity(0.55), lineWidth: 1)
                .overlay(Circle().stroke(Color.black.opacity(0.32), lineWidth: 0.75))
        }
        .frame(width: size, height: size)
        .shadow(color: Color.black.opacity(0.26), radius: 2, x: 0, y: 1.5)
    }

    private func elapsedNow() -> Int {
        frozenElapsedSeconds ?? max(0, Int(Date().timeIntervalSince(gameStartDate)))
    }

    public init(entry: PuzzleEntry, spec: NumberPuzzleSpec, onComplete: ((Bool, Int) -> Void)? = nil, onNewGame: @escaping () -> Void = {}) {
        self.entry = entry
        self.spec = spec
        self.onComplete = onComplete
        self.onNewGame = onNewGame
        _grid = State(initialValue: spec.initialGrid)
        _notes = State(initialValue: Array(repeating: Array(repeating: Set<Int>(), count: spec.size), count: spec.size))

        var kColor: [GridCoord: Int] = [:]
        var kStart: [GridCoord: String] = [:]
        for cage in spec.killerCages {
            for c in cage.cells { kColor[c] = cage.colorIndex }
            if let first = cage.cells.first { kStart[first] = "\(cage.target)" }
        }
        self.killerColorByCoord = kColor
        self.killerTargetByStart = kStart

        var kkStart: [GridCoord: String] = [:]
        for cage in spec.kenKenCages {
            if let first = cage.cells.first { kkStart[first] = "\(cage.target)\(cage.op)" }
        }
        self.kenKenLabelByStart = kkStart

        var fStart: [GridCoord: String] = [:]
        for ineq in spec.futoshikiIneqs {
            let dir = ineq.lhs.row == ineq.rhs.row ? "→" : "↓"
            fStart[ineq.lhs] = "\(dir)\(ineq.op)"
        }
        self.futoshikiBadgeByStart = fStart

        self.kakuroClueByCoord = Dictionary(uniqueKeysWithValues: spec.kakuroClues.map { ($0.coord, $0) })
    }

    private var isRegularWidth: Bool {
        horizontalSizeClass == .regular
    }

    private var adaptiveAccent: Color {
        colorScheme == .dark ? PuzzleDesignTokens.accentBrandDark : PuzzleDesignTokens.accentBrandLight
    }

    private var cellSize: CGFloat {
        if isRegularWidth {
            return spec.size >= 9 ? 64 : (spec.size >= 5 ? 82 : 96)
        }
        return spec.size >= 9 ? 36 : (spec.size >= 5 ? 60 : 74)
    }

    private var maxInputDigit: Int {
        spec.puzzleID == "kakuro" ? 9 : (spec.puzzleID == "clues_by_sam" ? 2 : spec.size)
    }

    private func extraGap(after index: Int) -> CGFloat {
        if spec.size == 9 && (index == 2 || index == 5) { return 6 }
        if spec.size == 4 && index == 1 && (spec.puzzleID == "rondoku" || spec.puzzleID == "nyt_pips" || spec.puzzleID == "clues_by_sam") {
            return 5
        }
        return 0
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                LiveSolveTimerCard(
                    puzzleName: entry.name,
                    startDate: gameStartDate,
                    isPaused: frozenElapsedSeconds != nil,
                    frozenSeconds: frozenElapsedSeconds,
                    mistakes: mistakes,
                    maxMistakes: maxMistakes,
                    hintsRemaining: maxHints - hintsUsed,
                    maxHints: maxHints,
                    showsPuzzleInfo: false
                )
                    .padding(.horizontal)

                // Controls Bar (uniform 32pt compact controls)
                HStack(spacing: 5) {
                    Button("Notes") {
                        pencilMode.toggle()
                    }
                    .buttonStyle(DokusSecondaryButtonStyle(isActive: pencilMode))
                    .disabled(isSolved || isLost)

                    Button("AAA") {
                        highContrast.toggle()
                    }
                    .buttonStyle(DokusSecondaryButtonStyle(tint: .primary, isActive: highContrast))

                    Spacer()

                    Button("Undo") {
                        if let prev = undoStack.popLast() {
                            grid = prev
                            statusBanner = "Undid last move."
                        }
                    }
                    .buttonStyle(DokusSecondaryButtonStyle())
                    .disabled(undoStack.isEmpty || isSolved || isLost)

                    Button("Give Up") {
                        grid = spec.solution
                        if !hasRecordedOutcome {
                            hasRecordedOutcome = true
                            let secs = elapsedNow()
                            frozenElapsedSeconds = secs
                            onComplete?(false, secs)
                        }
                        statusBanner = "Loss recorded. Solution revealed."
                    }
                    .buttonStyle(DokusSecondaryButtonStyle(tint: .red))
                    .disabled(isSolved || isLost)

                    Button("Reset") {
                        grid = spec.initialGrid
                        undoStack.removeAll()
                        notes = Array(repeating: Array(repeating: Set<Int>(), count: spec.size), count: spec.size)
                        isSolved = false
                        isLost = false
                        hasRecordedOutcome = false
                        hintsUsed = 0
                        mistakes = 0
                        gameStartDate = Date()
                        frozenElapsedSeconds = nil
                        statusBanner = "Board reset."
                    }
                    .buttonStyle(DokusSecondaryButtonStyle())

                    Button("New", action: onNewGame)
                        .buttonStyle(DokusSecondaryButtonStyle())
                }
                .padding(.horizontal)

                // Skyscrapers Top Clues (aligned with left/right 18pt clue columns)
                if !spec.skyTop.isEmpty {
                    HStack(spacing: 3) {
                        if !spec.skyLeft.isEmpty { Color.clear.frame(width: 18, height: 18) }
                        ForEach(0..<spec.size, id: \.self) { c in
                            Text(spec.skyTop[c].map(String.init) ?? "")
                                .font(.caption.bold())
                                .frame(width: cellSize)
                        }
                        if !spec.skyRight.isEmpty { Color.clear.frame(width: 18, height: 18) }
                    }
                }

                // Main Grid (sectioned 3,3,3 x 3,3,3 for 9x9 and 2,2 x 2,2 for quadrant 4x4s)
                VStack(spacing: 2) {
                    ForEach(0..<spec.size, id: \.self) { r in
                        HStack(spacing: 2) {
                            if !spec.skyLeft.isEmpty {
                                Text(spec.skyLeft[r].map(String.init) ?? "")
                                    .font(.caption.bold())
                                    .frame(width: 18)
                            }
                            ForEach(0..<spec.size, id: \.self) { c in
                                cellView(row: r, col: c)
                                    .padding(.trailing, extraGap(after: c))
                            }
                            if !spec.skyRight.isEmpty {
                                Text(spec.skyRight[r].map(String.init) ?? "")
                                    .font(.caption.bold())
                                    .frame(width: 18)
                            }
                        }
                        .padding(.bottom, extraGap(after: r))
                    }
                }
                .padding(8)
                .dokus3DBoard(tint: PuzzleDesignTokens.accentBrandLight, cornerRadius: 14)
                .disabled(isSolved || isLost)

                // Skyscrapers Bottom Clues
                if !spec.skyBottom.isEmpty {
                    HStack(spacing: 3) {
                        if !spec.skyLeft.isEmpty { Color.clear.frame(width: 18, height: 18) }
                        ForEach(0..<spec.size, id: \.self) { c in
                            Text(spec.skyBottom[c].map(String.init) ?? "")
                                .font(.caption.bold())
                                .frame(width: cellSize)
                        }
                        if !spec.skyRight.isEmpty { Color.clear.frame(width: 18, height: 18) }
                    }
                }

                if spec.puzzleID == "colorku" || spec.puzzleID == "clues_by_sam" {
                    HStack(spacing: 5) {
                        ForEach(1...maxInputDigit, id: \.self) { num in
                            Button {
                                applyInput(num)
                            } label: {
                                if spec.puzzleID == "colorku" {
                                    colorkuMarble(color: Self.colorkuColors[num], size: 22)
                                } else {
                                    Text(num == 1 ? "Innocent" : "Guilty")
                                        .font(.caption.weight(.semibold))
                                }
                            }
                            .buttonStyle(
                                DokusKeypadButtonStyle(
                                    tint: spec.puzzleID == "colorku"
                                        ? Color(red: 0.149, green: 0.196, blue: 0.275)
                                        : PuzzleDesignTokens.accentBrandLight
                                )
                            )
                        }
                    }
                    .padding(.horizontal)
                    .disabled(isSolved || isLost)
                } else {
                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: min(3, maxInputDigit)),
                        spacing: 8
                    ) {
                        ForEach(1...maxInputDigit, id: \.self) { num in
                            Button {
                                applyInput(num)
                            } label: {
                                Text("\(num)")
                            }
                            .buttonStyle(DokusKeypadButtonStyle())
                            .accessibilityLabel("Enter \(num)")
                            .accessibilityHint("Places \(num) in the selected puzzle cell.")
                        }
                    }
                    .frame(maxWidth: 240)
                    .padding(.horizontal)
                    .disabled(isSolved || isLost)
                }

                // Action Row: Hint & Check
                HStack(spacing: 10) {
                    Button("AI Hint") {
                        guard hintsUsed < maxHints else {
                            statusBanner = "Hint limit reached (\(maxHints)/\(maxHints) used this game)."
                            return
                        }
                        if let hint = PuzzleDeductionEngine.nextNumberHint(spec: spec, current: grid) {
                            hintsUsed += 1
                            if hintsUsed >= maxHints {
                                isLost = true
                                if !hasRecordedOutcome {
                                    hasRecordedOutcome = true
                                    let secs = elapsedNow()
                                    frozenElapsedSeconds = secs
                                    onComplete?(false, secs)
                                }
                                statusBanner = "Game Over — 5/5 hints used. Loss recorded."
                                return
                            }
                            selectedCell = hint.coord
                            if let coord = hint.coord, let val = hint.suggestedValue {
                                grid[coord.row][coord.col] = val
                            }
                            statusBanner = "\(hint.title): \(hint.explanation) (\(maxHints - hintsUsed) hints left)"
                        } else {
                            statusBanner = "No empty cells remaining — tap Check!"
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .disabled(hintsUsed >= maxHints || isSolved || isLost)
                    .buttonStyle(DokusSecondaryButtonStyle())

                    Button("Check Solution") {
                        checkBoardCompletion()
                    }
                    .frame(maxWidth: .infinity)
                    .disabled(isSolved || isLost)
                    .buttonStyle(DokusPrimaryButtonStyle(tint: isSolved ? .green : PuzzleDesignTokens.accentBrandLight))
                }
                .padding(.horizontal)

                Text(statusBanner)
                    .font(.footnote)
                    .foregroundStyle(isSolved ? .green : .secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding(.vertical)
            .frame(maxWidth: 680)
            .frame(maxWidth: .infinity)
        }
    }

    @ViewBuilder
    private func cellView(row: Int, col: Int) -> some View {
        let coord = GridCoord(row, col)
        let isGiven = spec.initialGrid[row][col] != 0
        let isKakuroBlocked = spec.puzzleID == "kakuro" && !spec.kakuroActiveMask[row][col]
        let kakuroClue = kakuroClueByCoord[coord]
        let isSelected = selectedCell == coord
        let val = grid[row][col]

        if isKakuroBlocked {
            ZStack {
                Rectangle().fill(Color.black.opacity(0.85))
                if let clue = kakuroClue {
                    VStack(spacing: 0) {
                        if let a = clue.acrossSum { Text("→\(a)").font(.system(size: 10, weight: .bold)).foregroundStyle(.white) }
                        if let d = clue.downSum { Text("↓\(d)").font(.system(size: 10, weight: .bold)).foregroundStyle(.yellow) }
                    }
                }
            }
            .frame(width: cellSize, height: cellSize)
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(kakuroClue.map { clue in
                let across = clue.acrossSum.map { "across sum \($0)" }
                let down = clue.downSum.map { "down sum \($0)" }
                return "Kakuro clue cell, " + [across, down].compactMap { $0 }.joined(separator: ", ")
            } ?? "Kakuro blocked cell")
        } else {
            Button {
                if !isGiven {
                    selectedCell = coord
                } else {
                    statusBanner = "Given clue cell (\(row),\(col)) is locked."
                }
            } label: {
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(cellBackground(row: row, col: col, isGiven: isGiven, isSelected: isSelected))

                    if let badge = topLeftBadge(row: row, col: col) {
                        Text(badge)
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(.secondary)
                            .padding(2)
                    }

                    if val != 0 {
                        if spec.puzzleID == "colorku" {
                            colorkuMarble(color: Self.colorkuColors[val], size: cellSize * 0.66)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else if spec.puzzleID == "clues_by_sam" {
                            Text(val == 1 ? "I" : "G")
                                .font(.headline.bold())
                                .foregroundStyle(val == 1 ? .green : .red)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else {
                            Text("\(val)")
                                .font(.system(size: spec.size >= 9 ? 16 : 22, weight: isGiven ? .bold : .medium, design: .monospaced))
                                .font(.system(size: isRegularWidth ? 26 : 16, weight: isGiven ? .bold : .semibold, design: .rounded))
                                .foregroundStyle(isGiven ? .primary : adaptiveAccent)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    } else if !notes[row][col].isEmpty {
                        Text(notes[row][col].sorted().map(String.init).joined())
                            .font(.system(size: isRegularWidth ? 13 : 9, design: .monospaced))
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                .frame(width: cellSize, height: cellSize)
                .contentShape(Rectangle())
                .dokus3DTile(
                    cornerRadius: isRegularWidth ? 10 : 6,
                    borderColor: isSelected ? adaptiveAccent : Color.primary.opacity(highContrast ? 0.85 : 0.30),
                    borderWidth: isSelected ? 2.5 : 1,
                    depth: 1.5
                )
                .shadow(color: isSelected ? adaptiveAccent.opacity(0.35) : .clear, radius: isSelected ? 4 : 0, x: 0, y: 1)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(NumberGridCellAccessibility.label(
                row: row,
                column: col,
                value: val,
                isGiven: isGiven,
                isSelected: isSelected,
                puzzleID: spec.puzzleID
            ))
            .accessibilityHint(NumberGridCellAccessibility.hint(isGiven: isGiven))
            .accessibilityIdentifier("udokus.cell.row\(row + 1).column\(col + 1)")
        }
    }

    private func cellBackground(row: Int, col: Int, isGiven: Bool, isSelected: Bool) -> Color {
        if isSelected { return adaptiveAccent.opacity(colorScheme == .dark ? 0.30 : 0.22) }
        if spec.puzzleID == "sudoku_x" && (row == col || row + col == 8) {
            return Color.blue.opacity(0.10)
        }
        if spec.puzzleID == "windoku" && ((1...3).contains(row) || (5...7).contains(row)) && ((1...3).contains(col) || (5...7).contains(col)) {
            return PuzzleDesignTokens.accentGoldBright.opacity(0.16)
        }
        if spec.puzzleID == "anti_knight_sudoku", let sel = selectedCell, abs(row - sel.row) * abs(col - sel.col) == 2 {
            return PuzzleDesignTokens.voiceListeningPulse.opacity(0.14)
        }
        if spec.puzzleID == "even_odd_sudoku", !spec.parityMask.isEmpty {
            let p = spec.parityMask[row][col]
            if p == 1 { return PuzzleDesignTokens.accentGold.opacity(0.14) }
            if p == 2 { return PuzzleDesignTokens.accentBrandDark.opacity(0.18) }
        }
        if !spec.regionMap.isEmpty {
            return Self.regionPalette[spec.regionMap[row][col] % Self.regionPalette.count].opacity(0.14)
        }
        if let colorIdx = killerColorByCoord[GridCoord(row, col)] {
            return Self.killerPalette[colorIdx % Self.killerPalette.count].opacity(0.10)
        }
        return isGiven ? Color.gray.opacity(0.14) : Color.gray.opacity(0.03)
    }

    private func topLeftBadge(row: Int, col: Int) -> String? {
        let coord = GridCoord(row, col)
        if let label = killerTargetByStart[coord] { return label }
        if let label = kenKenLabelByStart[coord] { return label }
        if let label = futoshikiBadgeByStart[coord] { return label }
        if spec.puzzleID == "even_odd_sudoku", !spec.parityMask.isEmpty {
            let p = spec.parityMask[row][col]
            if p == 1 { return "O" }
            if p == 2 { return "E" }
        }
        return nil
    }

    private func pushUndoSnapshot() {
        if undoStack.count >= 50 { undoStack.removeFirst() }
        undoStack.append(grid)
    }

    private func recordMistakeAndCheckLoss(_ reason: String) {
        mistakes += 1
        if mistakes >= maxMistakes {
            isLost = true
            grid = spec.solution
            if !hasRecordedOutcome {
                hasRecordedOutcome = true
                let secs = elapsedNow()
                frozenElapsedSeconds = secs
                onComplete?(false, secs)
            }
            statusBanner = "Game Over — \(maxMistakes)/\(maxMistakes) mistakes reached. Loss recorded."
        } else {
            statusBanner = "\(reason) (Mistake \(mistakes)/\(maxMistakes))"
        }
    }

    private func applyInput(_ num: Int) {
        guard !isSolved && !isLost else { return }
        guard let cell = selectedCell else {
            for r in 0..<spec.size {
                for c in 0..<spec.size {
                    if spec.initialGrid[r][c] == 0 && grid[r][c] == 0 {
                        selectedCell = GridCoord(r, c)
                        statusBanner = "Selected Row \(r + 1), Col \(c + 1). Tap \(num) again to place."
                        return
                    }
                }
            }
            statusBanner = "Tap any empty grid cell first."
            return
        }
        guard spec.initialGrid[cell.row][cell.col] == 0 else {
            statusBanner = "Given clue cell (\(cell.row + 1), \(cell.col + 1)) is locked. Tap an empty cell."
            return
        }
        if pencilMode {
            if notes[cell.row][cell.col].contains(num) {
                notes[cell.row][cell.col].remove(num)
            } else {
                notes[cell.row][cell.col].insert(num)
            }
            return
        }
        if let conflict = immediateMoveConflict(row: cell.row, col: cell.col, value: num) {
            recordMistakeAndCheckLoss(conflict)
            return
        }
        let expected = spec.solution[cell.row][cell.col]
        if expected != 0 && num != expected {
            recordMistakeAndCheckLoss("Wrong option \(num) at Row \(cell.row + 1), Col \(cell.col + 1).")
            return
        }
        pushUndoSnapshot()
        grid[cell.row][cell.col] = num
        notes[cell.row][cell.col].removeAll()
        statusBanner = "Placed \(num) at Row \(cell.row + 1), Col \(cell.col + 1)."
        autoCheckIfFull()
    }

    private func immediateMoveConflict(row: Int, col: Int, value: Int) -> String? {
        if spec.puzzleID == "kakuro" || spec.puzzleID == "clues_by_sam" { return nil }

        let basic = TutorialCoach.shared.checkProposedMove(grid: grid, row: row, col: col, value: value)
        if !basic.valid { return basic.message }

        // 3x3 Box check for 9x9 Sudoku variants
        if spec.size == 9 {
            let br = (row / 3) * 3, bc = (col / 3) * 3
            for r in br..<(br + 3) {
                for c in bc..<(bc + 3) where (r != row || c != col) && grid[r][c] == value {
                    return "Conflict: \(value) already appears in this 3×3 box."
                }
            }
        }

        // Diagonal check for Sudoku X
        if spec.puzzleID == "sudoku_x" {
            if row == col && (0..<9).contains(where: { $0 != row && grid[$0][$0] == value }) {
                return "Conflict: \(value) already appears on the main diagonal."
            }
            if row + col == 8 && (0..<9).contains(where: { $0 != row && grid[$0][8 - $0] == value }) {
                return "Conflict: \(value) already appears on the anti-diagonal."
            }
        }

        // Window check for Windoku
        if spec.puzzleID == "windoku" {
            let winR: ClosedRange<Int>? = (1...3).contains(row) ? 1...3 : ((5...7).contains(row) ? 5...7 : nil)
            let winC: ClosedRange<Int>? = (1...3).contains(col) ? 1...3 : ((5...7).contains(col) ? 5...7 : nil)
            if let winR, let winC {
                for r in winR {
                    for c in winC where (r != row || c != col) && grid[r][c] == value {
                        return "Conflict: \(value) already appears in this shaded 3×3 window."
                    }
                }
            }
        }

        // Knight-move check for Anti-Knight Sudoku
        if spec.puzzleID == "anti_knight_sudoku" {
            let jumps = [(-2, -1), (-2, 1), (-1, -2), (-1, 2), (1, -2), (1, 2), (2, -1), (2, 1)]
            for (dr, dc) in jumps {
                let nr = row + dr, nc = col + dc
                if nr >= 0 && nr < 9 && nc >= 0 && nc < 9 && grid[nr][nc] == value {
                    return "Knight Conflict: \(value) cannot sit a chess knight's move from (\(nr + 1),\(nc + 1))."
                }
            }
        }

        // Parity check for Even-Odd Sudoku
        if spec.puzzleID == "even_odd_sudoku", !spec.parityMask.isEmpty {
            let p = spec.parityMask[row][col]
            if p == 1 && value % 2 == 0 {
                return "Parity Conflict: this cell is marked Odd (O) and requires 1, 3, 5, 7, or 9."
            }
            if p == 2 && value % 2 != 0 {
                return "Parity Conflict: this cell is marked Even (E) and requires 2, 4, 6, or 8."
            }
        }

        // 2x2 Sector check for Rondoku
        if spec.puzzleID == "rondoku", spec.size == 4 {
            let br = (row / 2) * 2, bc = (col / 2) * 2
            for r in br..<(br + 2) {
                for c in bc..<(bc + 2) where (r != row || c != col) && grid[r][c] == value {
                    return "Sector Conflict: \(value) already appears in this 2×2 ring sector."
                }
            }
        }

        // Killer Sudoku cage repeat & sum overflow guard
        if spec.puzzleID == "killer_sudoku",
           let cage = spec.killerCages.first(where: { $0.cells.contains(GridCoord(row, col)) }) {
            let others = cage.cells.filter { $0 != GridCoord(row, col) }.map { grid[$0.row][$0.col] }
            if others.contains(value) {
                return "Conflict: \(value) already appears in this Killer cage."
            }
            let partialSum = others.reduce(0, +) + value
            if partialSum > cage.target {
                return "Conflict: cage sum \(partialSum) exceeds target \(cage.target)."
            }
        }

        // Futoshiki immediate inequality guard
        if spec.puzzleID == "futoshiki" {
            for ineq in spec.futoshikiIneqs {
                if ineq.lhs == GridCoord(row, col) && grid[ineq.rhs.row][ineq.rhs.col] != 0 {
                    let other = grid[ineq.rhs.row][ineq.rhs.col]
                    if (ineq.op == ">" && !(value > other)) || (ineq.op == "<" && !(value < other)) {
                        return "Conflict: violates \(value) \(ineq.op) \(other)."
                    }
                } else if ineq.rhs == GridCoord(row, col) && grid[ineq.lhs.row][ineq.lhs.col] != 0 {
                    let other = grid[ineq.lhs.row][ineq.lhs.col]
                    if (ineq.op == ">" && !(other > value)) || (ineq.op == "<" && !(other < value)) {
                        return "Conflict: violates \(other) \(ineq.op) \(value)."
                    }
                }
            }
        }

        // Jigsaw & Tiwanaku region uniqueness guard
        if !spec.regionMap.isEmpty {
            let reg = spec.regionMap[row][col]
            for r in 0..<spec.size {
                for c in 0..<spec.size where (r != row || c != col) && spec.regionMap[r][c] == reg && grid[r][c] == value {
                    return "Conflict: \(value) already appears in this region."
                }
            }
        }
        return nil
    }

    private func autoCheckIfFull() {
        let res = PuzzleDeductionEngine.validateNumberBoard(spec: spec, current: grid)
        if res.valid {
            isSolved = true
            if !hasRecordedOutcome {
                hasRecordedOutcome = true
                let secs = elapsedNow()
                frozenElapsedSeconds = secs
                onComplete?(true, secs)
            }
            statusBanner = "Solved! Win recorded."
        }
    }

    private func checkBoardCompletion() {
        let res = PuzzleDeductionEngine.validateNumberBoard(spec: spec, current: grid)
        isSolved = res.valid
        if res.valid {
            if !hasRecordedOutcome {
                hasRecordedOutcome = true
                let secs = elapsedNow()
                frozenElapsedSeconds = secs
                onComplete?(true, secs)
            }
            statusBanner = "Solved! Win recorded."
        } else {
            statusBanner = res.errors.first ?? "Board incomplete."
        }
    }
}

private extension Color {
    static let amberFallback = Color(red: 0.706, green: 0.325, blue: 0.035)
}

// MARK: - 2. Nonograms (Picross) Playable Board

public struct NonogramGameView: View {
    public let spec: NonogramSpec
    public let onComplete: ((Bool, Int) -> Void)?
    public let onNewGame: () -> Void
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var grid: [[Int]]
    @State private var status = "Tap cells to shade; tap again to mark X."
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecordedOutcome = false
    @State private var hintsUsed = 0
    @State private var mistakes = 0
    private let maxHints = 5
    private let maxMistakes = 5
    @State private var gameStartDate = Date()
    @State private var frozenElapsedSeconds: Int?
    @State private var availableWidth: CGFloat = 0

    private var isRegularWidth: Bool { horizontalSizeClass == .regular }
    private var nonogramSpacing: CGFloat { isRegularWidth ? 5 : 4 }
    private var rowClueWidth: CGFloat { isRegularWidth ? 76 : 52 }
    private var colClueHeight: CGFloat { isRegularWidth ? 72 : 52 }

    private var cellSize: CGFloat {
        let fallbackWidth: CGFloat = isRegularWidth ? 760 : 390
        let width = availableWidth > 0 ? availableWidth : fallbackWidth
        return PuzzleBoardSizing.cellSide(
            availableWidth: width,
            columns: spec.cols,
            spacing: nonogramSpacing,
            chromeWidth: rowClueWidth + nonogramSpacing + 48,
            maxBoardSide: isRegularWidth ? 440 : 320,
            minCell: 44,
            maxCell: isRegularWidth ? 84 : 76
        )
    }

    private func elapsedNow() -> Int {
        frozenElapsedSeconds ?? max(0, Int(Date().timeIntervalSince(gameStartDate)))
    }

    public init(spec: NonogramSpec, onComplete: ((Bool, Int) -> Void)? = nil, onNewGame: @escaping () -> Void = {}) {
        self.spec = spec
        self.onComplete = onComplete
        self.onNewGame = onNewGame
        _grid = State(initialValue: spec.initialGrid)
    }

    public var body: some View {
        ScrollView {
        VStack(spacing: 12) {
            LiveSolveTimerCard(
                puzzleName: "Nonograms (Picross)",
                startDate: gameStartDate,
                isPaused: frozenElapsedSeconds != nil,
                frozenSeconds: frozenElapsedSeconds,
                mistakes: mistakes,
                maxMistakes: maxMistakes,
                hintsRemaining: maxHints - hintsUsed,
                maxHints: maxHints,
                showsPuzzleInfo: false
            )
                .padding(.horizontal)

            VStack(spacing: nonogramSpacing) {
                HStack(spacing: nonogramSpacing) {
                    Color.clear.frame(width: rowClueWidth, height: colClueHeight)
                    ForEach(0..<spec.cols, id: \.self) { c in
                        Text(spec.colClues[c].map(String.init).joined(separator: "\n"))
                            .font(.system(size: isRegularWidth ? 16 : 13, weight: .bold))
                            .multilineTextAlignment(.center)
                            .frame(width: cellSize, height: colClueHeight, alignment: .bottom)
                            .padding(.bottom, 2)
                    }
                }

                ForEach(0..<spec.rows, id: \.self) { r in
                    HStack(spacing: nonogramSpacing) {
                        Text(spec.rowClues[r].map(String.init).joined(separator: " "))
                            .font(.system(size: isRegularWidth ? 16 : 13, weight: .bold))
                            .frame(width: rowClueWidth, height: cellSize, alignment: .trailing)
                            .padding(.trailing, 4)
                        ForEach(0..<spec.cols, id: \.self) { c in
                            Button {
                                guard !solved && !isLost else { return }
                                let next = (grid[r][c] + 1) % 3
                                if next == 1 && spec.solution[r][c] == 0 {
                                    mistakes += 1
                                    if mistakes >= maxMistakes {
                                        isLost = true
                                        grid = spec.solution
                                        if !hasRecordedOutcome {
                                            hasRecordedOutcome = true
                                            let secs = elapsedNow()
                                            frozenElapsedSeconds = secs
                                            onComplete?(false, secs)
                                        }
                                        status = "Game Over — \(maxMistakes)/\(maxMistakes) mistakes reached. Loss recorded."
                                    } else {
                                        grid[r][c] = 2
                                        status = "Wrong shade at Row \(r + 1), Col \(c + 1) — marked × (Mistake \(mistakes)/\(maxMistakes))."
                                    }
                                    return
                                }
                                grid[r][c] = next
                            } label: {
                                ZStack {
                                    RoundedRectangle(cornerRadius: max(6, cellSize * 0.12), style: .continuous)
                                        .fill(grid[r][c] == 1 ? PuzzleDesignTokens.accentBrandLight : Color.gray.opacity(0.14))
                                    if grid[r][c] == 2 {
                                        Image(systemName: "xmark")
                                            .font(.system(size: max(14, cellSize * 0.34), weight: .bold))
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .frame(width: cellSize, height: cellSize)
                                .dokus3DTile(
                                    cornerRadius: max(6, cellSize * 0.12),
                                    borderColor: grid[r][c] == 1 ? PuzzleDesignTokens.accentBrandLight.opacity(0.9) : Color.primary.opacity(0.28),
                                    borderWidth: 1,
                                    depth: 1.75
                                )
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .disabled(solved || isLost)
                        }
                    }
                }
            }
            .padding(isRegularWidth ? 16 : 12)
            .dokus3DBoard(tint: PuzzleDesignTokens.accentBrandLight, cornerRadius: 16)
            .disabled(solved || isLost)

            HStack(spacing: 8) {
                Button("Reset") {
                    grid = spec.initialGrid
                    solved = false
                    isLost = false
                    hasRecordedOutcome = false
                    hintsUsed = 0
                    mistakes = 0
                    gameStartDate = Date()
                    frozenElapsedSeconds = nil
                    status = "Board reset."
                }
                .buttonStyle(DokusSecondaryButtonStyle())

                Button("New", action: onNewGame)
                    .buttonStyle(DokusSecondaryButtonStyle())

                Button("Give Up") {
                    grid = spec.solution
                    if !hasRecordedOutcome {
                        hasRecordedOutcome = true
                        let secs = elapsedNow()
                        frozenElapsedSeconds = secs
                        onComplete?(false, secs)
                    }
                    status = "Loss recorded. Solution revealed."
                }
                .buttonStyle(DokusSecondaryButtonStyle(tint: .red))
                .disabled(solved || isLost)

                Button("Overlap Hint") {
                    guard hintsUsed < maxHints else {
                        status = "Hint limit reached (\(maxHints)/\(maxHints) used this game)."
                        return
                    }
                    for r in 0..<spec.rows {
                        for c in 0..<spec.cols where spec.solution[r][c] == 1 && grid[r][c] != 1 {
                            hintsUsed += 1
                            if hintsUsed >= maxHints {
                                isLost = true
                                if !hasRecordedOutcome {
                                    hasRecordedOutcome = true
                                    let secs = elapsedNow()
                                    frozenElapsedSeconds = secs
                                    onComplete?(false, secs)
                                }
                                status = "Game Over — 5/5 hints used. Loss recorded."
                                return
                            }
                            grid[r][c] = 1
                            status = "Overlap Rule: shaded forced cell Row \(r + 1), Col \(c + 1) (\(maxHints - hintsUsed) left)."
                            return
                        }
                    }
                }
                .disabled(hintsUsed >= maxHints || solved || isLost)
                .buttonStyle(DokusSecondaryButtonStyle())

                Button("Check") {
                    let binary = grid.map { $0.map { $0 == 1 ? 1 : 0 } }
                    let raw = VisualLoopValidators.validateNonogram(grid: binary, rowClues: spec.rowClues, colClues: spec.colClues)
                    let res = RuleMessageStandard.format(gameName: "Nonograms (Picross)", result: raw)
                    solved = res.valid
                    if res.valid && !hasRecordedOutcome {
                        hasRecordedOutcome = true
                        let secs = elapsedNow()
                        frozenElapsedSeconds = secs
                        onComplete?(true, secs)
                    }
                    status = res.valid ? RuleMessageStandard.solvedBanner(gameName: "Nonograms (Picross)") : (res.errors.first ?? "Check clues.")
                }
                .disabled(solved || isLost)
                .buttonStyle(DokusPrimaryButtonStyle(tint: solved ? .green : PuzzleDesignTokens.accentBrandLight))
            }
            Text(status).font(.footnote).foregroundStyle(solved ? .green : .secondary)
        }
        .padding()
        .frame(maxWidth: .infinity)
        }
        .trackAvailableWidth($availableWidth)
    }
}

// MARK: - 3. Slitherlink Playable Board (Drawn + Eliminated 'X' Marks)

public struct SlitherlinkGameView: View {
    public let spec: SlitherlinkSpec
    public let onComplete: ((Bool, Int) -> Void)?
    public let onNewGame: () -> Void
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var edgeStates: [GridEdge: Int] = [:] // 0=empty, 1=drawn, 2=eliminated (X)
    @State private var status = "Tap edges to cycle: Line → × (eliminated) → Empty."
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecordedOutcome = false
    @State private var hintsUsed = 0
    @State private var mistakes = 0
    private let maxHints = 5
    private let maxMistakes = 5
    @State private var gameStartDate = Date()
    @State private var frozenElapsedSeconds: Int?
    @State private var availableWidth: CGFloat = 0

    private var isRegularWidth: Bool { horizontalSizeClass == .regular }
    private var gutterSize: CGFloat { isRegularWidth ? 34 : 30 }
    private var dotSize: CGFloat { isRegularWidth ? 14 : 12 }

    private var unitSize: CGFloat {
        let fallbackWidth: CGFloat = isRegularWidth ? 760 : 390
        let width = availableWidth > 0 ? availableWidth : fallbackWidth
        return PuzzleBoardSizing.gridUnit(
            availableWidth: width,
            segments: spec.cols,
            gutter: gutterSize,
            chromeWidth: 56,
            maxBoardSide: isRegularWidth ? 440 : 346,
            minUnit: 48,
            maxUnit: isRegularWidth ? 98 : 88
        )
    }

    private func elapsedNow() -> Int {
        frozenElapsedSeconds ?? max(0, Int(Date().timeIntervalSince(gameStartDate)))
    }

    public init(spec: SlitherlinkSpec, onComplete: ((Bool, Int) -> Void)? = nil, onNewGame: @escaping () -> Void = {}) {
        self.spec = spec
        self.onComplete = onComplete
        self.onNewGame = onNewGame
        var initial: [GridEdge: Int] = [:]
        for e in spec.initialEdges { initial[e] = 1 }
        _edgeStates = State(initialValue: initial)
    }

    public var body: some View {
        ScrollView {
        VStack(spacing: 12) {
            LiveSolveTimerCard(
                puzzleName: "Slitherlink",
                startDate: gameStartDate,
                isPaused: frozenElapsedSeconds != nil,
                frozenSeconds: frozenElapsedSeconds,
                mistakes: mistakes,
                maxMistakes: maxMistakes,
                hintsRemaining: maxHints - hintsUsed,
                maxHints: maxHints,
                showsPuzzleInfo: false
            )
                .padding(.horizontal)

            VStack(spacing: 0) {
                ForEach(0...spec.rows, id: \.self) { r in
                    HStack(spacing: 0) {
                        ForEach(0...spec.cols, id: \.self) { c in
                            Circle()
                                .fill(Color.primary)
                                .overlay(Circle().stroke(Color.white.opacity(0.55), lineWidth: 1))
                                .shadow(color: Color.black.opacity(0.25), radius: 1.5, x: 0, y: 1)
                                .frame(width: dotSize, height: dotSize)
                                .frame(width: gutterSize, height: gutterSize)
                            if c < spec.cols {
                                let edge = GridEdge(GridCoord(r, c), GridCoord(r, c + 1))
                                let state = edgeStates[edge, default: 0]
                                Button {
                                    cycle(edge)
                                } label: {
                                    ZStack {
                                        Color.clear
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(state == 1 ? PuzzleDesignTokens.accentBrandLight : Color.gray.opacity(0.22))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 4)
                                                    .stroke(state == 1 ? Color.white.opacity(0.45) : Color.primary.opacity(0.18), lineWidth: 0.75)
                                            )
                                            .shadow(color: state == 1 ? PuzzleDesignTokens.accentBrandLight.opacity(0.35) : .clear, radius: 2, x: 0, y: 1)
                                            .frame(width: unitSize, height: state == 1 ? (isRegularWidth ? 8 : 7) : 3)
                                        if state == 2 {
                                            Image(systemName: "xmark")
                                                .font(.system(size: isRegularWidth ? 13 : 11, weight: .bold))
                                                .foregroundStyle(.red)
                                        }
                                    }
                                    .frame(width: unitSize, height: gutterSize)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    if r < spec.rows {
                        HStack(spacing: 0) {
                            ForEach(0...spec.cols, id: \.self) { c in
                                let edge = GridEdge(GridCoord(r, c), GridCoord(r + 1, c))
                                let state = edgeStates[edge, default: 0]
                                Button {
                                    cycle(edge)
                                } label: {
                                    ZStack {
                                        Color.clear
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(state == 1 ? PuzzleDesignTokens.accentBrandLight : Color.gray.opacity(0.22))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 4)
                                                    .stroke(state == 1 ? Color.white.opacity(0.45) : Color.primary.opacity(0.18), lineWidth: 0.75)
                                            )
                                            .shadow(color: state == 1 ? PuzzleDesignTokens.accentBrandLight.opacity(0.35) : .clear, radius: 2, x: 0, y: 1)
                                            .frame(width: state == 1 ? (isRegularWidth ? 8 : 7) : 3, height: unitSize)
                                        if state == 2 {
                                            Image(systemName: "xmark")
                                                .font(.system(size: isRegularWidth ? 13 : 11, weight: .bold))
                                                .foregroundStyle(.red)
                                        }
                                    }
                                    .frame(width: gutterSize, height: unitSize)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                if c < spec.cols {
                                    Text(spec.clues[GridCoord(r, c)].map(String.init) ?? "")
                                        .font(.system(size: max(20, min(32, unitSize * 0.36)), weight: .bold, design: .rounded))
                                        .frame(width: unitSize, height: unitSize)
                                }
                            }
                        }
                    }
                }
            }
            .padding(isRegularWidth ? 16 : 12)
            .dokus3DBoard(tint: PuzzleDesignTokens.accentBrandLight, cornerRadius: 16)
            .disabled(solved || isLost)

            HStack(spacing: 8) {
                Button("Reset") {
                    var initial: [GridEdge: Int] = [:]
                    for e in spec.initialEdges { initial[e] = 1 }
                    edgeStates = initial
                    solved = false
                    isLost = false
                    hasRecordedOutcome = false
                    hintsUsed = 0
                    mistakes = 0
                    gameStartDate = Date()
                    frozenElapsedSeconds = nil
                    status = "Loop reset."
                }
                .buttonStyle(DokusSecondaryButtonStyle())

                Button("New", action: onNewGame)
                    .buttonStyle(DokusSecondaryButtonStyle())

                Button("Give Up") {
                    var sol: [GridEdge: Int] = [:]
                    for e in spec.solutionEdges { sol[e] = 1 }
                    edgeStates = sol
                    if !hasRecordedOutcome {
                        hasRecordedOutcome = true
                        let secs = elapsedNow()
                        frozenElapsedSeconds = secs
                        onComplete?(false, secs)
                    }
                    status = "Loss recorded. Loop revealed."
                }
                .buttonStyle(DokusSecondaryButtonStyle(tint: .red))
                .disabled(solved || isLost)

                Button("Loop Hint") {
                    guard hintsUsed < maxHints else {
                        status = "Hint limit reached (\(maxHints)/\(maxHints) used this game)."
                        return
                    }
                    if let next = spec.solutionEdges.first(where: { edgeStates[$0, default: 0] != 1 }) {
                        hintsUsed += 1
                        if hintsUsed >= maxHints {
                            isLost = true
                            if !hasRecordedOutcome {
                                hasRecordedOutcome = true
                                let secs = elapsedNow()
                                frozenElapsedSeconds = secs
                                onComplete?(false, secs)
                            }
                            status = "Game Over — 5/5 hints used. Loss recorded."
                            return
                        }
                        edgeStates[next] = 1
                        status = "Added forced loop segment Row \(next.a.row + 1), Col \(next.a.col + 1) (\(maxHints - hintsUsed) left)."
                    }
                }
                .disabled(hintsUsed >= maxHints || solved || isLost)
                .buttonStyle(DokusSecondaryButtonStyle())

                Button("Check Loop") {
                    let drawn = edgeStates.compactMap { $0.value == 1 ? $0.key : nil }
                    let raw = VisualLoopValidators.validateSlitherlink(cellClues: spec.clues, edges: drawn)
                    let res = RuleMessageStandard.format(gameName: "Slitherlink", result: raw)
                    solved = res.valid
                    if res.valid && !hasRecordedOutcome {
                        hasRecordedOutcome = true
                        let secs = elapsedNow()
                        frozenElapsedSeconds = secs
                        onComplete?(true, secs)
                    }
                    status = res.valid ? RuleMessageStandard.solvedBanner(gameName: "Slitherlink") : (res.errors.first ?? "Keep connecting.")
                }
                .disabled(solved || isLost)
                .buttonStyle(DokusPrimaryButtonStyle(tint: solved ? .green : PuzzleDesignTokens.accentBrandLight))
            }
            Text(status).font(.footnote).foregroundStyle(solved ? .green : .secondary)
        }
        .padding()
        .frame(maxWidth: .infinity)
        }
        .trackAvailableWidth($availableWidth)
    }

    private func cycle(_ edge: GridEdge) {
        guard !solved && !isLost else { return }
        let next = (edgeStates[edge, default: 0] + 1) % 3
        if next == 1 && !spec.solutionEdges.contains(edge) {
            mistakes += 1
            if mistakes >= maxMistakes {
                isLost = true
                var sol: [GridEdge: Int] = [:]
                for e in spec.solutionEdges { sol[e] = 1 }
                edgeStates = sol
                if !hasRecordedOutcome {
                    hasRecordedOutcome = true
                    let secs = elapsedNow()
                    frozenElapsedSeconds = secs
                    onComplete?(false, secs)
                }
                status = "Game Over — \(maxMistakes)/\(maxMistakes) mistakes reached. Loss recorded."
            } else {
                edgeStates[edge] = 2
                status = "Wrong edge at Row \(edge.a.row + 1), Col \(edge.a.col + 1) — marked × (Mistake \(mistakes)/\(maxMistakes))."
            }
            return
        }
        edgeStates[edge] = next
    }
}

// MARK: - 4. Nurikabe Playable Board

public struct NurikabeGameView: View {
    public let spec: NurikabeSpec
    public let onComplete: ((Bool, Int) -> Void)?
    public let onNewGame: () -> Void
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var shaded: [[Int]]
    @State private var status = "Tap unnumbered cells to shade the connected sea (no 2x2 blocks)."
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecordedOutcome = false
    @State private var hintsUsed = 0
    @State private var mistakes = 0
    private let maxHints = 5
    private let maxMistakes = 5
    @State private var gameStartDate = Date()
    @State private var frozenElapsedSeconds: Int?
    @State private var availableWidth: CGFloat = 0

    private var isRegularWidth: Bool { horizontalSizeClass == .regular }
    private var gridSpacing: CGFloat { isRegularWidth ? 6 : 4 }

    private var cellSize: CGFloat {
        let fallbackWidth: CGFloat = isRegularWidth ? 760 : 390
        let width = availableWidth > 0 ? availableWidth : fallbackWidth
        return PuzzleBoardSizing.cellSide(
            availableWidth: width,
            columns: spec.cols,
            spacing: gridSpacing,
            chromeWidth: 48,
            maxBoardSide: isRegularWidth ? 440 : 340,
            minCell: 48,
            maxCell: isRegularWidth ? 88 : 80
        )
    }

    private func elapsedNow() -> Int {
        frozenElapsedSeconds ?? max(0, Int(Date().timeIntervalSince(gameStartDate)))
    }

    public init(spec: NurikabeSpec, onComplete: ((Bool, Int) -> Void)? = nil, onNewGame: @escaping () -> Void = {}) {
        self.spec = spec
        self.onComplete = onComplete
        self.onNewGame = onNewGame
        _shaded = State(initialValue: spec.initialShaded)
    }

    public var body: some View {
        ScrollView {
        VStack(spacing: 12) {
            LiveSolveTimerCard(
                puzzleName: "Nurikabe",
                startDate: gameStartDate,
                isPaused: frozenElapsedSeconds != nil,
                frozenSeconds: frozenElapsedSeconds,
                mistakes: mistakes,
                maxMistakes: maxMistakes,
                hintsRemaining: maxHints - hintsUsed,
                maxHints: maxHints,
                showsPuzzleInfo: false
            )
                .padding(.horizontal)

            VStack(spacing: gridSpacing) {
                ForEach(0..<spec.rows, id: \.self) { r in
                    HStack(spacing: gridSpacing) {
                        ForEach(0..<spec.cols, id: \.self) { c in
                            let clue = spec.clues[GridCoord(r, c)]
                            Button {
                                guard !solved && !isLost, clue == nil else { return }
                                let next = shaded[r][c] == 0 ? 1 : 0
                                if next == 1 && spec.solutionShaded[r][c] == 0 {
                                    mistakes += 1
                                    if mistakes >= maxMistakes {
                                        isLost = true
                                        shaded = spec.solutionShaded
                                        if !hasRecordedOutcome {
                                            hasRecordedOutcome = true
                                            let secs = elapsedNow()
                                            frozenElapsedSeconds = secs
                                            onComplete?(false, secs)
                                        }
                                        status = "Game Over — \(maxMistakes)/\(maxMistakes) mistakes reached. Loss recorded."
                                    } else {
                                        status = "Wrong sea cell at Row \(r + 1), Col \(c + 1) (Mistake \(mistakes)/\(maxMistakes))."
                                    }
                                    return
                                }
                                shaded[r][c] = next
                            } label: {
                                ZStack {
                                    RoundedRectangle(cornerRadius: max(8, cellSize * 0.14), style: .continuous)
                                        .fill(shaded[r][c] == 1 ? Color.primary.opacity(0.85) : Color.gray.opacity(0.14))
                                    if let clue {
                                        Text("\(clue)")
                                            .font(.system(size: max(18, min(28, cellSize * 0.34)), weight: .bold, design: .rounded))
                                            .foregroundStyle(.primary)
                                    }
                                }
                                .frame(width: cellSize, height: cellSize)
                                .dokus3DTile(
                                    cornerRadius: max(8, cellSize * 0.14),
                                    borderColor: clue != nil ? PuzzleDesignTokens.accentBrandLight.opacity(0.65) : Color.primary.opacity(0.28),
                                    borderWidth: clue != nil ? 1.5 : 1,
                                    depth: 2
                                )
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(isRegularWidth ? 16 : 12)
            .dokus3DBoard(tint: PuzzleDesignTokens.accentBrandLight, cornerRadius: 16)

            HStack(spacing: 8) {
                Button("Reset") {
                    shaded = spec.initialShaded
                    solved = false
                    isLost = false
                    hasRecordedOutcome = false
                    hintsUsed = 0
                    mistakes = 0
                    gameStartDate = Date()
                    frozenElapsedSeconds = nil
                    status = "Board reset."
                }
                .buttonStyle(DokusSecondaryButtonStyle())

                Button("New", action: onNewGame)
                    .buttonStyle(DokusSecondaryButtonStyle())

                Button("Give Up") {
                    shaded = spec.solutionShaded
                    if !hasRecordedOutcome {
                        hasRecordedOutcome = true
                        let secs = elapsedNow()
                        frozenElapsedSeconds = secs
                        onComplete?(false, secs)
                    }
                    status = "Loss recorded. Sea revealed."
                }
                .buttonStyle(DokusSecondaryButtonStyle(tint: .red))
                .disabled(solved || isLost)

                Button("Sea Hint") {
                    guard hintsUsed < maxHints else {
                        status = "Hint limit reached (\(maxHints)/\(maxHints) used this game)."
                        return
                    }
                    for r in 0..<spec.rows {
                        for c in 0..<spec.cols where spec.solutionShaded[r][c] == 1 && shaded[r][c] == 0 {
                            hintsUsed += 1
                            if hintsUsed >= maxHints {
                                isLost = true
                                if !hasRecordedOutcome {
                                    hasRecordedOutcome = true
                                    let secs = elapsedNow()
                                    frozenElapsedSeconds = secs
                                    onComplete?(false, secs)
                                }
                                status = "Game Over — 5/5 hints used. Loss recorded."
                                return
                            }
                            shaded[r][c] = 1
                            status = "Island-1 / Separation Rule: shaded sea cell Row \(r + 1), Col \(c + 1) (\(maxHints - hintsUsed) left)."
                            return
                        }
                    }
                }
                .disabled(hintsUsed >= maxHints || solved || isLost)
                .buttonStyle(DokusSecondaryButtonStyle())

                Button("Check") {
                    let raw = VisualLoopValidators.validateNurikabe(shaded: shaded, clues: spec.clues)
                    let res = RuleMessageStandard.format(gameName: "Nurikabe", result: raw)
                    solved = res.valid
                    if res.valid && !hasRecordedOutcome {
                        hasRecordedOutcome = true
                        let secs = elapsedNow()
                        frozenElapsedSeconds = secs
                        onComplete?(true, secs)
                    }
                    status = res.valid ? RuleMessageStandard.solvedBanner(gameName: "Nurikabe") : (res.errors.first ?? "Check islands/2x2 blocks.")
                }
                .buttonStyle(DokusPrimaryButtonStyle(tint: solved ? .green : PuzzleDesignTokens.accentBrandLight))
            }
            Text(status).font(.footnote).foregroundStyle(solved ? .green : .secondary)
        }
        .padding()
        .frame(maxWidth: .infinity)
        }
        .trackAvailableWidth($availableWidth)
    }
}

// MARK: - 5. Hashi (Bridges) Spatial 2D Playable Board (All Orthogonal Island Pairs)

public struct HashiGameView: View {
    public let spec: HashiSpec
    public let onComplete: ((Bool, Int) -> Void)?
    public let onNewGame: () -> Void
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var bridgeCounts: [GridEdge: Int] = [:]
    @State private var status = "Tap between islands to cycle 0 -> 1 -> 2 bridges."
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecordedOutcome = false
    @State private var hintsUsed = 0
    @State private var mistakes = 0
    private let maxHints = 5
    private let maxMistakes = 5
    @State private var gameStartDate = Date()
    @State private var frozenElapsedSeconds: Int?
    @State private var availableWidth: CGFloat = 0

    private var isRegularWidth: Bool { horizontalSizeClass == .regular }
    private var gridSpacing: CGFloat { isRegularWidth ? 6 : 4 }

    private var cellSize: CGFloat {
        let fallbackWidth: CGFloat = isRegularWidth ? 760 : 390
        let width = availableWidth > 0 ? availableWidth : fallbackWidth
        return PuzzleBoardSizing.cellSide(
            availableWidth: width,
            columns: spec.cols,
            spacing: gridSpacing,
            chromeWidth: 48,
            maxBoardSide: isRegularWidth ? 440 : 340,
            minCell: 48,
            maxCell: isRegularWidth ? 88 : 80
        )
    }

    private var bridgeThickness: CGFloat {
        max(5, min(9, (cellSize * 0.095).rounded()))
    }

    private func elapsedNow() -> Int {
        frozenElapsedSeconds ?? max(0, Int(Date().timeIntervalSince(gameStartDate)))
    }

    private let adjacentPairs: [(a: GridCoord, b: GridCoord)]

    public init(spec: HashiSpec, onComplete: ((Bool, Int) -> Void)? = nil, onNewGame: @escaping () -> Void = {}) {
        self.spec = spec
        self.onComplete = onComplete
        self.onNewGame = onNewGame

        // Enumerate ALL orthogonal adjacent island pairs (including non-solution 0-bridge pairs)
        var pairs: [(GridCoord, GridCoord)] = []
        for r in 0..<spec.rows {
            var lastCol: Int?
            for c in 0..<spec.cols where spec.islands[GridCoord(r, c)] != nil {
                if let prev = lastCol { pairs.append((GridCoord(r, prev), GridCoord(r, c))) }
                lastCol = c
            }
        }
        for c in 0..<spec.cols {
            var lastRow: Int?
            for r in 0..<spec.rows where spec.islands[GridCoord(r, c)] != nil {
                if let prev = lastRow { pairs.append((GridCoord(prev, c), GridCoord(r, c))) }
                lastRow = r
            }
        }
        self.adjacentPairs = pairs

        var initial: [GridEdge: Int] = [:]
        for (idx, count) in spec.initialBridges where idx < spec.solutionBridges.count {
            let br = spec.solutionBridges[idx]
            initial[GridEdge(br.a, br.b)] = count
        }
        _bridgeCounts = State(initialValue: initial)
    }

    private func bridgeBetweenRow(_ r: Int, _ c: Int) -> GridEdge? {
        for (a, b) in adjacentPairs where a.row == r && b.row == r && min(a.col, b.col) < c && c < max(a.col, b.col) {
            return GridEdge(a, b)
        }
        return nil
    }

    private func bridgeBetweenCol(_ r: Int, _ c: Int) -> GridEdge? {
        for (a, b) in adjacentPairs where a.col == c && b.col == c && min(a.row, b.row) < r && r < max(a.row, b.row) {
            return GridEdge(a, b)
        }
        return nil
    }

    public var body: some View {
        ScrollView {
        VStack(spacing: 12) {
            LiveSolveTimerCard(
                puzzleName: "Hashi (Bridges)",
                startDate: gameStartDate,
                isPaused: frozenElapsedSeconds != nil,
                frozenSeconds: frozenElapsedSeconds,
                mistakes: mistakes,
                maxMistakes: maxMistakes,
                hintsRemaining: maxHints - hintsUsed,
                maxHints: maxHints,
                showsPuzzleInfo: false
            )
                .padding(.horizontal)

            VStack(spacing: gridSpacing) {
                ForEach(0..<spec.rows, id: \.self) { r in
                    HStack(spacing: gridSpacing) {
                        ForEach(0..<spec.cols, id: \.self) { c in
                            let coord = GridCoord(r, c)
                            if let deg = spec.islands[coord] {
                                ZStack {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [Color.white.opacity(0.35), PuzzleDesignTokens.accentBrandLight.opacity(0.18)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .overlay(Circle().stroke(PuzzleDesignTokens.accentBrandLight, lineWidth: 2))
                                        .shadow(color: PuzzleDesignTokens.accentBrandLight.opacity(0.25), radius: 3, x: 0, y: 2)
                                    Text("\(deg)")
                                        .font(.system(size: max(20, min(30, cellSize * 0.36)), weight: .bold, design: .rounded))
                                }
                                .frame(width: cellSize, height: cellSize)
                            } else if let edge = bridgeBetweenRow(r, c) {
                                let count = bridgeCounts[edge, default: 0]
                                Button {
                                    cycleHashiBridge(edge)
                                } label: {
                                    VStack(spacing: max(4, cellSize * 0.08)) {
                                        if count >= 1 {
                                            RoundedRectangle(cornerRadius: 2).fill(PuzzleDesignTokens.accentBrandLight)
                                                .overlay(RoundedRectangle(cornerRadius: 2).stroke(Color.white.opacity(0.45), lineWidth: 0.75))
                                                .shadow(color: PuzzleDesignTokens.accentBrandLight.opacity(0.3), radius: 2, x: 0, y: 1)
                                                .frame(height: bridgeThickness)
                                        }
                                        if count == 2 {
                                            RoundedRectangle(cornerRadius: 2).fill(PuzzleDesignTokens.accentBrandLight)
                                                .overlay(RoundedRectangle(cornerRadius: 2).stroke(Color.white.opacity(0.45), lineWidth: 0.75))
                                                .shadow(color: PuzzleDesignTokens.accentBrandLight.opacity(0.3), radius: 2, x: 0, y: 1)
                                                .frame(height: bridgeThickness)
                                        }
                                        if count == 0 { Rectangle().fill(Color.gray.opacity(0.25)).frame(height: 3) }
                                    }
                                    .frame(width: cellSize, height: cellSize)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            } else if let edge = bridgeBetweenCol(r, c) {
                                let count = bridgeCounts[edge, default: 0]
                                Button {
                                    cycleHashiBridge(edge)
                                } label: {
                                    HStack(spacing: max(4, cellSize * 0.08)) {
                                        if count >= 1 {
                                            RoundedRectangle(cornerRadius: 2).fill(PuzzleDesignTokens.accentBrandLight)
                                                .overlay(RoundedRectangle(cornerRadius: 2).stroke(Color.white.opacity(0.45), lineWidth: 0.75))
                                                .shadow(color: PuzzleDesignTokens.accentBrandLight.opacity(0.3), radius: 2, x: 0, y: 1)
                                                .frame(width: bridgeThickness)
                                        }
                                        if count == 2 {
                                            RoundedRectangle(cornerRadius: 2).fill(PuzzleDesignTokens.accentBrandLight)
                                                .overlay(RoundedRectangle(cornerRadius: 2).stroke(Color.white.opacity(0.45), lineWidth: 0.75))
                                                .shadow(color: PuzzleDesignTokens.accentBrandLight.opacity(0.3), radius: 2, x: 0, y: 1)
                                                .frame(width: bridgeThickness)
                                        }
                                        if count == 0 { Rectangle().fill(Color.gray.opacity(0.25)).frame(width: 3) }
                                    }
                                    .frame(width: cellSize, height: cellSize)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            } else {
                                Color.clear.frame(width: cellSize, height: cellSize)
                            }
                        }
                    }
                }
            }
            .padding(isRegularWidth ? 16 : 12)
            .dokus3DBoard(tint: PuzzleDesignTokens.accentBrandLight, cornerRadius: 16)
            .disabled(solved || isLost)

            HStack(spacing: 8) {
                Button("Reset") {
                    var initial: [GridEdge: Int] = [:]
                    for (idx, count) in spec.initialBridges where idx < spec.solutionBridges.count {
                        let br = spec.solutionBridges[idx]
                        initial[GridEdge(br.a, br.b)] = count
                    }
                    bridgeCounts = initial
                    solved = false
                    isLost = false
                    hasRecordedOutcome = false
                    hintsUsed = 0
                    mistakes = 0
                    gameStartDate = Date()
                    frozenElapsedSeconds = nil
                    status = "Bridges reset."
                }
                .buttonStyle(DokusSecondaryButtonStyle())

                Button("New", action: onNewGame)
                    .buttonStyle(DokusSecondaryButtonStyle())

                Button("Give Up") {
                    isLost = true
                    var sol: [GridEdge: Int] = [:]
                    for br in spec.solutionBridges { sol[GridEdge(br.a, br.b)] = br.count }
                    bridgeCounts = sol
                    if !hasRecordedOutcome {
                        hasRecordedOutcome = true
                        let secs = elapsedNow()
                        frozenElapsedSeconds = secs
                        onComplete?(false, secs)
                    }
                    status = "Loss recorded. Bridges revealed."
                }
                .disabled(solved || isLost)
                .buttonStyle(DokusSecondaryButtonStyle(tint: .red))

                Button("Hint") {
                    guard hintsUsed < maxHints else {
                        status = "Hint limit reached (\(maxHints)/\(maxHints) used this game)."
                        return
                    }
                    for br in spec.solutionBridges {
                        let edge = GridEdge(br.a, br.b)
                        if bridgeCounts[edge, default: 0] != br.count {
                            hintsUsed += 1
                            if hintsUsed >= maxHints {
                                isLost = true
                                if !hasRecordedOutcome {
                                    hasRecordedOutcome = true
                                    let secs = elapsedNow()
                                    frozenElapsedSeconds = secs
                                    onComplete?(false, secs)
                                }
                                status = "Game Over — 5/5 hints used. Loss recorded."
                                return
                            }
                            bridgeCounts[edge] = br.count
                            status = "Capacity Saturation: set \(br.count) bridge(s) between Row \(br.a.row + 1), Col \(br.a.col + 1) and Row \(br.b.row + 1), Col \(br.b.col + 1) (\(maxHints - hintsUsed) left)."
                            return
                        }
                    }
                }
                .disabled(hintsUsed >= maxHints || solved || isLost)
                .buttonStyle(DokusSecondaryButtonStyle())

                Button("Check") {
                    guard !isLost else { return }
                    let active = bridgeCounts.compactMap { edge, c -> (GridCoord, GridCoord, Int)? in
                        c > 0 ? (edge.a, edge.b, c) : nil
                    }
                    let raw = VisualLoopValidators.validateHashi(islands: spec.islands, bridges: active)
                    let res = RuleMessageStandard.format(gameName: "Hashi", result: raw)
                    solved = res.valid
                    if res.valid && !hasRecordedOutcome {
                        hasRecordedOutcome = true
                        let secs = elapsedNow()
                        frozenElapsedSeconds = secs
                        onComplete?(true, secs)
                    }
                    status = res.valid ? RuleMessageStandard.solvedBanner(gameName: "Hashi") : (res.errors.first ?? "Check bridge counts.")
                }
                .disabled(solved || isLost)
                .buttonStyle(DokusPrimaryButtonStyle(tint: solved ? .green : PuzzleDesignTokens.accentBrandLight))
            }
            Text(status).font(.footnote).foregroundStyle(solved ? .green : .secondary)
        }
        .padding()
        .frame(maxWidth: .infinity)
        }
        .trackAvailableWidth($availableWidth)
    }

    private func cycleHashiBridge(_ edge: GridEdge) {
        guard !solved && !isLost else { return }
        let current = bridgeCounts[edge, default: 0]
        let expected = spec.solutionBridges.first(where: { GridEdge($0.a, $0.b) == edge })?.count ?? 0
        let next = (expected == 1 && current == 1) ? 0 : (current + 1) % 3
        if next > expected {
            mistakes += 1
            if mistakes >= maxMistakes {
                isLost = true
                var sol: [GridEdge: Int] = [:]
                for br in spec.solutionBridges { sol[GridEdge(br.a, br.b)] = br.count }
                bridgeCounts = sol
                if !hasRecordedOutcome {
                    hasRecordedOutcome = true
                    let secs = elapsedNow()
                    frozenElapsedSeconds = secs
                    onComplete?(false, secs)
                }
                status = "Game Over — \(maxMistakes)/\(maxMistakes) mistakes reached. Loss recorded."
            } else {
                status = "Wrong bridge placement (Mistake \(mistakes)/\(maxMistakes))."
            }
            return
        }
        bridgeCounts[edge] = next
    }
}

// MARK: - 6. Multi-Grid 21x21 Samurai Sudoku View

public struct SamuraiSudokuGameView: View {
    public let spec: SamuraiSpec
    public let onComplete: ((Bool, Int) -> Void)?
    public let onNewGame: () -> Void
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var grids: [String: [[Int]]]
    @State private var selected: (gridKey: String, row: Int, col: Int)?
    @State private var statusBanner = "Tap any empty cell on the 21×21 Samurai grid."
    @State private var isSolved = false
    @State private var isLost = false
    @State private var hasRecordedOutcome = false
    @State private var hintsUsed = 0
    @State private var mistakes = 0
    private let maxHints = 5
    private let maxMistakes = 5
    @State private var gameStartDate = Date()
    @State private var frozenElapsedSeconds: Int?

    private func elapsedNow() -> Int {
        frozenElapsedSeconds ?? max(0, Int(Date().timeIntervalSince(gameStartDate)))
    }

    public init(spec: SamuraiSpec, onComplete: ((Bool, Int) -> Void)? = nil, onNewGame: @escaping () -> Void = {}) {
        self.spec = spec
        self.onComplete = onComplete
        self.onNewGame = onNewGame
        _grids = State(initialValue: spec.initialGrids)
    }

    private func ownerAt(r21: Int, c21: Int) -> (key: String, r: Int, c: Int)? {
        if r21 >= 6 && r21 < 15 && c21 >= 6 && c21 < 15 { return ("center", r21 - 6, c21 - 6) }
        if r21 < 9 && c21 < 9 { return ("tl", r21, c21) }
        if r21 < 9 && c21 >= 12 { return ("tr", r21, c21 - 12) }
        if r21 >= 12 && c21 < 9 { return ("bl", r21 - 12, c21) }
        if r21 >= 12 && c21 >= 12 { return ("br", r21 - 12, c21 - 12) }
        return nil
    }

    private func isSharedBox(r21: Int, c21: Int) -> Bool {
        let inTopBottomOverlap = (r21 >= 6 && r21 < 9) || (r21 >= 12 && r21 < 15)
        let inLeftRightOverlap = (c21 >= 6 && c21 < 9) || (c21 >= 12 && c21 < 15)
        return inTopBottomOverlap && inLeftRightOverlap
    }

    private let gridKeys = ["tl", "tr", "center", "bl", "br"]

    private func gridName(_ key: String) -> String {
        switch key {
        case "tl": "Top-left grid"
        case "tr": "Top-right grid"
        case "center": "Center grid"
        case "bl": "Bottom-left grid"
        case "br": "Bottom-right grid"
        default: "Samurai grid"
        }
    }

    private func selectCell(gridKey: String, row: Int, column: Int) {
        guard let initial = spec.initialGrids[gridKey],
              initial.indices.contains(row),
              initial[row].indices.contains(column),
              initial[row][column] == 0 else { return }
        selected = (gridKey, row, column)
        statusBanner = "Selected \(gridName(gridKey).lowercased()), row \(row + 1), column \(column + 1). Choose a value below."
    }

    public var body: some View {
        VStack(spacing: 10) {
            LiveSolveTimerCard(
                puzzleName: "Samurai Sudoku (21×21)",
                startDate: gameStartDate,
                isPaused: frozenElapsedSeconds != nil,
                frozenSeconds: frozenElapsedSeconds,
                mistakes: mistakes,
                maxMistakes: maxMistakes,
                hintsRemaining: maxHints - hintsUsed,
                maxHints: maxHints,
                showsPuzzleInfo: false
            )
                .padding(.horizontal)

            Menu {
                ForEach(gridKeys, id: \.self) { gridKey in
                    Menu(gridName(gridKey)) {
                        ForEach(0..<9, id: \.self) { row in
                            Menu("Row \(row + 1)") {
                                ForEach(0..<9, id: \.self) { column in
                                    if spec.initialGrids[gridKey]?[row][column] == 0 {
                                        Button("Column \(column + 1)") {
                                            selectCell(gridKey: gridKey, row: row, column: column)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            } label: {
                Label("Choose Cell by Grid and Coordinates", systemImage: "list.bullet.rectangle")
                    .frame(maxWidth: .infinity, minHeight: PuzzleDesignTokens.minTapTarget)
            }
            .buttonStyle(DokusSecondaryButtonStyle())
            .frame(maxWidth: 320)
            .accessibilityHint("Choose one of the five Samurai grids, then select an editable row and column without tapping the small board cell.")
            .disabled(isSolved || isLost)

            let isRegularWidth = horizontalSizeClass == .regular
            let samuraiCell: CGFloat = isRegularWidth ? 34 : 24
            ScrollView([.horizontal, .vertical]) {
                VStack(spacing: 1) {
                    ForEach(0..<21, id: \.self) { r in
                        HStack(spacing: 1) {
                            ForEach(0..<21, id: \.self) { c in
                                if let owner = ownerAt(r21: r, c21: c) {
                                    let val = grids[owner.key]?[owner.r][owner.c] ?? 0
                                    let isGiven = (spec.initialGrids[owner.key]?[owner.r][owner.c] ?? 0) != 0
                                    let isSel = selected?.gridKey == owner.key && selected?.row == owner.r && selected?.col == owner.c
                                    Button {
                                        if !isGiven {
                                            selected = (owner.key, owner.r, owner.c)
                                        }
                                    } label: {
                                        Text(val == 0 ? "" : "\(val)")
                                            .font(.system(size: isRegularWidth ? 16 : 11, weight: isGiven ? .bold : .medium, design: .monospaced))
                                            .foregroundStyle(isGiven ? .primary : PuzzleDesignTokens.accentBrandLight)
                                            .frame(width: samuraiCell, height: samuraiCell)
                                            .background(isSel ? PuzzleDesignTokens.accentBrandLight.opacity(0.25) : (isSharedBox(r21: r, c21: c) ? PuzzleDesignTokens.accentGoldBright.opacity(0.18) : Color.gray.opacity(0.08)))
                                            .dokus3DTile(
                                                cornerRadius: 3,
                                                borderColor: isSel ? PuzzleDesignTokens.accentBrandLight : Color.gray.opacity(0.35),
                                                borderWidth: isSel ? 1.5 : 0.75,
                                                depth: 1
                                            )
                                            .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel(NumberGridCellAccessibility.label(
                                        row: owner.r,
                                        column: owner.c,
                                        value: val,
                                        isGiven: isGiven,
                                        isSelected: isSel,
                                        puzzleID: "samurai_sudoku",
                                        context: gridName(owner.key)
                                    ))
                                    .accessibilityHint(NumberGridCellAccessibility.hint(isGiven: isGiven))
                                    .accessibilityIdentifier("udokus.samurai.cell.\(owner.key).row\(owner.r + 1).column\(owner.c + 1)")
                                } else {
                                    Color.clear.frame(width: samuraiCell, height: samuraiCell)
                                }
                            }
                        }
                    }
                }
                .padding(8)
            }
            .frame(maxHeight: isRegularWidth ? 560 : 360)
            .dokus3DBoard(tint: PuzzleDesignTokens.accentBrandLight, cornerRadius: 14)
            .padding(.horizontal, 8)
            .disabled(isSolved || isLost)

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3),
                spacing: 8
            ) {
                ForEach(1...9, id: \.self) { num in
                    Button {
                        applySamuraiDigit(num)
                    } label: {
                        Text("\(num)")
                    }
                    .buttonStyle(DokusKeypadButtonStyle())
                    .accessibilityLabel("Enter \(num)")
                    .accessibilityHint("Places \(num) in the selected Samurai Sudoku cell.")
                }
            }
            .frame(maxWidth: 240)
            .padding(.horizontal)
            .disabled(isSolved || isLost)

            HStack(spacing: 8) {
                Button("Reset") {
                    grids = spec.initialGrids
                    isSolved = false
                    isLost = false
                    hasRecordedOutcome = false
                    hintsUsed = 0
                    mistakes = 0
                    gameStartDate = Date()
                    frozenElapsedSeconds = nil
                    statusBanner = "Samurai grids reset."
                }
                .buttonStyle(DokusSecondaryButtonStyle())
                .disabled(selected == nil || isSolved || isLost)

                Button("Hint") {
                    applySamuraiHint()
                }
                .disabled(hintsUsed >= maxHints || isSolved || isLost)
                .buttonStyle(DokusSecondaryButtonStyle())

                Button("Give Up") {
                    grids = spec.solutionGrids
                    if !hasRecordedOutcome {
                        hasRecordedOutcome = true
                        let secs = elapsedNow()
                        frozenElapsedSeconds = secs
                        onComplete?(false, secs)
                    }
                    statusBanner = "Loss recorded. All 5 grids revealed."
                }
                .buttonStyle(DokusSecondaryButtonStyle(tint: .red))
                .disabled(isSolved || isLost)

                Button("Check All 5") {
                    let emptyCount = grids.values.reduce(0) { acc, g in
                        acc + g.reduce(0) { rAcc, row in rAcc + row.filter { $0 == 0 }.count }
                    }
                    if emptyCount > 0 {
                        let res = RuleMessageStandard.incomplete(gameName: "Samurai Sudoku", emptyCount: emptyCount)
                        statusBanner = res.errors.first ?? "Incomplete."
                        return
                    }
                    let raw = SudokuVariantValidators.validateSamuraiSudoku(grids)
                    let res = RuleMessageStandard.format(gameName: "Samurai Sudoku", result: raw)
                    isSolved = res.valid
                    if res.valid && !hasRecordedOutcome {
                        hasRecordedOutcome = true
                        let secs = elapsedNow()
                        frozenElapsedSeconds = secs
                        onComplete?(true, secs)
                    }
                    statusBanner = res.valid ? RuleMessageStandard.solvedBanner(gameName: "Samurai Sudoku") : (res.errors.first ?? "Check grids.")
                }
                .disabled(isSolved || isLost)
                .buttonStyle(DokusPrimaryButtonStyle(tint: isSolved ? .green : PuzzleDesignTokens.accentBrandLight))

                Button("New", action: onNewGame)
                    .buttonStyle(DokusSecondaryButtonStyle())
            }
            .padding(.horizontal)

            Text(statusBanner).font(.footnote).foregroundStyle(isSolved ? .green : .secondary)
        }
    }

    private func setSamuraiCell(gridKey: String, row: Int, col: Int, value: Int) {
        grids[gridKey]?[row][col] = value
        // Propagate across shared 3x3 corner boxes
        let overlaps: [(String, Int, Int, String, Int, Int)] = [
            ("tl", 6, 6, "center", 0, 0),
            ("tr", 6, 0, "center", 0, 6),
            ("bl", 0, 6, "center", 6, 0),
            ("br", 0, 0, "center", 6, 6),
        ]
        for (g1, r1, c1, g2, r2, c2) in overlaps {
            if gridKey == g1 && (r1..<(r1 + 3)).contains(row) && (c1..<(c1 + 3)).contains(col) {
                grids[g2]?[r2 + (row - r1)][c2 + (col - c1)] = value
            } else if gridKey == g2 && (r2..<(r2 + 3)).contains(row) && (c2..<(c2 + 3)).contains(col) {
                grids[g1]?[r1 + (row - r2)][c1 + (col - c2)] = value
            }
        }
    }

    private func recordSamuraiMistake(_ reason: String) {
        mistakes += 1
        if mistakes >= maxMistakes {
            isLost = true
            grids = spec.solutionGrids
            if !hasRecordedOutcome {
                hasRecordedOutcome = true
                let secs = elapsedNow()
                frozenElapsedSeconds = secs
                onComplete?(false, secs)
            }
            statusBanner = "Game Over — \(maxMistakes)/\(maxMistakes) mistakes reached. Loss recorded."
        } else {
            statusBanner = "\(reason) (Mistake \(mistakes)/\(maxMistakes))"
        }
    }

    private func applySamuraiDigit(_ num: Int) {
        guard !isSolved && !isLost else { return }
        guard (1...9).contains(num) else { return }
        guard let sel = selected else {
            statusBanner = "Select an empty cell first."
            return
        }
        if let grid = grids[sel.gridKey] {
            if grid[sel.row].enumerated().contains(where: { $0.offset != sel.col && $0.element == num }) {
                recordSamuraiMistake("Conflict: \(num) already appears in \(sel.gridKey.uppercased()) Row \(sel.row + 1).")
                return
            }
            if (0..<9).contains(where: { $0 != sel.row && grid[$0][sel.col] == num }) {
                recordSamuraiMistake("Conflict: \(num) already appears in \(sel.gridKey.uppercased()) Col \(sel.col + 1).")
                return
            }
            let br = (sel.row / 3) * 3, bc = (sel.col / 3) * 3
            for r in br..<(br + 3) {
                for c in bc..<(bc + 3) where (r != sel.row || c != sel.col) && grid[r][c] == num {
                    recordSamuraiMistake("Conflict: \(num) already appears in this 3×3 box.")
                    return
                }
            }
            if let expected = spec.solutionGrids[sel.gridKey]?[sel.row][sel.col], num != expected {
                recordSamuraiMistake("Wrong option \(num) in \(sel.gridKey.uppercased()) Row \(sel.row + 1), Col \(sel.col + 1).")
                return
            }
        }
        setSamuraiCell(gridKey: sel.gridKey, row: sel.row, col: sel.col, value: num)
        statusBanner = "Placed \(num) in \(sel.gridKey.uppercased()) Row \(sel.row + 1), Col \(sel.col + 1)."
    }

    private func applySamuraiHint() {
        guard hintsUsed < maxHints else {
            statusBanner = "Hint limit reached (\(maxHints)/\(maxHints) used this game)."
            return
        }
        for key in ["center", "tl", "tr", "bl", "br"] {
            guard let cur = grids[key], let sol = spec.solutionGrids[key] else { continue }
            for r in 0..<9 {
                for c in 0..<9 where cur[r][c] == 0 {
                    let val = sol[r][c]
                    hintsUsed += 1
                    if hintsUsed >= maxHints {
                        isLost = true
                        if !hasRecordedOutcome {
                            hasRecordedOutcome = true
                            let secs = elapsedNow()
                            frozenElapsedSeconds = secs
                            onComplete?(false, secs)
                        }
                        statusBanner = "Game Over — 5/5 hints used. Loss recorded."
                        return
                    }
                    setSamuraiCell(gridKey: key, row: r, col: c, value: val)
                    selected = (key, r, c)
                    statusBanner = "Hint: placed \(val) in \(key.uppercased()) Row \(r + 1), Col \(c + 1) (\(maxHints - hintsUsed) left)."
                    return
                }
            }
        }
        statusBanner = "No empty cells remaining — tap Check All 5!"
    }
}
