import SwiftUI
import IndianCardKit

public struct ChakraGameHostView: View {
    public let entry: IndianCardGameEntry
    @State private var level: DifficultyLevel
    @State private var settings = ChakraGameSettings()
    @State private var puzzleSeed: UInt64 = UInt64.random(in: 2...UInt64.max)
    @State private var showSettings = false
    @State private var showP2PLobby = false
    @StateObject private var p2p = ChakraP2PService()
    public let onMatchComplete: ((DifficultyLevel, Bool, Int) -> Void)?

    public init(entry: IndianCardGameEntry, level: DifficultyLevel = .beginner, onMatchComplete: ((DifficultyLevel, Bool, Int) -> Void)? = nil) {
        self.entry = entry
        _level = State(initialValue: level)
        self.onMatchComplete = onMatchComplete
    }

    public var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                ChakraThemePicker()

                if settings.playMode == .p2pNearby {
                    Button {
                        showP2PLobby = true
                    } label: {
                        Label("\(p2p.connectedPeers.count + 1)P", systemImage: "antenna.radiowaves.left.and.right")
                    }
                    .buttonStyle(ChakraSecondaryButtonStyle(isActive: !p2p.connectedPeers.isEmpty))
                }

                Button {
                    showSettings = true
                } label: {
                    Image(systemName: "slider.horizontal.3")
                }
                .buttonStyle(ChakraSecondaryButtonStyle())

                Button("New") {
                    puzzleSeed = UInt64.random(in: 2...UInt64.max)
                    if settings.playMode == .p2pNearby && p2p.isHosting {
                        p2p.send(ChakraP2PMessage(kind: .resetRound, seat: 0, seed: puzzleSeed))
                    }
                }
                .buttonStyle(ChakraSecondaryButtonStyle())
            }
            .padding(.horizontal, 10)

            let spec = ChakraLibrary.matchSpec(for: entry, level: level, seed: puzzleSeed, settings: settings)
            ChakraTableView(entry: entry, spec: spec, settings: settings, p2p: p2p) { won, secs in
                onMatchComplete?(level, won, secs)
            }
            .id("\(entry.id)-\(level.rawValue)-\(puzzleSeed)-\(settings.customSeatCount ?? 0)-\(settings.roundLength.rawValue)-\(settings.dayNightMode.rawValue)-\(settings.playMode.rawValue)")

            Spacer(minLength: 0)
        }
        .navigationTitle(entry.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .sheet(isPresented: $showSettings) {
            ChakraSettingsSheet(entry: entry, settings: $settings)
        }
        .sheet(isPresented: $showP2PLobby) {
            ChakraP2PLobbySheet(p2p: p2p) { newSeed in
                puzzleSeed = newSeed
            }
        }
        .onAppear {
            p2p.onMessageReceived = { msg in
                if msg.kind == .resetRound, let s = msg.seed {
                    puzzleSeed = s
                }
            }
        }
    }
}

public struct ChakraTableView: View {
    public let entry: IndianCardGameEntry
    public let spec: ChakraMatchSpec
    public let settings: ChakraGameSettings
    @ObservedObject public var p2p: ChakraP2PService
    public let onComplete: ((Bool, Int) -> Void)?

    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("chakra_board_theme") private var themeRaw: String = ChakraBoardTheme.marble.rawValue
    private var activeTheme: ChakraBoardTheme { ChakraBoardTheme(rawValue: themeRaw) ?? .marble }

    @State private var hands: [[GanjifaCard]]
    @State private var trickWins: [Int]
    @State private var currentTrick: [(seat: Int, card: GanjifaCard)] = []
    @State private var playedIDs: Set<String> = []
    @State private var currentTurnSeat: Int
    @State private var passCurtainSeat: Int? = nil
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

    public init(entry: IndianCardGameEntry, spec: ChakraMatchSpec, settings: ChakraGameSettings = ChakraGameSettings(), p2p: ChakraP2PService, onComplete: ((Bool, Int) -> Void)? = nil) {
        self.entry = entry
        self.spec = spec
        self.settings = settings
        self.p2p = p2p
        self.onComplete = onComplete
        _hands = State(initialValue: spec.hands)
        _trickWins = State(initialValue: Array(repeating: 0, count: spec.seatCount))
        _currentTurnSeat = State(initialValue: spec.openingSeat)
        let openerName = spec.openingSeat == 0 ? "You" : "Seat \(spec.openingSeat + 1)"
        _status = State(initialValue: "\(spec.openingLeadNote) \(openerName) lead\(spec.openingSeat == 0 ? "" : "s").")
    }

    private func elapsedNow() -> Int { frozenSecs ?? max(0, Int(Date().timeIntervalSince(startDate))) }
    private var ledSuit: GanjifaSuit? { currentTrick.first?.card.suit }

    private var activeViewingSeat: Int {
        switch settings.playMode {
        case .vsAI: return 0
        case .passAndPlay: return currentTurnSeat
        case .p2pNearby: return min(spec.seatCount - 1, p2p.localSeatIndex)
        }
    }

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
        let seat = activeViewingSeat
        guard currentTurnSeat == seat && currentTrick.isEmpty && !hands[seat].isEmpty && !solved && !isLost else { return false }
        return hands[seat].allSatisfy { HukmCommandEngine.isHukm($0, playedIDs: playedIDs, allCards: spec.allCards) }
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                LiveSolveTimerCard(puzzleName: "\(entry.name) • \(settings.playMode.rawValue)", startDate: startDate, isPaused: frozenSecs != nil, frozenSeconds: frozenSecs)
                    .padding(.horizontal, 10)
                if settings.strictRevokeGuard {
                    MistakeCounterPill(mistakes: mistakes, maxMistakes: maxMistakes)
                }

                // Seat Strip
                HStack(spacing: 6) {
                    ForEach(0..<spec.seatCount, id: \.self) { seat in
                        let isMe = seat == activeViewingSeat
                        VStack(spacing: 2) {
                            Text(isMe ? "You (S\(seat + 1))" : (spec.isPartnership && seat == (activeViewingSeat + 2) % 4 ? "Partner (S\(seat + 1))" : "Seat \(seat + 1)"))
                                .font(.system(size: 9.5, weight: .bold, design: .rounded))
                                .foregroundStyle(currentTurnSeat == seat ? ChakraDesignTokens.accentGold : .secondary)
                            Text("\(trickWins[seat])T • \(hands[seat].count)C")
                                .font(.system(size: 9.5, design: .monospaced))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 5)
                        .background(currentTurnSeat == seat ? ChakraDesignTokens.accentGold.opacity(0.16) : Color.gray.opacity(0.10))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
                .padding(.horizontal, 8)

                // Circular Trick Table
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
                            Text(spec.openingLeadNote)
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }

                        if currentTrick.isEmpty {
                            Text(currentTurnSeat == activeViewingSeat ? "Your Lead" : "Waiting for Seat \(currentTurnSeat + 1)...")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                        } else {
                            HStack(spacing: 10) {
                                ForEach(currentTrick, id: \.card.id) { play in
                                    VStack(spacing: 3) {
                                        circularCardView(card: play.card, size: 58, isDimmed: false, isHinted: false)
                                        Text(play.seat == activeViewingSeat ? "You" : "S\(play.seat + 1)")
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

                // Player Hand OR Pass-and-Play Privacy Curtain
                if let curtainSeat = passCurtainSeat {
                    VStack(spacing: 12) {
                        Image(systemName: "hand.raised.fill")
                            .font(.title2)
                            .foregroundStyle(ChakraDesignTokens.accentGold)
                        Text("Pass Device to Seat \(curtainSeat + 1)")
                            .font(.headline.bold())
                        Text("Other players look away before revealing Seat \(curtainSeat + 1)'s circular hand.")
                            .font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                        Button("Reveal Seat \(curtainSeat + 1) Hand") {
                            passCurtainSeat = nil
                        }
                        .buttonStyle(ChakraPrimaryButtonStyle())
                    }
                    .frame(maxWidth: .infinity)
                    .padding(22)
                    .chakra3DBoard()
                    .padding(.horizontal, 10)
                } else {
                    let seat = activeViewingSeat
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Seat \(seat + 1) Hand (\(hands[seat].count) Cards)")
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

                        let legalIDs = Set(HukmCommandEngine.legalCards(in: hands[seat], ledSuit: ledSuit).map(\.id))
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 62), spacing: 8)], spacing: 8) {
                            ForEach(hands[seat]) { card in
                                let isLegal = legalIDs.contains(card.id)
                                let isHinted = hintedCardID == card.id
                                Button {
                                    playHumanCard(card, seat: seat)
                                } label: {
                                    circularCardView(card: card, size: 62, isDimmed: settings.dimIllegalCards && !isLegal, isHinted: isHinted)
                                }
                                .buttonStyle(.plain)
                                .disabled(isAITurn || currentTurnSeat != seat || solved || isLost)
                            }
                        }
                        .padding(.horizontal, 10)
                    }
                }

                HStack(spacing: 8) {
                    Button("Reset") {
                        resetMatch()
                    }.buttonStyle(ChakraSecondaryButtonStyle())

                    Button("Hint (\(maxHints - hintsUsed))") {
                        applyHint()
                    }
                    .disabled(hintsUsed >= maxHints || isAITurn || currentTurnSeat != activeViewingSeat || solved || isLost)
                    .buttonStyle(ChakraSecondaryButtonStyle())
                }

                Text(status)
                    .font(.footnote)
                    .foregroundStyle(solved ? .green : (isLost ? .red : .secondary))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
        }
        .onAppear {
            if settings.playMode == .vsAI && spec.openingSeat != 0 && currentTrick.isEmpty && playedIDs.isEmpty {
                runAITurns(startingAt: spec.openingSeat)
            } else if settings.playMode == .p2pNearby {
                p2p.onMessageReceived = { msg in
                    handleP2PMessage(msg)
                }
            }
        }
        .onDisappear { turnTask?.cancel(); turnTask = nil }
    }

    private func resetMatch() {
        turnTask?.cancel(); turnTask = nil
        hands = spec.hands
        trickWins = Array(repeating: 0, count: spec.seatCount)
        currentTrick = []; playedIDs = []; currentTurnSeat = spec.openingSeat
        passCurtainSeat = settings.playMode == .passAndPlay ? spec.openingSeat : nil
        mistakes = 0; hintsUsed = 0; hintedCardID = nil; isAITurn = false
        solved = false; isLost = false; hasRecorded = false
        startDate = Date(); frozenSecs = nil
        status = "\(spec.openingLeadNote) \(spec.openingSeat == 0 ? "You" : "Seat \(spec.openingSeat + 1)") lead\(spec.openingSeat == 0 ? "" : "s")."
        if settings.playMode == .vsAI && spec.openingSeat != 0 {
            runAITurns(startingAt: spec.openingSeat)
        }
    }

    private func circularCardView(card: GanjifaCard, size: CGFloat, isDimmed: Bool, isHinted: Bool) -> some View {
        let color = suitColor(card.suit)
        let isHukm = settings.showHukmBadges && HukmCommandEngine.isHukm(card, playedIDs: playedIDs, allCards: spec.allCards)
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

    private func playHumanCard(_ card: GanjifaCard, seat: Int) {
        guard currentTurnSeat == seat && !isAITurn && !solved && !isLost else { return }
        let legal = HukmCommandEngine.legalCards(in: hands[seat], ledSuit: ledSuit)
        if settings.strictRevokeGuard && !legal.contains(where: { $0.id == card.id }) {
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
        hands[seat].removeAll { $0.id == card.id }
        playedIDs.insert(card.id)
        currentTrick.append((seat: seat, card: card))
        if settings.playMode == .p2pNearby {
            p2p.send(ChakraP2PMessage(kind: .playCard, seat: seat, cardID: card.id))
        }
        advanceAfterPlay()
    }

    private func handleP2PMessage(_ msg: ChakraP2PMessage) {
        guard msg.kind == .playCard, let cid = msg.cardID, msg.seat != activeViewingSeat else { return }
        if let card = hands[msg.seat].first(where: { $0.id == cid }) {
            hands[msg.seat].removeAll { $0.id == cid }
            playedIDs.insert(cid)
            currentTrick.append((seat: msg.seat, card: card))
            status = "Seat \(msg.seat + 1) played \(card.suit.name) \(card.rank.shortLabel)."
            advanceAfterPlay()
        }
    }

    private func advanceAfterPlay() {
        if currentTrick.count == spec.seatCount {
            resolveTrick()
            return
        }
        let nextSeat = (currentTurnSeat + 1) % spec.seatCount
        currentTurnSeat = nextSeat
        switch settings.playMode {
        case .passAndPlay:
            passCurtainSeat = nextSeat
            status = "Pass device to Seat \(nextSeat + 1)."
        case .p2pNearby:
            isAITurn = false
            // If P2P table has fewer humans than seats, AI fills remaining unassigned seats when host
            let connectedHumanSeats = p2p.connectedPeers.count + 1
            if p2p.isHosting && nextSeat >= connectedHumanSeats {
                runAITurns(startingAt: nextSeat, humanLimit: connectedHumanSeats)
            } else {
                status = nextSeat == activeViewingSeat ? "Your turn!" : "Waiting for Seat \(nextSeat + 1)..."
            }
        case .vsAI:
            if nextSeat == 0 {
                isAITurn = false
                status = "Your turn to follow \(ledSuit?.name ?? "")."
            } else {
                runAITurns(startingAt: nextSeat)
            }
        }
    }

    private func runAITurns(startingAt seat: Int, humanLimit: Int = 1) {
        isAITurn = true
        turnTask?.cancel()
        turnTask = Task { @MainActor in
            var s = seat
            while s >= humanLimit && currentTrick.count < spec.seatCount && !solved && !isLost {
                try? await Task.sleep(nanoseconds: 260_000_000)
                if Task.isCancelled { return }
                let led = currentTrick.first?.card.suit
                let winPow = currentTrick.filter { $0.card.suit.id == led?.id }.map(\.card.power).max()
                if let pick = HukmCommandEngine.bestPlay(hand: hands[s], ledSuit: led, currentWinningPower: winPow, playedIDs: playedIDs, allCards: spec.allCards) {
                    hands[s].removeAll { $0.id == pick.id }
                    playedIDs.insert(pick.id)
                    currentTrick.append((seat: s, card: pick))
                    if settings.playMode == .p2pNearby {
                        p2p.send(ChakraP2PMessage(kind: .playCard, seat: s, cardID: pick.id))
                    }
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
            if !solved && !isLost && currentTurnSeat == activeViewingSeat {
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
        status = "\(winSeat == activeViewingSeat ? "You" : "Seat \(winSeat + 1)") won the trick with \(winnerPlay.card.suit.name) \(winnerPlay.card.rank.shortLabel)!"
        if settings.playMode == .passAndPlay {
            passCurtainSeat = winSeat
        } else if settings.playMode == .vsAI && winSeat != 0 {
            runAITurns(startingAt: winSeat)
        } else if settings.playMode == .p2pNearby && p2p.isHosting {
            let connectedHumanSeats = p2p.connectedPeers.count + 1
            if winSeat >= connectedHumanSeats {
                runAITurns(startingAt: winSeat, humanLimit: connectedHumanSeats)
            }
        }
    }

    private func claimHukmSweep() {
        guard canHukmSweep else { return }
        let seat = activeViewingSeat
        trickWins[seat] += hands[seat].count
        hands = Array(repeating: [], count: spec.seatCount)
        finishRound()
    }

    private func finishRound() {
        let me = settings.playMode == .passAndPlay ? 0 : activeViewingSeat
        let playerTotal = spec.isPartnership ? (trickWins[me] + trickWins[(me + 2) % spec.seatCount]) : trickWins[me]
        let bestOpponent: Int
        if spec.isPartnership {
            bestOpponent = trickWins[(me + 1) % spec.seatCount] + trickWins[(me + 3) % spec.seatCount]
        } else {
            bestOpponent = (0..<spec.seatCount).filter { $0 != me }.map { trickWins[$0] }.max() ?? 0
        }
        let won = playerTotal > bestOpponent
        let tied = playerTotal == bestOpponent
        if won || tied { solved = true } else { isLost = true }
        if !hasRecorded {
            hasRecorded = true
            let s = elapsedNow()
            frozenSecs = s
            onComplete?(won, s)
        }
        if tied {
            status = "Round tied (\(playerTotal)–\(bestOpponent) tricks)!"
        } else {
            status = won ? "Round won (\(playerTotal) vs \(bestOpponent) tricks)! Victory recorded." : "Round lost (\(playerTotal) vs \(bestOpponent) tricks)."
        }
    }

    private func applyHint() {
        let seat = activeViewingSeat
        guard hintsUsed < maxHints && currentTurnSeat == seat && !isAITurn && !solved && !isLost else { return }
        let winPow = currentTrick.filter { $0.card.suit.id == ledSuit?.id }.map(\.card.power).max()
        if let rec = HukmCommandEngine.bestPlay(hand: hands[seat], ledSuit: ledSuit, currentWinningPower: winPow, playedIDs: playedIDs, allCards: spec.allCards) {
            hintsUsed += 1
            hintedCardID = rec.id
            status = "Coach Hint: Play \(rec.suit.name) \(rec.rank.shortLabel) (\(rec.suit.polarity.label)). (\(maxHints - hintsUsed) left)"
        }
    }
}

public struct ChakraSettingsSheet: View {
    public let entry: IndianCardGameEntry
    @Binding public var settings: ChakraGameSettings
    @Environment(\.dismiss) private var dismiss

    public var body: some View {
        NavigationStack {
            Form {
                Section("Multiplayer & Table Mode") {
                    Picker("Play Mode", selection: $settings.playMode) {
                        ForEach(ChakraPlayMode.allCases) { m in Text(m.rawValue).tag(m) }
                    }
                    .pickerStyle(.segmented)

                    Picker("Players (Seats)", selection: Binding(
                        get: { settings.customSeatCount ?? entry.seatCount },
                        set: { settings.customSeatCount = $0 }
                    )) {
                        ForEach(2...5, id: \.self) { count in
                            Text("\(count)P").tag(count)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Deck & Opening Rules") {
                    Picker("Round Length", selection: $settings.roundLength) {
                        ForEach(ChakraRoundLength.allCases) { r in Text(r.rawValue).tag(r) }
                    }
                    Picker("Day / Night Lead", selection: $settings.dayNightMode) {
                        ForEach(ChakraDayNightMode.allCases) { d in Text(d.rawValue).tag(d) }
                    }
                }

                Section("Compute & Coach Assists") {
                    Toggle("Show Hukm Crown Badges", isOn: $settings.showHukmBadges)
                    Toggle("Dim Off-Suit Cards", isOn: $settings.dimIllegalCards)
                    Toggle("Strict 5-Mistake Revoke Guard", isOn: $settings.strictRevokeGuard)
                }
            }
            .navigationTitle("Table Settings")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

public struct ChakraP2PLobbySheet: View {
    @ObservedObject public var p2p: ChakraP2PService
    public let onSyncSeed: (UInt64) -> Void
    @Environment(\.dismiss) private var dismiss

    public var body: some View {
        NavigationStack {
            List {
                Section("Zero-Server Local P2P (Wi-Fi / Bluetooth)") {
                    Text(p2p.statusText).font(.caption).foregroundStyle(.secondary)
                    HStack(spacing: 10) {
                        Button(p2p.isHosting ? "Hosting..." : "Host Table") {
                            p2p.startHosting()
                        }.buttonStyle(ChakraPrimaryButtonStyle())
                        Button(p2p.isBrowsing ? "Browsing..." : "Join Nearby") {
                            p2p.startBrowsing()
                        }.buttonStyle(ChakraSecondaryButtonStyle())
                    }
                    if p2p.isHosting || !p2p.connectedPeers.isEmpty {
                        Button("Deal Synced Round") {
                            let seed = UInt64.random(in: 2...UInt64.max)
                            p2p.send(ChakraP2PMessage(kind: .resetRound, seat: 0, seed: seed))
                            onSyncSeed(seed)
                            dismiss()
                        }.buttonStyle(ChakraPrimaryButtonStyle(tint: ChakraDesignTokens.accentGold))
                    }
                }

                if !p2p.discoveredHosts.isEmpty {
                    Section("Nearby Hosts") {
                        ForEach(p2p.discoveredHosts, id: \.self) { host in
                            Button("Join \(host)") {
                                p2p.joinHost(named: host)
                            }
                        }
                    }
                }

                if !p2p.connectedPeers.isEmpty {
                    Section("Connected Players (\(p2p.connectedPeers.count + 1))") {
                        Text("You (Seat \(p2p.localSeatIndex + 1))")
                        ForEach(p2p.connectedPeers, id: \.self) { peer in
                            Text(peer)
                        }
                    }
                }

                Section {
                    Button("Disconnect", role: .destructive) {
                        p2p.stopAll()
                    }
                }
            }
            .navigationTitle("Nearby P2P Table")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}
