import Foundation
import SiriFoundationKit

public struct VoiceDialogTurn: Sendable {
    public let complete: Bool
    public let missingAxis: String?
    public let prompt: String
    public let options: [String]
    public let recommendations: [String]
}

public struct HeadsetHintOutput: Sendable {
    public let audioMode: AudioMode
    public let speakText: String?
    public let haptic: Bool
    public let bannerText: String
}

public enum VoiceDialogRouter {
    public static func disambiguatePreferences(_ query: PreferenceQuery) -> VoiceDialogTurn {
        if query.vibe == nil {
            return VoiceDialogTurn(
                complete: false,
                missingAxis: "vibe",
                prompt: "What deduction vibe are you in the mood for?",
                options: PuzzleVibe.allCases.map(\.rawValue),
                recommendations: []
            )
        }
        if query.pace == nil {
            return VoiceDialogTurn(
                complete: false,
                missingAxis: "grid_size_pace",
                prompt: "What grid size and pace do you prefer?",
                options: GridSizePace.allCases.map(\.rawValue),
                recommendations: []
            )
        }
        if query.format == nil {
            return VoiceDialogTurn(
                complete: false,
                missingAxis: "format",
                prompt: "Which format do you want to play in?",
                options: PlayFormat.allCases.map(\.rawValue),
                recommendations: []
            )
        }

        let ranked = PreferenceRecommender().recommend(query, strict: false, limit: 3)
        let ids = ranked.map(\.puzzle.id)
        let prompt = ids.isEmpty ? "No matching puzzles found." : "Top matches: \(ids.joined(separator: ", "))."
        return VoiceDialogTurn(complete: true, missingAxis: nil, prompt: prompt, options: [], recommendations: ids)
    }

    public static func synthesizeHeadsetHint(
        _ hintText: String,
        headsetConnected: Bool,
        silentFocusMode: Bool = false
    ) -> HeadsetHintOutput {
        if silentFocusMode {
            return HeadsetHintOutput(audioMode: .silentAirPods, speakText: nil, haptic: true, bannerText: hintText)
        }
        if headsetConnected {
            return HeadsetHintOutput(audioMode: .silentAirPods, speakText: hintText, haptic: true, bannerText: hintText)
        }
        return HeadsetHintOutput(audioMode: .expressive, speakText: hintText, haptic: false, bannerText: hintText)
    }
}
