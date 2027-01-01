import Foundation
import SpatialPackingKit

public struct SpatialMatchRecord: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public let puzzleID: String
    public let puzzleTitle: String
    public let difficulty: SpatialDifficulty
    public let won: Bool
    public let elapsedSeconds: Int
    public let playedAt: Date

    public init(
        id: UUID = UUID(),
        puzzleID: String,
        puzzleTitle: String,
        difficulty: SpatialDifficulty,
        won: Bool,
        elapsedSeconds: Int,
        playedAt: Date = Date(),
    ) {
        self.id = id
        self.puzzleID = puzzleID
        self.puzzleTitle = puzzleTitle
        self.difficulty = difficulty
        self.won = won
        self.elapsedSeconds = elapsedSeconds
        self.playedAt = playedAt
    }
}

@MainActor
public final class SpatialPracticeProgressStore: ObservableObject {
    @Published public private(set) var highestUnlockedStage: Int
    @Published public private(set) var history: [SpatialMatchRecord]
    @Published public var hapticsEnabled: Bool {
        didSet { defaults.set(hapticsEnabled, forKey: Self.hapticsKey) }
    }

    private let defaults: UserDefaults
    private let key: String
    private let maximumStage: Int
    private static let defaultKey = "spatial_packing_highest_unlocked_stage"
    private static let historyKey = "spatial_packing_match_history_v1"
    private static let hapticsKey = "spatial_packing_haptics_enabled"

    public init(
        defaults: UserDefaults = .standard,
        key: String = "spatial_packing_highest_unlocked_stage",
        maximumStage: Int = 100,
    ) {
        self.defaults = defaults
        self.key = key
        self.maximumStage = max(1, maximumStage)
        let stored = defaults.integer(forKey: key)
        highestUnlockedStage = min(max(1, stored), self.maximumStage)
        if defaults.object(forKey: Self.hapticsKey) == nil {
            hapticsEnabled = true
        } else {
            hapticsEnabled = defaults.bool(forKey: Self.hapticsKey)
        }
        if let data = defaults.data(forKey: Self.historyKey),
           let decoded = try? JSONDecoder().decode([SpatialMatchRecord].self, from: data) {
            history = decoded
        } else {
            history = []
        }
    }

    public var totalWins: Int { history.filter(\.won).count }
    public var totalLosses: Int { history.filter { !$0.won }.count }
    public var summaryRatio: String { "W:\(totalWins) L:\(totalLosses)" }

    public func unlock(stage: Int, maximumStage overrideMax: Int? = nil) {
        let cap = max(1, overrideMax ?? maximumStage)
        let clamped = min(max(stage, 1), cap)
        guard clamped > highestUnlockedStage else { return }
        highestUnlockedStage = clamped
        defaults.set(clamped, forKey: key)
    }

    public func recordOutcome(
        puzzleID: String,
        title: String,
        difficulty: SpatialDifficulty,
        won: Bool,
        elapsedSeconds: Int,
    ) {
        let record = SpatialMatchRecord(
            puzzleID: puzzleID,
            puzzleTitle: title,
            difficulty: difficulty,
            won: won,
            elapsedSeconds: max(0, elapsedSeconds),
        )
        history.insert(record, at: 0)
        if history.count > 200 {
            history = Array(history.prefix(200))
        }
        if let data = try? JSONEncoder().encode(history) {
            defaults.set(data, forKey: Self.historyKey)
        }
    }

    public func solvedCount(for puzzleID: String) -> Int {
        history.filter { $0.puzzleID == puzzleID && $0.won }.count
    }

    public func reset() {
        highestUnlockedStage = 1
        history = []
        defaults.set(1, forKey: key)
        defaults.removeObject(forKey: Self.historyKey)
    }
}
