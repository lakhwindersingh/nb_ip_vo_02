import Combine
import Foundation

@MainActor
public final class SpatialPracticeProgressStore: ObservableObject {
    @Published public private(set) var highestUnlockedStage: Int

    private let defaults: UserDefaults
    private let key: String

    public init(
        defaults: UserDefaults = .standard,
        key: String = "spatialPacking.practice.highestStage.v1",
        maximumStage: Int = 3,
    ) {
        self.defaults = defaults
        self.key = key
        let saved = defaults.integer(forKey: key)
        self.highestUnlockedStage = min(max(saved == 0 ? 1 : saved, 1), max(maximumStage, 1))
    }

    public func unlock(stage: Int, maximumStage: Int = 3) {
        let capped = min(max(stage, 1), max(maximumStage, 1))
        guard capped > highestUnlockedStage else { return }
        highestUnlockedStage = capped
        defaults.set(capped, forKey: key)
    }

    public func reset() {
        highestUnlockedStage = 1
        defaults.removeObject(forKey: key)
    }
}
