import Foundation
#if canImport(StoreKit)
import StoreKit
#endif
#if canImport(CoreHaptics)
import CoreHaptics
#endif

public enum MazeEntitlementTier: String, Sendable, Codable {
    case free
    case pro
}

private final class MazeQuotaLock: @unchecked Sendable {
    static let shared = MazeQuotaLock()
    let lock = NSLock()
}

public final class MazeDailyPlayQuotaManager: @unchecked Sendable {
    public static let freeDailyLimitPerGame = 3
    private let defaults: UserDefaults
    private let storageKey = "com.neutronbinary.mazeshift.dailyPlayQuota.v1"

    public init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    private func key(puzzleID: String, date: Date) -> String {
        let day = Calendar(identifier: .gregorian).startOfDay(for: date)
        return "\(Int(day.timeIntervalSince1970)):\(puzzleID)"
    }

    public func remainingPlays(for entry: MazeGameEntry, entitlement: MazeEntitlementTier, on date: Date = Date()) -> Int? {
        if entitlement == .pro { return nil }
        if entry.tier == .paid { return 0 }
        MazeQuotaLock.shared.lock.lock()
        defer { MazeQuotaLock.shared.lock.unlock() }
        let used = loadCounts(on: date)[key(puzzleID: entry.id, date: date), default: 0]
        return max(0, Self.freeDailyLimitPerGame - used)
    }

    @discardableResult
    public func recordPlay(for entry: MazeGameEntry, entitlement: MazeEntitlementTier, on date: Date = Date()) -> Bool {
        if entitlement == .pro { return true }
        if entry.tier == .paid { return false }
        MazeQuotaLock.shared.lock.lock()
        defer { MazeQuotaLock.shared.lock.unlock() }
        let k = key(puzzleID: entry.id, date: date)
        var counts = loadCounts(on: date)
        let used = counts[k, default: 0]
        guard used < Self.freeDailyLimitPerGame else { return false }
        counts[k] = used + 1
        if let data = try? JSONEncoder().encode(counts) {
            defaults.set(data, forKey: storageKey)
        }
        return true
    }

    private func loadCounts(on date: Date) -> [String: Int] {
        guard let data = defaults.data(forKey: storageKey),
              let counts = try? JSONDecoder().decode([String: Int].self, from: data) else { return [:] }
        let earliestDay = Int(Calendar(identifier: .gregorian).startOfDay(for: date).timeIntervalSince1970)
        let currentCounts = counts.filter { item in
            guard let separator = item.key.firstIndex(of: ":"),
                  let storedDay = Int(item.key[..<separator]) else { return false }
            return storedDay >= earliestDay
        }
        if currentCounts.count != counts.count,
           let prunedData = try? JSONEncoder().encode(currentCounts) {
            defaults.set(prunedData, forKey: storageKey)
        }
        return currentCounts
    }
}

public struct MazeMatchRecord: Sendable, Codable, Identifiable {
    public let id: UUID
    public let gameID: String
    public let gameName: String
    public let stage: Int
    public let won: Bool
    public let elapsedSeconds: Int
    public let date: Date
}

public struct MazeAggregateRecord: Sendable, Codable {
    public var wins: Int = 0
    public var losses: Int = 0
    public var highestStage: Int = 1
    public var winRatePercent: Int {
        let safeWins = Double(max(0, wins))
        let total = safeWins + Double(max(0, losses))
        return total == 0 ? 0 : Int((safeWins / total * 100).rounded())
    }
}

public struct MazeStatsStore: Sendable, Codable {
    public var totalWins: Int = 0
    public var totalLosses: Int = 0
    public var byGame: [String: MazeAggregateRecord] = [:]
    public var history: [MazeMatchRecord] = []

    public var summaryRatio: String { "\(totalWins)W : \(totalLosses)L" }
    public var totalPlayed: Int {
        let (total, overflow) = max(0, totalWins).addingReportingOverflow(max(0, totalLosses))
        return overflow ? Int.max : total
    }

    public mutating func recordMatch(gameID: String, gameName: String, stage: Int, won: Bool, elapsedSeconds: Int) {
        let safeStage = min(100, max(1, stage))
        if won { totalWins = Self.incremented(totalWins) } else { totalLosses = Self.incremented(totalLosses) }
        var agg = byGame[gameID, default: MazeAggregateRecord()]
        if won {
            agg.wins = Self.incremented(agg.wins)
            agg.highestStage = max(agg.highestStage, min(100, safeStage + 1))
        } else {
            agg.losses = Self.incremented(agg.losses)
        }
        byGame[gameID] = agg
        history.insert(MazeMatchRecord(id: UUID(), gameID: gameID, gameName: gameName, stage: safeStage, won: won, elapsedSeconds: elapsedSeconds, date: Date()), at: 0)
        if history.count > 120 { history = Array(history.prefix(120)) }
    }

    private static func incremented(_ value: Int) -> Int {
        let safeValue = max(0, value)
        return safeValue == Int.max ? Int.max : safeValue + 1
    }

    private static let storageKey = "com.neutronbinary.mazeshift.playerStats.v1"

    public static func load() -> MazeStatsStore {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode(MazeStatsStore.self, from: data) else {
            return MazeStatsStore()
        }
        return decoded
    }

    public func save() {
        if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }
}

public struct MazeCampaignProgress: Sendable, Codable {
    private var stageByTrack: [String: Int] = [:]
    private var gameplayStageByTrack: [String: Int]?

    private static let storageKey = "com.neutronbinary.mazeshift.campaignProgress.v1"

    public init(legacyIntermediateStages: [String: Int] = [:]) {
        gameplayStageByTrack = [:]
        for (gameID, stage) in legacyIntermediateStages where stage > 1 {
            stageByTrack[Self.trackKey(gameID: gameID, difficulty: .intermediate)] = stage
        }
    }

    public func currentStage(
        gameID: String,
        difficulty: MazeDifficulty
    ) -> Int {
        min(100, max(1, stageByTrack[Self.trackKey(gameID: gameID, difficulty: difficulty), default: 1]))
    }

    public func currentGameplayStage(
        gameID: String,
        difficulty: MazeDifficulty,
        maximumStage: Int
    ) -> Int {
        let key = Self.trackKey(gameID: gameID, difficulty: difficulty)
        let fallbackStage = difficulty.gameplayStage(forCampaignStage: currentStage(gameID: gameID, difficulty: difficulty))
        let safeMaximum = min(100, max(1, maximumStage))
        return min(safeMaximum, max(1, gameplayStageByTrack?[key] ?? fallbackStage))
    }

    public mutating func recordWin(
        gameID: String,
        difficulty: MazeDifficulty,
        completedStage: Int,
        completedGameplayStage: Int? = nil,
        maximumStage: Int
    ) {
        let key = Self.trackKey(gameID: gameID, difficulty: difficulty)
        let safeMaximum = min(100, max(1, maximumStage))
        let nextStage = Self.nextStage(after: completedStage, maximumStage: safeMaximum)
        stageByTrack[key] = max(stageByTrack[key, default: 1], nextStage)
        var gameplayStages = gameplayStageByTrack ?? [:]
        let completedGameplayStage = completedGameplayStage ?? difficulty.gameplayStage(forCampaignStage: completedStage)
        let nextGameplayStage = Self.nextStage(after: completedGameplayStage, maximumStage: safeMaximum)
        gameplayStages[key] = max(gameplayStages[key, default: 1], nextGameplayStage)
        gameplayStageByTrack = gameplayStages
    }

    private static func nextStage(after completedStage: Int, maximumStage: Int) -> Int {
        let safeCompletedStage = max(1, completedStage)
        return safeCompletedStage >= maximumStage ? maximumStage : safeCompletedStage + 1
    }

    public static func load(
        defaults: UserDefaults = .standard,
        legacyIntermediateStages: [String: Int] = [:]
    ) -> MazeCampaignProgress {
        guard let data = defaults.data(forKey: storageKey),
              let progress = try? JSONDecoder().decode(MazeCampaignProgress.self, from: data) else {
            let migratedProgress = MazeCampaignProgress(legacyIntermediateStages: legacyIntermediateStages)
            migratedProgress.save(defaults: defaults)
            return migratedProgress
        }
        return progress
    }

    public func save(defaults: UserDefaults = .standard) {
        guard let data = try? JSONEncoder().encode(self) else { return }
        defaults.set(data, forKey: Self.storageKey)
    }

    private static func trackKey(gameID: String, difficulty: MazeDifficulty) -> String {
        "\(gameID):\(difficulty.rawValue)"
    }
}

public actor MazeStoreKitEntitlementService {
    public static let proProductID = "com.neutronbinary.mazeshift.pro.unlock"

    public init() {}

    public func refreshEntitlements() async -> MazeEntitlementTier {
        #if canImport(StoreKit)
        if #available(iOS 15.0, macOS 12.0, *) {
            for await verification in Transaction.currentEntitlements {
                if case .verified(let tx) = verification, tx.productID == Self.proProductID, tx.revocationDate == nil {
                    return .pro
                }
            }
        }
        #endif
        return .free
    }

    public func purchasePro() async -> (tier: MazeEntitlementTier, message: String) {
        #if canImport(StoreKit)
        if #available(iOS 15.0, macOS 12.0, *) {
            do {
                let products = try await Product.products(for: [Self.proProductID])
                guard let product = products.first else {
                    return (.free, "MazeShift Pro product is not yet active in this StoreKit environment.")
                }
                let result = try await product.purchase()
                switch result {
                case .success(let verification):
                    if case .verified(let tx) = verification {
                        await tx.finish()
                        return (.pro, "MazeShift Pro unlocked!")
                    }
                    return (.free, "Transaction could not be verified.")
                case .userCancelled:
                    return (.free, "Purchase cancelled.")
                case .pending:
                    return (.free, "Purchase pending approval.")
                @unknown default:
                    return (.free, "Purchase did not complete.")
                }
            } catch {
                return (.free, "StoreKit error: \(error.localizedDescription)")
            }
        }
        #endif
        return (.free, "StoreKit unavailable on this platform.")
    }

    public func restorePurchases() async -> MazeEntitlementTier {
        #if canImport(StoreKit)
        if #available(iOS 15.0, macOS 12.0, *) {
            try? await AppStore.sync()
        }
        #endif
        return await refreshEntitlements()
    }
}

/// Safe, non-blocking sensory cue synthesizer wrapping CoreHaptics + spatial echo descriptors.
public final class MazeSensoryFeedback: @unchecked Sendable {
    public static let shared = MazeSensoryFeedback()
    #if canImport(CoreHaptics) && !os(macOS)
    private let engine: CHHapticEngine?
    private let engineLock = NSLock()
    private var engineStarted = false
    #endif

    private init() {
        #if canImport(CoreHaptics) && !os(macOS)
        engine = CHHapticEngine.capabilitiesForHardware().supportsHaptics ? try? CHHapticEngine() : nil
        engine?.stoppedHandler = { [weak self] _ in self?.markEngineStopped() }
        engine?.resetHandler = { [weak self] in self?.markEngineStopped() }
        #endif
    }

    #if canImport(CoreHaptics) && !os(macOS)
    private func markEngineStopped() {
        engineLock.lock()
        engineStarted = false
        engineLock.unlock()
    }
    #endif

    public func playWallBumpEcho(intensity: Float = 0.75) {
        playTransient(intensity: intensity, sharpness: 0.35)
    }

    public func playSoftStepEcho(distanceToExit: Int) {
        let intensity = Float(max(0.15, min(0.95, 1.0 - Double(distanceToExit) * 0.08)))
        playTransient(intensity: intensity, sharpness: 0.75)
    }

    private func playTransient(intensity: Float, sharpness: Float) {
        #if canImport(CoreHaptics) && !os(macOS)
        guard let engine else { return }
        let event = CHHapticEvent(
            eventType: .hapticTransient,
            parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: max(0.1, min(1.0, intensity))),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: max(0.0, min(1.0, sharpness))),
            ],
            relativeTime: 0
        )
        guard let pattern = try? CHHapticPattern(events: [event], parameters: []) else { return }
        engineLock.lock()
        defer { engineLock.unlock() }
        do {
            if !engineStarted {
                try engine.start()
                engineStarted = true
            }
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            return
        }
        #endif
    }
}
