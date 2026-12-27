import Foundation

/// Deterministic SplitMix64 generator for reproducible progressive maze stages.
public struct MazeSeedRNG: Codable, Sendable {
    private var state: UInt64

    public init(seed: UInt64) {
        self.state = seed == 0 ? 0x9E37_79B9_7F4A_7C15 : seed
    }

    public mutating func nextUInt64() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }

    public mutating func nextInt(upperBound: Int) -> Int {
        guard upperBound > 0 else { return 0 }
        return Int(nextUInt64() % UInt64(upperBound))
    }

    public mutating func nextDouble() -> Double {
        Double(nextUInt64() >> 11) / Double(1 << 53)
    }

    public mutating func shuffle<T>(_ array: inout [T]) {
        guard array.count > 1 else { return }
        for i in stride(from: array.count - 1, through: 1, by: -1) {
            let j = nextInt(upperBound: i + 1)
            array.swapAt(i, j)
        }
    }
}

/// Canonical 2D integer grid coordinate.
public struct GridCoord: Hashable, Codable, Sendable {
    public var r: Int
    public var c: Int

    public init(_ r: Int, _ c: Int) {
        self.r = r
        self.c = c
    }

    public func manhattan(to other: GridCoord) -> Int {
        abs(r - other.r) + abs(c - other.c)
    }

    public func neighbors(rows: Int, cols: Int) -> [GridCoord] {
        var result: [GridCoord] = []
        if r > 0 { result.append(GridCoord(r - 1, c)) }
        if r + 1 < rows { result.append(GridCoord(r + 1, c)) }
        if c > 0 { result.append(GridCoord(r, c - 1)) }
        if c + 1 < cols { result.append(GridCoord(r, c + 1)) }
        return result
    }
}

public enum MazeDirection: String, CaseIterable, Codable, Sendable {
    case up, down, left, right

    public var dr: Int {
        switch self {
        case .up: -1
        case .down: 1
        case .left, .right: 0
        }
    }

    public var dc: Int {
        switch self {
        case .left: -1
        case .right: 1
        case .up, .down: 0
        }
    }
}

/// Shared BFS / A* connectivity & shortest-path helpers preventing softlocks.
public enum MazePathfinder {
    /// Generates a deterministic connected maze grid (`true` = wall, `false` = open) with braid factor.
    public static func generateMaze(rows: Int, cols: Int, seed: UInt64, extraOpenings: Int = 2) -> [[Bool]] {
        let rCount = max(5, rows)
        let cCount = max(5, cols)
        var walls = Array(repeating: Array(repeating: true, count: cCount), count: rCount)
        var rng = MazeSeedRNG(seed: seed)

        func carve(_ r: Int, _ c: Int) {
            walls[r][c] = false
            var dirs = [(0, 2), (0, -2), (2, 0), (-2, 0)]
            rng.shuffle(&dirs)
            for (dr, dc) in dirs {
                let nr = r + dr
                let nc = c + dc
                if nr >= 0 && nr < rCount && nc >= 0 && nc < cCount && walls[nr][nc] {
                    walls[r + dr / 2][c + dc / 2] = false
                    carve(nr, nc)
                }
            }
        }

        carve(0, 0)
        // Ensure bottom-right exit is reachable even on even dimensions.
        walls[rCount - 1][cCount - 1] = false
        if rCount >= 2 && cCount >= 2 && walls[rCount - 2][cCount - 1] && walls[rCount - 1][cCount - 2] {
            walls[rCount - 1][cCount - 2] = false
        }

        // Add controlled loops/braiding so stealth/brawl/fluid mazes aren't single dead-end corridors.
        for _ in 0..<max(0, extraOpenings) {
            let rr = 1 + rng.nextInt(upperBound: max(1, rCount - 2))
            let cc = 1 + rng.nextInt(upperBound: max(1, cCount - 2))
            if walls[rr][cc] {
                let openN = GridCoord(rr, cc).neighbors(rows: rCount, cols: cCount).filter { !walls[$0.r][$0.c] }.count
                if openN >= 2 { walls[rr][cc] = false }
            }
        }
        return walls
    }

    public static func shortestPath(walls: [[Bool]], from start: GridCoord, to goal: GridCoord) -> [GridCoord]? {
        let rows = walls.count
        let cols = walls.first?.count ?? 0
        guard rows > 0, cols > 0, walls.allSatisfy({ $0.count == cols }),
              start.r >= 0, start.r < rows, start.c >= 0, start.c < cols,
              goal.r >= 0, goal.r < rows, goal.c >= 0, goal.c < cols,
              !walls[start.r][start.c], !walls[goal.r][goal.c] else {
            return nil
        }
        var visited = Array(repeating: Array(repeating: false, count: cols), count: rows)
        var parent: [GridCoord: GridCoord] = [:]
        var queue: [GridCoord] = [start]
        var head = 0
        visited[start.r][start.c] = true

        while head < queue.count {
            let cur = queue[head]
            head += 1
            if cur == goal {
                var path: [GridCoord] = [goal]
                var node = goal
                while let prev = parent[node] {
                    path.append(prev)
                    node = prev
                }
                return path.reversed()
            }
            for next in cur.neighbors(rows: rows, cols: cols) where !visited[next.r][next.c] && !walls[next.r][next.c] {
                visited[next.r][next.c] = true
                parent[next] = cur
                queue.append(next)
            }
        }
        return nil
    }

    public static func isReachable(walls: [[Bool]], from start: GridCoord, to goal: GridCoord) -> Bool {
        shortestPath(walls: walls, from: start, to: goal) != nil
    }
}
