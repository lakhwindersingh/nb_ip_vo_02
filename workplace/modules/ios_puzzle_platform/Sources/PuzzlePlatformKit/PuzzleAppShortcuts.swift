#if canImport(AppIntents)
import AppIntents
import Foundation
import SiriFoundationKit

@available(iOS 16.0, macOS 13.0, *)
public enum PendingPuzzleIntentRoute {
    public static let defaultsKey = "pendingPuzzleIntentID"

    public static func store(_ entry: PuzzleEntry, defaults: UserDefaults = .standard) {
        defaults.set(entry.id, forKey: defaultsKey)
    }

    public static func consume(defaults: UserDefaults = .standard) -> PuzzleEntry? {
        defer { defaults.removeObject(forKey: defaultsKey) }
        guard let puzzleID = defaults.string(forKey: defaultsKey) else { return nil }
        return PuzzleCatalog.shared.entry(for: puzzleID)
    }
}

@available(iOS 16.0, macOS 13.0, *)
public struct OpenLogicPuzzleIntent: AppIntent {
    public static let title: LocalizedStringResource = "Open a logic puzzle"
    public static let description = IntentDescription("Open a puzzle from the Udokus catalog.")
    public static let openAppWhenRun = true

    @Parameter(title: "Puzzle")
    public var puzzle: PuzzleEntry

    public init() {}

    public func perform() async throws -> some IntentResult & ProvidesDialog {
        let start = DispatchTime.now().uptimeNanoseconds
        PendingPuzzleIntentRoute.store(puzzle)
        let elapsed = DispatchTime.now().uptimeNanoseconds - start
        await IntentDispatchMetrics.shared.record(
            intent: .openPuzzle,
            durationMilliseconds: Int(elapsed / 1_000_000)
        )
        return .result(dialog: "Opening \(puzzle.name) in Udokus.")
    }
}

#endif
