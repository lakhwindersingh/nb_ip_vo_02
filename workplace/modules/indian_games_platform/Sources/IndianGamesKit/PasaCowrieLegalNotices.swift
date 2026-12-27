import Foundation

public enum PasaCowrieLegalCategory: String, CaseIterable, Identifiable, Sendable {
    case privacy = "Privacy Policy"
    case disclaimers = "Legal & Fair-Play"
    case compliance = "Accessibility & Heritage"

    public var id: String { rawValue }
}

public struct PasaCowrieLegalSection: Identifiable, Sendable, Hashable {
    public let id: String
    public let title: String
    public let category: PasaCowrieLegalCategory
    public let iconName: String
    public let summary: String
    public let details: [String]

    public init(
        id: String,
        title: String,
        category: PasaCowrieLegalCategory,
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

public struct PasaCowrieLegalRegistry: Sendable {
    public static let shared = PasaCowrieLegalRegistry()

    public let appVersion: String = "2.1.0"
    public let effectiveDate: String = "December 2026"
    public let organizationName: String = "Neutron Binary"
    public let platformPolicy: String = "Clean-Room Quality & Standards Policy"

    public let sections: [PasaCowrieLegalSection] = [
        // MARK: - Privacy Policy
        PasaCowrieLegalSection(
            id: "privacy_on_device",
            title: "100% On-Device Processing & Zero Telemetry",
            category: .privacy,
            iconName: "lock.shield.fill",
            summary: "PasaCowrie processes all gameplay, cowrie shell tosses, dice evaluations, and AI bot moves strictly on your device without transmitting data to external servers.",
            details: [
                "Zero Server Telemetry: PasaCowrie maintains no remote servers, analytics beacons, or telemetry collectors. All gameplay and moves happen locally.",
                "Offline-First Architecture: All 18 heritage Indian board games, AI bot decision trees, and board engines function completely without an internet connection.",
                "No Crash Log Exfiltration: Session logs and diagnostic crash reports remain strictly on-device and are never uploaded to remote tracking endpoints.",
                "No Advertising Identifiers: PasaCowrie does not access IDFA, advertiser IDs, MAC addresses, or persistent device fingerprints."
            ]
        ),
        PasaCowrieLegalSection(
            id: "privacy_ai_engine",
            title: "Local On-Device AI Opponents",
            category: .privacy,
            iconName: "cpu",
            summary: "All automated bot opponents for Chaupar, Chaturanga, and Pachisi operate via on-device heuristic search without cloud AI processing.",
            details: [
                "Local Minimax & Heuristics: Bot opponents compute legal board moves, piece captures, and strategic pathing purely in local device memory.",
                "Zero Conversation or Prompt Logging: No user moves, game states, or board layouts are ever sent to remote cloud AI models.",
                "Tactile & Sound Feedback: Native CoreHaptics and AVAudioPlayer render board audio and cowrie vibration cues entirely on-device."
            ]
        ),
        PasaCowrieLegalSection(
            id: "privacy_family_coppa",
            title: "Family & Senior Safety (COPPA & GDPR-K)",
            category: .privacy,
            iconName: "figure.2.and.child.holdinghands",
            summary: "PasaCowrie adheres to the highest possible family safety standards, upholding full COPPA and GDPR-K compliance for players of all generations.",
            details: [
                "No Personal Data Collection: We do not request, collect, or store names, email addresses, phone numbers, birth dates, or user contacts.",
                "Zero Third-Party Advertising: PasaCowrie contains no third-party banner ads, behavioral tracking SDKs, or sponsored popups.",
                "Safe Cultural Education: Designed for family members of all ages to learn and enjoy classic Indian board game history together."
            ]
        ),
        PasaCowrieLegalSection(
            id: "privacy_storekit",
            title: "StoreKit & In-App Purchases Privacy",
            category: .privacy,
            iconName: "creditcard.fill",
            summary: "All transactions for PasaCowrie Pro are handled securely by Apple StoreKit. We never receive or store your financial information.",
            details: [
                "Apple Payment Security: Purchases, renewals, and restorations are handled exclusively by Apple using your authenticated Apple Account.",
                "No Payment Record Retention: PasaCowrie only inspects encrypted cryptographic receipts provided by StoreKit to verify entitlement tiers (.free or .pro).",
                "Family Sharing: Where supported by your Apple Account, Pro entitlements respect Family Sharing without requiring an external account."
            ]
        ),

        // MARK: - Legal & Fair-Play Disclaimers
        PasaCowrieLegalSection(
            id: "disclaimer_no_gambling",
            title: "Recreational Play & Zero Gambling Notice",
            category: .disclaimers,
            iconName: "xmark.shield.fill",
            summary: "PasaCowrie is strictly a recreational cultural board game platform. There is 100% NO real-money gambling, wagering, or cash prizes.",
            details: [
                "Zero Real-Money Wagering: PasaCowrie does not support real-money bets, stakes, deposits, or monetary payouts of any kind.",
                "No Redeemable Rewards: Match scores, campaign stars, and achievements are purely for recreational scorekeeping with zero monetary value.",
                "Strict Guideline Compliance: Conforms fully to Apple App Store recreational gaming guidelines prohibiting gambling or wagering features."
            ]
        ),
        PasaCowrieLegalSection(
            id: "disclaimer_cultural_heritage",
            title: "Public Domain Heritage & Clean-Room Provenance",
            category: .disclaimers,
            iconName: "building.columns.fill",
            summary: "All 18 games implement ancient, public-domain traditional rulesets with original clean-room software and 3D digital artwork by Neutron Binary.",
            details: [
                "Public Domain Rules: Chaupar, Pachisi, Moksha Patam, Chaturanga, Ganjifa, and Pallanguzhi are historic cultural treasures dating back centuries and millennia.",
                "Original Clean-Room Artwork: All digital board layouts, cowrie shell models, pawns, and rule texts were independently created from first principles by Neutron Binary.",
                "Trademark Disclaimers: PasaCowrie is NOT affiliated with, sponsored by, or endorsed by any commercial board game publisher or trademark holder."
            ]
        ),
        PasaCowrieLegalSection(
            id: "disclaimer_prng_fairness",
            title: "Cryptographic RNG & Cowrie Toss Fairness",
            category: .disclaimers,
            iconName: "die.face.5.fill",
            summary: "Dice rolls and cowrie shell tosses utilize cryptographically secure pseudo-random number generation for verifiable fairness.",
            details: [
                "System PRNG: Shell landing orientations (mouth-up vs mouth-down) and pasā dice rolls use Apple's SystemRandomNumberGenerator.",
                "No Algorithmic Bias: The game engine never alters odds or manipulates rolls in favor of or against player or bot opponents.",
                "Deterministic Physics: Collision feedback and shell bounces reflect uniform probability distributions across all match stages."
            ]
        ),
        PasaCowrieLegalSection(
            id: "disclaimer_recreational_wellness",
            title: "Cognitive Wellness & Recreational Use",
            category: .disclaimers,
            iconName: "heart.text.square.fill",
            summary: "PasaCowrie provides recreational strategic entertainment; it is not a medical device or clinical therapy tool.",
            details: [
                "Not a Medical Device: PasaCowrie is not intended for clinical use, neurological diagnosis, or stroke rehabilitation.",
                "No Medical Claims: Strategy games and tactical memory exercises do not claim to prevent or treat dementia, Alzheimer's, or cognitive decline."
            ]
        ),

        // MARK: - Accessibility & Heritage
        PasaCowrieLegalSection(
            id: "compliance_ada_accessibility",
            title: "ADA Compliance & Universal Accessibility",
            category: .compliance,
            iconName: "accessibility",
            summary: "Engineered for senior comfort, featuring high-contrast themes, large touch targets, and full VoiceOver semantics.",
            details: [
                "High-Contrast Board Themes: Curated themes (Imperial Sandstone, Royal Indigo, Temple Teak) exceed WCAG 2.1 AAA contrast ratios for optimal legibility.",
                "Ergonomic Touch Targets: All board squares, dice cups, and navigation controls meet or exceed the 48x48 pt touch target standard.",
                "Full VoiceOver Integration: Every pawn, cell coordinate, and cowrie toss outcome has assistive labels for visually impaired players."
            ]
        ),
        PasaCowrieLegalSection(
            id: "compliance_quality_standards",
            title: "Highest Quality Standards & Invariants",
            category: .compliance,
            iconName: "checkmark.seal.fill",
            summary: "We adhere to the highest possible standards of software quality, data privacy, and continuous verification.",
            details: [
                "Comprehensive Test Verification: Supported by automated test suites validating board invariants, move legality, and win-state determinism.",
                "Reliable Architecture: Clean, modular separation between game state, rule validation, and user interface components.",
                "Dedication to Excellence: Developed with enduring commitment to quality, accessibility, and user respect across all 18 heritage games."
            ]
        )
    ]

    public func sections(for category: PasaCowrieLegalCategory) -> [PasaCowrieLegalSection] {
        sections.filter { $0.category == category }
    }
}
