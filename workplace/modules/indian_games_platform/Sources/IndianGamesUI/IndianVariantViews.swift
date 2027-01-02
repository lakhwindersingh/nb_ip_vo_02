import SwiftUI
import IndianGamesKit

public struct PasaCowrieCharkoniBoard: View {
    public let positions: [[Int]]
    public let safeSquares: Set<Int>
    public let title: String
    public let expandsToSurface: Bool

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    @AppStorage("varga_board_theme") private var themeRaw: String = PasaCowrieBoardTheme.marble.rawValue

    public init(positions: [[Int]], safeSquares: Set<Int> = [], title: String, expandsToSurface: Bool = false) {
        self.positions = positions
        self.safeSquares = safeSquares
        self.title = title
        self.expandsToSurface = expandsToSurface
    }

    private var activeTheme: PasaCowrieBoardTheme {
        PasaCowrieBoardTheme(rawValue: themeRaw) ?? .marble
    }

    private var activePieceCount: Int {
        positions.flatMap { $0 }.filter { $0 > 0 && $0 < ChauparTeamState.trackLength }.count
    }

    private var accessibilityPositionSummary: String {
        positions.enumerated().map { seat, pieces in
            let descriptions = pieces.enumerated().map { piece, position in
                let location: String
                if position <= 0 {
                    location = "at home"
                } else if position >= ChauparTeamState.trackLength {
                    location = "finished"
                } else {
                    location = "on track square \(position)"
                }
                return "piece \(piece + 1) \(location)"
            }
            return "Seat \(seat + 1): \(descriptions.joined(separator: ", "))"
        }
        .joined(separator: ". ")
    }

    public var body: some View {
        GeometryReader { geometry in
            let side = min(geometry.size.width, geometry.size.height)
            let cellSide = side / CGFloat(CharkoniBoardGeometry.dimension)
            ZStack {
                Canvas { context, canvasSize in
                    let cell = canvasSize.width / CGFloat(CharkoniBoardGeometry.dimension)
                    let isDark = colorScheme == .dark
                    let highContrast = accessibilityContrast == .increased
                    let line = activeTheme.inlayLineColor(isDark: isDark, highContrast: highContrast)
                    let accent = activeTheme.inlayAccentColor(isDark: isDark, highContrast: highContrast)
                    for boardCell in CharkoniBoardGeometry.cells {
                        let rect = CGRect(
                            x: CGFloat(boardCell.column) * cell,
                            y: CGFloat(boardCell.row) * cell,
                            width: cell,
                            height: cell
                        ).insetBy(dx: 0.55, dy: 0.55)
                        let isCenter = (8..<11).contains(boardCell.row) && (8..<11).contains(boardCell.column)
                        let isAlternate = (boardCell.row + boardCell.column).isMultiple(of: 2)
                        context.fill(Path(rect), with: .color(cellFill(isCenter: isCenter, isAlternate: isAlternate, isDark: isDark)))
                        context.stroke(Path(rect), with: .color(line.opacity(highContrast ? 1 : 0.78)), lineWidth: highContrast ? 1.25 : 0.8)
                    }
                    let centerRect = CGRect(x: 8 * cell, y: 8 * cell, width: 3 * cell, height: 3 * cell).insetBy(dx: 0.6, dy: 0.6)
                    context.stroke(Path(roundedRect: centerRect, cornerRadius: cell * 0.18), with: .color(accent), lineWidth: highContrast ? 2.4 : 1.6)
                    let gharInset = centerRect.insetBy(dx: cell * 0.27, dy: cell * 0.27)
                    var gharDiamond = Path()
                    gharDiamond.move(to: CGPoint(x: gharInset.midX, y: gharInset.minY))
                    gharDiamond.addLine(to: CGPoint(x: gharInset.maxX, y: gharInset.midY))
                    gharDiamond.addLine(to: CGPoint(x: gharInset.midX, y: gharInset.maxY))
                    gharDiamond.addLine(to: CGPoint(x: gharInset.minX, y: gharInset.midY))
                    gharDiamond.closeSubpath()
                    context.stroke(gharDiamond, with: .color(accent.opacity(highContrast ? 0.72 : 0.48)), lineWidth: highContrast ? 1.5 : 1)
                    if !expandsToSurface {
                        let outerFrame = CGRect(origin: .zero, size: canvasSize).insetBy(dx: 2, dy: 2)
                        context.stroke(Path(roundedRect: outerFrame, cornerRadius: cell * 0.65), with: .color(line.opacity(highContrast ? 0.92 : 0.55)), lineWidth: highContrast ? 2 : 1.1)
                    }
                    for seat in 0..<4 {
                        for square in safeSquares {
                            guard let marker = CharkoniBoardGeometry.trackCell(position: square, seat: seat) else { continue }
                            let inset = cell * 0.16
                            let rect = CGRect(x: CGFloat(marker.column) * cell + inset, y: CGFloat(marker.row) * cell + inset, width: cell - inset * 2, height: cell - inset * 2)
                            context.stroke(Path(roundedRect: rect, cornerRadius: cell * 0.15), with: .color(accent), lineWidth: highContrast ? 2 : 1.2)
                            var cross = Path()
                            cross.move(to: CGPoint(x: rect.minX + inset, y: rect.minY + inset))
                            cross.addLine(to: CGPoint(x: rect.maxX - inset, y: rect.maxY - inset))
                            cross.move(to: CGPoint(x: rect.maxX - inset, y: rect.minY + inset))
                            cross.addLine(to: CGPoint(x: rect.minX + inset, y: rect.maxY - inset))
                            context.stroke(cross, with: .color(accent.opacity(0.7)), lineWidth: highContrast ? 1.5 : 0.8)
                        }
                    }
                }
                .allowsHitTesting(false)

                Text("GHAR\nCHARKONI")
                    .font(.system(size: max(5, cellSide * 0.30), weight: .heavy, design: .rounded))
                    .multilineTextAlignment(.center)
                    .lineSpacing(-1)
                    .foregroundStyle(activeTheme.inlayAccentColor(isDark: colorScheme == .dark, highContrast: accessibilityContrast == .increased))
                    .frame(width: cellSide * 2.8, height: cellSide * 2.8)
                    .allowsHitTesting(false)

                ForEach(positions.indices, id: \.self) { seat in
                    ForEach(positions[seat].indices, id: \.self) { pieceIndex in
                        let position = positions[seat][pieceIndex]
                        let point = pegPoint(position: position, seat: seat, pieceIndex: pieceIndex, count: positions[seat].count, size: side)
                        PasaCowrieTopDownPeg(
                            label: seatLabel(seat),
                            tint: seatColor(seat),
                            size: min(cellSide * 1.35, 29),
                            assetName: seatAssetName(seat)
                        )
                            .position(point)
                            .accessibilityHidden(true)
                    }
                }
            }
            .frame(width: side, height: side)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .vargaResponsiveBoard(
            maxWidth: expandsToSurface ? 804 : 620,
            minimumWidth: 280,
            availableWidthInset: expandsToSurface ? 36 : 0
        )
        .padding(8)
        .varga3DBoard()
        .padding(.horizontal, 10)
        .vargaBoardWidth(maxWidth: 840)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue("Four arms, each three columns wide and eight squares long, meet at the central Charkoni. The board contains \(activePieceCount) active pieces on the track. \(accessibilityPositionSummary)")
    }

    private func pegPoint(position: Int, seat: Int, pieceIndex: Int, count: Int, size: CGFloat) -> CGPoint {
        let side = size
        let cell = side / CGFloat(CharkoniBoardGeometry.dimension)
        let offset = CGFloat(pieceIndex - (count - 1) / 2) * cell * 0.18
        if position <= 0 || position >= ChauparTeamState.trackLength {
            let center = side * 0.5
            let seatOffset: CGFloat = seat.isMultiple(of: 2) ? -1 : 1
            return CGPoint(x: center + seatOffset * cell * 0.9 + offset, y: center + (seat < 2 ? -1 : 1) * cell * 0.95 + offset)
        }
        guard let boardCell = CharkoniBoardGeometry.trackCell(position: position, seat: seat) else { return CGPoint(x: side * 0.5, y: side * 0.5) }
        return CGPoint(x: (CGFloat(boardCell.column) + 0.5) * cell + offset, y: (CGFloat(boardCell.row) + 0.5) * cell + offset)
    }

    private func seatLabel(_ seat: Int) -> String {
        ["Y", "R", "B", "G"][seat % 4]
    }

    private func seatColor(_ seat: Int) -> Color {
        [PasaCowrieDesignTokens.accentGold, Color(red: 0.80, green: 0.20, blue: 0.24), PasaCowrieDesignTokens.accentBrandLight, Color(red: 0.10, green: 0.52, blue: 0.32)][seat % 4]
    }

    private func seatAssetName(_ seat: Int) -> String {
        "InGame_CharkoniPawn_" + ["Amber", "Ruby", "Sapphire", "Emerald"][seat % 4]
    }

    private func cellFill(isCenter: Bool, isAlternate: Bool, isDark: Bool) -> Color {
        let variation: Double = isAlternate ? 1 : 0.72
        switch activeTheme {
        case .sandalwood, .beechwood, .warmParchment, .espressoLinen:
            return (isCenter ? Color(red: 0.84, green: 0.48, blue: 0.13) : Color(red: 0.53, green: 0.30, blue: 0.13)).opacity((isDark ? (isCenter ? 0.25 : 0.16) : (isCenter ? 0.28 : 0.20)) * (isCenter ? 1 : variation))
        case .jade, .sageLibrary:
            return (isCenter ? Color(red: 0.89, green: 0.31, blue: 0.35) : Color(red: 0.16, green: 0.55, blue: 0.40)).opacity((isDark ? (isCenter ? 0.24 : 0.17) : (isCenter ? 0.23 : 0.15)) * (isCenter ? 1 : variation))
        case .cyberGrid, .frostedIce, .midnightInk, .midnightFelt, .obsidianSlate, .slateMarble, .marble, .editorialIvory:
            return (isCenter ? PasaCowrieDesignTokens.accentGold : Color.white).opacity((isDark ? (isCenter ? 0.17 : 0.10) : (isCenter ? 0.24 : 0.17)) * (isCenter ? 1 : variation))
        }
    }
}

public struct SiruKattamBoardView: View {
    public let entry: IndianGameEntry
    public let level: DifficultyLevel
    public let stage: Int
    public let onNewGame: (() -> Void)?
    public let onComplete: ((Bool, Int) -> Void)?

    @State private var game = SiruKattamState()
    @State private var selectedNode: Int?
    @State private var hintNode: Int?
    @State private var hintsUsed = 0
    @State private var status = "Place three pieces each, then slide along a line."
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecorded = false
    @State private var startDate = Date()
    @State private var frozenSeconds: Int?

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    @AppStorage("varga_board_theme") private var themeRaw: String = PasaCowrieBoardTheme.marble.rawValue
    private let maxHints = 5

    public init(entry: IndianGameEntry, level: DifficultyLevel = .beginner, stage: Int = 1, onNewGame: (() -> Void)? = nil, onComplete: ((Bool, Int) -> Void)? = nil) {
        self.entry = entry
        self.level = level
        self.stage = IndianGameStageProfile(stage: stage).stage
        self.onNewGame = onNewGame
        self.onComplete = onComplete
    }

    private var activeTheme: PasaCowrieBoardTheme { PasaCowrieBoardTheme(rawValue: themeRaw) ?? .marble }
    private var aiSkillTier: Int { IndianGameStageProfile(stage: stage).strategyTier(for: level) }

    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                PasaCowrieGameplayHeader(
                    startDate: startDate,
                    isPaused: frozenSeconds != nil,
                    frozenSeconds: frozenSeconds,
                    status: status,
                    statusKind: solved ? .victory : (isLost ? .defeat : .message)
                ) {
                    HStack {
                        Text("Your reserve: \(game.reserves[0])")
                        Spacer()
                        Text("Opponent reserve: \(game.reserves[1])")
                    }
                    .font(.caption.monospacedDigit().weight(.semibold))
                }
                board
                PasaCowrieGameplayActionRow {
                    Button("Reset", action: reset)
                        .buttonStyle(PasaCowrieSecondaryButtonStyle())
                    Button("Hint (\(maxHints - hintsUsed))", action: showHint)
                        .buttonStyle(PasaCowrieSecondaryButtonStyle())
                        .disabled(solved || isLost)
                    if let onNewGame {
                        Spacer(minLength: 0)
                        Button("New", action: onNewGame)
                            .buttonStyle(PasaCowrieSecondaryButtonStyle())
                    }
                }
            }
            .padding(.bottom, 96)
        }
    }

    private var board: some View {
        GeometryReader { geometry in
            let side = min(geometry.size.width, geometry.size.height)
            let pegSize = PasaCowriePieceSizing.nodeTokenDiameter(boardSide: side)
            let nodeHitSize = max(56, pegSize + 14)
            ZStack {
                Canvas { context, size in
                    let line = activeTheme.inlayLineColor(isDark: colorScheme == .dark, highContrast: accessibilityContrast == .increased)
                    for (from, to) in SiruKattamState.edges {
                        let a = nodePoint(from, in: size)
                        let b = nodePoint(to, in: size)
                        var path = Path()
                        path.move(to: a)
                        path.addLine(to: b)
                        context.stroke(path, with: .color(line), style: StrokeStyle(lineWidth: accessibilityContrast == .increased ? 3 : 2, lineCap: .round))
                    }
                }
                .allowsHitTesting(false)

                ForEach(0..<9, id: \.self) { node in
                    let owner = game.owners[node]
                    Button { tapNode(node) } label: {
                        ZStack {
                            Circle()
                                .fill(hintNode == node ? Color.green.opacity(0.28) : (owner == 0 ? activeTheme.inlayLineColor(isDark: colorScheme == .dark, highContrast: accessibilityContrast == .increased).opacity(0.18) : .clear))
                                .frame(width: nodeHitSize, height: nodeHitSize)
                            if owner > 0 {
                                PasaCowrieTopDownPeg(label: owner == 1 ? "Y" : "A", tint: owner == 1 ? PasaCowrieDesignTokens.accentGold : PasaCowrieDesignTokens.accentBrandLight, size: pegSize)
                            } else if selectedNode == node || hintNode == node {
                                Circle().strokeBorder(hintNode == node ? Color.green : activeTheme.inlayAccentColor(isDark: colorScheme == .dark, highContrast: accessibilityContrast == .increased), lineWidth: 2).frame(width: pegSize, height: pegSize)
                            }
                        }
                        .frame(width: nodeHitSize, height: nodeHitSize)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(solved || isLost || game.isTerminal)
                    .accessibilityLabel(owner == 0 ? "Empty intersection \(node + 1)" : "\(owner == 1 ? "Your" : "Opponent") piece at intersection \(node + 1)")
                    .accessibilityValue(hintNode == node ? "Suggested move" : (selectedNode == node ? "Selected" : ""))
                    .accessibilityHint(game.reserves[game.currentPlayer] > 0 ? "Tap to place a piece." : (owner == 1 ? "Select, then tap an adjacent empty intersection." : "Tap an empty intersection to move here."))
                    .frame(minWidth: nodeHitSize, minHeight: nodeHitSize)
                    .position(nodePoint(node, in: CGSize(width: side, height: side)))
                }
            }
            .frame(width: side, height: side)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .vargaResponsiveBoard(maxWidth: 580, minimumWidth: 280)
        .padding(8)
        .varga3DBoard()
        .padding(.horizontal, 10)
        .vargaBoardWidth(maxWidth: 840)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Siru Kattam 3 by 3 board")
        .accessibilityValue("Your pieces in reserve: \(game.reserves[0]); opponent pieces in reserve: \(game.reserves[1]).")
    }

    private func nodePoint(_ node: Int, in size: CGSize) -> CGPoint {
        let row = node / 3
        let column = node % 3
        return CGPoint(x: size.width * (0.18 + CGFloat(column) * 0.32), y: size.height * (0.18 + CGFloat(row) * 0.32))
    }

    private func tapNode(_ node: Int) {
        guard !solved && !isLost && !game.isTerminal else { return }
        hintNode = nil
        if game.reserves[game.currentPlayer] > 0 {
            guard game.play(from: nil, to: node) else { status = "Choose an empty intersection."; return }
            selectedNode = nil
            finishTurn()
            return
        }
        if selectedNode == nil {
            if game.owners[node] == game.currentPlayer + 1 {
                selectedNode = node
                status = "Selected intersection \(node + 1). Choose an adjacent empty point."
            } else {
                status = "Select one of your pieces first."
            }
            return
        }
        guard let from = selectedNode else { return }
        if from == node { selectedNode = nil; return }
        guard game.play(from: from, to: node) else { status = "Move only to an adjacent empty intersection."; return }
        selectedNode = nil
        finishTurn()
    }

    private func finishTurn() {
        if game.winner == 0 { complete(won: true, message: "Three in a row — you win.") ; return }
        if game.winner == 1 { complete(won: false, message: "The opponent aligned three pieces."); return }
        if game.isDraw { complete(won: false, message: "Repeated position or move limit — draw."); return }
        if game.reserves[game.currentPlayer] == 0 && game.legalMoves().isEmpty {
            game.winner = 1 - game.currentPlayer
            complete(won: game.winner == 0, message: game.winner == 0 ? "Opponent has no legal move — you win." : "You have no legal moves — the opponent wins.")
            return
        }
        guard game.currentPlayer == 1 else { return }
        guard let move = SiruKattamAI.chooseMove(for: game, skillTier: aiSkillTier) else {
            game.winner = 0
            complete(won: true, message: "Opponent has no legal move — you win.")
            return
        }
        _ = game.play(from: move.from, to: move.to)
        finishTurn()
    }

    private func showHint() {
        guard !game.isTerminal, !solved, !isLost else { return }
        if hintsUsed + 1 >= maxHints {
            hintsUsed = maxHints
            complete(won: false, message: "Game over — five hints used.")
            return
        }
        hintsUsed += 1
        guard let move = SiruKattamAI.chooseMove(for: game, skillTier: aiSkillTier) else { return }
        selectedNode = move.from
        hintNode = move.to
        status = "Hint: the suggested destination is intersection \(move.to + 1)."
    }

    private func complete(won: Bool, message: String) {
        status = message
        solved = won
        isLost = !won
        if !hasRecorded {
            hasRecorded = true
            let seconds = frozenSeconds ?? max(0, Int(Date().timeIntervalSince(startDate)))
            frozenSeconds = seconds
            onComplete?(won, seconds)
        }
    }

    private func reset() {
        game = SiruKattamState()
        selectedNode = nil
        hintNode = nil
        hintsUsed = 0
        solved = false
        isLost = false
        hasRecorded = false
        startDate = Date()
        frozenSeconds = nil
        status = "Place three pieces each, then slide along a line."
    }
}

public struct PanchKoneSolitaireBoardView: View {
    public let entry: IndianGameEntry
    public let onNewGame: (() -> Void)?
    public let onComplete: ((Bool, Int) -> Void)?

    @State private var mask = PanchKoneSolitaireEngine.initialMask()
    @State private var selectedNode: Int?
    @State private var hintMove: PanchKoneMove?
    @State private var hintsUsed = 0
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecorded = false
    @State private var status = "Jump over a neighboring peg into an empty point."
    @State private var startDate = Date()
    @State private var frozenSeconds: Int?

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    @AppStorage("varga_board_theme") private var themeRaw: String = PasaCowrieBoardTheme.marble.rawValue
    private let maxHints = 5

    public init(entry: IndianGameEntry, onNewGame: (() -> Void)? = nil, onComplete: ((Bool, Int) -> Void)? = nil) {
        self.entry = entry
        self.onNewGame = onNewGame
        self.onComplete = onComplete
    }

    private var activeTheme: PasaCowrieBoardTheme { PasaCowrieBoardTheme(rawValue: themeRaw) ?? .marble }
    private var pegCount: Int { mask.nonzeroBitCount }

    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                PasaCowrieGameplayHeader(
                    startDate: startDate,
                    isPaused: frozenSeconds != nil,
                    frozenSeconds: frozenSeconds,
                    status: status,
                    statusKind: solved ? .victory : (isLost ? .defeat : .message)
                ) {
                    Text("Pegs remaining: \(pegCount)")
                        .font(.caption.weight(.semibold).monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                board
                PasaCowrieGameplayActionRow {
                    Button("Reset", action: reset)
                        .buttonStyle(PasaCowrieSecondaryButtonStyle())
                    Button("Hint (\(maxHints - hintsUsed))", action: showHint)
                        .buttonStyle(PasaCowrieSecondaryButtonStyle())
                        .disabled(solved || isLost)
                    if let onNewGame {
                        Spacer(minLength: 0)
                        Button("New", action: onNewGame)
                            .buttonStyle(PasaCowrieSecondaryButtonStyle())
                    }
                }
            }
            .padding(.bottom, 96)
        }
    }

    private var board: some View {
        GeometryReader { geometry in
            let side = min(geometry.size.width, geometry.size.height)
            let pegSize = PasaCowriePieceSizing.nodeTokenDiameter(boardSide: side)
            let nodeHitSize = max(56, pegSize + 14)
            ZStack {
                Canvas { context, size in
                    let line = activeTheme.inlayLineColor(isDark: colorScheme == .dark, highContrast: accessibilityContrast == .increased)
                    for (from, to) in PanchKoneSolitaireEngine.edges {
                        var path = Path()
                        path.move(to: nodePoint(from, in: size))
                        path.addLine(to: nodePoint(to, in: size))
                        context.stroke(path, with: .color(line), style: StrokeStyle(lineWidth: accessibilityContrast == .increased ? 3 : 2, lineCap: .round))
                    }
                }
                .allowsHitTesting(false)

                ForEach(0..<10, id: \.self) { node in
                    let occupied = mask & (1 << node) != 0
                    Button { tapNode(node) } label: {
                        ZStack {
                            Circle()
                                .fill(hintMove?.to == node ? Color.green.opacity(0.3) : (occupied ? .clear : activeTheme.inlayLineColor(isDark: colorScheme == .dark, highContrast: accessibilityContrast == .increased).opacity(0.18)))
                                .frame(width: nodeHitSize, height: nodeHitSize)
                            if occupied {
                                PasaCowrieTopDownPeg(label: "P", tint: PasaCowrieDesignTokens.accentGold, size: pegSize)
                            } else if hintMove?.to == node {
                                Circle().strokeBorder(Color.green, lineWidth: 2.5).frame(width: pegSize, height: pegSize)
                            }
                        }
                        .frame(width: nodeHitSize, height: nodeHitSize)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(solved || isLost)
                    .accessibilityLabel(occupied ? "Peg at star point \(node + 1)" : "Empty star point \(node + 1)")
                    .accessibilityValue(hintMove?.to == node ? "Suggested destination" : (selectedNode == node ? "Selected" : ""))
                    .accessibilityHint(occupied ? "Select this peg, then tap a legal jump destination." : "Tap here after selecting a peg that can jump to this point.")
                    .frame(minWidth: nodeHitSize, minHeight: nodeHitSize)
                    .position(nodePoint(node, in: CGSize(width: side, height: side)))
                }
            }
            .frame(width: side, height: side)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .vargaResponsiveBoard(maxWidth: 580, minimumWidth: 280)
        .padding(8)
        .varga3DBoard()
        .padding(.horizontal, 10)
        .vargaBoardWidth(maxWidth: 840)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Panch Kone five-point star solitaire board")
    }

    private func nodePoint(_ node: Int, in size: CGSize) -> CGPoint {
        let point = PanchKoneSolitaireEngine.nodeCoordinates[node]
        return CGPoint(x: point.0 * size.width, y: point.1 * size.height)
    }

    private func tapNode(_ node: Int) {
        guard !solved && !isLost else { return }
        if let source = selectedNode {
            if source == node { selectedNode = nil; return }
            guard let move = PanchKoneSolitaireEngine.legalMoves(mask: mask).first(where: { $0.from == source && $0.to == node }),
                  let next = PanchKoneSolitaireEngine.applying(move, to: mask) else {
                status = "That is not a legal two-link jump."
                return
            }
            mask = next
            selectedNode = nil
            hintMove = nil
            if pegCount == 1 {
                complete(won: true, message: "One peg remains — puzzle solved.")
            } else if PanchKoneSolitaireEngine.legalMoves(mask: mask).isEmpty {
                complete(won: false, message: "No legal jumps remain with \(pegCount) pegs.")
            } else {
                status = "Jump complete. \(pegCount) pegs remain."
            }
        } else if mask & (1 << node) != 0 {
            selectedNode = node
            status = "Selected peg at star point \(node + 1)."
        } else {
            status = "Select a peg before choosing a destination."
        }
    }

    private func showHint() {
        guard !solved && !isLost else { return }
        if hintsUsed + 1 >= maxHints {
            hintsUsed = maxHints
            complete(won: false, message: "Game over — five hints used.")
            return
        }
        hintsUsed += 1
        guard let move = PanchKoneSolitaireEngine.legalMoves(mask: mask).first else { return }
        hintMove = move
        selectedNode = move.from
        status = "Hint: jump from point \(move.from + 1) over \(move.over + 1) to \(move.to + 1)."
    }

    private func complete(won: Bool, message: String) {
        status = message
        solved = won
        isLost = !won
        if !hasRecorded {
            hasRecorded = true
            let seconds = frozenSeconds ?? max(0, Int(Date().timeIntervalSince(startDate)))
            frozenSeconds = seconds
            onComplete?(won, seconds)
        }
    }

    private func reset() {
        mask = PanchKoneSolitaireEngine.initialMask()
        selectedNode = nil
        hintMove = nil
        hintsUsed = 0
        solved = false
        isLost = false
        hasRecorded = false
        status = "Jump over a neighboring peg into an empty point."
        startDate = Date()
        frozenSeconds = nil
    }
}

public struct ChauparTeamBoardView: View {
    public let entry: IndianGameEntry
    public let level: DifficultyLevel
    public let stage: Int
    public let onNewGame: (() -> Void)?
    public let onComplete: ((Bool, Int) -> Void)?

    @State private var game = ChauparTeamState()
    @State private var selectedPiece = 0
    @State private var hintsUsed = 0
    @State private var status = "Roll three long dice, then use or split their values across your pawns."
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecorded = false
    @State private var startDate = Date()
    @State private var frozenSeconds: Int?

    private let maxHints = 5

    public init(entry: IndianGameEntry, level: DifficultyLevel = .beginner, stage: Int = 1, onNewGame: (() -> Void)? = nil, onComplete: ((Bool, Int) -> Void)? = nil) {
        self.entry = entry
        self.level = level
        self.stage = IndianGameStageProfile(stage: stage).stage
        self.onNewGame = onNewGame
        self.onComplete = onComplete
    }

    private var aiSkillTier: Int { IndianGameStageProfile(stage: stage).strategyTier(for: level) }

    public var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                PasaCowrieGameplayHeader(
                    startDate: startDate,
                    isPaused: frozenSeconds != nil,
                    frozenSeconds: frozenSeconds,
                    status: status,
                    statusKind: solved ? .victory : (isLost ? .defeat : .message)
                ) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Your team: Yellow + Blue")
                            Spacer()
                            Text("Opponent: Red + Green")
                        }
                        .font(.caption.weight(.semibold))
                        Text("Turn: \(seatName(game.currentSeat)) · \(game.hasRolled ? "Dice left: \(game.remainingDice.map(String.init).joined(separator: ", "))" : "Roll to begin")")
                            .font(.caption.monospacedDigit())
                        if game.currentSeat == 0 {
                            Menu("Pawn \(selectedPiece + 1) · \(game.positions[0][selectedPiece])") {
                                ForEach(game.positions[0].indices, id: \.self) { index in
                                    Button("Pawn \(index + 1) · square \(game.positions[0][index])") { selectedPiece = index }
                                }
                            }
                            .frame(minHeight: PasaCowrieDesignTokens.minTapTarget)
                            .accessibilityLabel("Select one of your Chaupar pawns")
                        }
                    }
                }
                PasaCowrieCharkoniBoard(positions: game.positions, title: "Chaupar Team board")
                if game.hasRolled, game.currentSeat == 0 {
                    HStack(spacing: 8) {
                        ForEach(game.legalSteps(for: selectedPiece), id: \.self) { steps in
                            Button("Move \(steps)") { moveHumanPawn(steps: steps) }
                                .buttonStyle(PasaCowriePrimaryButtonStyle())
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel("Available split-dice moves for selected pawn")
                }
                PasaCowrieGameplayActionRow {
                    Button("Reset", action: reset)
                        .buttonStyle(PasaCowrieSecondaryButtonStyle())
                    Button("Roll") { rollHumanTurn() }
                        .buttonStyle(PasaCowriePrimaryButtonStyle())
                        .disabled(solved || isLost || game.currentSeat != 0 || game.hasRolled)
                    Button("Hint (\(maxHints - hintsUsed))", action: showHint)
                        .buttonStyle(PasaCowrieSecondaryButtonStyle())
                        .disabled(solved || isLost || game.currentSeat != 0)
                    if let onNewGame {
                        Spacer(minLength: 0)
                        Button("New", action: onNewGame)
                            .buttonStyle(PasaCowrieSecondaryButtonStyle())
                    }
                }
            }
            .padding(.bottom, 96)
        }
    }

    private func seatName(_ seat: Int) -> String {
        ["Yellow (you)", "Red (AI)", "Blue (AI teammate)", "Green (AI)"][seat % 4]
    }

    private func rollHumanTurn() {
        guard game.currentSeat == 0, !game.hasRolled, !game.isTerminal else { return }
        let dice = (0..<3).compactMap { _ in ChauparTeamState.dieFaces.randomElement() }
        guard game.roll(dice) else { return }
        status = "Long dice: \(dice.map(String.init).joined(separator: " · ")). Use a die or combine values."
        if !game.hasLegalMove() {
            advanceTurn()
        } else if let playable = game.positions[0].indices.first(where: { !game.legalSteps(for: $0).isEmpty }) {
            selectedPiece = playable
        }
    }

    private func moveHumanPawn(steps: Int) {
        guard game.currentSeat == 0, game.move(pieceIndex: selectedPiece, using: steps) else {
            status = "That pawn cannot use this dice combination."
            return
        }
        if checkOutcome() { return }
        if game.remainingDice.isEmpty || !game.hasLegalMove() { advanceTurn() } else {
            if game.legalSteps(for: selectedPiece).isEmpty,
               let playable = game.positions[0].indices.first(where: { !game.legalSteps(for: $0).isEmpty }) {
                selectedPiece = playable
            }
            status = "Move made. Use another remaining die or combination."
        }
    }

    private func advanceTurn() {
        game.endTurn()
        while game.currentSeat != 0 && !game.isTerminal {
            let dice = (0..<3).compactMap { _ in ChauparTeamState.dieFaces.randomElement() }
            _ = game.roll(dice)
            var safetyCount = 0
            while game.hasLegalMove() && !game.isTerminal && safetyCount < 8 {
                safetyCount += 1
                guard let move = ChauparTeamAI.chooseMove(for: game, skillTier: aiSkillTier) else { break }
                _ = game.move(pieceIndex: move.pieceIndex, using: move.steps)
                if checkOutcome() { return }
            }
            game.endTurn()
        }
        if !game.isTerminal { status = "Your turn. Roll three long dice." }
    }

    private func checkOutcome() -> Bool {
        guard let team = game.winnerTeam else { return false }
        let won = team == 0
        complete(won: won, message: won ? "Your team returned all eight pieces to Charkoni." : "The opposing team finished first.")
        return true
    }

    private func showHint() {
        guard game.currentSeat == 0, !solved && !isLost else { return }
        if hintsUsed + 1 >= maxHints {
            hintsUsed = maxHints
            game.winnerTeam = 1
            complete(won: false, message: "Game over — five hints used.")
            return
        }
        if !game.hasRolled {
            status = "Roll first; the available legal splits depend on the dice."
            return
        }
        hintsUsed += 1
        if let move = ChauparTeamAI.chooseMove(for: game, skillTier: aiSkillTier) {
            selectedPiece = move.pieceIndex
            status = "Hint: pawn \(move.pieceIndex + 1) can move \(move.steps) squares."
        }
    }

    private func complete(won: Bool, message: String) {
        status = message
        solved = won
        isLost = !won
        if !hasRecorded {
            hasRecorded = true
            let seconds = frozenSeconds ?? max(0, Int(Date().timeIntervalSince(startDate)))
            frozenSeconds = seconds
            onComplete?(won, seconds)
        }
    }

    private func reset() {
        game = ChauparTeamState()
        selectedPiece = 0
        hintsUsed = 0
        status = "Roll three long dice, then use or split their values across your pawns."
        solved = false
        isLost = false
        hasRecorded = false
        startDate = Date()
        frozenSeconds = nil
    }
}
