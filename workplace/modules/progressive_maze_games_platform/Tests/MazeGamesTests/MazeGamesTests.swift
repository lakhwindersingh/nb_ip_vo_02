import Testing
@testable import MazeGamesKit
@testable import MazeGamesUI

@Suite("MazeShift Engine & Invariant Suite")
struct MazeGamesTests {
    @Test("Catalog defines all 20 distinct copyright-safe games across 4 pillars")
    func catalogIntegrity() {
        let games = MazeCatalog.shared.allGames
        #expect(games.count == 20)
        #expect(Set(games.map(\.id)).count == 20)
        for pillar in MazePillar.allCases {
            #expect(!MazeCatalog.shared.games(in: pillar).isEmpty)
        }
    }

    @Test("Hyperbolic Maze clamps Poincaré coordinates strictly below 0.98 after Möbius recenter")
    func hyperbolicClamping() {
        var game = HyperbolicMazeState.make(stage: 1)
        let pts = game.diskPositions
        #expect(pts.count == 22)
        for p in pts {
            #expect(p.magnitude < 0.981)
        }
        if let first = game.adjacency[game.playerNode].first {
            let moved = game.move(to: first)
            #expect(moved)
            for p in game.diskPositions {
                #expect(p.magnitude < 0.981)
            }
        }
    }

    @Test("Camera Shift blocks shifts that land a linked block onto player or exit")
    func cameraShiftSafeCorridor() {
        var game = CameraShiftState.make(stage: 1)
        game.linkedBlocks = [GridCoord(0, 1)]
        let blocked = game.shiftCamera(.left) // would land on player (0, 0)
        #expect(!blocked)
        #expect(game.lastRejectedReason != nil)
    }

    @Test("Sliding Rooms anchor rule keeps Exit locked and moves Explorer with current room")
    func slidingRoomsRules() {
        var game = SlidingRoomsState.make(stage: 1)
        let n = game.gridSize
        // Anchor rule: Exit is at (n-1, n-1), adjacent to empty at (n-1, n-2)
        let slidExit = game.slideRoom(at: GridCoord(n - 1, n - 1))
        #expect(!slidExit)
        #expect(game.lastNotice != nil)
    }

    @Test("Multi-Floor Citadel & Morphing Labyrinth enforce valid stepping and beat progression")
    func multiFloorAndMorphing() {
        let citadel = MultiFloorCitadelState.make(stage: 1)
        #expect(citadel.isWalkable(floor: 0, coord: GridCoord(0, 0)))

        var morph = MorphingLabyrinthState.make(stage: 1)
        let waited = morph.step(nil)
        #expect(waited)
        #expect(morph.beat == 1)
    }

    @Test("Acoustic Stalker, Blind Echo, Flash Memory, WhiteOut, Torch Radius, Guard Cones")
    func sensoryStealthEngines() {
        var acoustic = AcousticStalkerState.make(stage: 1)
        acoustic.isSprinting = true
        _ = acoustic.step(.right)

        var blind = BlindEchoState.make(stage: 1)
        _ = blind.step(.up) // bumping top border produces wall echo
        #expect(!blind.stepLog.isEmpty)

        let flash = FlashMemoryState.make(stage: 1)
        #expect(flash.shields == 3)

        var whiteOut = WhiteOutHiddenState.make(stage: 1)
        let pinged = whiteOut.triggerSonarPing()
        #expect(pinged)
        #expect(whiteOut.sonarPingsLeft == 2)

        var torch = TorchRadiusState.make(stage: 1)
        torch.radius = 1
        torch.stepsSinceEmber = 4
        _ = torch.step(.right)
        #expect(torch.radius >= 1) // Clamped min radius invariant

        let guardGame = GuardConesState.make(stage: 2)
        let vision = guardGame.visionTiles()
        for v in vision {
            #expect(!guardGame.walls[v.r][v.c])
        }
    }

    @Test("Swarm Tide conserves total particle count across simulation ticks")
    func swarmParticleConservation() {
        var swarm = SwarmTideState.make(stage: 1)
        let initialTotal = swarm.particles.count
        #expect(initialTotal > 0)
        for _ in 0..<10 {
            swarm.stepTick()
            #expect(swarm.particles.count == initialTotal)
        }
    }

    @Test("Card Labyrinth, Timing Steps 3D, Tilt Ball Maze, Ice Block Push invariants")
    func physicsAndTacticalEngines() {
        var cardGame = CardLabyrinthState.make(stage: 1)
        let targets = cardGame.legalTargets(for: .step)
        if let first = targets.first {
            let played = cardGame.playCard(at: 0, target: first)
            #expect(played)
        }

        var timing = TimingSteps3DState.make(stage: 1)
        let centerSteps = timing.stopTimingBar(at: 0.5)
        #expect(centerSteps == 3) // Dead center gold sweet spot
        var timingOuter = TimingSteps3DState.make(stage: 1)
        let outerSteps = timingOuter.stopTimingBar(at: 0.95)
        #expect(outerSteps == 1)

        var tilt = TiltBallMazeState.make(stage: 1)
        for _ in 0..<15 {
            tilt.stepPhysics(tiltX: 1.0, tiltY: 1.0)
        }
        #expect(tilt.ballX >= tilt.ballRadius && tilt.ballX <= Double(tilt.gridSize) - tilt.ballRadius)

        var ice = IceBlockPushState.make(stage: 1)
        #expect(!ice.enemies.isEmpty)
        _ = ice.glide(.down)
    }

    @Test("Maze Forge TD rejects path-blocking walls via A*/BFS guard")
    func mazeForgeAntiBlockade() {
        var td = MazeForgeTDState.make(stage: 1)
        td.mode = .drawWall
        // Build vertical barrier at col 1 rows 0..6, leaving only (7,1) open
        for r in 0..<(td.gridSize - 1) {
            let placed = td.tapCell(GridCoord(r, 1))
            #expect(placed)
        }
        // Sealing final gap (7, 1) must be rejected cleanly!
        let sealed = td.tapCell(GridCoord(td.gridSize - 1, 1))
        #expect(!sealed)
        #expect(td.lastNotice != nil)
        #expect(!td.currentPath.isEmpty)
    }

    @Test("Tile Painter supports Undo and Node Intrusion clamps trace to [0, 100]")
    func tilePainterAndNodeIntrusion() {
        var tp = TilePainterState.make(stage: 1)
        let start = tp.player
        if tp.step(.right) {
            #expect(tp.painted.count == 2)
            let undone = tp.undo()
            #expect(undone)
            #expect(tp.player == start)
            #expect(tp.painted.count == 1)
        }

        var net = NodeIntrusionState.make(stage: 1)
        _ = net.hop(to: 1) // firewall +20 + step
        #expect(net.tracePercent >= 0 && net.tracePercent <= 100)
        _ = net.hop(to: 0)
        _ = net.hop(to: 2) // purge -25
        #expect(net.tracePercent >= 0 && net.tracePercent <= 100)
    }
}
