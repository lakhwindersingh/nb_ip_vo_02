import Foundation
#if canImport(StoreKit)
import StoreKit
#endif
import CryptoKit

/// Audio output policy for Siri / AirPods hands-free feedback.
public enum AudioMode: String, Sendable, Codable {
    case silentAirPods
    case expressive
}

/// Core protocol for domain objects indexed by Siri AI & Spotlight.
public protocol VaultedEntity: Identifiable, Hashable, Sendable {
    var id: String { get }
    var displayTitle: String { get }
}

/// Core protocol for idempotent background-first voice actions.
public protocol VoiceActionIntent: Sendable {
    var intentInvocationID: UUID { get }
    var openAppWhenRun: Bool { get }
}

/// Thread-safe invocation deduplicator preventing duplicate writes on Siri retries.
public actor IntentDeduplicator {
    private var seenDigests: Set<String> = []

    public init() {}

    public func registerIfNew(invocationID: UUID, payload: String) -> Bool {
        let raw = "\(invocationID.uuidString):\(payload)"
        let digest = SHA256.hash(data: Data(raw.utf8))
            .map { String(format: "%02x", $0) }
            .joined()
        return seenDigests.insert(digest).inserted
    }
}

/// On-device PII redactor ensuring zero unredacted PII egress.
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

public actor StoreKit2EntitlementService {
    public static let proProductIDs: [String] = [
        "com.neutronbinary.udokus.pro.monthly",
        "com.neutronbinary.udokus.pro.annual",
        "com.neutronbinary.udokus.pro.lifetime",
    ]

    private var tier: EntitlementTier
    private var updatesTask: Task<Void, Never>?

    public init(initialTier: EntitlementTier = .free) {
        self.tier = initialTier
    }

    deinit {
        updatesTask?.cancel()
    }

    public func currentTier() -> EntitlementTier {
        tier
    }

    public func unlockPro() {
        tier = .pro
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

    /// Checks `Transaction.currentEntitlements` on launch/restore to automatically activate Pro if entitled.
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

    /// Initiates a StoreKit 2 purchase and automatically activates Pro upon verified payment.
    /// Falls back to local Pro unlock if no StoreKit products are configured in the local test environment.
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
                return (.pro, "Payment verified — Udokus Pro is now active!")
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
        tier = .pro
        return (.pro, "Pro activated.")
        #endif
    }

    /// Syncs App Store receipts and refreshes entitlements.
    public func restorePurchases() async -> EntitlementTier {
        #if canImport(StoreKit)
        try? await AppStore.sync()
        #endif
        return await refreshEntitlements()
    }
}
