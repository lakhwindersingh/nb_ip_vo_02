import SwiftUI
import PuzzlePlatformKit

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
    public let elapsedSeconds: Int

    public init(puzzleName: String, elapsedSeconds: Int) {
        self.puzzleName = puzzleName
        self.elapsedSeconds = elapsedSeconds
    }

    public var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(puzzleName).font(.headline)
                Text("No-Guessing Mode").font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Text(formattedTime)
                .font(.title3.monospacedDigit().weight(.bold))
        }
        .padding(16)
        .background(PuzzleDesignTokens.surfacePrimaryLight)
        .clipShape(RoundedRectangle(cornerRadius: PuzzleDesignTokens.cardCornerRadius))
    }

    private var formattedTime: String {
        String(format: "%02d:%02d", elapsedSeconds / 60, elapsedSeconds % 60)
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
                .frame(minHeight: PuzzleDesignTokens.minTapTarget)
                .buttonStyle(.borderedProminent)
                .tint(PuzzleDesignTokens.accentBrandLight)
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
            HStack(spacing: 10) {
                Image(systemName: isListening ? "waveform.circle.fill" : "mic.circle.fill")
                    .font(.title2)
                Text(isListening ? "Listening for puzzle or hint..." : "Ask Siri / Voice Hint")
                    .font(.subheadline.weight(.medium))
            }
            .frame(maxWidth: .infinity, minHeight: PuzzleDesignTokens.minTapTarget)
            .padding(.horizontal, 16)
            .background(isListening ? PuzzleDesignTokens.voiceListeningPulse : PuzzleDesignTokens.accentBrandLight)
            .foregroundStyle(.white)
            .clipShape(Capsule())
        }
    }
}
