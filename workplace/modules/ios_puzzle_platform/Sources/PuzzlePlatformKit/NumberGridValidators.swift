import Foundation

public struct GridCoord: Hashable, Sendable, Comparable {
    public let row: Int
    public let col: Int

    public init(_ row: Int, _ col: Int) {
        self.row = row
        self.col = col
    }

    public static func < (lhs: GridCoord, rhs: GridCoord) -> Bool {
        lhs.row != rhs.row ? lhs.row < rhs.row : lhs.col < rhs.col
    }
}

public struct ValidationResult: Sendable {
    public let valid: Bool
    public let errors: [String]

    public init(valid: Bool, errors: [String] = []) {
        self.valid = valid
        self.errors = errors
    }
}

func checkUniqueUnit(_ values: [Int], expectedMax: Int, label: String) -> [String] {
    guard expectedMax > 0 else { return ["\(label) grid cannot be empty."] }
    let expected = Set(1...expectedMax)
    if values.count != expectedMax || Set(values) != expected {
        return ["\(label) must contain 1–\(expectedMax) without repeats."]
    }
    return []
}

public enum NumberGridValidators {
    private static func hasSquareShape(_ grid: [[Int]]) -> Bool {
        !grid.isEmpty && grid.allSatisfy { $0.count == grid.count }
    }

    private static func isValid(_ coordinate: GridCoord, size: Int) -> Bool {
        (0..<size).contains(coordinate.row) && (0..<size).contains(coordinate.col)
    }

    public static func validateLatinSquare(_ grid: [[Int]]) -> ValidationResult {
        let n = grid.count
        guard n > 0 else { return ValidationResult(valid: false, errors: ["Grid cannot be empty."]) }
        guard hasSquareShape(grid) else {
            return ValidationResult(valid: false, errors: ["Grid must be square."])
        }
        var errors: [String] = []
        for (r, row) in grid.enumerated() {
            errors.append(contentsOf: checkUniqueUnit(row, expectedMax: n, label: "Row \(r + 1)"))
        }
        for c in 0..<n {
            let col = (0..<n).map { grid[$0][c] }
            errors.append(contentsOf: checkUniqueUnit(col, expectedMax: n, label: "Column \(c + 1)"))
        }
        return ValidationResult(valid: errors.isEmpty, errors: errors)
    }

    public static func validateKillerSudoku(
        grid: [[Int]],
        cages: [(target: Int, cells: [GridCoord])]
    ) -> ValidationResult {
        guard grid.count == 9, grid.allSatisfy({ $0.count == 9 }) else {
            return ValidationResult(valid: false, errors: ["Killer Sudoku requires a 9x9 grid"])
        }
        var errors = validateLatinSquare(grid).errors
        for br in stride(from: 0, to: 9, by: 3) {
            for bc in stride(from: 0, to: 9, by: 3) {
                let box = (br..<(br + 3)).flatMap { r in (bc..<(bc + 3)).map { c in grid[r][c] } }
                errors.append(contentsOf: checkUniqueUnit(box, expectedMax: 9, label: "box (\(br/3),\(bc/3))"))
            }
        }
        for (idx, cage) in cages.enumerated() {
            guard !cage.cells.isEmpty, cage.cells.allSatisfy({ isValid($0, size: 9) }) else {
                errors.append("cage \(idx) contains an invalid cell coordinate")
                continue
            }
            let vals = cage.cells.map { grid[$0.row][$0.col] }
            if Set(vals).count != vals.count {
                errors.append("cage \(idx) contains repeated digits")
            }
            if vals.reduce(0, +) != cage.target {
                errors.append("cage \(idx) sum != \(cage.target)")
            }
        }
        return ValidationResult(valid: errors.isEmpty, errors: errors)
    }

    public static func validateKakuro(runs: [(target: Int, values: [Int])]) -> ValidationResult {
        var errors: [String] = []
        for (idx, run) in runs.enumerated() {
            if run.values.contains(where: { $0 < 1 || $0 > 9 }) {
                errors.append("run \(idx) contains out-of-range digit")
            }
            if Set(run.values).count != run.values.count {
                errors.append("run \(idx) contains repeated digits")
            }
            if run.values.reduce(0, +) != run.target {
                errors.append("run \(idx) sum != \(run.target)")
            }
        }
        return ValidationResult(valid: errors.isEmpty, errors: errors)
    }

    public static func validateKenKen(
        grid: [[Int]],
        cages: [(target: Int, op: String, cells: [GridCoord])]
    ) -> ValidationResult {
        var errors = validateLatinSquare(grid).errors
        guard hasSquareShape(grid) else { return ValidationResult(valid: false, errors: errors) }
        let size = grid.count
        for (idx, cage) in cages.enumerated() {
            guard !cage.cells.isEmpty, cage.cells.allSatisfy({ isValid($0, size: size) }) else {
                errors.append("cage \(idx) contains an invalid cell coordinate")
                continue
            }
            let vals = cage.cells.map { grid[$0.row][$0.col] }
            switch cage.op {
            case "=", "":
                if vals.count != 1 || vals[0] != cage.target {
                    errors.append("cage \(idx) single cell != \(cage.target)")
                }
            case "+":
                if vals.reduce(0, +) != cage.target {
                    errors.append("cage \(idx) sum != \(cage.target)")
                }
            case "*":
                if vals.reduce(1, *) != cage.target {
                    errors.append("cage \(idx) product != \(cage.target)")
                }
            case "-":
                if vals.count != 2 || abs(vals[0] - vals[1]) != cage.target {
                    errors.append("cage \(idx) difference != \(cage.target)")
                }
            case "/":
                if vals.count != 2 {
                    errors.append("cage \(idx) division requires 2 cells")
                } else {
                    let hi = max(vals[0], vals[1])
                    let lo = min(vals[0], vals[1])
                    if lo == 0 || hi % lo != 0 || hi / lo != cage.target {
                        errors.append("cage \(idx) quotient != \(cage.target)")
                    }
                }
            default:
                errors.append("cage \(idx) unknown operator '\(cage.op)'")
            }
        }
        return ValidationResult(valid: errors.isEmpty, errors: errors)
    }

    public static func validateFutoshiki(
        grid: [[Int]],
        inequalities: [(lhs: GridCoord, op: String, rhs: GridCoord)]
    ) -> ValidationResult {
        var errors = validateLatinSquare(grid).errors
        guard hasSquareShape(grid) else { return ValidationResult(valid: false, errors: errors) }
        let size = grid.count
        for ineq in inequalities {
            guard isValid(ineq.lhs, size: size), isValid(ineq.rhs, size: size) else {
                errors.append("inequality contains an invalid cell coordinate")
                continue
            }
            let a = grid[ineq.lhs.row][ineq.lhs.col]
            let b = grid[ineq.rhs.row][ineq.rhs.col]
            if ineq.op == ">" && !(a > b) {
                errors.append("inequality \(ineq.lhs) > \(ineq.rhs) violated")
            } else if ineq.op == "<" && !(a < b) {
                errors.append("inequality \(ineq.lhs) < \(ineq.rhs) violated")
            } else if ineq.op != ">" && ineq.op != "<" {
                errors.append("invalid operator '\(ineq.op)'")
            }
        }
        return ValidationResult(valid: errors.isEmpty, errors: errors)
    }

    private static func visibleBuildings(_ line: [Int]) -> Int {
        var tallest = 0
        var count = 0
        for h in line where h > tallest {
            count += 1
            tallest = h
        }
        return count
    }

    public static func validateSkyscrapers(
        grid: [[Int]],
        top: [Int?],
        bottom: [Int?],
        left: [Int?],
        right: [Int?]
    ) -> ValidationResult {
        let n = grid.count
        guard hasSquareShape(grid), top.count == n, bottom.count == n, left.count == n, right.count == n else {
            return ValidationResult(valid: false, errors: ["Skyscrapers grid and clue dimensions must match."])
        }
        var errors = validateLatinSquare(grid).errors
        for clue in top + bottom + left + right {
            if let clue, !(1...n).contains(clue) {
                errors.append("visibility clue must be between 1 and \(n)")
            }
        }
        for (idx, clue) in left.enumerated() where clue != nil {
            if visibleBuildings(grid[idx]) != clue { errors.append("left clue row \(idx) mismatch") }
        }
        for (idx, clue) in right.enumerated() where clue != nil {
            if visibleBuildings(grid[idx].reversed()) != clue { errors.append("right clue row \(idx) mismatch") }
        }
        for (idx, clue) in top.enumerated() where clue != nil {
            let col = (0..<n).map { grid[$0][idx] }
            if visibleBuildings(col) != clue { errors.append("top clue col \(idx) mismatch") }
        }
        for (idx, clue) in bottom.enumerated() where clue != nil {
            let col = (0..<n).reversed().map { grid[$0][idx] }
            if visibleBuildings(col) != clue { errors.append("bottom clue col \(idx) mismatch") }
        }
        return ValidationResult(valid: errors.isEmpty, errors: errors)
    }
}
