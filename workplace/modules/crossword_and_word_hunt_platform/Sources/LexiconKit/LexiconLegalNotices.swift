import Foundation

public enum LexiconLegalCategory: String, CaseIterable, Identifiable, Sendable {
    case privacy = "Privacy Policy"
    case disclaimers = "Legal & Medical Disclaimers"
    case compliance = "Accessibility & Clean-Room"

    public var id: String { rawValue }
}

public struct LexiconLegalSection: Identifiable, Sendable, Hashable {
    public let id: String
    public let title: String
    public let category: LexiconLegalCategory
    public let iconName: String
    public let summary: String
    public let details: [String]

    public init(
        id: String,
        title: String,
        category: LexiconLegalCategory,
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

public struct LexiconLegalRegistry: Sendable {
    public static let shared = LexiconLegalRegistry()

    public let appVersion: String = "2.1.0"
    public let effectiveDate: String = "December 2026"
    public let organizationName: String = "Neutron Binary"
    public let platformPolicy: String = "Clean-Room Quality & Standards Policy"

    public let sections: [LexiconLegalSection] = [
        // MARK: - Privacy Policy
        LexiconLegalSection(
            id: "privacy_on_device",
            title: "100% On-Device Processing & Zero Telemetry",
            category: .privacy,
            iconName: "lock.shield.fill",
            summary: "LexiconForge processes all gameplay, dictionary lookups, and puzzle generation strictly on your device without transmitting data to external servers.",
            details: [
                "Zero Server Telemetry: LexiconForge does not maintain remote servers, remote telemetry collectors, or analytics beacons. All gameplay interactions happen locally.",
                "Offline-First Architecture: All 30 crossword, word hunt, and family workshop games, dictionaries, anagram algorithms, and solvers function completely without an active internet connection.",
                "No Crash Log Exfiltration: Diagnostic crash reports and session logs are never uploaded to proprietary or third-party servers.",
                "No Advertising Identifiers: LexiconForge does not access IDFA, advertiser IDs, MAC addresses, or device fingerprints."
            ]
        ),
        LexiconLegalSection(
            id: "privacy_apple_intelligence",
            title: "Apple Intelligence & On-Device AI Coach",
            category: .privacy,
            iconName: "sparkles",
            summary: "AI nudges, clue hints, and Spotlight indexing operate through Apple's native on-device Foundation and NaturalLanguage models with absolute privacy.",
            details: [
                "Local AI Processing: The Apple AI Coach analyzes active puzzle states on-device to deliver hints and nudges. No game state or prompt history is transmitted to cloud AI services.",
                "Spotlight & App Shortcuts: Quick puzzle launches through Siri and CoreSpotlight index puzzle titles directly on your local iOS/iPadOS device index.",
                "Speech & Audio Feedback: AVSpeechSynthesizer and CoreHaptics render audio and tactile cues locally without remote audio streaming."
            ]
        ),
        LexiconLegalSection(
            id: "privacy_family_coppa",
            title: "Children & Senior Family Safety (COPPA & GDPR-K)",
            category: .privacy,
            iconName: "figure.2.and.child.holdinghands",
            summary: "LexiconForge adheres to the highest possible family safety standards, upholding full COPPA and GDPR-K compliance to ensure safety for kids, parents, and seniors alike.",
            details: [
                "No Personal Data Collection: We do not request, collect, or store names, email addresses, birth dates, physical locations, or contacts from any user.",
                "Zero Targeted Ads: LexiconForge contains no behavioral advertising, banner networks, or ad-tracking SDKs.",
                "Safe Exploration: Family Workshop games (Story Loom, Syllable Bloom, Picture Rebus, Sound Twins) are designed for all ages with curated vocabulary."
            ]
        ),
        LexiconLegalSection(
            id: "privacy_storekit",
            title: "StoreKit & In-App Purchases Privacy",
            category: .privacy,
            iconName: "creditcard.fill",
            summary: "All transactions for LexiconForge Pro are handled securely by Apple StoreKit. We never receive or store your financial information.",
            details: [
                "Apple Financial Handling: Payments, subscription renewals, and restorations are handled exclusively by Apple using your Apple Account.",
                "No Financial Record Retention: LexiconForge only inspects encrypted cryptographic receipts provided by StoreKit to verify entitlement tiers (.free or .pro).",
                "Family Sharing: Where supported by your Apple Account, StoreKit Pro entitlements respect Family Sharing without account creation."
            ]
        ),
        LexiconLegalSection(
            id: "privacy_local_storage",
            title: "Local Data & Custom Asset Drop-Ins",
            category: .privacy,
            iconName: "internaldrive.fill",
            summary: "Game progress, daily play quotas, and custom dictionary asset drop-ins remain inside the app's secure sandbox.",
            details: [
                "Sandboxed Storage: High scores, stage progression, and board themes are stored in sandboxed UserDefaults and local files on your device.",
                "Runtime External Enrichment: User-imported JSON asset packs and word expansions remain on the device and are never synced across external networks.",
                "Complete Erasure: Deleting the LexiconForge app from your Apple device permanently removes all local history, statistics, and cached data."
            ]
        ),

        // MARK: - Disclaimers & Terms
        LexiconLegalSection(
            id: "disclaimer_trademark",
            title: "Clean-Room & Intellectual Property Notice",
            category: .disclaimers,
            iconName: "checkmark.seal.fill",
            summary: "LexiconForge is an independent clean-room software creation with no affiliation with legacy trademarked puzzle or board game brands.",
            details: [
                "Independent Original Creation: All 30 games, crossword grids, word searches, letter wheels, and family puzzles were independently designed and created from first principles by Neutron Binary.",
                "Trademark Disclaimers: LexiconForge is NOT affiliated with, sponsored by, or endorsed by The New York Times, Hasbro, Mattel, Scrabble, Wordle, Boggle, Strands, Bananagrams, or any trademarked puzzle platforms.",
                "Copyright Compliance: Original grid templates, cryptic clue databases, story loom passages, and phonetic rhyme banks were authored cleanly without infringing proprietary databases."
            ]
        ),
        LexiconLegalSection(
            id: "disclaimer_health_cognitive",
            title: "Health & Cognitive Wellness Disclaimer",
            category: .disclaimers,
            iconName: "heart.text.square.fill",
            summary: "LexiconForge word puzzles are intended for cognitive entertainment and recreational education, not for clinical medical or neurological therapy.",
            details: [
                "Not a Medical Device: LexiconForge is not registered as a medical device and is not intended for clinical use.",
                "No Medical Claims: Word deduction, memory games, and anagram exercises do not claim to prevent, diagnose, delay, or treat Alzheimer's disease, dementia, stroke rehabilitation, or cognitive impairment.",
                "Consult Healthcare Professionals: Individuals seeking cognitive assessment or medical therapy should seek advice from licensed physicians or neurologists."
            ]
        ),
        LexiconLegalSection(
            id: "disclaimer_educational_content",
            title: "Educational, Geographic & Cultural Accuracy",
            category: .disclaimers,
            iconName: "globe.americas.fill",
            summary: "Global themes (Americana, Europe, Asia, Africa, Latin America, Silk Road) are curated for linguistic learning and entertainment.",
            details: [
                "Linguistic & Reference Sources: Definitions and clues are compiled from public-domain reference works and standardized English dictionaries.",
                "Regional Variations: Word puzzles accommodate common English spelling conventions; regional dialectical variations or poetic clues may appear.",
                "Historical & Cultural Context: Thematic clues are designed for broad educational engagement across global geographies and do not represent political endorsements."
            ]
        ),
        LexiconLegalSection(
            id: "disclaimer_cryptic_puzzles",
            title: "Cryptic Wordplay & Puzzle Subjectivity",
            category: .disclaimers,
            iconName: "questionmark.bubble.fill",
            summary: "Cryptic crosswords, sound twins, and rebuses employ wordplay, anagrams, and phonetic approximations designed for recreational challenge.",
            details: [
                "Wordplay Mechanics: Cryptic crosswords use double definitions, hidden words, reversals, and homophones following traditional British and American cryptic conventions.",
                "Sound Twins Rhyme Families: Rhyming pairs are grouped phonetically and may reflect standard pronunciations; regional dialectical pronunciation differences may vary.",
                "Subjective Difficulty: Difficulty levels (Beginner, Intermediate, Expert) are editorial classifications to provide balanced challenge progression."
            ]
        ),

        // MARK: - Compliance & Standards
        LexiconLegalSection(
            id: "compliance_ada_accessibility",
            title: "ADA Compliance & Universal Accessibility",
            category: .compliance,
            iconName: "accessibility",
            summary: "Built for senior comfort and accessible play, conforming to ADA, Section 508, and WCAG 2.1 AAA touch guidelines.",
            details: [
                "High-Contrast Color Palettes: Curated board themes (Editorial Ivory, Midnight Ink, Sage Library, Espresso Linen) adhere to high contrast ratios exceeding 7:1 for text readability.",
                "Large-Print Comfort Mode: An instant toggle enlarges grid tiles, clue fonts, and in-game entry labels; the on-screen keyboard follows system settings.",
                "VoiceOver & Dynamic Type: Full semantic VoiceOver labels on interactive tiles, with responsive text scaling matching system accessibility settings.",
                "Ergonomic Touch Targets: Interactive grid cells and buttons meet or exceed the 44x44 pt minimum tap target standard to ensure effortless motor accessibility."
            ]
        ),
        LexiconLegalSection(
            id: "compliance_clean_room_standards",
            title: "Highest Quality Standards & Invariants",
            category: .compliance,
            iconName: "checkmark.seal.fill",
            summary: "We adhere to the highest possible standards of software quality, data privacy, and continuous verification.",
            details: [
                "Thorough Verification: Backed by comprehensive automated test suites validating grid solvability, gameplay fairness, and dictionary correctness.",
                "Reliable Architecture: Thoughtful, transparent design separating game assets, application logic, and user preferences.",
                "Commitment to Excellence: Developed with dedication to safety, privacy, and long-term quality across every game mode."
            ]
        )
    ]

    public func sections(for category: LexiconLegalCategory) -> [LexiconLegalSection] {
        sections.filter { $0.category == category }
    }
}
