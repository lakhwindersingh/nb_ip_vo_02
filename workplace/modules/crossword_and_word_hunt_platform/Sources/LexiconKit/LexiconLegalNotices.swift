import Foundation

public enum LexiconLegalCategory: String, CaseIterable, Identifiable, Sendable {
    case privacy = "Privacy & Data"
    case disclaimers = "Legal & Medical Disclaimers"
    case compliance = "Accessibility & Product Notices"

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

    public var appVersion: String { Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown" }
    public let effectiveDate: String = "January 2027"
    public let organizationName: String = "Neutron Binary"
    public let platformPolicy: String = "Privacy & Product Notice"

    public let sections: [LexiconLegalSection] = [
        // MARK: - Privacy Policy
        LexiconLegalSection(
            id: "privacy_on_device",
            title: "Local Progress & Platform Services",
            category: .privacy,
            iconName: "lock.shield.fill",
            summary: "Puzzle generation and gameplay run locally. The app stores progress and imported word packs on-device and uses StoreKit for purchases.",
            details: [
                "Local gameplay: Game logic, bundled words, and puzzle generation run on-device.",
                "Local records: Progress, settings, and user-imported word packs are stored in the app's local storage.",
                "Purchases: Apple StoreKit may contact Apple's services to load products and process transactions; the app does not receive payment-card details.",
                "External links and platform diagnostics: Opening a website or using Apple services is subject to those providers' terms and settings."
            ]
        ),
        LexiconLegalSection(
            id: "privacy_apple_natural_language",
            title: "On-Device Word Hints, Speech & Spotlight",
            category: .privacy,
            iconName: "sparkles",
            summary: "Apple NaturalLanguage word embeddings support selected hints; Spotlight indexing and system speech are used where implemented.",
            details: [
                "Selected hints and topic expansion use Apple's NaturalLanguage framework and on-device word embeddings; this is not a general-purpose cloud AI service.",
                "The app adds game names and descriptions to the local Spotlight index.",
                "System speech and haptic feedback are invoked by game features where implemented."
            ]
        ),
        LexiconLegalSection(
            id: "privacy_family_coppa",
            title: "Children & Family Use",
            category: .privacy,
            iconName: "figure.2.and.child.holdinghands",
            summary: "LexiconForge does not require an online profile to play. This notice is not a COPPA, GDPR-K, or other regulatory certification.",
            details: [
                "The app does not verify a player's age or provide a child-specific account.",
                "Parents and guardians should supervise use of external links and Apple purchases.",
                "Some games contain user-imported content; review material before sharing a device with children."
            ]
        ),
        LexiconLegalSection(
            id: "privacy_storekit",
            title: "StoreKit & In-App Purchases Privacy",
            category: .privacy,
            iconName: "creditcard.fill",
            summary: "Apple StoreKit processes purchases. LexiconForge receives transaction and entitlement information needed to enable purchased features, not payment-card details.",
            details: [
                "Payment methods, billing details, refunds, and purchase history are handled by Apple under its terms for your Apple Account.",
                "The app checks StoreKit transaction and entitlement status. It does not receive your payment-card details.",
                "Product availability, renewal, restoration, and Family Sharing depend on product configuration and Apple's current terms."
            ]
        ),
        LexiconLegalSection(
            id: "privacy_local_storage",
            title: "Local Progress & Imported Word Packs",
            category: .privacy,
            iconName: "internaldrive.fill",
            summary: "Progress and user-imported word packs are stored locally in the app's sandbox.",
            details: [
                "Local storage: The app uses local preferences and files for progress, settings, and imported assets.",
                "Imported packs: Word and clue data you choose to import are processed locally; inspect content before adding it.",
                "Removing the app may remove local data, subject to iOS storage and backup behavior."
            ]
        ),

        // MARK: - Disclaimers & Terms
        LexiconLegalSection(
            id: "disclaimer_trademark",
            title: "Third-Party Marks & Content",
            category: .disclaimers,
            iconName: "checkmark.seal.fill",
            summary: "LexiconForge is an independent word-puzzle app; third-party marks and source material remain with their respective owners.",
            details: [
                "Product names identify game formats or compatibility references; their respective owners retain rights to their marks.",
                "No endorsement by a third-party publisher is implied unless explicitly stated in the app.",
                "This notice does not make a blanket ownership or public-domain determination for every word, clue, or game format."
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
            summary: "Word clues and regional topics are provided for recreational use; meanings and spellings may vary by source and region.",
            details: [
                "Dictionary definitions and clue wording may vary between reference works.",
                "Regional spelling and pronunciation differences can affect some answers.",
                "Thematic content is editorial and does not represent a political or cultural endorsement."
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
            title: "Accessibility Features & Limits",
            category: .compliance,
            iconName: "accessibility",
            summary: "LexiconForge supports selected system text, VoiceOver labels, and visual settings; support varies by game and device.",
            details: [
                "Interactive labels and text scaling differ by game screen and control.",
                "Color themes and large-text settings may affect layout; not every puzzle surface has identical behavior.",
                "No ADA, Section 508, or WCAG conformance certification is claimed."
            ]
        ),
        LexiconLegalSection(
            id: "compliance_clean_room_standards",
            title: "Testing & Product Limits",
            category: .compliance,
            iconName: "checkmark.seal.fill",
            summary: "Automated tests cover selected generation, legality, and challenge-profile invariants; coverage varies by game.",
            details: [
                "Tests cover selected generated puzzles, accepted answers, and catalog data.",
                "A passing automated test suite does not guarantee every generated puzzle is uniquely solvable or every clue is error-free.",
                "Product behavior and content may change in later releases."
            ]
        )
    ]

    public func sections(for category: LexiconLegalCategory) -> [LexiconLegalSection] {
        sections.filter { $0.category == category }
    }
}
