import Foundation

public enum SudokuVariantValidators {
    private static func validateStandard9x9(_ grid: [[Int]], prefix: String = "") -> [String] {
        guard grid.count == 9, grid.allSatisfy({ $0.count == 9 }) else { return ["\(prefix)expected 9x9 grid"] }
        var errors = NumberGridValidators.validateLatinSquare(grid).errors
        for br in stride(from: 0, to: 9, by: 3) {
            for bc in stride(from: 0, to: 9, by: 3) {
                let box = (br..<(br + 3)).flatMap { r in (bc..<(bc + 3)).map { c in grid[r][c] } }
                errors.append(contentsOf: checkUniqueUnit(box, expectedMax: 9, label: "\(prefix)box (\(br/3),\(bc/3))"))
            }
        }
        return errors
    }

    public static func validateSudokuX(_ grid: [[Int]]) -> ValidationResult {
        var errors = validateStandard9x9(grid)
        if grid.count == 9, grid.allSatisfy({ $0.count == 9 }) {
            let diag1 = (0..<9).map { grid[$0][$0] }
            let diag2 = (0..<9).map { grid[$0][8 - $0] }
            errors.append(contentsOf: checkUniqueUnit(diag1, expectedMax: 9, label: "main diagonal"))
            errors.append(contentsOf: checkUniqueUnit(diag2, expectedMax: 9, label: "anti-diagonal"))
        }
        return ValidationResult(valid: errors.isEmpty, errors: errors)
    }

    public static func validateJigsawSudoku(grid: [[Int]], regions: [[GridCoord]]) -> ValidationResult {
        let n = grid.count
        var errors = NumberGridValidators.validateLatinSquare(grid).errors
        guard n > 0, grid.allSatisfy({ $0.count == n }) else {
            return ValidationResult(valid: false, errors: errors)
        }
        if regions.count != n { errors.append("expected \(n) irregular regions") }
        for (idx, cells) in regions.enumerated() {
            guard cells.count == n, cells.allSatisfy({ (0..<n).contains($0.row) && (0..<n).contains($0.col) }) else {
                errors.append("region \(idx) has invalid size or cell coordinates")
                continue
            }
            let vals = cells.map { grid[$0.row][$0.col] }
            errors.append(contentsOf: checkUniqueUnit(vals, expectedMax: n, label: "region \(idx)"))
        }
        return ValidationResult(valid: errors.isEmpty, errors: errors)
    }

    public static func validateSamuraiSudoku(_ grids: [String: [[Int]]]) -> ValidationResult {
        let keys = ["tl", "tr", "center", "bl", "br"]
        var errors: [String] = []
        for k in keys {
            if let g = grids[k] {
                errors.append(contentsOf: validateStandard9x9(g, prefix: "\(k): "))
            } else {
                errors.append("missing Samurai subgrid '\(k)'")
            }
        }
        if errors.isEmpty {
            let overlaps: [(String, Int, Int, String, Int, Int)] = [
                ("tl", 6, 6, "center", 0, 0),
                ("tr", 6, 0, "center", 0, 6),
                ("bl", 0, 6, "center", 6, 0),
                ("br", 0, 0, "center", 6, 6),
            ]
            for (g1, r1, c1, g2, r2, c2) in overlaps {
                for dr in 0..<3 {
                    for dc in 0..<3 {
                        if grids[g1]![r1 + dr][c1 + dc] != grids[g2]![r2 + dr][c2 + dc] {
                            errors.append("overlap mismatch between \(g1) and \(g2) at (\(dr),\(dc))")
                        }
                    }
                }
            }
        }
        return ValidationResult(valid: errors.isEmpty, errors: errors)
    }
}
