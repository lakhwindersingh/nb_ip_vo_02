import Foundation

public struct TutorialStep: Sendable, Identifiable {
    public var id: Int { stepIndex }
    public let stepIndex: Int
    public let prompt: String
    public let targetCell: GridCoord
    public let expectedValue: Int
    public let heuristic: String
    public let explanation: String

    public init(
        stepIndex: Int,
        prompt: String,
        targetCell: GridCoord,
        expectedValue: Int,
        heuristic: String,
        explanation: String
    ) {
        self.stepIndex = stepIndex
        self.prompt = prompt
        self.targetCell = targetCell
        self.expectedValue = expectedValue
        self.heuristic = heuristic
        self.explanation = explanation
    }
}

public struct GuidedHint: Sendable {
    public let puzzleID: String
    public let heuristic: String
    public let cell: GridCoord
    public let forcedValue: Int
    public let explanation: String
}

public struct TutorialCoach: Sendable {
    public static let shared = TutorialCoach(catalog: .shared)

    private let catalog: PuzzleCatalog

    public init(catalog: PuzzleCatalog = .shared) {
        self.catalog = catalog
    }

    public func explainRules(for puzzleID: String) -> String {
        guard let spec = catalog.rules(for: puzzleID) else {
            return "No rule specification found for '\(puzzleID)'."
        }
        let wins = spec.winConditions.joined(separator: "; ")
        let tip = spec.heuristics.first.map { "\($0.name) — \($0.description)" } ?? "Use pure deduction."
        return "\(spec.name): \(spec.gridSetup) Goal: \(wins). Key strategy: \(tip)"
    }

    public func walkthrough(for puzzleID: String) -> [TutorialStep] {
        Self.starterWalkthroughs[puzzleID] ?? []
    }

    public func nextLatinSquareHint(puzzleID: String, grid: [[Int]]) -> GuidedHint? {
        let n = grid.count
        let allDigits = Set(1...n)
        for r in 0..<n {
            for c in 0..<n where grid[r][c] == 0 {
                let usedRow = Set(grid[r].filter { $0 != 0 })
                let usedCol = Set((0..<n).map { grid[$0][c] }.filter { $0 != 0 })
                let candidates = allDigits.subtracting(usedRow).subtracting(usedCol).sorted()
                if candidates.count == 1, let val = candidates.first {
                    return GuidedHint(
                        puzzleID: puzzleID,
                        heuristic: "Naked Single (Row/Column Elimination)",
                        cell: GridCoord(r, c),
                        forcedValue: val,
                        explanation: "Row \(r) and Column \(c) eliminate all digits except \(val)."
                    )
                }
            }
        }
        return nil
    }

    public func checkProposedMove(grid: [[Int]], row: Int, col: Int, value: Int) -> (valid: Bool, message: String) {
        let n = grid.count
        if value < 1 || value > n {
            return (false, "Value \(value) is outside valid range 1..\(n).")
        }
        if grid[row].contains(value) {
            return (false, "Conflict: \(value) already appears in Row \(row + 1).")
        }
        if (0..<n).contains(where: { grid[$0][col] == value }) {
            return (false, "Conflict: \(value) already appears in Column \(col + 1).")
        }
        return (true, "Placed \(value) at Row \(row + 1), Col \(col + 1).")
    }

    private static let starterWalkthroughs: [String: [TutorialStep]] = [
        "kenken": [
            TutorialStep(stepIndex: 1, prompt: "Fill the single-cell freebie cage '= 4' at (0,0).", targetCell: GridCoord(0, 0), expectedValue: 4, heuristic: "Single-Cell Freebie", explanation: "A 1-cell cage has only one possible value."),
            TutorialStep(stepIndex: 2, prompt: "Complete row 0 where (0,3) is forced to 2.", targetCell: GridCoord(0, 3), expectedValue: 2, heuristic: "Row Completion", explanation: "Remaining digit in row 0 is forced by Latin-square uniqueness."),
        ],
        "futoshiki": [
            TutorialStep(stepIndex: 1, prompt: "Apply chain A > B > C on row 0 where C is (0,2)=1.", targetCell: GridCoord(0, 2), expectedValue: 1, heuristic: "Inequality Chain Propagation", explanation: "A 3-step descending chain on a 4x4 grid anchors the minimum end."),
        ],
        "nonograms": [
            TutorialStep(stepIndex: 1, prompt: "Apply overlap rule for row clue [4] on a 5-wide grid.", targetCell: GridCoord(0, 2), expectedValue: 1, heuristic: "Overlap (Mercury) Rule", explanation: "For clue k=4 on N=5, the middle 2k-N = 3 cells are forced shaded."),
        ],
    ]
}
