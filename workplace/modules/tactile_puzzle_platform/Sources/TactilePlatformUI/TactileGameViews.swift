import SwiftUI
import TactilePlatformKit

public struct TactileGameHostView: View {
    public let entry: TactilePuzzleEntry
    @State private var level: DifficultyLevel
    @State private var stage: Int = 1
    @State private var puzzleSeed: UInt64 = UInt64.random(in: 2...UInt64.max)
    @State private var advanceTask: Task<Void, Never>?
    @State private var showCompletionBanner = false
    @State private var completionElapsedSeconds = 0
    @State private var completionNextStage: Int?
    @State private var bannerPulse = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    public let onMatchComplete: ((DifficultyLevel, Bool, Int) -> Void)?

    public init(entry: TactilePuzzleEntry, level: DifficultyLevel = .beginner, onMatchComplete: ((DifficultyLevel, Bool, Int) -> Void)? = nil) {
        self.entry = entry
        _level = State(initialValue: level)
        self.onMatchComplete = onMatchComplete
    }

    private func handleMatchComplete(won: Bool, secs: Int) {
        onMatchComplete?(level, won, secs)
        guard won, !showCompletionBanner else { return }
        completionElapsedSeconds = secs
        completionNextStage = stage < 20 ? stage + 1 : nil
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
        let nextStage = completionNextStage
        advanceTask?.cancel()
        advanceTask = nil
        withAnimation(.easeOut(duration: 0.2)) {
            showCompletionBanner = false
            bannerPulse = false
        }
        if let nextStage {
            stage = nextStage
            puzzleSeed = UInt64.random(in: 2...UInt64.max)
        }
    }

    private func dismissBannerAndCancel() {
        advanceTask?.cancel()
        advanceTask = nil
        showCompletionBanner = false
        bannerPulse = false
    }

    public var body: some View {
        ZStack(alignment: .top) {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                Menu {
                    Picker("Difficulty", selection: $level) {
                        ForEach(DifficultyLevel.allCases) { lvl in
                            Text(lvl.displayName).tag(lvl)
                        }
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "slider.horizontal.3")
                        Text(level.displayName)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.caption2.weight(.bold))
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(KnotasDesignTokens.accentBrandLight)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(KnotasDesignTokens.accentBrandLight.opacity(0.12), in: Capsule())
                    .overlay(Capsule().strokeBorder(KnotasDesignTokens.accentBrandLight.opacity(0.32), lineWidth: 1))
                }
                .accessibilityLabel("Difficulty level, \(level.displayName)")

                Spacer(minLength: 4)

                HStack(spacing: 4) {
                    Button {
                        if stage > 1 { dismissBannerAndCancel(); stage -= 1; puzzleSeed = UInt64.random(in: 2...UInt64.max) }
                    } label: { Image(systemName: "chevron.left").font(.caption2.bold()) }
                    .disabled(stage <= 1)
                    .buttonStyle(KnotasSecondaryButtonStyle())
                    .accessibilityLabel("Previous stage")
                    Text("Stage \(stage)/20")
                        .font(.caption2.monospacedDigit().bold())
                        .accessibilityLabel("Stage \(stage) of 20")
                    Button {
                        if stage < 20 { dismissBannerAndCancel(); stage += 1; puzzleSeed = UInt64.random(in: 2...UInt64.max) }
                    } label: { Image(systemName: "chevron.right").font(.caption2.bold()) }
                    .disabled(stage >= 20)
                    .buttonStyle(KnotasSecondaryButtonStyle())
                    .accessibilityLabel("Next stage")
                }
                .padding(.horizontal, 4)
                .background(KnotasDesignTokens.accentBrandLight.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                Spacer(minLength: 4)

                Button("New") {
                    dismissBannerAndCancel()
                    puzzleSeed = UInt64.random(in: 2...UInt64.max)
                }
                .buttonStyle(KnotasSecondaryButtonStyle())
            }
            .padding(.horizontal, 10)
            .onChange(of: level) { _, _ in
                dismissBannerAndCancel()
                stage = 1
                puzzleSeed = UInt64.random(in: 2...UInt64.max)
            }

            Group {
                switch entry.id {
                case "untangle_planarity", "knot_rope_unlink", "wire_loop_maze", "cats_cradle_weave":
                    UntangleBoardView(entry: entry, spec: TactileLibrary.untangleSpec(for: entry.id, level: level, seed: puzzleSeed, stage: stage)) { won, secs in
                        handleMatchComplete(won: won, secs: secs)
                    }
                    .id("\(entry.id)-\(level.rawValue)-\(stage)-\(puzzleSeed)")

                case "tower_of_hanoi", "reves_puzzle_4peg", "chinese_rings":
                    TowerAndRingsBoardView(entry: entry, spec: TactileLibrary.towerSpec(for: entry.id, level: level, seed: puzzleSeed, stage: stage)) { won, secs in
                        handleMatchComplete(won: won, secs: secs)
                    }
                    .id("\(entry.id)-\(level.rawValue)-\(stage)-\(puzzleSeed)")

                case "water_sort_tubes", "river_crossing_logic", "frog_leap_swap":
                    TransferBoardView(entry: entry, spec: TactileLibrary.transferSpec(for: entry.id, level: level, seed: puzzleSeed, stage: stage)) { won, secs in
                        handleMatchComplete(won: won, secs: secs)
                    }
                    .id("\(entry.id)-\(level.rawValue)-\(stage)-\(puzzleSeed)")

                case "gear_train_lock", "cryptex_dial_lock":
                    DialLockBoardView(entry: entry, spec: TactileLibrary.dialLockSpec(for: entry.id, level: level, seed: puzzleSeed, stage: stage)) { won, secs in
                        handleMatchComplete(won: won, secs: secs)
                    }
                    .id("\(entry.id)-\(level.rawValue)-\(stage)-\(puzzleSeed)")

                default:
                    TactileGridBoardView(entry: entry, spec: TactileLibrary.gridSpec(for: entry.id, level: level, seed: puzzleSeed, stage: stage)) { won, secs in
                        handleMatchComplete(won: won, secs: secs)
                    }
                    .id("\(entry.id)-\(level.rawValue)-\(stage)-\(puzzleSeed)")
                }
            }
            Spacer(minLength: 0)
        }
        .allowsHitTesting(!showCompletionBanner)

        if showCompletionBanner {
            Button(action: advanceFromBanner) {
                VStack(spacing: 5) {
                    HStack(spacing: 8) {
                        Image(systemName: "sparkles")
                            .foregroundStyle(KnotasDesignTokens.accentGoldBright)
                        Text(completionNextStage == nil ? "Campaign Complete!" : "Stage \(stage) Complete!")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.primary)
                    }
                    Text("\(entry.name) · Stage \(stage)/20")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text(String(format: "Winner: You · Time %d:%02d", max(0, completionElapsedSeconds) / 60, max(0, completionElapsedSeconds) % 60))
                        .font(.caption.weight(.medium).monospacedDigit())
                        .foregroundStyle(.secondary)
                    Text(completionNextStage.map { "Tap to continue to Stage \($0)" } ?? "Tap to dismiss")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(KnotasDesignTokens.accentGold)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .frame(minWidth: 260, minHeight: 48)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(KnotasDesignTokens.accentGoldBright.opacity(0.85), lineWidth: 1.5))
                .shadow(color: .black.opacity(0.18), radius: 12, y: 5)
                .scaleEffect(!reduceMotion && bannerPulse ? 1.04 : 1.0)
            }
            .buttonStyle(.plain)
            .padding(.top, 12)
            .padding(.horizontal, 18)
            .zIndex(2)
            .transition(.move(edge: .top).combined(with: .opacity))
            .accessibilityElement(children: .combine)
            .accessibilityHint(completionNextStage != nil ? "Double tap to continue to the next stage immediately." : "Double tap to dismiss this completion banner.")
        }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.82), value: showCompletionBanner)
        .onDisappear { advanceTask?.cancel(); advanceTask = nil }
        .frame(maxWidth: 840)
        .frame(maxWidth: .infinity)
        .navigationTitle(entry.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        #endif
    }
}

// MARK: - 1. Planar & Knot Untangling Board (Drag Vertices to 0 Crossings)
public struct UntangleBoardView: View {
    public let entry: TactilePuzzleEntry
    public let spec: UntangleSpec
    public let onComplete: ((Bool, Int) -> Void)?

    @State private var positions: [Point2D]
    @State private var mistakes = 0
    @State private var hintsUsed = 0
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecorded = false
    @State private var status = "Drag nodes until zero rope segments cross."
    @State private var startDate = Date()
    @State private var frozenSecs: Int?
    private let maxHints = 5
    private let maxMistakes = 5

    public init(entry: TactilePuzzleEntry, spec: UntangleSpec, onComplete: ((Bool, Int) -> Void)? = nil) {
        self.entry = entry
        self.spec = spec
        self.onComplete = onComplete
        _positions = State(initialValue: spec.initialPositions)
    }

    private func elapsedNow() -> Int { frozenSecs ?? max(0, Int(Date().timeIntervalSince(startDate))) }

    private func adjustVertex(_ index: Int, dx: Double, dy: Double) {
        guard !solved && !isLost, positions.indices.contains(index) else { return }
        let point = positions[index]
        positions[index] = Point2D(
            x: min(0.94, max(0.06, point.x + dx)),
            y: min(0.94, max(0.06, point.y + dy))
        )
        finishUntangleIfSolved()
    }

    private func finishUntangleIfSolved() {
        guard !solved && !isLost,
              TactileLibrary.countCrossings(positions: positions, edges: spec.edges) == 0 else { return }
        solved = true
        if !hasRecorded {
            hasRecorded = true
            let secs = elapsedNow()
            frozenSecs = secs
            onComplete?(true, secs)
        }
        status = "Untangled! 0 crossings — Win recorded."
    }

    public var body: some View {
        let crossings = TactileLibrary.countCrossings(positions: positions, edges: spec.edges)
        ScrollView {
            VStack(spacing: 12) {
                LiveSolveTimerCard(puzzleName: entry.name, startDate: startDate, isPaused: frozenSecs != nil, frozenSeconds: frozenSecs, mistakes: mistakes, maxMistakes: maxMistakes, detail: "Active crossings: \(crossings)", status: status, statusTint: solved ? .green : .secondary)
                    .padding(.horizontal)

                GeometryReader { geo in
                    let w = geo.size.width
                    let h = geo.size.height
                    ZStack {
                        Canvas { ctx, size in
                            for edge in spec.edges {
                                let a = positions[edge.u], b = positions[edge.v]
                                var path = Path()
                                path.move(to: CGPoint(x: a.x * size.width, y: a.y * size.height))
                                path.addLine(to: CGPoint(x: b.x * size.width, y: b.y * size.height))
                                let crosses = spec.edges.contains { other in
                                    other != edge && other.u != edge.u && other.u != edge.v && other.v != edge.u && other.v != edge.v &&
                                    TactileLibrary.segmentsIntersect(a, b, positions[other.u], positions[other.v])
                                }
                                // 3D braided rope: outer shadow sheath + main cord + specular weave highlight
                                ctx.stroke(path, with: .color(Color.black.opacity(0.45)), style: StrokeStyle(lineWidth: 6.5, lineCap: .round))
                                ctx.stroke(path, with: .color(crosses ? .red : KnotasDesignTokens.accentBrandLight), style: StrokeStyle(lineWidth: 4.0, lineCap: .round))
                                ctx.stroke(path, with: .color(Color.white.opacity(0.45)), style: StrokeStyle(lineWidth: 1.4, lineCap: .round, dash: [6, 5]))
                            }
                        }

                        ForEach(0..<spec.nodeCount, id: \.self) { idx in
                            let pt = positions[idx]
                            let horizontalPosition = Int((pt.x * 100).rounded())
                            let verticalPosition = Int((pt.y * 100).rounded())
                            let positionDescription = "Position \(horizontalPosition) percent across and \(verticalPosition) percent down"
                            ZStack {
                                Image("InGame_KnotNode")
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 32, height: 32)
                                    .clipShape(Circle())
                                    .overlay(Circle().stroke(Color.white.opacity(0.65), lineWidth: 1.5))
                                    .shadow(color: Color.black.opacity(0.35), radius: 2.5, x: 0, y: 1.5)
                            }
                            .frame(width: 44, height: 44)
                            .contentShape(Circle())
                            .position(x: pt.x * w, y: pt.y * h)
                                .gesture(
                                    DragGesture()
                                        .onChanged { val in
                                            guard !solved && !isLost else { return }
                                            positions[idx] = Point2D(
                                                x: min(0.94, max(0.06, val.location.x / w)),
                                                y: min(0.94, max(0.06, val.location.y / h))
                                            )
                                        }
                                        .onEnded { _ in
                                            finishUntangleIfSolved()
                                        }
                                )
                                .accessibilityElement()
                                .accessibilityLabel("Knot point \(idx + 1)")
                                .accessibilityValue(positionDescription)
                                .accessibilityHint("Use the named directional actions to move this point and untangle the lines.")
                                .accessibilityAction(named: Text("Move up")) { adjustVertex(idx, dx: 0, dy: -0.05) }
                                .accessibilityAction(named: Text("Move down")) { adjustVertex(idx, dx: 0, dy: 0.05) }
                                .accessibilityAction(named: Text("Move left")) { adjustVertex(idx, dx: -0.05, dy: 0) }
                                .accessibilityAction(named: Text("Move right")) { adjustVertex(idx, dx: 0.05, dy: 0) }
                        }
                    }
                }
                .frame(height: 290)
                .contentShape(Rectangle())
                .clipped()
                .zIndex(0)
                .frame(maxWidth: 620)
                .frame(maxWidth: .infinity)
                .padding(8)
                .knotas3DBoard()
                .padding(.horizontal)
                .allowsHitTesting(!solved && !isLost)

                HStack(spacing: 8) {
                    Button("Reset") {
                        positions = spec.initialPositions
                        mistakes = 0; hintsUsed = 0; solved = false; isLost = false; hasRecorded = false
                        startDate = Date(); frozenSecs = nil
                        status = "Board reset."
                    }.buttonStyle(KnotasSecondaryButtonStyle())

                    Button("Hint (\(maxHints - hintsUsed))") {
                        guard hintsUsed < maxHints else { return }
                        if let idx = (0..<spec.nodeCount).first(where: { abs(positions[$0].x - spec.solvedPositions[$0].x) > 0.03 || abs(positions[$0].y - spec.solvedPositions[$0].y) > 0.03 }) {
                            hintsUsed += 1
                            if hintsUsed >= maxHints {
                                isLost = true
                                if !hasRecorded {
                                    hasRecorded = true
                                    let secs = elapsedNow()
                                    frozenSecs = secs
                                    onComplete?(false, secs)
                                }
                                status = "Game Over — 5/5 hints used. Loss recorded."
                                return
                            }
                            positions[idx] = spec.solvedPositions[idx]
                            status = "Snapped node \(idx + 1) to planar coordinate (\(maxHints - hintsUsed) left)."
                        }
                    }
                    .disabled(hintsUsed >= maxHints || solved || isLost)
                    .buttonStyle(KnotasSecondaryButtonStyle())

                    Button("Check") {
                        if TactileLibrary.countCrossings(positions: positions, edges: spec.edges) == 0 {
                            solved = true
                            if !hasRecorded {
                                hasRecorded = true
                                let secs = elapsedNow(); frozenSecs = secs
                                onComplete?(true, secs)
                            }
                            status = "Untangled! Win recorded."
                        } else {
                            mistakes += 1
                            if mistakes >= maxMistakes {
                                isLost = true
                                positions = spec.solvedPositions
                                if !hasRecorded {
                                    hasRecorded = true
                                    let secs = elapsedNow(); frozenSecs = secs
                                    onComplete?(false, secs)
                                }
                                status = "Game Over — 5/5 mistakes reached."
                            } else {
                                status = "\(crossings) crossing(s) remain (Mistake \(mistakes)/\(maxMistakes))."
                            }
                        }
                    }
                    .disabled(solved || isLost)
                    .buttonStyle(KnotasPrimaryButtonStyle(tint: solved ? .green : KnotasDesignTokens.accentBrandLight))
                }
            }
        }
    }
}

// MARK: - 2. Tower of Hanoi, Reve's 4-Peg & Chinese Rings Board
public struct TowerAndRingsBoardView: View {
    public let entry: TactilePuzzleEntry
    public let spec: TowerSpec
    public let onComplete: ((Bool, Int) -> Void)?

    @State private var pegs: [[Int]]
    @State private var rings: [Int]
    @State private var selectedPeg: Int?
    @State private var moves = 0
    @State private var mistakes = 0
    @State private var hintsUsed = 0
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecorded = false
    @State private var status: String
    @State private var startDate = Date()
    @State private var frozenSecs: Int?
    private let maxHints = 5
    private let maxMistakes = 5

    public init(entry: TactilePuzzleEntry, spec: TowerSpec, onComplete: ((Bool, Int) -> Void)? = nil) {
        self.entry = entry
        self.spec = spec
        self.onComplete = onComplete
        _pegs = State(initialValue: spec.initialPegs)
        _rings = State(initialValue: spec.initialRings)
        _status = State(initialValue: spec.puzzleID == "chinese_rings"
            ? "Tap rings in Gray-code order to release all rings (0)."
            : "Tap source peg, then destination peg (Target: rightmost peg).")
    }

    private func elapsedNow() -> Int { frozenSecs ?? max(0, Int(Date().timeIntervalSince(startDate))) }

    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                LiveSolveTimerCard(puzzleName: entry.name, startDate: startDate, isPaused: frozenSecs != nil, frozenSeconds: frozenSecs, mistakes: mistakes, maxMistakes: maxMistakes, detail: "Moves: \(moves) • Par: \(spec.parMoves)", status: status, statusTint: solved ? .green : .secondary)
                    .padding(.horizontal)

                if spec.puzzleID == "chinese_rings" {
                    HStack(spacing: 8) {
                        ForEach(0..<rings.count, id: \.self) { idx in
                            Button {
                                toggleChineseRing(idx)
                            } label: {
                                VStack(spacing: 6) {
                                    Image("InGame_ChineseRing")
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 40, height: 40)
                                        .clipShape(Circle())
                                        .opacity(rings[idx] == 1 ? 1.0 : 0.45)
                                        .overlay(Circle().strokeBorder(rings[idx] == 1 ? KnotasDesignTokens.accentGold : KnotasDesignTokens.accentBrandLight, lineWidth: 2))
                                    Text(rings[idx] == 1 ? "ON" : "OFF")
                                        .font(.caption2.bold())
                                }
                                .frame(maxWidth: .infinity, minHeight: 74)
                                .padding(.vertical, 6)
                                .knotas3DTile(cornerRadius: 10, borderColor: rings[idx] == 1 ? KnotasDesignTokens.accentGold : .gray.opacity(0.35), borderWidth: 1.5)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Chinese ring \(idx + 1)")
                            .accessibilityValue(rings[idx] == 1 ? "On" : "Off")
                            .accessibilityHint("Toggle this ring when its release rule is available.")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(12)
                    .knotas3DBoard()
                    .padding(.horizontal)
                    .disabled(solved || isLost)
                    .frame(maxWidth: 720)
                    .frame(maxWidth: .infinity)
                } else {
                    HStack(alignment: .bottom, spacing: 10) {
                        ForEach(0..<spec.pegCount, id: \.self) { pIdx in
                            let isSel = selectedPeg == pIdx
                            Button {
                                tapPeg(pIdx)
                            } label: {
                                ZStack(alignment: .bottom) {
                                    // Vertical 3D metallic peg post
                                    RoundedRectangle(cornerRadius: 3)
                                        .fill(LinearGradient(colors: [Color.white.opacity(0.55), Color.gray.opacity(0.6), Color.black.opacity(0.45)], startPoint: .leading, endPoint: .trailing))
                                        .frame(width: 8, height: 132)
                                        .padding(.bottom, 18)

                                    VStack(spacing: 2) {
                                        Spacer()
                                        ForEach(pegs[pIdx].reversed(), id: \.self) { disc in
                                            let width = CGFloat(28 + disc * (spec.pegCount == 4 ? 11 : 14))
                                            Capsule()
                                                .fill(LinearGradient(colors: disc.isMultiple(of: 2) ? [Color(red: 0.36, green: 0.62, blue: 0.96), Color(red: 0.08, green: 0.24, blue: 0.56)] : [Color(red: 1.0, green: 0.84, blue: 0.42), Color(red: 0.70, green: 0.45, blue: 0.08)], startPoint: .top, endPoint: .bottom))
                                                .overlay(Capsule().strokeBorder(Color.white.opacity(0.7), lineWidth: 1).allowsHitTesting(false))
                                                .frame(width: width, height: 21)
                                                .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                                                .shadow(color: .black.opacity(0.28), radius: 2, x: 0, y: 1.5)
                                        }
                                        Rectangle()
                                            .fill(pIdx == spec.pegCount - 1 ? Color.green : Color.primary.opacity(0.5))
                                            .frame(height: 5)
                                        Text(pIdx == spec.pegCount - 1 ? "Goal" : "Peg \(pIdx + 1)")
                                            .font(.caption2.bold())
                                    }
                                }
                                .frame(maxWidth: .infinity, minHeight: 170)
                                .padding(6)
                                .background((isSel ? KnotasDesignTokens.accentBrandLight : Color.gray).opacity(isSel ? 0.16 : 0.06))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(isSel ? KnotasDesignTokens.accentBrandLight : .clear, lineWidth: 2))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(pIdx == spec.pegCount - 1 ? "Goal peg" : "Peg \(pIdx + 1)")
                            .accessibilityValue("\(pegs[pIdx].count) disks\(isSel ? ", selected" : "")")
                            .accessibilityHint("Select a source peg, then select a destination peg to move a disk.")
                        }
                    }
                    .padding(10)
                    .knotas3DBoard()
                    .padding(.horizontal)
                    .disabled(solved || isLost)
                    .frame(maxWidth: 720)
                    .frame(maxWidth: .infinity)
                }

                HStack(spacing: 8) {
                    Button("Reset") {
                        pegs = spec.initialPegs; rings = spec.initialRings
                        selectedPeg = nil; moves = 0; mistakes = 0; hintsUsed = 0; solved = false; isLost = false; hasRecorded = false
                        startDate = Date(); frozenSecs = nil
                        status = "Board reset."
                    }.buttonStyle(KnotasSecondaryButtonStyle())

                    Button("Hint (\(maxHints - hintsUsed))") {
                        applyTowerHint()
                    }
                    .disabled(hintsUsed >= maxHints || solved || isLost)
                    .buttonStyle(KnotasSecondaryButtonStyle())
                }
            }
        }
    }

    private func toggleChineseRing(_ idx: Int) {
        guard !solved && !isLost else { return }
        let canToggle = idx == 0 || (rings[idx - 1] == 1 && (0..<(idx - 1)).allSatisfy { rings[$0] == 0 })
        guard canToggle else {
            recordMistake("Rule violation: ring \(idx + 1) requires ring \(idx) ON and prior rings OFF.")
            return
        }
        rings[idx] ^= 1
        moves += 1
        if rings.allSatisfy({ $0 == 0 }) {
            markWin("All rings released! Win recorded.")
        } else {
            status = "Toggled ring \(idx + 1)."
        }
    }

    private func tapPeg(_ idx: Int) {
        guard !solved && !isLost else { return }
        guard let src = selectedPeg else {
            if !pegs[idx].isEmpty { selectedPeg = idx; status = "Selected Peg \(idx + 1)." }
            return
        }
        selectedPeg = nil
        if src == idx { return }
        guard let disc = pegs[src].last else { return }
        if let destTop = pegs[idx].last, disc > destTop {
            recordMistake("Illegal move: cannot place disc \(disc) onto smaller disc \(destTop).")
            return
        }
        pegs[src].removeLast()
        pegs[idx].append(disc)
        moves += 1
        if pegs[spec.pegCount - 1].count == spec.discCount {
            markWin("Tower solved in \(moves) moves! Win recorded.")
        } else {
            status = "Moved disc \(disc) to Peg \(idx + 1)."
        }
    }

    private func applyTowerHint() {
        guard !solved && !isLost && hintsUsed < maxHints else { return }
        hintsUsed += 1
        if hintsUsed >= maxHints {
            isLost = true
            if !hasRecorded {
                hasRecorded = true
                let secs = elapsedNow()
                frozenSecs = secs
                onComplete?(false, secs)
            }
            status = "Game Over — 5/5 hints used. Loss recorded."
            return
        }
        if spec.puzzleID == "chinese_rings" {
            if let idx = rings.firstIndex(of: 1) {
                if idx == 0 || (rings[idx - 1] == 1 && (0..<(idx - 1)).allSatisfy { rings[$0] == 0 }) {
                    rings[idx] ^= 1
                    moves += 1
                    status = "Gray-Code Hint: toggled ring \(idx + 1) (\(maxHints - hintsUsed) left)."
                    if rings.allSatisfy({ $0 == 0 }) { markWin("All rings released! Win recorded.") }
                    return
                }
            }
            if let toggleable = (0..<rings.count).first(where: { $0 == 0 || (rings[$0 - 1] == 1 && (0..<($0 - 1)).allSatisfy { rings[$0] == 0 }) }) {
                rings[toggleable] ^= 1
                moves += 1
                status = "Gray-Code Hint: toggled ring \(toggleable + 1) (\(maxHints - hintsUsed) left)."
            }
        } else {
            // Valid legal move toward goal peg
            for s in 0..<spec.pegCount {
                guard let d = pegs[s].last else { continue }
                for t in stride(from: spec.pegCount - 1, through: 0, by: -1) where t != s {
                    if (pegs[t].last ?? Int.max) > d {
                        pegs[s].removeLast()
                        pegs[t].append(d)
                        moves += 1
                        status = "Hint: moved disc \(d) from Peg \(s + 1) to Peg \(t + 1) (\(maxHints - hintsUsed) left)."
                        if pegs[spec.pegCount - 1].count == spec.discCount { markWin("Tower solved! Win recorded.") }
                        return
                    }
                }
            }
        }
    }

    private func markWin(_ msg: String) {
        solved = true
        if !hasRecorded {
            hasRecorded = true
            let secs = elapsedNow(); frozenSecs = secs
            onComplete?(true, secs)
        }
        status = msg
    }

    private func recordMistake(_ reason: String) {
        mistakes += 1
        if mistakes >= maxMistakes {
            isLost = true
            if !hasRecorded {
                hasRecorded = true
                let secs = elapsedNow(); frozenSecs = secs
                onComplete?(false, secs)
            }
            status = "Game Over — 5/5 mistakes reached. Loss recorded."
        } else {
            status = "\(reason) (Mistake \(mistakes)/\(maxMistakes))"
        }
    }
}

// MARK: - 3. Sliding, Matrix & Grid Board (15-Puzzle, Lights Out, Peg Solitaire, Klotski, Rush Hour, Knight, Laser, Pentomino)
public struct TactileGridBoardView: View {
    public let entry: TactilePuzzleEntry
    public let spec: TactileGridSpec
    public let onComplete: ((Bool, Int) -> Void)?

    @State private var grid: [[Int]]
    @State private var blocks: [SlidingBlock]
    @State private var selectedBlockID: String?
    @State private var selectedCell: (Int, Int)?
    @State private var knightPos: (Int, Int)
    @State private var stepCount = 1
    @State private var mistakes = 0
    @State private var hintsUsed = 0
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecorded = false
    @State private var status: String
    @State private var startDate = Date()
    @State private var frozenSecs: Int?
    private let maxHints = 5
    private let maxMistakes = 5

    public init(entry: TactilePuzzleEntry, spec: TactileGridSpec, onComplete: ((Bool, Int) -> Void)? = nil) {
        self.entry = entry
        self.spec = spec
        self.onComplete = onComplete
        _grid = State(initialValue: spec.initialGrid)
        _blocks = State(initialValue: spec.blocks)
        _knightPos = State(initialValue: (spec.exitRow, spec.exitCol))
        _status = State(initialValue: "Tap tiles/blocks to solve \(entry.name).")
    }

    private func elapsedNow() -> Int { frozenSecs ?? max(0, Int(Date().timeIntervalSince(startDate))) }

    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                LiveSolveTimerCard(puzzleName: entry.name, startDate: startDate, isPaused: frozenSecs != nil, frozenSeconds: frozenSecs, mistakes: mistakes, maxMistakes: maxMistakes, detail: spec.puzzleID == "knights_tour_board" ? "Moves: \(stepCount) / \(spec.rows * spec.cols)" : nil, status: status, statusTint: solved ? .green : .secondary)
                    .padding(.horizontal)

                if !blocks.isEmpty {
                    // Klotski / Rush Hour Block Tray (uniformly distributed across full board width)
                    VStack(spacing: 8) {
                        VStack(spacing: 5) {
                            ForEach(0..<spec.rows, id: \.self) { r in
                                HStack(spacing: 5) {
                                    ForEach(0..<spec.cols, id: \.self) { c in
                                        let occupant = blocks.first { b in (b.row..<(b.row + b.height)).contains(r) && (b.col..<(b.col + b.width)).contains(c) }
                                        let isExit = r >= spec.exitRow && c >= spec.exitCol && spec.puzzleID == "rush_hour_blocks"
                                        Button {
                                            if let occ = occupant { selectedBlockID = occ.id; status = "Selected \(occ.id)." }
                                        } label: {
                                            ZStack {
                                                RoundedRectangle(cornerRadius: 7)
                                                    .fill(occupant.map { $0.isHero ? Color.red : ($0.id == selectedBlockID ? KnotasDesignTokens.accentGold : KnotasDesignTokens.accentBrandLight) } ?? (isExit ? Color.green.opacity(0.18) : Color.gray.opacity(0.12)))
                                                if let occ = occupant, occ.row == r && occ.col == c {
                                                    Text(occ.isHero ? "★" : occ.id).font(.caption2.bold()).foregroundStyle(.white)
                                                }
                                            }
                                            .frame(maxWidth: .infinity)
                                            .aspectRatio(1, contentMode: .fit)
                                            .knotas3DTile(cornerRadius: 7, borderColor: occupant?.id == selectedBlockID ? .yellow : .primary.opacity(0.25), borderWidth: occupant?.id == selectedBlockID ? 2 : 1)
                                        }
                                        .buttonStyle(.plain)
                                        .disabled(solved || isLost || occupant == nil)
                                        .accessibilityHidden(occupant.map { $0.row != r || $0.col != c } ?? true)
                                        .accessibilityLabel(occupant.map { "\($0.isHero ? "Target vehicle" : "Block \($0.id)") at row \($0.row + 1), column \($0.col + 1)" } ?? "Empty cell, row \(r + 1), column \(c + 1)")
                                        .accessibilityValue(occupant.map { $0.id == selectedBlockID } == true ? "Selected" : "Not selected")
                                        .accessibilityHint("Select this block, then use the directional move buttons.")
                                    }
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(10)
                        .knotas3DBoard()
                        .padding(.horizontal)
                        .frame(maxWidth: 620)
                        .frame(maxWidth: .infinity)

                        HStack(spacing: 8) {
                            Button("◀") { moveSelectedBlock(dr: 0, dc: -1) }
                                .buttonStyle(KnotasSecondaryButtonStyle())
                                .accessibilityLabel("Move selected block left")
                                .disabled(!canMoveSelectedBlock(dr: 0, dc: -1))
                            Button("▲") { moveSelectedBlock(dr: -1, dc: 0) }
                                .buttonStyle(KnotasSecondaryButtonStyle())
                                .accessibilityLabel("Move selected block up")
                                .disabled(!canMoveSelectedBlock(dr: -1, dc: 0))
                            Button("▼") { moveSelectedBlock(dr: 1, dc: 0) }
                                .buttonStyle(KnotasSecondaryButtonStyle())
                                .accessibilityLabel("Move selected block down")
                                .disabled(!canMoveSelectedBlock(dr: 1, dc: 0))
                            Button("▶") { moveSelectedBlock(dr: 0, dc: 1) }
                                .buttonStyle(KnotasSecondaryButtonStyle())
                                .accessibilityLabel("Move selected block right")
                                .disabled(!canMoveSelectedBlock(dr: 0, dc: 1))
                        }
                    }
                } else {
                    ZStack {
                        VStack(spacing: 5) {
                            ForEach(0..<spec.rows, id: \.self) { r in
                                HStack(spacing: 5) {
                                    ForEach(0..<spec.cols, id: \.self) { c in
                                        let val = grid[r][c]
                                        let isSel = selectedCell.map { $0.0 == r && $0.1 == c } ?? false
                                        Button {
                                            tapGridCell(r, c)
                                        } label: {
                                            ZStack {
                                                RoundedRectangle(cornerRadius: 7)
                                                    .fill(tileFill(r: r, c: c, val: val))
                                                if spec.puzzleID == "knights_tour_board" && r == knightPos.0 && c == knightPos.1 {
                                                    Image("InGame_GoldKnight")
                                                        .resizable()
                                                        .scaledToFill()
                                                        .clipShape(RoundedRectangle(cornerRadius: 7))
                                                } else if spec.puzzleID == "peg_solitaire" && val == 1 {
                                                    Image("InGame_SolitairePeg")
                                                        .resizable()
                                                        .scaledToFill()
                                                        .padding(4)
                                                        .clipShape(Circle())
                                                } else if spec.puzzleID == "laser_mirror_grid" {
                                                    if r == 0 && c == 0 {
                                                        Image("InGame_LaserEmitter")
                                                            .resizable().scaledToFit().padding(2)
                                                    } else if val == 9 {
                                                        Image("InGame_LaserSensor")
                                                            .resizable().scaledToFit().padding(2)
                                                    } else if val == 1 || val == 2 {
                                                        Image("InGame_LaserMirror")
                                                            .resizable().scaledToFit().padding(2)
                                                            .rotationEffect(.degrees(val == 1 ? 45 : -45))
                                                    } else if val == -1 {
                                                        RoundedRectangle(cornerRadius: 5)
                                                            .fill(Color.black.opacity(0.65))
                                                            .overlay(Image(systemName: "xmark").font(.caption2).foregroundStyle(.white.opacity(0.4)))
                                                            .padding(2)
                                                    }
                                                } else {
                                                    Text(tileLabel(r: r, c: c, val: val))
                                                        .font(.subheadline.monospacedDigit().bold())
                                                        .foregroundStyle(val == 1 || spec.puzzleID == "fifteen_puzzle" ? .white : .primary)
                                                }
                                            }
                                            .frame(maxWidth: .infinity)
                                            .aspectRatio(1, contentMode: .fit)
                                            .knotas3DTile(cornerRadius: 7, borderColor: isSel ? KnotasDesignTokens.accentGold : .primary.opacity(0.30), borderWidth: isSel ? 2 : 1)
                                        }
                                        .buttonStyle(.plain)
                                        .disabled(solved || isLost || (val == -1 && spec.puzzleID != "laser_mirror_grid") || (spec.puzzleID == "laser_mirror_grid" && (val == -1 || val == 9 || (r == 0 && c == 0))))
                                        .accessibilityLabel(gridCellAccessibilityLabel(r: r, c: c, val: val))
                                        .accessibilityValue(isSel ? "Selected" : "Not selected")
                                        .accessibilityHint("Activate to interact with this puzzle cell.")
                                    }
                                }
                            }
                        }

                        if spec.puzzleID == "laser_mirror_grid" {
                            let ray = traceLaserRay()
                            Canvas { ctx, size in
                                guard ray.points.count >= 2 else { return }
                                let cw = size.width / CGFloat(spec.cols)
                                let ch = size.height / CGFloat(spec.rows)
                                var path = Path()
                                for (idx, pt) in ray.points.enumerated() {
                                    let cgPt = CGPoint(x: (CGFloat(pt.1) + 0.5) * cw, y: (CGFloat(pt.0) + 0.5) * ch)
                                    if idx == 0 { path.move(to: cgPt) } else { path.addLine(to: cgPt) }
                                }
                                let beamColor = ray.hitSensor ? Color.green : Color.cyan
                                ctx.stroke(path, with: .color(beamColor.opacity(0.38)), style: StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round))
                                ctx.stroke(path, with: .color(beamColor), style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
                            }
                            .allowsHitTesting(false)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(10)
                    .knotas3DBoard()
                    .padding(.horizontal)
                    .frame(maxWidth: 620)
                    .frame(maxWidth: .infinity)
                }

                HStack(spacing: 8) {
                    Button("Reset") {
                        grid = spec.initialGrid; blocks = spec.blocks; knightPos = (spec.exitRow, spec.exitCol); stepCount = 1
                        selectedBlockID = nil; selectedCell = nil; mistakes = 0; hintsUsed = 0; solved = false; isLost = false; hasRecorded = false
                        startDate = Date(); frozenSecs = nil
                        status = "Board reset."
                    }.buttonStyle(KnotasSecondaryButtonStyle())

                    Button("Hint (\(maxHints - hintsUsed))") {
                        applyGridHint()
                    }
                    .disabled(hintsUsed >= maxHints || solved || isLost)
                    .buttonStyle(KnotasSecondaryButtonStyle())
                }
            }
        }
    }

    private func tileFill(r: Int, c: Int, val: Int) -> Color {
        if val == -1 { return .clear }
        if spec.puzzleID == "lights_out_matrix" { return val == 1 ? KnotasDesignTokens.accentGoldBright : KnotasDesignTokens.surfacePrimaryDark.opacity(0.85) }
        if spec.puzzleID == "fifteen_puzzle" { return val == 0 ? Color.gray.opacity(0.15) : KnotasDesignTokens.accentBrandLight }
        if spec.puzzleID == "knights_tour_board" {
            if r == knightPos.0 && c == knightPos.1 { return KnotasDesignTokens.accentGold }
            return val > 0 ? KnotasDesignTokens.accentBrandLight : Color.gray.opacity(0.15)
        }
        return val == 1 ? KnotasDesignTokens.accentBrandLight : Color.gray.opacity(0.15)
    }

    private func tileLabel(r: Int, c: Int, val: Int) -> String {
        if val == -1 { return "" }
        switch spec.puzzleID {
        case "fifteen_puzzle": return val == 0 ? "" : "\(val)"
        case "lights_out_matrix": return val == 1 ? "💡" : ""
        case "peg_solitaire": return val == 1 ? "●" : "○"
        case "knights_tour_board": return (r == knightPos.0 && c == knightPos.1) ? "♞" : (val > 0 ? "\(val)" : "")
        case "laser_mirror_grid": return val == 1 ? "/" : (val == 2 ? "\\" : (val == 9 ? "◎" : ""))
        default: return val == 1 ? "■" : ""
        }
    }

    private func gridCellAccessibilityLabel(r: Int, c: Int, val: Int) -> String {
        let location = "Row \(r + 1), column \(c + 1)"
        switch spec.puzzleID {
        case "fifteen_puzzle": return val == 0 ? "\(location), blank space" : "\(location), tile \(val)"
        case "lights_out_matrix": return "\(location), light \(val == 1 ? "on" : "off")"
        case "peg_solitaire": return "\(location), \(val == 1 ? "peg" : "empty hole")"
        case "knights_tour_board":
            if r == knightPos.0 && c == knightPos.1 { return "\(location), knight position" }
            return val > 0 ? "\(location), visited move \(val)" : "\(location), unvisited square"
        case "laser_mirror_grid":
            if r == 0 && c == 0 { return "\(location), laser emitter" }
            if val == 9 { return "\(location), laser sensor" }
            if val == 1 { return "\(location), diagonal mirror rising right" }
            if val == 2 { return "\(location), diagonal mirror falling right" }
            return val == -1 ? "\(location), blocked cell" : "\(location), empty cell"
        default: return "\(location), \(val == 1 ? "filled" : "empty") cell"
        }
    }

    private func canMoveSelectedBlock(dr: Int, dc: Int) -> Bool {
        guard !solved && !isLost,
              let id = selectedBlockID,
              let idx = blocks.firstIndex(where: { $0.id == id }) else { return false }
        let block = blocks[idx]
        guard !(block.horizontalOnly && dr != 0), !(block.verticalOnly && dc != 0) else { return false }
        let nextRow = block.row + dr
        let nextCol = block.col + dc
        guard nextRow >= 0, nextCol >= 0,
              nextRow + block.height <= spec.rows,
              nextCol + block.width <= spec.cols else { return false }
        return !blocks.enumerated().contains { otherIndex, other in
            guard otherIndex != idx else { return false }
            let rowsOverlap = nextRow < other.row + other.height && nextRow + block.height > other.row
            let columnsOverlap = nextCol < other.col + other.width && nextCol + block.width > other.col
            return rowsOverlap && columnsOverlap
        }
    }

    private func moveSelectedBlock(dr: Int, dc: Int) {
        guard !solved && !isLost, let id = selectedBlockID, let idx = blocks.firstIndex(where: { $0.id == id }) else { return }
        let b = blocks[idx]
        if b.horizontalOnly && dr != 0 { recordGridMistake("Car \(b.id) only slides horizontally."); return }
        if b.verticalOnly && dc != 0 { recordGridMistake("Car \(b.id) only slides vertically."); return }
        let nr = b.row + dr, nc = b.col + dc
        guard nr >= 0, nc >= 0, nr + b.height <= spec.rows, nc + b.width <= spec.cols else {
            recordGridMistake("Out of tray bounds.")
            return
        }
        let overlaps = blocks.enumerated().contains { oIdx, ob in
            guard oIdx != idx else { return false }
            let rOverlap = nr < ob.row + ob.height && nr + b.height > ob.row
            let cOverlap = nc < ob.col + ob.width && nc + b.width > ob.col
            return rOverlap && cOverlap
        }
        if overlaps { recordGridMistake("Blocked by another piece."); return }
        blocks[idx].row = nr; blocks[idx].col = nc
        if b.isHero && nr == spec.exitRow && nc == spec.exitCol {
            winGrid("Escaped! Win recorded.")
        }
    }

    private func tapGridCell(_ r: Int, _ c: Int) {
        guard !solved && !isLost else { return }
        switch spec.puzzleID {
        case "fifteen_puzzle":
            guard let (br, bc) = findZero(), abs(br - r) + abs(bc - c) == 1 else {
                recordGridMistake("Tap a tile adjacent to the blank space.")
                return
            }
            grid[br][bc] = grid[r][c]; grid[r][c] = 0
            if grid == spec.targetGrid { winGrid("15-Puzzle sorted! Win recorded.") }

        case "lights_out_matrix":
            for (dr, dc) in [(0, 0), (-1, 0), (1, 0), (0, -1), (0, 1)] {
                let nr = r + dr, nc = c + dc
                if (0..<spec.rows).contains(nr) && (0..<spec.cols).contains(nc) { grid[nr][nc] ^= 1 }
            }
            if grid == spec.targetGrid { winGrid("All lights out! Win recorded.") }

        case "peg_solitaire":
            if let sel = selectedCell {
                selectedCell = nil
                if sel == (r, c) { return }
                if grid[r][c] == 1 { selectedCell = (r, c); return }
                let dr = r - sel.0, dc = c - sel.1
                if (abs(dr) == 2 && dc == 0) || (abs(dc) == 2 && dr == 0),
                   grid[sel.0][sel.1] == 1, grid[sel.0 + dr/2][sel.1 + dc/2] == 1, grid[r][c] == 0 {
                    grid[sel.0][sel.1] = 0; grid[sel.0 + dr/2][sel.1 + dc/2] = 0; grid[r][c] = 1
                    let remaining = grid.flatMap { $0 }.filter { $0 == 1 }.count
                    if remaining == 1 { winGrid("1 peg left! Win recorded.") }
                } else {
                    recordGridMistake("Jump orthogonally over 1 peg into an empty hole.")
                }
            } else if grid[r][c] == 1 {
                selectedCell = (r, c)
            }

        case "knights_tour_board":
            let dr = abs(r - knightPos.0), dc = abs(c - knightPos.1)
            guard dr * dc == 2, grid[r][c] == 0 else {
                recordGridMistake("Illegal knight move or square already visited.")
                return
            }
            stepCount += 1; grid[r][c] = stepCount; knightPos = (r, c)
            if stepCount == spec.rows * spec.cols { winGrid("Full Knight's Tour! Win recorded.") }

        case "laser_mirror_grid":
            guard grid[r][c] == 1 || grid[r][c] == 2 else { return }
            grid[r][c] = (grid[r][c] == 1) ? 2 : 1
            let ray = traceLaserRay()
            if ray.hitSensor {
                winGrid("Beam hit target sensor! Advancing to next stage...")
            } else {
                status = "Rotated mirror at (\(r + 1),\(c + 1)). Beam path: \(ray.points.count) cells."
            }

        default: // pentomino_packing
            grid[r][c] ^= 1
            if grid == spec.targetGrid { winGrid("Silhouette packed! Win recorded.") }
        }
    }

    private func traceLaserRay() -> (points: [(Int, Int)], hitSensor: Bool) {
        var r = 0, c = 0, dr = 0, dc = 1
        var pts: [(Int, Int)] = [(0, 0)]
        var visited = Set<Int>()
        for _ in 0..<(spec.rows * spec.cols * 2) {
            let nr = r + dr, nc = c + dc
            guard (0..<spec.rows).contains(nr), (0..<spec.cols).contains(nc) else { break }
            let val = grid[nr][nc]
            if val == -1 { break } // Hit obstacle
            pts.append((nr, nc))
            if val == 9 { return (pts, true) }
            let stateKey = (nr * spec.cols + nc) * 16 + ((dr + 1) * 4 + (dc + 1))
            if !visited.insert(stateKey).inserted { break }
            r = nr; c = nc
            if val == 1 { // '/'
                let ndr = -dc, ndc = -dr
                dr = ndr; dc = ndc
            } else if val == 2 { // '\'
                let ndr = dc, ndc = dr
                dr = ndr; dc = ndc
            }
        }
        return (pts, false)
    }

    private func findZero() -> (Int, Int)? {
        for r in 0..<spec.rows { for c in 0..<spec.cols where grid[r][c] == 0 { return (r, c) } }
        return nil
    }

    private func applyGridHint() {
        guard !solved && !isLost && hintsUsed < maxHints else { return }
        hintsUsed += 1
        if hintsUsed >= maxHints {
            isLost = true
            if !hasRecorded {
                hasRecorded = true
                let secs = elapsedNow()
                frozenSecs = secs
                onComplete?(false, secs)
            }
            status = "Game Over — 5/5 hints used. Loss recorded."
            return
        }
        if spec.puzzleID == "knights_tour_board" {
            let jumps = [(-2, -1), (-2, 1), (-1, -2), (-1, 2), (1, -2), (1, 2), (2, -1), (2, 1)]
            let valid = jumps.compactMap { dr, dc -> (Int, Int)? in
                let nr = knightPos.0 + dr, nc = knightPos.1 + dc
                return (0..<spec.rows).contains(nr) && (0..<spec.cols).contains(nc) && grid[nr][nc] == 0 ? (nr, nc) : nil
            }
            if let best = valid.min(by: { a, b in
                let degA = jumps.filter { let r = a.0+$0.0, c = a.1+$0.1; return (0..<spec.rows).contains(r) && (0..<spec.cols).contains(c) && grid[r][c] == 0 }.count
                let degB = jumps.filter { let r = b.0+$0.0, c = b.1+$0.1; return (0..<spec.rows).contains(r) && (0..<spec.cols).contains(c) && grid[r][c] == 0 }.count
                return degA < degB
            }) {
                stepCount += 1; grid[best.0][best.1] = stepCount; knightPos = best
                status = "Warnsdorff Hint: jumped to (\(best.0 + 1),\(best.1 + 1)) (\(maxHints - hintsUsed) left)."
                if stepCount == spec.rows * spec.cols { winGrid("Full Knight's Tour! Win recorded.") }
            }
        } else if let (r, c) = spec.hintSequence.first(where: { grid[$0.0][$0.1] != 0 }) {
            tapGridCell(r, c)
            status = "Hint applied at (\(r + 1),\(c + 1)) (\(maxHints - hintsUsed) left)."
        } else {
            status = "Hint noted (\(maxHints - hintsUsed) left)."
        }
    }

    private func winGrid(_ msg: String) {
        solved = true
        if !hasRecorded {
            hasRecorded = true; let secs = elapsedNow(); frozenSecs = secs; onComplete?(true, secs)
        }
        status = msg
    }

    private func recordGridMistake(_ reason: String) {
        mistakes += 1
        if mistakes >= maxMistakes {
            isLost = true
            if !hasRecorded {
                hasRecorded = true; let secs = elapsedNow(); frozenSecs = secs; onComplete?(false, secs)
            }
            status = "Game Over — 5/5 mistakes reached. Loss recorded."
        } else {
            status = "\(reason) (Mistake \(mistakes)/\(maxMistakes))"
        }
    }
}

// MARK: - 4. Transfer & Crossing Board (Water Sort, River Crossing, Frog Leap)
public struct TransferBoardView: View {
    public let entry: TactilePuzzleEntry
    public let spec: TransferSpec
    public let onComplete: ((Bool, Int) -> Void)?

    @State private var tubes: [[Int]]
    @State private var selectedTube: Int?
    @State private var leftBank: Set<Int>
    @State private var rightBank: Set<Int> = []
    @State private var boatOnLeft = true
    @State private var frogs: [Int]
    @State private var mistakes = 0
    @State private var hintsUsed = 0
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecorded = false
    @State private var status = "Tap tubes/passengers/frogs to solve."
    @State private var startDate = Date()
    @State private var frozenSecs: Int?
    private let maxHints = 5
    private let maxMistakes = 5

    private static let liquidColors: [Color] = [.clear, .red, .orange, KnotasDesignTokens.accentGoldBright, .green, KnotasDesignTokens.accentBrandDark]

    public init(entry: TactilePuzzleEntry, spec: TransferSpec, onComplete: ((Bool, Int) -> Void)? = nil) {
        self.entry = entry
        self.spec = spec
        self.onComplete = onComplete
        _tubes = State(initialValue: spec.initialTubes)
        _leftBank = State(initialValue: Set(0..<spec.passengerNames.count))
        _frogs = State(initialValue: spec.initialFrogs)
    }

    private func elapsedNow() -> Int { frozenSecs ?? max(0, Int(Date().timeIntervalSince(startDate))) }

    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                LiveSolveTimerCard(puzzleName: entry.name, startDate: startDate, isPaused: frozenSecs != nil, frozenSeconds: frozenSecs, mistakes: mistakes, maxMistakes: maxMistakes, status: status, statusTint: solved ? .green : .secondary)
                    .padding(.horizontal)

                if spec.puzzleID == "water_sort_tubes" {
                    let cols = Array(repeating: GridItem(.flexible(), spacing: 10), count: min(4, max(3, (tubes.count + 1) / 2)))
                    LazyVGrid(columns: cols, spacing: 10) {
                        ForEach(0..<tubes.count, id: \.self) { idx in
                            let isSel = selectedTube == idx
                            Button {
                                tapTube(idx)
                            } label: {
                                VStack(spacing: 3) {
                                    Spacer(minLength: 0)
                                    ForEach(Array(tubes[idx].reversed().enumerated()), id: \.offset) { _, colorIdx in
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Self.liquidColors[colorIdx % Self.liquidColors.count])
                                            .frame(height: 22)
                                    }
                                }
                                .padding(5)
                                .frame(maxWidth: .infinity, minHeight: 112, maxHeight: 112)
                                .knotas3DTile(cornerRadius: 12, borderColor: isSel ? KnotasDesignTokens.accentGold : KnotasDesignTokens.accentBrandLight, borderWidth: isSel ? 2.5 : 1.5)
                            }
                            .buttonStyle(.plain)
                            .disabled(solved || isLost || (selectedTube == nil && tubes[idx].isEmpty))
                            .accessibilityLabel(tubeAccessibilityLabel(idx))
                            .accessibilityValue(isSel ? "Selected" : "Not selected")
                            .accessibilityHint("Select a source tube, then select an empty or matching destination tube.")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(12)
                    .knotas3DBoard()
                    .padding(.horizontal)
                    .frame(maxWidth: 620)
                    .frame(maxWidth: .infinity)
                } else if spec.puzzleID == "river_crossing_logic" {
                    HStack(spacing: 12) {
                        VStack {
                            Text("Left Bank").font(.caption.bold())
                            ForEach(spec.passengerNames.indices, id: \.self) { idx in
                                if leftBank.contains(idx) {
                                    Button {
                                        ferry(idx, fromLeft: true)
                                    } label: {
                                        HStack(spacing: 6) {
                                            Image(passengerAsset(spec.passengerNames[idx]))
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 22, height: 22)
                                                .clipShape(Circle())
                                            Text(spec.passengerNames[idx])
                                        }
                                    }
                                    .buttonStyle(KnotasSecondaryButtonStyle())
                                    .disabled(solved || isLost || !boatOnLeft)
                                    .accessibilityLabel("\(spec.passengerNames[idx]), left bank")
                                    .accessibilityHint("Move this passenger to the right bank with the boat.")
                                }
                            }
                        }.frame(maxWidth: .infinity)
                        VStack(spacing: 6) {
                            Image("InGame_BrassBoat")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 44, height: 44)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.45), lineWidth: 1))
                                .accessibilityHidden(true)
                            Text(boatOnLeft ? "→" : "←").font(.caption.bold())
                            Button("Row Empty") { rowEmpty() }
                                .buttonStyle(KnotasSecondaryButtonStyle())
                                .disabled(solved || isLost)
                                .accessibilityLabel("Move the boat alone to the other bank")
                        }.frame(maxWidth: .infinity)
                        VStack {
                            Text("Right Bank").font(.caption.bold())
                            ForEach(spec.passengerNames.indices, id: \.self) { idx in
                                if rightBank.contains(idx) {
                                    Button {
                                        ferry(idx, fromLeft: false)
                                    } label: {
                                        HStack(spacing: 6) {
                                            Image(passengerAsset(spec.passengerNames[idx]))
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 22, height: 22)
                                                .clipShape(Circle())
                                            Text(spec.passengerNames[idx])
                                        }
                                    }
                                    .buttonStyle(KnotasSecondaryButtonStyle())
                                    .disabled(solved || isLost || boatOnLeft)
                                    .accessibilityLabel("\(spec.passengerNames[idx]), right bank")
                                    .accessibilityHint("Move this passenger to the left bank with the boat.")
                                }
                            }
                        }.frame(maxWidth: .infinity)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(12)
                    .knotas3DBoard()
                    .padding(.horizontal)
                    .frame(maxWidth: 620)
                    .frame(maxWidth: .infinity)
                } else {
                    HStack(spacing: 6) {
                        ForEach(0..<frogs.count, id: \.self) { idx in
                            Button {
                                tapFrog(idx)
                            } label: {
                                ZStack {
                                    if frogs[idx] == 1 {
                                        Image("InGame_FrogGold")
                                            .resizable()
                                            .scaledToFill()
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                    } else if frogs[idx] == 2 {
                                        Image("InGame_FrogSapphire")
                                            .resizable()
                                            .scaledToFill()
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                    } else {
                                        Text("○").font(.headline)
                                    }
                                }
                                .frame(maxWidth: .infinity, minHeight: 50, maxHeight: 50)
                                .knotas3DTile(cornerRadius: 8)
                            }
                            .buttonStyle(.plain)
                            .disabled(solved || isLost || frogs[idx] == 0)
                            .accessibilityLabel(frogAccessibilityLabel(idx))
                            .accessibilityHint("Move this frog forward or jump over the next frog.")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(10)
                    .knotas3DBoard()
                    .padding(.horizontal)
                    .frame(maxWidth: 620)
                    .frame(maxWidth: .infinity)
                }

                HStack(spacing: 8) {
                    Button("Reset") {
                        tubes = spec.initialTubes; leftBank = Set(0..<spec.passengerNames.count); rightBank = []; boatOnLeft = true; frogs = spec.initialFrogs
                        selectedTube = nil; mistakes = 0; hintsUsed = 0; solved = false; isLost = false; hasRecorded = false
                        startDate = Date(); frozenSecs = nil; status = "Reset."
                    }.buttonStyle(KnotasSecondaryButtonStyle())
                }
            }
        }
    }

    private func passengerAsset(_ name: String) -> String {
        switch name.lowercased() {
        case "wolf": "InGame_WolfToken"
        case "goat": "InGame_GoatToken"
        default: "InGame_CabbageToken"
        }
    }

    private func tubeAccessibilityLabel(_ index: Int) -> String {
        let contents = tubes[index].reversed().map { colorIndex in
            switch colorIndex {
            case 1: "red"
            case 2: "orange"
            case 3: "gold"
            case 4: "green"
            case 5: "blue"
            default: "unknown color"
            }
        }.joined(separator: ", ")
        return "Tube \(index + 1), \(tubes[index].count) of \(spec.tubeCapacity) layers, \(contents.isEmpty ? "empty" : contents)"
    }

    private func frogAccessibilityLabel(_ index: Int) -> String {
        let position = "Position \(index + 1)"
        switch frogs[index] {
        case 1: return "\(position), gold team frog, moves right"
        case 2: return "\(position), sapphire team frog, moves left"
        default: return "\(position), empty space"
        }
    }

    private func tapTube(_ idx: Int) {
        guard !solved && !isLost else { return }
        guard let src = selectedTube else {
            if !tubes[idx].isEmpty { selectedTube = idx; status = "Selected tube \(idx + 1)." }
            return
        }
        selectedTube = nil
        if src == idx { return }
        guard let top = tubes[src].last else { return }
        if tubes[idx].count >= spec.tubeCapacity || (tubes[idx].last != nil && tubes[idx].last != top) {
            recordMistake("Incompatible pour: destination must match color or be empty.")
            return
        }
        tubes[src].removeLast()
        tubes[idx].append(top)
        if tubes.allSatisfy({ $0.isEmpty || ($0.count == spec.tubeCapacity && Set($0).count == 1) }) {
            win("All tubes sorted! Win recorded.")
        }
    }

    private func ferry(_ idx: Int, fromLeft: Bool) {
        guard !solved && !isLost, fromLeft == boatOnLeft else { recordMistake("Boat is on the opposite bank."); return }
        if fromLeft { leftBank.remove(idx); rightBank.insert(idx) } else { rightBank.remove(idx); leftBank.insert(idx) }
        boatOnLeft.toggle()
        let unattended = boatOnLeft ? rightBank : leftBank
        for (a, b) in spec.conflictPairs where unattended.contains(a) && unattended.contains(b) {
            if fromLeft { rightBank.remove(idx); leftBank.insert(idx) } else { leftBank.remove(idx); rightBank.insert(idx) }
            boatOnLeft.toggle()
            recordMistake("\(spec.passengerNames[a]) & \(spec.passengerNames[b]) left unattended!")
            return
        }
        if rightBank.count == spec.passengerNames.count { win("All passengers ferried safely! Win recorded.") }
    }

    private func rowEmpty() {
        guard !solved && !isLost else { return }
        boatOnLeft.toggle()
        let unattended = boatOnLeft ? rightBank : leftBank
        for (a, b) in spec.conflictPairs where unattended.contains(a) && unattended.contains(b) {
            boatOnLeft.toggle()
            recordMistake("\(spec.passengerNames[a]) & \(spec.passengerNames[b]) left unattended!")
            return
        }
    }

    private func tapFrog(_ idx: Int) {
        guard !solved && !isLost else { return }
        let f = frogs[idx]
        guard f != 0 else { return }
        let dir = f == 1 ? 1 : -1
        if (0..<frogs.count).contains(idx + dir), frogs[idx + dir] == 0 {
            frogs[idx] = 0; frogs[idx + dir] = f
        } else if (0..<frogs.count).contains(idx + 2 * dir), frogs[idx + dir] != 0, frogs[idx + 2 * dir] == 0 {
            frogs[idx] = 0; frogs[idx + 2 * dir] = f
        } else {
            recordMistake("Frog cannot move forward or jump.")
            return
        }
        let n = (frogs.count - 1) / 2
        if frogs == Array(repeating: 2, count: n) + [0] + Array(repeating: 1, count: n) {
            win("Frog teams swapped! Win recorded.")
        }
    }

    private func win(_ msg: String) {
        solved = true
        if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(true, s) }
        status = msg
    }

    private func recordMistake(_ msg: String) {
        mistakes += 1
        if mistakes >= maxMistakes {
            isLost = true
            if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(false, s) }
            status = "Game Over — 5/5 mistakes reached. Loss recorded."
        } else {
            status = "\(msg) (Mistake \(mistakes)/\(maxMistakes))"
        }
    }
}

// MARK: - 5. Gear & Coupled-Dial Lock Board
public struct DialLockBoardView: View {
    public let entry: TactilePuzzleEntry
    public let spec: DialLockSpec
    public let onComplete: ((Bool, Int) -> Void)?

    @State private var dials: [Int]
    @State private var mistakes = 0
    @State private var hintsUsed = 0
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecorded = false
    @State private var status = "Rotate coupled dials until all read 0."
    @State private var startDate = Date()
    @State private var frozenSecs: Int?
    private let maxHints = 5
    private let maxMistakes = 5

    public init(entry: TactilePuzzleEntry, spec: DialLockSpec, onComplete: ((Bool, Int) -> Void)? = nil) {
        self.entry = entry
        self.spec = spec
        self.onComplete = onComplete
        _dials = State(initialValue: spec.initialDials)
    }

    private func elapsedNow() -> Int { frozenSecs ?? max(0, Int(Date().timeIntervalSince(startDate))) }

    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                LiveSolveTimerCard(puzzleName: entry.name, startDate: startDate, isPaused: frozenSecs != nil, frozenSeconds: frozenSecs, mistakes: mistakes, maxMistakes: maxMistakes, status: status, statusTint: solved ? .green : .secondary)
                    .padding(.horizontal)

                HStack(spacing: 10) {
                    ForEach(0..<spec.dialCount, id: \.self) { idx in
                        Button {
                            turnDial(idx, delta: 1)
                        } label: {
                            VStack(spacing: 6) {
                                Image("InGame_GoldGear")
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 34, height: 34)
                                    .clipShape(Circle())
                                    .overlay(Circle().stroke(dials[idx] == 0 ? Color.green : KnotasDesignTokens.accentGold, lineWidth: 1.5))
                                    .rotationEffect(.degrees(Double(dials[idx]) * (360.0 / Double(spec.modulus))))
                                Text("\(dials[idx])")
                                    .font(.title3.monospacedDigit().bold())
                                Text("Dial \(idx + 1)")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, minHeight: 96)
                            .knotas3DTile(cornerRadius: 12, borderColor: dials[idx] == 0 ? .green : KnotasDesignTokens.accentBrandLight, borderWidth: 1.5)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Gear dial \(idx + 1)")
                        .accessibilityValue("\(dials[idx]) of \(spec.modulus - 1)")
                        .accessibilityHint("Turn this dial clockwise; connected dials may also move.")
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(12)
                .knotas3DBoard()
                .padding(.horizontal)
                .disabled(solved || isLost)
                .frame(maxWidth: 620)
                .frame(maxWidth: .infinity)

                HStack(spacing: 8) {
                    Button("Reset") {
                        dials = spec.initialDials; mistakes = 0; hintsUsed = 0; solved = false; isLost = false; hasRecorded = false
                        startDate = Date(); frozenSecs = nil; status = "Dials reset."
                    }.buttonStyle(KnotasSecondaryButtonStyle())

                    Button("Hint (\(maxHints - hintsUsed))") {
                        guard !solved && !isLost && hintsUsed < maxHints else { return }
                        hintsUsed += 1
                        if hintsUsed >= maxHints {
                            isLost = true
                            if !hasRecorded {
                                hasRecorded = true
                                let secs = elapsedNow()
                                frozenSecs = secs
                                onComplete?(false, secs)
                            }
                            status = "Game Over — 5/5 hints used. Loss recorded."
                            return
                        }
                        if let pick = (0..<spec.dialCount).first(where: { dials[$0] != 0 }) {
                            turnDial(pick, delta: spec.modulus - 1)
                            status = "Hint: stepped Dial \(pick + 1) back (\(maxHints - hintsUsed) left)."
                        }
                    }
                    .disabled(hintsUsed >= maxHints || solved || isLost)
                    .buttonStyle(KnotasSecondaryButtonStyle())

                    Button("Check") {
                        if dials.allSatisfy({ $0 == 0 }) {
                            solved = true
                            if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(true, s) }
                            status = "Lock opened! Win recorded."
                        } else {
                            mistakes += 1
                            if mistakes >= maxMistakes {
                                isLost = true
                                dials = Array(repeating: 0, count: spec.dialCount)
                                if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(false, s) }
                                status = "Game Over — 5/5 mistakes reached."
                            } else {
                                status = "Dials not aligned at 0 (Mistake \(mistakes)/\(maxMistakes))."
                            }
                        }
                    }
                    .disabled(solved || isLost)
                    .buttonStyle(KnotasPrimaryButtonStyle(tint: solved ? .green : KnotasDesignTokens.accentBrandLight))
                }
            }
        }
    }

    private func turnDial(_ idx: Int, delta: Int) {
        guard !solved && !isLost else { return }
        for j in 0..<spec.dialCount {
            dials[j] = (dials[j] + spec.couplingOffsets[idx][j] * delta) % spec.modulus
        }
        if dials.allSatisfy({ $0 == 0 }) {
            solved = true
            if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(true, s) }
            status = "Lock opened! Win recorded."
        }
    }
}
