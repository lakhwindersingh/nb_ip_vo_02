import Foundation

public enum ChakraPatraLegalCategory: String, CaseIterable, Identifiable, Sendable {
    case privacy = "Privacy Policy"
    case disclaimers = "Legal & Simulated Play"
    case compliance = "Accessibility & Standards"

    public var id: String { rawValue }
}

public struct ChakraPatraLegalSection: Identifiable, Sendable, Hashable {
    public let id: String
    public let title: String
    public let category: ChakraPatraLegalCategory
    public let iconName: String
    public let summary: String
    public let details: [String]

    public init(
        id: String,
        title: String,
        category: ChakraPatraLegalCategory,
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

public struct ChakraPatraLegalRegistry: Sendable {
    public static let shared = ChakraPatraLegalRegistry()

    public let appVersion: String = "2.1.0"
    public let effectiveDate: String = "December 2026"
    public let organizationName: String = "Neutron Binary"
    public let platformPolicy: String = "Clean-Room Quality & Standards Policy"

    public let sections: [ChakraPatraLegalSection] = [
        // MARK: - Privacy Policy
        ChakraPatraLegalSection(
            id: "privacy_on_device",
            title: "100% On-Device Processing & Zero Telemetry",
            category: .privacy,
            iconName: "lock.shield.fill",
            summary: "ChakraPatra processes all card dealing, hand evaluation, trick scoring, and AI bot moves strictly on your device without transmitting data to external servers.",
            details: [
                "Zero Server Telemetry: ChakraPatra does not operate remote servers, tracking beacons, or telemetry collectors. All card games run locally.",
                "Offline-First Architecture: All 16 circular and traditional Indian card games function completely without an internet connection.",
                "No Crash Log Exfiltration: Game session logs and crash diagnostics remain strictly on-device and are never uploaded to external tracking endpoints.",
                "No Advertising Identifiers: ChakraPatra does not access IDFA, advertiser IDs, MAC addresses, or persistent device fingerprints."
            ]
        ),
        ChakraPatraLegalSection(
            id: "privacy_ai_card_engine",
            title: "On-Device Bot Decision Engine",
            category: .privacy,
            iconName: "cpu",
            summary: "AI opponents for Teen Patti, Rummy, Mendikot, and Judgement execute purely on-device via local rule engines without cloud AI streaming.",
            details: [
                "Local Heuristic Search: Bot strategies and card discards are evaluated in local device memory with zero latency.",
                "Zero Play History Logging: Your card selections, bid choices, and round outcomes are never transmitted to cloud services.",
                "Haptic & Audio Feedback: Native CoreHaptics and AVAudioPlayer render card snaps and chip sounds locally."
            ]
        ),
        ChakraPatraLegalSection(
            id: "privacy_family_coppa",
            title: "Family Safety & COPPA Compliance",
            category: .privacy,
            iconName: "figure.2.and.child.holdinghands",
            summary: "ChakraPatra adheres to the highest possible family safety standards, upholding full COPPA and GDPR-K compliance with zero data harvesting.",
            details: [
                "No Personal Data Collection: We do not request, collect, or store names, email addresses, phone numbers, or user contacts.",
                "Zero Behavioral Ads: ChakraPatra contains no third-party banner ads, behavioral tracking SDKs, or targeted advertising.",
                "Safe Cultural Pastime: Designed for players of all generations to enjoy traditional Indian card games safely."
            ]
        ),
        ChakraPatraLegalSection(
            id: "privacy_storekit",
            title: "StoreKit & In-App Purchases Privacy",
            category: .privacy,
            iconName: "creditcard.fill",
            summary: "All purchases for ChakraPatra Pro are handled securely by Apple StoreKit. We never receive or store your financial information.",
            details: [
                "Apple Financial Handling: Purchases, subscription renewals, and restorations are handled exclusively by Apple using your Apple Account.",
                "No Financial Record Retention: ChakraPatra only inspects encrypted cryptographic receipts provided by StoreKit to verify entitlement tiers (.free or .pro).",
                "Family Sharing: Where supported by your Apple Account, Pro entitlements respect Family Sharing without account creation."
            ]
        ),

        // MARK: - Legal & Simulated Play Disclaimers
        ChakraPatraLegalSection(
            id: "disclaimer_no_gambling",
            title: "Strictly Simulated Play: ZERO Real-Money Gambling",
            category: .disclaimers,
            iconName: "xmark.shield.fill",
            summary: "ChakraPatra is strictly a recreational simulated social card game. There is 100% NO real-money gambling, betting, deposits, or cash prizes.",
            details: [
                "No Real Currency Value: Virtual chips, tokens, and points are solely for in-game scorekeeping. They have zero monetary value and cannot be exchanged, cashed out, or transferred for real money.",
                "Zero Real-Money Wagering: ChakraPatra does not accept real money wagers, bets, or deposits, and awards no real-world prizes under any circumstances.",
                "App Store Guideline 5.3 Compliance: Fully compliant with Apple guidelines for simulated gaming; intended purely for recreational family entertainment.",
                "Not a Casino Operator: Neutron Binary is not a casino, sports book, or gambling operator; no real monetary risk or gain exists in ChakraPatra."
            ]
        ),
        ChakraPatraLegalSection(
            id: "disclaimer_shuffling_fairness",
            title: "Cryptographic Deck Shuffling & Fair Play",
            category: .disclaimers,
            iconName: "suit.spade.fill",
            summary: "Deck generation and card shuffling utilize Apple's cryptographically secure pseudo-random number generator for absolute fairness.",
            details: [
                "Fisher-Yates System PRNG: All 52-card decks and jokers are shuffled using Apple's SystemRandomNumberGenerator with uniform probability.",
                "Zero Algorithmic Bias: The dealing engine never stacks cards, alters probabilities, or favors/disfavors any player or bot seat.",
                "Transparent Dealing: Card distributions match physical card deck mathematics without rubber-banding or artificial streaks."
            ]
        ),
        ChakraPatraLegalSection(
            id: "disclaimer_clean_room_heritage",
            title: "Public Domain Heritage & Non-Affiliation",
            category: .disclaimers,
            iconName: "building.columns.fill",
            summary: "ChakraPatra is an independent clean-room software creation implementing traditional public-domain Indian card game rules.",
            details: [
                "Public Domain Rules: Teen Patti, Andar Bahar, Mendikot, Satte Pe Satta, Court Piece (Hokm), and Judgement are traditional cultural card games.",
                "Clean-Room Software: Built from first principles by Neutron Binary with original artwork, card textures, and UI animations.",
                "Trademark Disclaimers: ChakraPatra is NOT affiliated with, sponsored by, or endorsed by any commercial casino, gambling operator, or card brand."
            ]
        ),
        ChakraPatraLegalSection(
            id: "disclaimer_recreational_wellness",
            title: "Cognitive Agility & Entertainment Notice",
            category: .disclaimers,
            iconName: "heart.text.square.fill",
            summary: "ChakraPatra provides recreational mental challenge; it is not a medical device or addiction rehabilitation therapy.",
            details: [
                "Not a Medical Device: ChakraPatra is not intended for clinical use or cognitive impairment treatment.",
                "Responsible Entertainment: Card trick-taking and memory games are recreational pastimes designed for enjoyable social play."
            ]
        ),

        // MARK: - Accessibility & Standards
        ChakraPatraLegalSection(
            id: "compliance_ada_accessibility",
            title: "ADA Compliance & Universal Accessibility",
            category: .compliance,
            iconName: "accessibility",
            summary: "Engineered for senior comfort, featuring high-contrast suits, large card indices, and ergonomic touch targets.",
            details: [
                "High-Contrast Suit Identification: Distinct color palettes (Royal Gold, Jade Emerald, Midnight Onyx) and bold indices ensure effortless readability.",
                "Ergonomic Touch Targets: All interactive cards, action buttons, and table seats meet or exceed the 48x48 pt touch target standard.",
                "Full VoiceOver Semantics: Every dealt card, trick pile, and bid count is fully described with semantic accessibility labels."
            ]
        ),
        ChakraPatraLegalSection(
            id: "compliance_quality_standards",
            title: "Highest Quality Standards & Invariants",
            category: .compliance,
            iconName: "checkmark.seal.fill",
            summary: "We adhere to the highest possible standards of software quality, data privacy, and continuous verification.",
            details: [
                "Rigorous Deck Invariants: Automated test suites verify deck completeness (no duplicate or missing cards), valid trick evaluation, and scoring correctness.",
                "Reliable Architecture: Thoughtful separation between card deck state, game logic, and presentation layer.",
                "Commitment to Excellence: Developed with dedication to safety, privacy, and long-term quality across all 16 games."
            ]
        )
    ]

    public func sections(for category: ChakraPatraLegalCategory) -> [ChakraPatraLegalSection] {
        sections.filter { $0.category == category }
    }
}
