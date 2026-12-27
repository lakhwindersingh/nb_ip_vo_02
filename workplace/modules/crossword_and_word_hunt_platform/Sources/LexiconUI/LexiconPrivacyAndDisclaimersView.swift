import SwiftUI
import LexiconKit

public struct LexiconPrivacyAndDisclaimersView: View {
    public let registry: LexiconLegalRegistry
    @State private var selectedCategory: LexiconLegalCategory? = nil
    @State private var expandedSectionIDs: Set<String> = []
    @State private var showCopiedNotice: Bool = false
    @Environment(\.dismiss) private var dismiss

    public init(registry: LexiconLegalRegistry = .shared) {
        self.registry = registry
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                headerCard
                quickAssuranceBadges
                categoryFilterPicker
                sectionsList
                platformFooter
            }
            .padding()
        }
        .navigationTitle("Privacy & Disclaimers")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(LexiconDesignTokens.accentEmerald)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Privacy & Disclaimers")
                        .font(.title2.bold())
                    Text("LexiconForge v\(registry.appVersion) • \(registry.organizationName)")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }

            Text("LexiconForge operates on an offline-first, clean-room context engineering foundation. Your puzzles, gameplay history, and device privacy are safeguarded by design.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: LexiconDesignTokens.cardCornerRadius, style: .continuous)
                .fill(Color.secondary.opacity(0.08))
        )
    }

    private var quickAssuranceBadges: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Guaranteed Platform Standards")
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    assuranceBadge(icon: "iphone.gen3", title: "100% On-Device", color: LexiconDesignTokens.accentBrandLight)
                    assuranceBadge(icon: "antenna.radiowaves.left.and.right.slash", title: "Zero Telemetry", color: LexiconDesignTokens.accentEmerald)
                    assuranceBadge(icon: "hand.raised.fill", title: "No Ads or Trackers", color: LexiconDesignTokens.accentGold)
                    assuranceBadge(icon: "figure.and.child.holdinghands", title: "COPPA & Family Safe", color: LexiconDesignTokens.accentBrandDark)
                    assuranceBadge(icon: "checkmark.seal.fill", title: "Clean-Room Independent", color: LexiconDesignTokens.accentEmerald)
                    assuranceBadge(icon: "heart.text.square.fill", title: "Non-Medical Play", color: LexiconDesignTokens.accentHazard)
                }
            }
        }
    }

    private func assuranceBadge(icon: String, title: String, color: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption.weight(.bold))
            Text(title)
                .font(.caption.weight(.semibold))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule(style: .continuous)
                .fill(color.opacity(0.12))
        )
        .overlay(
            Capsule(style: .continuous)
                .strokeBorder(color.opacity(0.4), lineWidth: 1)
        )
        .foregroundStyle(.primary)
    }

    private var categoryFilterPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                categoryTabButton(title: "All Sections", isSelected: selectedCategory == nil) {
                    selectedCategory = nil
                }

                ForEach(LexiconLegalCategory.allCases) { cat in
                    categoryTabButton(title: cat.rawValue, isSelected: selectedCategory == cat) {
                        selectedCategory = cat
                    }
                }
            }
        }
    }

    private func categoryTabButton(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(isSelected ? .bold : .medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(isSelected ? LexiconDesignTokens.accentEmerald : Color.secondary.opacity(0.12))
                )
                .foregroundStyle(isSelected ? .white : .primary)
        }
        .buttonStyle(.plain)
    }

    private var displayedSections: [LexiconLegalSection] {
        if let cat = selectedCategory {
            return registry.sections(for: cat)
        }
        return registry.sections
    }

    private var sectionsList: some View {
        VStack(spacing: 12) {
            ForEach(displayedSections) { section in
                legalSectionCard(section)
            }
        }
    }

    private func legalSectionCard(_ section: LexiconLegalSection) -> some View {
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
                        .font(.title3.weight(.bold))
                        .foregroundStyle(categoryColor(for: section.category))
                        .frame(width: 28, height: 28)

                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(section.category.rawValue)
                                .font(.caption2.weight(.bold))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(categoryColor(for: section.category).opacity(0.12))
                                .foregroundStyle(categoryColor(for: section.category))
                                .clipShape(Capsule())
                            Spacer()
                            Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.secondary)
                        }

                        Text(section.title)
                            .font(.headline)
                            .foregroundStyle(.primary)

                        Text(section.summary)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isExpanded {
                Divider()
                    .padding(.vertical, 2)

                VStack(alignment: .leading, spacing: 8) {
                    ForEach(section.details, id: \.self) { detail in
                        HStack(alignment: .top, spacing: 8) {
                            Circle()
                                .fill(categoryColor(for: section.category))
                                .frame(width: 5, height: 5)
                                .padding(.top, 6)
                            Text(detail)
                                .font(.footnote)
                                .foregroundStyle(.primary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding(.leading, 40)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: LexiconDesignTokens.cardCornerRadius, style: .continuous)
                .fill(Color.secondary.opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: LexiconDesignTokens.cardCornerRadius, style: .continuous)
                        .strokeBorder(isExpanded ? categoryColor(for: section.category).opacity(0.4) : Color.clear, lineWidth: 1)
                )
        )
    }

    private func categoryColor(for category: LexiconLegalCategory) -> Color {
        switch category {
        case .privacy: return LexiconDesignTokens.accentEmerald
        case .disclaimers: return LexiconDesignTokens.accentGold
        case .compliance: return LexiconDesignTokens.accentBrandLight
        }
    }

    private var platformFooter: some View {
        VStack(spacing: 8) {
            Divider()
                .padding(.vertical, 8)

            Text("LexiconForge Context Engineering Platform")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)

            Text("Effective \(registry.effectiveDate) • Governed by \(registry.organizationName)")
                .font(.caption2)
                .foregroundStyle(.tertiary)

            Text("All 25 game rules, puzzle algorithms, dictionary graphs, and grid layouts are proprietary clean-room property of \(registry.organizationName).")
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
    }
}
