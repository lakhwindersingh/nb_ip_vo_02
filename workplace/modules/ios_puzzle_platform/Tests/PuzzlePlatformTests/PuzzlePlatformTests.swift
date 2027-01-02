import Foundation
import CryptoKit
import CoreGraphics
import CoreText
import ImageIO
import Testing
import UniformTypeIdentifiers
@testable import PuzzlePlatformKit
@testable import PuzzlePlatformUI
@testable import SiriFoundationKit

private func makeStandard9x9() -> [[Int]] {
    [
        [1, 2, 3, 4, 5, 6, 7, 8, 9],
        [4, 5, 6, 7, 8, 9, 1, 2, 3],
        [7, 8, 9, 1, 2, 3, 4, 5, 6],
        [2, 3, 4, 5, 6, 7, 8, 9, 1],
        [5, 6, 7, 8, 9, 1, 2, 3, 4],
        [8, 9, 1, 2, 3, 4, 5, 6, 7],
        [3, 4, 5, 6, 7, 8, 9, 1, 2],
        [6, 7, 8, 9, 1, 2, 3, 4, 5],
        [9, 1, 2, 3, 4, 5, 6, 7, 8],
    ]
}

private func makeOCRFixture(width: Int = 900, height: Int = 180, text: String = "private@example.com") throws -> Data {
    guard let context = CGContext(
        data: nil,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
    ) else {
        throw SharedPuzzleContextError.invalidImage
    }
    context.setFillColor(CGColor(gray: 1, alpha: 1))
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    let font = CTFontCreateWithName("Helvetica" as CFString, 48, nil)
    let attributes: [NSAttributedString.Key: Any] = [
        NSAttributedString.Key(kCTFontAttributeName as String): font,
        NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor(gray: 0, alpha: 1),
    ]
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attributes))
    context.textPosition = CGPoint(x: 36, y: 62)
    CTLineDraw(line, context)
    guard let image = context.makeImage() else { throw SharedPuzzleContextError.invalidImage }

    let encoded = NSMutableData()
    guard let destination = CGImageDestinationCreateWithData(encoded, UTType.png.identifier as CFString, 1, nil) else {
        throw SharedPuzzleContextError.invalidImage
    }
    CGImageDestinationAddImage(destination, image, nil)
    guard CGImageDestinationFinalize(destination) else { throw SharedPuzzleContextError.invalidImage }
    return encoded as Data
}

@Test func catalogAndRulesCoverage() {
    let catalog = PuzzleCatalog()
    #expect(catalog.entries.count >= 17)
    for entry in catalog.entries {
        let rules = catalog.rules(for: entry.id)
        #expect(rules != nil)
        #expect(!(rules?.winConditions.isEmpty ?? true))
        #expect(!(rules?.heuristics.isEmpty ?? true))
    }
}

@Test func numberGridAccessibilityDescribesCellCoordinatesAndMeaning() {
    #expect(NumberGridCellAccessibility.label(
        row: 0,
        column: 1,
        value: 7,
        isGiven: true,
        isSelected: true,
        puzzleID: "classic_sudoku"
    ) == "Row 1, column 2, given number 7, selected")
    #expect(NumberGridCellAccessibility.label(
        row: 2,
        column: 3,
        value: 0,
        isGiven: false,
        isSelected: false,
        puzzleID: "classic_sudoku"
    ) == "Row 3, column 4, empty")
    #expect(NumberGridCellAccessibility.label(
        row: 0,
        column: 0,
        value: 1,
        isGiven: false,
        isSelected: false,
        puzzleID: "clues_by_sam"
    ).contains("entered Innocent"))
    #expect(NumberGridCellAccessibility.label(
        row: 4,
        column: 7,
        value: 0,
        isGiven: false,
        isSelected: true,
        puzzleID: "samurai_sudoku",
        context: "Center grid"
    ) == "Center grid, Row 5, column 8, empty, selected")
    #expect(NumberGridCellAccessibility.hint(isGiven: true) == "This given clue cannot be changed.")
}

@Test func preferenceRecommenderNarrowing() {
    let recommender = PreferenceRecommender()
    let mathQuick = recommender.recommend(
        PreferenceQuery(vibe: .pureMathSums, pace: .quick5MinDaily, format: .browser),
        strict: true
    )
    let ids = Set(mathQuick.map(\.puzzle.id))
    #expect(Set(["kakuro", "kenken", "futoshiki", "skyscrapers", "nyt_pips"]).isSubset(of: ids))

    let tabletop = recommender.recommend(PreferenceQuery(vibe: .tabletop, format: .physical), strict: true)
    #expect(Set(tabletop.map(\.puzzle.id)) == Set(["colorku", "tiwanaku"]))
}

@Test func numberGridValidators() {
    let latin = [
        [1, 2, 3, 4],
        [3, 4, 1, 2],
        [2, 1, 4, 3],
        [4, 3, 2, 1],
    ]
    #expect(NumberGridValidators.validateLatinSquare(latin).valid)
    #expect(!NumberGridValidators.validateLatinSquare([[1, 2], [2]]).valid)

    let base = makeStandard9x9()
    let cages = [(3, [GridCoord(0, 0), GridCoord(0, 1)]), (42, (2..<9).map { GridCoord(0, $0) })]
    #expect(NumberGridValidators.validateKillerSudoku(grid: base, cages: cages).valid)
    #expect(!NumberGridValidators.validateKillerSudoku(grid: base, cages: [(99, [GridCoord(0, 0), GridCoord(0, 1)])]).valid)
    #expect(!NumberGridValidators.validateKillerSudoku(grid: base, cages: [(3, [GridCoord(-1, 0)])]).valid)

    #expect(NumberGridValidators.validateKakuro(runs: [(3, [1, 2]), (24, [7, 8, 9])]).valid)
    #expect(!NumberGridValidators.validateKakuro(runs: [(4, [2, 2])]).valid)

    let kenkenCages = [
        (3, "+", [GridCoord(0, 0), GridCoord(0, 1)]),
        (1, "-", [GridCoord(0, 2), GridCoord(0, 3)]),
        (2, "/", [GridCoord(1, 2), GridCoord(1, 3)]),
        (4, "=", [GridCoord(1, 1)]),
    ]
    #expect(NumberGridValidators.validateKenKen(grid: latin, cages: kenkenCages).valid)
    #expect(!NumberGridValidators.validateKenKen(grid: latin, cages: [(1, "+", [GridCoord(4, 0)])]).valid)

    #expect(NumberGridValidators.validateFutoshiki(grid: latin, inequalities: [(GridCoord(0, 0), "<", GridCoord(0, 1))]).valid)
    #expect(!NumberGridValidators.validateFutoshiki(grid: latin, inequalities: [(GridCoord(0, 0), ">", GridCoord(0, 1))]).valid)
    #expect(!NumberGridValidators.validateFutoshiki(grid: latin, inequalities: [(GridCoord(-1, 0), "<", GridCoord(0, 1))]).valid)

    #expect(NumberGridValidators.validateSkyscrapers(grid: latin, top: [3, 2, 2, 1], bottom: [1, 2, 2, 3], left: [4, 2, 2, 1], right: [1, 2, 2, 4]).valid)
    #expect(!NumberGridValidators.validateSkyscrapers(grid: latin, top: [nil], bottom: [nil], left: [nil], right: [nil]).valid)
}

@Test func visualLoopAndSudokuVariantValidators() {
    let nonogram = [[1, 1, 0], [0, 1, 1], [0, 0, 0]]
    #expect(VisualLoopValidators.validateNonogram(grid: nonogram, rowClues: [[2], [2], [0]], colClues: [[1], [2], [1]]).valid)

    let loopEdges = [
        GridEdge(GridCoord(0, 0), GridCoord(0, 1)),
        GridEdge(GridCoord(0, 1), GridCoord(1, 1)),
        GridEdge(GridCoord(1, 1), GridCoord(1, 0)),
        GridEdge(GridCoord(1, 0), GridCoord(0, 0)),
    ]
    #expect(VisualLoopValidators.validateSlitherlink(cellClues: [:], edges: loopEdges).valid)
    #expect(!VisualLoopValidators.validateSlitherlink(cellClues: [GridCoord(0, 0): 4], edges: loopEdges).valid)
    #expect(!VisualLoopValidators.validateSlitherlink(cellClues: [GridCoord(-1, 0): 2], edges: loopEdges).valid)
    #expect(!VisualLoopValidators.validateSlitherlink(cellClues: [GridCoord(Int.max, 0): 0], edges: loopEdges).valid)
    #expect(!VisualLoopValidators.validateNonogram(grid: [[1, 0], [1]], rowClues: [[1], [1]], colClues: [[2], [0]]).valid)

    let nurikabe = [[0, 1, 0], [1, 1, 1], [0, 1, 0]]
    #expect(VisualLoopValidators.validateNurikabe(shaded: nurikabe, clues: [GridCoord(0, 0): 1, GridCoord(0, 2): 1, GridCoord(2, 0): 1, GridCoord(2, 2): 1]).valid)
    // Verify Nurikabe rejects shading a clue cell
    let badNurikabe = [[1, 1, 0], [1, 1, 1], [0, 1, 0]]
    #expect(!VisualLoopValidators.validateNurikabe(shaded: badNurikabe, clues: [GridCoord(0, 0): 1, GridCoord(0, 2): 1, GridCoord(2, 0): 1, GridCoord(2, 2): 1]).valid)
    #expect(!VisualLoopValidators.validateNurikabe(shaded: nurikabe, clues: [GridCoord(3, 0): 1]).valid)

    let islands = [GridCoord(0, 0): 2, GridCoord(0, 2): 3, GridCoord(2, 2): 1]
    let bridges = [(GridCoord(0, 0), GridCoord(0, 2), 2), (GridCoord(0, 2), GridCoord(2, 2), 1)]
    #expect(VisualLoopValidators.validateHashi(islands: islands, bridges: bridges).valid)

    let base = makeStandard9x9()
    let regions = stride(from: 0, to: 9, by: 3).flatMap { br in
        stride(from: 0, to: 9, by: 3).map { bc in
            (br..<(br + 3)).flatMap { r in (bc..<(bc + 3)).map { c in GridCoord(r, c) } }
        }
    }
    #expect(SudokuVariantValidators.validateJigsawSudoku(grid: base, regions: regions).valid)
    #expect(!SudokuVariantValidators.validateSudokuX(base).valid)
    #expect(!SudokuVariantValidators.validateSudokuX([[1], [2]]).valid)
    #expect(!SudokuVariantValidators.validateSamuraiSudoku(["tl": base, "tr": base, "center": base, "bl": base, "br": base]).valid)
}

@Test func tutorialCoachVoiceAndOCR() async {
    let coach = TutorialCoach()
    #expect(coach.explainRules(for: "killer_sudoku").contains("Rule of 45"))
    #expect(coach.walkthrough(for: "kenken").count == 2)

    let partial = [
        [1, 2, 3, 0],
        [3, 4, 1, 2],
        [2, 1, 4, 3],
        [4, 3, 2, 1],
    ]
    let hint = coach.nextLatinSquareHint(puzzleID: "kenken", grid: partial)
    #expect(hint?.cell == GridCoord(0, 3) && hint?.forcedValue == 4)
    #expect(coach.checkProposedMove(grid: partial, row: 0, col: 3, value: 4).valid)
    #expect(!coach.checkProposedMove(grid: partial, row: 0, col: 3, value: 1).valid)

    let turn1 = VoiceDialogRouter.disambiguatePreferences(PreferenceQuery())
    #expect(!turn1.complete && turn1.missingAxis == "vibe")

    let turnDone = VoiceDialogRouter.disambiguatePreferences(PreferenceQuery(vibe: .loopDrawing, pace: .medium15Min, format: .browser))
    #expect(turnDone.complete && turnDone.recommendations.contains("slitherlink"))

    let silent = VoiceDialogRouter.synthesizeHeadsetHint("Row 0 Col 3 is 4", headsetConnected: true, silentFocusMode: true)
    #expect(silent.audioMode == .concise && silent.speakText == nil && !silent.haptic)

    let ocr = OCRGridIngestion.parseGridLines(
        puzzleID: "kenken",
        rawLines: ["1 . 3 4", "3 4 ? 2"],
        rawCaption: "player@example.com 555-123-4567"
    )
    #expect(ocr.grid == [[1, 0, 3, 4], [3, 4, 0, 2]])
    #expect(ocr.ambiguousCells == [GridCoord(1, 2)])
    #expect(ocr.redactedNotes.contains("[REDACTED_EMAIL]"))
    #expect(ocr.redactedNotes.contains("[REDACTED_PHONE]"))

    let portals = PortalDirectory.portals(for: "nonograms")
    #expect(Set(portals.map(\.id)) == Set(["conceptis_puzzles", "mind_games"]))

    let tracker = RoutineTracker()
    let today = Date()
    let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
    _ = await tracker.logCompletion(puzzleID: "nyt_pips", on: yesterday)
    let streak = await tracker.logCompletion(puzzleID: "nyt_pips", on: today)
    #expect(streak == 2)
    #expect(tracker.buildEventKitPayload(puzzleID: "nyt_pips").durationMinutes == 5)

    let dedup = IntentDeduplicator()
    let id = UUID()
    #expect(await dedup.registerIfNew(invocationID: id, payload: "kenken"))
    #expect(!(await dedup.registerIfNew(invocationID: id, payload: "kenken")))

    let store = StoreKit2EntitlementService(productIDs: StoreKit2EntitlementService.proProductIDs)
    #expect(!(await store.canUseUnlimitedOCRScans()))
    await store.setTierForTesting(.pro)
    #expect(await store.canUseUnlimitedOCRScans())
    #expect(PuzzleDesignTokens.minTapTarget == 44)
}

@Test func all21PlayablePuzzlesThreeLevelsAndTierQuota() {
    let catalog = PuzzleCatalog()
    #expect(catalog.entries.count == 21)
    #expect(catalog.entry(for: "classic_sudoku") != nil)
    #expect(catalog.entry(for: "windoku") != nil)
    #expect(catalog.entry(for: "anti_knight_sudoku") != nil)
    #expect(catalog.entry(for: "even_odd_sudoku") != nil)

    for level in DifficultyLevel.allCases {
        for entry in catalog.entries {
            if entry.id == "nonograms" {
                let s = PlayableLibrary.nonogramSpec(level: level)
                #expect(VisualLoopValidators.validateNonogram(grid: s.solution, rowClues: s.rowClues, colClues: s.colClues).valid)
            } else if entry.id == "slitherlink" {
                let s = PlayableLibrary.slitherlinkSpec(level: level)
                #expect(VisualLoopValidators.validateSlitherlink(cellClues: s.clues, edges: s.solutionEdges).valid)
            } else if entry.id == "nurikabe" {
                let s = PlayableLibrary.nurikabeSpec(level: level)
                #expect(VisualLoopValidators.validateNurikabe(shaded: s.solutionShaded, clues: s.clues).valid)
            } else if entry.id == "hashi" {
                let s = PlayableLibrary.hashiSpec(level: level)
                #expect(VisualLoopValidators.validateHashi(islands: s.islands, bridges: s.solutionBridges).valid)
            } else {
                let spec = PlayableLibrary.numberSpec(for: entry.id, level: level)
                #expect(spec != nil)
                if let spec {
                    #expect(PuzzleDeductionEngine.validateNumberBoard(spec: spec, current: spec.solution).valid)
                    #expect(PuzzleDeductionEngine.nextNumberHint(spec: spec, current: spec.initialGrid) != nil)
                }
            }
        }
    }

    // Free vs Paid tier classification & 3-games-per-day free quota
    var quota = DailyPlayQuotaManager()
    let freeEntry = catalog.entry(for: "classic_sudoku")!
    let paidEntry = catalog.entry(for: "skyscrapers")!
    #expect(freeEntry.tier == .free)
    #expect(paidEntry.tier == .paid)

    #expect(quota.canPlay(entry: paidEntry, entitlement: .free) == false)
    #expect(quota.canPlay(entry: paidEntry, entitlement: .pro) == true)

    #expect(quota.remainingPlays(for: freeEntry, entitlement: .free) == 3)
    #expect(quota.recordPlay(for: freeEntry, entitlement: .free) == true)
    #expect(quota.recordPlay(for: freeEntry, entitlement: .free) == true)
    #expect(quota.recordPlay(for: freeEntry, entitlement: .free) == true)
    #expect(quota.remainingPlays(for: freeEntry, entitlement: .free) == 0)
    #expect(quota.canPlay(entry: freeEntry, entitlement: .free) == false)
    #expect(quota.canPlay(entry: freeEntry, entitlement: .pro) == true)

    // Verify deterministic difficulty progression (beginner givens > intermediate > expert)
    for id in ["classic_sudoku", "killer_sudoku", "kenken", "futoshiki", "skyscrapers", "kakuro"] {
        let beg = PlayableLibrary.numberSpec(for: id, level: .beginner)!
        let mid = PlayableLibrary.numberSpec(for: id, level: .intermediate)!
        let exp = PlayableLibrary.numberSpec(for: id, level: .expert)!
        let begGivens = beg.initialGrid.flatMap { $0 }.filter { $0 != 0 }.count
        let midGivens = mid.initialGrid.flatMap { $0 }.filter { $0 != 0 }.count
        let expGivens = exp.initialGrid.flatMap { $0 }.filter { $0 != 0 }.count
        #expect(begGivens > midGivens)
        #expect(midGivens > expGivens)
    }
    #expect(PlayableLibrary.slitherlinkSpec(level: .beginner).initialEdges.count > PlayableLibrary.slitherlinkSpec(level: .expert).initialEdges.count)
    let nurikabeBeg = PlayableLibrary.nurikabeSpec(level: .beginner).initialShaded.flatMap { $0 }.filter { $0 == 1 }.count
    let nurikabeExp = PlayableLibrary.nurikabeSpec(level: .expert).initialShaded.flatMap { $0 }.filter { $0 == 1 }.count
    #expect(nurikabeBeg > nurikabeExp)
    #expect(PlayableLibrary.hashiSpec(level: .beginner).initialBridges.count > PlayableLibrary.hashiSpec(level: .expert).initialBridges.count)

    // Verify empty-cell completion check & Win:Loss PlayerStatsStore
    let incompleteSudoku = PlayableLibrary.numberSpec(for: "classic_sudoku", level: .beginner)!
    let resIncomplete = PuzzleDeductionEngine.validateNumberBoard(spec: incompleteSudoku, current: incompleteSudoku.initialGrid)
    #expect(!resIncomplete.valid)
    #expect(resIncomplete.errors.first?.contains("Classic Sudoku — Incomplete:") == true)

    // Verify Clues by Sam specific constraint error messaging (no raw snake_case IDs)
    let samSpec = PlayableLibrary.numberSpec(for: "clues_by_sam", level: .beginner)!
    var wrongSam = samSpec.solution
    wrongSam[0][1] = wrongSam[0][1] == 1 ? 2 : 1
    let samRes = PuzzleDeductionEngine.validateNumberBoard(spec: samSpec, current: wrongSam)
    #expect(!samRes.valid)
    #expect(samRes.errors.first?.contains("Clues by Sam — Clue Conflict at Row 1, Col 2") == true)

    var stats = PlayerStatsStore(playerName: "Lakhwinder")
    stats.recordMatch(puzzleID: "classic_sudoku", puzzleName: "Classic Sudoku", level: .beginner, won: true, elapsedSeconds: 95)
    stats.recordMatch(puzzleID: "classic_sudoku", puzzleName: "Classic Sudoku", level: .expert, won: false, elapsedSeconds: 210)
    #expect(stats.totalWins == 1)
    #expect(stats.totalLosses == 1)
    #expect(stats.winRatePercent == 50)
    #expect(stats.summaryRatio == "1W : 1L (50%)")
    #expect(stats.history.count == 2)

    // Verify 5-grid Samurai Sudoku & seeded procedural puzzle generation
    let sam = PlayableLibrary.samuraiSpec(level: .intermediate, seed: 7)
    #expect(SudokuVariantValidators.validateSamuraiSudoku(sam.solutionGrids).valid)

    let s1 = PlayableLibrary.numberSpec(for: "classic_sudoku", level: .intermediate, seed: 11)!
    let s2 = PlayableLibrary.numberSpec(for: "classic_sudoku", level: .intermediate, seed: 29)!
    #expect(s1.solution != s2.solution)
    #expect(PuzzleDeductionEngine.validateNumberBoard(spec: s1, current: s1.solution).valid)
    #expect(PuzzleDeductionEngine.validateNumberBoard(spec: s2, current: s2.solution).valid)

    let k1 = PlayableLibrary.numberSpec(for: "kakuro", level: .beginner, seed: 10)!
    let k2 = PlayableLibrary.numberSpec(for: "kakuro", level: .beginner, seed: 99)!
    #expect(k1.solution != k2.solution)
    #expect(PuzzleDeductionEngine.validateNumberBoard(spec: k1, current: k1.solution).valid)
    #expect(PuzzleDeductionEngine.validateNumberBoard(spec: k2, current: k2.solution).valid)

    let kk1 = PlayableLibrary.numberSpec(for: "kenken", level: .intermediate, seed: 10)!
    let kk2 = PlayableLibrary.numberSpec(for: "kenken", level: .intermediate, seed: 99)!
    #expect(kk1.solution != kk2.solution || kk1.kenKenCages.map(\.cells) != kk2.kenKenCages.map(\.cells))
    #expect(PuzzleDeductionEngine.validateNumberBoard(spec: kk1, current: kk1.solution).valid)
    #expect(PuzzleDeductionEngine.validateNumberBoard(spec: kk2, current: kk2.solution).valid)

    let n1 = PlayableLibrary.nonogramSpec(level: .beginner, seed: 10)
    let n2 = PlayableLibrary.nonogramSpec(level: .beginner, seed: 11)
    #expect(n1.solution != n2.solution)

    let sl1 = PlayableLibrary.slitherlinkSpec(level: .beginner, seed: 10)
    let sl2 = PlayableLibrary.slitherlinkSpec(level: .beginner, seed: 11)
    #expect(sl1.solutionEdges != sl2.solutionEdges || sl1.clues != sl2.clues)

    let nu1 = PlayableLibrary.nurikabeSpec(level: .beginner, seed: 10)
    let nu2 = PlayableLibrary.nurikabeSpec(level: .beginner, seed: 11)
    #expect(nu1.solutionShaded != nu2.solutionShaded)

    let h1 = PlayableLibrary.hashiSpec(level: .beginner, seed: 10)
    let h2 = PlayableLibrary.hashiSpec(level: .beginner, seed: 11)
    #expect(h1.islands != h2.islands || h1.solutionBridges.map(\.a) != h2.solutionBridges.map(\.a))

    // Validate 3 invented Sudoku variants across distinct seeds
    for id in ["windoku", "anti_knight_sudoku", "even_odd_sudoku"] {
        let a = PlayableLibrary.numberSpec(for: id, level: .intermediate, seed: 14)!
        let b = PlayableLibrary.numberSpec(for: id, level: .intermediate, seed: 88)!
        #expect(a.solution != b.solution)
        #expect(PuzzleDeductionEngine.validateNumberBoard(spec: a, current: a.solution).valid)
        #expect(PuzzleDeductionEngine.validateNumberBoard(spec: b, current: b.solution).valid)
    }

    // Switching difficulty levels even with the same seed produces distinct boards
    let lvlBeg = PlayableLibrary.numberSpec(for: "classic_sudoku", level: .beginner, seed: 42)!
    let lvlInt = PlayableLibrary.numberSpec(for: "classic_sudoku", level: .intermediate, seed: 42)!
    let lvlExp = PlayableLibrary.numberSpec(for: "classic_sudoku", level: .expert, seed: 42)!
    #expect(lvlBeg.solution != lvlInt.solution)
    #expect(lvlInt.solution != lvlExp.solution)
}

@Test func privacyAndDisclaimersInvariants() {
    let registry = PuzzleLegalRegistry.shared
    #expect(registry.sections.count >= 8)

    let privacySections = registry.sections(for: .privacy)
    #expect(privacySections.count >= 3)
    let allPrivacyText = privacySections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
    #expect(allPrivacyText.contains("local data") || allPrivacyText.contains("local progress"))
    #expect(allPrivacyText.contains("match history"))
    #expect(allPrivacyText.contains("storekit"))
    #expect(allPrivacyText.contains("external site"))
    #expect(allPrivacyText.contains("messages or mail"))
    #expect(allPrivacyText.contains("on-device"))
    #expect(!allPrivacyText.contains("zero telemetry"))
    #expect(!allPrivacyText.contains("coppa safe"))

    let disclaimerSections = registry.sections(for: .disclaimers)
    #expect(disclaimerSections.count >= 5)
    let allDisclaimerText = disclaimerSections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
    #expect(allDisclaimerText.contains("not endorsed") || allDisclaimerText.contains("not imply sponsorship"))
    #expect(allDisclaimerText.contains("no universal uniqueness"))
    #expect(allDisclaimerText.contains("not a medical device"))
    #expect(allDisclaimerText.contains("accessibility features"))
    #expect(allDisclaimerText.contains("no ada or wcag conformance certification is claimed"))
    #expect(PuzzleLegalCategory.allCases.count == 2)

    let allLegalText = registry.sections.flatMap { [$0.title, $0.summary] + $0.details }.joined(separator: " ").lowercased()
    #expect(!allLegalText.contains("context engineering"))
    #expect(!allLegalText.contains("quad-space"))
    #expect(!allLegalText.contains("certified"))
}

@Test func hintEngineCompletesPartialGridAndRejectsInvalidValues() {
    let spec = PlayableLibrary.numberSpec(for: "classic_sudoku", level: .beginner, seed: 42)!
    // Already-solved grid has no further hint needed
    #expect(PuzzleDeductionEngine.nextNumberHint(spec: spec, current: spec.solution) == nil)
    // Partial grid yields a valid hint matching the solution
    if let hint = PuzzleDeductionEngine.nextNumberHint(spec: spec, current: spec.initialGrid),
       let coord = hint.coord,
       let value = hint.suggestedValue {
        #expect(spec.solution[coord.row][coord.col] == value)
    } else {
        Issue.record("Expected non-nil hint with coord and suggestedValue on initial beginner Sudoku grid")
    }

    // Out-of-bounds value (0 or 99) or wrong value must fail validation cleanly
    var corrupted = spec.solution
    corrupted[0][0] = 99
    let res = PuzzleDeductionEngine.validateNumberBoard(spec: spec, current: corrupted)
    #expect(!res.valid)
    #expect(!res.errors.isEmpty)
}

@Test func siriFoundationDeduplicationIsBoundedAndExpires() async {
    let deduplicator = IntentDeduplicator(maximumEntries: 2, retentionInterval: 60)
    let start = Date(timeIntervalSince1970: 1_000)
    let first = UUID()
    let second = UUID()
    let third = UUID()

    #expect(await deduplicator.registerIfNew(invocationID: first, payload: "hint", now: start))
    #expect(!(await deduplicator.registerIfNew(invocationID: first, payload: "different action", now: start)))
    #expect(await deduplicator.registerIfNew(invocationID: second, payload: "reset", now: start.addingTimeInterval(1)))
    #expect(await deduplicator.registerIfNew(invocationID: third, payload: "new game", now: start.addingTimeInterval(2)))
    #expect(await deduplicator.retainedInvocationCount() == 2)

    #expect(await deduplicator.registerIfNew(invocationID: first, payload: "hint", now: start.addingTimeInterval(100)))
    #expect(await deduplicator.retainedInvocationCount() == 1)
}

@Test func sharedContextRedactsCommonPersonalInformation() {
    let source = "Contact a.person@example.com or 415-555-0123 at 12 Market Street."
    let redacted = PrivacyRedactor.redact(source)

    #expect(redacted.contains("[REDACTED_EMAIL]"))
    #expect(redacted.contains("[REDACTED_PHONE]"))
    #expect(redacted.contains("[REDACTED_ADDRESS]"))
    #expect(!redacted.contains("a.person@example.com"))
    #expect(!redacted.contains("415-555-0123"))
    #expect(!redacted.contains("12 Market Street"))
    #expect(PrivacyRedactor.redact("A number 12345 and a short name").contains("12345"))
    #expect(TCCPreflight.canProceedOffline(.camera, userAuthorized: false) == false)
    #expect(TCCPreflight.canProceedOffline(.reminders, userAuthorized: true))
}

@Test func sharedContextDecodingReappliesPrivacyAndURLPolicy() throws {
    let data = try JSONSerialization.data(withJSONObject: [
        "text": "Email private@example.com",
        "webURL": "https://example.com/puzzle?access_token=secret#private",
    ])
    let context = try JSONDecoder().decode(UserSharedPuzzleContext.self, from: data)

    #expect(context.text == "Email [REDACTED_EMAIL]")
    #expect(context.webURL?.absoluteString == "https://example.com/puzzle")
    #expect(UserSharedPuzzleContext(text: String(repeating: "x", count: 30_000)).text?.count == 20_000)
    #expect(UserSharedPuzzleContext(webURL: URL(string: "file:///private/data")).webURL == nil)
    #expect(try UserSharedPuzzleContext(text: "shared").encodedTransferData().count <= UserSharedPuzzleContext.maximumTransferByteCount)
    #expect(throws: SharedPuzzleContextError.contextTooLarge) {
        try UserSharedPuzzleContext.decodeTransferData(Data(repeating: 0x41, count: UserSharedPuzzleContext.maximumTransferByteCount + 1))
    }
}

@Test func puzzleAppEntityQueryUsesOnlyCatalogEntries() async throws {
    let query = PuzzleEntryEntityQuery()
    let entries = try await query.suggestedEntities()

    #expect(entries.map(\.id) == PuzzleCatalog.shared.entries.map(\.id))
    #expect(entries.allSatisfy { !$0.displayTitle.isEmpty })
}

@Test func pendingPuzzleShortcutRouteIsConsumedOnceFromCatalog() {
    let suiteName = "PuzzleShortcutTests-\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suiteName)!
    defer { defaults.removePersistentDomain(forName: suiteName) }
    let puzzle = PuzzleCatalog.shared.entry(for: "classic_sudoku")!

    PendingPuzzleIntentRoute.store(puzzle, defaults: defaults)
    #expect(PendingPuzzleIntentRoute.consume(defaults: defaults)?.id == puzzle.id)
    #expect(PendingPuzzleIntentRoute.consume(defaults: defaults) == nil)

    defaults.set("not-a-catalog-entry", forKey: PendingPuzzleIntentRoute.defaultsKey)
    #expect(PendingPuzzleIntentRoute.consume(defaults: defaults) == nil)
    #expect(defaults.string(forKey: PendingPuzzleIntentRoute.defaultsKey) == nil)
}

@Test func onDeviceOCRRejectsMalformedImageBytes() throws {
    let image = try SharedPuzzleImage(data: Data([0x00, 0x01, 0x02]))
    #expect(throws: SharedPuzzleContextError.invalidImage) {
        try OnDevicePuzzleOCR.recognize(image: image)
    }
}

@Test func onDeviceOCRRejectsOversizedDimensionsBeforeVisionDecode() throws {
    let image = try SharedPuzzleImage(data: makeOCRFixture(width: 4_097, height: 20, text: ""))
    #expect(throws: SharedPuzzleContextError.imageDimensionsExceeded) {
        try OnDevicePuzzleOCR.recognize(image: image)
    }
}

@Test func onDeviceOCRRecognizesAndRedactsUserSharedImage() throws {
    let image = try SharedPuzzleImage(data: makeOCRFixture())
    let result = try OnDevicePuzzleOCR.recognize(image: image)

    #expect(result.redactedText.contains("[REDACTED_EMAIL]"))
    #expect(!result.redactedText.contains("private@example.com"))
    #expect(result.durationMilliseconds >= 0)
    #expect((result.sampledPeakWorkingSetBytes ?? 0) > 0)
}

@Test func storeKitEntitlementsFailClosedWithoutConfiguredProducts() async {
    let service = StoreKit2EntitlementService(productIDs: [])
    #expect(await service.currentTier() == .free)
    #expect(await service.availableProProducts().isEmpty)

    let noSelection = await service.purchasePro()
    #expect(noSelection.tier == .free)

    let unknownProduct = await service.purchasePro(productID: "unconfigured.product")
    #expect(unknownProduct.tier == .free)
    #expect(await service.currentTier() == .free)
}

@Test func intentDispatchMetricsRetainOnlyBoundedNonSensitiveSamples() async {
    let metrics = IntentDispatchMetrics(capacity: 2)
    await metrics.record(intent: .openPuzzle, durationMilliseconds: 12)
    await metrics.record(intent: .openPuzzle, durationMilliseconds: -4)
    await metrics.record(intent: .openPuzzle, durationMilliseconds: 7)
    let samples = await metrics.recentSamples()

    #expect(samples.count == 2)
    #expect(samples.map(\.durationMilliseconds) == [0, 7])
    #expect(samples.allSatisfy { $0.intent == .openPuzzle })
}

@Test func encryptedLocalDataStoreAuthenticatesCiphertext() throws {
    let key = SymmetricKey(data: Data(repeating: 0x5A, count: 32))
    let plaintext = Data("private puzzle context".utf8)
    let ciphertext = try EncryptedLocalDataStore.encrypt(plaintext, using: key)

    #expect(ciphertext != plaintext)
    #expect(try EncryptedLocalDataStore.decrypt(ciphertext, using: key) == plaintext)

    var tampered = ciphertext
    tampered[tampered.index(before: tampered.endIndex)] ^= 0x01
    do {
        _ = try EncryptedLocalDataStore.decrypt(tampered, using: key)
        Issue.record("Expected authenticated decryption to reject modified ciphertext")
    } catch {}

    let keyProvider = KeychainSymmetricKeyProvider(service: "test")
    #expect(throws: EncryptedDataStoreError.invalidKeyIdentifier) {
        try keyProvider.loadOrCreateKey(identifier: "")
    }
    #expect(throws: EncryptedDataStoreError.invalidKeyService) {
        try KeychainSymmetricKeyProvider(service: " \n ").loadOrCreateKey(identifier: "puzzle-key")
    }

    let url = FileManager.default.temporaryDirectory.appendingPathComponent("encrypted-puzzle-\(UUID().uuidString).bin")
    defer { try? FileManager.default.removeItem(at: url) }
    try EncryptedLocalDataStore.write(plaintext, to: url, using: key)
    #expect(try EncryptedLocalDataStore.read(from: url, using: key) == plaintext)
}

@Test func voiceDialogAudioPolicyDoesNotClaimPrivateHaptics() {
    let focus = VoiceDialogRouter.synthesizeHeadsetHint("Try the next square", headsetConnected: true, silentFocusMode: true)
    #expect(focus.audioMode == .concise)
    #expect(focus.speakText == nil)
    #expect(!focus.haptic)

    let headset = VoiceDialogRouter.synthesizeHeadsetHint("Try the next square", headsetConnected: true)
    #expect(headset.audioMode == .concise)
    #expect(headset.speakText == "Try the next square")
    #expect(!headset.haptic)
}

#if canImport(EventKit)
@Test func reminderBridgeValidatesInputBeforePermissionRequest() throws {
    #expect(try EventKitReminderBridge.validatedTitle("  Solve puzzle\n tomorrow ") == "Solve puzzle tomorrow")
    #expect(throws: ReminderBridgeError.invalidTitle) {
        try EventKitReminderBridge.validatedTitle(" \n ")
    }
    #expect(throws: ReminderBridgeError.invalidTitle) {
        try EventKitReminderBridge.validatedTitle(String(repeating: "x", count: 201))
    }
}

@Test func reminderBridgeRequiresExplicitConfirmationBeforeAccess() async {
    let bridge = EventKitReminderBridge()
    do {
        _ = try await bridge.createReminder(title: "Review puzzle", userConfirmed: false)
        Issue.record("Expected reminder creation to require explicit user confirmation")
    } catch let error as ReminderBridgeError {
        #expect(error == .userConfirmationRequired)
    } catch {
        Issue.record("Unexpected reminder error: \(error)")
    }
}
#endif
