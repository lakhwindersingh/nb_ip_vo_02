import Foundation

public struct DailyPlayQuotaManager: @unchecked Sendable {
    public static let maxFreePlaysPerGamePerDay = 3
    private let defaults: UserDefaults
    public init(defaults: UserDefaults = .standard) { self.defaults = defaults }
    private func key(for gameID: String, on date: Date) -> String {
        let cal = Calendar(identifier: .gregorian)
        let c = cal.dateComponents([.year, .month, .day], from: date)
        return "chakra.quota.\(gameID).\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
    }
    public func playsUsedToday(for gameID: String, on date: Date = Date()) -> Int { defaults.integer(forKey: key(for: gameID, on: date)) }
    public func remainingPlays(for entry: IndianCardGameEntry, isProUnlocked: Bool, on date: Date = Date()) -> Int {
        if isProUnlocked || entry.tier == .paid { return isProUnlocked ? .max : 0 }
        return max(0, Self.maxFreePlaysPerGamePerDay - playsUsedToday(for: entry.id, on: date))
    }
    public func canPlay(_ entry: IndianCardGameEntry, isProUnlocked: Bool, on date: Date = Date()) -> Bool {
        isProUnlocked || (entry.tier == .free && playsUsedToday(for: entry.id, on: date) < Self.maxFreePlaysPerGamePerDay)
    }
    public func recordPlay(for gameID: String, on date: Date = Date()) {
        let k = key(for: gameID, on: date)
        defaults.set(defaults.integer(forKey: k) + 1, forKey: k)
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
        guard let data = defaults.data(forKey: "chakra.player.stats.v1"),
              let decoded = try? JSONDecoder().decode(PlayerStatsStore.self, from: data) else { return PlayerStatsStore() }
        return decoded
    }
    public func save(to defaults: UserDefaults = .standard) {
        if let data = try? JSONEncoder().encode(self) { defaults.set(data, forKey: "chakra.player.stats.v1") }
    }
}

public enum EntitlementTier: String, Sendable, Codable { case free, pro }

public enum StoreKit2ProductCatalog {
    public static let proMonthlyID = "com.neutronbinary.chakra.pro.monthly"
    public static let proLifetimeID = "com.neutronbinary.chakra.pro.lifetime"
}

@MainActor
public final class StoreKit2EntitlementService: ObservableObject {
    @Published public private(set) var tier: EntitlementTier
    private let defaults: UserDefaults
    private let key = "chakra.entitlement.tier"
    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let raw = defaults.string(forKey: key) ?? EntitlementTier.free.rawValue
        self.tier = EntitlementTier(rawValue: raw) ?? .free
    }
    public var isProUnlocked: Bool { tier == .pro }
    public func activatePro() { tier = .pro; defaults.set(tier.rawValue, forKey: key) }
    public func restoreFreeForTesting() { tier = .free; defaults.set(tier.rawValue, forKey: key) }
}
