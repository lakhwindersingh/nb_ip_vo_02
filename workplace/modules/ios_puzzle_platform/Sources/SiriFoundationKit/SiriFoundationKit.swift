import Foundation
#if canImport(StoreKit)
import StoreKit
#endif
import CryptoKit
#if canImport(AppIntents)
import AppIntents
#endif

/// Audio response preference; the host app decides whether its current route can honor it.
public enum AudioMode: String, Sendable, Codable {
    case concise
    case expressive
}

public enum TrackedIntent: String, Sendable, Codable {
    case openPuzzle
}

public struct IntentDispatchSample: Sendable, Equatable {
    public let intent: TrackedIntent
    public let durationMilliseconds: Int
}

public actor IntentDispatchMetrics {
    public static let shared = IntentDispatchMetrics()
    private let capacity: Int
    private var samples: [IntentDispatchSample] = []

    public init(capacity: Int = 128) {
        self.capacity = max(1, capacity)
    }

    public func record(intent: TrackedIntent, durationMilliseconds: Int) {
        let sample = IntentDispatchSample(intent: intent, durationMilliseconds: max(0, durationMilliseconds))
        if samples.count == capacity { samples.removeFirst() }
        samples.append(sample)
    }

    public func recentSamples() -> [IntentDispatchSample] {
        samples
    }
}

/// Core protocol for domain objects exposed through supported App Intents queries.
#if canImport(AppIntents)
@available(iOS 16.0, macOS 13.0, *)
public protocol VaultedEntity: AppEntity, Hashable, Sendable {
    var id: String { get }
    var displayTitle: String { get }
}
#else
public protocol VaultedEntity: Identifiable, Hashable, Sendable where ID == String {
    var displayTitle: String { get }
}
#endif

/// Core protocol for idempotent App Intents actions.
#if canImport(AppIntents)
@available(iOS 16.0, macOS 13.0, *)
public protocol VoiceActionIntent: AppIntent {
    var intentInvocationID: UUID { get }
}

@available(iOS 16.0, macOS 13.0, *)
public extension VoiceActionIntent {
    static var openAppWhenRun: Bool { false }
}
#else
public protocol VoiceActionIntent: Sendable {
    var intentInvocationID: UUID { get }
    var openAppWhenRun: Bool { get }
}
#endif

/// Thread-safe invocation deduplicator preventing duplicate writes on Siri retries.
public actor IntentDeduplicator {
    private struct Entry {
        let payloadDigest: String
        let insertedAt: Date
    }

    private var seenInvocations: [String: Entry] = [:]
    private let maximumEntries: Int
    private let retentionInterval: TimeInterval

    public init(maximumEntries: Int = 4_096, retentionInterval: TimeInterval = 86_400) {
        self.maximumEntries = max(1, maximumEntries)
        self.retentionInterval = max(1, retentionInterval)
    }

    public func registerIfNew(invocationID: UUID, payload: String, now: Date = Date()) -> Bool {
        seenInvocations = seenInvocations.filter {
            now.timeIntervalSince($0.value.insertedAt) <= retentionInterval
        }

        let invocationDigest = SHA256.hash(data: Data(invocationID.uuidString.utf8))
            .map { String(format: "%02x", $0) }
            .joined()
        guard seenInvocations[invocationDigest] == nil else { return false }

        if seenInvocations.count >= maximumEntries,
           let oldest = seenInvocations.min(by: { $0.value.insertedAt < $1.value.insertedAt }) {
            seenInvocations.removeValue(forKey: oldest.key)
        }

        let payloadDigest = SHA256.hash(data: Data(payload.utf8))
            .map { String(format: "%02x", $0) }
            .joined()
        seenInvocations[invocationDigest] = Entry(payloadDigest: payloadDigest, insertedAt: now)
        return true
    }

    public func retainedInvocationCount() -> Int {
        seenInvocations.count
    }
}

/// On-device masking for common personal-information patterns before downstream processing.
public enum PrivacyRedactor {
    public static func redact(_ input: String) -> String {
        var result = input.replacingOccurrences(
            of: #"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}"#,
            with: "[REDACTED_EMAIL]",
            options: .regularExpression
        )
        result = result.replacingOccurrences(
            of: #"\b\d{3}[-.\s]?\d{3}[-.\s]?\d{4}\b"#,
            with: "[REDACTED_PHONE]",
            options: .regularExpression
        )
        result = result.replacingOccurrences(
            of: #"\b\d{1,5}\s+[\p{L}0-9.' -]{1,60}\s(?:Street|St|Road|Rd|Avenue|Ave|Boulevard|Blvd|Lane|Ln)\b"#,
            with: "[REDACTED_ADDRESS]",
            options: [.regularExpression, .caseInsensitive]
        )
        return result
    }
}

/// TCC permission preflight status.
public enum PermissionKind: String, Sendable {
    case camera
    case calendar
    case reminders
}

public enum TCCPreflight {
    public static func canProceedOffline(_ kind: PermissionKind, userAuthorized: Bool) -> Bool {
        userAuthorized
    }
}

/// StoreKit 2 entitlement tiers for Puzzle Platform Pro features.
public enum EntitlementTier: String, Sendable, Codable {
    case free
    case pro
}

public struct ProProductOption: Identifiable, Hashable, Sendable {
    public let id: String
    public let displayName: String
    public let displayPrice: String
    public let billingPeriod: String?

    public init(id: String, displayName: String, displayPrice: String, billingPeriod: String? = nil) {
        self.id = id
        self.displayName = displayName
        self.displayPrice = displayPrice
        self.billingPeriod = billingPeriod
    }
}

public actor StoreKit2EntitlementService {
    public static let proProductIDs: [String] = [
        "com.neutronbinary.udokus.pro.monthly",
        "com.neutronbinary.udokus.pro.annual",
        "com.neutronbinary.udokus.pro.lifetime",
    ]

    private let productIDs: [String]
    private var tier: EntitlementTier = .free
    private var updatesTask: Task<Void, Never>?

    public init(productIDs: [String]) {
        self.productIDs = Array(Set(productIDs)).sorted()
    }

    deinit {
        updatesTask?.cancel()
    }

    public func currentTier() -> EntitlementTier {
        tier
    }

    public func canUseUnlimitedOCRScans() -> Bool {
        tier == .pro
    }

    /// Starts StoreKit 2 `Transaction.updates` listener to automatically activate Pro upon verified payment,
    /// renewal, or Ask-to-Buy approval.
    public func startTransactionListener(onEntitlementUpdated: @escaping @Sendable (EntitlementTier) -> Void) {
        #if canImport(StoreKit)
        updatesTask?.cancel()
        updatesTask = Task {
            for await verification in Transaction.updates {
                guard case .verified(let transaction) = verification,
                      self.productIDs.contains(transaction.productID) else { continue }
                let previousTier = self.tier
                await transaction.finish()
                let updatedTier = await self.refreshEntitlements()
                if previousTier != updatedTier { onEntitlementUpdated(updatedTier) }
            }
        }
        #endif
    }

    /// Checks `Transaction.currentEntitlements` on launch/restore to automatically activate Pro if entitled.
    @discardableResult
    public func refreshEntitlements() async -> EntitlementTier {
        tier = .free
        #if canImport(StoreKit)
        for await verification in Transaction.currentEntitlements {
            if case .verified(let transaction) = verification,
               productIDs.contains(transaction.productID),
               transaction.revocationDate == nil,
               transaction.expirationDate.map({ $0 > .now }) ?? true {
                tier = .pro
                return .pro
            }
        }
        #endif
        return tier
    }

    public func purchasePro() async -> (tier: EntitlementTier, message: String) {
        guard productIDs.count == 1, let productID = productIDs.first else {
            return (tier, "Choose a specific Pro plan before purchasing.")
        }
        return await purchasePro(productID: productID)
    }

    public func availableProProducts() async -> [ProProductOption] {
        #if canImport(StoreKit)
        guard !productIDs.isEmpty else { return [] }
        do {
            let products = try await Product.products(for: productIDs)
            return products.map { product in
                ProProductOption(
                    id: product.id,
                    displayName: product.displayName,
                    displayPrice: product.displayPrice,
                    billingPeriod: Self.billingPeriod(for: product)
                )
            }
        } catch {
            return []
        }
        #else
        return []
        #endif
    }

    public func purchasePro(productID: String) async -> (tier: EntitlementTier, message: String) {
        guard productIDs.contains(productID) else {
            return (tier, "That Pro plan is not available in this app.")
        }
        #if canImport(StoreKit)
        do {
            guard let product = try await Product.products(for: [productID]).first(where: { $0.id == productID }) else {
                return (tier, "This purchase option is currently unavailable. Try again later.")
            }
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                guard case .verified(let transaction) = verification,
                      transaction.productID == productID,
                      transaction.revocationDate == nil,
                      transaction.expirationDate.map({ $0 > .now }) ?? true else {
                    return (tier, "Purchase could not be verified by the App Store.")
                }
                tier = .pro
                await transaction.finish()
                return (.pro, "Payment verified — Pro is now active!")
            case .pending:
                return (tier, "Payment pending approval — Pro will activate automatically once approved.")
            case .userCancelled:
                return (tier, "Purchase cancelled.")
            @unknown default:
                return (tier, "Purchase could not be completed.")
            }
        } catch {
            return (tier, "StoreKit purchase error: \(error.localizedDescription)")
        }
        #else
        return (tier, "In-app purchases are unavailable on this platform.")
        #endif
    }

    #if DEBUG
    func setTierForTesting(_ tier: EntitlementTier) {
        self.tier = tier
    }
    #endif

    #if canImport(StoreKit)
    private static func billingPeriod(for product: Product) -> String? {
        guard let period = product.subscription?.subscriptionPeriod else { return nil }
        let unit: String
        switch period.unit {
        case .day: unit = period.value == 1 ? "day" : "days"
        case .week: unit = period.value == 1 ? "week" : "weeks"
        case .month: unit = period.value == 1 ? "month" : "months"
        case .year: unit = period.value == 1 ? "year" : "years"
        @unknown default: unit = "period"
        }
        return "per \(period.value) \(unit)"
    }
    #endif

    /// Syncs App Store receipts and refreshes entitlements.
    public func restorePurchases() async -> EntitlementTier {
        #if canImport(StoreKit)
        try? await AppStore.sync()
        #endif
        return await refreshEntitlements()
    }
}
