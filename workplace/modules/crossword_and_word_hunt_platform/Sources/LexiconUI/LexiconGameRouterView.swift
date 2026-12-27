import SwiftUI
import LexiconKit

public struct LexiconGameRouterView: View {
    public let entry: LexiconGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    public init(entry: LexiconGameEntry, initialStage: Int = 1, onResult: @escaping (Int, Bool, Int) -> Void) {
        self.entry = entry
        self.initialStage = initialStage
        self.onResult = onResult
    }

    @ViewBuilder
    public var body: some View {
        switch entry.pillar {
        case .crosswordGrids:
            CrosswordSuiteGameView(entry: entry, initialStage: initialStage, onResult: onResult)
        case .wordHunts:
            WordHuntSuiteGameView(entry: entry, initialStage: initialStage, onResult: onResult)
        }
    }
}
