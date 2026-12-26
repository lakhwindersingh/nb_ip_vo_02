import SwiftUI
import IndianCardKit

public struct ChakraGameHostView: View {
    public let entry: IndianCardGameEntry
    @State private var level: DifficultyLevel
    @State private var puzzleSeed: UInt64 = UInt64.random(in: 2...UInt64.max)
    public let onMatchComplete: ((DifficultyLevel, Bool, Int) -> Void)?

    public init(entry: IndianCardGameEntry, level: DifficultyLevel = .beginner, onMatchComplete: ((DifficultyLevel, Bool, Int) -> Void)? = nil) {
        self.entry = entry
        _level = State(initialValue: level)
        self.onMatchComplete = onMatchComplete
    }

    public var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                ChakraThemePicker()
                Button("New") {
                    puzzleSeed = UInt64.random(in: 2...UInt64.max)
                }
                .buttonStyle(ChakraSecondaryButtonStyle())
            }
            .padding(.horizontal, 10)

            ChakraTableView(entry: entry, spec: ChakraLibrary.matchSpec(for: entry, level: level, seed: puzzleSeed)) { won, secs in
                onMatchComplete?(level, won, secs)
            }
            .id("\(entry.id)-\(level.rawValue)-\(puzzleSeed)")

            Spacer(minLength: 0)
        }
        .navigationTitle(entry.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}

public struct ChakraTableView: View {
    public let entry: IndianCardGameEntry
    public let spec: ChakraMatchSpec
    public let onComplete: ((Bool, Int) -> Void)?

    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("chakra_board_theme") private var themeRaw: String = ChakraBoardTheme.marble.rawValue
    private var activeTheme: ChakraBoardTheme { ChakraBoardTheme(rawValue: themeRaw) ?? .marble }

    @State private var hands: [[GanjifaCard]]
    @State private var trickWins: [Int]
    @State private var currentTrick: [(seat: Int, card: GanjifaCard)] = []
    @State private var playedIDs: Set<String> = []
    @State private var currentTurnSeat: Int = 0
    @State private var mistakes = 0
    @State private var hintsUsed = 0
    @State private var hintedCardID: String? = nil
    @State private var isAITurn = false
    @State private var turnTask: Task<Void, Never>? = nil
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecorded = false
    @State private var status: String
    @State private var startDate = Date()
    @State private var frozenSecs: Int? = nil

    private let maxHints = 10
    private let maxMistakes = 5

    public init(entry: IndianCardGameEntry, spec: ChakraMatchSpec, onComplete: ((Bool, Int) -> Void)? = nil) {
        self.entry = entry
        self.spec = spec
        self.onComplete = onComplete
        _hands = State(initialValue: spec.hands)
        _trickWins = State(initialValue: Array(repeating: 0, count: spec.seatCount))
        _status = State(initialValue: "\(spec.openingLeadNote) Tap a circular card to lead.")
    }

    private func elapsedNow() -> Int { frozenSecs ?? max(0, Int(Date().timeIntervalSince(startDate))) }
    private var ledSuit: GanjifaSuit? { currentTrick.first?.card.suit }

    private func suitColor(_ s: GanjifaSuit) -> Color {
        let palette: [Color] = [
            ChakraDesignTokens.accentGold,
            ChakraDesignTokens.accentBrandDark,
            Color(red: 0.78, green: 0.22, blue: 0.28),
            Color(red: 0.16, green: 0.68, blue: 0.46),
            Color(red: 0.62, green: 0.36, blue: 0.82),
        ]
        return palette[s.accentIndex % palette.count]
    }

    private var canHukmSweep: Bool {
        guard currentTurnSeat == 0 && currentTrick.isEmpty && !hands[0].isEmpty && !solved && !isLost else { return false }
        return hands[0].allSatisfy { HukmCommandEngine.isHukm($0, playedIDs: playedIDs, allCards: spec.allCards) }
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                LiveSolveTimerCard(puzzleName: entry.name, startDate: startDate, isPaused: frozenSecs != nil, frozenSeconds: frozenSecs)
                    .padding(.horizontal, 10)
                MistakeCounterPill(mistakes: mistakes, maxMistakes: maxMistakes)

                // AI Opponent Seats Strip
                HStack(spacing: 8) {
                    ForEach(1..<spec.seatCount, id: \.self) { seat in
                        VStack(spacing: 2) {
                            Text(spec.isPartnership && seat == 2 ? "Partner (S3)" : "Seat \(seat + 1)")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .foregroundStyle(currentTurnSeat == seat ? ChakraDesignTokens.accentGold : .secondary)
                            Text("\(trickWins[seat])T • \(hands[seat].count)C")
                                .font(.system(size: 10, design: .monospaced))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 5)
                        .background(currentTurnSeat == seat ? ChakraDesignTokens.accentGold.opacity(0.16) : Color.gray.opacity(0.10))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
                .padding(.horizontal, 8)

                // Circular Felt/Stone Trick Table
                ZStack {
                    Canvas { ctx, size in
                        let isDark = colorScheme == .dark
                        let lineColor = activeTheme.inlayLineColor(isDark: isDark)
                        let r = min(size.width, size.height) * 0.42
                        let rect = CGRect(x: size.width * 0.5 - r, y: size.height * 0.5 - r, width: r * 2, height: r * 2)
                        ctx.stroke(Path(ellipseIn: rect), with: .color(lineColor), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                        let innerR = r * 0.58
                        let innerRect = CGRect(x: size.width * 0.5 - innerR, y: size.height * 0.5 - innerR, width: innerR * 2, height: innerR * 2)
                        ctx.stroke(Path(ellipseIn: innerRect), with: .color(ChakraDesignTokens.accentGold.opacity(0.45)), style: StrokeStyle(lineWidth: 1.2, dash: [3, 3]))
                    }
                    .drawingGroup(opaque: false)
                    .allowsHitTesting(false)

                    VStack(spacing: 8) {
                        if let led = ledSuit {
                            Text("Led: \(led.name) (\(led.polarity.label))")
                                .font(.caption2.bold())
                                .padding(.horizontal, 10).padding(.vertical, 3)
                                .background(suitColor(led).opacity(0.22))
                                .clipShape(Capsule())
                        } else {
                            Text("Your Tricks: \(trickWins[0])\(spec.isPartnership ? " (+P3: \(trickWins[2]))" : "")")
                                .font(.caption2.bold())
                                .foregroundStyle(.secondary)
                        }

                        if currentTrick.isEmpty {
                            Text(currentTurnSeat == 0 ? "Your Lead" : "Waiting for Seat \(currentTurnSeat + 1)...")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                        } else {
                            HStack(spacing: 10) {
                                ForEach(currentTrick, id: \.card.id) { play in
                                    VStack(spacing: 3) {
                                        circularCardView(card: play.card, size: 58, isDimmed: false, isHinted: false)
                                        Text(play.seat == 0 ? "You" : "S\(play.seat + 1)")
                                            .font(.system(size: 9, weight: .bold))
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }
                .frame(height: 190)
                .padding(8)
                .chakra3DBoard()
                .padding(.horizontal, 6)

                // Player Circular Hand
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Your Hand (\(hands[0].count) Cards)")
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                        Spacer()
                        if canHukmSweep {
                            Button("Hukm Sweep!") {
                                claimHukmSweep()
                            }
                            .buttonStyle(ChakraPrimaryButtonStyle(tint: ChakraDesignTokens.accentGold))
                        }
                    }
                    .padding(.horizontal, 10)

                    let legalIDs = Set(HukmCommandEngine.legalCards(in: hands[0], ledSuit: ledSuit).map(\.id))
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 62), spacing: 8)], spacing: 8) {
                        ForEach(hands[0]) { card in
                            let isLegal = legalIDs.contains(card.id)
                            let isHinted = hintedCardID == card.id
                            Button {
                                playPlayerCard(card)
                            } label: {
                                circularCardView(card: card, size: 62, isDimmed: !isLegal, isHinted: isHinted)
                            }
                            .buttonStyle(.plain)
                            .disabled(isAITurn || currentTurnSeat != 0 || solved || isLost)
                        }
                    }
                    .padding(.horizontal, 10)
                }

                HStack(spacing: 8) {
                    Button("Reset") {
                        turnTask?.cancel(); turnTask = nil
                        hands = spec.hands
                        trickWins = Array(repeating: 0, count: spec.seatCount)
                        currentTrick = []; playedIDs = []; currentTurnSeat = 0
                        mistakes = 0; hintsUsed = 0; hintedCardID = nil; isAITurn = false
                        solved = false; isLost = false; hasRecorded = false
                        startDate = Date(); frozenSecs = nil
                        status = "\(spec.openingLeadNote) Tap a circular card to lead."
                    }.buttonStyle(ChakraSecondaryButtonStyle())

                    Button("Hint (\(maxHints - hintsUsed))") {
                        applyHint()
                    }
                    .disabled(hintsUsed >= maxHints || isAITurn || currentTurnSeat != 0 || solved || isLost)
                    .buttonStyle(ChakraSecondaryButtonStyle())
                }

                Text(status)
                    .font(.footnote)
                    .foregroundStyle(solved ? .green : (isLost ? .red : .secondary))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
        }
        .onDisappear { turnTask?.cancel(); turnTask = nil }
    }

    private func circularCardView(card: GanjifaCard, size: CGFloat, isDimmed: Bool, isHinted: Bool) -> some View {
        let color = suitColor(card.suit)
        let isHukm = HukmCommandEngine.isHukm(card, playedIDs: playedIDs, allCards: spec.allCards)
        return ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [ChakraDesignTokens.surfacePrimaryDark.opacity(0.92), color.opacity(0.55)],
                        center: .center,
                        startRadius: 4,
                        endRadius: size * 0.55
                    )
                )
            Image(card.suit.emblemAsset)
                .resizable()
                .scaledToFit()
                .frame(width: size * 0.52, height: size * 0.52)
                .opacity(0.90)
                .offset(y: -2)
            VStack {
                HStack {
                    Text(card.suit.polarity.rawValue)
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(.white.opacity(0.75))
                    Spacer()
                    if isHukm {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 8))
                            .foregroundStyle(ChakraDesignTokens.accentGoldBright)
                    }
                }
                .padding(.horizontal, 8).padding(.top, 5)
                Spacer()
                Text(card.rank.shortLabel)
                    .font(.system(size: size * 0.24, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: .black, radius: 1.5)
                    .padding(.bottom, 4)
            }
            Circle()
                .strokeBorder(isHinted ? ChakraDesignTokens.accentGoldBright : color.opacity(0.90), lineWidth: isHinted ? 2.8 : 1.6)
        }
        .frame(width: size, height: size)
        .opacity(isDimmed ? 0.42 : 1.0)
        .shadow(color: isHinted ? ChakraDesignTokens.accentGold.opacity(0.55) : .black.opacity(0.28), radius: isHinted ? 5 : 2.5, x: 0, y: 1.5)
    }

    private func playPlayerCard(_ card: GanjifaCard) {
        guard currentTurnSeat == 0 && !isAITurn && !solved && !isLost else { return }
        let legal = HukmCommandEngine.legalCards(in: hands[0], ledSuit: ledSuit)
        guard legal.contains(where: { $0.id == card.id }) else {
            mistakes += 1
            if mistakes >= maxMistakes {
                isLost = true
                if !hasRecorded { hasRecorded = true; let s = elapsedNow(); frozenSecs = s; onComplete?(false, s) }
                status = "Game Over — 5/5 revoke mistakes reached."
            } else {
                status = "Must follow led suit \(ledSuit?.name ?? "")! (Mistake \(mistakes)/\(maxMistakes))"
            }
            return
        }
        hintedCardID = nil
        hands[0].removeAll { $0.id == card.id }
        playedIDs.insert(card.id)
        currentTrick.append((seat: 0, card: card))
        advanceAfterPlay()
    }

    private func advanceAfterPlay() {
        if currentTrick.count == spec.seatCount {
            resolveTrick()
            return
        }
        let nextSeat = (currentTurnSeat + 1) % spec.seatCount
        currentTurnSeat = nextSeat
        if nextSeat == 0 {
            isAITurn = false
            status = "Your turn to follow \(ledSuit?.name ?? "")."
        } else {
            runAITurns(startingAt: nextSeat)
        }
    }

    private func runAITurns(startingAt seat: Int) {
        isAITurn = true
        turnTask?.cancel()
        turnTask = Task { @MainActor in
            var s = seat
            while s != 0 && currentTrick.count < spec.seatCount && !solved && !isLost {
                try? await Task.sleep(nanoseconds: 260_000_000)
                if Task.isCancelled { return }
                let led = currentTrick.first?.card.suit
                let winPow = currentTrick.filter { $0.card.suit.id == led?.id }.map(\.card.power).max()
                if let pick = HukmCommandEngine.bestPlay(hand: hands[s], ledSuit: led, currentWinningPower: winPow, playedIDs: playedIDs, allCards: spec.allCards) {
                    hands[s].removeAll { $0.id == pick.id }
                    playedIDs.insert(pick.id)
                    currentTrick.append((seat: s, card: pick))
                    status = "Seat \(s + 1) played \(pick.suit.name) \(pick.rank.shortLabel)."
                }
                if currentTrick.count == spec.seatCount {
                    resolveTrick()
                    return
                }
                s = (s + 1) % spec.seatCount
                currentTurnSeat = s
            }
            isAITurn = false
            if !solved && !isLost && currentTurnSeat == 0 {
                status = currentTrick.isEmpty ? "Your lead! Choose any circular card." : "Follow \(ledSuit?.name ?? "") (\(ledSuit?.polarity.label ?? ""))."
            }
        }
    }

    private func resolveTrick() {
        guard let led = ledSuit else { return }
        let winnerPlay = currentTrick.filter { $0.card.suit.id == led.id }.max(by: { $0.card.power < $1.card.power }) ?? currentTrick[0]
        let winSeat = winnerPlay.seat
        trickWins[winSeat] += 1
        currentTrick = []
        currentTurnSeat = winSeat
        isAITurn = false

        if hands.allSatisfy(\.isEmpty) {
            finishRound()
            return
        }
        status = "\(winSeat == 0 ? "You" : "Seat \(winSeat + 1)") won the trick with \(winnerPlay.card.suit.name) \(winnerPlay.card.rank.shortLabel)!"
        if winSeat != 0 {
            runAITurns(startingAt: winSeat)
        }
    }

    private func claimHukmSweep() {
        guard canHukmSweep else { return }
        trickWins[0] += hands[0].count
        hands = Array(repeating: [], count: spec.seatCount)
        finishRound()
    }

    private func finishRound() {
        let playerTotal = spec.isPartnership ? (trickWins[0] + trickWins[2]) : trickWins[0]
        let bestOpponent: Int
        if spec.isPartnership {
            bestOpponent = trickWins[1] + (spec.seatCount > 3 ? trickWins[3] : 0)
        } else {
            bestOpponent = (1..<spec.seatCount).map { trickWins[$0] }.max() ?? 0
        }
        let won = playerTotal >= bestOpponent
        if won { solved = true } else { isLost = true }
        if !hasRecorded {
            hasRecorded = true
            let s = elapsedNow()
            frozenSecs = s
            onComplete?(won, s)
        }
        status = won ? "Round won (\(playerTotal) vs \(bestOpponent) tricks)! Victory recorded." : "Round lost (\(playerTotal) vs \(bestOpponent) tricks)."
    }

    private func applyHint() {
        guard hintsUsed < maxHints && currentTurnSeat == 0 && !isAITurn && !solved && !isLost else { return }
        let winPow = currentTrick.filter { $0.card.suit.id == ledSuit?.id }.map(\.card.power).max()
        if let rec = HukmCommandEngine.bestPlay(hand: hands[0], ledSuit: ledSuit, currentWinningPower: winPow, playedIDs: playedIDs, allCards: spec.allCards) {
            hintsUsed += 1
            hintedCardID = rec.id
            status = "Coach Hint: Play \(rec.suit.name) \(rec.rank.shortLabel) (\(rec.suit.polarity.label)). (\(maxHints - hintsUsed) left)"
        }
    }
}
