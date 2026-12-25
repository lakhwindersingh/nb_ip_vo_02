#if canImport(AppIntents)
import AppIntents
import Foundation

@available(iOS 16.0, macOS 13.0, *)
public enum PuzzleVibeAppEnum: String, AppEnum, Sendable {
    case pureMathSums = "pure_math_sums"
    case visualShading = "visual_shading"
    case loopDrawing = "loop_drawing"
    case tabletop = "tabletop"
    case spatialVariants = "spatial_variants"

    public static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Puzzle Vibe")
    public static let caseDisplayRepresentations: [PuzzleVibeAppEnum: DisplayRepresentation] = [
        .pureMathSums: "Pure Math Sums",
        .visualShading: "Visual Shading",
        .loopDrawing: "Loop Drawing",
        .tabletop: "Tabletop",
        .spatialVariants: "Spatial Variants",
    ]
}

@available(iOS 16.0, macOS 13.0, *)
public enum GridPaceAppEnum: String, AppEnum, Sendable {
    case quick5MinDaily = "quick_5min_daily"
    case medium15Min = "medium_15min"
    case deepMultiStep = "deep_multi_step"

    public static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Grid Size & Pace")
    public static let caseDisplayRepresentations: [GridPaceAppEnum: DisplayRepresentation] = [
        .quick5MinDaily: "Quick 5-Min Daily",
        .medium15Min: "Medium 15-Min",
        .deepMultiStep: "Deep Multi-Step",
    ]
}

@available(iOS 16.0, macOS 13.0, *)
public enum PlayFormatAppEnum: String, AppEnum, Sendable {
    case browser = "browser"
    case mobileApp = "mobile_app"
    case physical = "physical"

    public static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Format")
    public static let caseDisplayRepresentations: [PlayFormatAppEnum: DisplayRepresentation] = [
        .browser: "Browser",
        .mobileApp: "Mobile App",
        .physical: "Physical",
    ]
}

@available(iOS 16.0, macOS 13.0, *)
public struct PuzzleAppEntity: AppEntity, Sendable {
    public static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Logic Puzzle")
    public static let defaultQuery = PuzzleEntityQuery()

    public var id: String
    public var name: String
    public var summary: String

    public var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", subtitle: "\(summary)")
    }

    public init(id: String, name: String, summary: String) {
        self.id = id
        self.name = name
        self.summary = summary
    }
}

@available(iOS 16.0, macOS 13.0, *)
public struct PuzzleEntityQuery: EntityQuery, Sendable {
    public init() {}

    public func entities(for identifiers: [String]) async throws -> [PuzzleAppEntity] {
        identifiers.map { PuzzleAppEntity(id: $0, name: $0.capitalized, summary: "No-guessing logic puzzle") }
    }

    public func suggestedEntities() async throws -> [PuzzleAppEntity] {
        [
            PuzzleAppEntity(id: "killer_sudoku", name: "Killer Sudoku", summary: "Sudoku + sum cages"),
            PuzzleAppEntity(id: "kakuro", name: "Kakuro", summary: "Crossword with numbers"),
            PuzzleAppEntity(id: "nonograms", name: "Nonograms (Picross)", summary: "Run-length pixel art"),
            PuzzleAppEntity(id: "slitherlink", name: "Slitherlink", summary: "Single non-crossing loop"),
        ]
    }
}
#endif
