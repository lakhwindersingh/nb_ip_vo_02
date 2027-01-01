import Foundation

public enum MazeShiftLegalCategory: String, CaseIterable, Identifiable, Sendable {
    case privacy = "Privacy & Data"
    case disclaimers = "Legal & Spatial Comfort"
    case compliance = "Accessibility & Product Notices"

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

    public var appVersion: String { Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown" }
    public let effectiveDate: String = "January 2027"
    public let organizationName: String = "Neutron Binary"
    public let platformPolicy: String = "Privacy & Product Notice"

    public let sections: [MazeShiftLegalSection] = [
        // MARK: - Privacy Policy
        MazeShiftLegalSection(
            id: "privacy_on_device",
            title: "Local Gameplay & Platform Services",
            category: .privacy,
            iconName: "lock.shield.fill",
            summary: "Maze generation and gameplay run locally. The app stores campaign progress on-device and uses StoreKit for purchases.",
            details: [
                "Local gameplay: Game logic and procedural maze generation run on-device.",
                "Local records: Campaign progress, scores, and settings are stored by the app on this device.",
                "Purchases: Apple StoreKit may contact Apple's services to load products and process transactions; the app does not receive payment-card details.",
                "Platform diagnostics: Apple may process diagnostics under your device settings and Apple's terms. This notice does not describe all system-level data processing."
            ]
        ),
        MazeShiftLegalSection(
            id: "privacy_local_storage",
            title: "Local Campaign Data",
            category: .privacy,
            iconName: "internaldrive.fill",
            summary: "Campaign checkpoints, stage results, and preferences are stored locally in the app's sandbox.",
            details: [
                "The app uses local preferences for campaign and game progress.",
                "This build does not provide a MazeShift account or remote campaign-sync service.",
                "Removing the app may remove local data, subject to iOS storage and backup behavior."
            ]
        ),
        MazeShiftLegalSection(
            id: "privacy_family_coppa",
            title: "Children & Family Use",
            category: .privacy,
            iconName: "figure.2.and.child.holdinghands",
            summary: "MazeShift does not require an online profile to play. This notice is not a COPPA, GDPR-K, or other regulatory certification.",
            details: [
                "The app does not verify a player's age or provide a child-specific account.",
                "Parents and guardians should supervise use of external links and Apple purchases.",
                "Some games use sensory feedback; players can stop or change device settings if uncomfortable."
            ]
        ),
        MazeShiftLegalSection(
            id: "privacy_storekit",
            title: "StoreKit & In-App Purchases Privacy",
            category: .privacy,
            iconName: "creditcard.fill",
            summary: "Apple StoreKit processes purchases. MazeShift receives transaction and entitlement information needed to enable purchased features, not payment-card details.",
            details: [
                "Payment methods, billing details, refunds, and purchase history are handled by Apple under its terms for your Apple Account.",
                "The app checks StoreKit transaction and entitlement status. It does not receive your payment-card details.",
                "Product availability, renewal, restoration, and Family Sharing depend on product configuration and Apple's current terms."
            ]
        ),

        // MARK: - Legal & Spatial Comfort Disclaimers
        MazeShiftLegalSection(
            id: "disclaimer_clean_room",
            title: "Maze Formats & Third-Party Names",
            category: .disclaimers,
            iconName: "checkmark.seal.fill",
            summary: "MazeShift is an independent maze and puzzle app. Descriptions and digital variants may be adapted for gameplay.",
            details: [
                "Game names identify formats included in the catalog; third-party marks remain with their respective owners.",
                "No endorsement by a third-party publisher is implied unless explicitly stated in the app.",
                "This notice does not make a blanket ownership or public-domain determination for every game format or asset."
            ]
        ),
        MazeShiftLegalSection(
            id: "disclaimer_motion_comfort",
            title: "Motion Sensitivity & Visual Comfort",
            category: .disclaimers,
            iconName: "eye.fill",
            summary: "Some games include shifting boards, timed actions, sound, or haptics; the available controls vary by game.",
            details: [
                "Motion, timing, audio, and haptic behavior varies by game and device settings.",
                "Stop play if an effect causes discomfort; system motion and sound settings may also help.",
                "The app is for recreation and does not provide medical advice or treatment."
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
            title: "Accessibility Features & Limits",
            category: .compliance,
            iconName: "accessibility",
            summary: "MazeShift includes selected labels, themes, and motion-related controls; support varies by game and device.",
            details: [
                "Available VoiceOver descriptions and interactive targets differ across games.",
                "Color themes and text layout may vary with device accessibility settings.",
                "No ADA, Section 508, or WCAG conformance certification is claimed."
            ]
        ),
        MazeShiftLegalSection(
            id: "compliance_quality_standards",
            title: "Testing & Product Limits",
            category: .compliance,
            iconName: "checkmark.seal.fill",
            summary: "Automated tests cover selected maze progression, state, and generation invariants; coverage varies by game.",
            details: [
                "Tests cover selected movement, progression, bounds, and generation cases.",
                "Passing tests do not guarantee that every generated stage is solvable or every device configuration is error-free.",
                "Product behavior may change in later releases."
            ]
        )
    ]

    public func sections(for category: MazeShiftLegalCategory) -> [MazeShiftLegalSection] {
        sections.filter { $0.category == category }
    }
}
