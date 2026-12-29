import SwiftUI
import RoomBoardKit
#if canImport(UIKit)
import UIKit
#endif

private enum Wave2Palette {
    static let gold = Color(red: 0.88, green: 0.72, blue: 0.34)
    static let feltDark = Color(red: 0.08, green: 0.14, blue: 0.13)

    static func seatColor(_ seat: Int) -> Color {
        switch seat {
        case 0: return Color(red: 0.94, green: 0.89, blue: 0.78)
        case 1: return Color(red: 0.16, green: 0.18, blue: 0.22)
        case 2: return Color(red: 0.78, green: 0.26, blue: 0.24)
        default: return Color(red: 0.20, green: 0.56, blue: 0.58)
        }
    }

    static func cellColor(theme: RoomBoardTheme, row: Int, column: Int) -> Color {
        (row + column).isMultiple(of: 2) ? theme.lightCell : theme.darkCell
    }

    static func boardTextColor(theme: RoomBoardTheme) -> Color {
        theme == .midnightFelt ? .white : theme.darkCell
    }
}

private enum Wave2BoardSizing {
    static func cellSize(
        in size: CGSize,
        columns: Int,
        rows: Int,
        columnSpacing: CGFloat = 0,
        rowSpacing: CGFloat = 0,
        verticalInset: CGFloat = 0,
        maximumCellSize: CGFloat = 88
    ) -> CGFloat {
        guard columns > 0, rows > 0, size.width.isFinite, size.height.isFinite else { return 1 }

        let usableWidth = max(1, size.width - CGFloat(columns - 1) * columnSpacing)
        let usableHeight = max(1, size.height - verticalInset - CGFloat(rows - 1) * rowSpacing)
        return max(1, min(maximumCellSize, usableWidth / CGFloat(columns), usableHeight / CGFloat(rows)))
    }
}

private struct Wave2Asset: View {
    let assetName: String
    let size: CGFloat
    let fallbackSystemName: String
    let fallbackColor: Color

    var body: some View {
        #if canImport(UIKit)
        if UIImage(named: assetName) != nil {
            Image(assetName)
                .resizable()
                .scaledToFit()
                .frame(width: size, height: size)
        } else {
            Image(systemName: fallbackSystemName)
                .resizable()
                .scaledToFit()
                .frame(width: size * 0.78, height: size * 0.78)
                .foregroundStyle(fallbackColor)
        }
        #else
        Image(systemName: fallbackSystemName)
            .resizable()
            .scaledToFit()
            .frame(width: size * 0.78, height: size * 0.78)
            .foregroundStyle(fallbackColor)
        #endif
    }
}

private struct Wave2Token: View {
    let seat: Int
    let size: CGFloat
    let theme: RoomBoardTheme
    var isSelected: Bool = false

    var body: some View {
        RoomBoardPieceToken(
            color: Wave2Palette.seatColor(seat),
            size: size,
            boardTheme: theme,
            isSelected: isSelected,
            isLightPiece: seat == 0
        )
    }
}

private struct UrTetrahedralDiceTray: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let faces: [Int]
    let rollSequence: Int
    @State private var displayedFaces = [0, 0, 0, 0]
    @State private var rotations = [Double](repeating: 0, count: 4)

    var body: some View {
        HStack(spacing: 7) {
            ForEach(0..<4, id: \.self) { index in
                UrTetrahedralDie(marked: displayedFaces[index] == 1, rotation: rotations[index])
                    .frame(width: 34, height: 34)
            }
        }
        .task(id: rollSequence) {
            await animateRoll()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Four tetrahedral dice")
        .accessibilityValue(rollSequence > 0 ? "Roll total \(faces.reduce(0, +))" : "Ready to roll")
    }

    @MainActor
    private func animateRoll() async {
        guard rollSequence > 0, !reduceMotion else {
            displayedFaces = faces
            return
        }

        for _ in 0..<9 {
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.12)) {
                displayedFaces = (0..<4).map { _ in Int.random(in: 0...1) }
                rotations = rotations.map { $0 + Double(Int.random(in: 120...300)) }
            }
            try? await Task.sleep(nanoseconds: 90_000_000)
        }

        guard !Task.isCancelled else { return }
        withAnimation(.spring(response: 0.32, dampingFraction: 0.58)) {
            displayedFaces = faces
            rotations = rotations.map { $0.truncatingRemainder(dividingBy: 360) }
        }
    }
}

private struct UrTetrahedralDie: View {
    let marked: Bool
    let rotation: Double

    var body: some View {
        Canvas { context, size in
            let top = CGPoint(x: size.width * 0.5, y: size.height * 0.08)
            let left = CGPoint(x: size.width * 0.08, y: size.height * 0.82)
            let right = CGPoint(x: size.width * 0.92, y: size.height * 0.82)
            let center = CGPoint(x: size.width * 0.5, y: size.height * 0.54)

            var leftFacet = Path()
            leftFacet.move(to: top)
            leftFacet.addLine(to: left)
            leftFacet.addLine(to: center)
            leftFacet.closeSubpath()

            var rightFacet = Path()
            rightFacet.move(to: top)
            rightFacet.addLine(to: center)
            rightFacet.addLine(to: right)
            rightFacet.closeSubpath()

            var lowerFacet = Path()
            lowerFacet.move(to: left)
            lowerFacet.addLine(to: right)
            lowerFacet.addLine(to: center)
            lowerFacet.closeSubpath()

            var outline = Path()
            outline.move(to: top)
            outline.addLine(to: right)
            outline.addLine(to: left)
            outline.closeSubpath()

            let ivory = Color(red: 0.94, green: 0.88, blue: 0.72)
            let gold = Color(red: 0.80, green: 0.59, blue: 0.22)
            context.fill(leftFacet, with: .color(marked ? gold : ivory))
            context.fill(rightFacet, with: .color(Color(red: 0.79, green: 0.68, blue: 0.48)))
            context.fill(lowerFacet, with: .color(Color(red: 0.60, green: 0.46, blue: 0.27)))
            context.stroke(outline, with: .color(Color(red: 0.30, green: 0.22, blue: 0.12)), lineWidth: 1.4)

            if marked {
                let pip = CGRect(x: size.width * 0.39, y: size.height * 0.31, width: size.width * 0.22, height: size.height * 0.22)
                context.fill(Path(ellipseIn: pip), with: .color(.white.opacity(0.92)))
            }
        }
        .rotation3DEffect(.degrees(rotation), axis: (x: 1, y: 0.62, z: 0.18))
        .shadow(color: .black.opacity(0.24), radius: 2, x: 0, y: 1.5)
        .accessibilityHidden(true)
    }
}

// MARK: - 13. Hnefatafl (11x11 Viking King's Table)
struct HnefataflBoardView: View {
    @ObservedObject var session: RoomBoardSession
    @Environment(\.roomBoardAvailableSize) private var availableSize

    var body: some View {
        let cells = session.snapshot.boardCells
        let tile = Wave2BoardSizing.cellSize(
            in: availableSize,
            columns: 11,
            rows: 11,
            verticalInset: 42,
            maximumCellSize: 64
        )

        VStack(spacing: 10) {
            HStack(spacing: 16) {
                Label("Attackers: \(cells.filter { $0 == 0 }.count)", systemImage: "shield.fill")
                    .foregroundStyle(.red)
                Label("Defenders: \(cells.filter { $0 == 1 }.count)", systemImage: "shield.lefthalf.filled")
                    .foregroundStyle(Wave2Palette.gold)
                Label(cells.contains(2) ? "King Active" : "King Captured", systemImage: "crown.fill")
                    .foregroundStyle(.yellow)
            }
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(session.boardTheme.boardFelt.opacity(0.88), in: Capsule())

            ZStack {
                VStack(spacing: 0) {
                    ForEach(0..<11, id: \.self) { r in
                        HStack(spacing: 0) {
                            ForEach(0..<11, id: \.self) { c in
                                let idx = r * 11 + c
                                let val = cells[safe: idx] ?? -1
                                let isCorner = RoomBoardLayouts.hnefataflCorners.contains(idx)
                                let isCenter = idx == RoomBoardLayouts.hnefataflCenter
                                let isSelected = session.selectedCell == idx
                                let isTarget = session.legalTargets.contains(idx)

                                Button {
                                    session.handleTap(cell: idx)
                                } label: {
                                    ZStack {
                                        Rectangle()
                                            .fill(
                                                isCorner ? session.boardTheme.primaryTrim.opacity(0.44) :
                                                isCenter ? session.boardTheme.primaryTrim.opacity(0.30) :
                                                Wave2Palette.cellColor(theme: session.boardTheme, row: r, column: c)
                                            )
                                            .overlay(Rectangle().stroke(session.boardTheme.primaryTrim.opacity(0.35), lineWidth: 0.5))

                                        if isCorner || isCenter {
                                            Image(systemName: isCenter ? "crown" : "xmark")
                                                .font(.system(size: tile * 0.36, weight: .bold))
                                                .foregroundStyle(session.boardTheme.primaryTrim)
                                        }

                                        if val == 0 {
                                            Wave2Token(seat: 1, size: tile * 0.72, theme: session.boardTheme, isSelected: isSelected)
                                        } else if val == 1 {
                                            Wave2Token(seat: 0, size: tile * 0.72, theme: session.boardTheme, isSelected: isSelected)
                                        } else if val == 2 {
                                            Wave2Asset(
                                                assetName: "InGame_VikingKing",
                                                size: tile * 0.84,
                                                fallbackSystemName: "crown.fill",
                                                fallbackColor: Wave2Palette.gold
                                            )
                                            .overlay(
                                                Circle()
                                                    .stroke(isSelected ? Color.yellow : Color.clear, lineWidth: 2.5)
                                            )
                                        }

                                        if isTarget {
                                            Circle()
                                                .fill(Color.green.opacity(0.75))
                                                .frame(width: tile * 0.32, height: tile * 0.32)
                                        }
                                    }
                                    .frame(width: tile, height: tile)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Row \(r + 1), column \(c + 1), \(hnefataflOccupantName(val))")
                                .accessibilityValue(isSelected ? "Selected" : (isTarget ? "Legal destination" : ""))
                                .accessibilityHint(isTarget ? "Moves the selected piece to this square." : "Select a piece or a legal destination.")
                            }
                        }
                    }
                }
            }
            .frame(width: tile * 11, height: tile * 11)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func hnefataflOccupantName(_ value: Int) -> String {
        switch value {
        case 0: return "attacker"
        case 1: return "defender"
        case 2: return "king"
        default: return "empty"
        }
    }
}

// MARK: - 14. Royal Game of Ur (20-Square Mesopotamian Race)
struct RoyalGameOfUrBoardView: View {
    @ObservedObject var session: RoomBoardSession
    @Environment(\.roomBoardAvailableSize) private var availableSize

    private let layout: [[Int?]] = [
        [4, 3, 2, 1, nil, nil, 14, 13],
        [5, 6, 7, 8, 9, 10, 11, 12],
        [4, 3, 2, 1, nil, nil, 14, 13]
    ]

    var body: some View {
        let cells = session.snapshot.boardCells
        let cellSize = Wave2BoardSizing.cellSize(
            in: availableSize,
            columns: 8,
            rows: 3,
            columnSpacing: 4,
            rowSpacing: 4,
            verticalInset: 120,
            maximumCellSize: 76
        )
        let roll = session.snapshot.lastDice.first ?? 0
        let rollSequence = session.snapshot.extraData["urRollSequence"] ?? 0
        let diceFaces = (0..<4).map { session.snapshot.extraData["urDieFace\($0)"] ?? 0 }
        let needsRoll = (session.snapshot.extraData["needsRoll"] ?? 1) == 1
        let legal = RoomRulesEngine.legalTargets(in: session.snapshot, from: nil)

        VStack(spacing: 14) {
            HStack(spacing: 16) {
                urPlayerSummary(seat: 0, label: "Seat 1", cells: cells, canEnter: session.snapshot.currentSeat == 0 && !needsRoll && (0..<7).contains(where: { cells[safe: $0] == 0 && legal.contains($0) })) {
                    if let t = (0..<7).first(where: { cells[safe: $0] == 0 && legal.contains($0) }) { session.handleTap(cell: t) }
                }
                urPlayerSummary(seat: 1, label: "Seat 2", cells: cells, canEnter: session.snapshot.currentSeat == 1 && !needsRoll && (7..<14).contains(where: { cells[safe: $0] == 0 && legal.contains($0 - 7) })) {
                    if let t = (7..<14).first(where: { cells[safe: $0] == 0 && legal.contains($0 - 7) }) { session.handleTap(cell: t - 7) }
                }
            }

            HStack(spacing: 10) {
                UrTetrahedralDiceTray(faces: diceFaces, rollSequence: rollSequence)
                Text(rollSequence > 0 ? "Tetrahedral Roll: \(roll)" : "Ready to roll")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Wave2Palette.boardTextColor(theme: session.boardTheme))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(session.boardTheme.boardFelt.opacity(0.88), in: Capsule())
            .accessibilityElement(children: .combine)

            VStack(spacing: 4) {
                ForEach(0..<3, id: \.self) { r in
                    HStack(spacing: 4) {
                        ForEach(0..<8, id: \.self) { c in
                            if let step = layout[r][c] {
                                let isRosette = RoomBoardLayouts.urRosettes.contains(step)
                                let occupantToken: (seat: Int, token: Int)? = {
                                    if r == 0 {
                                        if let t = (0..<7).first(where: { cells[safe: $0] == step }) { return (0, t) }
                                        return nil
                                    } else if r == 2 {
                                        if let t = (7..<14).first(where: { cells[safe: $0] == step }) { return (1, t - 7) }
                                        return nil
                                    } else {
                                        if let t = (0..<7).first(where: { cells[safe: $0] == step }) { return (0, t) }
                                        if let t = (7..<14).first(where: { cells[safe: $0] == step }) { return (1, t - 7) }
                                        return nil
                                    }
                                }()
                                let isClickable = occupantToken?.seat == session.snapshot.currentSeat && !needsRoll && occupantToken.map { legal.contains($0.token) } == true

                                Button {
                                    if isClickable, let token = occupantToken?.token { session.handleTap(cell: token) }
                                } label: {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(isRosette ? session.boardTheme.primaryTrim.opacity(0.55) : session.boardTheme.lightCell)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 8)
                                                    .stroke(isClickable ? Color.green : session.boardTheme.primaryTrim.opacity(0.7), lineWidth: isClickable ? 2.5 : 1)
                                            )

                                        if isRosette {
                                            Wave2Asset(
                                                assetName: "InGame_UrRosette",
                                                size: cellSize * 0.72,
                                                fallbackSystemName: "sun.max.fill",
                                                fallbackColor: Wave2Palette.gold.opacity(0.75)
                                            )
                                        } else {
                                            Text("\(step)")
                                                .font(.caption2.monospacedDigit())
                                                .foregroundStyle(Wave2Palette.boardTextColor(theme: session.boardTheme).opacity(0.72))
                                        }

                                        if let occ = occupantToken?.seat {
                                            Wave2Token(seat: occ, size: cellSize * 0.68, theme: session.boardTheme, isSelected: isClickable)
                                        }
                                    }
                                    .frame(width: cellSize, height: cellSize)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Track square \(step), \(occupantToken.map { "Seat \($0.seat + 1) piece" } ?? "empty")")
                                .accessibilityValue(isClickable ? "Legal move" : "")
                            } else {
                                Color.clear.frame(width: cellSize, height: cellSize)
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder
    private func urPlayerSummary(seat: Int, label: String, cells: [Int], canEnter: Bool, onEnter: @escaping () -> Void) -> some View {
        let range = seat == 0 ? (0..<7) : (7..<14)
        let reserve = range.filter { cells[safe: $0] == 0 }.count
        let exited = range.filter { cells[safe: $0] == 15 }.count

        HStack(spacing: 8) {
            Wave2Token(seat: seat, size: 22, theme: session.boardTheme, isSelected: canEnter)
            VStack(alignment: .leading, spacing: 2) {
                Text(label).font(.caption.bold()).foregroundStyle(.white)
                Text("Home: \(reserve) • Safe: \(exited)/7").font(.caption2).foregroundStyle(.white.opacity(0.75))
            }
            if canEnter {
                Button("Enter") { onEnter() }
                    .buttonStyle(.borderedProminent)
                    .tint(Wave2Palette.gold)
                    .controlSize(.mini)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.black.opacity(0.3), in: RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - 15. Senet (3x10 Egyptian Passing Race)
struct SenetBoardView: View {
    @ObservedObject var session: RoomBoardSession
    @Environment(\.roomBoardAvailableSize) private var availableSize

    private func squareFor(row: Int, col: Int) -> Int {
        switch row {
        case 0: return col + 1
        case 1: return 20 - col
        default: return 21 + col
        }
    }

    var body: some View {
        let cells = session.snapshot.boardCells
        let cellSize = Wave2BoardSizing.cellSize(
            in: availableSize,
            columns: 10,
            rows: 3,
            columnSpacing: 4,
            rowSpacing: 4,
            verticalInset: 78,
            maximumCellSize: 88
        )
        let roll = session.snapshot.lastDice.first ?? 0
        let needsRoll = (session.snapshot.extraData["needsRoll"] ?? 1) == 1
        let legal = RoomRulesEngine.legalTargets(in: session.snapshot, from: nil)

        VStack(spacing: 12) {
            HStack(spacing: 18) {
                let s0Exit = (0..<5).filter { cells[safe: $0] == 31 }.count
                let s1Exit = (5..<10).filter { cells[safe: $0] == 31 }.count
                Label("Seat 1 Exited: \(s0Exit)/5", systemImage: "figure.walk")
                    .foregroundStyle(Wave2Palette.gold)
                Label("Seat 2 Exited: \(s1Exit)/5", systemImage: "figure.walk")
                    .foregroundStyle(.cyan)
            }
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(session.boardTheme.boardFelt.opacity(0.88), in: Capsule())

            if !needsRoll {
                Text("Throw-Sticks Roll: \(roll)")
                    .font(.headline)
                    .foregroundStyle(Wave2Palette.boardTextColor(theme: session.boardTheme))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(session.boardTheme.boardFelt.opacity(0.88), in: Capsule())
            }

            VStack(spacing: 4) {
                ForEach(0..<3, id: \.self) { r in
                    HStack(spacing: 4) {
                        ForEach(0..<10, id: \.self) { c in
                            let sq = squareFor(row: r, col: c)
                            let occToken: (seat: Int, token: Int)? = {
                                if (0..<5).contains(where: { cells[safe: $0] == sq }), let t = (0..<5).first(where: { cells[safe: $0] == sq }) { return (0, t) }
                                if (5..<10).contains(where: { cells[safe: $0] == sq }), let t = (5..<10).first(where: { cells[safe: $0] == sq }) { return (1, t - 5) }
                                return nil
                            }()
                            let isClickable = occToken?.seat == session.snapshot.currentSeat && !needsRoll && occToken.map { legal.contains($0.token) } == true
                            let glyph: String? = {
                                switch sq {
                                case RoomBoardLayouts.senetRebirth: return "☥"
                                case RoomBoardLayouts.senetHappiness: return "★"
                                case RoomBoardLayouts.senetWater: return "≈"
                                case 28, 29, 30: return "◈"
                                default: return nil
                                }
                            }()

                            Button {
                                if isClickable, let token = occToken?.token { session.handleTap(cell: token) }
                            } label: {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(
                                            sq == RoomBoardLayouts.senetWater ? session.boardTheme.primaryTrim.opacity(0.55) :
                                            (sq >= 26 ? session.boardTheme.primaryTrim.opacity(0.38) : Wave2Palette.cellColor(theme: session.boardTheme, row: r, column: c))
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 6)
                                                .stroke(isClickable ? Color.green : session.boardTheme.primaryTrim.opacity(0.7), lineWidth: isClickable ? 2.5 : 1)
                                        )

                                    if let glyph {
                                        Text(glyph)
                                            .font(.caption.bold())
                                            .foregroundStyle(Wave2Palette.boardTextColor(theme: session.boardTheme))
                                    } else {
                                        Text("\(sq)")
                                            .font(.system(size: max(9, cellSize * 0.18)).monospacedDigit())
                                            .foregroundStyle(Wave2Palette.boardTextColor(theme: session.boardTheme).opacity(0.72))
                                    }

                                    if let occSeat = occToken?.seat {
                                        Wave2Token(seat: occSeat, size: cellSize * 0.68, theme: session.boardTheme, isSelected: isClickable)
                                    }
                                }
                                .frame(width: cellSize, height: cellSize)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Square \(sq), \(occToken.map { "Seat \($0.seat + 1) piece" } ?? "empty")")
                            .accessibilityValue(isClickable ? "Legal move" : "")
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - 16. Fanorona (9x5 Intersecting Line Board)
struct FanoronaBoardView: View {
    @ObservedObject var session: RoomBoardSession
    @Environment(\.roomBoardAvailableSize) private var availableSize

    var body: some View {
        let cells = session.snapshot.boardCells
        let step = Wave2BoardSizing.cellSize(
            in: availableSize,
            columns: 9,
            rows: 5,
            verticalInset: 40,
            maximumCellSize: 96
        )
        let pad = step * 0.5
        let width = step * 8
        let height = step * 4

        VStack(spacing: 10) {
            HStack(spacing: 18) {
                Label("White: \(cells.filter { $0 == 0 }.count)", systemImage: "circle.fill")
                    .foregroundStyle(.white)
                Label("Black: \(cells.filter { $0 == 1 }.count)", systemImage: "circle.fill")
                    .foregroundStyle(.gray)
            }
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(session.boardTheme.boardFelt.opacity(0.88), in: Capsule())

            ZStack {
                Canvas { ctx, _ in
                    var path = Path()
                    for r in 0..<5 {
                        let y = pad + CGFloat(r) * step
                        path.move(to: CGPoint(x: pad, y: y))
                        path.addLine(to: CGPoint(x: pad + width, y: y))
                    }
                    for c in 0..<9 {
                        let x = pad + CGFloat(c) * step
                        path.move(to: CGPoint(x: x, y: pad))
                        path.addLine(to: CGPoint(x: x, y: pad + height))
                    }
                    for r in 0..<4 {
                        for c in 0..<8 {
                            let x0 = pad + CGFloat(c) * step
                            let y0 = pad + CGFloat(r) * step
                            if (r + c) % 2 == 0 {
                                path.move(to: CGPoint(x: x0, y: y0))
                                path.addLine(to: CGPoint(x: x0 + step, y: y0 + step))
                            } else {
                                path.move(to: CGPoint(x: x0 + step, y: y0))
                                path.addLine(to: CGPoint(x: x0, y: y0 + step))
                            }
                        }
                    }
                    ctx.stroke(path, with: .color(session.boardTheme.markingColor(isDark: false, highContrast: false)), lineWidth: 1.5)
                }

                ForEach(0..<45, id: \.self) { idx in
                    let r = idx / 9
                    let c = idx % 9
                    let val = cells[safe: idx] ?? -1
                    let isSelected = session.selectedCell == idx
                    let isTarget = session.legalTargets.contains(idx)

                    Button {
                        session.handleTap(cell: idx)
                    } label: {
                        ZStack {
                            Circle()
                                .fill(isTarget ? Color.green.opacity(0.7) : Color.clear)
                                .frame(width: step * 0.45, height: step * 0.45)

                            if val >= 0 {
                                Wave2Token(seat: val, size: step * 0.68, theme: session.boardTheme, isSelected: isSelected)
                            } else {
                                Circle()
                                    .fill(session.boardTheme.primaryTrim.opacity(0.75))
                                    .frame(width: max(5, step * 0.12), height: max(5, step * 0.12))
                            }
                        }
                        .frame(width: step * 0.85, height: step * 0.85)
                    }
                    .buttonStyle(.plain)
                    .position(x: pad + CGFloat(c) * step, y: pad + CGFloat(r) * step)
                    .accessibilityLabel("Row \(r + 1), column \(c + 1), \(val < 0 ? "empty" : (val == 0 ? "White piece" : "Black piece"))")
                    .accessibilityValue(isSelected ? "Selected" : (isTarget ? "Legal destination" : ""))
                }
            }
            .frame(width: width + pad * 2, height: height + pad * 2)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - 17. Surakarta (6x6 Corner Loop Board)
struct SurakartaBoardView: View {
    @ObservedObject var session: RoomBoardSession
    @Environment(\.roomBoardAvailableSize) private var availableSize

    var body: some View {
        let cells = session.snapshot.boardCells
        let step = Wave2BoardSizing.cellSize(
            in: availableSize,
            columns: 7,
            rows: 7,
            verticalInset: 42,
            maximumCellSize: 112
        )
        let gridSize = step * 5
        let pad = step

        VStack(spacing: 10) {
            HStack(spacing: 18) {
                Label("Seat 1: \(cells.filter { $0 == 0 }.count)", systemImage: "circle.fill")
                    .foregroundStyle(Wave2Palette.gold)
                Label("Seat 2: \(cells.filter { $0 == 1 }.count)", systemImage: "circle.fill")
                    .foregroundStyle(.red)
            }
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(session.boardTheme.boardFelt.opacity(0.88), in: Capsule())

            ZStack {
                Canvas { ctx, _ in
                    var grid = Path()
                    for i in 0..<6 {
                        let offset = pad + CGFloat(i) * step
                        grid.move(to: CGPoint(x: pad, y: offset))
                        grid.addLine(to: CGPoint(x: pad + gridSize, y: offset))
                        grid.move(to: CGPoint(x: offset, y: pad))
                        grid.addLine(to: CGPoint(x: offset, y: pad + gridSize))
                    }
                    ctx.stroke(grid, with: .color(session.boardTheme.markingColor(isDark: false, highContrast: false)), lineWidth: 1.5)

                    var loops = Path()
                    let corners: [(CGPoint, Angle, Angle)] = [
                        (CGPoint(x: pad, y: pad), .degrees(90), .degrees(0)),
                        (CGPoint(x: pad + gridSize, y: pad), .degrees(180), .degrees(90)),
                        (CGPoint(x: pad + gridSize, y: pad + gridSize), .degrees(270), .degrees(180)),
                        (CGPoint(x: pad, y: pad + gridSize), .degrees(0), .degrees(270))
                    ]
                    for (center, start, end) in corners {
                        loops.addArc(center: center, radius: step, startAngle: start, endAngle: end, clockwise: false)
                        loops.addArc(center: center, radius: step * 2, startAngle: start, endAngle: end, clockwise: false)
                    }
                    ctx.stroke(loops, with: .color(session.boardTheme.primaryTrim), lineWidth: 2)
                }

                ForEach(0..<36, id: \.self) { idx in
                    let r = idx / 6
                    let c = idx % 6
                    let val = cells[safe: idx] ?? -1
                    let isSelected = session.selectedCell == idx
                    let isTarget = session.legalTargets.contains(idx)

                    Button {
                        session.handleTap(cell: idx)
                    } label: {
                        ZStack {
                            if isTarget {
                                Circle()
                                    .fill(Color.green.opacity(0.72))
                                    .frame(width: step * 0.44, height: step * 0.44)
                            }
                            if val >= 0 {
                                Wave2Token(seat: val, size: step * 0.66, theme: session.boardTheme, isSelected: isSelected)
                            } else {
                                Circle()
                                    .fill(session.boardTheme.primaryTrim.opacity(0.8))
                                    .frame(width: max(5, step * 0.12), height: max(5, step * 0.12))
                            }
                        }
                        .frame(width: step * 0.85, height: step * 0.85)
                    }
                    .buttonStyle(.plain)
                    .position(x: pad + CGFloat(c) * step, y: pad + CGFloat(r) * step)
                    .accessibilityLabel("Row \(r + 1), column \(c + 1), \(val < 0 ? "empty" : "Seat \(val + 1) piece")")
                    .accessibilityValue(isSelected ? "Selected" : (isTarget ? "Legal destination" : ""))
                }
            }
            .frame(width: gridSize + pad * 2, height: gridSize + pad * 2)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - 18. Konane (8x8 Hawaiian Jump-Only)
struct KonaneBoardView: View {
    @ObservedObject var session: RoomBoardSession
    @Environment(\.roomBoardAvailableSize) private var availableSize

    var body: some View {
        let cells = session.snapshot.boardCells
        let tile = Wave2BoardSizing.cellSize(
            in: availableSize,
            columns: 8,
            rows: 8,
            verticalInset: 42,
            maximumCellSize: 72
        )

        VStack(spacing: 10) {
            HStack(spacing: 18) {
                Label("Black: \(cells.filter { $0 == 0 }.count)", systemImage: "circle.fill")
                    .foregroundStyle(.white)
                Label("White: \(cells.filter { $0 == 1 }.count)", systemImage: "circle.fill")
                    .foregroundStyle(Wave2Palette.gold)
            }
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(session.boardTheme.boardFelt.opacity(0.88), in: Capsule())

            VStack(spacing: 0) {
                ForEach(0..<8, id: \.self) { r in
                    HStack(spacing: 0) {
                        ForEach(0..<8, id: \.self) { c in
                            let idx = r * 8 + c
                            let val = cells[safe: idx] ?? -1
                            let isSelected = session.selectedCell == idx
                            let isTarget = session.legalTargets.contains(idx)

                            Button {
                                session.handleTap(cell: idx)
                            } label: {
                                ZStack {
                                    Rectangle()
                                        .fill(Wave2Palette.cellColor(theme: session.boardTheme, row: r, column: c))
                                        .overlay(Rectangle().stroke(session.boardTheme.primaryTrim.opacity(0.35), lineWidth: 0.5))

                                    if val >= 0 {
                                        Wave2Token(seat: val, size: tile * 0.72, theme: session.boardTheme, isSelected: isSelected)
                                    }

                                    if isTarget {
                                        Circle()
                                            .fill(Color.green.opacity(0.75))
                                            .frame(width: tile * 0.34, height: tile * 0.34)
                                    }
                                }
                                .frame(width: tile, height: tile)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Row \(r + 1), column \(c + 1), \(val == 0 ? "Black stone" : (val == 1 ? "White stone" : "empty"))")
                            .accessibilityValue(isSelected ? "Selected" : (isTarget ? "Legal jump destination" : ""))
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - 19. Seega (5x5 Drop + Custodian Capture)
struct SeegaBoardView: View {
    @ObservedObject var session: RoomBoardSession
    @Environment(\.roomBoardAvailableSize) private var availableSize

    var body: some View {
        let cells = session.snapshot.boardCells
        let placed = session.snapshot.extraData["placed"] ?? 0
        let tile = Wave2BoardSizing.cellSize(
            in: availableSize,
            columns: 5,
            rows: 5,
            columnSpacing: 3,
            rowSpacing: 3,
            verticalInset: 42,
            maximumCellSize: 96
        )

        VStack(spacing: 12) {
            Text(placed < 24 ? "Phase 1: Drop (\(placed)/24 placed)" : "Phase 2: Slide & Sandwich")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Wave2Palette.gold)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(session.boardTheme.boardFelt.opacity(0.88), in: Capsule())

            VStack(spacing: 3) {
                ForEach(0..<5, id: \.self) { r in
                    HStack(spacing: 3) {
                        ForEach(0..<5, id: \.self) { c in
                            let idx = r * 5 + c
                            let val = cells[safe: idx] ?? -1
                            let isCenter = idx == 12
                            let isSelected = session.selectedCell == idx
                            let isTarget = session.legalTargets.contains(idx)

                            Button {
                                session.handleTap(cell: idx)
                            } label: {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(isCenter ? session.boardTheme.primaryTrim.opacity(0.48) : Wave2Palette.cellColor(theme: session.boardTheme, row: r, column: c))
                                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(session.boardTheme.primaryTrim.opacity(0.7), lineWidth: 1))

                                    if isCenter && val == -1 {
                                        Image(systemName: "star.fill")
                                            .foregroundStyle(Wave2Palette.boardTextColor(theme: session.boardTheme))
                                    }

                                    if val >= 0 {
                                        Wave2Token(seat: val, size: tile * 0.68, theme: session.boardTheme, isSelected: isSelected)
                                    }

                                    if isTarget {
                                        Circle()
                                            .fill(Color.green.opacity(0.75))
                                            .frame(width: tile * 0.34, height: tile * 0.34)
                                    }
                                }
                                .frame(width: tile, height: tile)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Row \(r + 1), column \(c + 1), \(val < 0 ? "empty" : "Seat \(val + 1) piece")")
                            .accessibilityValue(isSelected ? "Selected" : (isTarget ? "Legal move" : ""))
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - 20. Go 9x9 (Weiqi)
struct GoNineBoardView: View {
    @ObservedObject var session: RoomBoardSession
    @Environment(\.roomBoardAvailableSize) private var availableSize

    var body: some View {
        let cells = session.snapshot.boardCells
        let step = Wave2BoardSizing.cellSize(
            in: availableSize,
            columns: 9,
            rows: 9,
            verticalInset: 88,
            maximumCellSize: 74
        )
        let gridSize = step * 8
        let pad = step * 0.5
        let cap0 = session.snapshot.extraData["cap0"] ?? 0
        let cap1 = session.snapshot.extraData["cap1"] ?? 0
        let koCell = session.snapshot.extraData["koCell"] ?? -1

        VStack(spacing: 12) {
            HStack(spacing: 18) {
                Label("Black Caps: \(cap0)", systemImage: "circle.fill")
                    .foregroundStyle(.white)
                Label("White Caps: \(cap1) (+6.5 Komi)", systemImage: "circle.fill")
                    .foregroundStyle(Wave2Palette.gold)
            }
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(session.boardTheme.boardFelt.opacity(0.88), in: Capsule())

            ZStack {
                Canvas { ctx, _ in
                    var path = Path()
                    for i in 0..<9 {
                        let offset = pad + CGFloat(i) * step
                        path.move(to: CGPoint(x: pad, y: offset))
                        path.addLine(to: CGPoint(x: pad + gridSize, y: offset))
                        path.move(to: CGPoint(x: offset, y: pad))
                        path.addLine(to: CGPoint(x: offset, y: pad + gridSize))
                    }
                    ctx.stroke(path, with: .color(session.boardTheme.markingColor(isDark: false, highContrast: false)), lineWidth: 1.2)

                    for hoshi in RoomBoardLayouts.goNineHoshi {
                        let r = hoshi / 9
                        let c = hoshi % 9
                        let center = CGPoint(x: pad + CGFloat(c) * step, y: pad + CGFloat(r) * step)
                        let pointSize = max(4, step * 0.1)
                        ctx.fill(Path(ellipseIn: CGRect(x: center.x - pointSize / 2, y: center.y - pointSize / 2, width: pointSize, height: pointSize)), with: .color(session.boardTheme.primaryTrim))
                    }
                }

                ForEach(0..<81, id: \.self) { idx in
                    let r = idx / 9
                    let c = idx % 9
                    let val = cells[safe: idx] ?? -1

                    Button {
                        session.handleTap(cell: idx)
                    } label: {
                        ZStack {
                            if val == 0 {
                                Circle()
                                    .fill(RadialGradient(colors: [.gray.opacity(0.5), .black], center: .topLeading, startRadius: 2, endRadius: step * 0.5))
                                    .frame(width: step * 0.84, height: step * 0.84)
                                    .shadow(radius: 2)
                            } else if val == 1 {
                                Circle()
                                    .fill(RadialGradient(colors: [.white, Color(white: 0.82)], center: .topLeading, startRadius: 2, endRadius: step * 0.5))
                                    .frame(width: step * 0.84, height: step * 0.84)
                                    .shadow(radius: 2)
                            } else if idx == koCell {
                                Rectangle()
                                    .stroke(Color.red, lineWidth: 1.5)
                                    .frame(width: step * 0.35, height: step * 0.35)
                            }
                        }
                        .frame(width: step * 0.9, height: step * 0.9)
                    }
                    .buttonStyle(.plain)
                    .position(x: pad + CGFloat(c) * step, y: pad + CGFloat(r) * step)
                    .accessibilityLabel("Row \(r + 1), column \(c + 1), \(val == 0 ? "Black stone" : (val == 1 ? "White stone" : "empty"))")
                    .accessibilityHint(val < 0 ? "Places a stone here if the move is legal." : "Occupied intersection.")
                }
            }
            .frame(width: gridSize + pad * 2, height: gridSize + pad * 2)
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if !session.snapshot.isFinished {
                Button {
                    session.submitMove(RoomMove(seat: session.snapshot.currentSeat, edgeKey: "PASS", sequence: session.snapshot.turnSequence + 1))
                } label: {
                    Label("Pass Turn", systemImage: "forward.end.fill")
                }
                .buttonStyle(.borderedProminent)
                .tint(session.boardTheme.primaryTrim)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - 21. Double-Six Dominoes
struct DominoesBoardView: View {
    @ObservedObject var session: RoomBoardSession

    var body: some View {
        let cells = session.snapshot.boardCells
        let chainCount = session.snapshot.extraData["chainCount"] ?? 0
        let left = session.snapshot.extraData["leftEnd"] ?? -1
        let right = session.snapshot.extraData["rightEnd"] ?? -1
        let boneyardCount = cells.filter { $0 == -1 }.count
        let activeSeat = session.snapshot.currentSeat
        let handIndices = (0..<28).filter { cells[safe: $0] == activeSeat }
        let chainTiles = (0..<28)
            .filter { (cells[safe: $0] ?? -1) >= 100 }
            .sorted { (cells[safe: $0] ?? 0) < (cells[safe: $1] ?? 0) }

        VStack(spacing: 14) {
            HStack(spacing: 10) {
                ForEach(0..<session.snapshot.seatCount, id: \.self) { s in
                    let score = session.snapshot.extraData["score\(s)"] ?? 0
                    let count = cells.filter { $0 == s }.count
                    Text("S\(s + 1): \(score)pts (\(count))")
                        .font(.caption.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(s == activeSeat ? Wave2Palette.gold.opacity(0.35) : Color.black.opacity(0.25), in: Capsule())
                        .foregroundStyle(.white)
                }
                Text("Boneyard: \(boneyardCount)")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.75))
            }

            VStack(spacing: 6) {
                Text(chainCount == 0 ? "Chain Empty — Play Any Tile" : "Open Ends: [ \(left) | \(right) ]")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Wave2Palette.gold)

                GeometryReader { proxy in
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(chainTiles, id: \.self) { idx in
                                let t = RoomBoardLayouts.dominoDoubleSixTiles[idx]
                                dominoTilePill(a: t.0, b: t.1, highlight: false)
                            }
                        }
                        .frame(minWidth: max(0, proxy.size.width - 24), alignment: .center)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                    }
                }
                .frame(height: 54)
                .background(Wave2Palette.feltDark, in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Wave2Palette.gold.opacity(0.4), lineWidth: 1))
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Seat \(activeSeat + 1) Rack")
                    .font(.caption.bold())
                    .foregroundStyle(.white.opacity(0.8))

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 84), spacing: 8)], spacing: 8) {
                    ForEach(handIndices, id: \.self) { idx in
                        let t = RoomBoardLayouts.dominoDoubleSixTiles[idx]
                        let matchesLeft = chainCount == 0 || t.0 == left || t.1 == left
                        let matchesRight = chainCount > 0 && (t.0 == right || t.1 == right)
                        let isMyTurn = !session.snapshot.isFinished

                        VStack(spacing: 4) {
                            dominoTilePill(a: t.0, b: t.1, highlight: isMyTurn && (matchesLeft || matchesRight))
                            if isMyTurn && (matchesLeft || matchesRight) {
                                HStack(spacing: 4) {
                                    if matchesLeft {
                                        Button(chainCount == 0 ? "Play" : "Left") {
                                            session.submitMove(RoomMove(seat: activeSeat, edgeKey: "L:\(idx)", sequence: session.snapshot.turnSequence + 1))
                                        }
                                        .buttonStyle(.borderedProminent)
                                        .tint(Wave2Palette.gold)
                                        .controlSize(.mini)
                                    }
                                    if matchesRight && left != right {
                                        Button("Right") {
                                            session.submitMove(RoomMove(seat: activeSeat, edgeKey: "R:\(idx)", sequence: session.snapshot.turnSequence + 1))
                                        }
                                        .buttonStyle(.borderedProminent)
                                        .tint(.teal)
                                        .controlSize(.mini)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .padding(12)
            .background(Color.black.opacity(0.28), in: RoundedRectangle(cornerRadius: 12))

            if !session.snapshot.isFinished {
                HStack(spacing: 12) {
                    if boneyardCount > 0 {
                        Button("Draw Boneyard") {
                            session.submitMove(RoomMove(seat: activeSeat, edgeKey: "DRAW", sequence: session.snapshot.turnSequence + 1))
                        }
                        .buttonStyle(.bordered)
                        .tint(Wave2Palette.gold)
                    } else {
                        Button("Pass Turn") {
                            session.submitMove(RoomMove(seat: activeSeat, edgeKey: "PASS", sequence: session.snapshot.turnSequence + 1))
                        }
                        .buttonStyle(.bordered)
                        .tint(.orange)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func dominoTilePill(a: Int, b: Int, highlight: Bool) -> some View {
        HStack(spacing: 6) {
            Text("\(a)").font(.headline.monospacedDigit())
            Rectangle().fill(Color.black.opacity(0.35)).frame(width: 1, height: 18)
            Text("\(b)").font(.headline.monospacedDigit())
        }
        .foregroundStyle(.black)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color(red: 0.96, green: 0.94, blue: 0.88), in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(highlight ? Color.green : Wave2Palette.gold, lineWidth: highlight ? 2 : 1))
    }
}

// MARK: - 22. Yacht (5-Dice Poker Scorecard)
struct YachtBoardView: View {
    @ObservedObject var session: RoomBoardSession

    var body: some View {
        let round = min(12, session.snapshot.extraData["round"] ?? 1)
        let rollsUsed = session.snapshot.extraData["rollsUsed"] ?? 0
        let dice = session.snapshot.lastDice
        let activeSeat = session.snapshot.currentSeat

        VStack(spacing: 12) {
            Text("Round \(round) / 12 • Rolls Used: \(rollsUsed)/3")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Wave2Palette.gold)

            HStack(spacing: 10) {
                ForEach(0..<5, id: \.self) { i in
                    let val = dice[safe: i] ?? 1
                    let isHeld = (session.snapshot.extraData["hold\(i)"] ?? 0) == 1
                    Button {
                        if rollsUsed > 0 && rollsUsed < 3 && !session.snapshot.isFinished {
                            session.submitMove(RoomMove(seat: activeSeat, edgeKey: "HOLD:\(i)", sequence: session.snapshot.turnSequence + 1))
                        }
                    } label: {
                        VStack(spacing: 4) {
                            Wave2Asset(
                                assetName: "InGame_RoomDice",
                                size: 42,
                                fallbackSystemName: "die.face.\(max(1, min(6, val))).fill",
                                fallbackColor: .white
                            )
                            .overlay(
                                Text("\(val)")
                                    .font(.headline.bold())
                                    .foregroundStyle(.black)
                                    .padding(4)
                                    .background(Color.white.opacity(0.85), in: Circle())
                            )
                            Text(isHeld ? "HELD" : "TAP")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(isHeld ? Wave2Palette.gold : .white.opacity(0.6))
                        }
                        .padding(6)
                        .background(isHeld ? Wave2Palette.gold.opacity(0.25) : Color.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(isHeld ? Wave2Palette.gold : Color.clear, lineWidth: 1.5))
                    }
                    .buttonStyle(.plain)
                }
            }

            ScrollView {
                VStack(spacing: 6) {
                    ForEach(0..<12, id: \.self) { catIdx in
                        let catName = RoomBoardLayouts.yachtCategoryNames[catIdx]
                        let cellIdx = activeSeat * 12 + catIdx
                        let existing = session.snapshot.boardCells[safe: cellIdx] ?? -1
                        let preview = RoomWave2Engines.yachtCategoryScore(dice: dice, category: catIdx)

                        HStack {
                            Text(catName)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.white)
                            Spacer()
                            if existing >= 0 {
                                Text("\(existing) pts")
                                    .font(.caption.bold().monospacedDigit())
                                    .foregroundStyle(.white.opacity(0.75))
                            } else if rollsUsed > 0 && !session.snapshot.isFinished {
                                Button("Score \(preview)") {
                                    session.submitMove(RoomMove(seat: activeSeat, edgeKey: "SCORE:\(catIdx)", sequence: session.snapshot.turnSequence + 1))
                                }
                                .buttonStyle(.borderedProminent)
                                .tint(preview > 0 ? Wave2Palette.gold : .gray)
                                .controlSize(.mini)
                            } else {
                                Text("—")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.35))
                            }
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.black.opacity(0.24), in: RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
            .frame(maxHeight: 280)

            HStack(spacing: 12) {
                ForEach(0..<session.snapshot.seatCount, id: \.self) { s in
                    let total = (0..<12).reduce(0) { $0 + max(0, session.snapshot.boardCells[safe: s * 12 + $1] ?? -1) }
                    Text("S\(s + 1): \(total)")
                        .font(.caption.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(s == activeSeat ? Wave2Palette.gold.opacity(0.35) : Color.black.opacity(0.25), in: Capsule())
                        .foregroundStyle(.white)
                }
            }
        }
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
