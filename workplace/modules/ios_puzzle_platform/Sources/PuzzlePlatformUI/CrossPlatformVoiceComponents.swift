import SwiftUI

public enum CrossPlatformVoiceFeedbackState: String, CaseIterable, Identifiable {
    case idle
    case listening
    case confirming
    case working
    case complete
    case unavailable

    public var id: String { rawValue }

    public var spokenLabel: String {
        switch self {
        case .idle: "Ready"
        case .listening: "Listening"
        case .confirming: "Confirming"
        case .working: "Working"
        case .complete: "Complete"
        case .unavailable: "Unavailable"
        }
    }

    fileprivate func color(in palette: CrossPlatformVoicePalette) -> Color {
        switch self {
        case .idle: palette.textSecondary
        case .listening: palette.voiceActive
        case .confirming: palette.statusAttention
        case .working: palette.accentBrand
        case .complete: palette.statusPositive
        case .unavailable: palette.statusNegative
        }
    }
}

public struct CrossPlatformVoiceStatusPill: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public let state: CrossPlatformVoiceFeedbackState

    public init(state: CrossPlatformVoiceFeedbackState) {
        self.state = state
    }

    private var palette: CrossPlatformVoicePalette {
        CrossPlatformVoiceTokens.palette(
            isDark: colorScheme == .dark,
            increasedContrast: colorSchemeContrast == .increased,
        )
    }

    public var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(state.color(in: palette))
                .frame(width: 8, height: 8)
                .accessibilityHidden(true)
            Text(state.spokenLabel)
                .font(.callout.weight(.medium))
                .foregroundStyle(state.color(in: palette))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(palette.surfaceElevated, in: Capsule())
        .overlay {
            Capsule()
                .stroke(state.color(in: palette), lineWidth: colorSchemeContrast == .increased ? 2 : 1)
                .allowsHitTesting(false)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Voice status")
        .accessibilityValue(state.spokenLabel)
        .animation(
            reduceMotion ? nil : .easeInOut(duration: CrossPlatformVoiceTokens.defaultTransitionDuration),
            value: state,
        )
    }
}

public struct CrossPlatformStatusCard: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast

    public let title: String
    public let value: String
    public let supportingText: String?

    public init(title: String, value: String, supportingText: String? = nil) {
        self.title = title
        self.value = value
        self.supportingText = supportingText
    }

    private var palette: CrossPlatformVoicePalette {
        CrossPlatformVoiceTokens.palette(
            isDark: colorScheme == .dark,
            increasedContrast: colorSchemeContrast == .increased,
        )
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(palette.textSecondary)
            Text(value)
                .font(.headline)
                .foregroundStyle(palette.textPrimary)
            if let supportingText {
                Text(supportingText)
                    .font(.body)
                    .foregroundStyle(palette.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(palette.surfaceElevated, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(palette.textSecondary.opacity(colorSchemeContrast == .increased ? 0.9 : 0.35), lineWidth: 1)
                .allowsHitTesting(false)
        }
        .accessibilityElement(children: .combine)
    }
}

public struct CrossPlatformReviewActionCard: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast

    public let title: String
    public let summary: String
    public let confirmLabel: String
    public let editLabel: String
    private let onConfirm: () -> Void
    private let onEdit: () -> Void

    public init(
        title: String,
        summary: String,
        confirmLabel: String,
        editLabel: String,
        onConfirm: @escaping () -> Void,
        onEdit: @escaping () -> Void
    ) {
        self.title = title
        self.summary = summary
        self.confirmLabel = confirmLabel
        self.editLabel = editLabel
        self.onConfirm = onConfirm
        self.onEdit = onEdit
    }

    private var palette: CrossPlatformVoicePalette {
        CrossPlatformVoiceTokens.palette(
            isDark: colorScheme == .dark,
            increasedContrast: colorSchemeContrast == .increased,
        )
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .foregroundStyle(palette.textPrimary)
            Text(summary)
                .font(.body)
                .foregroundStyle(palette.textSecondary)
            ViewThatFits(in: .horizontal) {
                actionButtons(vertical: false)
                actionButtons(vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(palette.surfaceElevated, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(palette.textSecondary.opacity(colorSchemeContrast == .increased ? 0.9 : 0.35), lineWidth: 1)
                .allowsHitTesting(false)
        }
    }

    @ViewBuilder
    private func actionButtons(vertical: Bool) -> some View {
        if vertical {
            VStack(spacing: 10) {
                confirmButton
                editButton
            }
        } else {
            HStack(spacing: 12) {
                confirmButton
                editButton
            }
        }
    }

    private var confirmButton: some View {
        Button(action: onConfirm) {
            Text(confirmLabel)
                .frame(maxWidth: .infinity, minHeight: CrossPlatformVoiceTokens.minimumTapTarget)
        }
        .buttonStyle(.borderedProminent)
        .tint(palette.accentBrand)
    }

    private var editButton: some View {
        Button(action: onEdit) {
            Text(editLabel)
                .frame(maxWidth: .infinity, minHeight: CrossPlatformVoiceTokens.minimumTapTarget)
        }
        .buttonStyle(.bordered)
        .tint(palette.accentBrand)
    }
}

public struct CrossPlatformStepInstructionCard: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast

    public let step: Int
    public let totalSteps: Int
    public let title: String
    public let instruction: String

    public init(step: Int, totalSteps: Int, title: String, instruction: String) {
        precondition(step > 0 && totalSteps >= step)
        self.step = step
        self.totalSteps = totalSteps
        self.title = title
        self.instruction = instruction
    }

    private var palette: CrossPlatformVoicePalette {
        CrossPlatformVoiceTokens.palette(
            isDark: colorScheme == .dark,
            increasedContrast: colorSchemeContrast == .increased,
        )
    }

    public var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(step)/\(totalSteps)")
                .font(.headline.monospacedDigit())
                .foregroundStyle(palette.accentBrand)
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(palette.textPrimary)
                Text(instruction)
                    .font(.body)
                    .foregroundStyle(palette.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(palette.surfaceElevated, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Step \(step) of \(totalSteps). \(title). \(instruction)")
    }
}
