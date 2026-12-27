import Foundation

public enum MazeShiftLegalCategory: String, CaseIterable, Identifiable, Sendable {
    case privacy = "Privacy Policy"
    case disclaimers = "Legal & Spatial Comfort"
    case compliance = "Accessibility & Standards"

    public var id: String { rawValue }
}

public struct MazeShiftLegalSection: Identifiable, Sendable, Hashable {
    public let id: String
    public let title: String
    public let category: MazeShiftLegalCategory
    public let iconName: String
    public let summary: String
    public let details: [String]

    public init(
        id: String,
        title: String,
        category: MazeShiftLegalCategory,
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

public struct MazeShiftLegalRegistry: Sendable {
    public static let shared = MazeShiftLegalRegistry()

    public let appVersion: String = "2.1.0"
    public let effectiveDate: String = "December 2026"
    public let organizationName: String = "Neutron Binary"
    public let platformPolicy: String = "Clean-Room Quality & Standards Policy"

    public let sections: [MazeShiftLegalSection] = [
        // MARK: - Privacy Policy
        MazeShiftLegalSection(
            id: "privacy_on_device",
            title: "100% On-Device Processing & Zero Telemetry",
            category: .privacy,
            iconName: "lock.shield.fill",
            summary: "MazeShift generates all procedural labyrinths, dynamic cell rotations, and pathfinding solvers strictly on your device without transmitting data to external servers.",
            details: [
                "Zero Server Telemetry: MazeShift operates no remote servers, tracking beacons, or telemetry collectors. All 20 progressive labyrinth modes execute locally.",
                "Offline-First Architecture: Dynamic shifting mazes, gravity spheres, portal links, and shadow pathing run completely without an internet connection.",
                "No Crash Log Exfiltration: Session metrics and crash diagnostics remain strictly on-device and are never uploaded to remote tracking endpoints.",
                "No Advertising Identifiers: MazeShift does not access IDFA, advertiser IDs, MAC addresses, or persistent device fingerprints."
            ]
        ),
        MazeShiftLegalSection(
            id: "privacy_local_storage",
            title: "Local Campaign Storage & Sandboxing",
            category: .privacy,
            iconName: "internaldrive.fill",
            summary: "Campaign checkpoints, fastest stage completions, and daily labyrinth scores are stored exclusively in sandboxed local device storage.",
            details: [
                "Sandboxed Storage: Player progress across all 4 pillars and 20 games is stored in local UserDefaults on your device.",
                "Zero Cloud Sync: MazeShift does not upload your route decisions, movement timing, or completion stats to external databases.",
                "Permanent Erasure: Deleting the MazeShift app permanently deletes all campaign history, stars, and cached records."
            ]
        ),
        MazeShiftLegalSection(
            id: "privacy_family_coppa",
            title: "Family & Senior Safety (COPPA & GDPR-K)",
            category: .privacy,
            iconName: "figure.2.and.child.holdinghands",
            summary: "MazeShift adheres to the highest possible family safety standards, upholding full COPPA and GDPR-K compliance with zero data collection.",
            details: [
                "No Personal Information Collected: We do not request, collect, or store names, email addresses, phone numbers, or user contacts.",
                "Zero Targeted Ads: Completely free from advertising SDKs, tracking pixels, or cross-app profiling.",
                "Safe Spatial Learning: Designed for players of all generations to enjoy spatial navigation and logic challenges safely."
            ]
        ),
        MazeShiftLegalSection(
            id: "privacy_storekit",
            title: "StoreKit & In-App Purchases Privacy",
            category: .privacy,
            iconName: "creditcard.fill",
            summary: "All transactions for MazeShift Pro are handled securely by Apple StoreKit. We never receive or store your financial information.",
            details: [
                "Apple Financial Handling: Purchases, renewals, and restorations are handled exclusively by Apple using your Apple Account.",
                "No Financial Record Retention: MazeShift only inspects encrypted cryptographic receipts provided by StoreKit to verify entitlement tiers (.free or .pro).",
                "Family Sharing: Where supported by your Apple Account, Pro entitlements respect Family Sharing without account creation."
            ]
        ),

        // MARK: - Legal & Spatial Comfort Disclaimers
        MazeShiftLegalSection(
            id: "disclaimer_clean_room",
            title: "Clean-Room Labyrinth Mechanics & Non-Affiliation",
            category: .disclaimers,
            iconName: "checkmark.seal.fill",
            summary: "MazeShift is an independent clean-room software creation featuring original shifting labyrinth algorithms.",
            details: [
                "Original Mechanics: All 20 progressive maze mechanisms (e.g. Hyperbolic Maze, Swarm Tide, Morphing Labyrinth, Sliding Rooms) were independently invented by Neutron Binary.",
                "Trademark Disclaimers: MazeShift is NOT affiliated with, sponsored by, or endorsed by Ravensburger, Labyrinth, or any commercial maze board game brand.",
                "Clean-Room Topology: Grid algorithms, Poincaré disk projections, and graph traversal routines were authored cleanly from first principles."
            ]
        ),
        MazeShiftLegalSection(
            id: "disclaimer_motion_comfort",
            title: "Motion Sensitivity & Visual Comfort",
            category: .disclaimers,
            iconName: "eye.fill",
            summary: "MazeShift uses smooth, bounded animations; players sensitive to shifting perspectives can adjust themes and pace freely.",
            details: [
                "Smooth Dynamic Transitions: Rotating corridors and moving walls animate at system display rates without abrupt strobing or jarring camera snaps.",
                "High-Contrast Static Overlays: Players who prefer static orientation can rely on high-contrast wall borders and persistent exit indicators.",
                "Ergonomic Rest Breaks: Complex multi-floor labyrinths engage spatial visualization; taking regular breaks is recommended to prevent eye fatigue."
            ]
        ),
        MazeShiftLegalSection(
            id: "disclaimer_recreational_wellness",
            title: "Cognitive Entertainment & Non-Medical Use",
            category: .disclaimers,
            iconName: "heart.text.square.fill",
            summary: "MazeShift provides recreational spatial navigation challenges; it is not a medical device or clinical therapy tool.",
            details: [
                "Not a Medical Device: MazeShift is not intended for clinical use, neurological diagnosis, or spatial disorientation treatment.",
                "No Medical Claims: Labyrinth navigation exercises do not claim to treat, prevent, or diagnose dementia, Alzheimer's, or cognitive decline."
            ]
        ),

        // MARK: - Accessibility & Standards
        MazeShiftLegalSection(
            id: "compliance_ada_accessibility",
            title: "ADA Compliance & High-Contrast Navigation",
            category: .compliance,
            iconName: "accessibility",
            summary: "Built for senior comfort and universal access, conforming to ADA, Section 508, and WCAG 2.1 AAA touch guidelines.",
            details: [
                "High-Contrast Board Themes: Curated themes (Obsidian Slate, Warm Parchment, Cyber Grid, Frosted Ice) ensure optimal wall and floor contrast.",
                "Ergonomic Touch Targets: Directional controls, swipe gestures, and stage selectors meet or exceed the 48x48 pt touch target standard.",
                "Assistive Navigation Cues: Clear exit beacons and path highlights assist visually impaired or low-contrast players."
            ]
        ),
        MazeShiftLegalSection(
            id: "compliance_quality_standards",
            title: "Highest Quality Standards & Invariants",
            category: .compliance,
            iconName: "checkmark.seal.fill",
            summary: "We adhere to the highest possible standards of software quality, data privacy, and continuous verification.",
            details: [
                "Guaranteed 100% Solvability: Automated A*/BFS pathfinding test suites verify that every generated maze maintains a valid path from spawn to exit before being served.",
                "Reliable Architecture: Thoughtful separation between grid generation, particle simulations, and presentation layer.",
                "Commitment to Excellence: Developed with dedication to safety, privacy, and long-term quality across all 20 maze modes."
            ]
        )
    ]

    public func sections(for category: MazeShiftLegalCategory) -> [MazeShiftLegalSection] {
        sections.filter { $0.category == category }
    }
}
