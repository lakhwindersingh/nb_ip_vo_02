import Foundation
#if canImport(StoreKit)
import StoreKit
#endif

public enum EntitlementTier: String, Sendable, Codable {
    case free
    case pro
}

private final class DailyQuotaLock: @unchecked Sendable {
    static let shared = DailyQuotaLock()
    let lock = NSLock()
}

public final class DailyPlayQuotaManager: @unchecked Sendable {
    public static let freeDailyLimitPerGame = 3
    private let defaults: UserDefaults
    private let storageKey = "com.neutronbinary.varga.dailyPlayQuota.v1"

    public init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    private func key(puzzleID: String, date: Date) -> String {
        let day = Calendar(identifier: .gregorian).startOfDay(for: date)
        return "\(Int(day.timeIntervalSince1970)):\(puzzleID)"
    }

    public func remainingPlays(for entry: IndianGameEntry, entitlement: EntitlementTier, on date: Date = Date()) -> Int? {
        if entitlement == .pro { return nil }
        if entry.tier == .paid { return 0 }
        DailyQuotaLock.shared.lock.lock()
        defer { DailyQuotaLock.shared.lock.unlock() }
        let used = loadCounts(on: date)[key(puzzleID: entry.id, date: date), default: 0]
        return max(0, Self.freeDailyLimitPerGame - used)
    }

    @discardableResult
    public func consumePlay(for entry: IndianGameEntry, entitlement: EntitlementTier, on date: Date = Date()) -> Bool {
        if entitlement == .pro { return true }
        if entry.tier == .paid { return false }
        DailyQuotaLock.shared.lock.lock()
        defer { DailyQuotaLock.shared.lock.unlock() }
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

    @discardableResult
    public func recordPlay(for entry: IndianGameEntry, entitlement: EntitlementTier, on date: Date = Date()) -> Bool {
        consumePlay(for: entry, entitlement: entitlement, on: date)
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

public struct GameMatchRecord: Sendable, Codable, Identifiable {
    public let id: UUID
    public let puzzleID: String
    public let puzzleName: String
    public let level: DifficultyLevel
    public let won: Bool
    public let elapsedSeconds: Int
    public let date: Date
}

public struct AggregateRecord: Sendable, Codable {
    public var wins: Int = 0
    public var losses: Int = 0
    public var winRatePercent: Int {
        let total = wins + losses
        return total == 0 ? 0 : Int((Double(wins) / Double(total) * 100).rounded())
    }
}

public struct PlayerStatsStore: Sendable, Codable {
    public var totalWins: Int = 0
    public var totalLosses: Int = 0
    public var byGame: [String: AggregateRecord] = [:]
    public var history: [GameMatchRecord] = []

    public var summaryRatio: String { "\(totalWins)W : \(totalLosses)L" }
    public var totalPlayed: Int { totalWins + totalLosses }

    public mutating func recordMatch(puzzleID: String, puzzleName: String, level: DifficultyLevel, won: Bool, elapsedSeconds: Int) {
        if won { totalWins += 1 } else { totalLosses += 1 }
        var agg = byGame[puzzleID, default: AggregateRecord()]
        if won { agg.wins += 1 } else { agg.losses += 1 }
        byGame[puzzleID] = agg
        history.insert(GameMatchRecord(id: UUID(), puzzleID: puzzleID, puzzleName: puzzleName, level: level, won: won, elapsedSeconds: elapsedSeconds, date: Date()), at: 0)
        if history.count > 100 { history = Array(history.prefix(100)) }
    }

    private static let storageKey = "com.neutronbinary.varga.playerStats.v1"

    public static func load() -> PlayerStatsStore {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode(PlayerStatsStore.self, from: data) else {
            return PlayerStatsStore()
        }
        return decoded
    }

    public func save() {
        if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }
}

public struct IndianGameCampaignProgress: Sendable, Codable {
    public static let maximumStage = 10

    private var stageByTrack: [String: Int] = [:]
    private var completedTracks: Set<String> = []

    private static let storageKey = "com.neutronbinary.varga.gameCampaign.v1"

    public init() {}

    public func currentStage(gameID: String, difficulty: DifficultyLevel) -> Int {
        let stage = stageByTrack[Self.trackKey(gameID: gameID, difficulty: difficulty), default: 1]
        return min(Self.maximumStage, max(1, stage))
    }

    public func isCampaignComplete(gameID: String, difficulty: DifficultyLevel) -> Bool {
        completedTracks.contains(Self.trackKey(gameID: gameID, difficulty: difficulty))
    }

    @discardableResult
    public mutating func recordWin(gameID: String, difficulty: DifficultyLevel) -> Bool {
        let key = Self.trackKey(gameID: gameID, difficulty: difficulty)
        let stage = currentStage(gameID: gameID, difficulty: difficulty)
        guard stage == Self.maximumStage else {
            stageByTrack[key] = stage + 1
            return false
        }
        completedTracks.insert(key)
        return true
    }

    public static func load(defaults: UserDefaults = .standard) -> IndianGameCampaignProgress {
        guard let data = defaults.data(forKey: storageKey),
              let progress = try? JSONDecoder().decode(IndianGameCampaignProgress.self, from: data) else {
            return IndianGameCampaignProgress()
        }
        return progress
    }

    public func save(defaults: UserDefaults = .standard) {
        guard let data = try? JSONEncoder().encode(self) else { return }
        defaults.set(data, forKey: Self.storageKey)
    }

    private static func trackKey(gameID: String, difficulty: DifficultyLevel) -> String {
        "\(gameID):\(difficulty.rawValue)"
    }
}

public actor StoreKit2EntitlementService {
    public static let proProductIDs: [String] = [
        "com.neutronbinary.varga.pro.monthly",
        "com.neutronbinary.varga.pro.annual",
        "com.neutronbinary.varga.pro.lifetime",
    ]

    private var tier: EntitlementTier
    private var updatesTask: Task<Void, Never>?

    public init() { self.tier = .free }
    deinit { updatesTask?.cancel() }

    public func currentTier() -> EntitlementTier { tier }

    public func startTransactionListener(onEntitlementUpdated: @escaping @Sendable (EntitlementTier) -> Void) {
        #if canImport(StoreKit)
        updatesTask?.cancel()
        updatesTask = Task {
            for await verification in Transaction.updates {
                guard case .verified(let transaction) = verification else { continue }
                await transaction.finish()
                let updatedTier = await self.refreshEntitlements()
                onEntitlementUpdated(updatedTier)
            }
        }
        #endif
    }

    @discardableResult
    public func refreshEntitlements() async -> EntitlementTier {
        #if canImport(StoreKit)
        for await verification in Transaction.currentEntitlements {
            if case .verified(let transaction) = verification,
               Self.proProductIDs.contains(transaction.productID),
               transaction.revocationDate == nil {
                tier = .pro
                return .pro
            }
        }
        #endif
        tier = .free
        return tier
    }

    public func purchasePro() async -> (tier: EntitlementTier, message: String) {
        #if canImport(StoreKit)
        do {
            let products = try await Product.products(for: Self.proProductIDs)
            guard let product = products.first else {
                let currentTier = await refreshEntitlements()
                return (currentTier, "No Pro products are currently available from the App Store.")
            }
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                guard case .verified(let transaction) = verification else {
                    return (tier, "Purchase could not be verified by the App Store.")
                }
                guard Self.proProductIDs.contains(transaction.productID), transaction.revocationDate == nil else {
                    await transaction.finish()
                    return (await refreshEntitlements(), "Purchase is not an active PasaCowrie Pro entitlement.")
                }
                tier = .pro
                await transaction.finish()
                return (.pro, "Payment verified — PasaCowrie Pro is now active!")
            case .pending:
                return (tier, "Payment pending approval — Pro will activate automatically once approved.")
            case .userCancelled:
                return (tier, "Purchase cancelled.")
            @unknown default:
                return (tier, "Purchase could not be completed.")
            }
        } catch {
            return (tier, "StoreKit error: \(error.localizedDescription)")
        }
        #else
        tier = .free
        return (.free, "StoreKit is unavailable; Pro cannot be purchased on this device.")
        #endif
    }

    public func restorePurchases() async -> EntitlementTier {
        #if canImport(StoreKit)
        try? await AppStore.sync()
        #endif
        return await refreshEntitlements()
    }
}
