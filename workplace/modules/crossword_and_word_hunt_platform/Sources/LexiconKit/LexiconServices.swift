import Foundation
#if canImport(StoreKit)
import StoreKit
#endif
#if canImport(NaturalLanguage)
import NaturalLanguage
#endif
#if canImport(CoreSpotlight)
import CoreSpotlight
#endif
#if canImport(CoreHaptics)
import CoreHaptics
#endif

public enum LexiconEntitlementTier: String, Sendable, Codable {
    case free
    case pro
}

private final class LexiconQuotaLock: @unchecked Sendable {
    static let shared = LexiconQuotaLock()
    let lock = NSLock()
}

/// Manages 3 free daily plays per game on Free tier, unlimited on Pro.
public final class LexiconDailyQuotaManager: @unchecked Sendable {
    public static let freeDailyLimitPerGame = 3
    private let defaults: UserDefaults
    private let storageKey = "com.neutronbinary.lexiconforge.dailyQuota.v1"

    public init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    private func dayBucket(date: Date) -> Int {
        Int(Calendar(identifier: .gregorian).startOfDay(for: date).timeIntervalSince1970)
    }

    public func remainingPlays(for entry: LexiconGameEntry, entitlement: LexiconEntitlementTier, on date: Date = Date()) -> Int? {
        if entitlement == .pro { return nil }
        if entry.tier == .paid { return 0 }
        LexiconQuotaLock.shared.lock.lock()
        defer { LexiconQuotaLock.shared.lock.unlock() }
        let k = "\(dayBucket(date: date)):\(entry.id)"
        let used = loadCounts()[k, default: 0]
        return max(0, Self.freeDailyLimitPerGame - used)
    }

    @discardableResult
    public func recordPlay(for entry: LexiconGameEntry, entitlement: LexiconEntitlementTier, on date: Date = Date()) -> Bool {
        if entitlement == .pro { return true }
        if entry.tier == .paid { return false }
        LexiconQuotaLock.shared.lock.lock()
        defer { LexiconQuotaLock.shared.lock.unlock() }
        let today = dayBucket(date: date)
        let prefix = "\(today):"
        var counts = loadCounts().filter { $0.key.hasPrefix(prefix) }
        let k = "\(today):\(entry.id)"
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

public struct LexiconMatchRecord: Sendable, Codable, Identifiable {
    public let id: UUID
    public let gameID: String
    public let gameName: String
    public let stage: Int
    public let won: Bool
    public let elapsedSeconds: Int
    public let date: Date
}

public struct LexiconAggregateRecord: Sendable, Codable {
    public var wins: Int = 0
    public var losses: Int = 0
    public var highestStage: Int = 1
}

public struct LexiconStatsStore: Sendable, Codable {
    public var totalWins: Int = 0
    public var totalLosses: Int = 0
    public var byGame: [String: LexiconAggregateRecord] = [:]
    public var history: [LexiconMatchRecord] = []

    public var summaryRatio: String { "\(totalWins)W : \(totalLosses)L" }
    public var totalPlayed: Int { totalWins + totalLosses }

    public mutating func recordMatch(gameID: String, gameName: String, stage: Int, won: Bool, elapsedSeconds: Int) {
        if won { totalWins += 1 } else { totalLosses += 1 }
        var agg = byGame[gameID, default: LexiconAggregateRecord()]
        if won {
            agg.wins += 1
            agg.highestStage = max(agg.highestStage, stage + 1)
        } else {
            agg.losses += 1
        }
        byGame[gameID] = agg
        history.insert(LexiconMatchRecord(id: UUID(), gameID: gameID, gameName: gameName, stage: stage, won: won, elapsedSeconds: elapsedSeconds, date: Date()), at: 0)
        if history.count > 120 { history = Array(history.prefix(120)) }
    }

    private static let storageKey = "com.neutronbinary.lexiconforge.stats.v1"

    public static func load() -> LexiconStatsStore {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode(LexiconStatsStore.self, from: data) else {
            return LexiconStatsStore()
        }
        return decoded
    }

    public func save() {
        if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }
}

public actor LexiconStoreKitEntitlementService {
    public static let proProductID = "com.neutronbinary.lexiconforge.pro.unlock"

    public init() {}

    public func refreshEntitlements() async -> LexiconEntitlementTier {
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

    public func purchasePro() async -> (tier: LexiconEntitlementTier, message: String) {
        #if canImport(StoreKit)
        if #available(iOS 15.0, macOS 12.0, *) {
            do {
                let products = try await Product.products(for: [Self.proProductID])
                guard let product = products.first else {
                    return (.free, "LexiconForge Pro product is not active in this StoreKit environment.")
                }
                let result = try await product.purchase()
                switch result {
                case .success(let verification):
                    if case .verified(let tx) = verification {
                        await tx.finish()
                        return (.pro, "LexiconForge Pro activated!")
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

    public func restorePurchases() async -> LexiconEntitlementTier {
        #if canImport(StoreKit)
        if #available(iOS 15.0, macOS 12.0, *) {
            try? await AppStore.sync()
        }
        #endif
        return await refreshEntitlements()
    }
}

/// On-device Apple Intelligence / NaturalLanguage semantic & cryptic clue assistant + CoreSpotlight indexer.
public final class LexiconAppleAICoach: @unchecked Sendable {
    public static let shared = LexiconAppleAICoach()
    private init() {}

    /// Produces a non-spoiler contextual nudge using Apple `NLTagger` part-of-speech analysis.
    public func semanticNudge(for targetWord: String, category: String? = nil) -> String {
        let lower = targetWord.lowercased()
        var posLabel = "word"
        #if canImport(NaturalLanguage)
        let tagger = NLTagger(tagSchemes: [.lexicalClass])
        tagger.string = lower
        let (tag, _) = tagger.tag(at: lower.startIndex, unit: .word, scheme: .lexicalClass)
        if let rawTag = tag?.rawValue {
            posLabel = rawTag.lowercased()
        }
        #endif
        let len = lower.count
        let first = targetWord.prefix(1).uppercased()
        if let cat = category, !cat.isEmpty {
            return "Coach Nudge (\(cat)): Think of a \(len)-letter \(posLabel) beginning near '\(first)'."
        }
        return "Coach Nudge: Consider a \(len)-letter \(posLabel) starting with '\(first)'."
    }

    /// Indexes all 20 games in CoreSpotlight for quick Spotlight search launch on iOS/iPadOS.
    public func indexGamesInSpotlight() {
        #if canImport(CoreSpotlight) && !os(macOS)
        let items = WordGameCatalog.shared.allGames.map { entry -> CSSearchableItem in
            let attr = CSSearchableItemAttributeSet(contentType: .text)
            attr.title = entry.name
            attr.contentDescription = entry.tagline
            attr.keywords = [entry.pillar.rawValue, "crossword", "word game", entry.name]
            return CSSearchableItem(uniqueIdentifier: entry.id, domainIdentifier: "com.neutronbinary.lexiconforge", attributeSet: attr)
        }
        CSSearchableIndex.default().indexSearchableItems(items)
        #endif
    }

    public func playSoftFeedback(success: Bool) {
        #if canImport(CoreHaptics) && !os(macOS)
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        if let engine = try? CHHapticEngine() {
            try? engine.start()
            let event = CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: success ? 0.65 : 0.45),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: success ? 0.85 : 0.25),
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

/// Shared WidgetKit-ready snapshot model (small/medium/large adaptive widget feeds).
public struct LexiconDailyWidgetSnapshot: Codable, Sendable {
    public let dateISO: String
    public let dailyClueGameID: String
    public let dailyCluePrompt: String
    public let dailyEchoPreview: String
    public let dailyWheelLetters: [String]
    public let centerLetter: String

    public static func today(date: Date = Date()) -> LexiconDailyWidgetSnapshot {
        let dayNum = Int(Calendar(identifier: .gregorian).startOfDay(for: date).timeIntervalSince1970 / 86400)
        let entries = CleanRoomLexicon.shared.entries
        let picked = entries[abs(dayNum) % entries.count]
        return LexiconDailyWidgetSnapshot(
            dateISO: ISO8601DateFormatter().string(from: date),
            dailyClueGameID: "american_crossword",
            dailyCluePrompt: "\(picked.straightClue) (\(picked.answer.count))",
            dailyEchoPreview: "ST_NE",
            dailyWheelLetters: ["G", "A", "R", "D", "E", "N"],
            centerLetter: "E"
        )
    }
}
