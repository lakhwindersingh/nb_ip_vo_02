import AppIntents
import Foundation
import SpatialPackingUI

public struct SpatialPracticeStageEntity: AppEntity, Hashable, Sendable {
    public static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Practice Stage")
    public static let defaultQuery = SpatialPracticeStageQuery()

    public let stage: Int
    public var id: String { "stage-\(stage)" }

    public var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: "Stage \(stage)",
            subtitle: "Solver-verified domino practice",
        )
    }

    public init(stage: Int) {
        self.stage = stage
    }
}

public struct SpatialPracticeStageQuery: EntityQuery, Sendable {
    public init() {}

    public func entities(for identifiers: [String]) async throws -> [SpatialPracticeStageEntity] {
        let requested = Set(identifiers)
        return (1...SpatialPracticeRoute.maximumStage)
            .map(SpatialPracticeStageEntity.init(stage:))
            .filter { requested.contains($0.id) }
    }

    public func suggestedEntities() async throws -> [SpatialPracticeStageEntity] {
        (1...SpatialPracticeRoute.maximumStage).map(SpatialPracticeStageEntity.init(stage:))
    }
}

public struct OpenSpatialPracticeStageIntent: AppIntent {
    public static let title: LocalizedStringResource = "Open Spatial Practice"
    public static let description = IntentDescription("Open a solver-verified packing practice stage.")
    public static let openAppWhenRun = false
    public static var parameterSummary: some ParameterSummary {
        Summary("Open \(\.$stage)")
    }

    @Parameter(title: "Practice Stage")
    public var stage: SpatialPracticeStageEntity

    public init() {}

    public init(stage: SpatialPracticeStageEntity) {
        self.stage = stage
    }

    public func perform() async throws -> some IntentResult {
        guard let url = SpatialPracticeRoute.url(for: stage.stage) else {
            throw SpatialPracticeIntentError.invalidStage
        }
        return .result(opensIntent: OpenURLIntent(url))
    }
}

public struct SpatialPackingShortcuts: AppShortcutsProvider {
    public static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: OpenSpatialPracticeStageIntent(),
            phrases: [
                "Open a verified packing practice in \(.applicationName)",
                "Start a domino practice in \(.applicationName)",
            ],
            shortTitle: "Open Practice",
            systemImageName: "square.grid.2x2",
        )
    }
}

private enum SpatialPracticeIntentError: LocalizedError {
    case invalidStage

    var errorDescription: String? {
        "That solver-verified practice stage is not available."
    }
}
