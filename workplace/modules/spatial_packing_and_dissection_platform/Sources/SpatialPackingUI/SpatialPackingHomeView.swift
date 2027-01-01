import SpatialPackingKit
import SwiftUI
import PuzzlePlatformUI

public struct SpatialPackingHomeView: View {
    @StateObject private var progress = SpatialPracticeProgressStore()
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @State private var levels: [SpatialTrainingLevel] = []
    @State private var activeSession: PackingGameSession?
    @State private var loadError: String?
    @State private var queuedPracticeStage: Int?

    public init() {}

    private var palette: CrossPlatformVoicePalette {
        CrossPlatformVoiceTokens.palette(
            isDark: colorScheme == .dark,
            increasedContrast: colorSchemeContrast == .increased,
        )
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    if let activeSession {
                        SpatialPackingGameView(
                            session: activeSession,
                            progress: progress,
                            onExit: { self.activeSession = nil },
                        )
                    } else {
                        trainingLevels
                        researchFamilies
                    }
                    loadErrorCard
                }
                .frame(maxWidth: 760, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 20)
                .frame(maxWidth: .infinity)
            }
            .background(palette.surfacePrimary.ignoresSafeArea())
            .navigationTitle("Spatial Form")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .task { await loadTrainingLevels() }
            .onOpenURL(perform: openPracticeURL)
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Menu {
                        NavigationLink("Rules & Coach") {
                            SpatialPackingRulesAndCoachView()
                        }
                        NavigationLink("Privacy & Disclaimers") {
                            SpatialPackingPrivacyAndDisclaimersView()
                        }
                    } label: {
                        Label("Help", systemImage: "questionmark.circle")
                    }
                    .accessibilityLabel("Rules and privacy help")
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            CrossPlatformVoiceStatusPill(state: .idle)
            CrossPlatformStatusCard(
                title: "Verified practice",
                value: "\(levels.count) training stages",
                supportingText: "The \(SpatialPuzzleCatalog.allFamilies.count) named families remain research candidates pending geometry and solver proofs.",
            )
        }
    }

    private var trainingLevels: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Verified Practice Campaign")
                .font(.title2.weight(.semibold))
                .foregroundStyle(palette.textPrimary)
            Text("A small exact-cover tutorial is available while historical puzzle geometries are validated.")
                .font(.body)
                .foregroundStyle(palette.textSecondary)

            ForEach(levels) { level in
                let unlocked = level.stage <= progress.highestUnlockedStage
                if unlocked {
                    Button {
                        start(level)
                    } label: {
                        trainingLevelRow(level, unlocked: true)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(level.title), unlocked")
                    .accessibilityHint("Opens a solver-verified packing exercise.")
                } else {
                    trainingLevelRow(level, unlocked: false)
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("\(level.title), locked")
                        .accessibilityValue("Complete the previous stage to unlock this exercise.")
                }
            }
        }
    }

    private func trainingLevelRow(_ level: SpatialTrainingLevel, unlocked: Bool) -> some View {
        HStack(spacing: 12) {
            Image(systemName: unlocked ? "square.grid.2x2" : "lock.fill")
                .foregroundStyle(unlocked ? palette.accentBrand : palette.textSecondary)
            VStack(alignment: .leading, spacing: 4) {
                Text(level.title)
                    .font(.headline)
                    .foregroundStyle(unlocked ? palette.textPrimary : palette.textSecondary)
                Text("\(level.problem.pieces.count) dominoes • \(level.problem.board.usableCells.count) exact cells • solver certificate verified")
                    .font(.subheadline)
                    .foregroundStyle(palette.textSecondary)
            }
            Spacer(minLength: 8)
            if unlocked {
                Image(systemName: "chevron.right")
                    .foregroundStyle(palette.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, minHeight: CrossPlatformVoiceTokens.minimumTapTarget, alignment: .leading)
        .padding(12)
        .background(palette.surfaceElevated, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(palette.textSecondary.opacity(colorSchemeContrast == .increased ? 0.9 : 0.35), lineWidth: 1)
                .allowsHitTesting(false)
        }
    }

    private var researchFamilies: some View {
        DisclosureGroup("Research candidates (\(SpatialPuzzleCatalog.allFamilies.count)); not currently playable") {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(SpatialPuzzleCatalog.allFamilies) { definition in
                    VStack(alignment: .leading, spacing: 3) {
                        Text(definition.displayName)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(palette.textPrimary)
                        Text(definition.gateNote)
                            .font(.caption)
                            .foregroundStyle(palette.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 4)
                    .accessibilityElement(children: .combine)
                    .accessibilityValue(definition.availability.rawValue)
                }
            }
            .padding(.top, 10)
        }
        .font(.headline)
        .foregroundStyle(palette.textPrimary)
        .padding(14)
        .background(palette.surfaceElevated, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    @ViewBuilder
    private var loadErrorCard: some View {
        if let loadError {
            CrossPlatformStatusCard(
                title: "Practice data unavailable",
                value: loadError,
                supportingText: "No unverified puzzle was added to the playable list.",
            )
        }
    }

    private func loadTrainingLevels() async {
        guard levels.isEmpty else { return }
        do {
            levels = try await Task.detached(priority: .userInitiated) {
                try SpatialTrainingCatalog.verifiedDominoLevels()
            }.value
            if let queuedPracticeStage {
                self.queuedPracticeStage = nil
                if let level = levels.first(where: { $0.stage == queuedPracticeStage }) {
                    start(level)
                } else {
                    loadError = "That practice stage is not available."
                }
            }
        } catch {
            loadError = "The bundled practice start did not pass solver verification."
        }
    }

    private func openPracticeURL(_ url: URL) {
        guard let stage = SpatialPracticeRoute.stage(from: url) else {
            loadError = "That practice route is not available."
            return
        }
        if let level = levels.first(where: { $0.stage == stage }) {
            start(level)
        } else {
            queuedPracticeStage = stage
            Task { await loadTrainingLevels() }
        }
    }

    private func start(_ level: SpatialTrainingLevel) {
        guard level.stage <= progress.highestUnlockedStage, level.startCertificate.verifies(for: level.problem) else {
            loadError = "That stage is locked or its certificate is invalid."
            return
        }
        do {
            activeSession = try PackingGameSession(level: level)
            loadError = nil
        } catch {
            loadError = "The solver-certified stage could not be opened."
        }
    }
}

private struct SpatialPackingGameView: View {
    @ObservedObject var session: PackingGameSession
    @ObservedObject var progress: SpatialPracticeProgressStore
    let onExit: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast

    private var palette: CrossPlatformVoicePalette {
        CrossPlatformVoiceTokens.palette(
            isDark: colorScheme == .dark,
            increasedContrast: colorSchemeContrast == .increased,
        )
    }

    private var boardWidth: Int {
        (session.level.problem.board.usableCells.map(\.x).max() ?? 0) + 1
    }

    private var boardHeight: Int {
        (session.level.problem.board.usableCells.map(\.y).max() ?? 0) + 1
    }

    private var pieceByCell: [GridCoordinate: String] {
        Dictionary(uniqueKeysWithValues: session.placements.flatMap { placement in
            placement.occupiedCells.map { ($0, placement.pieceID) }
        })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Button("Back to practice") { onExit() }
                    .frame(minHeight: CrossPlatformVoiceTokens.minimumTapTarget)
                Spacer()
                Text("Stage \(session.level.stage) of 3")
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(palette.textPrimary)
            }

            CrossPlatformStatusCard(
                title: session.isComplete ? "Verified completion" : "Placement status",
                value: session.statusMessage,
                supportingText: "\(session.placements.count) of \(session.level.problem.pieces.count) pieces placed.",
            )

            board
            piecePicker
            actions
            placementChoices
            instructions
        }
        .onChange(of: session.isComplete) { _, isComplete in
            guard isComplete else { return }
            progress.unlock(stage: session.level.stage + 1, maximumStage: 3)
        }
        .onDisappear { session.cancelHintSearch() }
    }

    private var board: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Board coordinates")
                .font(.headline)
                .foregroundStyle(palette.textPrimary)
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(minimum: 48, maximum: 128), spacing: 6), count: max(boardWidth, 1)),
                spacing: 6,
            ) {
                ForEach(0..<boardHeight, id: \.self) { row in
                    ForEach(0..<boardWidth, id: \.self) { column in
                        boardCell(GridCoordinate(x: column, y: row))
                    }
                }
            }
            .frame(maxWidth: 600)
            .frame(maxWidth: .infinity)
            .padding(10)
            .background(palette.surfaceElevated, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private func boardCell(_ coordinate: GridCoordinate) -> some View {
        let isUsable = session.level.problem.board.usableCells.contains(coordinate)
        let owner = pieceByCell[coordinate]
        let isSuggested = session.suggestedPlacement?.occupiedCells.contains(coordinate) == true
        return Button {
            session.chooseBoardCell(coordinate)
        } label: {
            Text(owner.map { String($0.suffix(1)).uppercased() } ?? "")
                .font(.headline.monospacedDigit())
                .foregroundStyle(owner == nil ? palette.textSecondary : palette.onAccentBrand)
                .frame(maxWidth: .infinity)
                .aspectRatio(1, contentMode: .fit)
                .frame(minWidth: CrossPlatformVoiceTokens.minimumTapTarget, minHeight: CrossPlatformVoiceTokens.minimumTapTarget)
                .background(
                    owner == nil ? palette.surfacePrimary : palette.accentBrand,
                    in: RoundedRectangle(cornerRadius: 8, style: .continuous),
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(isSuggested ? palette.statusAttention : palette.textSecondary, lineWidth: isSuggested ? 3 : 1)
                        .allowsHitTesting(false)
                }
        }
        .buttonStyle(.plain)
        .disabled(!isUsable || session.selectedPieceID == nil || session.isComplete || session.isComputingHint)
        .accessibilityLabel("Row \(coordinate.y + 1), column \(coordinate.x + 1)")
        .accessibilityValue(isUsable ? (owner.map { "Occupied by \($0)" } ?? "Empty") : "Outside board mask")
        .accessibilityHint(session.selectedPieceID == nil ? "Select a piece before choosing a board cell." : "Tap to choose a legal placement anchor.")
    }

    private var piecePicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Remaining pieces")
                .font(.headline)
                .foregroundStyle(palette.textPrimary)
            ViewThatFits(in: .horizontal) {
                pieceButtons(vertical: false)
                pieceButtons(vertical: true)
            }
        }
    }

    @ViewBuilder
    private func pieceButtons(vertical: Bool) -> some View {
        if vertical {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(session.remainingPieces) { piece in pieceButton(piece) }
            }
        } else {
            HStack(spacing: 8) {
                ForEach(session.remainingPieces) { piece in pieceButton(piece) }
            }
        }
    }

    private func pieceButton(_ piece: LatticePiece) -> some View {
        Button {
            session.selectPiece(piece.id)
        } label: {
            Text("Select \(piece.id)")
                .frame(maxWidth: .infinity, minHeight: CrossPlatformVoiceTokens.minimumTapTarget)
        }
        .buttonStyle(.bordered)
        .tint(palette.accentBrand)
        .accessibilityValue(session.selectedPieceID == piece.id ? "Selected" : "Not selected")
        .disabled(session.isComplete || session.isComputingHint)
        .accessibilityHint("Selects this piece for a legal board placement.")
    }

    private var actions: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                actionButton("Rotate", systemImage: "rotate.right", enabled: session.selectedPieceID != nil && !session.isComputingHint) {
                    session.rotateSelectedPiece()
                }
                actionButton("Flip", systemImage: "arrow.left.and.right.righttriangle.left.righttriangle.right", enabled: session.selectedPieceID != nil && !session.isComputingHint) {
                    session.flipSelectedPiece()
                }
                actionButton("Hint", systemImage: session.isComputingHint ? "hourglass" : "lightbulb", enabled: !session.isComplete && !session.isComputingHint) {
                    Task { await session.requestHint() }
                }
                actionButton("Undo", systemImage: "arrow.uturn.backward", enabled: !session.placements.isEmpty && !session.isComputingHint) {
                    session.undo()
                }
                actionButton("Reset", systemImage: "arrow.counterclockwise", enabled: (!session.placements.isEmpty || session.isComplete) && !session.isComputingHint) {
                    session.reset()
                }
            }
        }
    }

    private func actionButton(
        _ title: String,
        systemImage: String,
        enabled: Bool,
        action: @escaping () -> Void,
    ) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .frame(minHeight: CrossPlatformVoiceTokens.minimumTapTarget)
        }
        .buttonStyle(.bordered)
        .tint(palette.accentBrand)
        .disabled(!enabled)
    }

    @ViewBuilder
    private var placementChoices: some View {
        if session.selectedPieceID != nil {
            VStack(alignment: .leading, spacing: 8) {
                Text(session.selectedAnchor == nil ? "Legal coordinate placements" : "Placements covering selected cell")
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)
                if session.anchorFilteredPlacements.isEmpty || session.isComputingHint {
                    Text("Choose another cell or rotate the selected piece.")
                        .font(.body)
                        .foregroundStyle(palette.textSecondary)
                } else {
                    ForEach(session.anchorFilteredPlacements, id: \.stableKey) { placement in
                        Button {
                            session.place(placement)
                        } label: {
                            Text(placementDescription(placement))
                                .frame(maxWidth: .infinity, minHeight: CrossPlatformVoiceTokens.minimumTapTarget, alignment: .leading)
                        }
                        .buttonStyle(.bordered)
                        .tint(palette.accentBrand)
                    }
                }
            }
        }
    }

    private func placementDescription(_ placement: Placement) -> String {
        let first = placement.occupiedCells.first ?? .init(x: 0, y: 0)
        return "Place \(placement.pieceID) at row \(first.y + 1), column \(first.x + 1)"
    }

    private var instructions: some View {
        CrossPlatformStepInstructionCard(
            step: session.isComplete ? 2 : 1,
            totalSteps: 2,
            title: session.isComplete ? "Certificate verified" : "Choose, orient, and place",
            instruction: session.isComplete
                ? "The board exactly covers the mask and matches a deterministic solver certificate."
                : "Select a domino, use Rotate or Flip when allowed, then tap a board cell or choose an explicit coordinate placement. Dragging is not required.",
        )
    }
}
