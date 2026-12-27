import Foundation

public enum PuzzleLegalCategory: String, CaseIterable, Identifiable, Sendable {
    case privacy = "Privacy Policy"
    case disclaimers = "Legal & Logic Solvers"
    case compliance = "Accessibility & Standards"

    public var id: String { rawValue }
}

public struct PuzzleLegalSection: Identifiable, Sendable, Hashable {
    public let id: String
    public let title: String
    public let category: PuzzleLegalCategory
    public let iconName: String
    public let summary: String
    public let details: [String]

    public init(
        id: String,
        title: String,
        category: PuzzleLegalCategory,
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

public struct PuzzleLegalRegistry: Sendable {
    public static let shared = PuzzleLegalRegistry()

    public let appVersion: String = "2.1.0"
    public let effectiveDate: String = "December 2026"
    public let organizationName: String = "Neutron Binary"
    public let platformPolicy: String = "Clean-Room Quality & Standards Policy"

    public let sections: [PuzzleLegalSection] = [
        // MARK: - Privacy Policy
        PuzzleLegalSection(
            id: "privacy_on_device",
            title: "100% On-Device Processing & Zero Telemetry",
            category: .privacy,
            iconName: "lock.shield.fill",
            summary: "All constraint-satisfaction solvers, Sudoku generators, and Nonogram boards execute strictly on your device without transmitting data to external servers.",
            details: [
                "Zero Server Telemetry: The puzzle platform maintains no remote tracking servers, analytics beacons, or telemetry collectors. All 18 puzzle modes run locally.",
                "Offline-First Architecture: Laser Grid, Pipe Connect, Color Flood, Kakuro, Hashi, and Sliding Blocks function completely without an internet connection.",
                "No Crash Log Exfiltration: Session logs and diagnostic crash reports remain strictly on-device and are never uploaded to remote tracking endpoints.",
                "No Advertising Identifiers: We do not access IDFA, advertiser IDs, MAC addresses, or persistent device fingerprints."
            ]
        ),
        PuzzleLegalSection(
            id: "privacy_siri_shortcuts",
            title: "Siri Intents & App Shortcuts Privacy",
            category: .privacy,
            iconName: "sparkles",
            summary: "Siri Intents and CoreSpotlight puzzle indexing execute strictly on-device without cloud assistant logging.",
            details: [
                "On-Device App Intents: Launching puzzles via Siri voice commands or Shortcuts runs purely through iOS on-device intent handling.",
                "CoreSpotlight Indexing: Daily puzzle titles and search keywords are indexed directly on your local device index.",
                "Haptic & Voice Feedback: Audio chimes and CoreHaptics confirmations operate locally with zero streaming."
            ]
        ),
        PuzzleLegalSection(
            id: "privacy_family_coppa",
            title: "Family & Senior Safety (COPPA & GDPR-K)",
            category: .privacy,
            iconName: "figure.2.and.child.holdinghands",
            summary: "The puzzle platform adheres to the highest possible family safety standards, upholding full COPPA and GDPR-K compliance with zero data collection.",
            details: [
                "No Personal Information Collected: We do not request, collect, or store names, email addresses, phone numbers, or user contacts.",
                "Zero Targeted Ads: Completely free from advertising SDKs, tracking pixels, or cross-app profiling.",
                "Safe Mathematical Logic: Designed for students, parents, and seniors to enjoy logic and numeric puzzles safely."
            ]
        ),
        PuzzleLegalSection(
            id: "privacy_storekit",
            title: "StoreKit & In-App Purchases Privacy",
            category: .privacy,
            iconName: "creditcard.fill",
            summary: "All transactions for Pro tier entitlements are handled securely by Apple StoreKit. We never receive or store your financial information.",
            details: [
                "Apple Financial Handling: Purchases, renewals, and restorations are handled exclusively by Apple using your Apple Account.",
                "No Financial Record Retention: We only inspect encrypted cryptographic receipts provided by StoreKit to verify entitlement tiers (.free or .pro).",
                "Family Sharing: Where supported by your Apple Account, Pro entitlements respect Family Sharing without account creation."
            ]
        ),

        // MARK: - Legal & Logic Solvers Disclaimers
        PuzzleLegalSection(
            id: "disclaimer_clean_room",
            title: "Clean-Room Mathematical Logic & Non-Affiliation",
            category: .disclaimers,
            iconName: "checkmark.seal.fill",
            summary: "All 18 games implement classic public-domain mathematical logic and grid puzzle formats with original clean-room code by Neutron Binary.",
            details: [
                "Public Domain Logic: Sudoku, Nonogram, Kakuro, Hashi, and Sliding Block puzzles follow well-established mathematical conventions.",
                "Independent Software: Algorithms for laser reflection, pipe flow, and flood fill were written cleanly from first principles.",
                "Trademark Disclaimers: The platform is NOT affiliated with, sponsored by, or endorsed by Nikoli, Conceptis, or any commercial puzzle syndicate."
            ]
        ),
        PuzzleLegalSection(
            id: "disclaimer_unique_solution",
            title: "Algorithmic Uniqueness & Fair Solvability",
            category: .disclaimers,
            iconName: "puzzlepiece.fill",
            summary: "Generated logic puzzles are mathematically verified to possess a unique solution reachable without blind trial-and-error guessing.",
            details: [
                "Unique Solution Verification: Sudoku and Nonogram generation algorithms enforce unique solution existence via constraint satisfaction checks.",
                "No Guesswork Required: Every level can be deduced through logical deduction techniques appropriate for the chosen difficulty level.",
                "Unlimited Undo & Hints: Players can freely backtrack or consult on-device logic hints when learning advanced techniques."
            ]
        ),
        PuzzleLegalSection(
            id: "disclaimer_recreational_wellness",
            title: "Cognitive Entertainment & Non-Medical Use",
            category: .disclaimers,
            iconName: "heart.text.square.fill",
            summary: "Puzzles provide recreational cognitive exercise; they are not medical devices or neurological therapy instruments.",
            details: [
                "Not a Medical Device: The platform is not intended for clinical use, neurological diagnosis, or cognitive rehabilitation.",
                "No Medical Claims: Logic grid puzzles do not claim to prevent, delay, or treat Alzheimer's disease, dementia, or cognitive decline."
            ]
        ),

        // MARK: - Accessibility & Standards
        PuzzleLegalSection(
            id: "compliance_ada_accessibility",
            title: "ADA Compliance & High-Contrast Visuals",
            category: .compliance,
            iconName: "accessibility",
            summary: "Engineered for senior comfort, featuring high-contrast themes, color-blind friendly shapes, and large touch targets.",
            details: [
                "High-Contrast Logic Themes: Alabaster Vellum and Deep Obsidian palettes ensure crisp contrast exceeding WCAG 2.1 AAA standards.",
                "Color-Blind Friendly Glyphs: Color Flood and Laser Grid employ distinct geometric symbols alongside colors to assist color-blind players.",
                "Ergonomic Touch Targets: All puzzle grid cells, number pads, and tool buttons meet or exceed the 44x44 pt touch target standard."
            ]
        ),
        PuzzleLegalSection(
            id: "compliance_quality_standards",
            title: "Highest Quality Standards & Invariants",
            category: .compliance,
            iconName: "checkmark.seal.fill",
            summary: "We adhere to the highest possible standards of software quality, data privacy, and continuous verification.",
            details: [
                "Comprehensive Test Verification: Supported by automated test suites validating board invariants, unique solvability, and undo/redo determinism.",
                "Reliable Architecture: Clean separation between constraint solvers, puzzle generation, and user interface components.",
                "Commitment to Excellence: Developed with enduring dedication to safety, privacy, and quality across all 18 puzzle modes."
            ]
        )
    ]

    public func sections(for category: PuzzleLegalCategory) -> [PuzzleLegalSection] {
        sections.filter { $0.category == category }
    }
}
