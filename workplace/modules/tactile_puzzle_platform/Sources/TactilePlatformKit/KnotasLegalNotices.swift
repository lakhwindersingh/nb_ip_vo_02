import Foundation

public enum KnotasLegalCategory: String, CaseIterable, Identifiable, Sendable {
    case privacy = "Privacy Policy"
    case disclaimers = "Legal & Sensory Health"
    case compliance = "Accessibility & Standards"

    public var id: String { rawValue }
}

public struct KnotasLegalSection: Identifiable, Sendable, Hashable {
    public let id: String
    public let title: String
    public let category: KnotasLegalCategory
    public let iconName: String
    public let summary: String
    public let details: [String]

    public init(
        id: String,
        title: String,
        category: KnotasLegalCategory,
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

public struct KnotasLegalRegistry: Sendable {
    public static let shared = KnotasLegalRegistry()

    public let appVersion: String = "2.1.0"
    public let effectiveDate: String = "December 2026"
    public let organizationName: String = "Neutron Binary"
    public let platformPolicy: String = "Clean-Room Quality & Standards Policy"

    public let sections: [KnotasLegalSection] = [
        // MARK: - Privacy Policy
        KnotasLegalSection(
            id: "privacy_on_device",
            title: "100% On-Device Processing & Zero Telemetry",
            category: .privacy,
            iconName: "lock.shield.fill",
            summary: "Knotas computes all mechanical physics, topological knot disentanglement, and spatial solving strictly on your device without transmitting data to external servers.",
            details: [
                "Zero Server Telemetry: Knotas does not maintain remote servers, tracking beacons, or telemetry collectors. All 20 tactile puzzle engines run locally.",
                "Offline-First Architecture: Topological knots, wire tangles, laser prisms, and gear trains function completely without an internet connection.",
                "No Crash Log Exfiltration: Session logs and crash diagnostics remain strictly on-device and are never uploaded to remote tracking endpoints.",
                "No Advertising Identifiers: Knotas does not access IDFA, advertiser IDs, MAC addresses, or persistent device fingerprints."
            ]
        ),
        KnotasLegalSection(
            id: "privacy_local_coach",
            title: "On-Device Spatial Coach & Hints",
            category: .privacy,
            iconName: "cpu",
            summary: "Spatial hint algorithms, unknotting solvers, and step guides evaluate puzzle states purely in local device memory.",
            details: [
                "Local Topological Solvers: Hints and uncrossing suggestions are computed locally using mathematical topological graph algorithms.",
                "Zero Cloud Streaming: No touch paths, gesture speeds, or puzzle states are transmitted to external cloud AI services.",
                "Haptic & Acoustic Rendering: Native CoreHaptics and CoreAnimation render tactile clicks and visual deformations entirely on-device."
            ]
        ),
        KnotasLegalSection(
            id: "privacy_family_coppa",
            title: "Family & Senior Safety (COPPA & GDPR-K)",
            category: .privacy,
            iconName: "figure.2.and.child.holdinghands",
            summary: "Knotas adheres to the highest possible family safety standards, upholding full COPPA and GDPR-K compliance with zero data harvesting.",
            details: [
                "No Personal Information Collected: We do not request, collect, or store names, email addresses, phone numbers, or user contacts.",
                "Zero Targeted Ads: Completely free from advertising SDKs, tracking pixels, or cross-app profiling.",
                "Universal Family Play: Crafted for players of all generations to enjoy tactile spatial reasoning safely."
            ]
        ),
        KnotasLegalSection(
            id: "privacy_storekit",
            title: "StoreKit & In-App Purchases Privacy",
            category: .privacy,
            iconName: "creditcard.fill",
            summary: "All transactions for Knotas Pro are handled securely by Apple StoreKit. We never receive or store your financial information.",
            details: [
                "Apple Financial Handling: Purchases, subscription renewals, and restorations are handled exclusively by Apple using your Apple Account.",
                "No Financial Record Retention: Knotas only inspects encrypted cryptographic receipts provided by StoreKit to verify entitlement tiers (.free or .pro).",
                "Family Sharing: Where supported by your Apple Account, Pro entitlements respect Family Sharing without account creation."
            ]
        ),

        // MARK: - Legal & Sensory Health Disclaimers
        KnotasLegalSection(
            id: "disclaimer_clean_room",
            title: "Clean-Room Mechanical Inventions & Non-Affiliation",
            category: .disclaimers,
            iconName: "checkmark.seal.fill",
            summary: "Knotas is an independent clean-room software creation featuring original mechanical and topological puzzle designs.",
            details: [
                "Independent Inventions: All 20 tactile puzzles, including Celtic knots, sliding rings, gear linkages, and laser refraction grids, were independently designed by Neutron Binary.",
                "Trademark Disclaimers: Knotas is NOT affiliated with, sponsored by, or endorsed by Hanayama, Rubik's, ThinkFun, or any commercial puzzle toy brand.",
                "Clean-Room Geometry: Topological collision meshes, raycasting routines, and spring-mass physics were authored cleanly from first principles."
            ]
        ),
        KnotasLegalSection(
            id: "disclaimer_sensory_health",
            title: "Ergonomics, Haptic Sensitivity & Sensory Comfort",
            category: .disclaimers,
            iconName: "hand.tap.fill",
            summary: "Designed for soothing tactile recreation; players sensitive to repetitive motion or tactile vibration can adjust settings freely.",
            details: [
                "Haptic Strength Controls: CoreHaptics vibration intensity can be customized or completely silenced in Settings for users with sensory sensitivities.",
                "Ergonomic Play Breaks: Fine-motor manipulation and gesture puzzles are engaging; players are encouraged to take regular rest breaks to prevent finger strain.",
                "Visual Polish Without Strobing: Smooth, high-frame-rate spring physics avoid flashing or rapid strobing visual effects."
            ]
        ),
        KnotasLegalSection(
            id: "disclaimer_recreational_wellness",
            title: "Cognitive Entertainment & Non-Medical Use",
            category: .disclaimers,
            iconName: "heart.text.square.fill",
            summary: "Knotas provides recreational tactile spatial challenges; it is not a medical device or physical therapy instrument.",
            details: [
                "Not a Medical Device: Knotas is not intended for clinical motor rehabilitation or neurological diagnosis.",
                "No Medical Claims: Tactile puzzles do not claim to treat or prevent arthritis, tremors, Alzheimer's, or cognitive impairment."
            ]
        ),

        // MARK: - Accessibility & Standards
        KnotasLegalSection(
            id: "compliance_ada_accessibility",
            title: "ADA Compliance & Multi-Sensory Accessibility",
            category: .compliance,
            iconName: "accessibility",
            summary: "Conforming to ADA, Section 508, and WCAG 2.1 AAA standards with multi-sensory visual, acoustic, and haptic feedback.",
            details: [
                "Multi-Sensory Confirmation: Every puzzle interaction provides synchronized visual highlights, gentle audio chimes, and haptic clicks so players who are deaf or low-vision remain fully informed.",
                "High-Contrast Color Palettes: Exceeds 7:1 contrast ratios for knot strands, laser beams, and gear teeth against background surfaces.",
                "Ergonomic Touch Targets: Interactive nodes, levers, and handles meet or exceed the 48x48 pt touch target standard."
            ]
        ),
        KnotasLegalSection(
            id: "compliance_quality_standards",
            title: "Highest Quality Standards & Invariants",
            category: .compliance,
            iconName: "checkmark.seal.fill",
            summary: "We adhere to the highest possible standards of software quality, data privacy, and continuous verification.",
            details: [
                "Mathematical Solvability Guarantees: Validated by automated test suites ensuring 100% of generated knot puzzles and gear locks possess valid solutions.",
                "Deterministic Physics: Rigorous boundary testing prevents clipped geometry, soft-locks, or unresolvable topological tangles.",
                "Commitment to Excellence: Developed with dedication to safety, privacy, and long-term quality across all 20 tactile puzzle modes."
            ]
        )
    ]

    public func sections(for category: KnotasLegalCategory) -> [KnotasLegalSection] {
        sections.filter { $0.category == category }
    }
}
