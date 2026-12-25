import Foundation

public struct PreferenceQuery: Sendable {
    public let vibe: PuzzleVibe?
    public let pace: GridSizePace?
    public let format: PlayFormat?

    public init(vibe: PuzzleVibe? = nil, pace: GridSizePace? = nil, format: PlayFormat? = nil) {
        self.vibe = vibe
        self.pace = pace
        self.format = format
    }
}

public struct RankedPuzzle: Sendable {
    public let puzzle: PuzzleEntry
    public let score: Double
    public let matchedAxes: [String]
}

public struct PreferenceRecommender: Sendable {
    private let catalog: PuzzleCatalog

    public init(catalog: PuzzleCatalog = PuzzleCatalog()) {
        self.catalog = catalog
    }

    public func recommend(
        _ query: PreferenceQuery,
        strict: Bool = false,
        limit: Int? = nil
    ) -> [RankedPuzzle] {
        var results: [RankedPuzzle] = []

        for entry in catalog.entries {
            var score = 0.0
            var matched: [String] = []

            if let vibe = query.vibe {
                if entry.vibes.contains(vibe) {
                    score += 0.45
                    matched.append("vibe")
                } else if strict {
                    continue
                }
            }

            if let pace = query.pace {
                if entry.paces.contains(pace) {
                    score += 0.30
                    matched.append("grid_size_pace")
                } else if strict {
                    continue
                }
            }

            if let format = query.format {
                if entry.formats.contains(format) {
                    score += 0.25
                    matched.append("format")
                } else if strict {
                    continue
                }
            }

            if query.vibe == nil && query.pace == nil && query.format == nil {
                score = 1.0
            }

            if score > 0.0 || strict {
                results.append(RankedPuzzle(puzzle: entry, score: (score * 10000).rounded() / 10000, matchedAxes: matched))
            }
        }

        results.sort { lhs, rhs in
            if lhs.score != rhs.score { return lhs.score > rhs.score }
            if lhs.puzzle.noGuessing != rhs.puzzle.noGuessing { return lhs.puzzle.noGuessing }
            return lhs.puzzle.id < rhs.puzzle.id
        }

        if let limit {
            return Array(results.prefix(limit))
        }
        return results
    }
}
