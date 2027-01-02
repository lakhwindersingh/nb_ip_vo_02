import SwiftUI
import IndianCardKit

public struct GanjifaGameHostView: View {
    public let entry: IndianCardGameEntry
    @State private var level: DifficultyLevel
    @State private var settings = GanjifaGameSettings()
    @State private var puzzleSeed: UInt64 = UInt64.random(in: 2...UInt64.max)
    @State private var pendingSnapshot: GanjifaMatchSnapshot?
    @State private var showSettings = false
    @State private var showP2PLobby = false
    @State private var showCompletionBanner = false
    @State private var completionElapsedSeconds = 0
    @State private var bannerPulse = false
    @State private var advanceTask: Task<Void, Never>?
    @StateObject private var p2p = GanjifaP2PService()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    public let onMatchComplete: ((DifficultyLevel, Bool, Int) -> Void)?

    public init(entry: IndianCardGameEntry, level: DifficultyLevel = .beginner, onMatchComplete: ((DifficultyLevel, Bool, Int) -> Void)? = nil) {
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

    private func startNextDeal() {
        cancelBanner()
        puzzleSeed = UInt64.random(in: 2...UInt64.max)
        if entry.mechanic == .ganjifaTrickTaking && settings.playMode == .p2pNearby && p2p.isHosting {
            p2p.send(GanjifaP2PMessage(kind: .resetRound, seat: 0, seed: puzzleSeed))
        }
    }

    private func handleMatchResult(won: Bool, secs: Int) {
        onMatchComplete?(level, won, secs)
        guard won, !showCompletionBanner else { return }
        completionElapsedSeconds = secs
        bannerPulse = false
        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
            showCompletionBanner = true
        }
        advanceTask?.cancel()
        guard settings.playMode != .p2pNearby else { return }
        advanceTask = Task { @MainActor in
            if !reduceMotion {
                withAnimation(.easeInOut(duration: 0.28).repeatCount(6, autoreverses: true)) {
                    bannerPulse = true
                }
            }
            do {
                try await Task.sleep(for: .seconds(2.5))
            } catch {
                return
            }
            guard !Task.isCancelled else { return }
            startNextDeal()
        }
    }

    public var body: some View {
        ZStack(alignment: .top) {
        Group {
            if entry.mechanic == .ganjifaTrickTaking {
                ganjifaContent
            } else {
                ModernIndianCardGameView(entry: entry, level: level) { _, won, secs in
                    handleMatchResult(won: won, secs: secs)
                }
                .id("\(entry.id)-\(puzzleSeed)")
            }
        }
        .allowsHitTesting(!showCompletionBanner)

        if showCompletionBanner {
            Button(action: startNextDeal) {
                VStack(spacing: 5) {
                    HStack(spacing: 8) {
                        Image(systemName: "sparkles")
                            .foregroundStyle(GanjifaDesignTokens.accentGoldBright)
                        Text("Round Won!")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(.primary)
                    }
                    Text("\(entry.name) · \(level.displayName)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text(String(format: "Winner: You · Time %d:%02d", max(0, completionElapsedSeconds) / 60, max(0, completionElapsedSeconds) % 60))
                        .font(.caption.weight(.medium).monospacedDigit())
                        .foregroundStyle(.secondary)
                    Text("Tap for next deal")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(GanjifaDesignTokens.accentGold)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .frame(minWidth: 260, minHeight: 48)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(GanjifaDesignTokens.accentGoldBright.opacity(0.85), lineWidth: 1.5))
                .shadow(color: .black.opacity(0.18), radius: 12, y: 5)
                .scaleEffect(!reduceMotion && bannerPulse ? 1.04 : 1.0)
            }
            .buttonStyle(.plain)
            .padding(.top, 12)
            .padding(.horizontal, 18)
            .zIndex(2)
            .transition(.move(edge: .top).combined(with: .opacity))
            .accessibilityElement(children: .combine)
            .accessibilityHint("Double tap to deal the next round immediately.")
        }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.82), value: showCompletionBanner)
        .onDisappear { cancelBanner() }
        .navigationTitle(entry.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
        #endif
        .sheet(isPresented: $showSettings) {
            GanjifaSettingsSheet(entry: entry, settings: $settings)
        }
        .sheet(isPresented: $showP2PLobby) {
            GanjifaP2PLobbySheet(p2p: p2p) { newSeed in
                puzzleSeed = newSeed
            }
        }
        .onAppear {
            guard entry.mechanic == .ganjifaTrickTaking else { return }
            p2p.onMessageReceived = { msg, _, senderSeat in
                guard senderSeat == 0 else { return }
                switch msg.kind {
                case .resetRound:
                    guard msg.seat == 0, let seed = msg.seed else { return }
                    pendingSnapshot = nil
                    puzzleSeed = seed
                case .matchStart:
                    guard msg.protocolVersion == 2,
                          msg.seat == 0,
                          msg.gameID == entry.id,
                          let seed = msg.seed,
                          let rawLevel = msg.level,
                          let newLevel = DifficultyLevel(rawValue: rawLevel),
                          let newSettings = msg.settings,
                          let snapshot = msg.snapshot,
                          let seatAssignments = msg.seatAssignments,
                          seatAssignments[p2p.localPeerName] == p2p.localSeatIndex,
                          Set(seatAssignments.values).count == seatAssignments.count,
                          seatAssignments.values.allSatisfy({ (0..<snapshot.hands.count).contains($0) }),
                          newSettings.customSeatCount.map({ (2...5).contains($0) }) ?? true else { return }
                    var synchronizedSettings = newSettings
                    synchronizedSettings.playMode = .p2pNearby
                    level = newLevel
                    settings = synchronizedSettings
                    puzzleSeed = seed
                    pendingSnapshot = snapshot
                case .seatAssignment, .playCard, .snapshotRequest:
                    break
                }
            }
        }
    }

    private var ganjifaContent: some View {
        VStack(spacing: 6) {
            if settings.playMode == .p2pNearby {
                HStack {
                    Button {
                        showP2PLobby = true
                    } label: {
                        Label("\(p2p.connectedPeers.count + 1)P", systemImage: "antenna.radiowaves.left.and.right")
                    }
                    .buttonStyle(GanjifaSecondaryButtonStyle(isActive: !p2p.connectedPeers.isEmpty))
                }
                .padding(.horizontal, 10)
            }

            let spec = GanjifaLibrary.matchSpec(for: entry, level: level, seed: puzzleSeed, settings: settings)
            GanjifaTableView(
                entry: entry,
                spec: spec,
                settings: settings,
                p2p: p2p,
                initialSnapshot: pendingSnapshot,
                onNewGame: {
                    startNextDeal()
                },
                onShowSettings: { showSettings = true },
                onComplete: { won, secs in
                    handleMatchResult(won: won, secs: secs)
                }
            )
            .id("\(entry.id)-\(level.rawValue)-\(puzzleSeed)-\(settings.customSeatCount ?? 0)-\(settings.roundLength.rawValue)-\(settings.dayNightMode.rawValue)-\(settings.playMode.rawValue)-\(settings.showHukmBadges)-\(settings.dimIllegalCards)-\(settings.strictRevokeGuard)-\(pendingSnapshot?.sequence ?? 0)")
        }
    }
}

public struct GanjifaTableView: View {
    public let entry: IndianCardGameEntry
    public let spec: GanjifaMatchSpec
    public let settings: GanjifaGameSettings
    @ObservedObject public var p2p: GanjifaP2PService
    public let onComplete: ((Bool, Int) -> Void)?
    private let onNewGame: () -> Void
    private let onShowSettings: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @AppStorage("ganjifa_board_theme") private var themeRaw: String = GanjifaBoardTheme.marble.rawValue
    private var activeTheme: GanjifaBoardTheme { GanjifaBoardTheme(rawValue: themeRaw) ?? .marble }
    private var isRegularWidth: Bool { horizontalSizeClass == .regular }
    private var tableHeight: CGFloat { isRegularWidth ? 252 : 190 }
    private var tableMaxWidth: CGFloat { isRegularWidth ? 760 : 640 }
    private var trickCardSize: CGFloat { isRegularWidth ? 72 : 58 }
    private var handCardSize: CGFloat { isRegularWidth ? 84 : 62 }

    @State private var hands: [[GanjifaCard]]
    @State private var trickWins: [Int]
    @State private var currentTrick: [(seat: Int, card: GanjifaCard)] = []
    @State private var playedIDs: Set<String> = []
    @State private var currentTurnSeat: Int
    @State private var passCurtainSeat: Int?
    @State private var mistakes = 0
    @State private var hintsUsed = 0
    @State private var hintedCardID: String?
    @State private var isAITurn = false
    @State private var turnTask: Task<Void, Never>?
    @State private var solved = false
    @State private var isLost = false
    @State private var hasRecorded = false
    @State private var status: String
    @State private var startDate = Date()
    @State private var frozenSecs: Int?
    @State private var turnSequence: UInt64 = 0
    @State private var didApplyInitialSnapshot = false

    private let maxHints = 5
    private let maxMistakes = 5
    public let initialSnapshot: GanjifaMatchSnapshot?

    public init(entry: IndianCardGameEntry, spec: GanjifaMatchSpec, settings: GanjifaGameSettings = GanjifaGameSettings(), p2p: GanjifaP2PService, initialSnapshot: GanjifaMatchSnapshot? = nil, onNewGame: @escaping () -> Void = {}, onShowSettings: @escaping () -> Void = {}, onComplete: ((Bool, Int) -> Void)? = nil) {
        self.entry = entry
        self.spec = spec
        self.settings = settings
        self.p2p = p2p
        self.initialSnapshot = initialSnapshot
        self.onNewGame = onNewGame
        self.onShowSettings = onShowSettings
        self.onComplete = onComplete
        _hands = State(initialValue: spec.hands)
        _trickWins = State(initialValue: Array(repeating: 0, count: spec.seatCount))
        _currentTurnSeat = State(initialValue: spec.openingSeat)
        _passCurtainSeat = State(initialValue: settings.playMode == .passAndPlay ? spec.openingSeat : nil)
        let openerName = spec.openingSeat == 0 ? "You" : "Seat \(spec.openingSeat + 1)"
        _status = State(initialValue: "\(spec.openingLeadNote) \(openerName) lead\(spec.openingSeat == 0 ? "" : "s").")
    }

    private func elapsedNow() -> Int { frozenSecs ?? max(0, Int(Date().timeIntervalSince(startDate))) }
    private var ledSuit: GanjifaSuit? { currentTrick.first?.card.suit }

    private var activeViewingSeat: Int {
        guard !hands.isEmpty else { return 0 }
        let requestedSeat: Int
        switch settings.playMode {
        case .vsAI: requestedSeat = 0
        case .passAndPlay: requestedSeat = currentTurnSeat
        case .p2pNearby: requestedSeat = p2p.localSeatIndex
        }
        return min(max(0, requestedSeat), hands.count - 1)
    }

    private func suitColor(_ s: GanjifaSuit) -> Color {
        let palette: [Color] = [
            GanjifaDesignTokens.accentGold,
            GanjifaDesignTokens.accentBrandDark,
            Color(red: 0.78, green: 0.22, blue: 0.28),
            Color(red: 0.16, green: 0.68, blue: 0.46),
            Color(red: 0.62, green: 0.36, blue: 0.82),
        ]
        return palette[s.accentIndex % palette.count]
    }

    private func cardAccessibilityDescription(_ card: GanjifaCard) -> String {
        let polarityDescription = card.suit.polarity == .strongHigh10
            ? "strong polarity, higher numbers rank higher"
            : "weak polarity, lower numbers rank higher"
        return "\(card.rankName(for: entry)) of \(card.suit.name), \(polarityDescription), marked \(card.suit.polarity.rawValue)"
    }

    private func handCardRankLabel(for card: GanjifaCard) -> String? {
        switch card.rank {
        case .pip:
            return nil
        case .mirRaja, .wazirPradhan:
            return card.rankName(for: entry)
        }
    }

    private func handCardView(card: GanjifaCard, isDimmed: Bool, isHinted: Bool) -> some View {
        VStack(spacing: 2) {
            circularCardView(card: card, size: handCardSize, isDimmed: isDimmed, isHinted: isHinted)
            if let rankLabel = handCardRankLabel(for: card) {
                Text(rankLabel)
                    .font(.caption.weight(.semibold))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text(card.suit.name)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(width: handCardSize)
        .contentShape(Rectangle())
    }

    private var canHukmSweep: Bool {
        let seat = activeViewingSeat
        guard currentTurnSeat == seat && currentTrick.isEmpty && !hands[seat].isEmpty && !solved && !isLost else { return false }
        return hands[seat].allSatisfy { HukmCommandEngine.isHukm($0, playedIDs: playedIDs, allCards: spec.allCards) }
    }

    public var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                VStack(spacing: 4) {
                    LiveSolveTimerCard(puzzleName: "\(entry.name) • \(settings.playMode.rawValue)", startDate: startDate, isPaused: frozenSecs != nil, frozenSeconds: frozenSecs, mistakes: settings.strictRevokeGuard ? mistakes : nil, maxMistakes: maxMistakes)

                    // Seat Strip
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(0..<spec.seatCount, id: \.self) { seat in
                                let isMe = seat == activeViewingSeat
                                let seatName = isMe ? "You" : (spec.isPartnership && seat == (activeViewingSeat + 2) % 4 ? "Partner" : "Seat \(seat + 1)")
                                VStack(spacing: 2) {
                                    Text("\(seatName) (S\(seat + 1))")
                                        .font(.caption2.weight(.bold))
                                        .foregroundStyle(currentTurnSeat == seat ? GanjifaDesignTokens.accentGold : .secondary)
                                    Text("\(trickWins[seat])T • \(hands[seat].count)C")
                                        .font(.caption2.monospacedDigit())
                                }
                                .frame(minWidth: 72)
                                .padding(.vertical, 5)
                                .background(currentTurnSeat == seat ? GanjifaDesignTokens.accentGold.opacity(accessibilityContrast == .increased ? 0.28 : 0.16) : Color.gray.opacity(0.10))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .accessibilityElement(children: .ignore)
                                .accessibilityLabel("\(seatName), seat \(seat + 1)")
                                .accessibilityValue("\(trickWins[seat]) tricks won, \(hands[seat].count) cards remaining\(currentTurnSeat == seat ? ", current turn" : "")")
                            }
                        }
                        .padding(.horizontal, 4)
                    }
                }
                .padding(8)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Color.primary.opacity(accessibilityContrast == .increased ? 0.42 : 0.10), lineWidth: accessibilityContrast == .increased ? 2 : 1)
                        .allowsHitTesting(false)
                }
                .padding(.horizontal, 10)

                // Circular Trick Table
                ZStack {
                    Canvas { ctx, size in
                        let isDark = colorScheme == .dark
                        let highContrast = accessibilityContrast == .increased
                        let lineColor = activeTheme.inlayLineColor(isDark: isDark, highContrast: highContrast)
                        let r = min(size.width, size.height) * 0.42
                        let rect = CGRect(x: size.width * 0.5 - r, y: size.height * 0.5 - r, width: r * 2, height: r * 2)
                        ctx.stroke(Path(ellipseIn: rect), with: .color(lineColor), style: StrokeStyle(lineWidth: highContrast ? 2.5 : 1.5, dash: [5, 4]))
                        let innerR = r * 0.58
                        let innerRect = CGRect(x: size.width * 0.5 - innerR, y: size.height * 0.5 - innerR, width: innerR * 2, height: innerR * 2)
                        ctx.stroke(Path(ellipseIn: innerRect), with: .color(GanjifaDesignTokens.accentGold.opacity(0.45)), style: StrokeStyle(lineWidth: 1.2, dash: [3, 3]))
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
                                        circularCardView(card: play.card, size: trickCardSize, isDimmed: false, isHinted: false)
                                        Text(play.seat == activeViewingSeat ? "You" : "S\(play.seat + 1)")
                                            .font(.system(size: 9, weight: .bold))
                                            .foregroundStyle(.secondary)
                                    }
                                    .accessibilityElement(children: .ignore)
                                    .accessibilityLabel("\(play.seat == activeViewingSeat ? "You" : "Seat \(play.seat + 1)") played \(cardAccessibilityDescription(play.card))")
                                }
                            }
                        }
                    }
                }
                .frame(height: tableHeight)
                .padding(8)
                .ganjifa3DBoard()
                .padding(.horizontal, 6)
                .frame(maxWidth: tableMaxWidth)
                .frame(maxWidth: .infinity)

                // Player Hand OR Pass-and-Play Privacy Curtain
                if let curtainSeat = passCurtainSeat {
                    VStack(spacing: 12) {
                        Image(systemName: "hand.raised.fill")
                            .font(.title2)
                            .foregroundStyle(GanjifaDesignTokens.accentGold)
                        Text("Pass Device to Seat \(curtainSeat + 1)")
                            .font(.headline.bold())
                        Text("Other players look away before revealing Seat \(curtainSeat + 1)'s circular hand.")
                            .font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
                        Button("Reveal Seat \(curtainSeat + 1) Hand") {
                            passCurtainSeat = nil
                        }
                        .buttonStyle(GanjifaPrimaryButtonStyle())
                    }
                    .frame(maxWidth: .infinity)
                    .padding(22)
                    .ganjifa3DBoard()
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
                                .buttonStyle(GanjifaPrimaryButtonStyle(tint: GanjifaDesignTokens.accentGold))
                                .disabled(settings.playMode == .p2pNearby && !p2p.isHosting)
                            }
                        }
                        .padding(.horizontal, 10)

                        let legalIDs = Set(HukmCommandEngine.legalCards(in: hands[seat], ledSuit: ledSuit).map(\.id))
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: handCardSize), spacing: 8)], spacing: 8) {
                            ForEach(hands[seat]) { card in
                                let isLegal = legalIDs.contains(card.id)
                                let isHinted = hintedCardID == card.id
                                Button {
                                    playHumanCard(card, seat: seat)
                                } label: {
                                    handCardView(card: card, isDimmed: settings.dimIllegalCards && !isLegal, isHinted: isHinted)
                                }
                                .buttonStyle(.plain)
                                .disabled(!isLegal || isAITurn || currentTurnSeat != seat || solved || isLost || (settings.playMode == .p2pNearby && !p2p.isHosting))
                                .accessibilityLabel(cardAccessibilityDescription(card))
                                .accessibilityValue("\(isLegal ? "Legal to play" : "Not legal now")\(isHinted ? ", hint suggestion" : "")")
                                .accessibilityHint(isLegal ? "Play this card." : "Choose a card that follows the led suit.")
                            }
                        }
                        .padding(.horizontal, 10)
                    }
                }

                HStack(spacing: 6) {
                    Button {
                        resetMatch()
                    } label: {
                        Text("Reset").frame(maxWidth: .infinity)
                    }
                    .disabled(settings.playMode == .p2pNearby && (!p2p.isHosting || !p2p.connectedPeers.isEmpty))
                    .buttonStyle(GanjifaSecondaryButtonStyle())
                    .frame(maxWidth: .infinity)

                    Button {
                        applyHint()
                    } label: {
                        Text("Hint (\(maxHints - hintsUsed))").frame(maxWidth: .infinity)
                    }
                    .disabled(hintsUsed >= maxHints || isAITurn || currentTurnSeat != activeViewingSeat || solved || isLost || (settings.playMode == .p2pNearby && !p2p.isHosting))
                    .buttonStyle(GanjifaSecondaryButtonStyle())
                    .frame(maxWidth: .infinity)

                    Button {
                        onShowSettings()
                    } label: {
                        Label("Table", systemImage: "slider.horizontal.3")
                            .lineLimit(1)
                            .frame(maxWidth: .infinity)
                    }
                    .disabled(settings.playMode == .p2pNearby && (!p2p.isHosting || !p2p.connectedPeers.isEmpty))
                    .buttonStyle(GanjifaSecondaryButtonStyle())
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel("Table settings")

                    Button(action: onNewGame) {
                        Text("New").frame(maxWidth: .infinity)
                    }
                        .disabled(settings.playMode == .p2pNearby && !p2p.isHosting)
                        .buttonStyle(GanjifaSecondaryButtonStyle())
                        .frame(maxWidth: .infinity)
                }
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 10)

                Text(status)
                    .font(.footnote)
                    .foregroundStyle(solved ? .green : (isLost ? .red : .secondary))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                    .accessibilityLabel("Game status")
                    .accessibilityValue(status)
            }
            .frame(maxWidth: 860)
            .frame(maxWidth: .infinity)
        }
        .onAppear {
            p2p.maximumRemoteSeats = max(1, spec.seatCount - 1)
            if settings.playMode == .vsAI && spec.openingSeat != 0 && currentTrick.isEmpty && playedIDs.isEmpty {
                runAITurns(startingAt: spec.openingSeat)
            } else if settings.playMode == .p2pNearby {
                p2p.onCardMessageReceived = { msg, peerName, senderSeat in
                    handleP2PMessage(msg, senderPeerName: peerName, senderSeat: senderSeat)
                }
                if p2p.isHosting {
                    p2p.onPeerConnected = { peerName, _ in
                        sendMatchStart(to: peerName)
                    }
                    if !p2p.connectedPeers.isEmpty {
                        sendMatchStart()
                    }
                    let connectedHumanSeats = p2p.connectedPeers.count + 1
                    if currentTurnSeat >= connectedHumanSeats {
                        runAITurns(startingAt: currentTurnSeat, humanLimit: connectedHumanSeats)
                    }
                }
                if !didApplyInitialSnapshot, let initialSnapshot {
                    if restoreSnapshot(initialSnapshot) {
                        status = "Restored authoritative nearby match state."
                    } else {
                        status = "Received an invalid match snapshot; waiting for a fresh host state."
                    }
                    didApplyInitialSnapshot = true
                }
            }
        }
        .onDisappear {
            turnTask?.cancel(); turnTask = nil
            p2p.onCardMessageReceived = nil
            p2p.onPeerConnected = nil
        }
    }

    private func sendMatchStart(to peerName: String? = nil) {
        guard p2p.isHosting, settings.playMode == .p2pNearby else { return }
        var wireSettings = settings
        if wireSettings.dayNightMode == .auto {
            let hour = Calendar.current.component(.hour, from: Date())
            wireSettings.dayNightMode = (6..<18).contains(hour) ? .daytime : .nighttime
        }
        let snapshot = GanjifaMatchSnapshot(
            hands: hands.map { $0.map(\.id) },
            trickWins: trickWins,
            currentTrick: currentTrick.map { GanjifaPlayedCardSnapshot(seat: $0.seat, cardID: $0.card.id) },
            playedCardIDs: playedIDs.sorted(),
            currentTurnSeat: currentTurnSeat,
            sequence: turnSequence,
            mistakes: mistakes,
            hintsUsed: hintsUsed,
            elapsedSeconds: elapsedNow(),
            solved: solved,
            isLost: isLost
        )
        let message = GanjifaP2PMessage(
            kind: .matchStart,
            seat: 0,
            seed: spec.seed,
            protocolVersion: 2,
            gameID: entry.id,
            level: spec.level.rawValue,
            settings: wireSettings,
            snapshot: snapshot,
            seatAssignments: p2p.seatAssignments
        )
        if let peerName {
            p2p.send(message, toPeerNamed: peerName)
        } else {
            p2p.send(message)
        }
    }

    private func restoreSnapshot(_ snapshot: GanjifaMatchSnapshot) -> Bool {
        let seatCount = spec.seatCount
        let cardsByID = Dictionary(uniqueKeysWithValues: spec.allCards.map { ($0.id, $0) })
        let allCardIDs = Set(cardsByID.keys)
        let snapshotHandIDs = snapshot.hands.flatMap { $0 }
        let handIDs = Set(snapshotHandIDs)
        let playedCardIDs = Set(snapshot.playedCardIDs)
        let trickCardIDs = snapshot.currentTrick.map(\.cardID)
        guard snapshot.hands.count == seatCount,
              snapshot.trickWins.count == seatCount,
              snapshot.trickWins.allSatisfy({ (0...spec.allCards.count).contains($0) }),
              (0..<seatCount).contains(snapshot.currentTurnSeat),
              (0...maxMistakes).contains(snapshot.mistakes),
              (0...maxHints).contains(snapshot.hintsUsed),
              (0...(365 * 24 * 60 * 60)).contains(snapshot.elapsedSeconds),
              !(snapshot.solved && snapshot.isLost),
              snapshotHandIDs.count == handIDs.count,
              snapshot.playedCardIDs.count == playedCardIDs.count,
              handIDs.isDisjoint(with: playedCardIDs),
              handIDs.union(playedCardIDs) == allCardIDs,
              playedCardIDs.allSatisfy({ cardsByID[$0] != nil }),
              snapshot.currentTrick.count < seatCount,
              trickCardIDs.count == Set(trickCardIDs).count,
              trickCardIDs.allSatisfy({ playedCardIDs.contains($0) }),
              Set(snapshot.currentTrick.map(\.seat)).count == snapshot.currentTrick.count,
              snapshot.currentTrick.allSatisfy({ (0..<seatCount).contains($0.seat) }),
              snapshot.sequence == UInt64(playedCardIDs.count) else { return false }
        let expectedPlayedCount = snapshot.trickWins.reduce(0, +) * seatCount + snapshot.currentTrick.count
        guard expectedPlayedCount == playedCardIDs.count else { return false }
        if let lastPlay = snapshot.currentTrick.last,
           snapshot.currentTurnSeat != (lastPlay.seat + 1) % seatCount { return false }
        let restoredHands = snapshot.hands.map { ids in ids.compactMap { cardsByID[$0] } }
        let restoredTrick = snapshot.currentTrick.compactMap { play -> (seat: Int, card: GanjifaCard)? in
            guard let card = cardsByID[play.cardID] else { return nil }
            return (seat: play.seat, card: card)
        }
        guard restoredHands.map(\.count) == snapshot.hands.map(\.count),
              restoredTrick.count == snapshot.currentTrick.count else { return false }
        hands = restoredHands
        trickWins = snapshot.trickWins
        currentTrick = restoredTrick
        playedIDs = playedCardIDs
        currentTurnSeat = snapshot.currentTurnSeat
        turnSequence = snapshot.sequence
        mistakes = snapshot.mistakes
        hintsUsed = snapshot.hintsUsed
        solved = snapshot.solved
        isLost = snapshot.isLost
        hasRecorded = snapshot.solved || snapshot.isLost
        isAITurn = false
        passCurtainSeat = nil
        startDate = Date().addingTimeInterval(TimeInterval(-snapshot.elapsedSeconds))
        frozenSecs = snapshot.solved || snapshot.isLost ? snapshot.elapsedSeconds : nil
        return true
    }

    private func resetMatch() {
        turnTask?.cancel(); turnTask = nil
        hands = spec.hands
        trickWins = Array(repeating: 0, count: spec.seatCount)
        turnSequence = 0
        currentTrick = []; playedIDs = []; currentTurnSeat = spec.openingSeat
        passCurtainSeat = settings.playMode == .passAndPlay ? spec.openingSeat : nil
        mistakes = 0; hintsUsed = 0; hintedCardID = nil; isAITurn = false
        solved = false; isLost = false; hasRecorded = false
        startDate = Date(); frozenSecs = nil
        status = "\(spec.openingLeadNote) \(spec.openingSeat == 0 ? "You" : "Seat \(spec.openingSeat + 1)") lead\(spec.openingSeat == 0 ? "" : "s")."
        if settings.playMode == .vsAI && spec.openingSeat != 0 {
            runAITurns(startingAt: spec.openingSeat)
        } else if settings.playMode == .p2pNearby && p2p.isHosting {
            onNewGame()
        }
    }

    private func circularCardView(card: GanjifaCard, size: CGFloat, isDimmed: Bool, isHinted: Bool) -> some View {
        let color = suitColor(card.suit)
        let isHukm = settings.showHukmBadges && HukmCommandEngine.isHukm(card, playedIDs: playedIDs, allCards: spec.allCards)
        return ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [GanjifaDesignTokens.surfacePrimaryDark.opacity(0.92), color.opacity(0.55)],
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
                        .font(.system(size: max(8, size * 0.13), weight: .bold))
                        .foregroundStyle(.white.opacity(0.75))
                    Spacer()
                    if isHukm {
                        Image(systemName: "crown.fill")
                            .font(.system(size: max(8, size * 0.13)))
                            .foregroundStyle(GanjifaDesignTokens.accentGoldBright)
                    }
                }
                .padding(.horizontal, size * 0.13).padding(.top, size * 0.08)
                Spacer()
                Text(card.rank.shortLabel)
                    .font(.system(size: size * 0.24, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: .black, radius: 1.5)
                    .padding(.bottom, size * 0.065)
            }
            Circle()
                .strokeBorder(isHinted ? GanjifaDesignTokens.accentGoldBright : color.opacity(0.90), lineWidth: isHinted ? 2.8 : 1.6)
        }
        .frame(width: size, height: size)
        .opacity(isDimmed ? 0.42 : 1.0)
        .shadow(color: isHinted ? GanjifaDesignTokens.accentGold.opacity(0.55) : .black.opacity(0.28), radius: isHinted ? 5 : 2.5, x: 0, y: 1.5)
    }

    private func playHumanCard(_ card: GanjifaCard, seat: Int) {
        guard hands.indices.contains(seat), currentTurnSeat == seat && !isAITurn && !solved && !isLost else { return }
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
        turnSequence += 1
        hands[seat].removeAll { $0.id == card.id }
        playedIDs.insert(card.id)
        currentTrick.append((seat: seat, card: card))
        if settings.playMode == .p2pNearby {
            p2p.send(GanjifaP2PMessage(kind: .playCard, seat: seat, cardID: card.id, sequence: turnSequence))
        }
        advanceAfterPlay()
    }

    private func handleP2PMessage(_ msg: GanjifaP2PMessage, senderPeerName: String, senderSeat: Int?) {
        guard msg.protocolVersion == 2 else { return }
        if msg.kind == .snapshotRequest, p2p.isHosting {
            guard let senderSeat, senderSeat > 0, msg.seat == senderSeat else { return }
            sendMatchStart(to: senderPeerName)
            return
        }
        guard msg.kind == .playCard else { return }
        if p2p.isHosting {
            guard senderSeat == msg.seat else { return }
        } else {
            guard senderSeat == 0 else { return }
        }
        guard let cid = msg.cardID,
              let sequence = msg.sequence,
              hands.indices.contains(msg.seat),
              let card = hands[msg.seat].first(where: { $0.id == cid }),
              !playedIDs.contains(cid),
              currentTurnSeat == msg.seat,
              sequence == turnSequence + 1,
              !solved, !isLost else {
            if p2p.isHosting, let senderSeat, senderSeat > 0 {
                sendMatchStart(to: senderPeerName)
            } else if !p2p.isHosting {
                p2p.send(GanjifaP2PMessage(kind: .snapshotRequest, seat: p2p.localSeatIndex))
            }
            return
        }
        let legal = HukmCommandEngine.legalCards(in: hands[msg.seat], ledSuit: ledSuit)
        guard !settings.strictRevokeGuard || legal.contains(where: { $0.id == cid }) else {
            if p2p.isHosting {
                sendMatchStart(to: senderPeerName)
            } else {
                p2p.send(GanjifaP2PMessage(kind: .snapshotRequest, seat: p2p.localSeatIndex))
            }
            return
        }
        turnSequence = sequence
        hands[msg.seat].removeAll { $0.id == cid }
        playedIDs.insert(cid)
        currentTrick.append((seat: msg.seat, card: card))
        status = "Seat \(msg.seat + 1) played \(card.suit.name) \(card.rank.shortLabel)."
        if p2p.isHosting {
            p2p.send(GanjifaP2PMessage(kind: .playCard, seat: msg.seat, cardID: cid, sequence: sequence))
        }
        advanceAfterPlay()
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
                    turnSequence += 1
                    hands[s].removeAll { $0.id == pick.id }
                    playedIDs.insert(pick.id)
                    currentTrick.append((seat: s, card: pick))
                    if settings.playMode == .p2pNearby {
                        p2p.send(GanjifaP2PMessage(kind: .playCard, seat: s, cardID: pick.id, sequence: turnSequence))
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
        let sweptIDs = hands.flatMap { $0 }.map(\.id)
        playedIDs.formUnion(sweptIDs)
        turnSequence = UInt64(playedIDs.count)
        trickWins[seat] += hands[seat].count
        hands = Array(repeating: [], count: spec.seatCount)
        finishRound()
        if settings.playMode == .p2pNearby && p2p.isHosting {
            sendMatchStart()
        }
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
        if won { solved = true } else { isLost = true }
        if !hasRecorded {
            hasRecorded = true
            let s = elapsedNow()
            frozenSecs = s
            onComplete?(won, s)
        }
        if tied {
            status = "Round tied (\(playerTotal)–\(bestOpponent) tricks). Win strictly by outscoring opponents."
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

public struct GanjifaSettingsSheet: View {
    public let entry: IndianCardGameEntry
    @Binding public var settings: GanjifaGameSettings
    @Environment(\.dismiss) private var dismiss

    public var body: some View {
        NavigationStack {
            Form {
                Section("Multiplayer & Table Mode") {
                    Picker("Play Mode", selection: $settings.playMode) {
                        ForEach(GanjifaPlayMode.allCases) { m in Text(m.rawValue).tag(m) }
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
                    Menu {
                        Picker("Round Length", selection: $settings.roundLength) {
                            ForEach(GanjifaRoundLength.allCases) { r in Text(r.rawValue).tag(r) }
                        }
                    } label: {
                        HStack {
                            Text("Round Length").foregroundStyle(.primary)
                            Spacer()
                            HStack(spacing: 5) {
                                Image(systemName: "rectangle.stack.fill")
                                Text(settings.roundLength.rawValue)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)
                                Image(systemName: "chevron.up.chevron.down")
                                    .font(.caption2.weight(.bold))
                            }
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(GanjifaDesignTokens.accentBrandLight)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(GanjifaDesignTokens.accentBrandLight.opacity(0.12), in: Capsule())
                            .overlay(Capsule().strokeBorder(GanjifaDesignTokens.accentBrandLight.opacity(0.32), lineWidth: 1))
                        }
                    }

                    Menu {
                        Picker("Day / Night Lead", selection: $settings.dayNightMode) {
                            ForEach(GanjifaDayNightMode.allCases) { d in Text(d.rawValue).tag(d) }
                        }
                    } label: {
                        HStack {
                            Text("Day / Night Lead").foregroundStyle(.primary)
                            Spacer()
                            HStack(spacing: 5) {
                                Image(systemName: "sun.max.fill")
                                Text(settings.dayNightMode.rawValue)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)
                                Image(systemName: "chevron.up.chevron.down")
                                    .font(.caption2.weight(.bold))
                            }
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(GanjifaDesignTokens.accentBrandLight)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(GanjifaDesignTokens.accentBrandLight.opacity(0.12), in: Capsule())
                            .overlay(Capsule().strokeBorder(GanjifaDesignTokens.accentBrandLight.opacity(0.32), lineWidth: 1))
                        }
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

public struct GanjifaP2PLobbySheet: View {
    @ObservedObject public var p2p: GanjifaP2PService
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
                        }
                        .buttonStyle(GanjifaPrimaryButtonStyle())
                        .disabled(p2p.isHosting || p2p.isBrowsing || !p2p.connectedPeers.isEmpty)
                        Button(p2p.isBrowsing ? "Browsing..." : "Join Nearby") {
                            p2p.startBrowsing()
                        }
                        .buttonStyle(GanjifaSecondaryButtonStyle())
                        .disabled(p2p.isHosting || p2p.isBrowsing || !p2p.connectedPeers.isEmpty)
                    }
                    if p2p.isHosting || !p2p.connectedPeers.isEmpty {
                        Button("Deal Synced Round") {
                            let seed = UInt64.random(in: 2...UInt64.max)
                            p2p.send(GanjifaP2PMessage(kind: .resetRound, seat: 0, seed: seed))
                            onSyncSeed(seed)
                            dismiss()
                        }
                        .buttonStyle(GanjifaPrimaryButtonStyle(tint: GanjifaDesignTokens.accentGold))
                        .disabled(!p2p.isHosting)
                    }
                }

                if !p2p.discoveredHosts.isEmpty {
                    Section("Nearby Hosts") {
                        ForEach(p2p.discoveredHosts, id: \.self) { host in
                            Button("Join \(host)") {
                                p2p.joinHost(named: host)
                            }
                            .disabled(p2p.isHosting || !p2p.connectedPeers.isEmpty)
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
                    .disabled(!p2p.isHosting && !p2p.isBrowsing && p2p.connectedPeers.isEmpty)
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
