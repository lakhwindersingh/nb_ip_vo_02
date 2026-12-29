import SwiftUI
import MazeGamesKit

public struct MazeGameRouterView: View {
    public let entry: MazeGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    @State private var activeStage: Int
    @State private var showLevelBanner = false
    @State private var bannerTitle = ""
    @State private var bannerPulse = false
    @State private var bannerID = UUID()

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

            if showLevelBanner {
                MazeLevelAdvanceBanner(title: bannerTitle, isPulsing: bannerPulse)
                    .padding(.top, 12)
                    .zIndex(1)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .allowsHitTesting(false)
                    .task(id: bannerID) {
                        withAnimation(.easeInOut(duration: 0.24).repeatCount(6, autoreverses: true)) {
                            bannerPulse = true
                        }
                        try? await Task.sleep(for: .seconds(2))
                        guard !Task.isCancelled else { return }
                        withAnimation(.easeOut(duration: 0.2)) {
                            showLevelBanner = false
                            bannerPulse = false
                        }
                    }
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.82), value: showLevelBanner)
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
        onResult(safeCompletedStage, won, elapsedSeconds)
        guard won else { return }

        if safeCompletedStage < maximumStage {
            let nextStage = safeCompletedStage + 1
            activeStage = nextStage
            presentBanner("Level \(nextStage) Starting")
        } else {
            presentBanner("Campaign Complete!")
        }
    }

    private func presentBanner(_ title: String) {
        bannerTitle = title
        bannerPulse = false
        bannerID = UUID()
        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
            showLevelBanner = true
        }
    }
}

private struct MazeLevelAdvanceBanner: View {
    let title: String
    let isPulsing: Bool

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "sparkles")
                .foregroundStyle(MazeDesignTokens.accentGoldBright)
            Text(title)
                .font(.headline.weight(.bold))
                .foregroundStyle(.primary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.regularMaterial, in: Capsule())
        .overlay(Capsule().strokeBorder(MazeDesignTokens.accentGoldBright.opacity(0.75), lineWidth: 1))
        .shadow(color: .black.opacity(0.18), radius: 12, y: 5)
        .scaleEffect(isPulsing ? 1.06 : 1)
        .opacity(isPulsing ? 0.62 : 1)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}
