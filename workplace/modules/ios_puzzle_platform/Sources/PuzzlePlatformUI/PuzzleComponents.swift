import SwiftUI
import PuzzlePlatformKit

private struct PlayableDifficultySelectionKey: EnvironmentKey {
    static let defaultValue: Binding<DifficultyLevel>? = nil
}

private struct PlayablePuzzleDescriptionKey: EnvironmentKey {
    static let defaultValue: String? = nil
}

extension EnvironmentValues {
    var playableDifficultySelection: Binding<DifficultyLevel>? {
        get { self[PlayableDifficultySelectionKey.self] }
        set { self[PlayableDifficultySelectionKey.self] = newValue }
    }

    var playablePuzzleDescription: String? {
        get { self[PlayablePuzzleDescriptionKey.self] }
        set { self[PlayablePuzzleDescriptionKey.self] = newValue }
    }
}

public struct PaceDifficultyBadge: View {
    public let pace: GridSizePace

    public init(pace: GridSizePace) {
        self.pace = pace
    }

    public var body: some View {
        Text(label)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(PuzzleDesignTokens.accentBrandLight.opacity(0.14))
            .foregroundStyle(PuzzleDesignTokens.accentBrandLight)
            .clipShape(Capsule())
    }

    private var label: String {
        switch pace {
        case .quick5MinDaily: "5-Min Daily"
        case .medium15Min: "15-Min Logic"
        case .deepMultiStep: "Deep Multi-Step"
        }
    }
}

public struct LiveSolveTimerCard: View {
    public let puzzleName: String
    @Environment(\.playableDifficultySelection) private var difficultySelection
    @Environment(\.playablePuzzleDescription) private var puzzleDescription
    private let startDate: Date?
    private let staticSeconds: Int?
    private let isPaused: Bool
    private let mistakes: Int?
    private let maxMistakes: Int
    private let hintsRemaining: Int?
    private let maxHints: Int
    private let showsPuzzleInfo: Bool

    public init(puzzleName: String, elapsedSeconds: Int, mistakes: Int? = nil, maxMistakes: Int = 5, hintsRemaining: Int? = nil, maxHints: Int = 5, showsPuzzleInfo: Bool = true) {
        self.puzzleName = puzzleName
        self.startDate = nil
        self.staticSeconds = elapsedSeconds
        self.isPaused = true
        self.mistakes = mistakes
        self.maxMistakes = maxMistakes
        self.hintsRemaining = hintsRemaining
        self.maxHints = maxHints
        self.showsPuzzleInfo = showsPuzzleInfo
    }

    public init(puzzleName: String, startDate: Date, isPaused: Bool = false, frozenSeconds: Int? = nil, mistakes: Int? = nil, maxMistakes: Int = 5, hintsRemaining: Int? = nil, maxHints: Int = 5, showsPuzzleInfo: Bool = true) {
        self.puzzleName = puzzleName
        self.startDate = startDate
        self.staticSeconds = frozenSeconds
        self.isPaused = isPaused
        self.mistakes = mistakes
        self.maxMistakes = maxMistakes
        self.hintsRemaining = hintsRemaining
        self.maxHints = maxHints
        self.showsPuzzleInfo = showsPuzzleInfo
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                if let difficultySelection {
                    Menu {
                        Picker("Difficulty", selection: difficultySelection) {
                            ForEach(DifficultyLevel.allCases) { difficulty in
                                Text(difficulty.displayName).tag(difficulty)
                            }
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "slider.horizontal.3")
                            Text(difficultySelection.wrappedValue.displayName)
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.caption2.weight(.bold))
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(PuzzleDesignTokens.accentBrandLight)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(PuzzleDesignTokens.accentBrandLight.opacity(0.12), in: Capsule())
                        .overlay(Capsule().strokeBorder(PuzzleDesignTokens.accentBrandLight.opacity(0.32), lineWidth: 1))
                    }
                    .accessibilityLabel("Difficulty level, \(difficultySelection.wrappedValue.displayName)")
                } else if showsPuzzleInfo {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(puzzleName).font(.subheadline.weight(.semibold))
                        Text("No-Guessing Mode").font(.caption2).foregroundStyle(.secondary)
                    }
                }
                Spacer(minLength: 0)
                if let mistakes {
                    HStack(spacing: 4) {
                        Image(systemName: mistakes >= maxMistakes ? "xmark.octagon.fill" : "exclamationmark.triangle.fill")
                        Text("\(mistakes)/\(maxMistakes)").monospacedDigit()
                    }
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(mistakes >= maxMistakes ? .red : (mistakes > 0 ? PuzzleDesignTokens.accentGold : .secondary))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 4)
                    .background((mistakes >= maxMistakes ? Color.red : PuzzleDesignTokens.accentBrandLight).opacity(0.08))
                    .clipShape(Capsule())
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Mistakes \(mistakes) of \(maxMistakes)\(mistakes >= maxMistakes ? ", game over" : "")")
                }
                if let hintsRemaining {
                    HStack(spacing: 4) {
                        Image(systemName: "lightbulb.fill")
                        Text("\(max(0, min(hintsRemaining, maxHints)))/\(max(0, maxHints))").monospacedDigit()
                    }
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(hintsRemaining <= 0 ? .red : PuzzleDesignTokens.accentBrandLight)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 4)
                    .background((hintsRemaining <= 0 ? Color.red : PuzzleDesignTokens.accentBrandLight).opacity(0.08))
                    .clipShape(Capsule())
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("Hints remaining \(max(0, min(hintsRemaining, maxHints))) of \(max(0, maxHints))")
                }
                if isPaused || startDate == nil {
                    Text(Self.format(staticSeconds ?? 0))
                        .font(.callout.monospacedDigit().weight(.bold))
                } else if let startDate {
                    TimelineView(.periodic(from: startDate, by: 1)) { context in
                        let secs = max(0, Int(context.date.timeIntervalSince(startDate)))
                        Text(Self.format(secs))
                            .font(.callout.monospacedDigit().weight(.bold))
                    }
                }
            }
            if let puzzleDescription, !puzzleDescription.isEmpty {
                Text(puzzleDescription)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .accessibilityLabel(puzzleDescription)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(Color.secondary.opacity(0.14))
        .clipShape(RoundedRectangle(cornerRadius: PuzzleDesignTokens.cardCornerRadius))
    }

    private static func format(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

public struct MistakeCounterPill: View {
    public let mistakes: Int
    public let maxMistakes: Int

    public init(mistakes: Int, maxMistakes: Int = 5) {
        self.mistakes = mistakes
        self.maxMistakes = maxMistakes
    }

    public var body: some View {
        HStack(spacing: 6) {
            Image(systemName: mistakes >= maxMistakes ? "xmark.octagon.fill" : "exclamationmark.triangle.fill")
                .font(.caption)
                .foregroundStyle(mistakes >= maxMistakes ? .red : (mistakes > 0 ? PuzzleDesignTokens.accentGold : .secondary))
            Text("Mistakes: \(mistakes) / \(maxMistakes)")
                .font(.caption.monospacedDigit().weight(.semibold))
                .foregroundStyle(mistakes >= maxMistakes ? .red : .primary)
            Spacer()
            if mistakes >= maxMistakes {
                Text("Game Over")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(.red)
                    .clipShape(Capsule())
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background((mistakes >= maxMistakes ? Color.red : PuzzleDesignTokens.accentBrandLight).opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .padding(.horizontal)
    }
}

public struct InteractiveTutorialOverlayCard: View {
    public let step: TutorialStep
    public let onConfirmStep: () -> Void

    public init(step: TutorialStep, onConfirmStep: @escaping () -> Void) {
        self.step = step
        self.onConfirmStep = onConfirmStep
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Step \(step.stepIndex): \(step.heuristic)")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(PuzzleDesignTokens.accentBrandLight)
            Text(step.prompt).font(.body)
            Text(step.explanation).font(.caption).foregroundStyle(.secondary)
            Button("Apply Guided Step", action: onConfirmStep)
                .buttonStyle(DokusPrimaryButtonStyle())
        }
        .padding(16)
        .clipShape(RoundedRectangle(cornerRadius: PuzzleDesignTokens.cardCornerRadius))
    }
}

public struct VoiceCommandBar: View {
    public let isListening: Bool
    public let onTapMic: () -> Void

    public init(isListening: Bool, onTapMic: @escaping () -> Void) {
        self.isListening = isListening
        self.onTapMic = onTapMic
    }

    public var body: some View {
        Button(action: onTapMic) {
            HStack(spacing: 8) {
                Image(systemName: isListening ? "waveform.circle.fill" : "mic.circle.fill")
                    .font(.body)
                Text(isListening ? "Listening for puzzle or hint..." : "Ask Siri / Voice Hint")
                    .font(.footnote.weight(.semibold))
            }
            .frame(maxWidth: .infinity, minHeight: 40)
            .padding(.horizontal, 14)
            .background(isListening ? PuzzleDesignTokens.voiceListeningPulse : PuzzleDesignTokens.accentBrandLight)
            .foregroundStyle(.white)
            .clipShape(Capsule())
        }
    }
}
