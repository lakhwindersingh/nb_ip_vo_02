import Foundation

public enum PuzzleLegalCategory: String, CaseIterable, Identifiable, Sendable {
    case privacy = "Privacy & Data"
    case disclaimers = "Disclaimers & Accessibility"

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

    public var appVersion: String { Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown" }
    public let effectiveDate: String = "January 2027"
    public let organizationName: String = "Neutron Binary"
    public let platformPolicy: String = "Privacy & Product Notice"

    public let sections: [PuzzleLegalSection] = [
        // MARK: - Privacy Policy
        PuzzleLegalSection(
            id: "privacy_local_progress",
            title: "Local Data & Puzzle Progress",
            category: .privacy,
            iconName: "lock.shield.fill",
            summary: "Player progress is stored in the app on this device; the app does not provide an account or cross-device progress sync.",
            details: [
                "If you set a player display name, it is saved with local progress. Match history may include the puzzle name, difficulty, result, elapsed time, and date; up to 100 recent matches are retained by the app.",
                "Progress is kept in the app's local storage. Device backup and restore are controlled by Apple and your device settings.",
                "Many puzzle modes run locally. Internet access is needed for Apple App Store transactions and when you choose to visit an external puzzle website."
            ]
        ),
        PuzzleLegalSection(
            id: "privacy_app_services",
            title: "App Services & Diagnostics",
            category: .privacy,
            iconName: "iphone",
            summary: "Udokus has no Neutron Binary account service or gameplay server; Apple platform services remain subject to Apple's privacy terms and your settings.",
            details: [
                "The app does not send puzzle history to a Neutron Binary gameplay server. The current app code does not include an analytics or advertising service.",
                "Apple may process purchase information and system diagnostics under Apple's policies and the choices you make in iOS settings. Udokus does not control Apple's system-level collection.",
                "The app does not ask you to create an online account or provide contact details to play locally bundled puzzles."
            ]
        ),
        PuzzleLegalSection(
            id: "privacy_shortcuts_and_shared_content",
            title: "Shortcuts & User-Shared Content",
            category: .privacy,
            iconName: "mic.and.signal.meter.fill",
            summary: "A selected puzzle can be opened with an App Shortcut; the app does not search messages, mail, or capture screens automatically.",
            details: [
                "The Open Puzzle shortcut stores the selected puzzle identifier temporarily in app preferences so Udokus can open that catalog entry, then removes the pending value when it is consumed.",
                "The platform includes on-device OCR and transfer models for content that a user explicitly supplies. Current gameplay does not automatically capture the screen or camera, and the app has no direct access to Messages or Mail content.",
                "Common email, phone-number, and address patterns may be redacted before downstream use. Pattern-based redaction is not guaranteed to detect every personal or sensitive detail; do not share information you do not want processed on this device."
            ]
        ),
        PuzzleLegalSection(
            id: "privacy_purchases",
            title: "Apple App Store Purchases",
            category: .privacy,
            iconName: "creditcard.fill",
            summary: "Apple processes in-app purchases; Udokus uses StoreKit entitlement information to enable purchased features.",
            details: [
                "Payment methods, billing details, refunds, and purchase history are handled by Apple under the terms for your Apple Account.",
                "The app receives StoreKit transaction and entitlement status needed to determine whether Pro features are available; it does not receive your payment card details.",
                "Purchase availability, renewal, and restoration depend on the product and Apple's current App Store terms."
            ]
        ),
        PuzzleLegalSection(
            id: "privacy_external_sites",
            title: "External Puzzle Websites",
            category: .privacy,
            iconName: "safari.fill",
            summary: "Some puzzle entries link to third-party websites that are not operated by Neutron Binary.",
            details: [
                "If you open an external site, that service may collect or process information under its own privacy policy and terms.",
                "Review the destination's privacy information before using it. Neutron Binary does not control third-party sites, their content, or their data practices."
            ]
        ),
        PuzzleLegalSection(
            id: "privacy_children",
            title: "Children & Family Use",
            category: .privacy,
            iconName: "figure.2.and.child.holdinghands",
            summary: "The app does not require an online profile, but local player names and progress can be stored on the device.",
            details: [
                "This notice describes the app's current features; it is not a statement of COPPA, GDPR-K, or other regulatory certification.",
                "Parents and guardians should supervise children's use of external websites and any App Store purchases."
            ]
        ),

        // MARK: - Legal & Logic Solvers Disclaimers
        PuzzleLegalSection(
            id: "disclaimer_independent_app",
            title: "Independent App & Third-Party Names",
            category: .disclaimers,
            iconName: "checkmark.seal.fill",
            summary: "Udokus is independently developed by Neutron Binary and is not endorsed by third-party puzzle publishers or websites.",
            details: [
                "Puzzle titles and third-party names are used to identify game formats or link destinations. Trademarks and service marks belong to their respective owners.",
                "Unless a specific relationship is stated, references to a publisher or website do not imply sponsorship, affiliation, or endorsement."
            ]
        ),
        PuzzleLegalSection(
            id: "disclaimer_puzzle_limits",
            title: "Puzzle Content & Solver Limitations",
            category: .disclaimers,
            iconName: "puzzlepiece.fill",
            summary: "Rules, validation, and generation vary by puzzle mode; no universal uniqueness or guess-free-solution guarantee is made.",
            details: [
                "Puzzles are provided for recreation. A validator checks only the rules implemented for that mode and does not prove that every puzzle has exactly one solution.",
                "Some puzzles may require trial and error, contain an error, or differ from the conventions used by another publisher. Hints are suggestions and are not a proof of uniqueness or solvability."
            ]
        ),
        PuzzleLegalSection(
            id: "disclaimer_recreational_use",
            title: "Recreational Use; Not Medical Advice",
            category: .disclaimers,
            iconName: "heart.text.square.fill",
            summary: "Udokus is for entertainment and general recreation, not for medical, diagnostic, or therapeutic use.",
            details: [
                "The app is not a medical device and does not provide medical advice, diagnosis, treatment, or cognitive rehabilitation.",
                "Do not use puzzle results to assess or treat a health condition. Consult a qualified professional for medical concerns."
            ]
        ),

        // MARK: - Accessibility & Quality
        PuzzleLegalSection(
            id: "disclaimer_accessibility",
            title: "Accessibility Features",
            category: .disclaimers,
            iconName: "accessibility",
            summary: "Udokus includes accessibility features in selected screens; support and behavior can vary by puzzle and device.",
            details: [
                "The app provides selected contrast options, VoiceOver descriptions, and enlarged interactive targets; availability differs across game screens.",
                "Use the accessibility settings on your device to adjust text and visual presentation. No ADA or WCAG conformance certification is claimed."
            ]
        ),
        PuzzleLegalSection(
            id: "disclaimer_quality_practices",
            title: "Testing & Quality Practices",
            category: .disclaimers,
            iconName: "checkmark.seal.fill",
            summary: "Automated tests cover selected puzzle rules and app behavior; test coverage varies by feature.",
            details: [
                "Tests check selected validators, generated board properties, and gameplay flows. Passing tests do not guarantee that all content is error-free.",
                "The app's behavior and supported features may change as the software is updated."
            ]
        )
    ]

    public func sections(for category: PuzzleLegalCategory) -> [PuzzleLegalSection] {
        sections.filter { $0.category == category }
    }
}
