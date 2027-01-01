import Foundation

public enum SpatialPuzzleFamily: String, CaseIterable, Identifiable, Codable, Hashable, Sendable {
    case standardPentominoRectangles
    case dudeneyEightByEightPentominoes
    case oneSidedPentominoes
    case completePolyominoOrdersOneToFive
    case freeHexominoes
    case pentacubeBoxPacking
    case twentyNinePentacubes
    case conwayCubePacking
    case slothouberGraatsma
    case hoffmanPackingCandidate
    case macmahonSquares
    case tangram
    case stomachion
    case dudeneyHaberdasher
    case samLoydFivePieceDissection
    case fourTsDissection
    case greekCrossToSquare

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .standardPentominoRectangles: "Standard Pentomino Rectangles"
        case .dudeneyEightByEightPentominoes: "Dudeney 8×8 Pentomino Board"
        case .oneSidedPentominoes: "One-Sided Pentominoes"
        case .completePolyominoOrdersOneToFive: "Complete Polyomino Orders 1–5"
        case .freeHexominoes: "Free Hexominoes"
        case .pentacubeBoxPacking: "Pentacube Box Packing"
        case .twentyNinePentacubes: "Twenty-Nine Pentacubes"
        case .conwayCubePacking: "Conway Cube Packing"
        case .slothouberGraatsma: "Slothouber–Graatsma"
        case .hoffmanPackingCandidate: "Hoffman Packing Candidate"
        case .macmahonSquares: "MacMahon Squares"
        case .tangram: "Tangram"
        case .stomachion: "Stomachion"
        case .dudeneyHaberdasher: "Dudeney Haberdasher"
        case .samLoydFivePieceDissection: "Sam Loyd Five-Piece Dissection"
        case .fourTsDissection: "Four T’s Dissection"
        case .greekCrossToSquare: "Greek Cross to Square"
        }
    }

    public var categoryAssetName: String {
        switch self {
        case .standardPentominoRectangles, .dudeneyEightByEightPentominoes, .oneSidedPentominoes,
             .completePolyominoOrdersOneToFive, .freeHexominoes:
            "CategoryPolyomino2D"
        case .pentacubeBoxPacking, .twentyNinePentacubes, .conwayCubePacking,
             .slothouberGraatsma, .hoffmanPackingCandidate:
            "CategoryPolycube3D"
        case .macmahonSquares:
            "CategoryMacMahon"
        case .tangram, .stomachion, .dudeneyHaberdasher, .samLoydFivePieceDissection,
             .fourTsDissection, .greekCrossToSquare:
            "CategoryDissections"
        }
    }

    public var categoryTitle: String {
        switch self {
        case .standardPentominoRectangles, .dudeneyEightByEightPentominoes, .oneSidedPentominoes,
             .completePolyominoOrdersOneToFive, .freeHexominoes:
            "2D Packing"
        case .pentacubeBoxPacking, .twentyNinePentacubes, .conwayCubePacking,
             .slothouberGraatsma, .hoffmanPackingCandidate:
            "3D Polycubes"
        case .macmahonSquares:
            "MacMahon"
        case .tangram, .stomachion, .dudeneyHaberdasher, .samLoydFivePieceDissection,
             .fourTsDissection, .greekCrossToSquare:
            "Dissections"
        }
    }
}

public enum PuzzleFamilyAvailability: String, Codable, Hashable, Sendable {
    case researchCandidate
    case geometryQuarantined
    case solverCertified
}

public struct SpatialPuzzleFamilyDefinition: Hashable, Sendable, Identifiable {
    public let family: SpatialPuzzleFamily
    public let availability: PuzzleFamilyAvailability
    public let gateNote: String

    public var id: String { family.id }
    public var displayName: String { family.displayName }
    public var isPlayable: Bool { availability == .solverCertified }

    fileprivate init(
        family: SpatialPuzzleFamily,
        availability: PuzzleFamilyAvailability,
        gateNote: String,
    ) {
        self.family = family
        self.availability = availability
        self.gateNote = gateNote
    }
}

public enum SpatialPuzzleCatalog {
    public static let allFamilies: [SpatialPuzzleFamilyDefinition] = SpatialPuzzleFamily.allCases.map { family in
        switch family {
        case .twentyNinePentacubes:
            SpatialPuzzleFamilyDefinition(
                family: family,
                availability: .geometryQuarantined,
                gateNote: "The 145-cell set cannot fit a 5×5×5 box (125 cells); the revised frame has no verified packing certificate.",
            )
        case .hoffmanPackingCandidate:
            SpatialPuzzleFamilyDefinition(
                family: family,
                availability: .geometryQuarantined,
                gateNote: "The commonly stated side-(A+B+C) cube differs in volume from 27 unequal A×B×C cuboids; no exact-volume frame is verified.",
            )
        case .dudeneyHaberdasher:
            SpatialPuzzleFamilyDefinition(
                family: family,
                availability: .researchCandidate,
                gateNote: "Continuous hinged triangle-to-square motion requires irrational coordinates; deferred until rational/hinge validators are promoted.",
            )
        case .samLoydFivePieceDissection:
            SpatialPuzzleFamilyDefinition(
                family: family,
                availability: .researchCandidate,
                gateNote: "Multi-target irregular dissection requires non-convex polygon support beyond the current convex integer-grid validator.",
            )
        default:
            if SpatialVerifiedCatalog.certifiedFamilies.contains(family) {
                SpatialPuzzleFamilyDefinition(
                    family: family,
                    availability: .solverCertified,
                    gateNote: "Verified certificate bundled and re-checked by SpatialPackingKit at load time.",
                )
            } else {
                SpatialPuzzleFamilyDefinition(
                    family: family,
                    availability: .researchCandidate,
                    gateNote: "No solver-verified puzzle definition is currently included in this family.",
                )
            }
        }
    }

    public static var playableFamilies: [SpatialPuzzleFamilyDefinition] {
        allFamilies.filter(\.isPlayable)
    }
}
