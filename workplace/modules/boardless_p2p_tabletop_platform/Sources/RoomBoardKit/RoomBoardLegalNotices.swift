import Foundation

public enum RoomBoardLegalCategory: String, CaseIterable, Identifiable, Sendable {
    case privacy = "Privacy & Data"
    case disclaimers = "Legal & P2P Mesh"
    case compliance = "Accessibility & Product Notices"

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

    public var appVersion: String { Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown" }
    public let effectiveDate: String = "January 2027"
    public let organizationName: String = "Neutron Binary"
    public let platformPolicy: String = "Privacy & Product Notice"

    public let sections: [RoomBoardLegalSection] = [
        // MARK: - Privacy Policy
        RoomBoardLegalSection(
            id: "privacy_p2p_mesh",
            title: "Nearby Multiplayer Data",
            category: .privacy,
            iconName: "wifi.router.fill",
            summary: "RoomBoard uses Apple's MultipeerConnectivity for nearby multiplayer. Match snapshots and player actions are shared with connected peers.",
            details: [
                "Nearby peer traffic: Board snapshots and accepted moves are sent to devices participating in the current room. This is multiplayer content sharing, not private communication.",
                "Peer display name: Other nearby participants may see the temporary RoomBoard player name advertised by the app.",
                "No account: RoomBoard does not require an online profile or contact details to start local play.",
                "The app does not operate a RoomBoard gameplay server. Apple platform diagnostics and local-network behavior are governed by iOS settings and Apple terms."
            ]
        ),
        RoomBoardLegalSection(
            id: "privacy_local_state",
            title: "Local Session State",
            category: .privacy,
            iconName: "internaldrive.fill",
            summary: "The current RoomBoard app keeps active board state in memory and does not persist it through an app-owned preferences or file store.",
            details: [
                "Closing or relaunching the app ends the current local board session; peer devices may retain their in-memory session until they leave or close the app.",
                "This build does not request camera, microphone, contacts, or location access for tabletop play.",
                "Operating-system backups and diagnostics are outside RoomBoard's control."
            ]
        ),
        RoomBoardLegalSection(
            id: "privacy_family_use",
            title: "Children & Family Use",
            category: .privacy,
            iconName: "figure.2.and.child.holdinghands",
            summary: "RoomBoard does not require an online account. This notice is not a statement of COPPA, GDPR-K, or other regulatory certification.",
            details: [
                "RoomBoard does not ask users to create an online profile or submit contact details to play.",
                "Nearby players can see the temporary player name advertised during a multiplayer session.",
                "Parents and guardians should supervise device sharing and use by children. The app does not verify a player's age."
            ]
        ),

        // MARK: - Legal & P2P Mesh Disclaimers
        RoomBoardLegalSection(
            id: "disclaimer_public_domain",
            title: "Third-Party Game Names & Non-Affiliation",
            category: .disclaimers,
            iconName: "building.columns.fill",
            summary: "RoomBoard is an independent app. Game names and marks may belong to third parties; no endorsement is implied.",
            details: [
                "Game titles identify the formats included in the catalog. Respective owners retain rights to their names and marks.",
                "RoomBoard is not endorsed by a game publisher unless a specific relationship is stated in the app.",
                "This notice does not make a blanket public-domain or clean-room legal determination for every game, name, or asset."
            ]
        ),
        RoomBoardLegalSection(
            id: "disclaimer_prng_sync",
            title: "Dice & Random Outcomes",
            category: .disclaimers,
            iconName: "die.face.5.fill",
            summary: "The app generates dice outcomes locally and synchronizes accepted multiplayer state through the current host.",
            details: [
                "The host sends the resulting move or snapshot to connected peers so the room can display a shared state.",
                "Sequence and legal-move checks reduce stale or malformed actions; they are not a security or anti-cheat certification.",
                "No independent statistical or cryptographic fairness audit is claimed."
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
            title: "Accessibility Features & Limits",
            category: .compliance,
            iconName: "accessibility",
            summary: "RoomBoard includes selected board themes, assistive labels, and enlarged controls; behavior differs by game and device.",
            details: [
                "VoiceOver support and cell descriptions are provided in selected screens; available labels and gestures vary by game.",
                "Themes and board controls can help with visual presentation. No ADA, Section 508, or WCAG conformance certification is claimed.",
                "Use system accessibility settings and check individual game controls for their current behavior."
            ]
        ),
        RoomBoardLegalSection(
            id: "compliance_quality_standards",
            title: "Testing & Product Limits",
            category: .compliance,
            iconName: "checkmark.seal.fill",
            summary: "Automated tests cover selected rules, networking validation, and state transitions; they do not prove every game or session defect-free.",
            details: [
                "Tests check selected legal moves, snapshots, invalid network inputs, and draw outcomes.",
                "Local multiplayer depends on device permissions, nearby connectivity, and compatible peer versions.",
                "No universal guarantee of error-free operation, compatibility, or game solvability is made."
            ]
        )
    ]

    public func sections(for category: RoomBoardLegalCategory) -> [RoomBoardLegalSection] {
        sections.filter { $0.category == category }
    }
}
