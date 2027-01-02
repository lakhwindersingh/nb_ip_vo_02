import Foundation
#if canImport(StoreKit)
import StoreKit
#endif

private final class CardQuotaLock: @unchecked Sendable {
    static let shared = CardQuotaLock()
    let lock = NSLock()
}

public struct DailyPlayQuotaManager: @unchecked Sendable {
    public static let maxFreePlaysPerGamePerDay = 3
    private let defaults: UserDefaults
    public init(defaults: UserDefaults = .standard) { self.defaults = defaults }
    private func key(for gameID: String, on date: Date) -> String {
        let cal = Calendar(identifier: .gregorian)
        let c = cal.dateComponents([.year, .month, .day], from: date)
        return "ganjifa.quota.\(gameID).\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
    }
    private func legacyKeys(for gameID: String, on date: Date) -> [String] {
        let cal = Calendar(identifier: .gregorian)
        let c = cal.dateComponents([.year, .month, .day], from: date)
        let suffix = "\(gameID).\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
        return ["patrachakra.quota.\(suffix)", "chakrapatra.quota.\(suffix)"]
    }
    private func storedPlayCount(for key: String, legacyKeys: [String]) -> Int {
        if let value = defaults.object(forKey: key) as? Int { return value }
        for legacyKey in legacyKeys {
            guard let value = defaults.object(forKey: legacyKey) as? Int else { continue }
            defaults.set(value, forKey: key)
            defaults.removeObject(forKey: legacyKey)
            return value
        }
        return 0
    }
    public func playsUsedToday(for gameID: String, on date: Date = Date()) -> Int {
        CardQuotaLock.shared.lock.lock()
        defer { CardQuotaLock.shared.lock.unlock() }
        return storedPlayCount(for: key(for: gameID, on: date), legacyKeys: legacyKeys(for: gameID, on: date))
    }
    public func remainingPlays(for entry: IndianCardGameEntry, isProUnlocked: Bool, on date: Date = Date()) -> Int {
        if isProUnlocked || entry.tier == .paid { return isProUnlocked ? .max : 0 }
        return max(0, Self.maxFreePlaysPerGamePerDay - playsUsedToday(for: entry.id, on: date))
    }
    public func canPlay(_ entry: IndianCardGameEntry, isProUnlocked: Bool, on date: Date = Date()) -> Bool {
        isProUnlocked || (entry.tier == .free && playsUsedToday(for: entry.id, on: date) < Self.maxFreePlaysPerGamePerDay)
    }

    public func consumePlay(for entry: IndianCardGameEntry, isProUnlocked: Bool, on date: Date = Date()) -> Bool {
        if isProUnlocked { return true }
        guard entry.tier == .free else { return false }
        CardQuotaLock.shared.lock.lock()
        defer { CardQuotaLock.shared.lock.unlock() }
        let k = key(for: entry.id, on: date)
        let used = storedPlayCount(for: k, legacyKeys: legacyKeys(for: entry.id, on: date))
        guard used < Self.maxFreePlaysPerGamePerDay else { return false }
        defaults.set(used + 1, forKey: k)
        return true
    }

    public func recordPlay(for gameID: String, on date: Date = Date()) {
        CardQuotaLock.shared.lock.lock()
        defer { CardQuotaLock.shared.lock.unlock() }
        let k = key(for: gameID, on: date)
        let used = storedPlayCount(for: k, legacyKeys: legacyKeys(for: gameID, on: date))
        guard used < Self.maxFreePlaysPerGamePerDay else { return }
        defaults.set(used + 1, forKey: k)
    }
}

public struct CardMatchRecord: Sendable, Codable, Identifiable {
    public let id: UUID
    public let puzzleID: String
    public let puzzleName: String
    public let level: DifficultyLevel
    public let won: Bool
    public let elapsedSeconds: Int
    public let date: Date
    public init(id: UUID = UUID(), puzzleID: String, puzzleName: String, level: DifficultyLevel, won: Bool, elapsedSeconds: Int, date: Date = Date()) {
        self.id = id; self.puzzleID = puzzleID; self.puzzleName = puzzleName; self.level = level; self.won = won; self.elapsedSeconds = elapsedSeconds; self.date = date
    }
}

public struct PlayerStatsStore: Sendable, Codable {
    public private(set) var wins: Int = 0
    public private(set) var losses: Int = 0
    public private(set) var history: [CardMatchRecord] = []
    public var totalPlayed: Int { wins + losses }
    public var summaryRatio: String { "\(wins)W : \(losses)L" }
    public init() {}
    public mutating func recordMatch(puzzleID: String, puzzleName: String, level: DifficultyLevel, won: Bool, elapsedSeconds: Int) {
        if won { wins += 1 } else { losses += 1 }
        history.insert(CardMatchRecord(puzzleID: puzzleID, puzzleName: puzzleName, level: level, won: won, elapsedSeconds: elapsedSeconds), at: 0)
        if history.count > 100 { history.removeLast(history.count - 100) }
    }
    public static func load(from defaults: UserDefaults = .standard) -> PlayerStatsStore {
        let currentKey = "ganjifa.player.stats.v1"
        let legacyKeys = ["patrachakra.player.stats.v1", "chakrapatra.player.stats.v1"]
        if let data = defaults.data(forKey: currentKey),
           let decoded = try? JSONDecoder().decode(PlayerStatsStore.self, from: data) {
            return decoded
        }
        for legacyKey in legacyKeys {
            guard let data = defaults.data(forKey: legacyKey),
                  let decoded = try? JSONDecoder().decode(PlayerStatsStore.self, from: data) else { continue }
            defaults.set(data, forKey: currentKey)
            defaults.removeObject(forKey: legacyKey)
            return decoded
        }
        return PlayerStatsStore()
    }
    public func save(to defaults: UserDefaults = .standard) {
        if let data = try? JSONEncoder().encode(self) {
            defaults.set(data, forKey: "ganjifa.player.stats.v1")
            defaults.removeObject(forKey: "patrachakra.player.stats.v1")
            defaults.removeObject(forKey: "chakrapatra.player.stats.v1")
        }
    }
}

public enum EntitlementTier: String, Sendable, Codable { case free, pro }

public struct CardPurchaseOption: Identifiable, Equatable, Sendable {
    public let id: String
    public let displayName: String
    public let displayPrice: String
    public let billingTerms: String

    public init(id: String, displayName: String, displayPrice: String, billingTerms: String) {
        self.id = id
        self.displayName = displayName
        self.displayPrice = displayPrice
        self.billingTerms = billingTerms
    }
}

public enum StoreKit2ProductCatalog {
    public static let proMonthlyID = "com.neutronbinary.ganjifa.pro.monthly"
    public static let proAnnualID = "com.neutronbinary.ganjifa.pro.annual"
    public static let proLifetimeID = "com.neutronbinary.ganjifa.pro.lifetime"
    public static let legacyProProductIDs = [
        "com.neutronbinary.patrachakra.pro.monthly",
        "com.neutronbinary.patrachakra.pro.annual",
        "com.neutronbinary.patrachakra.pro.lifetime",
        "com.neutronbinary.chakrapatra.pro.monthly",
        "com.neutronbinary.chakrapatra.pro.annual",
        "com.neutronbinary.chakrapatra.pro.lifetime",
    ]
}

public actor StoreKit2EntitlementService {
    public static let proProductIDs: [String] = [
        StoreKit2ProductCatalog.proMonthlyID,
        StoreKit2ProductCatalog.proAnnualID,
        StoreKit2ProductCatalog.proLifetimeID,
    ]
    private static let entitlementProductIDs = proProductIDs + StoreKit2ProductCatalog.legacyProProductIDs

    private var tier: EntitlementTier
    private var updatesTask: Task<Void, Never>?

    public init() { self.tier = .free }

    deinit { updatesTask?.cancel() }

    public func currentTier() -> EntitlementTier { tier }

    public func availableProProducts() async -> [CardPurchaseOption] {
        #if canImport(StoreKit)
        do {
            let products = try await Product.products(for: Self.proProductIDs)
            return Self.proProductIDs.compactMap { productID in
                guard let product = products.first(where: { $0.id == productID }) else { return nil }
                return CardPurchaseOption(
                    id: product.id,
                    displayName: product.displayName,
                    displayPrice: product.displayPrice,
                    billingTerms: Self.billingTerms(for: product)
                )
            }
        } catch {
            return []
        }
        #else
        return []
        #endif
    }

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
               Self.entitlementProductIDs.contains(transaction.productID),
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
        await purchase(productID: StoreKit2ProductCatalog.proAnnualID)
    }

    public func purchase(productID: String) async -> (tier: EntitlementTier, message: String) {
        #if canImport(StoreKit)
        guard Self.proProductIDs.contains(productID) else {
            return (tier, "That Ganjifa Pro product is not available.")
        }
        do {
            let products = try await Product.products(for: [productID])
            guard let product = products.first(where: { $0.id == productID }) else {
                let currentTier = await refreshEntitlements()
                return (currentTier, "This Ganjifa Pro product is not currently available from the App Store.")
            }
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                guard case .verified(let transaction) = verification else {
                    return (tier, "Purchase could not be verified by the App Store.")
                }
                guard transaction.productID == productID, transaction.revocationDate == nil else {
                    await transaction.finish()
                    return (await refreshEntitlements(), "Purchase is not an active Ganjifa Pro entitlement.")
                }
                tier = .pro
                await transaction.finish()
                return (.pro, "Payment verified — Ganjifa Pro is now active!")
            case .pending:
                return (tier, "Payment pending approval — Pro will activate automatically once approved.")
            case .userCancelled:
                return (tier, "Purchase cancelled.")
            @unknown default:
                return (tier, "Unknown StoreKit purchase state.")
            }
        } catch {
            return (tier, "StoreKit error: \(error.localizedDescription)")
        }
        #else
        return (tier, "StoreKit is unavailable on this platform.")
        #endif
    }

    #if canImport(StoreKit)
    private static func billingTerms(for product: Product) -> String {
        guard let subscription = product.subscription else {
            return "One-time purchase; does not renew."
        }
        let period = subscription.subscriptionPeriod
        let unit: String
        switch period.unit {
        case .day: unit = "day"
        case .week: unit = "week"
        case .month: unit = "month"
        case .year: unit = "year"
        @unknown default: unit = "billing period"
        }
        let cadence = period.value == 1 ? unit : "\(period.value) \(unit)s"
        return "Auto-renews every \(cadence). Cancel in Apple account settings."
    }
    #endif

    public func restorePurchases() async -> (tier: EntitlementTier, message: String) {
        #if canImport(StoreKit)
        try? await AppStore.sync()
        let updated = await refreshEntitlements()
        return (updated, updated == .pro ? "Ganjifa Pro purchases restored!" : "No active Ganjifa Pro purchases found.")
        #else
        return (tier, "StoreKit restore is unavailable on this platform.")
        #endif
    }
}
