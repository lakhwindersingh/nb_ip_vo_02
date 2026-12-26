import SwiftUI
import IndianGamesKit

public struct VargaGameHostView: View {
    public let entry: IndianGameEntry
    @State private var level: DifficultyLevel
    @State private var puzzleSeed: UInt64 = UInt64.random(in: 2...UInt64.max)
    public let onMatchComplete: ((DifficultyLevel, Bool, Int) -> Void)?

    public init(entry: IndianGameEntry, level: DifficultyLevel = .beginner, onMatchComplete: ((DifficultyLevel, Bool, Int) -> Void)? = nil) {
        self.entry = entry
        _level = State(initialValue: level)
        self.onMatchComplete = onMatchComplete
    }

    public var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                VargaThemePicker()
                Button("New") {
                    puzzleSeed = UInt64.random(in: 2...UInt64.max)
                }
                .buttonStyle(VargaSecondaryButtonStyle())
            }
            .padding(.horizontal, 10)

            Group {
                switch entry.id {
                case "chaturanga", "ashtapada":
                    ChaturangaBoardView(entry: entry, spec: IndianGamesLibrary.board8x8Spec(for: entry.id, level: level, seed: puzzleSeed)) { won, secs in
                        onMatchComplete?(level, won, secs)
                    }
                    .id("\(entry.id)-\(level.rawValue)-\(puzzleSeed)")

                case "pachisi", "chaupar", "dayakattai", "gyan_chauper":
                    CowrieRaceBoardView(entry: entry, spec: IndianGamesLibrary.raceSpec(for: entry.id, level: level, seed: puzzleSeed)) { won, secs in
                        onMatchComplete?(level, won, secs)
                    }
                    .id("\(entry.id)-\(level.rawValue)-\(puzzleSeed)")

                case "pallanguzhi", "carrom_strike":
                    MancalaCarromBoardView(entry: entry, spec: IndianGamesLibrary.mancalaCarromSpec(for: entry.id, level: level, seed: puzzleSeed)) { won, secs in
                        onMatchComplete?(level, won, secs)
                    }
                    .id("\(entry.id)-\(level.rawValue)-\(puzzleSeed)")

                default:
                    GraphWarBoardView(entry: entry, spec: IndianGamesLibrary.graphWarSpec(for: entry.id, level: level, seed: puzzleSeed)) { won, secs in
                        onMatchComplete?(level, won, secs)
                    }
                    .id("\(entry.id)-\(level.rawValue)-\(puzzleSeed)")
                }
            }
            Spacer(minLength: 0)
        }
        .navigationTitle(entry.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}

// MARK: - 1. Graph War, Concentric Circle, Hunt & Alignment Board (10 Games)
public struct GraphWarBoardView: View {
    public let entry: IndianGameEntry
    public let spec: GraphWarSpec
    public let onComplete: ((Bool, Int) -> Void)?

    @State private var owners: [Int]
    @State private var dropReserve: Int
    @State private var selectedNode: Int? = nil
    @State private var playerCaptures = 0
    @State private var aiCaptures = 0
    @State private var mistakes = 0
    @State private var hintsUsed = 0
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecorded = false
    @State private var status: String
    @State private var startDate = Date()
    @State private var frozenSecs: Int? = nil
    private let maxHints = 10
    private let maxMistakes = 5

    public init(entry: IndianGameEntry, spec: GraphWarSpec, onComplete: ((Bool, Int) -> Void)? = nil) {
        self.entry = entry
        self.spec = spec
        self.onComplete = onComplete
        _owners = State(initialValue: spec.initialOwners)
        _dropReserve = State(initialValue: spec.initialDropReserve)
        _status = State(initialValue: spec.initialDropReserve > 0
            ? "Tap an empty point to drop a piece (\(spec.initialDropReserve) left in reserve)."
            : "Tap your Gold piece, then an adjacent empty point or leap over Sapphire.")
    }

    private func elapsedNow() -> Int { frozenSecs ?? max(0, Int(Date().timeIntervalSince(startDate))) }

    private var playerSprite: String {
        switch entry.id {
        case "aadu_puli_aattam", "bagh_bandhi": "InGame_Goat"
        case "kaooa": "InGame_Crow"
        default: "InGame_WarriorGold"
        }
    }

    private var aiSprite: String {
        switch entry.id {
        case "aadu_puli_aattam", "bagh_bandhi": "InGame_Tiger"
        case "kaooa": "InGame_Vulture"
        default: "InGame_WarriorSapphire"
        }
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                LiveSolveTimerCard(puzzleName: entry.name, startDate: startDate, isPaused: frozenSecs != nil, frozenSeconds: frozenSecs)
                    .padding(.horizontal)
                MistakeCounterPill(mistakes: mistakes, maxMistakes: maxMistakes)

                HStack {
                    Text(dropReserve > 0 ? "Reserve: \(dropReserve)" : "Gold: \(owners.filter { $0 == 1 }.count)")
                    Spacer()
                    Text("Captured: \(playerCaptures) • AI Captures: \(aiCaptures)")
                }
                .font(.caption.monospacedDigit().bold())
                .foregroundStyle(.secondary)
                .padding(.horizontal)

                GeometryReader { geo in
                    let w = geo.size.width
                    let h = geo.size.height
                    ZStack {
                        Canvas { ctx, size in
                            let ringStyle = StrokeStyle(lineWidth: 1.25, lineCap: .round, dash: [2.5, 4.5])
                            let edgeStyle = StrokeStyle(lineWidth: 1.35, lineCap: .round, dash: [4.5, 4.5])
                            let lineColor = VargaDesignTokens.accentBrandLight.opacity(0.42)
                            if spec.isConcentricCircle {
                                for r in 1...spec.ringCount {
                                    let rad = 0.11 * Double(r) * min(size.width, size.height)
                                    let rect = CGRect(x: size.width * 0.5 - rad, y: size.height * 0.5 - rad, width: rad * 2, height: rad * 2)
                                    ctx.stroke(Path(ellipseIn: rect), with: .color(lineColor), style: ringStyle)
                                }
                            }
                            for (u, v) in spec.edges {
                                let a = spec.nodes[u], b = spec.nodes[v]
                                var p = Path()
                                p.move(to: CGPoint(x: a.x * size.width, y: a.y * size.height))
                                p.addLine(to: CGPoint(x: b.x * size.width, y: b.y * size.height))
                                ctx.stroke(p, with: .color(lineColor), style: edgeStyle)
                            }
                        }

                        ForEach(spec.nodes, id: \.id) { node in
                            let owner = owners[node.id]
                            let isSel = selectedNode == node.id
                            Button {
                                tapNode(node.id)
                            } label: {
                                ZStack {
                                    if owner == 0 {
                                        Circle()
                                            .fill(isSel ? VargaDesignTokens.accentGold.opacity(0.45) : VargaDesignTokens.accentBrandLight.opacity(0.28))
                                            .frame(width: 9, height: 9)
                                            .overlay(
                                                Circle()
                                                    .strokeBorder(
                                                        isSel ? VargaDesignTokens.accentGold : VargaDesignTokens.accentBrandLight.opacity(0.45),
                                                        style: StrokeStyle(lineWidth: 1, dash: [2, 2])
                                                    )
                                                    .frame(width: 15, height: 15)
                                            )
                                    } else {
                                        if isSel {
                                            Circle()
                                                .strokeBorder(VargaDesignTokens.accentGold, style: StrokeStyle(lineWidth: 2, dash: [3, 3]))
                                                .frame(width: 56, height: 56)
                                        }
                                        Image(owner == 1 ? playerSprite : aiSprite)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 54, height: 54)
                                            .vargaAssetTheme(isPlayer: owner == 1)
                                            .shadow(color: .black.opacity(0.32), radius: 3.5, x: 0, y: 2)
                                    }
                                }
                                .frame(width: 58, height: 58)
                                .contentShape(Circle())
                            }
                            .buttonStyle(.plain)
                            .position(x: node.x * w, y: node.y * h)
                        }
                    }
                }
                .frame(minHeight: 420, maxHeight: 460)
                .padding(8)
                .varga3DBoard()
                .padding(.horizontal, 6)

                HStack(spacing: 8) {
                    Button("Reset") {
                        owners = spec.initialOwners; dropReserve = spec.initialDropReserve
                        selectedNode = nil; playerCaptures = 0; aiCaptures = 0
                        mistakes = 0; hintsUsed = 0; solved = false; isLost = false; hasRecorded = false
                        startDate = Date(); frozenSecs = nil; status = "Board reset."
                    }.buttonStyle(VargaSecondaryButtonStyle())

                    Button("Hint (\(maxHints - hintsUsed))") {
                        applyHint()
                    }
                    .disabled(hintsUsed >= maxHints)
                    .buttonStyle(VargaSecondaryButtonStyle())
                }
                Text(status).font(.footnote).foregroundStyle(solved ? .green : .secondary).multilineTextAlignment(.center).padding(.horizontal)
            }
        }
    }

    private func areAdjacent(_ a: Int, _ b: Int) -> Bool {
        spec.edges.contains { ($0.0 == a && $0.1 == b) || ($0.0 == b && $0.1 == a) }
    }

    private func tapNode(_ id: Int) {
        guard !solved && !isLost else { return }

        // Drop phase for Hunt games (Aadu Puli Aattam, Bagh-Bandhi, Kaooa)
        if dropReserve > 0 {
            guard owners[id] == 0 else { recordMistake("Point \(id + 1) is already occupied."); return }
            owners[id] = 1
            dropReserve -= 1
            performAITurn()
            return
        }

        guard let src = selectedNode else {
            if owners[id] == 1 { selectedNode = id; status = "Selected piece at point \(id + 1)." }
            else { recordMistake("Select one of your Gold pieces first.") }
            return
        }
        selectedNode = nil
        if src == id { return }
        guard owners[id] == 0 else { recordMistake("Destination point must be empty."); return }

        if let jmp = spec.jumps.first(where: { $0.from == src && $0.to == id && owners[$0.over] == 2 }) {
            owners[src] = 0; owners[jmp.over] = 0; owners[id] = 1
            playerCaptures += 1
            status = "Captured AI piece!"
            if checkWinOrLossAfterPlayer() { return }
            performAITurn()
        } else if areAdjacent(src, id) {
            owners[src] = 0; owners[id] = 1
            if checkWinOrLossAfterPlayer() { return }
            performAITurn()
        } else {
            recordMistake("Illegal move: must move 1 step along a line or leap an adjacent enemy.")
        }
    }

    private func checkWinOrLossAfterPlayer() -> Bool {
        if entry.id == "tant_fant" {
            let lines = [[0,1,2],[3,4,5],[6,7,8],[0,3,6],[1,4,7],[2,5,8],[0,4,8],[2,4,6]]
            // Exclude player home row [6,7,8]
            if lines.dropLast(0).contains(where: { $0 != [6,7,8] && $0.allSatisfy { owners[$0] == 1 } }) {
                markOutcome(won: true, msg: "3-in-a-row alignment! Win recorded.")
                return true
            }
        } else if spec.isHuntGame {
            let aiNodes = owners.indices.filter { owners[$0] == 2 }
            let canAIJump = spec.jumps.contains { owners[$0.from] == 2 && owners[$0.over] == 1 && owners[$0.to] == 0 }
            let canAIStep = aiNodes.contains { u in spec.edges.contains { ($0.0 == u && owners[$0.1] == 0) || ($0.1 == u && owners[$0.0] == 0) } }
            if !canAIJump && !canAIStep {
                markOutcome(won: true, msg: "Tigers/Vulture trapped! Win recorded.")
                return true
            }
        } else if !owners.contains(2) {
            markOutcome(won: true, msg: "All opposing war pieces captured! Win recorded.")
            return true
        }
        return false
    }

    private func performAITurn() {
        guard !solved && !isLost else { return }
        if let jmp = spec.jumps.first(where: { owners[$0.from] == 2 && owners[$0.over] == 1 && owners[$0.to] == 0 }) {
            owners[jmp.from] = 0; owners[jmp.over] = 0; owners[jmp.to] = 2
            aiCaptures += 1
            if spec.isHuntGame && aiCaptures >= spec.captureTargetToWin {
                markOutcome(won: false, msg: "AI reached \(spec.captureTargetToWin) captures. Loss recorded.")
                return
            }
            if !spec.isHuntGame && !owners.contains(1) {
                markOutcome(won: false, msg: "All your pieces were captured. Loss recorded.")
                return
            }
            status = "AI leap-captured a piece! Your move."
            return
        }
        let aiNodes = owners.indices.filter { owners[$0] == 2 }
        for u in aiNodes {
            for (a, b) in spec.edges {
                let target = a == u ? b : (b == u ? a : -1)
                if target != -1 && owners[target] == 0 {
                    owners[u] = 0; owners[target] = 2
                    status = dropReserve > 0 ? "AI moved. Tap an empty point to drop (\(dropReserve) left)." : "AI moved. Your turn."
                    return
                }
            }
        }
        if spec.isHuntGame {
            markOutcome(won: true, msg: "AI immobilized! Win recorded.")
        }
    }

    private func applyHint() {
        guard !solved && !isLost && hintsUsed < maxHints else { return }
        hintsUsed += 1
        if dropReserve > 0, let empty = owners.firstIndex(of: 0) {
            owners[empty] = 1; dropReserve -= 1
            status = "Hint: dropped piece at point \(empty + 1) (\(maxHints - hintsUsed) left)."
            performAITurn()
            return
        }
        if let jmp = spec.jumps.first(where: { owners[$0.from] == 1 && owners[$0.over] == 2 && owners[$0.to] == 0 }) {
            owners[jmp.from] = 0; owners[jmp.over] = 0; owners[jmp.to] = 1
            playerCaptures += 1
            status = "Hint: leap-captured AI piece! (\(maxHints - hintsUsed) left)."
            if !checkWinOrLossAfterPlayer() { performAITurn() }
            return
        }
        for u in owners.indices where owners[u] == 1 {
            for (a, b) in spec.edges {
                let t = a == u ? b : (b == u ? a : -1)
                if t != -1 && owners[t] == 0 {
                    owners[u] = 0; owners[t] = 1
                    status = "Hint: advanced piece to point \(t + 1) (\(maxHints - hintsUsed) left)."
                    if !checkWinOrLossAfterPlayer() { performAITurn() }
                    return
                }
            }
        }
    }

    private func markOutcome(won: Bool, msg: String) {
        if won { solved = true } else { isLost = true }
        if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(won, s) }
        status = msg
    }

    private func recordMistake(_ reason: String) {
        mistakes += 1
        if mistakes >= maxMistakes {
            markOutcome(won: false, msg: "Game Over — 5/5 mistakes reached. Loss recorded.")
        } else {
            status = "\(reason) (Mistake \(mistakes)/\(maxMistakes))"
        }
    }
}

// MARK: - 2. 8x8 Chaturanga & Ashtapada Board
public struct ChaturangaBoardView: View {
    public let entry: IndianGameEntry
    public let spec: Board8x8Spec
    public let onComplete: ((Bool, Int) -> Void)?

    @State private var board: [[ChaturangaPiece?]]
    @State private var selected: (Int, Int)? = nil
    @State private var playerPos = 0
    @State private var aiPos = 0
    @State private var lastCowrie = 0
    @State private var mistakes = 0
    @State private var hintsUsed = 0
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecorded = false
    @State private var status = "Play classical 8×8 Ashtapada rules."
    @State private var startDate = Date()
    @State private var frozenSecs: Int? = nil
    private let maxHints = 10
    private let maxMistakes = 5

    public init(entry: IndianGameEntry, spec: Board8x8Spec, onComplete: ((Bool, Int) -> Void)? = nil) {
        self.entry = entry
        self.spec = spec
        self.onComplete = onComplete
        _board = State(initialValue: spec.initialBoard)
    }

    private func elapsedNow() -> Int { frozenSecs ?? max(0, Int(Date().timeIntervalSince(startDate))) }

    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                LiveSolveTimerCard(puzzleName: entry.name, startDate: startDate, isPaused: frozenSecs != nil, frozenSeconds: frozenSecs)
                    .padding(.horizontal)
                MistakeCounterPill(mistakes: mistakes, maxMistakes: maxMistakes)

                if entry.id == "ashtapada" {
                    HStack(spacing: 12) {
                        Image("InGame_Cowrie")
                            .resizable().scaledToFit().frame(width: 44, height: 44)
                        VStack(alignment: .leading) {
                            Text("Spiral Progress: You \(playerPos)/64 • AI \(aiPos)/64").font(.caption.bold())
                            Text("Last Cowrie Throw: \(lastCowrie == 0 ? "-" : "\(lastCowrie)")").font(.caption2).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button("Throw Cowries") { throwAshtapada() }.buttonStyle(VargaPrimaryButtonStyle())
                    }
                    .padding(12).varga3DBoard().padding(.horizontal)
                }

                ZStack {
                    VStack(spacing: 0) {
                        ForEach(0..<8, id: \.self) { r in
                            HStack(spacing: 0) {
                                ForEach(0..<8, id: \.self) { c in
                                    let isCastle = spec.castleCoords.contains { $0 == (r, c) }
                                    let isSel = selected.map { $0 == (r, c) } ?? false
                                    let piece = board[r][c]
                                    Button {
                                        if entry.id == "chaturanga" { tapChaturanga(r, c) }
                                    } label: {
                                        ZStack {
                                            Rectangle()
                                                .fill(
                                                    isSel
                                                    ? VargaDesignTokens.accentGold.opacity(0.28)
                                                    : (isCastle
                                                       ? VargaDesignTokens.accentGold.opacity(0.11)
                                                       : ((r + c).isMultiple(of: 2) ? Color.clear : VargaDesignTokens.accentBrandLight.opacity(0.08)))
                                                )
                                            if let p = piece {
                                                Image(chaturangaAssetName(for: p))
                                                    .resizable()
                                                    .scaledToFit()
                                                    .padding(1)
                                                    .vargaAssetTheme(isPlayer: p.isGold)
                                                    .shadow(color: .black.opacity(0.32), radius: 2, x: 0, y: 1.5)
                                            } else if isCastle {
                                                Text("✕")
                                                    .font(.caption2)
                                                    .foregroundStyle(VargaDesignTokens.accentGold.opacity(0.55))
                                            }
                                            if isSel {
                                                RoundedRectangle(cornerRadius: 4)
                                                    .strokeBorder(VargaDesignTokens.accentGold, style: StrokeStyle(lineWidth: 1.8, dash: [3, 2]))
                                                    .padding(1.5)
                                            }
                                        }
                                        .frame(maxWidth: .infinity).aspectRatio(1, contentMode: .fit)
                                        .contentShape(Rectangle())
                                    }.buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    Canvas { ctx, size in
                        let dash = StrokeStyle(lineWidth: 0.9, dash: [3, 3])
                        let gridColor = VargaDesignTokens.accentBrandLight.opacity(0.28)
                        for i in 1..<8 {
                            let x = size.width * CGFloat(i) / 8.0
                            let y = size.height * CGFloat(i) / 8.0
                            var vPath = Path()
                            vPath.move(to: CGPoint(x: x, y: 0))
                            vPath.addLine(to: CGPoint(x: x, y: size.height))
                            ctx.stroke(vPath, with: .color(gridColor), style: dash)
                            var hPath = Path()
                            hPath.move(to: CGPoint(x: 0, y: y))
                            hPath.addLine(to: CGPoint(x: size.width, y: y))
                            ctx.stroke(hPath, with: .color(gridColor), style: dash)
                        }
                    }
                    .allowsHitTesting(false)
                }
                .padding(4).varga3DBoard().padding(.horizontal, 6)

                HStack(spacing: 8) {
                    Button("Reset") {
                        board = spec.initialBoard; selected = nil; playerPos = 0; aiPos = 0
                        mistakes = 0; hintsUsed = 0; solved = false; isLost = false; hasRecorded = false
                        startDate = Date(); frozenSecs = nil; status = "Reset."
                    }.buttonStyle(VargaSecondaryButtonStyle())
                }
                Text(status).font(.footnote).foregroundStyle(solved ? .green : .secondary)
            }
        }
    }

    private func throwAshtapada() {
        guard !solved && !isLost else { return }
        let roll = Int.random(in: 1...4)
        lastCowrie = roll
        if playerPos + roll <= 64 { playerPos += roll }
        if playerPos == 64 {
            solved = true
            if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(true, s) }
            status = "Reached center of Ashtapada! Win recorded."
            return
        }
        let aiRoll = Int.random(in: 1...4)
        if aiPos + aiRoll <= 64 { aiPos += aiRoll }
        if aiPos == 64 {
            isLost = true
            if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(false, s) }
            status = "AI reached center first. Loss recorded."
            return
        }
        status = "Rolled \(roll) on 4 cowries."
    }

    private func tapChaturanga(_ r: Int, _ c: Int) {
        guard !solved && !isLost else { return }
        guard let sel = selected else {
            if let p = board[r][c], p.isGold { selected = (r, c); status = "Selected \(p.kind.rawValue)." }
            return
        }
        selected = nil
        if sel == (r, c) { return }
        guard let piece = board[sel.0][sel.1] else { return }
        if let dest = board[r][c], dest.isGold { recordMistake("Cannot capture your own piece."); return }

        let dr = r - sel.0, dc = c - sel.1
        let legal: Bool
        switch piece.kind {
        case .raja: legal = max(abs(dr), abs(dc)) == 1
        case .mantri: legal = abs(dr) == 1 && abs(dc) == 1
        case .gaja: legal = abs(dr) == 2 && abs(dc) == 2 // Classical 2-diagonal leap
        case .ashva: legal = abs(dr) * abs(dc) == 2
        case .ratha: legal = (dr == 0 || dc == 0) && isClearLine(from: sel, to: (r, c))
        case .padati:
            legal = (dr == -1 && dc == 0 && board[r][c] == nil) || (dr == -1 && abs(dc) == 1 && board[r][c] != nil)
        }
        guard legal else { recordMistake("Illegal \(piece.kind.rawValue) move."); return }

        let capturedRaja = board[r][c]?.kind == .raja
        board[sel.0][sel.1] = nil
        board[r][c] = (piece.kind == .padati && r == 0) ? ChaturangaPiece(kind: .mantri, isGold: true) : piece
        if capturedRaja {
            solved = true
            if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(true, s) }
            status = "Captured enemy Raja! Victory recorded."
            return
        }
        // Simple AI reply: move any black piece forward or capture
        for ar in 0..<8 {
            for ac in 0..<8 {
                if let ap = board[ar][ac], !ap.isGold, ar + 1 < 8, board[ar + 1][ac]?.isGold != false {
                    board[ar][ac] = nil; board[ar + 1][ac] = ap
                    status = "Moved. AI replied."
                    return
                }
            }
        }
    }

    private func isClearLine(from: (Int, Int), to: (Int, Int)) -> Bool {
        let sr = (to.0 - from.0).signum(), sc = (to.1 - from.1).signum()
        var r = from.0 + sr, c = from.1 + sc
        while (r, c) != to {
            if board[r][c] != nil { return false }
            r += sr; c += sc
        }
        return true
    }

    private func chaturangaAssetName(for piece: ChaturangaPiece) -> String {
        let rank: String = switch piece.kind {
        case .raja: "Raja"
        case .mantri: "Mantri"
        case .gaja: "Gaja"
        case .ashva: "Ashva"
        case .ratha: "Ratha"
        case .padati: "Padati"
        }
        return "InGame_Chaturanga_\(rank)_\(piece.isGold ? "Gold" : "Sapphire")"
    }

    private func recordMistake(_ msg: String) {
        mistakes += 1
        if mistakes >= maxMistakes {
            isLost = true
            if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(false, s) }
            status = "Game Over — 5/5 mistakes reached."
        } else {
            status = "\(msg) (Mistake \(mistakes)/\(maxMistakes))"
        }
    }
}

// MARK: - 3. Cross-Circle Cowrie Race & Gyan Chauper Board
public struct CowrieRaceBoardView: View {
    public let entry: IndianGameEntry
    public let spec: RaceBoardSpec
    public let onComplete: ((Bool, Int) -> Void)?

    @State private var playerPos = 0
    @State private var aiPos = 0
    @State private var lastRoll = "-"
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecorded = false
    @State private var status = "Throw cowries/dice to advance toward Moksha/Charkoni."
    @State private var startDate = Date()
    @State private var frozenSecs: Int? = nil

    public init(entry: IndianGameEntry, spec: RaceBoardSpec, onComplete: ((Bool, Int) -> Void)? = nil) {
        self.entry = entry; self.spec = spec; self.onComplete = onComplete
    }

    private func elapsedNow() -> Int { frozenSecs ?? max(0, Int(Date().timeIntervalSince(startDate))) }

    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                LiveSolveTimerCard(puzzleName: entry.name, startDate: startDate, isPaused: frozenSecs != nil, frozenSeconds: frozenSecs)
                    .padding(.horizontal)

                HStack(spacing: 12) {
                    Image("InGame_Cowrie")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 60, height: 60)
                        .vargaAssetTheme(isPlayer: true)
                        .shadow(color: .black.opacity(0.28), radius: 3, x: 0, y: 2)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("You: \(playerPos)/\(spec.trackLength) • AI: \(aiPos)/\(spec.trackLength)").font(.caption.bold())
                        Text("Last Throw: \(lastRoll)").font(.caption2).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("Roll") { rollTurn() }.buttonStyle(VargaPrimaryButtonStyle())
                }
                .padding(.horizontal, 12).padding(.vertical, 6).varga3DBoard().padding(.horizontal, 6)

                if entry.id == "gyan_chauper" {
                    gyanChauperBoard
                } else {
                    cruciformRaceBoard
                }

                HStack(spacing: 10) {
                    Button("Reset") {
                        playerPos = 0; aiPos = 0; lastRoll = "-"
                        solved = false; isLost = false; hasRecorded = false
                        startDate = Date(); frozenSecs = nil
                        status = "Board reset. Throw cowries to begin."
                    }.buttonStyle(VargaSecondaryButtonStyle())
                }

                Text(status).font(.footnote).foregroundStyle(solved ? .green : .secondary).multilineTextAlignment(.center).padding(.horizontal)
            }
        }
    }

    private func gyanCenter(for square: Int, in size: CGSize) -> CGPoint {
        let clamped = max(1, min(100, square))
        let zeroIdx = clamped - 1
        let rowFromBottom = zeroIdx / 10
        let colInRow = zeroIdx % 10
        let col = rowFromBottom.isMultiple(of: 2) ? colInRow : (9 - colInRow)
        let row = 9 - rowFromBottom
        let cw = size.width / 10.0
        let ch = size.height / 10.0
        return CGPoint(x: (CGFloat(col) + 0.5) * cw, y: (CGFloat(row) + 0.5) * ch)
    }

    private var gyanChauperBoard: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                VStack(spacing: 0) {
                    ForEach(0..<10, id: \.self) { row in
                        let rowFromBottom = 9 - row
                        HStack(spacing: 0) {
                            ForEach(0..<10, id: \.self) { col in
                                let colInRow = rowFromBottom.isMultiple(of: 2) ? col : (9 - col)
                                let sq = rowFromBottom * 10 + colInRow + 1
                                let isLadderStart = spec.ladders[sq] != nil
                                let isSnakeStart = spec.snakes[sq] != nil
                                ZStack(alignment: .topLeading) {
                                    Rectangle()
                                        .fill(
                                            sq == 100
                                            ? VargaDesignTokens.accentGold.opacity(0.24)
                                            : (isLadderStart
                                               ? VargaDesignTokens.accentGold.opacity(0.11)
                                               : (isSnakeStart
                                                  ? Color.red.opacity(0.10)
                                                  : ((row + col).isMultiple(of: 2) ? Color.clear : VargaDesignTokens.accentBrandLight.opacity(0.06))))
                                        )
                                    Text("\(sq)")
                                        .font(.system(size: 8, weight: .semibold, design: .monospaced))
                                        .foregroundStyle(.secondary.opacity(0.75))
                                        .padding(2)
                                }
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                            }
                        }
                    }
                }

                Canvas { ctx, canvasSize in
                    let dash = StrokeStyle(lineWidth: 0.75, dash: [2.5, 2.5])
                    let gridColor = VargaDesignTokens.accentBrandLight.opacity(0.24)
                    for i in 1..<10 {
                        let x = canvasSize.width * CGFloat(i) / 10.0
                        let y = canvasSize.height * CGFloat(i) / 10.0
                        var vp = Path(); vp.move(to: CGPoint(x: x, y: 0)); vp.addLine(to: CGPoint(x: x, y: canvasSize.height))
                        ctx.stroke(vp, with: .color(gridColor), style: dash)
                        var hp = Path(); hp.move(to: CGPoint(x: 0, y: y)); hp.addLine(to: CGPoint(x: canvasSize.width, y: y))
                        ctx.stroke(hp, with: .color(gridColor), style: dash)
                    }
                    for (start, end) in spec.ladders {
                        let p1 = gyanCenter(for: start, in: canvasSize)
                        let p2 = gyanCenter(for: end, in: canvasSize)
                        var lp = Path(); lp.move(to: p1); lp.addLine(to: p2)
                        ctx.stroke(lp, with: .color(VargaDesignTokens.accentGold.opacity(0.68)), style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [4, 3]))
                    }
                    for (start, end) in spec.snakes {
                        let p1 = gyanCenter(for: start, in: canvasSize)
                        let p2 = gyanCenter(for: end, in: canvasSize)
                        var sp = Path(); sp.move(to: p1)
                        let mid = CGPoint(x: (p1.x + p2.x) * 0.5 + 14, y: (p1.y + p2.y) * 0.5)
                        sp.addQuadCurve(to: p2, control: mid)
                        ctx.stroke(sp, with: .color(Color.red.opacity(0.55)), style: StrokeStyle(lineWidth: 1.8, lineCap: .round, dash: [3, 3]))
                    }
                }
                .allowsHitTesting(false)

                if aiPos > 0 {
                    let pt = gyanCenter(for: aiPos, in: size)
                    Image("InGame_WarriorSapphire")
                        .resizable().scaledToFit().frame(width: 30, height: 30)
                        .vargaAssetTheme(isPlayer: false)
                        .shadow(color: .black.opacity(0.32), radius: 2, x: 0, y: 1.5)
                        .position(x: pt.x + 4, y: pt.y + 4)
                        .animation(.spring(response: 0.35, dampingFraction: 0.78), value: aiPos)
                }
                if playerPos > 0 {
                    let pt = gyanCenter(for: playerPos, in: size)
                    Image("InGame_WarriorGold")
                        .resizable().scaledToFit().frame(width: 34, height: 34)
                        .vargaAssetTheme(isPlayer: true)
                        .shadow(color: .black.opacity(0.35), radius: 2.5, x: 0, y: 1.5)
                        .position(x: pt.x - 3, y: pt.y - 3)
                        .animation(.spring(response: 0.35, dampingFraction: 0.78), value: playerPos)
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .padding(4).varga3DBoard().padding(.horizontal, 6)
    }

    private func crossTrackPoint(step: Int, in size: CGSize) -> CGPoint {
        let clamped = max(1, min(spec.trackLength, step))
        let frac = Double(clamped - 1) / Double(max(1, spec.trackLength - 1))
        let angle = frac * 2.0 * Double.pi - Double.pi / 2.0
        // Cruciform path radius modulation for 4-arm Charkoni silhouette
        let arm = 0.24 + 0.16 * pow(abs(cos(2.0 * angle)), 1.5)
        return CGPoint(
            x: size.width * (0.5 + arm * cos(angle)),
            y: size.height * (0.5 + arm * sin(angle))
        )
    }

    private var cruciformRaceBoard: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                Canvas { ctx, canvasSize in
                    let dash = StrokeStyle(lineWidth: 1.35, lineCap: .round, dash: [4, 4])
                    var track = Path()
                    for s in 1...spec.trackLength {
                        let pt = crossTrackPoint(step: s, in: canvasSize)
                        if s == 1 { track.move(to: pt) } else { track.addLine(to: pt) }
                    }
                    ctx.stroke(track, with: .color(VargaDesignTokens.accentBrandLight.opacity(0.40)), style: dash)

                    for s in 1...spec.trackLength {
                        let pt = crossTrackPoint(step: s, in: canvasSize)
                        let isSafe = spec.safeSquares.contains(s)
                        let r: CGFloat = isSafe ? 9 : 4.5
                        let rect = CGRect(x: pt.x - r, y: pt.y - r, width: r * 2, height: r * 2)
                        if isSafe {
                            ctx.fill(Path(ellipseIn: rect), with: .color(VargaDesignTokens.accentGold.opacity(0.28)))
                            ctx.stroke(Path(ellipseIn: rect), with: .color(VargaDesignTokens.accentGold.opacity(0.75)), style: StrokeStyle(lineWidth: 1.2, dash: [2, 2]))
                        } else {
                            ctx.fill(Path(ellipseIn: rect), with: .color(VargaDesignTokens.accentBrandLight.opacity(0.26)))
                        }
                    }
                    // Central Charkoni sanctuary
                    let cRect = CGRect(x: canvasSize.width * 0.5 - 28, y: canvasSize.height * 0.5 - 28, width: 56, height: 56)
                    ctx.stroke(Path(roundedRect: cRect, cornerRadius: 10), with: .color(VargaDesignTokens.accentGold.opacity(0.65)), style: StrokeStyle(lineWidth: 1.4, dash: [3, 3]))
                }
                Text("Charkoni")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(VargaDesignTokens.accentGold.opacity(0.85))

                if aiPos > 0 {
                    let pt = crossTrackPoint(step: aiPos, in: size)
                    Image("InGame_WarriorSapphire")
                        .resizable().scaledToFit().frame(width: 44, height: 44)
                        .vargaAssetTheme(isPlayer: false)
                        .shadow(color: .black.opacity(0.32), radius: 3, x: 0, y: 2)
                        .position(x: pt.x + 6, y: pt.y + 6)
                        .animation(.spring(response: 0.35, dampingFraction: 0.78), value: aiPos)
                }
                if playerPos > 0 {
                    let pt = crossTrackPoint(step: playerPos, in: size)
                    Image("InGame_WarriorGold")
                        .resizable().scaledToFit().frame(width: 48, height: 48)
                        .vargaAssetTheme(isPlayer: true)
                        .shadow(color: .black.opacity(0.35), radius: 3, x: 0, y: 2)
                        .position(x: pt.x - 4, y: pt.y - 4)
                        .animation(.spring(response: 0.35, dampingFraction: 0.78), value: playerPos)
                }
            }
        }
        .frame(height: 390)
        .padding(8).varga3DBoard().padding(.horizontal, 6)
    }

    private func rollTurn() {
        guard !solved && !isLost else { return }
        let label = spec.diceLabels.randomElement() ?? "1"
        lastRoll = label
        let step = Int(label.components(separatedBy: " ").first ?? "1") ?? 1
        if playerPos + step <= spec.trackLength { playerPos += step }
        if let up = spec.ladders[playerPos] { playerPos = up; status = "Virtue Ladder! Climbed to \(up)." }
        else if let dn = spec.snakes[playerPos] { playerPos = dn; status = "Karma Snake! Slid to \(dn)." }
        else { status = "Advanced \(step) to square \(playerPos)." }

        if playerPos == spec.trackLength {
            solved = true
            if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(true, s) }
            status = "Reached \(spec.trackLength)! Victory recorded."
            return
        }
        let aiStep = Int.random(in: 1...4)
        if aiPos + aiStep <= spec.trackLength { aiPos += aiStep }
        if let up = spec.ladders[aiPos] { aiPos = up }
        else if let dn = spec.snakes[aiPos] { aiPos = dn }
        if aiPos == spec.trackLength {
            isLost = true
            if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(false, s) }
            status = "AI finished first. Loss recorded."
        }
    }
}

// MARK: - 4. Pallanguzhi Mancala & Carrom Board
public struct MancalaCarromBoardView: View {
    public let entry: IndianGameEntry
    public let spec: MancalaCarromSpec
    public let onComplete: ((Bool, Int) -> Void)?

    @State private var pits: [Int]
    @State private var playerScore = 0
    @State private var aiScore = 0
    @State private var activePit: Int? = nil
    @State private var isSowing = false
    @State private var queenPotted = false
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecorded = false
    @State private var status = "Tap any Gold pit on your side to sow seeds counter-clockwise."
    @State private var startDate = Date()
    @State private var frozenSecs: Int? = nil

    public init(entry: IndianGameEntry, spec: MancalaCarromSpec, onComplete: ((Bool, Int) -> Void)? = nil) {
        self.entry = entry; self.spec = spec; self.onComplete = onComplete
        _pits = State(initialValue: spec.initialPits)
    }

    private func elapsedNow() -> Int { frozenSecs ?? max(0, Int(Date().timeIntervalSince(startDate))) }

    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                LiveSolveTimerCard(puzzleName: entry.name, startDate: startDate, isPaused: frozenSecs != nil, frozenSeconds: frozenSecs)
                    .padding(.horizontal)

                HStack {
                    Label("You: \(playerScore)", systemImage: "crown.fill")
                        .foregroundStyle(VargaDesignTokens.accentGold)
                    Spacer()
                    Label("AI: \(aiScore)", systemImage: "cpu")
                        .foregroundStyle(VargaDesignTokens.accentBrandLight)
                }.font(.subheadline.monospacedDigit().bold()).padding(.horizontal)

                if entry.id == "pallanguzhi" {
                    VStack(spacing: 16) {
                        Text("AI Pits (Sapphire)")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.secondary)
                        HStack(spacing: 6) {
                            ForEach((7..<14).reversed(), id: \.self) { idx in
                                pitView(idx: idx, isPlayer: false)
                            }
                        }
                        HStack(spacing: 8) {
                            Rectangle()
                                .stroke(VargaDesignTokens.accentGold.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                                .frame(height: 1)
                            Text("Pasu = 4")
                                .font(.caption2.monospacedDigit())
                                .foregroundStyle(.secondary)
                            Rectangle()
                                .stroke(VargaDesignTokens.accentGold.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                                .frame(height: 1)
                        }
                        HStack(spacing: 6) {
                            ForEach(0..<7, id: \.self) { idx in
                                pitView(idx: idx, isPlayer: true)
                            }
                        }
                        Text("Your Pits (Gold)")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(VargaDesignTokens.accentGold)
                    }.padding(10).varga3DBoard().padding(.horizontal, 6)
                } else {
                    ZStack {
                        Canvas { ctx, size in
                            let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
                            let r: CGFloat = 82
                            ctx.stroke(
                                Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)),
                                with: .color(VargaDesignTokens.accentGold.opacity(0.45)),
                                style: StrokeStyle(lineWidth: 1.4, dash: [5, 4])
                            )
                            let inset: CGFloat = 18
                            ctx.stroke(
                                Path(roundedRect: CGRect(x: inset, y: inset, width: size.width - inset * 2, height: size.height - inset * 2), cornerRadius: 12),
                                with: .color(VargaDesignTokens.accentBrandLight.opacity(0.32)),
                                style: StrokeStyle(lineWidth: 1.2, dash: [4, 4])
                            )
                        }
                        VStack(spacing: 14) {
                            Image("InGame_CarromStriker")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 144, height: 144)
                                .vargaAssetTheme(isPlayer: true)
                                .shadow(color: .black.opacity(0.34), radius: 5, x: 0, y: 3)
                            Text("Remaining Men: \(max(0, spec.carromDiscCount - playerScore)) • Queen: \(queenPotted ? "Potted" : "On Board")")
                                .font(.caption.bold())
                            HStack(spacing: 10) {
                                Button("Pocket White") { shootCarrom(potQueen: false) }.buttonStyle(VargaPrimaryButtonStyle())
                                if !queenPotted {
                                    Button("Pot Queen") { shootCarrom(potQueen: true) }.buttonStyle(VargaSecondaryButtonStyle(tint: .red))
                                }
                            }
                        }
                    }.frame(maxWidth: .infinity, minHeight: 330).padding(16).varga3DBoard().padding(.horizontal, 6)
                }

                HStack(spacing: 10) {
                    Button("Reset") {
                        pits = spec.initialPits; playerScore = 0; aiScore = 0
                        activePit = nil; isSowing = false; queenPotted = false
                        solved = false; isLost = false; hasRecorded = false
                        startDate = Date(); frozenSecs = nil
                        status = "Board reset."
                    }.buttonStyle(VargaSecondaryButtonStyle())
                }

                Text(status).font(.footnote).foregroundStyle(solved ? .green : .secondary).multilineTextAlignment(.center).padding(.horizontal)
            }
        }
    }

    private func pitView(idx: Int, isPlayer: Bool) -> some View {
        let count = pits[idx]
        let isActive = activePit == idx
        let visibleSeeds = min(count, 5)
        return Button {
            if isPlayer { startSowing(from: idx, isPlayerTurn: true) }
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    Circle()
                        .fill((isActive ? VargaDesignTokens.accentGold : (isPlayer ? VargaDesignTokens.accentGold : VargaDesignTokens.accentBrandLight)).opacity(isActive ? 0.24 : 0.08))
                        .overlay(
                            Circle()
                                .strokeBorder(
                                    (isActive ? VargaDesignTokens.accentGold : (isPlayer ? VargaDesignTokens.accentGold : VargaDesignTokens.accentBrandLight)).opacity(isActive ? 0.95 : 0.45),
                                    style: StrokeStyle(lineWidth: isActive ? 2.2 : 1.25, dash: [4, 3])
                                )
                        )
                    if visibleSeeds > 0 {
                        ZStack {
                            ForEach(0..<visibleSeeds, id: \.self) { sIdx in
                                let angle = Double(sIdx) * (2.0 * Double.pi / Double(max(1, visibleSeeds)))
                                let rad: CGFloat = visibleSeeds == 1 ? 0 : 8
                                Image("InGame_TamarindSeed")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 24, height: 24)
                                    .vargaAssetTheme(isPlayer: isPlayer)
                                    .shadow(color: .black.opacity(0.28), radius: 1.5, x: 0, y: 1)
                                    .offset(x: cos(angle) * rad, y: sin(angle) * rad)
                            }
                        }
                    }
                }
                .frame(width: 44, height: 44)
                Text("\(count)")
                    .font(.caption2.monospacedDigit().bold())
                    .foregroundStyle(count == 0 ? .secondary : .primary)
            }
            .frame(maxWidth: .infinity, minHeight: 64)
        }.buttonStyle(.plain).disabled(!isPlayer || count == 0 || isSowing || solved || isLost)
    }

    private func startSowing(from startPit: Int, isPlayerTurn: Bool) {
        guard !isSowing && !solved && !isLost else { return }
        isSowing = true
        Task { @MainActor in
            var cur = startPit
            var seeds = pits[cur]
            pits[cur] = 0
            activePit = cur
            status = isPlayerTurn ? "Sowing from your pit \(startPit + 1)..." : "AI sowing from pit \(startPit - 6)..."
            while seeds > 0 {
                try? await Task.sleep(nanoseconds: 120_000_000)
                cur = (cur + 1) % 14
                pits[cur] += 1
                seeds -= 1
                activePit = cur
                if pits[cur] == 4 {
                    if cur < 7 { playerScore += 4 } else { aiScore += 4 }
                    pits[cur] = 0
                    status = "Pasu! 4 seeds captured!"
                }
            }
            let next = (cur + 1) % 14
            if pits[next] == 0 {
                let cap = (next + 1) % 14
                if pits[cap] > 0 {
                    if isPlayerTurn { playerScore += pits[cap] } else { aiScore += pits[cap] }
                    status = "Captured \(pits[cap]) seeds from pit \(cap + 1)!"
                    pits[cap] = 0
                }
            }
            activePit = nil
            isSowing = false

            if pits.reduce(0, +) <= 4 {
                solved = playerScore >= aiScore; isLost = !solved
                if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(solved, s) }
                status = solved ? "Pallanguzhi won! \(playerScore)-\(aiScore)" : "AI won \(aiScore)-\(playerScore)."
                return
            }

            if isPlayerTurn {
                if let aiPit = (7..<14).first(where: { pits[$0] > 0 }) {
                    try? await Task.sleep(nanoseconds: 250_000_000)
                    startSowing(from: aiPit, isPlayerTurn: false)
                }
            } else {
                status = "Your turn — tap a Gold pit to sow."
            }
        }
    }

    private func shootCarrom(potQueen: Bool) {
        guard !solved && !isLost else { return }
        if potQueen {
            queenPotted = true; playerScore += 3
            status = "Queen potted! Cover with a White pocket."
        } else {
            playerScore += 1
            if playerScore >= spec.carromDiscCount {
                solved = true
                if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(true, s) }
                status = "Board cleared! Victory recorded."
            } else {
                status = "Pocketed White! \(spec.carromDiscCount - playerScore) left."
            }
        }
    }
}
