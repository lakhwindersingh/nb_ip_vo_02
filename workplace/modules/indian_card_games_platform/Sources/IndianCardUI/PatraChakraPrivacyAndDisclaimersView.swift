import SwiftUI
import IndianCardKit

public struct PatraChakraPrivacyAndDisclaimersView: View {
    @State private var selectedCategory: PatraChakraLegalCategory = .privacy
    @State private var expandedSectionIDs: Set<String> = []
    @Environment(\.colorScheme) private var colorScheme

    private let registry = PatraChakraLegalRegistry.shared

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                headerBanner
                quickAssuranceBadges
                categorySegmentedPicker
                sectionsList
                platformFooter
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(colorScheme == .dark ? PatraChakraDesignTokens.surfacePrimaryDark : PatraChakraDesignTokens.surfacePrimaryLight)
        .navigationTitle("Privacy & Disclaimers")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private var headerBanner: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "lock.shield.fill")
                    .font(.title2)
                    .foregroundStyle(PatraChakraDesignTokens.accentGold)
                VStack(alignment: .leading, spacing: 2) {
                    Text("PatraChakra Privacy & Legal Notice")
                        .font(.headline.weight(.bold))
                    Text("Version \(registry.appVersion) • Effective \(registry.effectiveDate)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Text("PatraChakra is an independent clean-room card game platform developed by \(registry.organizationName). We adhere to the highest possible standards of player privacy, simulated gaming compliance, and accessibility.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineSpacing(2)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(colorScheme == .dark ? Color.white.opacity(0.06) : Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.primary.opacity(0.08), lineWidth: 1))
    }

    private var quickAssuranceBadges: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Key Assurances")
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    assurancePill(title: "100% On-Device", icon: "iphone")
                    assurancePill(title: "Zero Telemetry", icon: "antenna.radiowaves.left.and.right.slash")
                    assurancePill(title: "Simulated Play Only", icon: "suit.spade.fill")
                    assurancePill(title: "NO Real-Money Gambling", icon: "xmark.shield.fill")
                    assurancePill(title: "COPPA Safe", icon: "figure.2.and.child.holdinghands")
                    assurancePill(title: "Cryptographic RNG", icon: "die.face.5.fill")
                }
            }
        }
    }

    private func assurancePill(title: String, icon: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption2.weight(.bold))
            Text(title)
                .font(.caption2.weight(.semibold))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(PatraChakraDesignTokens.accentBrandLight.opacity(0.12))
        .foregroundStyle(PatraChakraDesignTokens.accentBrandLight)
        .clipShape(Capsule())
    }

    private var categorySegmentedPicker: some View {
        Picker("Category", selection: $selectedCategory) {
            ForEach(PatraChakraLegalCategory.allCases) { category in
                Text(category.rawValue).tag(category)
            }
        }
        .pickerStyle(.segmented)
        .padding(.vertical, 4)
    }

    private var sectionsList: some View {
        VStack(spacing: 12) {
            let activeSections = registry.sections(for: selectedCategory)
            ForEach(activeSections) { section in
                sectionCard(section)
            }
        }
    }

    private func sectionCard(_ section: PatraChakraLegalSection) -> some View {
        let isExpanded = expandedSectionIDs.contains(section.id)

        return VStack(alignment: .leading, spacing: 10) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    if isExpanded {
                        expandedSectionIDs.remove(section.id)
                    } else {
                        expandedSectionIDs.insert(section.id)
                    }
                }
            } label: {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: section.iconName)
                        .font(.title3)
                        .foregroundStyle(PatraChakraDesignTokens.accentGold)
                        .frame(width: 28, height: 28)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(section.title)
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.primary)
                            .multilineTextAlignment(.leading)

                        Text(section.summary)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.leading)
                    }

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up.circle.fill" : "chevron.down.circle")
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)

            if isExpanded {
                Divider()
                    .padding(.vertical, 2)

                VStack(alignment: .leading, spacing: 8) {
                    ForEach(section.details, id: \.self) { bullet in
                        HStack(alignment: .top, spacing: 8) {
                            Circle()
                                .fill(PatraChakraDesignTokens.accentBrandLight)
                                .frame(width: 5, height: 5)
                                .padding(.top, 6)
                            Text(bullet)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(colorScheme == .dark ? Color.white.opacity(0.04) : Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.primary.opacity(0.06), lineWidth: 1))
    }

    private var platformFooter: some View {
        VStack(spacing: 8) {
            Image("NeutronBinaryLogoHorizontal")
                .resizable()
                .scaledToFit()
                .frame(height: 28)
                .opacity(0.85)

            Text("© 2027 Neutron Binary. All rights reserved.")
                .font(.caption2)
                .foregroundStyle(.secondary)

            Text("Clean-room card game software adhering to the highest possible standards.")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 16)
        .padding(.bottom, 24)
    }
}
