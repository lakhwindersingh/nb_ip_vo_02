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
#if canImport(AVFoundation)
import AVFoundation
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

public struct LexiconPurchaseOption: Identifiable, Equatable, Sendable {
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

public actor LexiconStoreKitEntitlementService {
    public static let proProductID = "com.neutronbinary.lexiconforge.pro.unlock"

    public init() {}

    public func availablePurchaseOptions() async -> [LexiconPurchaseOption] {
        #if canImport(StoreKit)
        if #available(iOS 15.0, macOS 12.0, *) {
            guard let product = try? await Product.products(for: [Self.proProductID]).first(where: { $0.id == Self.proProductID }) else {
                return []
            }
            return [LexiconPurchaseOption(
                id: product.id,
                displayName: product.displayName,
                displayPrice: product.displayPrice,
                billingTerms: product.subscription == nil ? "One-time purchase; does not renew." : Self.billingTerms(for: product)
            )]
        }
        #endif
        return []
    }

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
        await purchase(productID: Self.proProductID)
    }

    public func purchase(productID: String) async -> (tier: LexiconEntitlementTier, message: String) {
        #if canImport(StoreKit)
        guard productID == Self.proProductID else { return (.free, "That LexiconForge Pro product is not available.") }
        if #available(iOS 15.0, macOS 12.0, *) {
            do {
                let products = try await Product.products(for: [productID])
                guard let product = products.first(where: { $0.id == productID }) else {
                    return (.free, "LexiconForge Pro product is not active in this StoreKit environment.")
                }
                let result = try await product.purchase()
                switch result {
                case .success(let verification):
                    if case .verified(let tx) = verification, tx.productID == productID, tx.revocationDate == nil {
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

    #if canImport(StoreKit)
    private static func billingTerms(for product: Product) -> String {
        guard let subscription = product.subscription else { return "One-time purchase; does not renew." }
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

    public func restorePurchases() async -> LexiconEntitlementTier {
        #if canImport(StoreKit)
        if #available(iOS 15.0, macOS 12.0, *) {
            try? await AppStore.sync()
        }
        #endif
        return await refreshEntitlements()
    }
}

/// On-device Apple Intelligence / NaturalLanguage semantic engine, NLEmbedding topic expansion,
/// CoreSpotlight indexing & ADA AVSpeechSynthesizer read-aloud narrator.
public final class LexiconAppleAICoach: @unchecked Sendable {
    public static let shared = LexiconAppleAICoach()
    #if canImport(AVFoundation)
    private let synthesizer = AVSpeechSynthesizer()
    #endif
    private init() {}

    /// Uses Apple's on-device NLTagger + NLEmbedding semantic neighbors to craft non-spoiler topic hints.
    public func semanticNudge(for targetWord: String, category: String? = nil) -> String {
        let lower = targetWord.lowercased()
        var posLabel = "word"
        var relatedCue = ""
        #if canImport(NaturalLanguage)
        let tagger = NLTagger(tagSchemes: [.lexicalClass])
        tagger.string = lower
        let (tag, _) = tagger.tag(at: lower.startIndex, unit: .word, scheme: .lexicalClass)
        if let rawTag = tag?.rawValue {
            posLabel = rawTag.lowercased()
        }
        if let emb = NLEmbedding.wordEmbedding(for: .english) {
            let neighbors = emb.neighbors(for: lower, maximumCount: 3).map(\.0).filter { $0 != lower && $0.allSatisfy(\.isLetter) }
            if let firstNeighbor = neighbors.first {
                relatedCue = " Related to '\(firstNeighbor)'."
            }
        }
        #endif
        let len = lower.count
        let first = targetWord.prefix(1).uppercased()
        if let cat = category, !cat.isEmpty {
            return "Coach (\(cat)): \(len)-letter \(posLabel) starting near '\(first)'.\(relatedCue)"
        }
        return "Coach: \(len)-letter \(posLabel) starting with '\(first)'.\(relatedCue)"
    }

    /// Expands a topic query ('nature', 'science', 'history', 'animals') via on-device NLEmbedding + clean-room catalog.
    public func relatedTopicWords(topic: LexiconTopicPack, maxCount: Int = 12) -> [String] {
        var words = CleanRoomLexicon.shared.clues(for: topic).map(\.answer)
        #if canImport(NaturalLanguage)
        if topic != .all, let emb = NLEmbedding.wordEmbedding(for: .english) {
            let seedKey = topic.rawValue.lowercased()
            let vectors = emb.neighbors(for: seedKey, maximumCount: 16).map { $0.0.uppercased() }
            for cand in vectors where cand.count >= 4 && cand.count <= 8 && cand.allSatisfy(\.isLetter) {
                if !words.contains(cand) { words.append(cand) }
            }
        }
        #endif
        return Array(words.prefix(maxCount))
    }

    /// Reads aloud clues, passages, or hints cleanly for ADA senior & low-vision comfort.
    public func speak(_ text: String) {
        #if canImport(AVFoundation) && !os(macOS)
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        let utt = AVSpeechUtterance(string: text)
        utt.rate = 0.47
        utt.voice = AVSpeechSynthesisVoice(language: "en-US")
        synthesizer.speak(utt)
        #endif
    }

    public func stopSpeaking() {
        #if canImport(AVFoundation) && !os(macOS)
        synthesizer.stopSpeaking(at: .immediate)
        #endif
    }

    /// Indexes all 30 games in CoreSpotlight for quick Spotlight search launch on iOS/iPadOS.
    public func indexGamesInSpotlight() {
        #if canImport(CoreSpotlight) && !os(macOS)
        let items = WordGameCatalog.shared.allGames.map { entry -> CSSearchableItem in
            let attr = CSSearchableItemAttributeSet(contentType: .text)
            attr.title = entry.name
            attr.contentDescription = entry.tagline
            attr.keywords = [entry.pillar.rawValue, "crossword", "word game", entry.name, "nature", "science", "history", "animals"]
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
            dailyEchoPreview: "ORBIT",
            dailyWheelLetters: ["G", "A", "R", "D", "E", "N"],
            centerLetter: "E"
        )
    }
}
