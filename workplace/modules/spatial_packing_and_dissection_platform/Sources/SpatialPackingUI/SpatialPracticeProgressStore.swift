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
    @Published public private(set) var highestUnlockedStages: [SpatialDifficulty: Int]
    @Published public private(set) var history: [SpatialMatchRecord]
    @Published public var hapticsEnabled: Bool {
        didSet { defaults.set(hapticsEnabled, forKey: Self.hapticsKey) }
    }

    private let defaults: UserDefaults
    private let key: String
    private let maximumStage: Int
    private static let historyKey = "spatial_packing_match_history_v1"
    private static let hapticsKey = "spatial_packing_haptics_enabled"

    public var highestUnlockedStage: Int { highestUnlockedStages[.beginner, default: 1] }

    public init(
        defaults: UserDefaults = .standard,
        key: String = "spatial_packing_highest_unlocked_stage",
        maximumStage: Int = 100,
    ) {
        self.defaults = defaults
        self.key = key
        self.maximumStage = max(1, maximumStage)
        var storedStages: [SpatialDifficulty: Int] = [:]
        let hasTrackProgress = SpatialDifficulty.allCases.contains {
            defaults.object(forKey: Self.trackKey(for: $0, baseKey: key)) != nil
        }
        let legacyProgress = hasTrackProgress ? 0 : max(0, defaults.integer(forKey: key))
        for difficulty in SpatialDifficulty.allCases {
            let range = Self.boundedStageRange(for: difficulty, maximumStage: self.maximumStage)
            let saved = defaults.integer(forKey: Self.trackKey(for: difficulty, baseKey: key))
            let legacyTrack = legacyProgress >= range.lowerBound ? min(legacyProgress, range.upperBound) : range.lowerBound
            let startingValue = saved > 0 ? saved : legacyTrack
            storedStages[difficulty] = min(max(startingValue, range.lowerBound), range.upperBound)
        }
        highestUnlockedStages = storedStages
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

    public func stageRange(for difficulty: SpatialDifficulty) -> ClosedRange<Int> {
        boundedStageRange(for: difficulty)
    }

    public func isUnlocked(stage: Int, difficulty: SpatialDifficulty) -> Bool {
        let range = boundedStageRange(for: difficulty)
        return range.contains(stage) && stage <= highestUnlockedStages[difficulty, default: range.lowerBound]
    }

    public func unlock(stage: Int, difficulty: SpatialDifficulty, maximumStage overrideMax: Int? = nil) {
        let range = boundedStageRange(for: difficulty)
        let cap = min(range.upperBound, max(range.lowerBound, overrideMax ?? maximumStage))
        let clamped = min(max(stage, range.lowerBound), cap)
        guard clamped > highestUnlockedStages[difficulty, default: range.lowerBound] else { return }
        highestUnlockedStages[difficulty] = clamped
        defaults.set(clamped, forKey: trackKey(for: difficulty))
        if difficulty == .beginner {
            defaults.set(clamped, forKey: key)
        }
    }

    public func unlock(stage: Int, maximumStage overrideMax: Int? = nil) {
        unlock(stage: stage, difficulty: .beginner, maximumStage: overrideMax)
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
        for difficulty in SpatialDifficulty.allCases {
            let range = boundedStageRange(for: difficulty)
            highestUnlockedStages[difficulty] = range.lowerBound
            defaults.removeObject(forKey: trackKey(for: difficulty))
        }
        history = []
        defaults.removeObject(forKey: key)
        defaults.removeObject(forKey: Self.historyKey)
    }

    private func trackKey(for difficulty: SpatialDifficulty) -> String {
        Self.trackKey(for: difficulty, baseKey: key)
    }

    private func boundedStageRange(for difficulty: SpatialDifficulty) -> ClosedRange<Int> {
        Self.boundedStageRange(for: difficulty, maximumStage: maximumStage)
    }

    private static func trackKey(for difficulty: SpatialDifficulty, baseKey: String) -> String {
        "\(baseKey)_\(difficulty.rawValue)"
    }

    private static func boundedStageRange(for difficulty: SpatialDifficulty, maximumStage: Int) -> ClosedRange<Int> {
        let range: ClosedRange<Int>
        switch difficulty {
        case .beginner: range = 1...30
        case .intermediate: range = 31...68
        case .expert: range = 69...100
        }
        let upper = min(range.upperBound, maximumStage)
        let lower = min(range.lowerBound, upper)
        return lower...upper
    }
}
