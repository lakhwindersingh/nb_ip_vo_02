import Foundation

public struct GridEdge: Hashable, Sendable {
    public let a: GridCoord
    public let b: GridCoord

    public init(_ p1: GridCoord, _ p2: GridCoord) {
        if p1 <= p2 {
            self.a = p1
            self.b = p2
        } else {
            self.a = p2
            self.b = p1
        }
    }
}

public enum VisualLoopValidators {
    private static func hasRectangularShape(_ grid: [[Int]]) -> Bool {
        guard let width = grid.first?.count, width > 0 else { return false }
        return grid.allSatisfy { $0.count == width }
    }

    private static func isValid(_ coordinate: GridCoord, rows: Int, cols: Int) -> Bool {
        (0..<rows).contains(coordinate.row) && (0..<cols).contains(coordinate.col)
    }

    private static func runLengths(_ line: [Int]) -> [Int] {
        var runs: [Int] = []
        var cur = 0
        for cell in line {
            if cell != 0 {
                cur += 1
            } else if cur > 0 {
                runs.append(cur)
                cur = 0
            }
        }
        if cur > 0 { runs.append(cur) }
        return runs.isEmpty ? [0] : runs
    }

    public static func validateNonogram(
        grid: [[Int]],
        rowClues: [[Int]],
        colClues: [[Int]]
    ) -> ValidationResult {
        var errors: [String] = []
        let rows = grid.count
        let cols = rows > 0 ? grid[0].count : 0
        guard hasRectangularShape(grid), rowClues.count == rows, colClues.count == cols else {
            return ValidationResult(valid: false, errors: ["Nonogram grid/clue dimensions mismatch."])
        }
        guard grid.joined().allSatisfy({ $0 == 0 || $0 == 1 }) else {
            return ValidationResult(valid: false, errors: ["Nonogram cells must be 0 or 1."])
        }
        for r in 0..<rows {
            let expected = rowClues[r].isEmpty ? [0] : rowClues[r]
            if expected != [0] && expected.contains(where: { $0 <= 0 }) {
                errors.append("row \(r) clue values must be positive")
                continue
            }
            if runLengths(grid[r]) != expected { errors.append("row \(r) run mismatch") }
        }
        for c in 0..<cols {
            let expected = colClues[c].isEmpty ? [0] : colClues[c]
            if expected != [0] && expected.contains(where: { $0 <= 0 }) {
                errors.append("col \(c) clue values must be positive")
                continue
            }
            let col = (0..<rows).map { grid[$0][c] }
            if runLengths(col) != expected { errors.append("col \(c) run mismatch") }
        }
        return ValidationResult(valid: errors.isEmpty, errors: errors)
    }

    public static func validateSlitherlink(
        cellClues: [GridCoord: Int],
        edges: [GridEdge]
    ) -> ValidationResult {
        let edgeSet = Set(edges)
        guard !edgeSet.isEmpty else {
            return ValidationResult(valid: false, errors: ["Slitherlink loop cannot be empty"])
        }
        var errors: [String] = []
        guard edgeSet.allSatisfy({ $0.a.row >= 0 && $0.a.col >= 0 && $0.b.row >= 0 && $0.b.col >= 0 }) else {
            return ValidationResult(valid: false, errors: ["Slitherlink coordinates cannot be negative."])
        }
        let maxRow = edgeSet.flatMap { [$0.a.row, $0.b.row] }.max() ?? 0
        let maxCol = edgeSet.flatMap { [$0.a.col, $0.b.col] }.max() ?? 0
        var adj: [GridCoord: [GridCoord]] = [:]
        for e in edgeSet {
            if abs(e.a.row - e.b.row) + abs(e.a.col - e.b.col) != 1 {
                errors.append("non-unit edge \(e.a)-\(e.b)")
            }
            adj[e.a, default: []].append(e.b)
            adj[e.b, default: []].append(e.a)
        }
        for (node, nbrs) in adj where nbrs.count != 2 {
            errors.append("vertex \(node) degree \(nbrs.count) != 2")
        }
        if let start = adj.keys.first {
            var visited: Set<GridCoord> = [start]
            var queue: [GridCoord] = [start]
            var queueIndex = 0
            while queueIndex < queue.count {
                let cur = queue[queueIndex]
                queueIndex += 1
                for nxt in adj[cur, default: []] where !visited.contains(nxt) {
                    visited.insert(nxt)
                    queue.append(nxt)
                }
            }
            if visited.count != adj.count {
                errors.append("edges form multiple disconnected loops")
            }
        }
        for (cell, target) in cellClues {
            let r = cell.row
            let c = cell.col
            guard r >= 0, c >= 0, r < maxRow, c < maxCol else {
                errors.append("cell \(cell) is outside the Slitherlink grid")
                continue
            }
            guard (0...3).contains(target) else {
                errors.append("cell \(cell) clue must be between 0 and 3")
                continue
            }
            let sides = [
                GridEdge(GridCoord(r, c), GridCoord(r, c + 1)),
                GridEdge(GridCoord(r + 1, c), GridCoord(r + 1, c + 1)),
                GridEdge(GridCoord(r, c), GridCoord(r + 1, c)),
                GridEdge(GridCoord(r, c + 1), GridCoord(r + 1, c + 1)),
            ]
            let count = sides.filter { edgeSet.contains($0) }.count
            if count != target { errors.append("cell \(cell) edge count \(count) != \(target)") }
        }
        return ValidationResult(valid: errors.isEmpty, errors: errors)
    }

    public static func validateNurikabe(
        shaded: [[Int]],
        clues: [GridCoord: Int]
    ) -> ValidationResult {
        let rows = shaded.count
        let cols = rows > 0 ? shaded[0].count : 0
        var errors: [String] = []
        guard hasRectangularShape(shaded) else {
            return ValidationResult(valid: false, errors: ["Nurikabe grid must be a non-empty rectangle."])
        }
        guard shaded.joined().allSatisfy({ $0 == 0 || $0 == 1 }) else {
            return ValidationResult(valid: false, errors: ["Nurikabe cells must be 0 or 1."])
        }
        for (pos, clue) in clues where !isValid(pos, rows: rows, cols: cols) || clue < 1 {
            errors.append("Clue at \(pos) has an invalid coordinate or value.")
        }
        guard errors.isEmpty else { return ValidationResult(valid: false, errors: errors) }

        for (pos, clue) in clues where shaded[pos.row][pos.col] != 0 {
            errors.append("Clue \(clue) at Row \(pos.row + 1), Col \(pos.col + 1) cannot be shaded as sea.")
        }

        func neighbors(_ p: GridCoord) -> [GridCoord] {
            [(-1, 0), (1, 0), (0, -1), (0, 1)].compactMap { dr, dc in
                let nr = p.row + dr, nc = p.col + dc
                return (0..<rows).contains(nr) && (0..<cols).contains(nc) ? GridCoord(nr, nc) : nil
            }
        }

        for r in 0..<max(0, rows - 1) {
            for c in 0..<max(0, cols - 1) {
                if shaded[r][c] != 0 && shaded[r + 1][c] != 0 && shaded[r][c + 1] != 0 && shaded[r + 1][c + 1] != 0 {
                    errors.append("2x2 shaded sea block at (\(r),\(c))")
                }
            }
        }

        let sea = Set((0..<rows).flatMap { r in (0..<cols).compactMap { c in shaded[r][c] != 0 ? GridCoord(r, c) : nil } })
        if let start = sea.first {
            var seen: Set<GridCoord> = [start]
            var q = [start]
            var queueIndex = 0
            while queueIndex < q.count {
                let cur = q[queueIndex]
                queueIndex += 1
                for nb in neighbors(cur) where sea.contains(nb) && !seen.contains(nb) {
                    seen.insert(nb)
                    q.append(nb)
                }
            }
            if seen.count != sea.count { errors.append("shaded sea is disconnected") }
        }

        let unshaded = Set((0..<rows).flatMap { r in (0..<cols).compactMap { c in shaded[r][c] == 0 ? GridCoord(r, c) : nil } })
        var visited: Set<GridCoord> = []
        for cell in unshaded where !visited.contains(cell) {
            var comp: [GridCoord] = []
            var q = [cell]
            var queueIndex = 0
            visited.insert(cell)
            while queueIndex < q.count {
                let cur = q[queueIndex]
                queueIndex += 1
                comp.append(cur)
                for nb in neighbors(cur) where unshaded.contains(nb) && !visited.contains(nb) {
                    visited.insert(nb)
                    q.append(nb)
                }
            }
            let compClues = comp.compactMap { clues[$0] }
            if compClues.count != 1 {
                errors.append("island at \(comp[0]) has \(compClues.count) clues")
            } else if comp.count != compClues[0] {
                errors.append("island area \(comp.count) != clue \(compClues[0])")
            }
        }
        return ValidationResult(valid: errors.isEmpty, errors: errors)
    }

    public static func validateHashi(
        islands: [GridCoord: Int],
        bridges: [(a: GridCoord, b: GridCoord, count: Int)]
    ) -> ValidationResult {
        var errors: [String] = []
        for (coord, target) in islands {
            if coord.row < 0 || coord.col < 0 { errors.append("island coordinates cannot be negative") }
            if !(1...8).contains(target) { errors.append("island target must be between 1 and 8") }
        }
        var degrees = Dictionary(uniqueKeysWithValues: islands.keys.map { ($0, 0) })
        var adj: [GridCoord: Set<GridCoord>] = Dictionary(uniqueKeysWithValues: islands.keys.map { ($0, []) })
        var horiz: [(r: Int, c1: Int, c2: Int)] = []
        var vert: [(c: Int, r1: Int, r2: Int)] = []
        var seenEdges = Set<GridEdge>()

        for br in bridges {
            guard islands[br.a] != nil, islands[br.b] != nil else {
                errors.append("bridge references unknown island")
                continue
            }
            if br.a == br.b {
                errors.append("self-loop bridge at \(br.a)")
                continue
            }
            let edge = GridEdge(br.a, br.b)
            if !seenEdges.insert(edge).inserted {
                errors.append("duplicate bridge between \(br.a) and \(br.b)")
                continue
            }
            if br.count != 1 && br.count != 2 { errors.append("bridge count must be 1 or 2") }
            if br.a.row != br.b.row && br.a.col != br.b.col {
                errors.append("bridge must be orthogonal")
                continue
            }
            if br.a.row == br.b.row {
                let c1 = min(br.a.col, br.b.col), c2 = max(br.a.col, br.b.col)
                if islands.keys.contains(where: { $0.row == br.a.row && $0.col > c1 && $0.col < c2 }) {
                    errors.append("bridge jumps over intermediate island on row \(br.a.row)")
                }
                horiz.append((br.a.row, c1, c2))
            } else {
                let r1 = min(br.a.row, br.b.row), r2 = max(br.a.row, br.b.row)
                if islands.keys.contains(where: { $0.col == br.a.col && $0.row > r1 && $0.row < r2 }) {
                    errors.append("bridge jumps over intermediate island on col \(br.a.col)")
                }
                vert.append((br.a.col, r1, r2))
            }
            degrees[br.a, default: 0] += br.count
            degrees[br.b, default: 0] += br.count
            adj[br.a, default: []].insert(br.b)
            adj[br.b, default: []].insert(br.a)
        }

        for h in horiz {
            for v in vert where v.r1 < h.r && h.r < v.r2 && h.c1 < v.c && v.c < h.c2 {
                errors.append("crossing bridges at (\(h.r),\(v.c))")
            }
        }
        for (pos, target) in islands where degrees[pos, default: 0] != target {
            errors.append("island \(pos) degree \(degrees[pos, default: 0]) != \(target)")
        }
        if let start = islands.keys.first {
            var seen: Set<GridCoord> = [start]
            var q = [start]
            var queueIndex = 0
            while queueIndex < q.count {
                let cur = q[queueIndex]
                queueIndex += 1
                for nb in adj[cur, default: []] where !seen.contains(nb) {
                    seen.insert(nb)
                    q.append(nb)
                }
            }
            if seen.count != islands.count { errors.append("Hashi islands disconnected") }
        }
        return ValidationResult(valid: errors.isEmpty, errors: errors)
    }
}
