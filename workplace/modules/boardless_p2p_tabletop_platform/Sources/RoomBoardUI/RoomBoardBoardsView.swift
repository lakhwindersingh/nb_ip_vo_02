import SwiftUI
import RoomBoardKit

struct RoomBoardAvailableSizeKey: EnvironmentKey {
    static let defaultValue = CGSize(width: 326, height: 326)
}

extension EnvironmentValues {
    var roomBoardAvailableSize: CGSize {
        get { self[RoomBoardAvailableSizeKey.self] }
        set { self[RoomBoardAvailableSizeKey.self] = newValue }
    }
}

public struct RoomBoardCanvasView: View {
    @ObservedObject public var session: RoomBoardSession
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast

    public init(session: RoomBoardSession) {
        self.session = session
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
        let highContrast = accessibilityContrast == .increased
        GeometryReader { proxy in
            ZStack {
                boardBackground
                    .overlay(Color.black.opacity(colorScheme == .dark ? 0.16 : 0).allowsHitTesting(false))
                    .overlay {
                        RadialGradient(
                            colors: [Color.white.opacity(highContrast ? 0.04 : (colorScheme == .dark ? 0.07 : 0.22)), Color.clear],
                            center: .topLeading,
                            startRadius: 10,
                            endRadius: 420
                        )
                        .allowsHitTesting(false)
                    }
                    .clipShape(shape)
                    .overlay {
                        ZStack {
                            shape.strokeBorder(
                                LinearGradient(
                                    colors: [Color.white.opacity(colorScheme == .dark ? 0.42 : 0.72), Color.white.opacity(0.08)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: highContrast ? 2.4 : 1.6
                            )
                            shape.strokeBorder(
                                session.boardTheme.primaryTrim.opacity(highContrast ? 0.95 : 0.65),
                                lineWidth: highContrast ? 2 : 1.4
                            )
                        }
                        .allowsHitTesting(false)
                    }
                    .background(
                        shape
                            .fill(session.boardTheme.frameBackground)
                            .overlay(shape.strokeBorder(Color.black.opacity(0.35), lineWidth: 1).allowsHitTesting(false))
                            .offset(y: 4)
                    )
                    .padding(.bottom, 4)
                    .shadow(color: .black.opacity(0.24), radius: 10, x: 0, y: 5)

                boardContent
                    .environment(
                        \.roomBoardAvailableSize,
                        CGSize(width: max(1, proxy.size.width - 24), height: max(1, proxy.size.height - 24))
                    )
                    .padding(12)
                    .scaleEffect(session.snapshot.gameID == .chineseCheckers ? 1.0 : CGFloat(session.boardZoom))
                    .simultaneousGesture(
                        MagnificationGesture()
                            .onChanged { value in
                                let clamped = min(max(Double(value), 0.75), 1.45)
                                session.boardZoom = clamped
                            }
                    )
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .aspectRatio(session.snapshot.gameID == .mancala ? 2.0 : 1.0, contentMode: .fit)
    }

    @ViewBuilder
    private var boardBackground: some View {
        let textureName: String = {
            switch session.boardTheme {
            case .beechwood: return "BoardTex_Beechwood"
            case .slateMarble: return "BoardTex_SlateMarble"
            case .midnightFelt: return "BoardTex_MidnightFelt"
            case .marble: return "BoardTex_Marble"
            case .sandalwood: return "BoardTex_Sandalwood"
            case .jade: return "BoardTex_Jade"
            case .editorialIvory: return "BoardTex_EditorialIvory"
            case .midnightInk: return "BoardTex_MidnightInk"
            case .espressoLinen: return "BoardTex_EspressoLinen"
            case .sageLibrary: return "BoardTex_SageLibrary"
            case .obsidianSlate: return "BoardTex_ObsidianSlate"
            case .warmParchment: return "BoardTex_WarmParchment"
            case .cyberGrid: return "BoardTex_CyberGrid"
            case .frostedIce: return "BoardTex_FrostedIce"
            }
        }()
        let gradientColors: [Color] = {
            switch session.boardTheme {
            case .beechwood, .sandalwood, .warmParchment, .espressoLinen:
                return [Color(red: 0.91, green: 0.80, blue: 0.63), Color(red: 0.80, green: 0.66, blue: 0.47)]
            case .midnightFelt, .jade, .sageLibrary:
                return [Color(red: 0.08, green: 0.21, blue: 0.20), Color(red: 0.04, green: 0.13, blue: 0.13)]
            case .cyberGrid, .frostedIce:
                return [Color(red: 0.72, green: 0.85, blue: 0.93), Color(red: 0.56, green: 0.72, blue: 0.84)]
            case .slateMarble, .obsidianSlate, .midnightInk, .marble, .editorialIvory:
                return [Color(red: 0.86, green: 0.89, blue: 0.93), Color(red: 0.72, green: 0.77, blue: 0.83)]
            }
        }()
        ZStack {
            LinearGradient(colors: gradientColors, startPoint: .topLeading, endPoint: .bottomTrailing)
            Color.clear.overlay {
                Image(textureName)
                    .resizable()
                    .scaledToFill()
                    .opacity(0.55)
                    .blendMode(.softLight)
            }.clipped().allowsHitTesting(false)
        }
    }

    @ViewBuilder
    private var boardContent: some View {
        Group {
            switch session.snapshot.gameID {
            case .chineseCheckers:
                ChineseCheckersBoardView(session: session)
            case .ludo:
                LudoBoardView(session: session)
            case .snakesAndLadders:
                SnakesAndLaddersBoardView(session: session)
            case .nineMensMorris:
                NineMensMorrisBoardView(session: session)
            case .halma:
                HalmaBoardView(session: session)
            case .mancala:
                MancalaBoardView(session: session)
            case .reversi:
                ReversiBoardView(session: session)
            case .fourInARow:
                FourInARowBoardView(session: session)
            case .dotsAndBoxes:
                DotsAndBoxesBoardView(session: session)
            case .checkers:
                CheckersBoardView(session: session)
            case .backgammon:
                BackgammonBoardView(session: session)
            case .foxAndGeese:
                FoxAndGeeseBoardView(session: session)
            case .hnefatafl:
                HnefataflBoardView(session: session)
            case .royalGameOfUr:
                RoyalGameOfUrBoardView(session: session)
            case .senet:
                SenetBoardView(session: session)
            case .fanorona:
                FanoronaBoardView(session: session)
            case .surakarta:
                SurakartaBoardView(session: session)
            case .konane:
                KonaneBoardView(session: session)
            case .seega:
                SeegaBoardView(session: session)
            case .goNine:
                GoNineBoardView(session: session)
            case .dominoes:
                DominoesBoardView(session: session)
            case .yacht:
                YachtBoardView(session: session)
            }
        }
        .id(session.snapshot.gameID)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(RoomGameCatalog.metadata(for: session.snapshot.gameID).title) game board")
        .accessibilityValue("Seat \(session.snapshot.currentSeat + 1) to move. \(session.snapshot.statusMessage)")
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

// MARK: - RoomBoard Theme Palette Extensions
public extension RoomBoardTheme {
    var primaryTrim: Color {
        switch self {
        case .beechwood, .sandalwood, .warmParchment, .espressoLinen:
            return Color(red: 0.82, green: 0.65, blue: 0.38)
        case .midnightFelt, .jade, .sageLibrary:
            return Color(red: 0.88, green: 0.76, blue: 0.42)
        case .cyberGrid, .frostedIce:
            return Color(red: 0.42, green: 0.74, blue: 0.90)
        case .slateMarble, .obsidianSlate, .midnightInk, .marble, .editorialIvory:
            return Color(red: 0.68, green: 0.74, blue: 0.82)
        }
    }

    var secondaryTrim: Color {
        primaryTrim.opacity(0.35)
    }

    var darkCell: Color {
        switch self {
        case .beechwood, .sandalwood, .warmParchment, .espressoLinen:
            return Color(red: 0.32, green: 0.22, blue: 0.14)
        case .midnightFelt, .jade, .sageLibrary:
            return Color(red: 0.08, green: 0.12, blue: 0.16)
        case .cyberGrid, .frostedIce:
            return Color(red: 0.14, green: 0.24, blue: 0.34)
        case .slateMarble, .obsidianSlate, .midnightInk, .marble, .editorialIvory:
            return Color(red: 0.22, green: 0.25, blue: 0.29)
        }
    }

    var lightCell: Color {
        switch self {
        case .beechwood, .sandalwood, .warmParchment, .espressoLinen:
            return Color(red: 0.94, green: 0.88, blue: 0.78)
        case .midnightFelt, .jade, .sageLibrary:
            return Color(red: 0.16, green: 0.24, blue: 0.28)
        case .cyberGrid, .frostedIce:
            return Color(red: 0.86, green: 0.93, blue: 0.97)
        case .slateMarble, .obsidianSlate, .midnightInk, .marble, .editorialIvory:
            return Color(red: 0.92, green: 0.94, blue: 0.96)
        }
    }

    var boardFelt: Color {
        switch self {
        case .beechwood, .sandalwood, .warmParchment, .espressoLinen:
            return Color(red: 0.22, green: 0.32, blue: 0.24)
        case .midnightFelt, .jade, .sageLibrary:
            return Color(red: 0.08, green: 0.18, blue: 0.16)
        case .cyberGrid, .frostedIce:
            return Color(red: 0.11, green: 0.22, blue: 0.31)
        case .slateMarble, .obsidianSlate, .midnightInk, .marble, .editorialIvory:
            return Color(red: 0.18, green: 0.22, blue: 0.26)
        }
    }

    var frameBackground: Color {
        switch self {
        case .beechwood, .sandalwood, .warmParchment, .espressoLinen:
            return Color(red: 0.28, green: 0.18, blue: 0.12)
        case .midnightFelt, .jade, .sageLibrary:
            return Color(red: 0.06, green: 0.10, blue: 0.13)
        case .cyberGrid, .frostedIce:
            return Color(red: 0.08, green: 0.16, blue: 0.24)
        case .slateMarble, .obsidianSlate, .midnightInk, .marble, .editorialIvory:
            return Color(red: 0.16, green: 0.19, blue: 0.23)
        }
    }

    func markingColor(isDark: Bool, highContrast: Bool) -> Color {
        let color: Color
        if isDark || self == .midnightFelt || self == .midnightInk || self == .obsidianSlate || self == .jade {
            color = primaryTrim
        } else {
            switch self {
            case .beechwood, .sandalwood, .warmParchment, .espressoLinen:
                color = Color(red: 0.30, green: 0.20, blue: 0.13)
            case .cyberGrid, .frostedIce:
                color = Color(red: 0.14, green: 0.30, blue: 0.44)
            default:
                color = Color(red: 0.20, green: 0.27, blue: 0.36)
            }
        }
        return color.opacity(highContrast ? 1 : 0.9)
    }

    func moveTargetFill(highContrast: Bool) -> Color {
        Color(red: 0.04, green: 0.72, blue: 0.60).opacity(highContrast ? 0.72 : 0.54)
    }

    func moveTargetOutline(isDark: Bool, highContrast: Bool) -> Color {
        (isDark ? Color.white : Color(red: 0.0, green: 0.34, blue: 0.30)).opacity(highContrast ? 1 : 0.95)
    }
}

public enum RoomBoardPieceStyle: Sendable {
    case standard
    case peg
    case pawn
    case stone
    case disk
    case fox
    case goose
}

// MARK: - Shared board-matched piece token
struct RoomBoardPieceToken: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    let color: Color
    let size: CGFloat
    let boardTheme: RoomBoardTheme
    var style: RoomBoardPieceStyle = .standard
    var isSelected: Bool = false
    var isKing: Bool = false
    var label: String?
    var isLightPiece: Bool = false

    private var themeAccent: Color {
        boardTheme.primaryTrim
    }

    private var pieceGradient: LinearGradient {
        LinearGradient(
            colors: [
                color.opacity(0.96),
                color,
                color.opacity(0.78)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    var body: some View {
        let highContrast = accessibilityContrast == .increased
        let rimColor = isLightPiece
            ? Color.black.opacity(highContrast ? 0.95 : 0.72)
            : (colorScheme == .dark ? Color.white.opacity(highContrast ? 1 : 0.9) : Color.black.opacity(highContrast ? 0.95 : 0.72))
        let ringWidth = max(size * 0.055, highContrast ? 1.5 : 1)

        ZStack {
            // Tactile jewel piece with directional gradient
            Circle()
                .fill(pieceGradient)
                .overlay(
                    Circle()
                        .strokeBorder(themeAccent.opacity(0.75), lineWidth: ringWidth)
                        .padding(size * 0.12)
                )
                .overlay(
                    Circle()
                        .strokeBorder(
                            isSelected ? Color(red: 1.0, green: 0.82, blue: 0.20) : (highContrast ? rimColor : themeAccent.opacity(0.85)),
                            lineWidth: isSelected ? max(size * 0.08, highContrast ? 3 : 2.5) : (highContrast ? 2 : 1)
                        )
                )

            // Modern minimalist & Comfy Cloud asset texture overlays
            switch style {
            case .peg, .stone:
                Image("InGame_RoomMarble")
                    .resizable()
                    .scaledToFit()
                    .opacity(0.45)
                    .blendMode(.softLight)
                    .clipShape(Circle())
            case .standard, .disk:
                Image("Piece_Minimalist_Relief")
                    .resizable()
                    .scaledToFit()
                    .opacity(0.30)
                    .blendMode(.overlay)
                    .clipShape(Circle())
            case .pawn:
                Image("Piece_Minimalist_Relief")
                    .resizable()
                    .scaledToFit()
                    .opacity(0.34)
                    .blendMode(.overlay)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .strokeBorder(themeAccent.opacity(0.55), lineWidth: 1)
                            .padding(size * 0.20)
                    )
            case .fox:
                Image(systemName: "flame.fill")
                    .font(.system(size: size * 0.44, weight: .bold))
                    .foregroundStyle(Color(red: 1.0, green: 0.84, blue: 0.20))
            case .goose:
                Image(systemName: "feather.fill")
                    .font(.system(size: size * 0.42, weight: .bold))
                    .foregroundStyle(Color(red: 0.24, green: 0.32, blue: 0.42))
            }

            // King insignia or label
            if isKing {
                Image(systemName: "crown.fill")
                    .font(.system(size: size * 0.45, weight: .bold))
                    .foregroundStyle(isLightPiece ? Color(red: 0.48, green: 0.31, blue: 0.05) : themeAccent)
                    .shadow(color: .black.opacity(0.4), radius: 1, x: 0, y: 1)
            } else if let label, style != .fox && style != .goose {
                Text(label)
                    .font(.system(size: size * 0.42, weight: .bold, design: .rounded))
                    .foregroundStyle(isLightPiece ? Color.black : Color.white)
                    .shadow(color: isLightPiece ? .white.opacity(0.4) : .black.opacity(0.6), radius: 1)
            }
        }
        .frame(width: size, height: size)
        .shadow(color: .black.opacity(colorScheme == .dark ? 0.42 : 0.24), radius: max(size * 0.04, 1.5), x: 0, y: 1.5)
        .overlay(
            Group {
                if isSelected {
                    Circle()
                        .stroke(Color.yellow.opacity(0.85), lineWidth: 2)
                        .scaleEffect(1.12)
                }
            }
        )
    }
}

func seatColor(_ seat: Int) -> Color {
    let palette: [Color] = [
        Color(red: 0.82, green: 0.20, blue: 0.22), // Royal Ruby
        Color(red: 0.14, green: 0.38, blue: 0.88), // Royal Sapphire
        Color(red: 0.08, green: 0.58, blue: 0.28), // Deep Emerald
        Color(red: 0.88, green: 0.52, blue: 0.04), // Warm Amber
        Color(red: 0.48, green: 0.22, blue: 0.88), // Royal Amethyst
        Color(red: 0.05, green: 0.48, blue: 0.52)  // Deep Cyan
    ]
    return palette[abs(seat) % palette.count]
}

// MARK: - 1. Chinese Checkers
private struct ChineseCheckersBoardView: View {
    @ObservedObject var session: RoomBoardSession
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let scale = (min(w, h) / 19.2) * CGFloat(session.boardZoom)
            let cx = w / 2
            let cy = h / 2
            let highContrast = accessibilityContrast == .increased
            let markingColor = session.boardTheme.markingColor(isDark: colorScheme == .dark, highContrast: highContrast)
            let targetFill = session.boardTheme.moveTargetFill(highContrast: highContrast)
            let targetOutline = session.boardTheme.moveTargetOutline(isDark: colorScheme == .dark, highContrast: highContrast)
            ZStack {
                // Carved inlaid hex lattice lines connecting adjacent star cells
                Path { path in
                    let coords = RoomBoardLayouts.chineseCheckersCoords
                    for i in 0..<coords.count {
                        let c1 = coords[i]
                        let p1 = CGPoint(
                            x: cx + (CGFloat(c1.q) + CGFloat(c1.r) * 0.5) * scale * 1.12,
                            y: cy + CGFloat(c1.r) * scale * 0.96
                        )
                        for j in (i + 1)..<coords.count {
                            let c2 = coords[j]
                            let dq = c1.q - c2.q
                            let dr = c1.r - c2.r
                            if abs(dq) <= 1 && abs(dr) <= 1 && abs(dq + dr) <= 1 {
                                let p2 = CGPoint(
                                    x: cx + (CGFloat(c2.q) + CGFloat(c2.r) * 0.5) * scale * 1.12,
                                    y: cy + CGFloat(c2.r) * scale * 0.96
                                )
                                path.move(to: p1)
                                path.addLine(to: p2)
                            }
                        }
                    }
                }
                .stroke(markingColor.opacity(0.42), style: StrokeStyle(lineWidth: highContrast ? 2 : 1.4, lineCap: .round))

                ForEach(0..<RoomBoardLayouts.chineseCheckersCoords.count, id: \.self) { idx in
                    let coord = RoomBoardLayouts.chineseCheckersCoords[idx]
                    let x = cx + (CGFloat(coord.q) + CGFloat(coord.r) * 0.5) * scale * 1.12
                    let y = cy + CGFloat(coord.r) * scale * 0.96
                    let cell = session.snapshot.boardCells[safe: idx] ?? -1
                    let isTarget = session.legalTargets.contains(idx) || session.hintTargetCell == idx
                    let isSelected = session.selectedCell == idx

                    Button {
                        session.handleTap(cell: idx)
                    } label: {
                        ZStack {
                            Circle()
                                .fill(isTarget ? targetFill : markingColor.opacity(0.24))
                                .frame(width: scale * 0.84, height: scale * 0.84)
                                .overlay(
                                    Circle()
                                        .strokeBorder(isTarget ? targetOutline : markingColor, lineWidth: isTarget ? (highContrast ? 2.5 : 2) : (highContrast ? 1.8 : 1.3))
                                )
                            if cell >= 0 {
                                RoomBoardPieceToken(color: seatColor(cell), size: scale * 0.78, boardTheme: session.boardTheme, style: .peg, isSelected: isSelected)
                            } else if isTarget {
                                Circle()
                                    .stroke(targetOutline, lineWidth: highContrast ? 3 : 2.5)
                                    .frame(width: scale * 0.76, height: scale * 0.76)
                            }
                        }
                        .frame(width: scale * 1.1, height: scale * 1.1)
                        .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(!isTarget && cell != session.snapshot.currentSeat)
                    .accessibilityLabel(cell >= 0 ? "Seat \(cell + 1) piece at Chinese Checkers space \(idx + 1)" : "Empty Chinese Checkers space \(idx + 1)")
                    .accessibilityValue(isSelected ? "Selected" : (isTarget ? "Legal destination" : "Not selected"))
                    .accessibilityHint(cell == session.snapshot.currentSeat ? "Select this piece, then choose a legal destination." : (isTarget ? "Move the selected piece here." : "Unavailable this turn."))
                    .position(x: x, y: y)
                }
            }
        }
    }
}

// MARK: - 2. Ludo
private struct LudoBoardView: View {
    @ObservedObject var session: RoomBoardSession
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast

    private static let trackCoords: [(Int, Int)] = [
        (1, 6), (2, 6), (3, 6), (4, 6), (5, 6),
        (6, 5), (6, 4), (6, 3), (6, 2), (6, 1), (6, 0),
        (7, 0), (8, 0),
        (8, 1), (8, 2), (8, 3), (8, 4), (8, 5),
        (9, 6), (10, 6), (11, 6), (12, 6), (13, 6), (14, 6),
        (14, 7), (14, 8),
        (13, 8), (12, 8), (11, 8), (10, 8), (9, 8),
        (8, 9), (8, 10), (8, 11), (8, 12), (8, 13), (8, 14),
        (7, 14), (6, 14),
        (6, 13), (6, 12), (6, 11), (6, 10), (6, 9),
        (5, 8), (4, 8), (3, 8), (2, 8), (1, 8), (0, 8),
        (0, 7), (0, 6)
    ]

    private func gridCoord(seat: Int, relPos: Int, tokenIdx: Int) -> (CGFloat, CGFloat) {
        if relPos < 0 {
            let yardBases: [(CGFloat, CGFloat)] = [(2, 2), (11, 2), (11, 11), (2, 11)]
            let base = yardBases[seat]
            let dx = CGFloat(tokenIdx % 2) * 1.8
            let dy = CGFloat(tokenIdx / 2) * 1.8
            return (base.0 + dx, base.1 + dy)
        }
        if relPos <= 50 {
            let global = (RoomBoardLayouts.ludoStartSquares[seat] + relPos) % 52
            let pt = Self.trackCoords[global]
            return (CGFloat(pt.0) + 0.5, CGFloat(pt.1) + 0.5)
        }
        let step = min(relPos - 50, 6)
        switch seat {
        case 0: return (CGFloat(step) + 0.5, 7.5)
        case 1: return (7.5, CGFloat(step) + 0.5)
        case 2: return (14.5 - CGFloat(step), 7.5)
        default: return (7.5, 14.5 - CGFloat(step))
        }
    }

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let cell = side / 15.0
            let highContrast = accessibilityContrast == .increased
            let markingColor = session.boardTheme.markingColor(isDark: colorScheme == .dark, highContrast: highContrast)
            ZStack {
                // 4 corner yards with inlaid piece pedestals
                ForEach(0..<4, id: \.self) { s in
                    let xOff: CGFloat = (s == 1 || s == 2) ? 9 * cell : 0
                    let yOff: CGFloat = (s == 2 || s == 3) ? 9 * cell : 0
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(seatColor(s).opacity(0.22))
                            .frame(width: 6 * cell, height: 6 * cell)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(seatColor(s).opacity(0.75), lineWidth: 1.8))
                        RoundedRectangle(cornerRadius: 9)
                            .fill(session.boardTheme.lightCell.opacity(0.88))
                            .frame(width: 4.3 * cell, height: 4.3 * cell)
                            .overlay(RoundedRectangle(cornerRadius: 9).stroke(markingColor.opacity(0.4), lineWidth: 1))
                    }
                    .position(x: xOff + 3 * cell, y: yOff + 3 * cell)
                }

                // 4 colored home columns (steps 51..56)
                ForEach(0..<4, id: \.self) { s in
                    ForEach(1...5, id: \.self) { step in
                        let pos = gridCoord(seat: s, relPos: 50 + step, tokenIdx: 0)
                        Rectangle()
                            .fill(seatColor(s).opacity(0.32))
                            .frame(width: cell - 1, height: cell - 1)
                            .overlay(Rectangle().stroke(markingColor.opacity(0.68), lineWidth: highContrast ? 1.25 : 0.9))
                            .position(x: pos.0 * cell, y: pos.1 * cell)
                    }
                }

                // 52 outer track squares
                ForEach(0..<52, id: \.self) { idx in
                    let pt = Self.trackCoords[idx]
                    let isSafe = RoomBoardLayouts.ludoSafeTrackSquares.contains(idx)
                    Rectangle()
                        .fill(isSafe ? Color(red: 1.0, green: 0.85, blue: 0.35).opacity(0.35) : session.boardTheme.lightCell.opacity(0.75))
                        .frame(width: cell - 1, height: cell - 1)
                        .overlay(Rectangle().stroke(markingColor.opacity(0.68), lineWidth: highContrast ? 1.25 : 0.9))
                        .overlay(isSafe ? Image(systemName: "star.fill").font(.system(size: cell * 0.45, weight: .semibold)).foregroundStyle(markingColor).shadow(color: .black.opacity(0.35), radius: 1) : nil)
                        .position(x: (CGFloat(pt.0) + 0.5) * cell, y: (CGFloat(pt.1) + 0.5) * cell)
                }

                // Center home
                RoundedRectangle(cornerRadius: 8)
                    .fill(session.boardTheme.frameBackground)
                    .frame(width: 3 * cell, height: 3 * cell)
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(markingColor, lineWidth: highContrast ? 2.5 : 2))
                    .overlay(Image(systemName: "trophy.fill").foregroundStyle(session.boardTheme.primaryTrim))
                    .position(x: 7.5 * cell, y: 7.5 * cell)

                // Player tokens
                let movable = session.snapshot.extraData["needsRoll"] == 0 ? RoomRulesEngine.legalTargets(in: session.snapshot, from: nil) : []
                ForEach(0..<session.snapshot.seatCount, id: \.self) { s in
                    ForEach(0..<4, id: \.self) { t in
                        let rel = session.snapshot.boardCells[safe: s * 4 + t] ?? -1
                        let pos = gridCoord(seat: s, relPos: rel, tokenIdx: t)
                        let canTap = (s == session.snapshot.currentSeat) && movable.contains(t)
                        Button {
                            if canTap { session.handleTap(cell: t) }
                        } label: {
                            RoomBoardPieceToken(color: seatColor(s), size: cell * 0.82, boardTheme: session.boardTheme, style: .pawn, isSelected: canTap, label: "\(t + 1)")
                        }
                        .buttonStyle(.plain)
                        .disabled(!canTap)
                        .accessibilityLabel("Seat \(s + 1), piece \(t + 1), \(rel < 0 ? "in yard" : (rel <= 50 ? "track space \(rel + 1)" : "home path space \(rel - 50)"))")
                        .accessibilityValue(canTap ? "Can move" : "Not currently movable")
                        .accessibilityHint(canTap ? "Select to move this piece." : "A dice roll or another turn may be needed.")
                        .position(x: pos.0 * cell, y: pos.1 * cell)
                    }
                }
            }
        }
    }
}

// MARK: - 3. Snakes & Ladders
private struct SnakesAndLaddersBoardView: View {
    @ObservedObject var session: RoomBoardSession
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast

    private func centerOfSquare(_ sq: Int, cell: CGFloat) -> CGPoint {
        let zeroIdx = max(0, min(99, sq - 1))
        let rowFromBottom = zeroIdx / 10
        let colRaw = zeroIdx % 10
        let col = (rowFromBottom % 2 == 0) ? colRaw : (9 - colRaw)
        let row = 9 - rowFromBottom
        return CGPoint(x: (CGFloat(col) + 0.5) * cell, y: (CGFloat(row) + 0.5) * cell)
    }

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let cell = side / 10.0
            let highContrast = accessibilityContrast == .increased
            let markingColor = session.boardTheme.markingColor(isDark: colorScheme == .dark, highContrast: highContrast)
            ZStack {
                ForEach(1...100, id: \.self) { sq in
                    let pt = centerOfSquare(sq, cell: cell)
                    let isLadder = RoomBoardLayouts.snakesAndLaddersLadders[sq] != nil
                    let isSnake = RoomBoardLayouts.snakesAndLaddersSnakes[sq] != nil
                    ZStack {
                        Rectangle()
                            .fill(isLadder ? Color(red: 0.16, green: 0.58, blue: 0.32).opacity(0.25) : (isSnake ? Color(red: 0.78, green: 0.22, blue: 0.20).opacity(0.22) : ((sq % 2 == 0) ? session.boardTheme.lightCell.opacity(0.75) : session.boardTheme.darkCell.opacity(0.35))))
                            .frame(width: cell - 1, height: cell - 1)
                            .overlay(Rectangle().stroke(markingColor.opacity(0.7), lineWidth: highContrast ? 1.2 : 0.8))
                        Text("\(sq)")
                            .font(.system(size: cell * 0.32, weight: .bold, design: .rounded))
                            .foregroundStyle(colorScheme == .dark || session.boardTheme == .midnightFelt || isSnake || isLadder || sq % 2 != 0 ? Color.white : markingColor)
                            .shadow(color: .black.opacity(0.55), radius: 1, x: 0, y: 1)
                    }
                    .position(pt)
                }

                // Ladders (consistent stretchable Comfy asset)
                ForEach(Array(RoomBoardLayouts.snakesAndLaddersLadders.keys.sorted()), id: \.self) { start in
                    if let end = RoomBoardLayouts.snakesAndLaddersLadders[start] {
                        let p1 = centerOfSquare(start, cell: cell)
                        let p2 = centerOfSquare(end, cell: cell)
                        let len = hypot(p2.x - p1.x, p2.y - p1.y)
                        let angle = atan2(p2.y - p1.y, p2.x - p1.x) + .pi / 2
                        Image("InGame_GyanLadder")
                            .resizable(capInsets: EdgeInsets(top: 28, leading: 0, bottom: 28, trailing: 0), resizingMode: .stretch)
                            .frame(width: max(18, cell * 0.55), height: max(28, len))
                            .rotationEffect(.radians(angle))
                            .opacity(0.92)
                            .position(x: (p1.x + p2.x) / 2, y: (p1.y + p2.y) / 2)
                            .accessibilityLabel("Ladder from square \(start) to square \(end)")
                    }
                }

                // Snakes (consistent stretchable Comfy asset)
                ForEach(Array(RoomBoardLayouts.snakesAndLaddersSnakes.keys.sorted()), id: \.self) { head in
                    if let tail = RoomBoardLayouts.snakesAndLaddersSnakes[head] {
                        let p1 = centerOfSquare(head, cell: cell)
                        let p2 = centerOfSquare(tail, cell: cell)
                        let len = hypot(p2.x - p1.x, p2.y - p1.y)
                        let angle = atan2(p2.y - p1.y, p2.x - p1.x) - .pi / 2
                        Image("InGame_GyanSnake")
                            .resizable(capInsets: EdgeInsets(top: 28, leading: 0, bottom: 28, trailing: 0), resizingMode: .stretch)
                            .frame(width: max(22, cell * 0.65), height: max(30, len))
                            .rotationEffect(.radians(angle))
                            .opacity(0.92)
                            .position(x: (p1.x + p2.x) / 2, y: (p1.y + p2.y) / 2)
                            .accessibilityLabel("Snake from square \(head) to square \(tail)")
                    }
                }

                // Pawns
                ForEach(0..<session.snapshot.seatCount, id: \.self) { s in
                    let sq = session.snapshot.boardCells[safe: s] ?? 0
                    if sq > 0 {
                        let pt = centerOfSquare(sq, cell: cell)
                        let jitter = CGFloat(s - 1) * 3.5
                        RoomBoardPieceToken(color: seatColor(s), size: cell * 0.62, boardTheme: session.boardTheme, style: .pawn, label: "\(s + 1)")
                            .position(x: pt.x + jitter, y: pt.y)
                    }
                }
            }
        }
    }
}

// MARK: - 4. Nine Men's Morris
private struct NineMensMorrisBoardView: View {
    @ObservedObject var session: RoomBoardSession
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let step = side / 7.0
            let highContrast = accessibilityContrast == .increased
            let markingColor = session.boardTheme.markingColor(isDark: colorScheme == .dark, highContrast: highContrast)
            let targetFill = session.boardTheme.moveTargetFill(highContrast: highContrast)
            let targetOutline = session.boardTheme.moveTargetOutline(isDark: colorScheme == .dark, highContrast: highContrast)
            ZStack {
                // Carved inlaid groove + top lines
                ForEach(0..<RoomBoardLayouts.morrisAdjacency.count, id: \.self) { i in
                    let p1 = RoomBoardLayouts.morrisPoints[i]
                    ForEach(RoomBoardLayouts.morrisAdjacency[i], id: \.self) { j in
                        if i < j {
                            let p2 = RoomBoardLayouts.morrisPoints[j]
                            let linePath = Path { path in
                                path.move(to: CGPoint(x: (CGFloat(p1.x) + 0.5) * step, y: (CGFloat(p1.y) + 0.5) * step))
                                path.addLine(to: CGPoint(x: (CGFloat(p2.x) + 0.5) * step, y: (CGFloat(p2.y) + 0.5) * step))
                            }
                            linePath
                                .stroke(Color.black.opacity(0.32), style: StrokeStyle(lineWidth: highContrast ? 4.5 : 4.0, lineCap: .round))
                            linePath
                                .stroke(markingColor, style: StrokeStyle(lineWidth: highContrast ? 3 : 2.5, lineCap: .round))
                        }
                    }
                }

                // Nodes
                ForEach(0..<24, id: \.self) { idx in
                    let pt = RoomBoardLayouts.morrisPoints[idx]
                    let cell = session.snapshot.boardCells[safe: idx] ?? -1
                    let isTarget = session.legalTargets.contains(idx) || session.hintTargetCell == idx
                    let isSelected = session.selectedCell == idx
                    Button {
                        session.handleTap(cell: idx)
                    } label: {
                        ZStack {
                            Circle()
                                .fill(isTarget ? targetFill : markingColor.opacity(0.82))
                                .frame(width: step * 0.45, height: step * 0.45)
                                .overlay(
                                    Circle()
                                        .strokeBorder(isTarget ? targetOutline : (colorScheme == .dark ? Color.white.opacity(0.75) : Color.white.opacity(0.9)), lineWidth: isTarget ? (highContrast ? 2.5 : 2) : (highContrast ? 2 : 1.2))
                                )
                            if cell >= 0 {
                                RoomBoardPieceToken(color: seatColor(cell), size: step * 0.72, boardTheme: session.boardTheme, style: .standard, isSelected: isSelected)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(!isTarget && cell != session.snapshot.currentSeat)
                    .accessibilityLabel(cell >= 0 ? "Seat \(cell + 1) piece on Morris point \(idx + 1)" : "Empty Morris point \(idx + 1)")
                    .accessibilityValue(isSelected ? "Selected" : (isTarget ? "Legal destination" : "Not selected"))
                    .accessibilityHint(cell == session.snapshot.currentSeat ? "Select this point, then choose a legal destination." : (isTarget ? "Move the selected piece here." : "Unavailable this turn."))
                    .position(x: (CGFloat(pt.x) + 0.5) * step, y: (CGFloat(pt.y) + 0.5) * step)
                }
            }
        }
    }
}

// MARK: - 5. Halma (10x10)
private struct HalmaBoardView: View {
    @ObservedObject var session: RoomBoardSession
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let cell = side / 10.0
            let highContrast = accessibilityContrast == .increased
            let markingColor = session.boardTheme.markingColor(isDark: colorScheme == .dark, highContrast: highContrast)
            let targetFill = session.boardTheme.moveTargetFill(highContrast: highContrast)
            let targetOutline = session.boardTheme.moveTargetOutline(isDark: colorScheme == .dark, highContrast: highContrast)
            VStack(spacing: 1) {
                ForEach(0..<10, id: \.self) { r in
                    HStack(spacing: 1) {
                        ForEach(0..<10, id: \.self) { c in
                            let idx = r * 10 + c
                            let val = session.snapshot.boardCells[safe: idx] ?? -1
                            let isTarget = session.legalTargets.contains(idx) || session.hintTargetCell == idx
                            let isSelected = session.selectedCell == idx
                            Button {
                                session.handleTap(cell: idx)
                            } label: {
                                ZStack {
                                    Rectangle()
                                        .fill(isTarget ? targetFill : (((r + c) % 2 == 0) ? session.boardTheme.lightCell.opacity(0.70) : session.boardTheme.darkCell.opacity(0.35)))
                                        .overlay(Rectangle().stroke(isTarget ? targetOutline : markingColor.opacity(0.5), lineWidth: isTarget ? (highContrast ? 2.5 : 2) : (highContrast ? 1 : 0.65)))
                                    if val >= 0 {
                                        RoomBoardPieceToken(color: seatColor(val), size: cell * 0.72, boardTheme: session.boardTheme, style: .peg, isSelected: isSelected)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                            .disabled(!isTarget && val != session.snapshot.currentSeat)
                            .accessibilityLabel(val >= 0 ? "Seat \(val + 1) piece, row \(r + 1), column \(c + 1)" : "Empty square, row \(r + 1), column \(c + 1)")
                            .accessibilityValue(isSelected ? "Selected" : (isTarget ? "Legal destination" : "Not selected"))
                            .accessibilityHint(val == session.snapshot.currentSeat ? "Select this piece, then choose a legal destination." : (isTarget ? "Move the selected piece here." : "Unavailable this turn."))
                        }
                    }
                }
            }
        }
    }
}

// MARK: - 6. Mancala (Kalah)
private struct MancalaBoardView: View {
    @ObservedObject var session: RoomBoardSession
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    @State private var sowingBoardCells: [Int]?
    @State private var activeSowingCell: Int?
    @State private var sowingSeat: Int?
    @State private var sowingTask: Task<Void, Never>?

    private var displayedBoardCells: [Int] {
        sowingBoardCells ?? session.snapshot.boardCells
    }

    private var isAnimatingSowing: Bool { sowingBoardCells != nil }

    private var markingColor: Color {
        session.boardTheme.markingColor(isDark: colorScheme == .dark, highContrast: accessibilityContrast == .increased)
    }

    var body: some View {
        GeometryReader { geometry in
            let pitTarget = min(96, max(44, (geometry.size.width - 80) / 8.5))
            let spacing = max(2, pitTarget * 0.045)
            HStack(spacing: spacing) {
                // Seat 2 Store (13)
                storeView(count: displayedBoardCells[safe: 13] ?? 0, label: "S2", color: seatColor(1), pitTarget: pitTarget, cell: 13)

                VStack(spacing: spacing) {
                    // Top row: Seat 2 pits (12 down to 7)
                    HStack(spacing: spacing) {
                        ForEach((7...12).reversed(), id: \.self) { pit in
                            pitButton(pit: pit, seat: 1, targetSize: pitTarget)
                        }
                    }
                    // Bottom row: Seat 1 pits (0 up to 5)
                    HStack(spacing: spacing) {
                        ForEach(0..<6, id: \.self) { pit in
                            pitButton(pit: pit, seat: 0, targetSize: pitTarget)
                        }
                    }
                }

                // Seat 1 Store (6)
                storeView(count: displayedBoardCells[safe: 6] ?? 0, label: "S1", color: seatColor(0), pitTarget: pitTarget, cell: 6)
            }
            .padding(8)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onChange(of: session.snapshot) { oldSnapshot, newSnapshot in
            animateSowing(from: oldSnapshot, to: newSnapshot)
        }
        .onDisappear(perform: cancelSowingAnimation)
    }

    private func storeView(count: Int, label: String, color: Color, pitTarget: CGFloat, cell: Int) -> some View {
        let visibleSeeds = min(count, 5)
        let seedSize = max(10, pitTarget * 0.24)
        let isSowingHere = activeSowingCell == cell
        let activeColor = sowingSeat.map { seatColor($0) } ?? color
        return VStack(spacing: 4) {
            Text(label).font(.system(size: max(10, pitTarget * 0.16), weight: .bold)).foregroundStyle(color)
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [session.boardTheme.darkCell.opacity(0.68), session.boardTheme.darkCell.opacity(0.42)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: pitTarget * 0.72, height: pitTarget * 2.8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(isSowingHere ? activeColor : markingColor, lineWidth: isSowingHere || accessibilityContrast == .increased ? 2.5 : 2)
                    )
                    .shadow(color: isSowingHere ? activeColor.opacity(0.45) : .black.opacity(0.28), radius: isSowingHere ? 7 : 2, x: 0, y: 2)
                if visibleSeeds > 0 {
                    VStack(spacing: 2) {
                        ForEach(0..<visibleSeeds, id: \.self) { _ in
                            Image("InGame_RoomSeed")
                                .resizable()
                                .scaledToFit()
                                .frame(width: seedSize, height: seedSize)
                        }
                    }
                    .opacity(0.75)
                }
                Text("\(count)")
                    .font(.system(size: max(16, pitTarget * 0.30), weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.85), radius: 2)
            }
            .animation(.easeInOut(duration: 0.14), value: isSowingHere)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Seat \(label == "S1" ? "1" : "2") store")
        .accessibilityValue("\(count) seeds")
    }

    private func pitButton(pit: Int, seat: Int, targetSize: CGFloat) -> some View {
        let count = displayedBoardCells[safe: pit] ?? 0
        let isPlayable = (session.snapshot.currentSeat == seat) && count > 0 && !isAnimatingSowing
        let isSowingHere = activeSowingCell == pit
        let sowingColor = sowingSeat.map { seatColor($0) } ?? seatColor(seat)
        let visibleSeeds = min(count, 5)
        let seedSize = max(9, targetSize * 0.24)
        let ringRadius = targetSize * 0.20
        return Button {
            if isPlayable { session.handleTap(cell: pit) }
        } label: {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                (isSowingHere ? sowingColor.opacity(0.62) : (isPlayable ? seatColor(seat).opacity(0.38) : session.boardTheme.darkCell.opacity(0.55))),
                                session.boardTheme.darkCell.opacity(0.25)
                            ],
                            center: .center,
                            startRadius: 2,
                            endRadius: targetSize * 0.42
                        )
                    )
                    .frame(width: targetSize * 0.82, height: targetSize * 0.82)
                    .overlay(Circle().stroke(isSowingHere ? sowingColor : (isPlayable ? seatColor(seat) : markingColor), lineWidth: isSowingHere || accessibilityContrast == .increased ? 2.5 : 2))
                if visibleSeeds > 0 {
                    ForEach(0..<visibleSeeds, id: \.self) { sIdx in
                        let angle = Double(sIdx) * (2.0 * Double.pi / Double(max(1, visibleSeeds)))
                        let rad: CGFloat = visibleSeeds == 1 ? 0 : ringRadius
                        Image("InGame_RoomSeed")
                            .resizable()
                            .scaledToFit()
                            .frame(width: seedSize, height: seedSize)
                            .offset(x: cos(angle) * rad, y: sin(angle) * rad)
                            .opacity(0.82)
                    }
                }
                Text("\(count)")
                    .font(.system(size: max(13, targetSize * 0.24), weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.85), radius: 2)
            }
            .shadow(color: isSowingHere ? sowingColor.opacity(0.5) : .clear, radius: isSowingHere ? 7 : 0)
            .animation(.easeInOut(duration: 0.14), value: isSowingHere)
        }
        .buttonStyle(.plain)
        .disabled(!isPlayable)
        .frame(minWidth: targetSize, minHeight: targetSize)
        .contentShape(Rectangle())
        .accessibilityLabel("Seat \(seat + 1) pit \(pit - (seat == 1 ? 6 : -1))")
        .accessibilityValue("\(count) seeds\(isSowingHere ? ", seed just landed" : (isPlayable ? ", playable this turn" : ""))")
        .accessibilityHint(isPlayable ? "Sow the seeds in this pit." : "This pit cannot be played now.")
    }

    private func animateSowing(from oldSnapshot: RoomStateSnapshot, to newSnapshot: RoomStateSnapshot) {
        guard oldSnapshot.turnSequence != newSnapshot.turnSequence else { return }
        cancelSowingAnimation()
        guard oldSnapshot.gameID == .mancala,
              newSnapshot.gameID == .mancala,
              oldSnapshot.turnSequence < UInt64.max,
              newSnapshot.turnSequence == oldSnapshot.turnSequence + 1 else { return }

        let sourcePit = (oldSnapshot.currentSeat == 0 ? 0..<6 : 7..<13).first { pit in
            let move = RoomMove(seat: oldSnapshot.currentSeat, from: pit, sequence: newSnapshot.turnSequence)
            guard case .success(let expectedSnapshot) = RoomRulesEngine.applyMove(move, to: oldSnapshot) else { return false }
            return expectedSnapshot == newSnapshot
        }
        guard let sourcePit else { return }
        let sowSteps = RoomRulesEngine.mancalaSowSteps(from: sourcePit, in: oldSnapshot)
        guard !sowSteps.isEmpty else { return }
        var initialCells = oldSnapshot.boardCells
        initialCells[sourcePit] = 0
        sowingBoardCells = initialCells
        activeSowingCell = sourcePit
        sowingSeat = oldSnapshot.currentSeat

        sowingTask = Task { @MainActor in
            for step in sowSteps {
                do {
                    try await Task.sleep(nanoseconds: 45_000_000)
                } catch {
                    return
                }
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: 0.14)) {
                    sowingBoardCells = step.boardCells
                    activeSowingCell = step.pit
                }
            }
            do {
                try await Task.sleep(nanoseconds: 90_000_000)
            } catch {
                return
            }
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.16)) {
                sowingBoardCells = nil
                activeSowingCell = nil
                sowingSeat = nil
            }
            sowingTask = nil
        }
    }

    private func cancelSowingAnimation() {
        sowingTask?.cancel()
        sowingTask = nil
        sowingBoardCells = nil
        activeSowingCell = nil
        sowingSeat = nil
    }
}

// MARK: - 7. Reversi (8x8)
private struct ReversiBoardView: View {
    @ObservedObject var session: RoomBoardSession
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast

    var body: some View {
        let valid = RoomRulesEngine.legalTargets(in: session.snapshot, from: nil)
        let highContrast = accessibilityContrast == .increased
        let markingColor = session.boardTheme.markingColor(isDark: colorScheme == .dark, highContrast: highContrast)
        let targetFill = session.boardTheme.moveTargetFill(highContrast: highContrast)
        let targetOutline = session.boardTheme.moveTargetOutline(isDark: colorScheme == .dark, highContrast: highContrast)
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let cell = side / 8.0
            VStack(spacing: 1.5) {
                ForEach(0..<8, id: \.self) { r in
                    HStack(spacing: 1.5) {
                        ForEach(0..<8, id: \.self) { c in
                            let idx = r * 8 + c
                            let val = session.snapshot.boardCells[safe: idx] ?? -1
                            let isLegal = valid.contains(idx)
                            Button {
                                if isLegal { session.handleTap(cell: idx) }
                            } label: {
                                ZStack {
                                    Rectangle()
                                        .fill(session.boardTheme.boardFelt)
                                        .overlay(Rectangle().stroke(markingColor.opacity(0.7), lineWidth: highContrast ? 1.2 : 0.8))
                                    if val >= 0 {
                                        RoomBoardPieceToken(color: val == 0 ? Color(red: 0.12, green: 0.12, blue: 0.14) : Color(red: 0.94, green: 0.94, blue: 0.92), size: cell * 0.78, boardTheme: session.boardTheme, style: .disk, isLightPiece: val == 1)
                                    } else if isLegal {
                                        Circle()
                                            .fill(targetFill)
                                            .frame(width: cell * 0.30, height: cell * 0.30)
                                            .overlay(Circle().strokeBorder(targetOutline, lineWidth: highContrast ? 2.5 : 2))
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                            .disabled(!isLegal)
                            .accessibilityLabel(val >= 0 ? "Seat \(val + 1) disk, row \(r + 1), column \(c + 1)" : "Empty Reversi square, row \(r + 1), column \(c + 1)")
                            .accessibilityValue(isLegal ? "Legal move" : "Unavailable")
                            .accessibilityHint(isLegal ? "Place a disk here to capture along legal lines." : "Not a legal move this turn.")
                        }
                    }
                }
            }
        }
    }
}

// MARK: - 8. Four-in-a-Row (7x6)
private struct FourInARowBoardView: View {
    @ObservedObject var session: RoomBoardSession
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let cell = w / 7.0
            let highContrast = accessibilityContrast == .increased
            let markingColor = session.boardTheme.markingColor(isDark: colorScheme == .dark, highContrast: highContrast)
            VStack(spacing: 4) {
                ForEach(0..<6, id: \.self) { r in
                    HStack(spacing: 4) {
                        ForEach(0..<7, id: \.self) { c in
                            let val = session.snapshot.boardCells[safe: r * 7 + c] ?? -1
                            let columnAvailable = (session.snapshot.boardCells[safe: c] ?? -1) < 0
                            Button {
                                session.handleTap(cell: c)
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(Color.black.opacity(0.58))
                                        .overlay(Circle().stroke(markingColor, lineWidth: highContrast ? 2 : 1.4))
                                        .overlay(Circle().stroke(Color.white.opacity(0.5), lineWidth: 1).padding(cell * 0.08))
                                    if val >= 0 {
                                        RoomBoardPieceToken(color: seatColor(val), size: cell * 0.78, boardTheme: session.boardTheme, style: .disk)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                            .disabled(!columnAvailable)
                            .accessibilityHidden(r != 0)
                            .accessibilityLabel("Drop disk in column \(c + 1)")
                            .accessibilityValue(columnAvailable ? "Column available" : "Column full")
                            .accessibilityHint("Drops your disk into the lowest available space in this column.")
                        }
                    }
                }
            }
            .padding(6)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(session.boardTheme.frameBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(markingColor, lineWidth: highContrast ? 2.5 : 2)
                    )
            )
        }
    }
}

// MARK: - 9. Dots & Boxes (4x4 boxes = 5x5 dots)
private struct DotsAndBoxesBoardView: View {
    @ObservedObject var session: RoomBoardSession
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let step = side / 4.4
            let offset = step * 0.2
            let highContrast = accessibilityContrast == .increased
            let markingColor = session.boardTheme.markingColor(isDark: colorScheme == .dark, highContrast: highContrast)
            ZStack {
                // Claimed boxes
                ForEach(0..<4, id: \.self) { r in
                    ForEach(0..<4, id: \.self) { c in
                        let owner = session.snapshot.boardCells[safe: r * 4 + c] ?? -1
                        if owner >= 0 {
                            RoundedRectangle(cornerRadius: 6)
                                .fill(seatColor(owner).opacity(0.30))
                                .frame(width: step - 8, height: step - 8)
                                .overlay(RoundedRectangle(cornerRadius: 6).stroke(seatColor(owner).opacity(0.55), lineWidth: 1))
                                .overlay(Text("S\(owner + 1)").font(.caption.bold()).foregroundStyle(seatColor(owner)))
                                .position(x: offset + (CGFloat(c) + 0.5) * step, y: offset + (CGFloat(r) + 0.5) * step)
                        }
                    }
                }

                // Horizontal edges
                ForEach(0...4, id: \.self) { r in
                    ForEach(0..<4, id: \.self) { c in
                        let key = "h_\(r)_\(c)"
                        let owner = session.snapshot.edgeOwners[key]
                        Button {
                            session.handleEdgeTap(key)
                        } label: {
                            ZStack {
                                Capsule()
                                    .fill(owner.map(seatColor) ?? markingColor)
                                    .frame(width: step - 12, height: highContrast ? 9 : 8)
                                    .overlay(Capsule().strokeBorder(colorScheme == .dark ? Color.white.opacity(0.85) : Color.black.opacity(0.55), lineWidth: 0.8))
                            }
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .disabled(owner != nil)
                        .accessibilityLabel("Horizontal edge, row \(r + 1), column \(c + 1)")
                        .accessibilityValue(owner.map { "Claimed by seat \($0 + 1)" } ?? "Available")
                        .accessibilityHint(owner == nil ? "Draw this edge." : "This edge is already claimed.")
                        .position(x: offset + (CGFloat(c) + 0.5) * step, y: offset + CGFloat(r) * step)
                    }
                }

                // Vertical edges
                ForEach(0..<4, id: \.self) { r in
                    ForEach(0...4, id: \.self) { c in
                        let key = "v_\(r)_\(c)"
                        let owner = session.snapshot.edgeOwners[key]
                        Button {
                            session.handleEdgeTap(key)
                        } label: {
                            ZStack {
                                Capsule()
                                    .fill(owner.map(seatColor) ?? markingColor)
                                    .frame(width: highContrast ? 9 : 8, height: step - 12)
                                    .overlay(Capsule().strokeBorder(colorScheme == .dark ? Color.white.opacity(0.85) : Color.black.opacity(0.55), lineWidth: 0.8))
                            }
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .disabled(owner != nil)
                        .accessibilityLabel("Vertical edge, row \(r + 1), column \(c + 1)")
                        .accessibilityValue(owner.map { "Claimed by seat \($0 + 1)" } ?? "Available")
                        .accessibilityHint(owner == nil ? "Draw this edge." : "This edge is already claimed.")
                        .position(x: offset + CGFloat(c) * step, y: offset + (CGFloat(r) + 0.5) * step)
                    }
                }

                // Dots
                ForEach(0...4, id: \.self) { r in
                    ForEach(0...4, id: \.self) { c in
                        Circle()
                            .fill(markingColor)
                            .frame(width: highContrast ? 13 : 12, height: highContrast ? 13 : 12)
                            .overlay(Circle().strokeBorder(colorScheme == .dark ? Color.white : Color.black.opacity(0.7), lineWidth: 1))
                            .shadow(color: .black.opacity(0.3), radius: 1, x: 0, y: 1)
                            .position(x: offset + CGFloat(c) * step, y: offset + CGFloat(r) * step)
                    }
                }
            }
        }
    }
}

// MARK: - 10. Checkers (8x8)
private struct CheckersBoardView: View {
    @ObservedObject var session: RoomBoardSession
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let cell = side / 8.0
            let highContrast = accessibilityContrast == .increased
            let targetFill = session.boardTheme.moveTargetFill(highContrast: highContrast)
            let targetOutline = session.boardTheme.moveTargetOutline(isDark: colorScheme == .dark, highContrast: highContrast)
            VStack(spacing: 0) {
                ForEach(0..<8, id: \.self) { r in
                    HStack(spacing: 0) {
                        ForEach(0..<8, id: \.self) { c in
                            let idx = r * 8 + c
                            let val = session.snapshot.boardCells[safe: idx] ?? 0
                            let pieceName = val == 0 ? "empty square" : "Seat \(val > 0 ? 1 : 2) \(abs(val) == 2 ? "king" : "checker")"
                            let isDark = (r + c) % 2 == 1
                            let isTarget = session.legalTargets.contains(idx) || session.hintTargetCell == idx
                            let isSelected = session.selectedCell == idx
                            Button {
                                session.handleTap(cell: idx)
                            } label: {
                                ZStack {
                                    Rectangle()
                                        .fill(isTarget ? targetFill : (isDark ? session.boardTheme.darkCell : session.boardTheme.lightCell))
                                        .overlay {
                                            if isTarget {
                                                Rectangle().stroke(targetOutline, lineWidth: highContrast ? 2.5 : 2)
                                            }
                                        }
                                    if val != 0 {
                                        RoomBoardPieceToken(color: val > 0 ? seatColor(0) : seatColor(1), size: cell * 0.76, boardTheme: session.boardTheme, style: .standard, isSelected: isSelected, isKing: abs(val) == 2)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                            .disabled(!isTarget && (val == 0 || (session.snapshot.currentSeat == 0 ? val < 0 : val > 0)))
                            .accessibilityLabel("\(pieceName), row \(r + 1), column \(c + 1)")
                            .accessibilityValue(isSelected ? "Selected" : (isTarget ? "Legal destination" : "Not selected"))
                            .accessibilityHint(isTarget ? "Move the selected checker here." : (val == 0 ? "Unavailable square." : "Select this checker to move."))
                        }
                    }
                }
            }
        }
    }
}

// MARK: - 11. Backgammon (24 Points)
private struct BackgammonBoardView: View {
    @ObservedObject var session: RoomBoardSession
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast

    private var markingColor: Color {
        session.boardTheme.markingColor(isDark: colorScheme == .dark, highContrast: accessibilityContrast == .increased)
    }

    private var targetFill: Color {
        session.boardTheme.moveTargetFill(highContrast: accessibilityContrast == .increased)
    }

    private var targetOutline: Color {
        session.boardTheme.moveTargetOutline(isDark: colorScheme == .dark, highContrast: accessibilityContrast == .increased)
    }

    var body: some View {
        VStack(spacing: 8) {
            // Top 12 points (12..23)
            HStack(spacing: 2) {
                ForEach(12..<24, id: \.self) { pt in
                    pointColumn(pt: pt, top: true)
                }
            }
            // Bar & Off summary
            HStack {
                Text("Bar S1: \(session.snapshot.extraData["bar0"] ?? 0) • Off: \(session.snapshot.extraData["off0"] ?? 0)")
                Spacer()
                Text("Bar S2: \(session.snapshot.extraData["bar1"] ?? 0) • Off: \(session.snapshot.extraData["off1"] ?? 0)")
            }
            .font(.caption2.bold())
            .padding(.horizontal, 6)
            // Bottom 12 points (11 down to 0)
            HStack(spacing: 2) {
                ForEach((0..<12).reversed(), id: \.self) { pt in
                    pointColumn(pt: pt, top: false)
                }
            }
        }
    }

    private func pointColumn(pt: Int, top: Bool) -> some View {
        let val = session.snapshot.boardCells[safe: pt] ?? 0
        let count = abs(val)
        let owner = val > 0 ? 0 : 1
        let isTarget = session.legalTargets.contains(pt) || session.hintTargetCell == pt
        let isSelected = session.selectedCell == pt
        let isCurrentPiece = count > 0 && (session.snapshot.currentSeat == 0 ? val > 0 : val < 0)
        return Button {
            session.handleTap(cell: pt)
        } label: {
            VStack(spacing: 2) {
                if !top { Spacer() }
                ForEach(0..<min(count, 5), id: \.self) { _ in
                    RoomBoardPieceToken(color: seatColor(owner), size: 18, boardTheme: session.boardTheme, style: .standard, isSelected: isSelected)
                }
                if count > 5 {
                    Text("+\(count - 5)").font(.system(size: 9, weight: .bold))
                }
                if top { Spacer() }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                BackgammonPointTriangle(pointsDown: top)
                    .fill(isTarget ? targetFill : (pt % 2 == 0 ? session.boardTheme.darkCell.opacity(0.68) : session.boardTheme.lightCell.opacity(0.56)))
                    .overlay(BackgammonPointTriangle(pointsDown: top).stroke(markingColor.opacity(0.8), lineWidth: accessibilityContrast == .increased ? 1.5 : 1.0))
                    .overlay {
                        if isTarget {
                            BackgammonPointTriangle(pointsDown: top).stroke(targetOutline, lineWidth: accessibilityContrast == .increased ? 2.5 : 2)
                        }
                    }
            )
        }
        .buttonStyle(.plain)
        .disabled(!isTarget && !isCurrentPiece)
        .accessibilityLabel("Backgammon point \(pt + 1), seat \(owner + 1), \(count) checkers")
        .accessibilityValue(isSelected ? "Selected" : (isTarget ? "Legal destination" : (isCurrentPiece ? "Your checkers" : "Unavailable this turn")))
        .accessibilityHint(isCurrentPiece ? "Select this point, then choose a legal destination." : (isTarget ? "Move the selected checker here." : "Unavailable this turn."))
    }
}

// MARK: - 12. Fox & Geese (33-point Cross)
private struct FoxAndGeeseBoardView: View {
    @ObservedObject var session: RoomBoardSession
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let step = side / 7.0
            let highContrast = accessibilityContrast == .increased
            let markingColor = session.boardTheme.markingColor(isDark: colorScheme == .dark, highContrast: highContrast)
            let targetFill = session.boardTheme.moveTargetFill(highContrast: highContrast)
            let targetOutline = session.boardTheme.moveTargetOutline(isDark: colorScheme == .dark, highContrast: highContrast)
            ZStack {
                ForEach(0..<33, id: \.self) { i in
                    let p1 = RoomBoardLayouts.foxCrossPoints[i]
                    ForEach(RoomBoardLayouts.foxCrossNeighbors(of: i), id: \.self) { j in
                        if i < j {
                            let p2 = RoomBoardLayouts.foxCrossPoints[j]
                            let linePath = Path { path in
                                path.move(to: CGPoint(x: (CGFloat(p1.x) + 0.5) * step, y: (CGFloat(p1.y) + 0.5) * step))
                                path.addLine(to: CGPoint(x: (CGFloat(p2.x) + 0.5) * step, y: (CGFloat(p2.y) + 0.5) * step))
                            }
                            linePath
                                .stroke(Color.black.opacity(0.32), style: StrokeStyle(lineWidth: highContrast ? 4.5 : 4.0, lineCap: .round))
                            linePath
                                .stroke(markingColor, style: StrokeStyle(lineWidth: highContrast ? 3 : 2.5, lineCap: .round))
                        }
                    }
                }

                ForEach(0..<33, id: \.self) { idx in
                    let pt = RoomBoardLayouts.foxCrossPoints[idx]
                    let val = session.snapshot.boardCells[safe: idx] ?? -1
                    let isTarget = session.legalTargets.contains(idx) || session.hintTargetCell == idx
                    let isSelected = session.selectedCell == idx
                    Button {
                        session.handleTap(cell: idx)
                    } label: {
                        ZStack {
                            Circle()
                                .fill(isTarget ? targetFill : markingColor.opacity(0.82))
                                .frame(width: step * 0.42, height: step * 0.42)
                                .overlay(
                                    Circle()
                                        .strokeBorder(isTarget ? targetOutline : Color.white.opacity(0.9), lineWidth: isTarget ? (highContrast ? 2.5 : 2) : (highContrast ? 2 : 1.2))
                                )
                            if val == 0 {
                                RoomBoardPieceToken(color: Color(red: 0.92, green: 0.92, blue: 0.95), size: step * 0.72, boardTheme: session.boardTheme, style: .goose, isSelected: isSelected, label: "G", isLightPiece: true)
                            } else if val == 1 {
                                RoomBoardPieceToken(color: seatColor(0), size: step * 0.78, boardTheme: session.boardTheme, style: .fox, isSelected: isSelected, label: "F")
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(!isTarget && val != (session.snapshot.currentSeat == 0 ? 0 : 1))
                    .accessibilityLabel(val == 0 ? "Empty Fox and Geese point \(idx + 1)" : (val == 1 ? "Fox at point \(idx + 1)" : "Goose at point \(idx + 1)"))
                    .accessibilityValue(isSelected ? "Selected" : (isTarget ? "Legal destination" : "Not selected"))
                    .accessibilityHint(isTarget ? "Move the selected piece here." : "Select your piece to reveal legal destinations.")
                    .position(x: (CGFloat(pt.x) + 0.5) * step, y: (CGFloat(pt.y) + 0.5) * step)
                }
            }
        }
    }
}

private struct BackgammonPointTriangle: Shape {
    let pointsDown: Bool

    func path(in rect: CGRect) -> Path {
        var path = Path()
        if pointsDown {
            path.move(to: CGPoint(x: rect.minX + 1, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX - 1, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY - 2))
        } else {
            path.move(to: CGPoint(x: rect.minX + 1, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.maxX - 1, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.minY + 2))
        }
        path.closeSubpath()
        return path
    }
}
