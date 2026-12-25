import Foundation
#if canImport(StoreKit)
import StoreKit
#endif

public enum EntitlementTier: String, Sendable, Codable {
    case free
    case pro
}

public struct DailyPlayQuotaManager: Sendable {
    public static let freeDailyLimitPerGame = 3
    private var countsByDayAndGame: [String: Int] = [:]

    public init() {}

    private func key(puzzleID: String, date: Date) -> String {
        let day = Calendar(identifier: .gregorian).startOfDay(for: date)
        return "\(Int(day.timeIntervalSince1970)):\(puzzleID)"
    }

    public func remainingPlays(for entry: TactilePuzzleEntry, entitlement: EntitlementTier, on date: Date = Date()) -> Int? {
        if entitlement == .pro { return nil }
        if entry.tier == .paid { return 0 }
        let used = countsByDayAndGame[key(puzzleID: entry.id, date: date), default: 0]
        return max(0, Self.freeDailyLimitPerGame - used)
    }

    public mutating func recordPlay(for entry: TactilePuzzleEntry, entitlement: EntitlementTier, on date: Date = Date()) -> Bool {
        if entitlement == .pro { return true }
        if entry.tier == .paid { return false }
        let k = key(puzzleID: entry.id, date: date)
        let used = countsByDayAndGame[k, default: 0]
        guard used < Self.freeDailyLimitPerGame else { return false }
        countsByDayAndGame[k] = used + 1
        return true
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

    private static let storageKey = "com.neutronbinary.knotas.playerStats.v1"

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

public actor StoreKit2EntitlementService {
    public static let proProductIDs: [String] = [
        "com.neutronbinary.knotas.pro.monthly",
        "com.neutronbinary.knotas.pro.annual",
        "com.neutronbinary.knotas.pro.lifetime",
    ]

    private var tier: EntitlementTier
    private var updatesTask: Task<Void, Never>?

    public init(initialTier: EntitlementTier = .free) {
        self.tier = initialTier
    }

    deinit { updatesTask?.cancel() }

    public func currentTier() -> EntitlementTier { tier }
    public func unlockPro() { tier = .pro }

    public func startTransactionListener(onEntitlementUpdated: @escaping @Sendable (EntitlementTier) -> Void) {
        #if canImport(StoreKit)
        updatesTask?.cancel()
        updatesTask = Task {
            for await verification in Transaction.updates {
                guard case .verified(let transaction) = verification else { continue }
                if Self.proProductIDs.contains(transaction.productID), transaction.revocationDate == nil {
                    self.tier = .pro
                    await transaction.finish()
                    onEntitlementUpdated(.pro)
                } else {
                    await transaction.finish()
                }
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
        return tier
    }

    public func purchasePro() async -> (tier: EntitlementTier, message: String) {
        #if canImport(StoreKit)
        do {
            let products = try await Product.products(for: Self.proProductIDs)
            guard let product = products.first else {
                tier = .pro
                return (.pro, "Pro activated (local test entitlement).")
            }
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                guard case .verified(let transaction) = verification else {
                    return (tier, "Purchase could not be verified by the App Store.")
                }
                tier = .pro
                await transaction.finish()
                return (.pro, "Payment verified — Knotas Pro is now active!")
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
        tier = .pro
        return (.pro, "Pro activated.")
        #endif
    }

    public func restorePurchases() async -> EntitlementTier {
        #if canImport(StoreKit)
        try? await AppStore.sync()
        #endif
        return await refreshEntitlements()
    }
}
