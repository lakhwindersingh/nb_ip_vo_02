import Foundation
import SiriFoundationKit

public struct DailyPlayQuotaManager: Sendable {
    public static let maxDailyFreePlaysPerGame = 3

    private var dailyCounts: [String: [Date: Int]] = [:]

    public init() {}

    public func playsToday(for puzzleID: String, on day: Date = Date(), calendar: Calendar = .current) -> Int {
        let normalized = calendar.startOfDay(for: day)
        return dailyCounts[puzzleID]?[normalized] ?? 0
    }

    public func remainingPlays(
        for entry: PuzzleEntry,
        entitlement: EntitlementTier,
        on day: Date = Date(),
        calendar: Calendar = .current
    ) -> Int? {
        if entitlement == .pro { return nil } // Unlimited
        if entry.tier == .paid { return 0 }
        return max(0, Self.maxDailyFreePlaysPerGame - playsToday(for: entry.id, on: day, calendar: calendar))
    }

    public func canPlay(
        entry: PuzzleEntry,
        entitlement: EntitlementTier,
        on day: Date = Date(),
        calendar: Calendar = .current
    ) -> Bool {
        if entitlement == .pro { return true }
        if entry.tier == .paid { return false }
        return playsToday(for: entry.id, on: day, calendar: calendar) < Self.maxDailyFreePlaysPerGame
    }

    @discardableResult
    public mutating func recordPlay(
        for entry: PuzzleEntry,
        entitlement: EntitlementTier,
        on day: Date = Date(),
        calendar: Calendar = .current
    ) -> Bool {
        guard canPlay(entry: entry, entitlement: entitlement, on: day, calendar: calendar) else {
            return false
        }
        let normalized = calendar.startOfDay(for: day)
        dailyCounts[entry.id, default: [:]][normalized, default: 0] += 1
        return true
    }
}

public struct PortalInfo: Sendable, Identifiable {
    public let id: String
    public let name: String
    public let url: URL
    public let supportedPuzzles: [String]
    public let features: [String]
}

public enum PortalDirectory {
    public static let all: [PortalInfo] = [
        PortalInfo(id: "conceptis_puzzles", name: "Conceptis Puzzles", url: URL(string: "https://www.conceptispuzzles.com/")!, supportedPuzzles: ["nonograms", "hashi", "slitherlink", "kakuro", "nurikabe", "samurai_sudoku"], features: ["interactive_web", "no_guessing_verified", "mobile_apps"]),
        PortalInfo(id: "puzzlemix", name: "PuzzleMix", url: URL(string: "https://www.puzzlemix.com/")!, supportedPuzzles: ["futoshiki", "kenken", "sudoku_x", "skyscrapers", "jigsaw_sudoku"], features: ["pencilmarks", "undo", "browser_play"]),
        PortalInfo(id: "mind_games", name: "Mind Games", url: URL(string: "https://www.mindgames.com/")!, supportedPuzzles: ["killer_sudoku", "sudoku_x", "nonograms"], features: ["free_daily", "browser_play"]),
        PortalInfo(id: "nyt_games", name: "The New York Times Games", url: URL(string: "https://www.nytimes.com/games")!, supportedPuzzles: ["nyt_pips"], features: ["daily_routine", "mobile_app"]),
        PortalInfo(id: "clues_by_sam", name: "Clues by Sam", url: URL(string: "https://cluesbysam.com/")!, supportedPuzzles: ["clues_by_sam"], features: ["daily_routine", "browser_play"]),
    ]

    public static func portals(for puzzleID: String) -> [PortalInfo] {
        all.filter { $0.supportedPuzzles.contains(puzzleID) }
    }
}

public struct RoutineReminderPayload: Sendable {
    public let title: String
    public let durationMinutes: Int
    public let iosTarget: String
    public let liveWidget: String
}

public actor RoutineTracker {
    private var completions: [String: Set<Date>] = [:]

    public init() {}

    public func logCompletion(puzzleID: String, on day: Date, calendar: Calendar = .current) -> Int {
        let normalized = calendar.startOfDay(for: day)
        completions[puzzleID, default: []].insert(normalized)
        return currentStreak(puzzleID: puzzleID, referenceDate: normalized, calendar: calendar)
    }

    public func currentStreak(puzzleID: String, referenceDate: Date, calendar: Calendar = .current) -> Int {
        let dates = completions[puzzleID] ?? []
        var streak = 0
        var cursor = calendar.startOfDay(for: referenceDate)
        while dates.contains(cursor) {
            streak += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = prev
        }
        return streak
    }

    public nonisolated func buildEventKitPayload(puzzleID: String, minutes: Int = 5) -> RoutineReminderPayload {
        RoutineReminderPayload(
            title: "Daily Logic Break: \(puzzleID)",
            durationMinutes: minutes,
            iosTarget: "EventKit+Reminders",
            liveWidget: "LiveActivity"
        )
    }
}
