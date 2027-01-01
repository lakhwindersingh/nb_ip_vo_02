import Foundation
import PuzzlePlatformUI
import SpatialPackingKit
import SwiftUI

public struct SpatialPackingPrivacyAndDisclaimersView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast
    private let registry = SpatialPackingLegalRegistry.shared

    private var palette: CrossPlatformVoicePalette {
        CrossPlatformVoiceTokens.palette(
            isDark: colorScheme == .dark,
            increasedContrast: colorSchemeContrast == .increased,
        )
    }

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                CrossPlatformStatusCard(
                    title: "Privacy & Disclaimers",
                    value: "Spatial Form \(registry.appVersion) • Effective \(registry.effectiveDate)",
                    supportingText: "This notice describes the current app build. It is product information, not legal advice or a compliance certification.",
                )
                ForEach(registry.sections) { section in
                    noticeCard(
                        title: section.title,
                        body: ([section.summary] + section.details).joined(separator: " "),
                    )
                }
            }
            .frame(maxWidth: 760, alignment: .leading)
            .padding(16)
            .frame(maxWidth: .infinity)
        }
        .background(palette.surfacePrimary.ignoresSafeArea())
        .navigationTitle("Privacy & Disclaimers")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private func noticeCard(title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundStyle(palette.textPrimary)
            Text(body)
                .font(.body)
                .foregroundStyle(palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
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

public struct SpatialPackingRulesAndCoachView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast

    private var palette: CrossPlatformVoicePalette {
        CrossPlatformVoiceTokens.palette(
            isDark: colorScheme == .dark,
            increasedContrast: colorSchemeContrast == .increased,
        )
    }

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                CrossPlatformStatusCard(
                    title: "Rules & Coach",
                    value: "Exact cell coverage",
                    supportingText: "Every piece must be placed once, stay inside the usable board mask, and avoid overlap.",
                )
                CrossPlatformStepInstructionCard(
                    step: 1,
                    totalSteps: 3,
                    title: "Select and orient",
                    instruction: "Choose a remaining piece. Rotate it, or flip it only when its orientation policy allows reflection.",
                )
                CrossPlatformStepInstructionCard(
                    step: 2,
                    totalSteps: 3,
                    title: "Place by touch or coordinates",
                    instruction: "Tap a legal board cell to filter placements, then choose a row and column from the list. Dragging is optional.",
                )
                CrossPlatformStepInstructionCard(
                    step: 3,
                    totalSteps: 3,
                    title: "Use a solver-backed hint",
                    instruction: "Hints search the current partial state under a finite node budget and can be cancelled. A hint is not a guarantee of uniqueness or historical accuracy.",
                )
                noticeCard(
                    title: "Candidate catalog",
                    body: "Named historical families remain locked until their exact pieces, board mask, legal transforms, and deterministic solution certificate are checked. The 29-pentacube 5×5×5 claim is mathematically impossible.",
                )
            }
            .frame(maxWidth: 760, alignment: .leading)
            .padding(16)
            .frame(maxWidth: .infinity)
        }
        .background(palette.surfacePrimary.ignoresSafeArea())
        .navigationTitle("Rules & Coach")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private func noticeCard(title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundStyle(palette.textPrimary)
            Text(body)
                .font(.body)
                .foregroundStyle(palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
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
