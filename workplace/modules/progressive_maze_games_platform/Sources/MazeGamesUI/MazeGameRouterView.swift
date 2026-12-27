import SwiftUI
import MazeGamesKit

public struct MazeGameRouterView: View {
    public let entry: MazeGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    public init(entry: MazeGameEntry, initialStage: Int = 1, onResult: @escaping (Int, Bool, Int) -> Void) {
        self.entry = entry
        self.initialStage = initialStage
        self.onResult = onResult
    }

    @ViewBuilder
    public var body: some View {
        switch entry.id {
        case "hyperbolic_maze": HyperbolicMazeView(entry: entry, initialStage: initialStage, onResult: onResult)
        case "camera_shift": CameraShiftView(entry: entry, initialStage: initialStage, onResult: onResult)
        case "sliding_rooms": SlidingRoomsView(entry: entry, initialStage: initialStage, onResult: onResult)
        case "multi_floor_citadel": MultiFloorCitadelView(entry: entry, initialStage: initialStage, onResult: onResult)
        case "morphing_labyrinth": MorphingLabyrinthView(entry: entry, initialStage: initialStage, onResult: onResult)
        case "acoustic_stalker", "blind_echo", "flash_memory", "whiteout_hidden_path", "torch_radius", "guard_cones":
            SensoryStealthGameView(entry: entry, initialStage: initialStage, onResult: onResult)
        case "swarm_tide": SwarmTideView(entry: entry, initialStage: initialStage, onResult: onResult)
        case "card_labyrinth": CardLabyrinthView(entry: entry, initialStage: initialStage, onResult: onResult)
        case "timing_steps_3d": TimingSteps3DView(entry: entry, initialStage: initialStage, onResult: onResult)
        case "tilt_ball_maze": TiltBallMazeView(entry: entry, initialStage: initialStage, onResult: onResult)
        case "ice_block_push": IceBlockPushView(entry: entry, initialStage: initialStage, onResult: onResult)
        case "maze_forge_td": MazeForgeTDView(entry: entry, initialStage: initialStage, onResult: onResult)
        case "tile_painter": TilePainterView(entry: entry, initialStage: initialStage, onResult: onResult)
        case "node_intrusion": NodeIntrusionView(entry: entry, initialStage: initialStage, onResult: onResult)
        default: ArenaSpellBrawlView(entry: entry, initialStage: initialStage, onResult: onResult)
        }
    }
}
