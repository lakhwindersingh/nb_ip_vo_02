import SwiftUI
import PuzzlePlatformKit

// MARK: - Unified Game Host

public struct PlayableGameHostView: View {
    public let entry: PuzzleEntry
    @State private var level: DifficultyLevel

    public init(entry: PuzzleEntry, level: DifficultyLevel = .beginner) {
        self.entry = entry
        _level = State(initialValue: level)
    }

    public var body: some View {
        VStack(spacing: 8) {
            Picker("Difficulty", selection: $level) {
                ForEach(DifficultyLevel.allCases) { lvl in
                    Text(lvl.displayName).tag(lvl)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            Group {
                if entry.id == "nonograms" {
                    NonogramGameView(spec: PlayableLibrary.nonogramSpec(level: level))
                        .id("nonograms-\(level.rawValue)")
                } else if entry.id == "slitherlink" {
                    SlitherlinkGameView(spec: PlayableLibrary.slitherlinkSpec(level: level))
                        .id("slitherlink-\(level.rawValue)")
                } else if entry.id == "nurikabe" {
                    NurikabeGameView(spec: PlayableLibrary.nurikabeSpec(level: level))
                        .id("nurikabe-\(level.rawValue)")
                } else if entry.id == "hashi" {
                    HashiGameView(spec: PlayableLibrary.hashiSpec(level: level))
                        .id("hashi-\(level.rawValue)")
                } else if let spec = PlayableLibrary.numberSpec(for: entry.id, level: level) {
                    NumberGridGameView(entry: entry, spec: spec)
                        .id("\(entry.id)-\(level.rawValue)")
                } else {
                    Text("Unsupported puzzle: \(entry.name)")
                }
            }
        }
        .navigationTitle(entry.name)
    }
}

// MARK: - 1. Mature Number & Variant Grid View (13 Games)

public struct NumberGridGameView: View {
    public let entry: PuzzleEntry
    public let spec: NumberPuzzleSpec

    @State private var grid: [[Int]]
    @State private var notes: [[Set<Int>]]
    @State private var selectedCell: GridCoord?
    @State private var pencilMode = false
    @State private var highContrast = false
    @State private var statusBanner: String = "Tap any empty cell and enter a value, or tap Hint."
    @State private var isSolved = false
    @State private var elapsedSeconds = 0

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    public init(entry: PuzzleEntry, spec: NumberPuzzleSpec) {
        self.entry = entry
        self.spec = spec
        _grid = State(initialValue: spec.initialGrid)
        _notes = State(initialValue: Array(repeating: Array(repeating: Set<Int>(), count: spec.size), count: spec.size))
    }

    private var cellSize: CGFloat {
        spec.size >= 9 ? 38 : (spec.size >= 5 ? 52 : 62)
    }

    private let colorkuColors: [Color] = [
        .clear, .red, .orange, .yellow, .green, .mint, .teal, .blue, .indigo, .purple
    ]

    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                LiveSolveTimerCard(puzzleName: entry.name, elapsedSeconds: elapsedSeconds)
                    .padding(.horizontal)

                // Controls Bar
                HStack(spacing: 10) {
                    Toggle("Notes", isOn: $pencilMode)
                        .toggleStyle(.button)
                        .tint(PuzzleDesignTokens.accentBrandLight)
                    Toggle("AAA", isOn: $highContrast)
                        .toggleStyle(.button)
                        .tint(.primary)
                    Spacer()
                    Button("Erase") {
                        eraseSelected()
                    }
                    .buttonStyle(.bordered)
                    .disabled(selectedCell == nil)
                    Button("Reset") {
                        grid = spec.initialGrid
                        notes = Array(repeating: Array(repeating: Set<Int>(), count: spec.size), count: spec.size)
                        isSolved = false
                        elapsedSeconds = 0
                        statusBanner = "Board reset."
                    }
                    .buttonStyle(.bordered)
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

                // Main Grid
                VStack(spacing: 3) {
                    ForEach(0..<spec.size, id: \.self) { r in
                        HStack(spacing: 3) {
                            if !spec.skyLeft.isEmpty {
                                Text(spec.skyLeft[r].map(String.init) ?? "")
                                    .font(.caption.bold())
                                    .frame(width: 18)
                            }
                            ForEach(0..<spec.size, id: \.self) { c in
                                cellView(row: r, col: c)
                            }
                            if !spec.skyRight.isEmpty {
                                Text(spec.skyRight[r].map(String.init) ?? "")
                                    .font(.caption.bold())
                                    .frame(width: 18)
                            }
                        }
                    }
                }
                .padding(8)
                .background(highContrast ? Color.black.opacity(0.08) : Color.gray.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 12))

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

                // Number / Color Pad
                let maxDigit = spec.puzzleID == "kakuro" ? 9 : (spec.puzzleID == "clues_by_sam" ? 2 : spec.size)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: min(maxDigit, 5)), spacing: 6) {
                    ForEach(1...maxDigit, id: \.self) { num in
                        Button {
                            applyInput(num)
                        } label: {
                            Group {
                                if spec.puzzleID == "colorku" {
                                    Circle()
                                        .fill(colorkuColors[num])
                                        .frame(width: 28, height: 28)
                                        .overlay(Circle().stroke(Color.primary.opacity(0.3), lineWidth: 1))
                                } else if spec.puzzleID == "clues_by_sam" {
                                    Text(num == 1 ? "Innocent" : "Guilty")
                                        .font(.caption.bold())
                                } else {
                                    Text("\(num)").font(.headline.monospacedDigit())
                                }
                            }
                            .frame(maxWidth: .infinity, minHeight: PuzzleDesignTokens.minTapTarget)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(PuzzleDesignTokens.accentBrandLight)
                    }
                }
                .padding(.horizontal)

                // Action Row: Hint & Check
                HStack(spacing: 12) {
                    Button("AI Deduction Hint") {
                        if let hint = PuzzleDeductionEngine.nextNumberHint(spec: spec, current: grid) {
                            selectedCell = hint.coord
                            if let coord = hint.coord, let val = hint.suggestedValue {
                                grid[coord.row][coord.col] = val
                            }
                            statusBanner = "\(hint.title): \(hint.explanation)"
                        } else {
                            statusBanner = "No empty cells remaining — tap Check!"
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: PuzzleDesignTokens.minTapTarget)
                    .buttonStyle(.bordered)

                    Button("Check Solution") {
                        let res = PuzzleDeductionEngine.validateNumberBoard(spec: spec, current: grid)
                        isSolved = res.valid
                        statusBanner = res.valid ? "Solved! Every constraint verified." : (res.errors.first ?? "Incomplete.")
                    }
                    .frame(maxWidth: .infinity, minHeight: PuzzleDesignTokens.minTapTarget)
                    .buttonStyle(.borderedProminent)
                    .tint(isSolved ? .green : PuzzleDesignTokens.accentBrandLight)
                }
                .padding(.horizontal)

                Text(statusBanner)
                    .font(.footnote)
                    .foregroundStyle(isSolved ? .green : .secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .onReceive(timer) { _ in
            if !isSolved { elapsedSeconds += 1 }
        }
    }

    @ViewBuilder
    private func cellView(row: Int, col: Int) -> some View {
        let coord = GridCoord(row, col)
        let isGiven = spec.initialGrid[row][col] != 0
        let isKakuroBlocked = spec.puzzleID == "kakuro" && !spec.kakuroActiveMask[row][col]
        let kakuroClue = spec.kakuroClues.first { $0.coord == coord }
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
                            Circle()
                                .fill(colorkuColors[val])
                                .frame(width: cellSize * 0.62, height: cellSize * 0.62)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else if spec.puzzleID == "clues_by_sam" {
                            Text(val == 1 ? "I" : "G")
                                .font(.headline.bold())
                                .foregroundStyle(val == 1 ? .green : .red)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        } else {
                            Text("\(val)")
                                .font(.system(size: spec.size >= 9 ? 16 : 22, weight: isGiven ? .bold : .medium, design: .monospaced))
                                .foregroundStyle(isGiven ? .primary : PuzzleDesignTokens.accentBrandLight)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    } else if !notes[row][col].isEmpty {
                        Text(notes[row][col].sorted().map(String.init).joined())
                            .font(.system(size: 9, design: .monospaced))
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
                .frame(width: cellSize, height: cellSize)
                .contentShape(Rectangle())
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(isSelected ? PuzzleDesignTokens.accentBrandLight : Color.primary.opacity(highContrast ? 0.8 : 0.25), lineWidth: isSelected ? 2.5 : 1)
                )
            }
            .buttonStyle(.plain)
        }
    }

    private func cellBackground(row: Int, col: Int, isGiven: Bool, isSelected: Bool) -> Color {
        if isSelected { return PuzzleDesignTokens.accentBrandLight.opacity(0.22) }
        if spec.puzzleID == "sudoku_x" && (row == col || row + col == 8) {
            return Color.blue.opacity(0.10)
        }
        if !spec.regionMap.isEmpty {
            let palette: [Color] = [.teal, .orange, .purple, .blue, .green]
            return palette[spec.regionMap[row][col] % palette.count].opacity(0.14)
        }
        if let cage = spec.killerCages.first(where: { $0.cells.contains(GridCoord(row, col)) }) {
            let palette: [Color] = [.teal, .amberFallback, .indigo, .pink]
            return palette[cage.colorIndex % palette.count].opacity(0.10)
        }
        return isGiven ? Color.gray.opacity(0.14) : Color.gray.opacity(0.03)
    }

    private func topLeftBadge(row: Int, col: Int) -> String? {
        let coord = GridCoord(row, col)
        if let cage = spec.killerCages.first(where: { $0.cells.first == coord }) {
            return "\(cage.target)"
        }
        if let cage = spec.kenKenCages.first(where: { $0.cells.first == coord }) {
            return "\(cage.target)\(cage.op)"
        }
        if let ineq = spec.futoshikiIneqs.first(where: { $0.lhs == coord }) {
            let dir = ineq.lhs.row == ineq.rhs.row ? "→" : "↓"
            return "\(dir)\(ineq.op)"
        }
        return nil
    }

    private func eraseSelected() {
        guard let cell = selectedCell else { return }
        guard spec.initialGrid[cell.row][cell.col] == 0 else { return }
        grid[cell.row][cell.col] = 0
        notes[cell.row][cell.col].removeAll()
        statusBanner = "Cleared (\(cell.row),\(cell.col))."
    }

    private func applyInput(_ num: Int) {
        guard let cell = selectedCell else {
            statusBanner = "Select an empty cell first."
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
        if spec.puzzleID != "kakuro" && spec.puzzleID != "clues_by_sam" {
            let check = TutorialCoach().checkProposedMove(grid: grid, row: cell.row, col: cell.col, value: num)
            if !check.valid {
                statusBanner = check.message
                return
            }
        }
        grid[cell.row][cell.col] = num
        notes[cell.row][cell.col].removeAll()
        statusBanner = "Placed \(num) at (\(cell.row),\(cell.col))."
    }
}

private extension Color {
    static let amberFallback = Color(red: 0.706, green: 0.325, blue: 0.035)
}

// MARK: - 2. Nonograms (Picross) Playable Board

public struct NonogramGameView: View {
    public let spec: NonogramSpec
    @State private var grid: [[Int]]
    @State private var status = "Tap cells to shade; tap again to mark X."
    @State private var solved = false

    public init(spec: NonogramSpec) {
        self.spec = spec
        _grid = State(initialValue: Array(repeating: Array(repeating: 0, count: spec.cols), count: spec.rows))
    }

    public var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 4) {
                Color.clear.frame(width: 44, height: 40)
                ForEach(0..<spec.cols, id: \.self) { c in
                    Text(spec.colClues[c].map(String.init).joined(separator: "\n"))
                        .font(.caption.bold())
                        .multilineTextAlignment(.center)
                        .frame(width: 48, height: 44)
                }
            }

            ForEach(0..<spec.rows, id: \.self) { r in
                HStack(spacing: 4) {
                    Text(spec.rowClues[r].map(String.init).joined(separator: " "))
                        .font(.caption.bold())
                        .frame(width: 44, alignment: .trailing)
                    ForEach(0..<spec.cols, id: \.self) { c in
                        Button {
                            grid[r][c] = (grid[r][c] + 1) % 3
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(grid[r][c] == 1 ? PuzzleDesignTokens.accentBrandLight : Color.gray.opacity(0.14))
                                if grid[r][c] == 2 {
                                    Image(systemName: "xmark").font(.caption.bold()).foregroundStyle(.secondary)
                                }
                            }
                            .frame(width: 48, height: 48)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            HStack(spacing: 12) {
                Button("Reset") {
                    grid = Array(repeating: Array(repeating: 0, count: spec.cols), count: spec.rows)
                    solved = false
                    status = "Board reset."
                }
                .buttonStyle(.bordered)

                Button("Overlap Hint") {
                    for r in 0..<spec.rows {
                        for c in 0..<spec.cols where spec.solution[r][c] == 1 && grid[r][c] != 1 {
                            grid[r][c] = 1
                            status = "Overlap Rule: shaded forced cell (\(r),\(c))."
                            return
                        }
                    }
                }
                .buttonStyle(.bordered)

                Button("Check") {
                    let binary = grid.map { $0.map { $0 == 1 ? 1 : 0 } }
                    let res = VisualLoopValidators.validateNonogram(grid: binary, rowClues: spec.rowClues, colClues: spec.colClues)
                    solved = res.valid
                    status = res.valid ? "Pixel art revealed & verified!" : (res.errors.first ?? "Check clues.")
                }
                .buttonStyle(.borderedProminent)
                .tint(solved ? .green : PuzzleDesignTokens.accentBrandLight)
            }
            Text(status).font(.footnote).foregroundStyle(solved ? .green : .secondary)
        }
        .padding()
    }
}

// MARK: - 3. Slitherlink Playable Board (Generous 32pt Hit Targets)

public struct SlitherlinkGameView: View {
    public let spec: SlitherlinkSpec
    @State private var activeEdges: Set<GridEdge> = []
    @State private var status = "Tap between dots to draw a single closed loop."
    @State private var solved = false

    public init(spec: SlitherlinkSpec) {
        self.spec = spec
    }

    public var body: some View {
        VStack(spacing: 16) {
            VStack(spacing: 0) {
                ForEach(0...spec.rows, id: \.self) { r in
                    HStack(spacing: 0) {
                        ForEach(0...spec.cols, id: \.self) { c in
                            Circle().fill(Color.primary).frame(width: 12, height: 12)
                            if c < spec.cols {
                                let edge = GridEdge(GridCoord(r, c), GridCoord(r, c + 1))
                                Button {
                                    toggle(edge)
                                } label: {
                                    ZStack {
                                        Color.clear
                                        RoundedRectangle(cornerRadius: 3)
                                            .fill(activeEdges.contains(edge) ? PuzzleDesignTokens.accentBrandLight : Color.gray.opacity(0.25))
                                            .frame(width: 56, height: 6)
                                    }
                                    .frame(width: 56, height: 32)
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
                                Button {
                                    toggle(edge)
                                } label: {
                                    ZStack {
                                        Color.clear
                                        RoundedRectangle(cornerRadius: 3)
                                            .fill(activeEdges.contains(edge) ? PuzzleDesignTokens.accentBrandLight : Color.gray.opacity(0.25))
                                            .frame(width: 6, height: 52)
                                    }
                                    .frame(width: 32, height: 52)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                if c < spec.cols {
                                    Text(spec.clues[GridCoord(r, c)].map(String.init) ?? "")
                                        .font(.title3.bold())
                                        .frame(width: 36, height: 52)
                                }
                            }
                        }
                    }
                }
            }

            HStack(spacing: 12) {
                Button("Reset") {
                    activeEdges.removeAll()
                    solved = false
                    status = "Loop cleared."
                }
                .buttonStyle(.bordered)

                Button("Loop Hint") {
                    if let next = spec.solutionEdges.first(where: { !activeEdges.contains($0) }) {
                        activeEdges.insert(next)
                        status = "Added forced loop segment (\(next.a.row),\(next.a.col))-(\(next.b.row),\(next.b.col))."
                    }
                }
                .buttonStyle(.bordered)

                Button("Check Loop") {
                    let res = VisualLoopValidators.validateSlitherlink(cellClues: spec.clues, edges: Array(activeEdges))
                    solved = res.valid
                    status = res.valid ? "Single continuous loop verified!" : (res.errors.first ?? "Keep connecting.")
                }
                .buttonStyle(.borderedProminent)
                .tint(solved ? .green : PuzzleDesignTokens.accentBrandLight)
            }
            Text(status).font(.footnote).foregroundStyle(solved ? .green : .secondary)
        }
        .padding()
    }

    private func toggle(_ edge: GridEdge) {
        if activeEdges.contains(edge) { activeEdges.remove(edge) } else { activeEdges.insert(edge) }
    }
}

// MARK: - 4. Nurikabe Playable Board

public struct NurikabeGameView: View {
    public let spec: NurikabeSpec
    @State private var shaded: [[Int]]
    @State private var status = "Tap unnumbered cells to shade the connected sea (no 2x2 blocks)."
    @State private var solved = false

    public init(spec: NurikabeSpec) {
        self.spec = spec
        _shaded = State(initialValue: Array(repeating: Array(repeating: 0, count: spec.cols), count: spec.rows))
    }

    public var body: some View {
        VStack(spacing: 14) {
            VStack(spacing: 4) {
                ForEach(0..<spec.rows, id: \.self) { r in
                    HStack(spacing: 4) {
                        ForEach(0..<spec.cols, id: \.self) { c in
                            let clue = spec.clues[GridCoord(r, c)]
                            Button {
                                if clue == nil { shaded[r][c] = shaded[r][c] == 0 ? 1 : 0 }
                            } label: {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(shaded[r][c] == 1 ? Color.primary.opacity(0.85) : Color.gray.opacity(0.14))
                                    if let clue {
                                        Text("\(clue)")
                                            .font(.headline.bold())
                                            .foregroundStyle(.primary)
                                    }
                                }
                                .frame(width: 54, height: 54)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            HStack(spacing: 12) {
                Button("Reset") {
                    shaded = Array(repeating: Array(repeating: 0, count: spec.cols), count: spec.rows)
                    solved = false
                    status = "Board reset."
                }
                .buttonStyle(.bordered)

                Button("Sea Hint") {
                    for r in 0..<spec.rows {
                        for c in 0..<spec.cols where spec.solutionShaded[r][c] == 1 && shaded[r][c] == 0 {
                            shaded[r][c] = 1
                            status = "Island-1 / Separation Rule: shaded sea cell (\(r),\(c))."
                            return
                        }
                    }
                }
                .buttonStyle(.bordered)

                Button("Check") {
                    let res = VisualLoopValidators.validateNurikabe(shaded: shaded, clues: spec.clues)
                    solved = res.valid
                    status = res.valid ? "Islands & connected sea verified!" : (res.errors.first ?? "Check islands/2x2 blocks.")
                }
                .buttonStyle(.borderedProminent)
                .tint(solved ? .green : PuzzleDesignTokens.accentBrandLight)
            }
            Text(status).font(.footnote).foregroundStyle(solved ? .green : .secondary)
        }
        .padding()
    }
}

// MARK: - 5. Hashi (Bridges) Spatial 2D Playable Board

public struct HashiGameView: View {
    public let spec: HashiSpec
    @State private var bridgeCounts: [Int: Int] = [:]
    @State private var status = "Tap between islands to cycle 0 -> 1 -> 2 bridges."
    @State private var solved = false

    public init(spec: HashiSpec) {
        self.spec = spec
    }

    private func bridgeIndex(between a: GridCoord, and b: GridCoord) -> Int? {
        spec.solutionBridges.firstIndex { ($0.a == a && $0.b == b) || ($0.a == b && $0.b == a) }
    }

    private func bridgeBetweenRow(_ r: Int, _ c: Int) -> Int? {
        // Horizontal bridge passing through (r,c)
        spec.solutionBridges.firstIndex { br in
            br.a.row == r && br.b.row == r && min(br.a.col, br.b.col) < c && c < max(br.a.col, br.b.col)
        }
    }

    private func bridgeBetweenCol(_ r: Int, _ c: Int) -> Int? {
        // Vertical bridge passing through (r,c)
        spec.solutionBridges.firstIndex { br in
            br.a.col == c && br.b.col == c && min(br.a.row, br.b.row) < r && r < max(br.a.row, br.b.row)
        }
    }

    public var body: some View {
        VStack(spacing: 14) {
            VStack(spacing: 4) {
                ForEach(0..<spec.rows, id: \.self) { r in
                    HStack(spacing: 4) {
                        ForEach(0..<spec.cols, id: \.self) { c in
                            let coord = GridCoord(r, c)
                            if let deg = spec.islands[coord] {
                                ZStack {
                                    Circle()
                                        .fill(PuzzleDesignTokens.accentBrandLight.opacity(0.15))
                                        .overlay(Circle().stroke(PuzzleDesignTokens.accentBrandLight, lineWidth: 2))
                                    Text("\(deg)").font(.title3.bold())
                                }
                                .frame(width: 54, height: 54)
                            } else if let idx = bridgeBetweenRow(r, c) {
                                let count = bridgeCounts[idx, default: 0]
                                Button {
                                    bridgeCounts[idx] = (count + 1) % 3
                                } label: {
                                    VStack(spacing: 4) {
                                        if count >= 1 { Rectangle().fill(PuzzleDesignTokens.accentBrandLight).frame(height: 4) }
                                        if count == 2 { Rectangle().fill(PuzzleDesignTokens.accentBrandLight).frame(height: 4) }
                                        if count == 0 { Rectangle().fill(Color.gray.opacity(0.25)).frame(height: 3) }
                                    }
                                    .frame(width: 54, height: 54)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            } else if let idx = bridgeBetweenCol(r, c) {
                                let count = bridgeCounts[idx, default: 0]
                                Button {
                                    bridgeCounts[idx] = (count + 1) % 3
                                } label: {
                                    HStack(spacing: 4) {
                                        if count >= 1 { Rectangle().fill(PuzzleDesignTokens.accentBrandLight).frame(width: 4) }
                                        if count == 2 { Rectangle().fill(PuzzleDesignTokens.accentBrandLight).frame(width: 4) }
                                        if count == 0 { Rectangle().fill(Color.gray.opacity(0.25)).frame(width: 3) }
                                    }
                                    .frame(width: 54, height: 54)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            } else {
                                Color.clear.frame(width: 54, height: 54)
                            }
                        }
                    }
                }
            }

            HStack(spacing: 12) {
                Button("Reset") {
                    bridgeCounts.removeAll()
                    solved = false
                    status = "Bridges cleared."
                }
                .buttonStyle(.bordered)

                Button("Saturation Hint") {
                    for (idx, br) in spec.solutionBridges.enumerated() where bridgeCounts[idx, default: 0] != br.count {
                        bridgeCounts[idx] = br.count
                        status = "Capacity Saturation: set \(br.count) bridge(s) between (\(br.a.row),\(br.a.col)) and (\(br.b.row),\(br.b.col))."
                        return
                    }
                }
                .buttonStyle(.bordered)

                Button("Check Hashi") {
                    let active = spec.solutionBridges.enumerated().compactMap { idx, br -> (GridCoord, GridCoord, Int)? in
                        let c = bridgeCounts[idx, default: 0]
                        return c > 0 ? (br.a, br.b, c) : nil
                    }
                    let res = VisualLoopValidators.validateHashi(islands: spec.islands, bridges: active)
                    solved = res.valid
                    status = res.valid ? "All islands connected with valid bridge counts!" : (res.errors.first ?? "Check bridge counts.")
                }
                .buttonStyle(.borderedProminent)
                .tint(solved ? .green : PuzzleDesignTokens.accentBrandLight)
            }
            Text(status).font(.footnote).foregroundStyle(solved ? .green : .secondary)
        }
        .padding()
    }
}
