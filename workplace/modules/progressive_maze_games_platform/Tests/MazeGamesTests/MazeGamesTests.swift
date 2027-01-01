import Foundation
import Testing
@testable import MazeGamesKit
@testable import MazeGamesUI

@Suite("MazeShift Engine & Invariant Suite")
struct MazeGamesTests {
    @Test("Catalog defines all 20 distinct game entries across 4 pillars")
    func catalogIntegrity() {
        let games = MazeCatalog.shared.allGames
        #expect(games.count == 20)
        #expect(Set(games.map(\.id)).count == 20)
        for pillar in MazePillar.allCases {
            #expect(!MazeCatalog.shared.games(in: pillar).isEmpty)
        }
    }

    @Test("Difficulty profiles alter stage pressure while preserving campaign stages")
    func difficultyProfiles() {
        #expect(MazeDifficulty.allCases.map(\.rawValue) == ["Beginner", "Intermediate", "Expert"])
        #expect(MazeDifficulty.beginner.gameplayStage(forCampaignStage: 1) == 1)
        #expect(MazeDifficulty.beginner.gameplayStage(forCampaignStage: 8) == 4)
        #expect(MazeDifficulty.intermediate.gameplayStage(forCampaignStage: 8) == 8)
        #expect(MazeDifficulty.expert.gameplayStage(forCampaignStage: 1) == 4)
        #expect(MazeDifficulty.expert.gameplayStage(forCampaignStage: 8) == 11)
        #expect(MazeDifficulty.beginner.gameplayStage(forCampaignStage: -4) == 1)
        #expect(MazeDifficulty.beginner.gameplayStage(forCampaignStage: Int.max) == 50)
        #expect(MazeDifficulty.expert.gameplayStage(forCampaignStage: Int.max) == 100)
        #expect(MazeDifficulty.expert.gameplayStage(forCampaignStage: Int.min) == 4)
    }

    @Test("Campaign progress is independent by game and difficulty and migrates legacy progress to Intermediate")
    func campaignProgressTracks() {
        let suiteName = "MazeCampaignProgressTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        var progress = MazeCampaignProgress()
        #expect(progress.currentStage(gameID: "hyperbolic_maze", difficulty: .intermediate) == 1)
        #expect(progress.currentStage(gameID: "hyperbolic_maze", difficulty: .beginner) == 1)

        progress.recordWin(gameID: "hyperbolic_maze", difficulty: .beginner, completedStage: 1, maximumStage: 20)
        progress.recordWin(gameID: "hyperbolic_maze", difficulty: .expert, completedStage: 4, maximumStage: 20)
        progress.recordWin(gameID: "camera_shift", difficulty: .beginner, completedStage: 1, maximumStage: 20)
        progress.save(defaults: defaults)

        let loaded = MazeCampaignProgress.load(defaults: defaults)
        #expect(loaded.currentStage(gameID: "hyperbolic_maze", difficulty: .beginner) == 2)
        #expect(loaded.currentStage(gameID: "hyperbolic_maze", difficulty: .expert) == 5)
        #expect(loaded.currentStage(gameID: "camera_shift", difficulty: .beginner) == 2)
        #expect(loaded.currentStage(gameID: "hyperbolic_maze", difficulty: .intermediate) == 1)

        progress.recordWin(gameID: "hyperbolic_maze", difficulty: .beginner, completedStage: 20, maximumStage: 20)
        #expect(progress.currentStage(gameID: "hyperbolic_maze", difficulty: .beginner) == 20)

        progress.recordWin(
            gameID: "hyperbolic_maze",
            difficulty: .expert,
            completedStage: Int.max,
            completedGameplayStage: Int.max,
            maximumStage: 20
        )
        #expect(progress.currentStage(gameID: "hyperbolic_maze", difficulty: .expert) == 20)
        #expect(progress.currentGameplayStage(gameID: "hyperbolic_maze", difficulty: .expert, maximumStage: 20) == 20)

        let migrationDefaults = UserDefaults(suiteName: "\(suiteName).migration")!
        defer { migrationDefaults.removePersistentDomain(forName: "\(suiteName).migration") }
        let migrated = MazeCampaignProgress.load(
            defaults: migrationDefaults,
            legacyIntermediateStages: ["hyperbolic_maze": 6]
        )
        #expect(migrated.currentStage(gameID: "hyperbolic_maze", difficulty: .intermediate) == 6)
        #expect(migrated.currentStage(gameID: "hyperbolic_maze", difficulty: .beginner) == 1)

        var updated = migrated
        updated.recordWin(gameID: "hyperbolic_maze", difficulty: .beginner, completedStage: 1, maximumStage: 20)
        updated.save(defaults: migrationDefaults)
        let reloaded = MazeCampaignProgress.load(
            defaults: migrationDefaults,
            legacyIntermediateStages: ["hyperbolic_maze": 10, "camera_shift": 9]
        )
        #expect(reloaded.currentStage(gameID: "hyperbolic_maze", difficulty: .intermediate) == 6)
        #expect(reloaded.currentStage(gameID: "hyperbolic_maze", difficulty: .beginner) == 2)
        #expect(reloaded.currentStage(gameID: "camera_shift", difficulty: .intermediate) == 1)
    }

    @Test("Stage completion summary reports winner, stage, and elapsed time")
    func stageCompletionSummary() {
        let nextLevel = MazeStageCompletionSummary(
            gameName: "Hyperbolic Maze",
            stage: 4,
            maximumStage: 20,
            won: true,
            elapsedSeconds: 90,
            nextStage: 5
        )
        #expect(nextLevel.title == "Stage 4 Complete")
        #expect(nextLevel.winner == "Winner: You")
        #expect(nextLevel.time == "1:30")
        #expect(nextLevel.nextStage == 5)

        let finalLevel = MazeStageCompletionSummary(
            gameName: "Hyperbolic Maze",
            stage: 20,
            maximumStage: 20,
            won: true,
            elapsedSeconds: -2,
            nextStage: nil
        )
        #expect(finalLevel.title == "Campaign Complete!")
        #expect(finalLevel.time == "0:00")
        #expect(finalLevel.nextStage == nil)
    }

    @Test("Maze statistics saturate counters instead of overflowing")
    func mazeStatsCounterOverflow() {
        var stats = MazeStatsStore()
        stats.totalWins = Int.max
        stats.totalLosses = Int.max
        var aggregate = MazeAggregateRecord()
        aggregate.wins = Int.max
        aggregate.losses = Int.max
        stats.byGame["hyperbolic_maze"] = aggregate

        stats.recordMatch(gameID: "hyperbolic_maze", gameName: "Hyperbolic Maze", stage: Int.max, won: true, elapsedSeconds: 10)

        #expect(stats.totalWins == Int.max)
        #expect(stats.totalLosses == Int.max)
        #expect(stats.totalPlayed == Int.max)
        #expect(stats.byGame["hyperbolic_maze"]?.wins == Int.max)
        #expect(stats.byGame["hyperbolic_maze"]?.winRatePercent == 50)
        #expect(stats.history.first?.stage == 100)
    }

    @Test("Winning a level advances and persists both campaign and gameplay stages")
    func campaignGameplayStageAdvancement() throws {
        let suiteName = "MazeCampaignGameplayStageTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        var progress = MazeCampaignProgress()
        #expect(progress.currentGameplayStage(gameID: "hyperbolic_maze", difficulty: .expert, maximumStage: 20) == 4)

        progress.recordWin(
            gameID: "hyperbolic_maze",
            difficulty: .expert,
            completedStage: 1,
            completedGameplayStage: 4,
            maximumStage: 20
        )
        #expect(progress.currentStage(gameID: "hyperbolic_maze", difficulty: .expert) == 2)
        #expect(progress.currentGameplayStage(gameID: "hyperbolic_maze", difficulty: .expert, maximumStage: 20) == 5)
        progress.save(defaults: defaults)

        let reloaded = MazeCampaignProgress.load(defaults: defaults)
        #expect(reloaded.currentStage(gameID: "hyperbolic_maze", difficulty: .expert) == 2)
        #expect(reloaded.currentGameplayStage(gameID: "hyperbolic_maze", difficulty: .expert, maximumStage: 20) == 5)

        var cappedProgress = reloaded
        cappedProgress.recordWin(
            gameID: "hyperbolic_maze",
            difficulty: .expert,
            completedStage: 20,
            completedGameplayStage: 20,
            maximumStage: 20
        )
        #expect(cappedProgress.currentStage(gameID: "hyperbolic_maze", difficulty: .expert) == 20)
        #expect(cappedProgress.currentGameplayStage(gameID: "hyperbolic_maze", difficulty: .expert, maximumStage: 20) == 20)

        let legacyData = Data(#"{"stageByTrack":{"hyperbolic_maze:Intermediate":6}}"#.utf8)
        let legacyProgress = try JSONDecoder().decode(MazeCampaignProgress.self, from: legacyData)
        #expect(legacyProgress.currentStage(gameID: "hyperbolic_maze", difficulty: .intermediate) == 6)
        #expect(legacyProgress.currentGameplayStage(gameID: "hyperbolic_maze", difficulty: .intermediate, maximumStage: 20) == 6)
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
        let rotatedExit = game.rotateRoom(at: GridCoord(n - 1, n - 1))
        let rotatedInvalidCoordinate = game.rotateRoom(at: GridCoord(-1, 0))
        #expect(!rotatedExit)
        #expect(!rotatedInvalidCoordinate)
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

    @Test("Torch Radius light cannot pass through an intervening wall")
    func torchVisibilityStopsAtWalls() {
        var torch = TorchRadiusState.make(stage: 1)
        torch.gridSize = 5
        torch.walls = Array(repeating: Array(repeating: false, count: 5), count: 5)
        torch.walls[2][1] = true
        torch.player = GridCoord(2, 0)
        torch.radius = 4

        #expect(torch.isVisible(GridCoord(2, 1)))
        #expect(!torch.isVisible(GridCoord(2, 2)))
        #expect(torch.isVisible(GridCoord(1, 0)))

        torch.walls = [[false, false, false], [false], [false, false, false]]
        torch.gridSize = 3
        torch.player = GridCoord(0, 0)
        #expect(!torch.isVisible(GridCoord(2, 2)))
    }

    @Test("Guard light shafts stop at walls and share their gameplay coverage")
    func guardVisionRaysStopAtWalls() {
        var guards = GuardConesState.make(stage: 1)
        guards.gridSize = 5
        guards.walls = Array(repeating: Array(repeating: false, count: 5), count: 5)
        guards.walls[2][2] = true
        guards.guards = [GuardPatrol(coord: GridCoord(2, 0), facing: .right)]

        let rays = guards.visionRays
        #expect(rays == [[GridCoord(2, 1)]])
        #expect(guards.visionTiles() == Set([GridCoord(2, 1)]))
    }

    @Test("Swarm Tide conserves total particle count across simulation ticks")
    func swarmParticleConservation() {
        var swarm = SwarmTideState.make(stage: 1)
        let initialTotal = swarm.particles.count
        #expect(initialTotal > 0)
        let startingBeacon = swarm.playerBeacon
        swarm.setBeacon(GridCoord(-1, 0))
        #expect(swarm.playerBeacon == startingBeacon)
        var terminalSwarm = SwarmTideState.make(stage: 1)
        terminalSwarm.won = true
        let terminalBeacon = terminalSwarm.playerBeacon
        terminalSwarm.setBeacon(GridCoord(0, 0))
        #expect(terminalSwarm.playerBeacon == terminalBeacon)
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

    @Test("Physics engines reject non-finite inputs and malformed board geometry")
    func physicsRejectsMalformedInputs() {
        var tilt = TiltBallMazeState.make(stage: 1)
        tilt.stepPhysics(tiltX: .nan, tiltY: 0)
        #expect(tilt.ballX == 0.5)
        #expect(tilt.ballY == 0.5)

        tilt.stepPhysics(tiltX: 0, tiltY: 0, dt: .infinity)
        #expect(tilt.ballX == 0.5)
        #expect(tilt.ballY == 0.5)

        var malformedIce = IceBlockPushState.make(stage: 1)
        malformedIce.gridSize = Int.max
        malformedIce.walls = []
        let acceptedMalformedMove = malformedIce.glide(.down)
        #expect(!acceptedMalformedMove)
    }

    @Test("Maze Forge TD rejects path-blocking walls via A*/BFS guard")
    func mazeForgeAntiBlockade() {
        var td = MazeForgeTDState.make(stage: 1)
        let rejectsNegativeCoordinate = td.tapCell(GridCoord(-1, 0))
        let rejectsOutOfBoundsCoordinate = td.tapCell(GridCoord(td.gridSize, 0))
        #expect(!rejectsNegativeCoordinate)
        #expect(!rejectsOutOfBoundsCoordinate)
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

    @Test("Pathfinder rejects ragged grids and generated mazes remain connected")
    func pathfinderGridShapeAndConnectivity() {
        #expect(MazePathfinder.shortestPath(
            walls: [[false, true], [false]],
            from: GridCoord(0, 0),
            to: GridCoord(1, 0)
        ) == nil)
        for size in 5...10 {
            let walls = MazePathfinder.generateMaze(rows: size, cols: size, seed: UInt64(size))
            #expect(MazePathfinder.isReachable(
                walls: walls,
                from: GridCoord(0, 0),
                to: GridCoord(size - 1, size - 1)
            ))
        }
    }

    @Test("Arena chest respawn chooses an available tile without random softlock")
    func arenaChestRespawnAlwaysUsesAvailableTile() {
        let seed = (1...10_000).first { candidateSeed in
            var rng = MazeSeedRNG(seed: UInt64(candidateSeed + 1))
            for _ in 0..<24 {
                let row = rng.nextInt(upperBound: 8)
                let col = rng.nextInt(upperBound: 8)
                if row == 1 && col == 1 { return false }
            }
            return true
        }!
        var arena = ArenaSpellBrawlState.make(stage: 1, playerCount: 2, passAndPlay: true, seed: UInt64(seed))
        arena.walls = Array(repeating: Array(repeating: true, count: arena.gridSize), count: arena.gridSize)
        arena.actors[0].coord = GridCoord(0, 0)
        arena.actors[1].coord = GridCoord(0, arena.gridSize - 1)
        arena.walls[0][1] = false
        arena.walls[1][1] = false
        arena.chests = [GridCoord(0, 1)]

        let collectedChest = arena.stepCurrent(.right)
        #expect(collectedChest)
        #expect(arena.chests == [GridCoord(1, 1)])
    }

    @Test("Daily quota storage drops expired day buckets")
    func dailyQuotaStorageRemainsBounded() throws {
        let suiteName = "mazeshift.quota.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }
        let entry = MazeCatalog.shared.allGames.first { $0.tier == .free }!
        let quota = MazeDailyPlayQuotaManager(defaults: defaults)
        let previousDay = Date(timeIntervalSince1970: 1_735_689_600)
        let nextDay = previousDay.addingTimeInterval(86_400)

        #expect(quota.recordPlay(for: entry, entitlement: .free, on: previousDay))
        #expect(quota.recordPlay(for: entry, entitlement: .free, on: nextDay))
        let rawData = try #require(defaults.data(forKey: "com.neutronbinary.mazeshift.dailyPlayQuota.v1"))
        let storedCounts = try JSONDecoder().decode([String: Int].self, from: rawData)
        #expect(storedCounts.count == 1)
        #expect(storedCounts.values.first == 1)
    }

    @Test("Tile Painter supports Undo and Node Intrusion clamps trace to [0, 100]")
    func tilePainterAndNodeIntrusion() {
        var tp = TilePainterState.make(stage: 1)
        let start = tp.player
        let moved = tp.step(.right)
        #expect(moved)
        #expect(tp.painted.count == 2)
        let undone = tp.undo()
        #expect(undone)
        #expect(tp.player == start)
        #expect(tp.painted.count == 1)
        #expect(tp.moves == 0)

        var net = NodeIntrusionState.make(stage: 1)
        _ = net.hop(to: 1) // firewall +20 + step
        #expect(net.tracePercent >= 0 && net.tracePercent <= 100)
        _ = net.hop(to: 0)
        _ = net.hop(to: 2) // purge -25
        #expect(net.tracePercent >= 0 && net.tracePercent <= 100)
    }

    @Test("Campaigns add ten advanced stages with stronger stage scaling")
    func advancedCampaignProgression() {
        for entry in MazeCatalog.shared.allGames {
            #expect(entry.maxCampaignLevels >= 20)
        }

        #expect(CameraShiftState.make(stage: 20).rows > CameraShiftState.make(stage: 10).rows)
        #expect(SlidingRoomsState.make(stage: 11).gridSize > SlidingRoomsState.make(stage: 10).gridSize)
        #expect(MultiFloorCitadelState.make(stage: 20).gridSize > MultiFloorCitadelState.make(stage: 10).gridSize)
        #expect(BlindEchoState.make(stage: 20).gridSize > BlindEchoState.make(stage: 10).gridSize)
        #expect(CardLabyrinthState.make(stage: 20).sentinels.count > CardLabyrinthState.make(stage: 10).sentinels.count)
        #expect(TimingSteps3DState.make(stage: 20).stage == 20)
        #expect(TilePainterState.make(stage: 20).stage == 20)
        #expect(TilePainterState.make(stage: 20).gridSize > TilePainterState.make(stage: 10).gridSize)
        #expect(NodeIntrusionState.make(stage: 20).tracePercent > NodeIntrusionState.make(stage: 10).tracePercent)

        var earlyWave = MazeForgeTDState.make(stage: 10)
        var advancedWave = MazeForgeTDState.make(stage: 20)
        earlyWave.startWave()
        advancedWave.startWave()
        #expect(advancedWave.enemies.count > earlyWave.enemies.count)
        #expect((advancedWave.enemies.first?.hp ?? 0) > (earlyWave.enemies.first?.hp ?? 0))
        #expect(ArenaSpellBrawlState.make(stage: 20).targetScore > ArenaSpellBrawlState.make(stage: 10).targetScore)

        let earlySwarm = SwarmTideState.make(stage: 10)
        let advancedSwarm = SwarmTideState.make(stage: 20)
        let particleCoords = advancedSwarm.particles.map { GridCoord($0.r, $0.c) }
        #expect(advancedSwarm.enemyCount > earlySwarm.enemyCount)
        #expect(Set(particleCoords).count == particleCoords.count)
        #expect(!advancedSwarm.walls[advancedSwarm.playerBeacon.r][advancedSwarm.playerBeacon.c])
    }

    @Test("Privacy and product notices describe local data, purchases, and accessibility limits")
    func privacyAndDisclaimersInvariants() {
        let registry = MazeShiftLegalRegistry.shared
        #expect(registry.sections.count >= 8)

        let privacySections = registry.sections(for: .privacy)
        #expect(privacySections.count >= 3)
        let allPrivacyText = privacySections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
        #expect(allPrivacyText.contains("zero telemetry") || allPrivacyText.contains("on-device"))
        #expect(allPrivacyText.contains("coppa"))
        #expect(allPrivacyText.contains("storekit"))

        let disclaimerSections = registry.sections(for: .disclaimers)
        #expect(disclaimerSections.count >= 3)
        let allDisclaimerText = disclaimerSections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
        #expect(allDisclaimerText.contains("third-party names") || allDisclaimerText.contains("respective owners"))
        #expect(allDisclaimerText.contains("motion") || allDisclaimerText.contains("visual comfort"))

        let complianceSections = registry.sections(for: .compliance)
        #expect(complianceSections.count >= 2)
        let allComplianceText = complianceSections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
        #expect(allComplianceText.contains("ada") || allComplianceText.contains("accessibility"))
        #expect(allComplianceText.contains("no ada") || allComplianceText.contains("no wcag"))

        let allLegalText = registry.sections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
        #expect(!allLegalText.contains("context engineering"))
        #expect(!allLegalText.contains("quad-space"))
        #expect(!allLegalText.contains("certified"))
    }
}
