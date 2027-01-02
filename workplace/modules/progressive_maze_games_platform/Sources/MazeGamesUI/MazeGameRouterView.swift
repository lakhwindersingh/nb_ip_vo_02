import SwiftUI
import MazeGamesKit

struct MazeStageCompletionSummary: Equatable {
    let gameName: String
    let stage: Int
    let maximumStage: Int
    let won: Bool
    let elapsedSeconds: Int
    let nextStage: Int?

    var title: String {
        stage >= maximumStage ? "Campaign Complete!" : "Stage \(stage) Complete"
    }

    var winner: String { won ? "Winner: You" : "Result: Not cleared" }

    var time: String {
        let seconds = max(0, elapsedSeconds)
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}

public struct MazeGameRouterView: View {
    public let entry: MazeGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    @State private var activeStage: Int
    @State private var showLevelBanner = false
    @State private var bannerSummary: MazeStageCompletionSummary?
    @State private var bannerPulse = false
    @State private var stageTransitionTask: Task<Void, Never>?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(entry: MazeGameEntry, initialStage: Int = 1, onResult: @escaping (Int, Bool, Int) -> Void) {
        self.entry = entry
        let safeMaximum = min(100, max(1, entry.maxCampaignLevels))
        let safeInitialStage = min(safeMaximum, max(1, initialStage))
        self.initialStage = safeInitialStage
        self.onResult = onResult
        _activeStage = State(initialValue: safeInitialStage)
    }

    @ViewBuilder
    public var body: some View {
        ZStack(alignment: .top) {
            gameView
                .id(activeStage)
                .allowsHitTesting(!showLevelBanner)

            if showLevelBanner, let bannerSummary {
                MazeLevelAdvanceBanner(summary: bannerSummary, isPulsing: bannerPulse) {
                    advanceFromBanner()
                }
                .padding(.top, 12)
                .zIndex(1)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.82), value: showLevelBanner)
        .onDisappear { stageTransitionTask?.cancel() }
    }

    @ViewBuilder
    private var gameView: some View {
        switch entry.id {
        case "hyperbolic_maze": HyperbolicMazeView(entry: entry, initialStage: activeStage, onResult: handleResult)
        case "camera_shift": CameraShiftView(entry: entry, initialStage: activeStage, onResult: handleResult)
        case "sliding_rooms": SlidingRoomsView(entry: entry, initialStage: activeStage, onResult: handleResult)
        case "multi_floor_citadel": MultiFloorCitadelView(entry: entry, initialStage: activeStage, onResult: handleResult)
        case "morphing_labyrinth": MorphingLabyrinthView(entry: entry, initialStage: activeStage, onResult: handleResult)
        case "acoustic_stalker", "blind_echo", "flash_memory", "whiteout_hidden_path", "torch_radius", "guard_cones":
            SensoryStealthGameView(entry: entry, initialStage: activeStage, onResult: handleResult)
        case "swarm_tide": SwarmTideView(entry: entry, initialStage: activeStage, onResult: handleResult)
        case "card_labyrinth": CardLabyrinthView(entry: entry, initialStage: activeStage, onResult: handleResult)
        case "timing_steps_3d": TimingSteps3DView(entry: entry, initialStage: activeStage, onResult: handleResult)
        case "tilt_ball_maze": TiltBallMazeView(entry: entry, initialStage: activeStage, onResult: handleResult)
        case "ice_block_push": IceBlockPushView(entry: entry, initialStage: activeStage, onResult: handleResult)
        case "maze_forge_td": MazeForgeTDView(entry: entry, initialStage: activeStage, onResult: handleResult)
        case "tile_painter": TilePainterView(entry: entry, initialStage: activeStage, onResult: handleResult)
        case "node_intrusion": NodeIntrusionView(entry: entry, initialStage: activeStage, onResult: handleResult)
        default: ArenaSpellBrawlView(entry: entry, initialStage: activeStage, onResult: handleResult)
        }
    }

    private func handleResult(_ completedStage: Int, _ won: Bool, _ elapsedSeconds: Int) {
        let maximumStage = min(100, max(1, entry.maxCampaignLevels))
        let safeCompletedStage = min(maximumStage, max(1, completedStage))
        guard !won || !showLevelBanner else { return }
        onResult(safeCompletedStage, won, elapsedSeconds)
        guard won else { return }

        let nextStage = safeCompletedStage < maximumStage ? safeCompletedStage + 1 : nil
        bannerSummary = MazeStageCompletionSummary(
            gameName: entry.name,
            stage: safeCompletedStage,
            maximumStage: maximumStage,
            won: won,
            elapsedSeconds: elapsedSeconds,
            nextStage: nextStage
        )
        bannerPulse = false
        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
            showLevelBanner = true
        }

        stageTransitionTask?.cancel()
        stageTransitionTask = Task { @MainActor in
            if !reduceMotion {
                withAnimation(.easeInOut(duration: 0.24).repeatCount(6, autoreverses: true)) {
                    bannerPulse = true
                }
            }
            do {
                try await Task.sleep(for: .seconds(2.5))
            } catch {
                return
            }
            guard !Task.isCancelled else { return }
            advanceFromBanner()
        }
    }

    private func advanceFromBanner() {
        let nextStage = bannerSummary?.nextStage
        stageTransitionTask?.cancel()
        stageTransitionTask = nil
        withAnimation(.easeOut(duration: 0.2)) {
            showLevelBanner = false
            bannerPulse = false
        }
        if let nextStage {
            activeStage = nextStage
        }
    }
}

private struct MazeLevelAdvanceBanner: View {
    let summary: MazeStageCompletionSummary
    let isPulsing: Bool
    let onTap: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 5) {
                HStack(spacing: 8) {
                    Image(systemName: "sparkles")
                        .foregroundStyle(MazeDesignTokens.accentGoldBright)
                    Text(summary.title)
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.primary)
                }
                Text("\(summary.gameName) · Stage \(summary.stage)/\(summary.maximumStage)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                Text("\(summary.winner) · Time \(summary.time)")
                    .font(.caption.weight(.medium).monospacedDigit())
                    .foregroundStyle(.secondary)
                if let nextStage = summary.nextStage {
                    Text("Tap to continue to Stage \(nextStage)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(MazeDesignTokens.accentGoldBright)
                } else {
                    Text("Tap to dismiss")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(MazeDesignTokens.accentGoldBright)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .frame(minWidth: 260, minHeight: 48)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(MazeDesignTokens.accentGoldBright.opacity(0.75), lineWidth: 1.5))
            .shadow(color: .black.opacity(0.18), radius: 12, y: 5)
            .scaleEffect(!reduceMotion && isPulsing ? 1.04 : 1)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 18)
        .accessibilityElement(children: .combine)
        .accessibilityHint(summary.nextStage != nil ? "Double tap to continue to the next stage immediately." : "Double tap to dismiss this completion banner.")
    }
}
