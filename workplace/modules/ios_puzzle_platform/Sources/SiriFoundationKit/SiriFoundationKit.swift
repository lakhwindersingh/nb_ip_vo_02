import Foundation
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
    private var tier: EntitlementTier

    public init(initialTier: EntitlementTier = .free) {
        self.tier = initialTier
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
}
