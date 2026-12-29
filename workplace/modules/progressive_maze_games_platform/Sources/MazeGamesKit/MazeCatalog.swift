import Foundation

public enum MazePillar: String, CaseIterable, Codable, Sendable {
    case shiftingGeometry = "Shifting Geometry"
    case sensoryStealth = "Sensory & Stealth"
    case physicsFluid = "Physics & Strategy"
    case builderBrawl = "Build & Brawl"

    public var subtitle: String {
        switch self {
        case .shiftingGeometry: "Warped spaces, shifting rooms & coupled floors"
        case .sensoryStealth: "Acoustic echoes, darkness cones & memory races"
        case .physicsFluid: "Particle swarms, tilt physics, cards & ice slides"
        case .builderBrawl: "Draw walls, flip tiles, hack nodes & PvP spells"
        }
    }
}

public enum MazeDifficulty: String, CaseIterable, Codable, Sendable, Identifiable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case expert = "Expert"

    public var id: String { rawValue }
    public var levelNumber: Int {
        switch self {
        case .beginner: 1
        case .intermediate: 2
        case .expert: 3
        }
    }

    public var guidance: String {
        switch self {
        case .beginner: "Slower challenge growth gives you more time to learn each maze."
        case .intermediate: "The standard campaign progression and challenge curve."
        case .expert: "Starts several stages deeper with denser boards and stronger pressure."
        }
    }

    public func gameplayStage(forCampaignStage campaignStage: Int) -> Int {
        let safeStage = min(100, max(1, campaignStage))
        switch self {
        case .beginner:
            return max(1, (safeStage + 1) / 2)
        case .intermediate:
            return safeStage
        case .expert:
            return min(100, safeStage + 3)
        }
    }
}

public enum MazeTier: String, Codable, Sendable {
    case free
    case paid
}

public enum MazeViewpointMode: String, Codable, Sendable {
    case topDownOrthographic
    case isometricThreeQuarter
}

public struct MazeGameEntry: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let name: String
    public let pillar: MazePillar
    public let inspiration: String
    public let tagline: String
    public let summary: String
    public let tier: MazeTier
    public let viewpoint: MazeViewpointMode
    public let maxCampaignLevels: Int
    public let touchMechanism: String
    public let boundaryRule: String
    public let howToPlay: [String]
    public let strategies: [String]
    public let iconAssetName: String

    public init(
        id: String,
        name: String,
        pillar: MazePillar,
        inspiration: String,
        tagline: String,
        summary: String,
        tier: MazeTier,
        viewpoint: MazeViewpointMode = .topDownOrthographic,
        maxCampaignLevels: Int = 20,
        touchMechanism: String,
        boundaryRule: String,
        howToPlay: [String],
        strategies: [String]
    ) {
        self.id = id
        self.name = name
        self.pillar = pillar
        self.inspiration = inspiration
        self.tagline = tagline
        self.summary = summary
        self.tier = tier
        self.viewpoint = viewpoint
        self.maxCampaignLevels = maxCampaignLevels
        self.touchMechanism = touchMechanism
        self.boundaryRule = boundaryRule
        self.howToPlay = howToPlay
        self.strategies = strategies
        self.iconAssetName = "Tile_\(id)"
    }
}

public final class MazeCatalog: Sendable {
    public static let shared = MazeCatalog()

    public let allGames: [MazeGameEntry]

    public func entry(for id: String) -> MazeGameEntry? {
        allGames.first { $0.id == id }
    }

    public func games(in pillar: MazePillar) -> [MazeGameEntry] {
        allGames.filter { $0.pillar == pillar }
    }

    private init() {
        self.allGames = [
            // Pillar 1: Shifting Geometry & Perspective Twists
            MazeGameEntry(
                id: "hyperbolic_maze",
                name: "Hyperbolic Maze",
                pillar: .shiftingGeometry,
                inspiration: "HyperRogue-inspired clean-room non-Euclidean explorer",
                tagline: "Curved Poincaré-disk corridors & treasure lands",
                summary: "Traverse a non-Euclidean hyperbolic tiling where straight paths branch exponentially. Collect golden relics while evading sapphire hunters as deeper lands unlock.",
                tier: .free,
                maxCampaignLevels: 22,
                touchMechanism: "Tap any adjacent heptagon/triangle vertex or swipe in its direction (18 pt dead-zone).",
                boundaryRule: "Poincaré disk coordinates clamp to |z| < 0.98 after each Möbius recenter so rounding drift never warps tiles.",
                howToPlay: [
                    "Your Gold Explorer sits at the center of the Poincaré disk.",
                    "Tap any highlighted connected neighbor node to step and re-center the hyperbolic view.",
                    "Collect the required relics to unlock the Golden Portal and advance to deeper lands."
                ],
                strategies: [
                    "Use triangular branching loops to lose chasing hunters — hyperbolic girth makes backtracks lethal for pursurers.",
                    "Never trap yourself on an outer dead-end ring while a sapphire hunter blocks the stem."
                ]
            ),
            MazeGameEntry(
                id: "camera_shift",
                name: "Camera Shift",
                pillar: .shiftingGeometry,
                inspiration: "Nymphiad-inspired camera-coupled maze puzzle",
                tagline: "Shifting the viewport physically rearranges walls",
                summary: "Moving the camera lens shifts linked stone monoliths across the floor. Align corridors with the camera pad before stepping through.",
                tier: .free,
                maxCampaignLevels: 22,
                touchMechanism: "Separated Hero Tap/Swipe vs. dedicated Camera Shift Pad (plus optional 2-finger pan) so hero moves never trigger accidental camera shifts.",
                boundaryRule: "1-tile safe corridor invariant: shifts that would superimpose a solid wall onto your Explorer are safely blocked with haptic feedback.",
                howToPlay: [
                    "Move your Explorer across open tiles using tap-to-step or directional buttons.",
                    "Use the Camera Shift Pad to slide all camera-linked blocks left, right, up, or down.",
                    "Open a continuous route to the Jade Exit Gate."
                ],
                strategies: [
                    "Park your Explorer in an anchor pocket before shifting linked walls across narrow choke points.",
                    "Think of camera offsets modulo the room width — shifting twice can realign distant bridges."
                ]
            ),
            MazeGameEntry(
                id: "sliding_rooms",
                name: "Sliding Rooms",
                pillar: .shiftingGeometry,
                inspiration: "Maze of the Mini-taur-inspired sliding chamber labyrinth",
                tagline: "Slide and rotate modular rooms around you",
                summary: "Rearrange 3×3, 4×4, and 5×5 labyrinth room tiles by sliding them into the empty slot and rotating chambers 90° while navigating inside.",
                tier: .free,
                maxCampaignLevels: 22,
                touchMechanism: "Tap or drag a room adjacent to the empty slot to slide magnetically; tap the room's dedicated Rotate 90° badge to turn without mis-slides.",
                boundaryRule: "You cannot slide the Exit room away if it seals the final door unreachable, and the room containing your Explorer moves with you safely inside.",
                howToPlay: [
                    "Slide rooms into the empty gap or rotate accessible rooms 90° to align doorway openings.",
                    "Tap neighboring doorway-connected rooms (or step inside your current room) to move your Explorer.",
                    "Reach the Exit Room to clear the stage."
                ],
                strategies: [
                    "Rotate the target room's entry port before sliding it adjacent to your current chamber.",
                    "Keep the empty gap near the center ring to rotate outer corners efficiently."
                ]
            ),
            MazeGameEntry(
                id: "multi_floor_citadel",
                name: "Multi-Floor Citadel",
                pillar: .shiftingGeometry,
                inspiration: "DraculaR-inspired multi-floor gothic castle",
                tagline: "Mutating one floor rewrites rules on adjacent floors",
                summary: "Ascend a stacked 3-floor isometric citadel where toggling rune switches on Floor 1 flips wall polarity and stairs on Floors 2 and 3.",
                tier: .paid,
                viewpoint: .isometricThreeQuarter,
                maxCampaignLevels: 20,
                touchMechanism: "Tap adjacent isometric cells to step; tap Floor Tabs (F1/F2/F3) to inspect or climb linked stairwells.",
                boundaryRule: "Polarity toggles are blocked or teleport-guarded if you are standing on an active bridge; stairs always retain bidirectional return.",
                howToPlay: [
                    "Preview Floor 1, 2, and 3 using the floor switcher or climb spiral stairwells to change floors.",
                    "Step on Crimson/Gold Rune Switches to invert phase walls across neighboring floors.",
                    "Reach the Sanctum Exit on the top floor."
                ],
                strategies: [
                    "Scout Floor 3's exit lock first, then work backward to see which Floor 1 switch opens its bridge.",
                    "Keep track of odd vs. even switch parity before climbing long stairchains."
                ]
            ),
            MazeGameEntry(
                id: "morphing_labyrinth",
                name: "Morphing Labyrinth",
                pillar: .shiftingGeometry,
                inspiration: "Living Labyrinth-inspired breathing wall maze",
                tagline: "Walls phase open & seal on rhythmic step cycles",
                summary: "Phase walls cycle open and closed every 2–3 steps. Plan rhythmic routes through living stone before corridors seal behind you.",
                tier: .free,
                maxCampaignLevels: 22,
                touchMechanism: "Tap adjacent tile or Hold/Wait button (≥ 44 pt) to advance the phase beat cleanly without accidental slides.",
                boundaryRule: "Phase walls warning-pulse 1 turn before closing and never close onto an occupied cell.",
                howToPlay: [
                    "Solid obsidian walls are permanent; glowing amber/cyan gates toggle on a visible turn countdown.",
                    "Step onto open tiles or tap Wait 1 Beat to let a sealed gate reopen.",
                    "Reach the exit within the par move count."
                ],
                strategies: [
                    "Use Wait 1 Beat intentionally in safe alcoves to align with 2-beat and 3-beat gates.",
                    "Watch the pulsing border preview indicating gates about to seal on the very next turn."
                ]
            ),

            // Pillar 2: Stealth, Darkness & Sensory Navigation
            MazeGameEntry(
                id: "acoustic_stalker",
                name: "Acoustic Stalker",
                pillar: .sensoryStealth,
                inspiration: "NOX-inspired sound-hunted brutalist survival maze",
                tagline: "Silent tiptoe vs. loud sprint against a blind hunter",
                summary: "A fast sapphire stalker hunts strictly by sound rings. Toggle between Silent Tiptoe (1 tile) and Sprint (2 tiles, loud noise ring) to survive.",
                tier: .free,
                maxCampaignLevels: 20,
                touchMechanism: "Prominent Sprint / Tiptoe stance toggle + Tap-Adjacent or Dead-Zoned Swipe movement.",
                boundaryRule: "Stalker only hears footprints whose noise Manhattan distance reaches its ear radius; staying silent in an alcove decays its alert level.",
                howToPlay: [
                    "Choose Tiptoe (silent, 1 tile) or Dash (emits a 4-tile sound wave, moves up to 2 tiles).",
                    "If a sound wave touches the Sapphire Stalker, it sprints toward the noise origin.",
                    "Reach the Exit without sharing a tile with the Stalker."
                ],
                strategies: [
                    "Dash on one side of a loop to decoy the Stalker, then immediately switch to Tiptoe and slip behind it.",
                    "Wait 1 turn in Tiptoe stance whenever the alert ring turns red."
                ]
            ),
            MazeGameEntry(
                id: "blind_echo",
                name: "Blind Echo",
                pillar: .sensoryStealth,
                inspiration: "Mind Its Steps-inspired non-visual deduction maze",
                tagline: "Navigate unseen corridors using stereo echo & haptics",
                summary: "Your avatar's exact tile is hidden on the blank grid. Tap directions, count steps, and read stereo audio + CoreHaptics wall echoes to deduce where you are.",
                tier: .free,
                maxCampaignLevels: 20,
                touchMechanism: "Large D-Pad Compass + Echo Ping button + optional Reveal Peek (costs 1 hint) for touch accessibility.",
                boundaryRule: "Bumping a wall emits a low thud and haptic tap without moving you; open steps emit clean chimes and increment the confirmed step log.",
                howToPlay: [
                    "The maze layout is visible (or partial), but your Explorer marker is concealed.",
                    "Step N/S/E/W using the compass pad; walls respond with a bump ping, open corridors chime and log your step.",
                    "Triangulate unique L-corners and step lengths to steer into the Exit."
                ],
                strategies: [
                    "Walk until you hit a known corner ('3 North, then bump East') — unique corridor signatures lock in your position immediately.",
                    "Use Ping Echo sparingly or trace your path mentally along the edge wall."
                ]
            ),
            MazeGameEntry(
                id: "flash_memory",
                name: "Flash Memory",
                pillar: .sensoryStealth,
                inspiration: "LHOIP-inspired dark memory & trap sprint",
                tagline: "Memorize the brief flash before pitch darkness falls",
                summary: "The entire maze, exit, and spike traps illuminate briefly at the start, then plunge into total darkness while you race the countdown.",
                tier: .free,
                maxCampaignLevels: 22,
                touchMechanism: "Responsive tap-adjacent or swipe movement after flash timer completes; dedicated Peek Flash (Hint) re-lights for 1s.",
                boundaryRule: "Stepping on a hidden spike trap deducts 1 shield (max 3) and flashes your local 3×3 neighborhood briefly so you aren't softlocked.",
                howToPlay: [
                    "Study the illuminated maze and red hazard tiles during the opening 2-second flash.",
                    "Once darkness falls, navigate from memory toward the exit before the stage timer expires.",
                    "Hitting a trap costs a shield; reach the exit before shields or time hit zero."
                ],
                strategies: [
                    "Chunk the route into 3–4 turn landmarks ('Right 3, Down 2 around trap') during the opening flash.",
                    "Save your Hint Flash for the final quadrant when crossing dense spike clusters."
                ]
            ),
            MazeGameEntry(
                id: "whiteout_hidden_path",
                name: "WhiteOut: Hidden Path",
                pillar: .sensoryStealth,
                inspiration: "WhiteOut-inspired invisible wall reveal puzzle",
                tagline: "Walls reveal only when probed or bumped",
                summary: "Enter an apparently empty white/obsidian chamber where invisible walls only materialize as you touch them or fire limited Sonar Probes.",
                tier: .free,
                maxCampaignLevels: 22,
                touchMechanism: "Tap adjacent tile to probe & step, plus a Sonar Ping toggle that reveals a 3×3 patch safely.",
                boundaryRule: "Discovered walls remain permanently etched on the canvas; bumping an invisible wall never forfeits a turn unless Sonar charges are exhausted.",
                howToPlay: [
                    "Tap any adjacent cell to attempt a step. If clear, you advance and mark the tile safe.",
                    "If blocked, the hidden wall crystallizes in view without penalizing you.",
                    "Use limited Sonar Pings to reveal tricky forks from safety and locate the Exit."
                ],
                strategies: [
                    "Hug one side (right-hand rule) first, then spend Sonar Pings only around the center forks.",
                    "Mark dead-end pockets mentally once both walls crystallize."
                ]
            ),
            MazeGameEntry(
                id: "torch_radius",
                name: "Torch Radius",
                pillar: .sensoryStealth,
                inspiration: "Hollow Ground-inspired shrinking ember sightline maze",
                tagline: "Shrinking lantern radius fueled by scattered embers",
                summary: "Explore near-total darkness with a tiny 1–2 tile visibility halo. Gather glowing golden embers to keep your lantern radius alive.",
                tier: .paid,
                maxCampaignLevels: 22,
                touchMechanism: "Tap any illuminated adjacent cell or swipe smoothly; visited breadcrumbs stay faintly sketched.",
                boundaryRule: "Lantern radius never drops below 1 adjacent tile so you are never completely blinded or softlocked.",
                howToPlay: [
                    "Only tiles within your current Torch Radius are illuminated.",
                    "Collect Amber Embers along side passages to restore your radius to 3 tiles.",
                    "Navigate past shadow traps to reach the Jade Beacon."
                ],
                strategies: [
                    "Follow faint visited-breadcrumb dots to backtrack cleanly if a branch terminates without embers.",
                    "Snag the nearest ember before venturing deep into wide dark rooms."
                ]
            ),
            MazeGameEntry(
                id: "guard_cones",
                name: "Guard Cones",
                pillar: .sensoryStealth,
                inspiration: "StealthMaze-inspired raycast vision-cone infiltration",
                tagline: "Slip past wall-occluded sapphire guard vision cones",
                summary: "Patrolling guards sweep 3-tile raycast vision cones blocked by maze walls. Hide behind corners and time your dashes.",
                tier: .free,
                maxCampaignLevels: 22,
                touchMechanism: "Tap adjacent cell or Wait 1 Turn button (≥ 44 pt) to let a guard pivot away.",
                boundaryRule: "Vision cones use strict Bresenham wall-occlusion: solid walls always block guard sightlines cleanly.",
                howToPlay: [
                    "Inspect each Sapphire Guard's patrol arrows and rotating amber vision cone.",
                    "Move or tap Wait 1 Turn to stay outside all active vision cones.",
                    "Stepping inside a cone alerts the guard and costs a life; reach the Exit unseen."
                ],
                strategies: [
                    "Step immediately behind a guard's trailing back arc — guards pivot 90° or reverse at corridor ends.",
                    "Wait 1 Turn just outside a doorway rather than rushing into a corner where cones cross."
                ]
            ),

            // Pillar 3: Physics, Fluids & Turn-Based Strategy
            MazeGameEntry(
                id: "swarm_tide",
                name: "Swarm Tide",
                pillar: .physicsFluid,
                inspiration: "Liquid War-inspired gradient fluid army battle",
                tagline: "Steer 120 fluid particles to engulf rival swarms",
                summary: "Instead of steering a single hero, place a persistent Golden Beacon so your liquid swarm flows around maze walls to surround and convert rival Sapphire/Emerald armies.",
                tier: .free,
                maxCampaignLevels: 20,
                touchMechanism: "Tap or drag anywhere on the maze to relocate your Persistent Gold Beacon — lifting your finger keeps the beacon locked.",
                boundaryRule: "Total particle conservation invariant holds across every simulation tick; converted particles swap team ownership smoothly without disappearing.",
                howToPlay: [
                    "Tap any open corridor to place your Gold Beacon.",
                    "Your 60+ Gold particles flow along shortest gradient paths around walls toward your beacon.",
                    "Surround Sapphire enemy particles from multiple flanks to convert them until 100% of the swarm is yours."
                ],
                strategies: [
                    "Lead your beacon slightly past choke points so your swarm spreads wide before meeting the rival front.",
                    "Pinch smaller Sapphire clusters against dead-end walls rather than colliding head-on in 1-tile tunnels."
                ]
            ),
            MazeGameEntry(
                id: "card_labyrinth",
                name: "Card Labyrinth",
                pillar: .physicsFluid,
                inspiration: "Through The Dalia-inspired tactical deck maze roguelike",
                tagline: "Navigate & phase walls using a tactical 4-card hand",
                summary: "Each turn draw from a tactical deck (`Step`, `Dash 2`, `Phase Wall`, `Ward Shield`, `Swap`). Choose cards and target directions to outwit roaming sentinels.",
                tier: .free,
                maxCampaignLevels: 20,
                touchMechanism: "Tap a Card in the bottom dock to highlight legal target tiles on the board, then tap a highlighted tile to play.",
                boundaryRule: "If no drawn card has a legal move, an Emergency Step 1 card auto-refills so you can never softlock.",
                howToPlay: [
                    "Select a movement or utility card from your 4-card hand.",
                    "Tap one of the illuminated green target cells on the maze to execute the card.",
                    "Use Phase Wall to slip across 1-tile stone partitions and reach the Exit before HP hits zero."
                ],
                strategies: [
                    "Save Phase Wall for the final barrier room rather than spending it early on a minor shortcut.",
                    "Use Ward Shield before intentionally stepping past a patrolling sentinel."
                ]
            ),
            MazeGameEntry(
                id: "timing_steps_3d",
                name: "Timing Steps 3D",
                pillar: .physicsFluid,
                inspiration: "Maze 3D-inspired timing-bar 10-level turn campaign",
                tagline: "Nail the timing bar to earn steps past always-on traps",
                summary: "A 20-stage isometric campaign where a precision timing meter replaces dice rolls. Nail the gold sweet spot for 3 steps—miss into red and traps advance!",
                tier: .paid,
                viewpoint: .isometricThreeQuarter,
                maxCampaignLevels: 20,
                touchMechanism: "Full-width ≥ 56 pt bottom STOP button synchronized with CADisplayLink, plus tap-adjacent step execution.",
                boundaryRule: "Earned steps clamp strictly to [1, 3]; rhythmic floor spikes toggle deterministically at turn end.",
                howToPlay: [
                    "Tap the large STOP BAR button when the cursor crosses Gold (3 steps), Jade (2 steps), or Outer (1 step).",
                    "Spend your earned steps by tapping adjacent safe tiles; hitting an active spike costs 1 HP.",
                    "Reach the Isometric Portal across all 10 campaign stages."
                ],
                strategies: [
                    "Sometimes intentionally stopping on 1–2 steps keeps you parked on a safe stone tile while a floor spike cycles off.",
                    "Never burn your final step onto an armed trap tile!"
                ]
            ),
            MazeGameEntry(
                id: "tilt_ball_maze",
                name: "Tilt Ball Maze",
                pillar: .physicsFluid,
                inspiration: "Rolling Maze-inspired tilted physics board",
                tagline: "Tilt the board via calibrated sensor or virtual gimbal",
                summary: "Roll a gleaming Gold Sphere through wooden/marble bumpers and open pitfalls by tilting the maze board cleanly.",
                tier: .free,
                maxCampaignLevels: 22,
                touchMechanism: "Dual-input: Drag-to-Tilt Virtual Gimbal Pad (glitch-free default) OR optional CoreMotion Accelerometer with 1-tap Calibrate Neutral Angle.",
                boundaryRule: "4× physics sub-stepping prevents high-speed wall tunneling; pitfalls trigger only when ball center passes within 0.65 × radius (forgiving rim grazing).",
                howToPlay: [
                    "Drag the Gimbal Pad (or enable Tilt Sensor + Calibrate) to angle the board.",
                    "Guide the Gold Sphere around bumper walls and past dark Pitfalls.",
                    "Drop gently into the glowing Jade Goal Socket."
                ],
                strategies: [
                    "Counter-tilt slightly right before narrow turns to bleed off excess momentum.",
                    "Tap Calibrate Neutral Angle whenever changing posture on iPad or iPhone."
                ]
            ),
            MazeGameEntry(
                id: "ice_block_push",
                name: "Ice Block Push",
                pillar: .physicsFluid,
                inspiration: "Penguin PUSH-inspired frictionless slide & crush",
                tagline: "Slide on ice and shove crystal blocks to crush foes",
                summary: "Your explorer glides until hitting a solid wall or ice block. Shove heavy ice cubes down corridors to pin and crush patrolling frost beasts.",
                tier: .free,
                maxCampaignLevels: 22,
                touchMechanism: "Tap directional arrow or swipe to glide cleanly; pushing directly against an adjacent ice block launches it across the lane.",
                boundaryRule: "Crushing occurs only when a sliding ice block pins an enemy against a solid wall/boundary; Exit unlocks only once all patrol enemies are crushed.",
                howToPlay: [
                    "Tap a direction or swipe to slide across frictionless ice until stopped by a wall or block.",
                    "Push adjacent Ice Blocks so they slide straight down the corridor.",
                    "Pin every Sapphire Beast against a wall with a sliding block, then glide to the Exit."
                ],
                strategies: [
                    "Position a corner block as an anchor stop before lining up long corridor shots.",
                    "Watch enemy patrol timing — launch blocks when the beast steps onto the wall column."
                ]
            ),

            // Pillar 4: Path-Building, Hacking & Competitive Brawls
            MazeGameEntry(
                id: "maze_forge_td",
                name: "Maze Forge TD",
                pillar: .builderBrawl,
                inspiration: "Maze Forge TD-inspired wall-drawing tower defense",
                tagline: "Draw winding walls to route waves past your towers",
                summary: "Invert traditional maze running: sculpt maze walls and place defensive towers so sapphire waves walk the longest winding gauntlet before reaching your Core.",
                tier: .free,
                maxCampaignLevels: 20,
                touchMechanism: "Explicit segmented Mode Toggle (Wall / Erase / Tower) prevents mis-taps when tapping grid cells.",
                boundaryRule: "Anti-blockade A* invariant: wall placements that would sever every path from Spawn to Core are rejected immediately with a toast.",
                howToPlay: [
                    "Select Build Wall or Place Tower from the mode bar and tap open tiles while spending Gold.",
                    "Lengthen the green preview path from Spawn (top-left) to Core (bottom-right) without sealing it shut.",
                    "Tap Send Wave and survive escalating enemy waves (plus Endless survival)."
                ],
                strategies: [
                    "Create S-curve switchbacks around central Amber Towers so towers fire on enemies twice.",
                    "Upgrade or add slow/splash towers at tight hairpin U-turns."
                ]
            ),
            MazeGameEntry(
                id: "tile_painter",
                name: "Tile Painter",
                pillar: .builderBrawl,
                inspiration: "Tilez-inspired full-board tile conversion puzzle",
                tagline: "Paint every corridor tile gold without trapping yourself",
                summary: "A 25-stage precision puzzle where every step flips floor tiles gold. Paint 100% of walkable tiles without sealing off unvisited pockets.",
                tier: .free,
                maxCampaignLevels: 25,
                touchMechanism: "Tap adjacent tile or swipe + unlimited single-step Undo & dead-end warning indicator.",
                boundaryRule: "Already-painted tiles become impassable (strict Hamiltonian cover) or cost an Undo step; Undo restores exact prior board.",
                howToPlay: [
                    "Each tile you step onto flips Gold and locks behind you.",
                    "Cover every open tile on the grid so zero unpainted floor tiles remain.",
                    "Stuck? Tap Undo to back out of a dead-end pocket cleanly."
                ],
                strategies: [
                    "Clear outer 1-width dead-end loops and corners first before threading through the center.",
                    "Always check parity of remaining islands before stepping across a 1-tile bridge."
                ]
            ),
            MazeGameEntry(
                id: "node_intrusion",
                name: "Node Intrusion",
                pillar: .builderBrawl,
                inspiration: "MAX HACKR V4.0-inspired cyber-network stealth maze",
                tagline: "Breach data servers before security trace hits 100%",
                summary: "Navigate a cyber-network graph of nodes, ICE firewalls, and scrubbers. Breach all Data Vaults and reach Exfil before the Trace Meter reaches 100%.",
                tier: .paid,
                maxCampaignLevels: 22,
                touchMechanism: "Tap any linked network node directly; tap Purge Trace nodes to drop detection by 25%.",
                boundaryRule: "Trace meter clamps strictly to [0, 100]; reaching all vaults unlocks the Exfil node automatically.",
                howToPlay: [
                    "Tap connected neighboring nodes to hop along the cyber-lattice.",
                    "Stepping onto noisy Firewall nodes raises Trace (+20%); Purge nodes lower Trace (-25%).",
                    "Hack every Gold Data Vault and reach the Exfil portal before Trace reaches 100%."
                ],
                strategies: [
                    "Route past at least one Cyan Purge node before diving into high-trace Vault clusters.",
                    "Plan your return route to Exfil before hacking the final Data Vault."
                ]
            ),
            MazeGameEntry(
                id: "arena_spell_brawl",
                name: "Arena Spell Brawl",
                pillar: .builderBrawl,
                inspiration: "Beer Gnomes & Gold-inspired PvP spell-casting maze race",
                tagline: "Race 2–3 rivals for gold while dropping sabotage spells",
                summary: "A fast 2–3 player competitive maze arena (AI bots or Pass & Play) where rivals sprint for popping Gold Chests and cast Wall Drop, Swap, or Slow spells.",
                tier: .free,
                maxCampaignLevels: 20,
                touchMechanism: "Tap adjacent tile to move + compact 3-spell bottom bar (Drop Wall / Slow Rival / Magnet) with big ≥ 44 pt buttons.",
                boundaryRule: "Temporary Wall Drop spells expire after 3 turns and cannot spawn directly on top of any actor or seal the last chest.",
                howToPlay: [
                    "Collect Gold Chests spawning across the arena to reach the target score (5 chests) first.",
                    "Each chest grants Mana — spend Mana on Wall Drop (block a rival), Frost Slow, or Dash.",
                    "Play solo against Sapphire/Emerald AI bots or switch to 2–3P Pass & Play."
                ],
                strategies: [
                    "Drop a temporary Stone Wall right in front of a rival 1 step away from a Gold Chest.",
                    "Save Dash for simultaneous contested chest spawns in the center arena."
                ]
            )
        ]
    }
}

public extension MazeGameEntry {
    var pieces: [String] {
        switch pillar {
        case .shiftingGeometry:
            return ["Explorer token, solid/linked/sliding wall blocks, and the glowing Exit portal (plus Camera/Floor switches where applicable)."]
        case .sensoryStealth:
            return ["Explorer token, roving Guard cones / Acoustic Stalker, Torch/Echo pulse charges, and the hidden Exit."]
        case .physicsFluid:
            return ["Explorer marker, Ice blocks, Card-Labyrinth sentinels, Tilt Ball, or Swarm particles + Exit."]
        case .builderBrawl:
            return ["Wave creeps, buildable Wall/Turret towers, Mana/Gold chests, Tile Painter markers, or Node Intrusion links + Exit."]
        }
    }

    var boardSetup: String {
        "Procedural deterministic maze for Stage 1–\(maxCampaignLevels) (\(pillar.rawValue)). Explorer begins at the entry tile with a guaranteed BFS/A*-verified path to the Exit."
    }

    var winAndLossRules: [String] {
        [
            "Win: Reach the Exit portal (or clear all waves / paint all tiles / collect target chests) before hazards trigger.",
            "Loss: Being spotted by a Guard cone, caught by the Stalker, letting creeps breach the Exit, or exhausting your trace/battery/step budget records a loss."
        ]
    }
}
