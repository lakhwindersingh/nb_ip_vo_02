import SwiftUI
import IndianCardKit

public struct ChakraPatraCatalogArtwork: View {
    public let entry: IndianCardGameEntry
    public let size: CGFloat

    public init(entry: IndianCardGameEntry, size: CGFloat) {
        self.entry = entry
        self.size = size
    }

    private var symbolName: String {
        switch entry.mechanic {
        case .courtPiece: "crown.fill"
        case .mendikot: "hand.raised.fingers.spread.fill"
        case .teenPatti: "suit.spade.fill"
        case .indianRummy: "rectangle.stack.fill"
        case .ganjifaTrickTaking: "circle.hexagongrid.fill"
        }
    }

    public var body: some View {
        Group {
            if entry.mechanic == .ganjifaTrickTaking {
                Image("Game_\(entry.id)")
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    Circle()
                        .fill(RadialGradient(colors: [ChakraPatraDesignTokens.accentGoldBright.opacity(0.65), Color(red: 0.08, green: 0.11, blue: 0.18)], center: .center, startRadius: 2, endRadius: size * 0.58))
                    Circle().strokeBorder(ChakraPatraDesignTokens.accentGold.opacity(0.95), lineWidth: max(1.5, size * 0.045)).padding(size * 0.08)
                    Circle().strokeBorder(ChakraPatraDesignTokens.accentGoldBright.opacity(0.75), lineWidth: max(1, size * 0.018)).padding(size * 0.17)
                    Image(systemName: symbolName)
                        .font(.system(size: size * 0.38, weight: .semibold))
                        .foregroundStyle(ChakraPatraDesignTokens.accentGoldBright)
                        .shadow(color: .black.opacity(0.6), radius: 3, y: 2)
                }
                .background(Color(red: 0.04, green: 0.06, blue: 0.10))
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: size * 0.18, style: .continuous).strokeBorder(ChakraPatraDesignTokens.accentGold.opacity(0.48), lineWidth: 1))
        .accessibilityHidden(true)
    }
}

public struct ChakraPatraStandardCardFaceView: View {
    public let card: ChakraPatraStandardCard
    public let size: CGFloat
    public let isFaceUp: Bool
    public let isSelected: Bool
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @AppStorage("chakrapatra_board_theme") private var themeRaw: String = ChakraPatraBoardTheme.marble.rawValue

    public init(card: ChakraPatraStandardCard, size: CGFloat, isFaceUp: Bool = true, isSelected: Bool = false) {
        self.card = card
        self.size = size
        self.isFaceUp = isFaceUp
        self.isSelected = isSelected
    }

    private var ink: Color { card.suit.isRed ? Color(red: 0.62, green: 0.13, blue: 0.16) : Color(red: 0.10, green: 0.14, blue: 0.24) }
    private var activeTheme: ChakraPatraBoardTheme { ChakraPatraBoardTheme(rawValue: themeRaw) ?? .marble }
    private var facePaperColor: Color {
        switch activeTheme {
        case .marble: Color(red: 0.97, green: 0.95, blue: 0.89)
        case .sandalwood: Color(red: 0.97, green: 0.92, blue: 0.82)
        case .jade: Color(red: 0.92, green: 0.96, blue: 0.91)
        }
    }
    private var inlayColor: Color {
        activeTheme.inlayLineColor(isDark: colorScheme == .dark, highContrast: colorSchemeContrast == .increased)
    }
    private var cardShape: RoundedRectangle { RoundedRectangle(cornerRadius: size * 0.13, style: .continuous) }
    private var borderColor: Color {
        if isSelected { return ChakraPatraDesignTokens.accentGoldBright }
        if !isFaceUp { return inlayColor }
        return colorSchemeContrast == .increased ? ink : inlayColor
    }

    private func cornerIndex(upsideDown: Bool) -> some View {
        VStack(spacing: 0) {
            Text(card.rankLabel)
                .font(.system(size: size * 0.16, weight: .bold, design: .serif))
            Text(card.suit.symbol)
                .font(.system(size: size * 0.12, weight: .semibold))
        }
        .rotationEffect(.degrees(upsideDown ? 180 : 0))
    }

    private var pipPositions: [CGPoint] {
        let left: CGFloat = 0.32
        let right: CGFloat = 0.68
        let top: CGFloat = 0.12
        let upper: CGFloat = 0.31
        let middle: CGFloat = 0.50
        let lower: CGFloat = 0.69
        let bottom: CGFloat = 0.88
        let center = CGPoint(x: 0.5, y: middle)
        return switch card.rank {
        case 2: [CGPoint(x: 0.5, y: 0.22), CGPoint(x: 0.5, y: 0.78)]
        case 3: [CGPoint(x: 0.5, y: 0.18), center, CGPoint(x: 0.5, y: 0.82)]
        case 4: [CGPoint(x: left, y: 0.22), CGPoint(x: right, y: 0.22), CGPoint(x: left, y: 0.78), CGPoint(x: right, y: 0.78)]
        case 5: [CGPoint(x: left, y: 0.22), CGPoint(x: right, y: 0.22), center, CGPoint(x: left, y: 0.78), CGPoint(x: right, y: 0.78)]
        case 6: [CGPoint(x: left, y: 0.18), CGPoint(x: right, y: 0.18), CGPoint(x: left, y: middle), CGPoint(x: right, y: middle), CGPoint(x: left, y: 0.82), CGPoint(x: right, y: 0.82)]
        case 7: [CGPoint(x: left, y: 0.18), CGPoint(x: right, y: 0.18), CGPoint(x: left, y: middle), CGPoint(x: right, y: middle), CGPoint(x: 0.5, y: 0.34), CGPoint(x: left, y: 0.82), CGPoint(x: right, y: 0.82)]
        case 8: [CGPoint(x: left, y: top), CGPoint(x: right, y: top), CGPoint(x: left, y: upper), CGPoint(x: right, y: upper), CGPoint(x: left, y: lower), CGPoint(x: right, y: lower), CGPoint(x: left, y: bottom), CGPoint(x: right, y: bottom)]
        case 9: [CGPoint(x: left, y: 0.16), CGPoint(x: right, y: 0.16), CGPoint(x: left, y: middle), CGPoint(x: right, y: middle), CGPoint(x: 0.5, y: 0.34), CGPoint(x: 0.5, y: 0.66), CGPoint(x: left, y: 0.84), CGPoint(x: right, y: 0.84), center]
        case 10: [CGPoint(x: left, y: top), CGPoint(x: right, y: top), CGPoint(x: left, y: upper), CGPoint(x: right, y: upper), CGPoint(x: left, y: middle), CGPoint(x: right, y: middle), CGPoint(x: left, y: lower), CGPoint(x: right, y: lower), CGPoint(x: left, y: bottom), CGPoint(x: right, y: bottom)]
        default: []
        }
    }

    @ViewBuilder
    private var centerArtwork: some View {
        if (2...10).contains(card.rank) {
            GeometryReader { geometry in
                ZStack {
                    RoundedRectangle(cornerRadius: size * 0.15, style: .continuous)
                        .fill(ink.opacity(colorSchemeContrast == .increased ? 0.08 : 0.035))
                    RoundedRectangle(cornerRadius: size * 0.15, style: .continuous)
                        .strokeBorder(ChakraPatraDesignTokens.accentGold.opacity(0.74), lineWidth: max(0.8, size * 0.012))
                        .padding(size * 0.025)
                    RoundedRectangle(cornerRadius: size * 0.13, style: .continuous)
                        .strokeBorder(ink.opacity(0.32), style: StrokeStyle(lineWidth: max(0.7, size * 0.009), dash: [max(1, size * 0.025), max(1, size * 0.02)]))
                        .padding(size * 0.065)
                    ForEach(Array(pipPositions.enumerated()), id: \.offset) { _, point in
                        Text(card.suit.symbol)
                            .font(.system(size: max(7, min(size * 0.13, 12)), weight: .semibold, design: .serif))
                            .position(x: geometry.size.width * point.x, y: geometry.size.height * point.y)
                    }
                }
            }
            .frame(width: size * 0.57, height: size * 0.76)
        } else {
            let emblem = switch card.rank {
            case 11: "shield.fill"
            case 12: "sparkles"
            case 13: "crown.fill"
            case 14: "sun.max.fill"
            default: "star.fill"
            }
            ZStack {
                Circle().fill(ink.opacity(colorSchemeContrast == .increased ? 0.10 : 0.045))
                Circle()
                    .strokeBorder(ChakraPatraDesignTokens.accentGold.opacity(0.88), lineWidth: max(1, size * 0.018))
                    .padding(size * 0.035)
                Circle()
                    .strokeBorder(ink.opacity(0.38), style: StrokeStyle(lineWidth: max(0.8, size * 0.012), dash: [max(1, size * 0.035), max(1, size * 0.022)]))
                    .padding(size * 0.10)
                VStack(spacing: size * 0.025) {
                    Image(systemName: emblem)
                        .font(.system(size: size * 0.16, weight: .medium))
                        .foregroundStyle(ChakraPatraDesignTokens.accentGold)
                    Text(card.isJoker ? card.suit.symbol : (card.rank == 14 ? card.suit.symbol : card.rankLabel))
                        .font(.system(size: size * 0.26, weight: .bold, design: .serif))
                        .minimumScaleFactor(0.65)
                }
            }
            .frame(width: size * 0.56, height: size * 0.64)
        }
    }

    public var body: some View {
        ZStack {
            cardShape.fill(isFaceUp ? facePaperColor : Color(red: 0.07, green: 0.10, blue: 0.16))
            if isFaceUp {
                VStack(spacing: 0) {
                    HStack(alignment: .top, spacing: 1) {
                        cornerIndex(upsideDown: false)
                        Spacer(minLength: 0)
                        Image(systemName: "sparkle")
                            .font(.system(size: size * 0.085, weight: .medium))
                            .foregroundStyle(ChakraPatraDesignTokens.accentGold)
                            .padding(.top, size * 0.025)
                    }
                    Spacer(minLength: 2)
                    centerArtwork
                    Spacer(minLength: 2)
                    HStack(alignment: .bottom, spacing: 1) {
                        Image(systemName: "sparkle")
                            .font(.system(size: size * 0.085, weight: .medium))
                            .foregroundStyle(ChakraPatraDesignTokens.accentGold)
                            .padding(.bottom, size * 0.025)
                        Spacer(minLength: 0)
                        cornerIndex(upsideDown: true)
                    }
                }
                .foregroundStyle(ink)
                .padding(size * 0.105)
                .overlay {
                    RoundedRectangle(cornerRadius: size * 0.10, style: .continuous)
                        .strokeBorder(inlayColor.opacity(colorSchemeContrast == .increased ? 0.95 : 0.58), lineWidth: max(0.8, size * 0.012))
                        .padding(size * 0.045)
                        .allowsHitTesting(false)
                }
            } else {
                VStack(spacing: size * 0.08) {
                    Image(systemName: "sparkle")
                        .font(.system(size: size * 0.09, weight: .medium))
                    ZStack {
                        Circle().strokeBorder(inlayColor.opacity(0.92), lineWidth: max(1, size * 0.018))
                        Circle().strokeBorder(ChakraPatraDesignTokens.accentGold.opacity(0.78), lineWidth: max(0.8, size * 0.012)).padding(size * 0.08)
                        Image(systemName: "circle.hexagongrid.fill")
                            .font(.system(size: size * 0.30, weight: .medium))
                    }
                    .frame(width: size * 0.58, height: size * 0.58)
                    Image(systemName: "sparkle")
                        .font(.system(size: size * 0.09, weight: .medium))
                }
                .foregroundStyle(inlayColor)
                .overlay {
                    RoundedRectangle(cornerRadius: size * 0.10, style: .continuous)
                        .strokeBorder(inlayColor.opacity(0.88), lineWidth: max(1, size * 0.018))
                        .padding(size * 0.065)
                        .allowsHitTesting(false)
                }
            }
        }
        .overlay(cardShape.strokeBorder(borderColor, lineWidth: isSelected ? 3 : (colorSchemeContrast == .increased ? 2 : 1.2)))
        .shadow(color: .black.opacity(colorScheme == .dark ? 0.35 : 0.18), radius: 3, y: 2)
        .frame(width: size, height: size * 1.32)
        .accessibilityHidden(true)
    }
}

public struct ModernIndianCardGameView: View {
    public let entry: IndianCardGameEntry
    public let level: DifficultyLevel
    public let onComplete: ((DifficultyLevel, Bool, Int) -> Void)?

    public init(entry: IndianCardGameEntry, level: DifficultyLevel, onComplete: ((DifficultyLevel, Bool, Int) -> Void)? = nil) {
        self.entry = entry
        self.level = level
        self.onComplete = onComplete
    }

    @ViewBuilder
    public var body: some View {
        switch entry.mechanic {
        case .courtPiece, .mendikot:
            ModernTrickGameView(entry: entry, level: level, onComplete: onComplete)
        case .teenPatti:
            TeenPattiGameView(entry: entry, level: level, onComplete: onComplete)
        case .indianRummy:
            IndianRummyGameView(entry: entry, level: level, onComplete: onComplete)
        case .ganjifaTrickTaking:
            ContentUnavailableView("Ganjifa Table", systemImage: "circle.hexagongrid.fill", description: Text("This game uses the circular Ganjifa table."))
        }
    }
}

private struct ModernTrickGameView: View {
    let entry: IndianCardGameEntry
    let level: DifficultyLevel
    let onComplete: ((DifficultyLevel, Bool, Int) -> Void)?

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var hands: [[ChakraPatraStandardCard]] = []
    @State private var currentTrick: [ChakraPatraTrickPlay] = []
    @State private var trickCounts = Array(repeating: 0, count: 4)
    @State private var tensByTeam = [0, 0]
    @State private var trumpSuit: ChakraPatraStandardSuit?
    @State private var trumpIndicatorCard: ChakraPatraStandardCard?
    @State private var isChoosingTrump = false
    @State private var currentTurnSeat = 0
    @State private var isAITurn = false
    @State private var isFinished = false
    @State private var isLost = false
    @State private var hasRecorded = false
    @State private var hintsUsed = 0
    @State private var hintedCardID: String?
    @State private var status = ""
    @State private var startedAt = Date()
    @State private var turnTask: Task<Void, Never>?

    private var isMendikot: Bool { entry.mechanic == .mendikot }
    private var cardSize: CGFloat { horizontalSizeClass == .regular ? 78 : 62 }
    private var activeHand: [ChakraPatraStandardCard] { hands.first ?? [] }
    private var visibleHand: [ChakraPatraStandardCard] {
        isChoosingTrump ? Array(activeHand.prefix(5)) : activeHand
    }
    private var ledSuit: ChakraPatraStandardSuit? { currentTrick.first?.card.suit }
    private var legalHumanCards: [ChakraPatraStandardCard] {
        ChakraPatraTrickEngine.legalCards(in: activeHand, ledSuit: ledSuit)
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.name).font(.headline.weight(.bold))
                    Text(level.displayName + " • Practice deal")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                TimelineView(.periodic(from: startedAt, by: 1)) { context in
                    let seconds = max(0, Int(context.date.timeIntervalSince(startedAt)))
                    Text("\(seconds)s")
                        .font(.caption.monospacedDigit().weight(.semibold))
                        .accessibilityLabel("Elapsed time \(seconds) seconds")
                }
            }
            .padding(.horizontal, 12)

            if isChoosingTrump {
                VStack(spacing: 6) {
                    Text("Choose trump from your first five cards")
                        .font(.subheadline.weight(.semibold))
                    HStack(spacing: 8) {
                        ForEach(ChakraPatraStandardDeck.suits, id: \.self) { suit in
                            Button {
                                chooseTrump(suit)
                            } label: {
                                HStack(spacing: 5) {
                                    Text(suit.symbol).font(.headline)
                                    Text(suit.rawValue.capitalized).font(.caption.weight(.semibold))
                                }
                            }
                            .buttonStyle(ChakraPatraSecondaryButtonStyle(isActive: trumpSuit == suit))
                            .accessibilityLabel("Choose \(suit.rawValue) as trump")
                        }
                    }
                    .padding(.horizontal, 8)
                }
            }

            HStack(spacing: 8) {
                statPill("You + Seat 3", value: "\(trickCounts[0] + trickCounts[2]) tricks")
                statPill("Seats 2 + 4", value: "\(trickCounts[1] + trickCounts[3]) tricks")
                if let trumpSuit {
                    let trumpTitle = isMendikot ? "Open Trump • \(trumpIndicatorCard?.rankLabel ?? "Card")" : "Trump"
                    statPill(trumpTitle, value: "\(trumpSuit.symbol) \(trumpSuit.rawValue.capitalized)")
                }
            }
            .padding(.horizontal, 10)

            VStack(spacing: 12) {
                seatStatus(2)
                HStack(alignment: .center) {
                    seatStatus(1)
                    Spacer(minLength: 2)
                    trickCards
                    Spacer(minLength: 2)
                    seatStatus(3)
                }
                seatStatus(0)
            }
            .padding(12)
            .frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
            .frame(height: 228)
            .chakrapatra3DBoard()
            .padding(.horizontal, 8)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Your Hand • \(activeHand.count) cards")
                        .font(.caption.weight(.bold))
                    Spacer()
                    if let ledSuit, !currentTrick.isEmpty {
                        Text("Follow \(ledSuit.symbol) \(ledSuit.rawValue)")
                            .font(.caption2.weight(.semibold)).foregroundStyle(.secondary)
                    }
                }
                ScrollView(.horizontal, showsIndicators: true) {
                    HStack(alignment: .top, spacing: 7) {
                        ForEach(visibleHand) { card in
                            let legal = isChoosingTrump || legalHumanCards.contains(where: { $0.id == card.id })
                            if isChoosingTrump {
                                ChakraPatraStandardCardFaceView(card: card, size: cardSize)
                                    .accessibilityElement(children: .ignore)
                                    .accessibilityLabel(card.displayName)
                                    .accessibilityHint("Choose a trump suit above using your first five cards")
                            } else {
                                Button {
                                    playHumanCard(card)
                                } label: {
                                    ChakraPatraStandardCardFaceView(card: card, size: cardSize, isSelected: hintedCardID == card.id)
                                }
                                .buttonStyle(.plain)
                                .disabled(!legal || currentTurnSeat != 0 || isAITurn || isFinished || isLost)
                                .accessibilityLabel(card.displayName)
                                .accessibilityValue("\(legal ? "Legal to play" : "Must follow suit")\(hintedCardID == card.id ? ", coach suggestion" : "")")
                                .accessibilityHint("Play this card")
                            }
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                }
                .frame(minHeight: cardSize * 1.32 + 8)
            }
            .padding(.horizontal, 8)

            Text(status)
                .font(.footnote.weight(.medium))
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 40)
                .padding(.horizontal, 12)
                .chakrapatra3DBoard()
                .padding(.horizontal, 10)

            HStack(spacing: 8) {
                Button("New Deal") { resetGame() }
                    .buttonStyle(ChakraPatraSecondaryButtonStyle())
                Button("Hint (\(max(0, 5 - hintsUsed)))") { applyHint() }
                    .buttonStyle(ChakraPatraSecondaryButtonStyle())
                    .disabled(isChoosingTrump || currentTurnSeat != 0 || isAITurn || isFinished || isLost || hintsUsed >= 5)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            Spacer(minLength: 0)
        }
        .padding(.top, 8)
        .onAppear(perform: resetGame)
        .onDisappear { turnTask?.cancel() }
    }

    private var elapsedSeconds: Int { max(0, Int(Date().timeIntervalSince(startedAt))) }

    private var trickCards: some View {
        HStack(spacing: 3) {
            ForEach(currentTrick, id: \.seat) { play in
                VStack(spacing: 1) {
                    ChakraPatraStandardCardFaceView(card: play.card, size: min(cardSize * 0.82, 60))
                    Text(play.seat == 0 ? "You" : "S\(play.seat + 1)")
                        .font(.system(size: 9, weight: .semibold))
                        .lineLimit(1)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Seat \(play.seat + 1) played \(play.card.displayName)")
            }
        }
    }

    private func statPill(_ title: String, value: String) -> some View {
        VStack(spacing: 1) {
            Text(title).font(.system(size: 9, weight: .semibold)).foregroundStyle(.secondary)
            Text(value).font(.system(.caption2, design: .rounded).weight(.bold)).lineLimit(1).minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, minHeight: 39)
        .padding(.horizontal, 4)
        .background(ChakraPatraDesignTokens.accentGold.opacity(0.10), in: RoundedRectangle(cornerRadius: 9))
        .accessibilityElement(children: .combine)
    }

    private func seatStatus(_ seat: Int) -> some View {
        let name = seat == 0 ? "You" : "Seat \(seat + 1)"
        let count = hands.indices.contains(seat) ? hands[seat].count : 0
        return VStack(spacing: 2) {
            Image(systemName: seat == 0 ? "person.fill" : "person.crop.circle.fill")
                .font(.caption)
                .foregroundStyle(currentTurnSeat == seat && !isFinished ? ChakraPatraDesignTokens.accentGold : .secondary)
            Text(name).font(.system(size: 10, weight: .semibold))
            Text(seat == 0 ? "\(count) cards" : "\(count) cards • \(trickCounts.indices.contains(seat) ? trickCounts[seat] : 0) tricks")
                .font(.system(size: 9)).foregroundStyle(.secondary).lineLimit(1)
        }
        .frame(minWidth: 68, minHeight: 44)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(name), \(count) cards, \(trickCounts.indices.contains(seat) ? trickCounts[seat] : 0) tricks")
    }

    private func resetGame() {
        turnTask?.cancel()
        let seed = UInt64.random(in: 1...UInt64.max)
        guard let deal = ChakraPatraTrickEngine.partnershipDeal(seed: seed, revealedTrumpIndicator: isMendikot) else { return }
        hands = deal.hands
        currentTrick = []
        trickCounts = Array(repeating: 0, count: 4)
        tensByTeam = [0, 0]
        trumpIndicatorCard = deal.trumpIndicatorCard
        trumpSuit = deal.trumpIndicatorCard?.suit
        isChoosingTrump = entry.mechanic == .courtPiece
        currentTurnSeat = 0
        isAITurn = false
        isFinished = false
        isLost = false
        hasRecorded = false
        hintsUsed = 0
        hintedCardID = nil
        startedAt = Date()
        status = isChoosingTrump ? "Your first five cards are ready. Choose a trump suit." : "Trump is \(trumpSuit?.rawValue.capitalized ?? "set"). You lead the first trick."
    }

    private func chooseTrump(_ suit: ChakraPatraStandardSuit) {
        guard isChoosingTrump else { return }
        trumpSuit = suit
        isChoosingTrump = false
        status = "\(suit.rawValue.capitalized) is trump. You lead."
    }

    private func playHumanCard(_ card: ChakraPatraStandardCard) {
        guard !isChoosingTrump, !isAITurn, !isFinished, !isLost, currentTurnSeat == 0,
              legalHumanCards.contains(where: { $0.id == card.id }) else { return }
        play(card, from: 0)
    }

    private func play(_ card: ChakraPatraStandardCard, from seat: Int) {
        hands[seat].removeAll { $0.id == card.id }
        currentTrick.append(ChakraPatraTrickPlay(seat: seat, card: card))
        hintedCardID = nil
        status = "\(seat == 0 ? "You" : "Seat \(seat + 1)") played \(card.displayName)."
        if currentTrick.count == 4 {
            resolveTrick()
            return
        }
        currentTurnSeat = (seat + 1) % 4
        if currentTurnSeat != 0 && !isAITurn { runAITurn() }
    }

    private func runAITurn() {
        guard currentTurnSeat != 0, !isFinished, !isLost else { return }
        isAITurn = true
        turnTask?.cancel()
        turnTask = Task { @MainActor in
            while currentTurnSeat != 0 && !isFinished && !isLost {
                try? await Task.sleep(nanoseconds: 360_000_000)
                guard !Task.isCancelled else { return }
                let seat = currentTurnSeat
                let legal = ChakraPatraTrickEngine.legalCards(in: hands[seat], ledSuit: ledSuit)
                guard let card = preferredPlay(from: legal) else { break }
                play(card, from: seat)
            }
            isAITurn = false
        }
    }

    private func preferredPlay(from legal: [ChakraPatraStandardCard]) -> ChakraPatraStandardCard? {
        guard !legal.isEmpty else { return nil }
        if currentTrick.isEmpty {
            return level == .beginner ? legal.min { $0.rank < $1.rank } : legal.max { $0.rank < $1.rank }
        }
        guard let current = ChakraPatraTrickEngine.winningPlay(in: currentTrick, trumpSuit: trumpSuit) else {
            return legal.min { $0.rank < $1.rank }
        }
        let winning = legal.filter { card in
            return ChakraPatraTrickEngine.winningPlay(in: currentTrick + [ChakraPatraTrickPlay(seat: currentTurnSeat, card: card)], trumpSuit: trumpSuit)?.seat == currentTurnSeat
                && current.seat % 2 != currentTurnSeat % 2
        }
        return winning.min { $0.rank < $1.rank } ?? legal.min { $0.rank < $1.rank }
    }

    private func resolveTrick() {
        guard let winner = ChakraPatraTrickEngine.winningPlay(in: currentTrick, trumpSuit: trumpSuit) else { return }
        trickCounts[winner.seat] += 1
        let team = winner.seat % 2
        if isMendikot {
            tensByTeam[team] += currentTrick.filter { $0.card.rank == 10 }.count
        }
        currentTrick = []
        currentTurnSeat = winner.seat
        status = "\(winner.seat == 0 ? "You" : "Seat \(winner.seat + 1)") won the trick."
        if trickCounts.reduce(0, +) == 13 {
            finishDeal()
        } else if currentTurnSeat != 0 && !isAITurn {
            runAITurn()
        }
    }

    private func finishDeal() {
        let winner: Int?
        if isMendikot {
            winner = ChakraPatraTrickEngine.mendikotDealWinner(
                tensByTeam: tensByTeam,
                tricksByTeam: [trickCounts[0] + trickCounts[2], trickCounts[1] + trickCounts[3]]
            )
        } else {
            winner = ChakraPatraTrickEngine.courtPieceDealWinner(trickCounts: trickCounts)
        }
        isFinished = true
        isAITurn = false
        let won = winner == 0
        isLost = !won
        if !hasRecorded {
            hasRecorded = true
            onComplete?(level, won, elapsedSeconds)
        }
        if let winner {
            status = "\(winner == 0 ? "Your team" : "The opposing team") won the deal. \(isMendikot ? "Tens: \(tensByTeam[0])–\(tensByTeam[1])." : "Tricks: \(trickCounts[0] + trickCounts[2])–\(trickCounts[1] + trickCounts[3]).")"
        } else {
            status = "The deal is tied. Start a new deal to play again."
        }
    }

    private func applyHint() {
        guard hintsUsed < 5, currentTurnSeat == 0, !isAITurn, !isFinished, !isLost,
              let card = preferredPlay(from: legalHumanCards) else { return }
        hintsUsed += 1
        if hintsUsed == 5 {
            isLost = true
            status = "Game over — 5 of 5 hints used. Loss recorded."
            if !hasRecorded {
                hasRecorded = true
                onComplete?(level, false, elapsedSeconds)
            }
        } else {
            hintedCardID = card.id
            status = "Coach suggestion: play \(card.displayName)."
        }
    }
}

private struct TeenPattiGameView: View {
    let entry: IndianCardGameEntry
    let level: DifficultyLevel
    let onComplete: ((DifficultyLevel, Bool, Int) -> Void)?

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var hands: [[ChakraPatraStandardCard]] = []
    @State private var activeSeats = Array(repeating: true, count: 4)
    @State private var seenSeats = Array(repeating: false, count: 4)
    @State private var actedSeats: Set<Int> = []
    @State private var contributions = Array(repeating: 1, count: 4)
    @State private var currentSeat = 0
    @State private var bettingRound = 0
    @State private var practicePot = 4
    @State private var isAITurn = false
    @State private var isFinished = false
    @State private var hasRecorded = false
    @State private var startedAt = Date()
    @State private var status = ""
    @State private var turnTask: Task<Void, Never>?

    private var cardSize: CGFloat { horizontalSizeClass == .regular ? 80 : 64 }
    private var activeCount: Int { activeSeats.filter { $0 }.count }

    var body: some View {
        VStack(spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.name).font(.headline.weight(.bold))
                    Text("\(level.displayName) • Practice points only")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Text("Pot \(practicePot)")
                    .font(.caption.monospacedDigit().weight(.bold))
                    .accessibilityLabel("Practice point pot \(practicePot), no cash value")
            }
            .padding(.horizontal, 12)

            HStack(spacing: 8) {
                ForEach(1..<4, id: \.self) { seat in
                    playerBadge(seat)
                }
            }
            .padding(.horizontal, 8)

            VStack(spacing: 12) {
                HStack(spacing: 14) {
                    playerCards(1, size: cardSize * 0.68)
                    playerCards(2, size: cardSize * 0.68)
                }
                playerCards(3, size: cardSize * 0.68)
                playerCards(0)
            }
            .frame(maxWidth: 620, minHeight: 225)
            .frame(maxWidth: .infinity)
            .padding(12)
            .chakrapatra3DBoard()
            .padding(.horizontal, 10)

            Text(status)
                .font(.footnote.weight(.medium))
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 48)
                .padding(.horizontal, 12)
                .chakrapatra3DBoard()
                .padding(.horizontal, 10)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    if currentSeat == 0 && activeSeats[0] && !isFinished {
                        if !seenSeats[0] {
                            Button("Continue Blind") { continueHand(lookAtCards: false) }
                                .buttonStyle(ChakraPatraPrimaryButtonStyle())
                                .disabled(isAITurn)
                            Button("See & Continue") { continueHand(lookAtCards: true) }
                                .buttonStyle(ChakraPatraSecondaryButtonStyle(tint: ChakraPatraDesignTokens.accentGold))
                                .disabled(isAITurn)
                        } else {
                            Button("Continue Seen") { continueHand(lookAtCards: false) }
                                .buttonStyle(ChakraPatraPrimaryButtonStyle())
                                .disabled(isAITurn)
                        }
                        Button("Fold", role: .destructive) { fold(seat: 0) }
                            .buttonStyle(ChakraPatraSecondaryButtonStyle())
                            .disabled(isAITurn)
                        if activeCount == 2 {
                            Button("Showdown") { finishShowdown() }
                                .buttonStyle(ChakraPatraSecondaryButtonStyle(tint: ChakraPatraDesignTokens.accentGold))
                                .disabled(isAITurn)
                        }
                    }
                    Button("New Hand") { resetGame() }
                        .buttonStyle(ChakraPatraSecondaryButtonStyle())
                }
                .padding(.horizontal, 10)
            }

            Spacer(minLength: 0)
        }
        .padding(.top, 10)
        .onAppear(perform: resetGame)
        .onDisappear { turnTask?.cancel() }
    }

    private var elapsedSeconds: Int { max(0, Int(Date().timeIntervalSince(startedAt))) }

    private func playerBadge(_ seat: Int) -> some View {
        let folded = !activeSeats[seat]
        return VStack(spacing: 2) {
            Text(seat == 0 ? "You" : "Seat \(seat + 1)")
                .font(.caption.weight(.bold))
            Text(folded ? "Folded" : (seenSeats[seat] ? "Seen" : "Blind"))
                .font(.caption2).foregroundStyle(folded ? .secondary : ChakraPatraDesignTokens.accentBrandLight)
            Text("\(contributions[seat]) \(contributions[seat] == 1 ? "point" : "points")")
                .font(.system(size: 9, weight: .medium)).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 52)
        .padding(.horizontal, 4)
        .background(currentSeat == seat && !folded ? ChakraPatraDesignTokens.accentGold.opacity(0.13) : Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 10))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Seat \(seat + 1), \(folded ? "folded" : (seenSeats[seat] ? "seen" : "blind")), \(contributions[seat]) practice points")
    }

    private func playerCards(_ seat: Int, size: CGFloat? = nil) -> some View {
        let cardSize = size ?? self.cardSize
        let visibleCards = hands.indices.contains(seat) ? hands[seat] : []
        let accessibleCards: String
        if isFinished {
            accessibleCards = "Seat \(seat + 1) cards: " + visibleCards.map(\.displayName).joined(separator: ", ")
        } else if seat == 0 && seenSeats[0] {
            accessibleCards = "Your cards: " + visibleCards.map(\.displayName).joined(separator: ", ")
        } else if seat == 0 {
            accessibleCards = "Your three cards are hidden until you choose See and Continue"
        } else {
            accessibleCards = "Seat \(seat + 1) has three hidden cards"
        }
        return VStack(spacing: 4) {
            Text(seat == 0 ? "You" : "Seat \(seat + 1)")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(currentSeat == seat && !isFinished ? ChakraPatraDesignTokens.accentGold : .secondary)
            HStack(spacing: 4) {
                ForEach(hands.indices.contains(seat) ? hands[seat] : [], id: \.id) { card in
                    ChakraPatraStandardCardFaceView(
                        card: card,
                        size: cardSize,
                        isFaceUp: isFinished || (seat == 0 && seenSeats[0])
                    )
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibleCards)
    }

    private func resetGame() {
        turnTask?.cancel()
        var rng = SeededRandomGenerator(seed: UInt64.random(in: 1...UInt64.max))
        var deck = ChakraPatraStandardDeck.make()
        deck.shuffle(using: &rng)
        var dealt = Array(repeating: [ChakraPatraStandardCard](), count: 4)
        for index in 0..<12 { dealt[index / 3].append(deck[index]) }
        hands = dealt
        activeSeats = Array(repeating: true, count: 4)
        seenSeats = Array(repeating: false, count: 4)
        actedSeats = []
        contributions = Array(repeating: 1, count: 4)
        currentSeat = 0
        bettingRound = 0
        practicePot = 4
        isAITurn = false
        isFinished = false
        hasRecorded = false
        startedAt = Date()
        status = "Your turn. Continue blind, see your cards, or fold. Practice points have no cash value."
    }

    private func continueHand(lookAtCards: Bool) {
        guard currentSeat == 0, activeSeats[0], !isFinished, !isAITurn else { return }
        if lookAtCards { seenSeats[0] = true }
        let amount = seenSeats[0] ? 2 : 1
        contributions[0] += amount
        practicePot += amount
        status = seenSeats[0] ? "You continued seen for \(amount) practice points." : "You continued blind for \(amount) practice point."
        finishTurn(seat: 0)
    }

    private func fold(seat: Int) {
        guard seat == currentSeat, activeSeats.indices.contains(seat), activeSeats[seat], !isFinished, !isAITurn || seat != 0 else { return }
        activeSeats[seat] = false
        status = seat == 0 ? "You folded. The remaining seats continue for practice points only." : "Seat \(seat + 1) folded."
        finishTurn(seat: seat)
    }

    private func finishTurn(seat: Int) {
        actedSeats.insert(seat)
        if activeCount <= 1 {
            finishShowdown()
            return
        }
        let nextUnacted = (1...4).map { (seat + $0) % 4 }.first { activeSeats[$0] && !actedSeats.contains($0) }
        if let nextUnacted {
            currentSeat = nextUnacted
        } else {
            bettingRound += 1
            if bettingRound >= 3 {
                finishShowdown()
                return
            }
            actedSeats.removeAll()
            currentSeat = (1...4).map { (seat + $0) % 4 }.first(where: { activeSeats[$0] }) ?? 0
        }
        if currentSeat != 0 && !isAITurn { runAITurn() }
    }

    private func runAITurn() {
        guard currentSeat != 0, activeSeats.indices.contains(currentSeat), activeSeats[currentSeat], !isFinished else { return }
        isAITurn = true
        turnTask?.cancel()
        turnTask = Task { @MainActor in
            while currentSeat != 0 && !isFinished {
                try? await Task.sleep(nanoseconds: 420_000_000)
                guard !Task.isCancelled, !isFinished else { return }
                if activeCount <= 2 {
                    finishShowdown()
                    break
                }
                let seat = currentSeat
                guard let handRank = TeenPattiEngine.rank(hands[seat]) else {
                    fold(seat: seat)
                    continue
                }
                if shouldAIFold(handRank) {
                    fold(seat: seat)
                } else {
                    let amount = handRank.category >= .sequence ? 2 : 1
                    if handRank.category >= .sequence { seenSeats[seat] = true }
                    contributions[seat] += amount
                    practicePot += amount
                    status = "Seat \(seat + 1) continued for \(amount) practice point\(amount == 1 ? "" : "s")."
                    finishTurn(seat: seat)
                }
            }
            isAITurn = false
        }
    }

    private func shouldAIFold(_ handRank: TeenPattiHandRank) -> Bool {
        guard handRank.category == .highCard else { return false }
        let highestCard = handRank.tieBreakers.first ?? 0
        return switch level {
        case .beginner: highestCard <= 8
        case .intermediate: highestCard <= 10
        case .expert: highestCard <= 11
        }
    }

    private func finishShowdown() {
        guard !isFinished else { return }
        isFinished = true
        isAITurn = false
        let ranked = activeSeats.indices.compactMap { seat -> (Int, TeenPattiHandRank)? in
            guard activeSeats[seat], let rank = TeenPattiEngine.rank(hands[seat]) else { return nil }
            return (seat, rank)
        }
        let bestRank = ranked.map(\.1).max()
        let winners = ranked.filter { $0.1 == bestRank }.map(\.0)
        let won = winners.contains(0)
        let resultText = winners.count > 1 ? "The best hand tied; the practice pot is shared." : "Seat \((winners.first ?? 0) + 1) wins with \(bestRank?.category.label ?? "a high card")."
        status = "\(resultText) Practice pot: \(practicePot) points (no cash value)."
        if !hasRecorded {
            hasRecorded = true
            onComplete?(level, won, elapsedSeconds)
        }
    }
}

private struct IndianRummyGameView: View {
    let entry: IndianCardGameEntry
    let level: DifficultyLevel
    let onComplete: ((DifficultyLevel, Bool, Int) -> Void)?

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var hands: [[ChakraPatraStandardCard]] = []
    @State private var stock: [ChakraPatraStandardCard] = []
    @State private var discardPile: [ChakraPatraStandardCard] = []
    @State private var indicatorCard: ChakraPatraStandardCard?
    @State private var wildRank = 14
    @State private var currentSeat = 0
    @State private var hasDrawn = false
    @State private var forbiddenDiscardID: String?
    @State private var selectedCardID: String?
    @State private var canDeclare = false
    @State private var isAITurn = false
    @State private var isFinished = false
    @State private var hasRecorded = false
    @State private var hintsUsed = 0
    @State private var startedAt = Date()
    @State private var status = ""
    @State private var turnTask: Task<Void, Never>?

    private var cardSize: CGFloat { horizontalSizeClass == .regular ? 76 : 58 }
    private var handColumns: [GridItem] {
        Array(repeating: GridItem(.fixed(cardSize), spacing: 5), count: horizontalSizeClass == .regular ? 8 : 5)
    }
    private var humanHand: [ChakraPatraStandardCard] { hands.first ?? [] }
    private var canDiscardSelection: Bool {
        hasDrawn && humanHand.count == 14 && selectedCardID != nil && selectedCardID != forbiddenDiscardID && !isAITurn && !isFinished
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.name).font(.headline.weight(.bold))
                        Text("\(level.displayName) • 13-card Paplu")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("Wild: \(rankLabel(wildRank)) • Stock: \(stock.count)")
                        .font(.caption.monospacedDigit().weight(.semibold))
                        .lineLimit(1).minimumScaleFactor(0.75)
                }
                .padding(.horizontal, 12)

                HStack(spacing: 7) {
                    ForEach(1..<4, id: \.self) { seat in
                        VStack(spacing: 2) {
                            Image(systemName: "person.crop.circle.fill")
                                .foregroundStyle(currentSeat == seat ? ChakraPatraDesignTokens.accentGold : .secondary)
                            Text("Seat \(seat + 1)").font(.caption2.weight(.semibold))
                            Text("\(hands.indices.contains(seat) ? hands[seat].count : 0) cards")
                                .font(.system(size: 9)).foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(currentSeat == seat ? ChakraPatraDesignTokens.accentGold.opacity(0.12) : Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 9))
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("Seat \(seat + 1), \(hands.indices.contains(seat) ? hands[seat].count : 0) cards")
                    }
                }
                .padding(.horizontal, 8)

                HStack(spacing: 12) {
                    VStack(spacing: 4) {
                        if let indicatorCard {
                            ChakraPatraStandardCardFaceView(card: indicatorCard, size: cardSize)
                        }
                        Text("Wild indicator").font(.caption2.weight(.semibold))
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(indicatorCard.map { "Wild indicator \($0.displayName); all \(rankLabel(wildRank)) cards and printed jokers are wild" } ?? "Wild indicator unavailable")

                    Button {
                        drawFromStock()
                    } label: {
                        VStack(spacing: 4) {
                            if let card = stock.last {
                                ChakraPatraStandardCardFaceView(card: card, size: cardSize, isFaceUp: false)
                            } else {
                                Image(systemName: "rectangle.stack.fill")
                                    .font(.system(size: cardSize * 0.56))
                                    .frame(width: cardSize, height: cardSize * 1.32)
                                    .background(ChakraPatraDesignTokens.accentGold.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
                            }
                            Text("Stock \(stock.count)").font(.caption2.weight(.semibold))
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(currentSeat != 0 || hasDrawn || canDeclare || isAITurn || isFinished || stock.isEmpty)
                    .accessibilityLabel("Draw from stock, \(stock.count) cards remaining")
                    .accessibilityHint("Draw one face-down card")

                    Button {
                        drawFromDiscard()
                    } label: {
                        VStack(spacing: 4) {
                            if let card = discardPile.last {
                                ChakraPatraStandardCardFaceView(card: card, size: cardSize, isSelected: selectedCardID == card.id)
                            } else {
                                Image(systemName: "rectangle.stack")
                                    .font(.system(size: cardSize * 0.56))
                                    .frame(width: cardSize, height: cardSize * 1.32)
                                    .background(ChakraPatraDesignTokens.accentGold.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
                            }
                            Text("Discard \(discardPile.count)").font(.caption2.weight(.semibold))
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(currentSeat != 0 || hasDrawn || canDeclare || isAITurn || isFinished || discardPile.isEmpty)
                    .accessibilityLabel(discardPile.last.map { "Draw discard pile, top card \($0.displayName)" } ?? "Discard pile empty")
                    .accessibilityHint("Draw the face-up card")
                }
                .padding(12)
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
                .chakrapatra3DBoard()
                .padding(.horizontal, 10)

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Your Hand • \(humanHand.count) cards")
                            .font(.caption.weight(.bold))
                        Spacer()
                        if hasDrawn { Text("Select one card to discard") .font(.caption2).foregroundStyle(.secondary) }
                    }
                    LazyVGrid(columns: handColumns, spacing: 7) {
                        ForEach(humanHand) { card in
                            Button {
                                selectedCardID = selectedCardID == card.id ? nil : card.id
                            } label: {
                                ChakraPatraStandardCardFaceView(card: card, size: cardSize, isSelected: selectedCardID == card.id)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(card.displayName)
                            .accessibilityValue("\(selectedCardID == card.id ? "Selected" : "Not selected")\(card.id == forbiddenDiscardID ? ", cannot discard this turn" : "")")
                            .accessibilityHint(hasDrawn ? "Select to discard" : "Select a card to view its name")
                        }
                    }
                    .padding(8)
                    .frame(maxWidth: 720)
                    .frame(maxWidth: .infinity)
                    .chakrapatra3DBoard()
                }
                .padding(.horizontal, 8)

                Text(status)
                    .font(.footnote.weight(.medium))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .padding(.horizontal, 12)
                    .chakrapatra3DBoard()
                    .padding(.horizontal, 10)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                    if hasDrawn {
                        Button("Discard Selected") { discardSelectedCard() }
                            .buttonStyle(ChakraPatraPrimaryButtonStyle())
                            .disabled(!canDiscardSelection)
                            .opacity(canDiscardSelection ? 1 : 0.55)
                    }
                    if canDeclare {
                        Button("Declare Rummy") { declareRummy(seat: 0) }
                            .buttonStyle(ChakraPatraPrimaryButtonStyle(tint: ChakraPatraDesignTokens.accentGold))
                    }
                    Button("Hint (\(max(0, 5 - hintsUsed)))") { applyHint() }
                        .buttonStyle(ChakraPatraSecondaryButtonStyle())
                        .disabled(isFinished || isAITurn || canDeclare || hintsUsed >= 5)
                    Button("New Hand") { resetGame() }
                        .buttonStyle(ChakraPatraSecondaryButtonStyle())
                    }
                    .padding(.horizontal, 8)
                }
            }
            .padding(.vertical, 10)
        }
        .onAppear(perform: resetGame)
        .onDisappear { turnTask?.cancel() }
    }

    private var elapsedSeconds: Int { max(0, Int(Date().timeIntervalSince(startedAt))) }

    private func rankLabel(_ rank: Int) -> String {
        switch rank {
        case 11: "J"
        case 12: "Q"
        case 13: "K"
        case 14: "A"
        default: "\(rank)"
        }
    }

    private func resetGame() {
        turnTask?.cancel()
        guard let deal = IndianRummyEngine.deal(seed: UInt64.random(in: 1...UInt64.max)) else { return }
        hands = deal.hands.map { $0.sorted(by: cardSort) }
        stock = deal.stock
        discardPile = deal.discardPile
        indicatorCard = deal.indicatorCard
        wildRank = deal.wildRank
        currentSeat = 0
        hasDrawn = false
        forbiddenDiscardID = nil
        selectedCardID = nil
        canDeclare = IndianRummyEngine.isValidDeclaration(hands[0], wildRank: wildRank)
        isAITurn = false
        isFinished = false
        hasRecorded = false
        hintsUsed = 0
        startedAt = Date()
        status = canDeclare ? "Your opening hand qualifies for Hand Rummy; declare to win." : "Draw one card, then discard one. Build two runs, including one pure run."
    }

    private func cardSort(_ lhs: ChakraPatraStandardCard, _ rhs: ChakraPatraStandardCard) -> Bool {
        if lhs.suit.rawValue != rhs.suit.rawValue { return lhs.suit.rawValue < rhs.suit.rawValue }
        return lhs.rank < rhs.rank
    }

    private func drawFromStock() {
        guard currentSeat == 0, !hasDrawn, !isAITurn, !isFinished, let card = stock.popLast() else { return }
        hands[0].append(card)
        hands[0].sort(by: cardSort)
        hasDrawn = true
        forbiddenDiscardID = nil
        selectedCardID = card.id
        status = "Drew from stock. Select a card to discard."
    }

    private func drawFromDiscard() {
        guard currentSeat == 0, !hasDrawn, !isAITurn, !isFinished, let card = discardPile.popLast() else { return }
        hands[0].append(card)
        hands[0].sort(by: cardSort)
        hasDrawn = true
        forbiddenDiscardID = card.id
        selectedCardID = card.id
        status = "Drew \(card.displayName) from the discard pile; you cannot discard it immediately."
    }

    private func discardSelectedCard() {
        guard canDiscardSelection, let selectedCardID,
              let index = hands[0].firstIndex(where: { $0.id == selectedCardID }) else { return }
        let discarded = hands[0].remove(at: index)
        discardPile.append(discarded)
        hasDrawn = false
        forbiddenDiscardID = nil
        self.selectedCardID = nil
        canDeclare = IndianRummyEngine.isValidDeclaration(hands[0], wildRank: wildRank)
        if canDeclare {
            status = "Valid declaration! Declare now to finish the hand."
        } else {
            status = "Discarded \(discarded.displayName). Opponents are playing."
            if stock.isEmpty {
                finishWithoutDeclaration()
            } else {
                currentSeat = 1
                runAITurns()
            }
        }
    }

    private func runAITurns() {
        guard currentSeat != 0, !isFinished else { return }
        isAITurn = true
        turnTask?.cancel()
        turnTask = Task { @MainActor in
            while currentSeat != 0 && !isFinished {
                try? await Task.sleep(nanoseconds: 360_000_000)
                guard !Task.isCancelled, !isFinished else { return }
                let seat = currentSeat
                let discardCanHelp = discardPile.last.map { IndianRummyEngine.shouldTakeDiscard($0, into: hands[seat], wildRank: wildRank) } ?? false
                guard !stock.isEmpty || discardCanHelp else {
                    finishWithoutDeclaration()
                    break
                }
                let draw: ChakraPatraStandardCard
                let drewFromDiscard: Bool
                if discardCanHelp, !discardPile.isEmpty {
                    draw = discardPile.removeLast()
                    drewFromDiscard = true
                } else {
                    draw = stock.removeLast()
                    drewFromDiscard = false
                }
                var hand = hands[seat]
                hand.append(draw)
                let excludedIDs: Set<String> = drewFromDiscard ? [draw.id] : []
                let discardIndex = IndianRummyEngine.recommendedDiscardIndex(in: hand, wildRank: wildRank, excluding: excludedIDs) ?? (hand.count - 1)
                let discarded = hand.remove(at: discardIndex)
                hands[seat] = hand.sorted(by: cardSort)
                discardPile.append(discarded)
                status = "Seat \(seat + 1) drew and discarded."
                if IndianRummyEngine.isValidDeclaration(hands[seat], wildRank: wildRank) {
                    declareRummy(seat: seat)
                    break
                }
                if stock.isEmpty {
                    finishWithoutDeclaration()
                    break
                }
                currentSeat = (seat + 1) % 4
            }
            isAITurn = false
        }
    }

    private func declareRummy(seat: Int) {
        guard !isFinished, hands.indices.contains(seat), IndianRummyEngine.isValidDeclaration(hands[seat], wildRank: wildRank) else { return }
        isFinished = true
        canDeclare = false
        hasDrawn = false
        let won = seat == 0
        status = "\(seat == 0 ? "You" : "Seat \(seat + 1)") declared a valid Paplu hand. \(won ? "You win." : "You lose.")"
        recordOutcome(won: won)
    }

    private func finishWithoutDeclaration() {
        guard !isFinished else { return }
        isFinished = true
        hasRecorded = true
        status = "Stock exhausted without a valid declaration. The practice hand is void."
    }

    private func recordOutcome(won: Bool) {
        guard !hasRecorded else { return }
        hasRecorded = true
        onComplete?(level, won, elapsedSeconds)
    }

    private func applyHint() {
        guard !isFinished, !isAITurn, hintsUsed < 5 else { return }
        hintsUsed += 1
        if hintsUsed == 5 {
            isFinished = true
            status = "Game over — 5 of 5 hints used. Loss recorded."
            recordOutcome(won: false)
        } else if hasDrawn {
            let excludedIDs = forbiddenDiscardID.map { Set([$0]) } ?? []
            selectedCardID = IndianRummyEngine.recommendedDiscardIndex(in: humanHand, wildRank: wildRank, excluding: excludedIDs).map { humanHand[$0].id }
            status = "Coach selected a suggested discard. Keep the drawn discard if you took it from the face-up pile."
        } else if let top = discardPile.last, IndianRummyEngine.shouldTakeDiscard(top, into: humanHand, wildRank: wildRank) {
            status = "Coach suggests drawing the face-up \(top.displayName)."
        } else {
            status = "Coach suggests drawing from the stock and keeping cards that can form runs or sets."
        }
    }
}