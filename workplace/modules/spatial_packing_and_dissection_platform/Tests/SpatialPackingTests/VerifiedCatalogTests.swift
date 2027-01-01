import Foundation
import SpatialPackingKit
import SpatialPackingUI
import Testing

@Suite("Verified Spatial Catalog, 3D, MacMahon, Dissections, and Campaign")
struct VerifiedCatalogTests {
    @Test("All 17 verified 2D and 3D packing definitions pass certificate replay")
    func allPackingCertificatesVerify() {
        let defs = SpatialVerifiedCatalog.packingDefinitions
        #expect(defs.count == 17)
        for def in defs {
            #expect(def.certificate.verifies(for: def.problem))
            #expect(def.problem.pieces.reduce(0) { $0 + $1.cells.count } == def.problem.board.usableCells.count)
        }
    }

    @Test("One-sided pentomino sets forbid reflection transforms")
    func oneSidedExclusionVerified() {
        let oneSided = SpatialVerifiedCatalog.packingDefinitions.filter { !$0.allowReflection && $0.dimension == .twoD }
        #expect(oneSided.count >= 2)
        for def in oneSided {
            #expect(def.problem.pieces.allSatisfy { $0.orientationPolicy == .oneSided })
            #expect(def.certificate.placements.allSatisfy { $0.orientation.determinant == 1 })
        }
    }

    @Test("Quarantined families remain strictly non-playable")
    func quarantinedFamiliesStayQuarantined() {
        let pent29 = SpatialPuzzleCatalog.allFamilies.first { $0.family == .twentyNinePentacubes }
        let hoffman = SpatialPuzzleCatalog.allFamilies.first { $0.family == .hoffmanPackingCandidate }
        #expect(pent29?.availability == .geometryQuarantined)
        #expect(pent29?.isPlayable == false)
        #expect(hoffman?.availability == .geometryQuarantined)
        #expect(hoffman?.isPlayable == false)
    }

    @Test("All MacMahon puzzles pass edge-matching and uniform border certificates")
    func macMahonCatalogVerifies() throws {
        let defs = SpatialVerifiedCatalog.macMahonDefinitions
        #expect(defs.count >= 2)
        for def in defs {
            let replayed = try MacMahonValidator.validate(
                rows: def.rows,
                columns: def.columns,
                tiles: def.solvedTiles,
                uniformBorderColor: def.borderColor,
            )
            #expect(replayed.digest == def.certificate.digest)
        }
    }

    @Test("All integer-grid convex dissections pass exact doubled-area and SAT overlap checks")
    func dissectionCatalogVerifies() throws {
        let defs = SpatialVerifiedCatalog.dissectionDefinitions
        #expect(defs.count == 4)
        for def in defs {
            let replayed = try PolygonDissectionValidator.validate(
                target: def.target,
                pieces: def.solvedPieces,
            )
            #expect(replayed.certificateDigest == def.certificate.certificateDigest)
        }
    }

    @Test("Progressive campaign exposes 100 solver-certified stages")
    func campaignHas100CertifiedStages() {
        let stages = SpatialTrainingCatalog.verifiedCampaignLevels()
        #expect(stages.count == 100)
        #expect(stages.allSatisfy { $0.startCertificate.verifies(for: $0.problem) })
    }

    @MainActor
    @Test("Certificate-backed hint solves Slothouber-Graatsma 3D and Pentomino 6x10 instantaneously")
    func instantCertificateHints() async throws {
        for id in ["slothouber_graatsma_3x3x3", "pentomino_6x10"] {
            let def = try #require(SpatialVerifiedCatalog.packingDefinitions.first { $0.id == id })
            let level = SpatialTrainingLevel(definition: def, stage: 0, preplacedCount: 0)
            let session = try PackingGameSession(level: level)
            let gotHint = await session.requestHint()
            #expect(gotHint)
            #expect(session.suggestedPlacement != nil)
            #expect(session.hintsRemaining == PackingGameSession.maxHints - 1)
        }
    }
}
