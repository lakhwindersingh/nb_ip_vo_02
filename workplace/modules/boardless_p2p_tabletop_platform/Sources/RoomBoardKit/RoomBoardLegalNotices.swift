import Foundation

public enum RoomBoardLegalCategory: String, CaseIterable, Identifiable, Sendable {
    case privacy = "Privacy Policy"
    case disclaimers = "Legal & P2P Mesh"
    case compliance = "Accessibility & Standards"

    public var id: String { rawValue }
}

public struct RoomBoardLegalSection: Identifiable, Sendable, Hashable {
    public let id: String
    public let title: String
    public let category: RoomBoardLegalCategory
    public let iconName: String
    public let summary: String
    public let details: [String]

    public init(
        id: String,
        title: String,
        category: RoomBoardLegalCategory,
        iconName: String,
        summary: String,
        details: [String]
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.iconName = iconName
        self.summary = summary
        self.details = details
    }
}

public struct RoomBoardLegalRegistry: Sendable {
    public static let shared = RoomBoardLegalRegistry()

    public let appVersion: String = "2.1.0"
    public let effectiveDate: String = "December 2026"
    public let organizationName: String = "Neutron Binary"
    public let platformPolicy: String = "Clean-Room Quality & Standards Policy"

    public let sections: [RoomBoardLegalSection] = [
        // MARK: - Privacy Policy
        RoomBoardLegalSection(
            id: "privacy_p2p_mesh",
            title: "Zero-Server Local P2P Mesh & No Cloud Recording",
            category: .privacy,
            iconName: "wifi.router.fill",
            summary: "RoomBoard connects nearby iPads and iPhones over local Wi-Fi and Bluetooth peer-to-peer without internet servers, relay proxies, or cloud databases.",
            details: [
                "Zero Cloud Relay: Matches communicate directly between devices over Apple's MultipeerConnectivity framework; no third-party cloud servers ever observe moves.",
                "Ephemeral Session Memory: All match state, chat, and dice seeds exist only in volatile RAM and are permanently discarded when the room closes.",
                "No Accounts or Logins: RoomBoard requires no registration, phone numbers, email addresses, or social accounts.",
                "Zero Telemetry Beacons: No crash reports, session analytics, or telemetry data are exfiltrated to remote servers."
            ]
        ),
        RoomBoardLegalSection(
            id: "privacy_spatial_camera",
            title: "Local Tabletop Spatial Privacy",
            category: .privacy,
            iconName: "camera.viewfinder",
            summary: "Local tabletop surface detection computes board coordinates on-device in volatile memory with zero camera or spatial frame storage.",
            details: [
                "Volatile Plane Detection: AR surface alignment coordinates are evaluated locally in real time and are never stored or transmitted.",
                "No Photo or Video Recording: RoomBoard never records, captures, or transmits camera images, LiDAR scans, or room geometry.",
                "Zero Cloud Spatial Sync: Spatial alignment anchors remain on the local device cluster for the duration of the match."
            ]
        ),
        RoomBoardLegalSection(
            id: "privacy_family_coppa",
            title: "Family & Child Safety (COPPA & GDPR-K)",
            category: .privacy,
            iconName: "figure.2.and.child.holdinghands",
            summary: "RoomBoard adheres to the highest possible family safety standards with zero data collection, zero tracking, and no external ad networks.",
            details: [
                "No Personal Information Collected: RoomBoard does not collect names, locations, contact lists, or persistent device identifiers.",
                "Zero Targeted Ads: Completely free from advertising SDKs, tracking pixels, or cross-app profiling.",
                "Safe Local Multi-device Play: Designed for families to play classic board games across kitchen tables and living rooms safely."
            ]
        ),

        // MARK: - Legal & P2P Mesh Disclaimers
        RoomBoardLegalSection(
            id: "disclaimer_public_domain",
            title: "Public Domain Heritage & Non-Affiliation",
            category: .disclaimers,
            iconName: "building.columns.fill",
            summary: "All 12 games implement traditional public-domain rulesets with original clean-room 3D digital artwork by Neutron Binary.",
            details: [
                "Public Domain Rules: Ludo, Snakes & Ladders, Backgammon, Chinese Checkers, Mancala, Checkers, and Reversi follow centuries-old traditional rules.",
                "Clean-Room Software: Engineered from first principles by Neutron Binary without copying proprietary game assets or software.",
                "Trademark Disclaimers: RoomBoard is NOT affiliated with, endorsed by, or sponsored by Hasbro, Milton Bradley, Mattel, or any commercial board game publisher."
            ]
        ),
        RoomBoardLegalSection(
            id: "disclaimer_prng_sync",
            title: "Host PRNG & Verifiable Fairness",
            category: .disclaimers,
            iconName: "die.face.5.fill",
            summary: "Dice rolls and coin tosses utilize cryptographically secure host random generation broadcast with monotonic sequence numbers.",
            details: [
                "Cryptographic System Randomness: Dice rolls use Apple's SystemRandomNumberGenerator on the designated room host.",
                "Monotonic Sequence Verification: Each roll is tagged with an incremental sequence ID to ensure all peer devices display identical outcomes without tampering.",
                "Zero Algorithmic Favoritism: The game engine maintains unbiased uniform probabilities for all connected players."
            ]
        ),
        RoomBoardLegalSection(
            id: "disclaimer_p2p_safety",
            title: "Local Connectivity & Hardware Handling",
            category: .disclaimers,
            iconName: "shield.lefthalf.filled",
            summary: "RoomBoard is provided for in-person social recreation; players are responsible for physical device handling during Pass & Play.",
            details: [
                "Local Wireless Conditions: Multipeer connectivity depends on local Bluetooth and Wi-Fi signal strength; packet drops may occur in congested radio environments.",
                "Device Handling Responsibility: Users should take proper care when passing devices between players to prevent drops or physical damage."
            ]
        ),

        // MARK: - Accessibility & Standards
        RoomBoardLegalSection(
            id: "compliance_ada_accessibility",
            title: "ADA Compliance & Universal Accessibility",
            category: .compliance,
            iconName: "accessibility",
            summary: "Engineered for universal motor and visual comfort, featuring 360° board rotation, high-contrast themes, and large touch targets.",
            details: [
                "Full 360° Rotatable Board View: Players can rotate or adjust the camera angle to comfortably view the board from any seating position.",
                "High-Contrast Color Palettes: Exceeds WCAG 2.1 AAA contrast guidelines for piece and cell identification.",
                "Ergonomic Touch Targets: All interactive board cells, dice cups, and lobby controls meet or exceed the 48x48 pt touch target standard."
            ]
        ),
        RoomBoardLegalSection(
            id: "compliance_quality_standards",
            title: "Highest Quality Standards & Invariants",
            category: .compliance,
            iconName: "checkmark.seal.fill",
            summary: "We adhere to the highest possible standards of software quality, peer-to-peer data privacy, and continuous verification.",
            details: [
                "Rigorous State Invariants: Validated by automated test suites ensuring deterministic move hashing, legal transition guards, and snapshot serialization.",
                "Reliable P2P Architecture: Designed with packet sequence verification and automatic state reconciliation for dropped connections.",
                "Commitment to Excellence: Developed with dedication to safety, privacy, and long-term quality across all 12 tabletop games."
            ]
        )
    ]

    public func sections(for category: RoomBoardLegalCategory) -> [RoomBoardLegalSection] {
        sections.filter { $0.category == category }
    }
}
