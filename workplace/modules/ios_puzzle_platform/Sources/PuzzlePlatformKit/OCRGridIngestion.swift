import Foundation
import SiriFoundationKit

public struct OCRGridIngestionResult: Sendable {
    public let puzzleID: String
    public let grid: [[Int]]
    public let ambiguousCells: [GridCoord]
    public let redactedNotes: String
}

public enum OCRGridIngestion {
    public static func parseGridLines(
        puzzleID: String,
        rawLines: [String],
        rawCaption: String = ""
    ) -> OCRGridIngestionResult {
        var grid: [[Int]] = []
        var ambiguous: [GridCoord] = []

        for (r, line) in rawLines.enumerated() {
            let tokens = line.split(whereSeparator: \.isWhitespace).map(String.init)
            var row: [Int] = []
            for (c, tok) in tokens.enumerated() {
                if let digit = Int(tok), (1...9).contains(digit) {
                    row.append(digit)
                } else if tok == "." || tok == "0" || tok == "_" {
                    row.append(0)
                } else {
                    row.append(0)
                    ambiguous.append(GridCoord(r, c))
                }
            }
            grid.append(row)
        }

        return OCRGridIngestionResult(
            puzzleID: puzzleID,
            grid: grid,
            ambiguousCells: ambiguous,
            redactedNotes: PrivacyRedactor.redact(rawCaption)
        )
    }
}
