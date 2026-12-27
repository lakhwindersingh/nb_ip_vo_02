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
        let used = loadCounts()[key(puzzleID: entry.id, date: date), default: 0]
        return max(0, Self.freeDailyLimitPerGame - used)
    }

    @discardableResult
    public func recordPlay(for entry: MazeGameEntry, entitlement: MazeEntitlementTier, on date: Date = Date()) -> Bool {
        if entitlement == .pro { return true }
        if entry.tier == .paid { return false }
        MazeQuotaLock.shared.lock.lock()
        defer { MazeQuotaLock.shared.lock.unlock() }
        let k = key(puzzleID: entry.id, date: date)
        var counts = loadCounts()
        let used = counts[k, default: 0]
        guard used < Self.freeDailyLimitPerGame else { return false }
        counts[k] = used + 1
        if let data = try? JSONEncoder().encode(counts) {
            defaults.set(data, forKey: storageKey)
        }
        return true
    }

    private func loadCounts() -> [String: Int] {
        guard let data = defaults.data(forKey: storageKey),
              let counts = try? JSONDecoder().decode([String: Int].self, from: data) else { return [:] }
        return counts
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
        let total = wins + losses
        return total == 0 ? 0 : Int((Double(wins) / Double(total) * 100).rounded())
    }
}

public struct MazeStatsStore: Sendable, Codable {
    public var totalWins: Int = 0
    public var totalLosses: Int = 0
    public var byGame: [String: MazeAggregateRecord] = [:]
    public var history: [MazeMatchRecord] = []

    public var summaryRatio: String { "\(totalWins)W : \(totalLosses)L" }
    public var totalPlayed: Int { totalWins + totalLosses }

    public mutating func recordMatch(gameID: String, gameName: String, stage: Int, won: Bool, elapsedSeconds: Int) {
        if won { totalWins += 1 } else { totalLosses += 1 }
        var agg = byGame[gameID, default: MazeAggregateRecord()]
        if won {
            agg.wins += 1
            agg.highestStage = max(agg.highestStage, stage + 1)
        } else {
            agg.losses += 1
        }
        byGame[gameID] = agg
        history.insert(MazeMatchRecord(id: UUID(), gameID: gameID, gameName: gameName, stage: stage, won: won, elapsedSeconds: elapsedSeconds, date: Date()), at: 0)
        if history.count > 120 { history = Array(history.prefix(120)) }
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
    private init() {}

    public func playWallBumpEcho(intensity: Float = 0.75) {
        #if canImport(CoreHaptics) && !os(macOS)
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        if let engine = try? CHHapticEngine() {
            try? engine.start()
            let event = CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: max(0.1, min(1.0, intensity))),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.35),
                ],
                relativeTime: 0
            )
            if let pattern = try? CHHapticPattern(events: [event], parameters: []),
               let player = try? engine.makePlayer(with: pattern) {
                try? player.start(atTime: 0)
            }
        }
        #endif
    }

    public func playSoftStepEcho(distanceToExit: Int) {
        #if canImport(CoreHaptics) && !os(macOS)
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        let intensity = Float(max(0.15, min(0.95, 1.0 - Double(distanceToExit) * 0.08)))
        if let engine = try? CHHapticEngine() {
            try? engine.start()
            let event = CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.75),
                ],
                relativeTime: 0
            )
            if let pattern = try? CHHapticPattern(events: [event], parameters: []),
               let player = try? engine.makePlayer(with: pattern) {
                try? player.start(atTime: 0)
            }
        }
        #endif
    }
}
