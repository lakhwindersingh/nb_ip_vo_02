import Foundation

public enum SpatialPackingNoticeCategory: String, CaseIterable, Identifiable, Sendable {
    case privacy = "Privacy & Data"
    case disclaimers = "Disclaimers & Accessibility"

    public var id: String { rawValue }
}

public struct SpatialPackingNoticeSection: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let category: SpatialPackingNoticeCategory
    public let summary: String
    public let details: [String]
}

public struct SpatialPackingLegalRegistry: Sendable {
    public static let shared = SpatialPackingLegalRegistry()

    public var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown"
    }

    public let effectiveDate = "January 2027"

    public let sections: [SpatialPackingNoticeSection] = [
        SpatialPackingNoticeSection(
            id: "privacy_local_progress",
            title: "Local Progress",
            category: .privacy,
            summary: "The highest unlocked practice stage is stored in local app preferences.",
            details: [
                "The current build does not provide an online account, cloud progress sync, or developer-operated gameplay server.",
                "Removing the app may remove local progress, subject to iOS storage and backup behavior."
            ],
        ),
        SpatialPackingNoticeSection(
            id: "privacy_shortcuts",
            title: "App Shortcuts",
            category: .privacy,
            summary: "The App Shortcut routes one practice-stage identifier through the app's local URL scheme.",
            details: [
                "The shortcut does not include puzzle progress or personal content; the app revalidates the requested stage and its solver certificate.",
                "This build does not request camera, microphone, contacts, or location access. Apple system diagnostics and Shortcuts behavior are governed by iOS settings and Apple terms."
            ],
        ),
        SpatialPackingNoticeSection(
            id: "privacy_purchases",
            title: "Purchases and External Services",
            category: .privacy,
            summary: "No purchase products or developer-operated network service are offered in this build.",
            details: [
                "The app does not receive payment-card details because no purchase flow is presented.",
                "Platform diagnostics are governed by Apple settings and terms."
            ],
        ),
        SpatialPackingNoticeSection(
            id: "disclaimer_geometry",
            title: "Puzzle Geometry and Solver Limits",
            category: .disclaimers,
            summary: "All playable boards (17 2D/3D packings, 2 MacMahon puzzles, 4 convex dissections, and 100 campaign stages) carry verified solver certificates.",
            details: [
                "Of the 17 named families, 13 are solver-certified and playable; 2 remain geometry-quarantined and 2 are deferred pending continuous/non-convex geometry validators.",
                "Twenty-nine five-cubes occupy 145 cells and cannot fit in a 5×5×5 box of 125 cells. A revised frame remains unavailable until its exact mask and certificate are verified.",
                "Solver certificates verify coverage and legality; they do not prove historical authenticity or uniqueness of every puzzle."
            ],
        ),
        SpatialPackingNoticeSection(
            id: "disclaimer_accessibility",
            title: "Accessibility and Recreational Use",
            category: .disclaimers,
            summary: "The practice board includes VoiceOver labels, coordinate placement alternatives, and large hit targets.",
            details: [
                "Behavior varies with device settings and content size. No ADA, Section 508, WCAG, or regulatory certification is claimed.",
                "The app is for recreation, is not medical advice or therapy, and does not provide financial or professional guidance."
            ],
        ),
    ]

    public func sections(for category: SpatialPackingNoticeCategory) -> [SpatialPackingNoticeSection] {
        sections.filter { $0.category == category }
    }
}
