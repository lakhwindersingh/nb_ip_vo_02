import SwiftUI
import LexiconKit

public struct LexiconGameRouterView: View {
    public let entry: LexiconGameEntry
    public let initialStage: Int
    public let difficulty: LexiconDifficultyLevel
    public let topic: LexiconTopicPack
    public let onResult: (Int, Bool, Int) -> Void

    public init(
        entry: LexiconGameEntry,
        initialStage: Int = 1,
        difficulty: LexiconDifficultyLevel = .intermediate,
        topic: LexiconTopicPack = .all,
        onResult: @escaping (Int, Bool, Int) -> Void
    ) {
        self.entry = entry
        self.initialStage = initialStage
        self.difficulty = difficulty
        self.topic = topic
        self.onResult = onResult
    }

    @ViewBuilder
    public var body: some View {
        switch entry.pillar {
        case .crosswordGrids:
            if CognitiveCrosswordVariant(rawValue: entry.id) != nil {
                CognitiveCrosswordSuiteGameView(entry: entry, initialStage: initialStage, difficulty: difficulty, onResult: onResult)
            } else {
                CrosswordSuiteGameView(entry: entry, initialStage: initialStage, difficulty: difficulty, topic: topic, onResult: onResult)
            }
        case .wordHunts:
            WordHuntSuiteGameView(entry: entry, initialStage: initialStage, difficulty: difficulty, topic: topic, onResult: onResult)
        case .familyWorkshop:
            FamilyWorkshopSuiteGameView(entry: entry, initialStage: initialStage, difficulty: difficulty, topic: topic, onResult: onResult)
        }
    }
}
