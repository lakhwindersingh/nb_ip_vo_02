import SwiftUI
import PuzzlePlatformKit
import PuzzlePlatformUI
import SiriFoundationKit

@MainActor
final class AppAccessState: ObservableObject {
    @Published var entitlement: EntitlementTier = .free
    @Published var quota = DailyPlayQuotaManager()
    @Published var selectedDifficulty: DifficultyLevel = .beginner
    @Published var paywallReason: String? = nil
    @Published var activeGame: PuzzleEntry? = nil

    private let storeKit = StoreKit2EntitlementService()

    func launchGame(_ entry: PuzzleEntry) {
        if quota.recordPlay(for: entry, entitlement: entitlement) {
            activeGame = entry
        } else if entry.tier == .paid {
            paywallReason = "\(entry.name) is a Pro-tier puzzle. Upgrade to Pro to unlock all 18 games and unlimited daily plays."
        } else {
            paywallReason = "You have used all 3 free daily plays for \(entry.name) today. Upgrade to Pro for unlimited plays."
        }
    }

    func upgradeToPro() {
        entitlement = .pro
        paywallReason = nil
        Task { await storeKit.unlockPro() }
    }
}

@main
struct PuzzlePlatformApp: App {
    @StateObject private var access = AppAccessState()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(access)
                .sheet(item: Binding(
                    get: { access.paywallReason.map { PaywallItem(message: $0) } },
                    set: { if $0 == nil { access.paywallReason = nil } }
                )) { item in
                    TierPaywallSheet(message: item.message) {
                        access.upgradeToPro()
                    }
                }
        }
    }
}

private struct PaywallItem: Identifiable {
    let id = UUID()
    let message: String
}

struct TierPaywallSheet: View {
    let message: String
    let onUpgrade: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "crown.fill")
                .font(.system(size: 48))
                .foregroundStyle(.yellow)
            Text("Dokus Pro")
                .font(.title2.bold())
            Text(message)
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal)

            VStack(alignment: .leading, spacing: 8) {
                Label("All 18 no-guessing logic puzzle games", systemImage: "checkmark.circle.fill")
                Label("Unlimited plays per day (no 3/day cap)", systemImage: "checkmark.circle.fill")
                Label("Beginner, Intermediate & Expert levels", systemImage: "checkmark.circle.fill")
            }
            .font(.subheadline)

            Button("Upgrade to Pro (StoreKit 2)") {
                onUpgrade()
                dismiss()
            }
            .frame(maxWidth: .infinity, minHeight: PuzzleDesignTokens.minTapTarget)
            .buttonStyle(.borderedProminent)
            .tint(PuzzleDesignTokens.accentBrandLight)
            .padding(.horizontal)

            Button("Stay on Free Tier") {
                dismiss()
            }
            .foregroundStyle(.secondary)

            Text("Dokus • by Neutron Binary")
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .padding(.top, 4)
        }
        .padding()
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            DiscoverPuzzlesView()
                .tabItem {
                    Label("Discover", systemImage: "sparkles")
                }

            PlayHubView()
                .tabItem {
                    Label("Play (18)", systemImage: "gamecontroller")
                }

            RulesAndTutorialsView()
                .tabItem {
                    Label("Rules & Coach", systemImage: "book.closed")
                }
        }
        .tint(PuzzleDesignTokens.accentBrandLight)
    }
}

struct TierAndQuotaBadge: View {
    let entry: PuzzleEntry
    @EnvironmentObject private var access: AppAccessState

    var body: some View {
        HStack(spacing: 6) {
            Text(entry.tier == .free ? "FREE" : "PRO")
                .font(.caption2.bold())
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(entry.tier == .free ? PuzzleDesignTokens.accentBrandLight.opacity(0.14) : PuzzleDesignTokens.accentGold.opacity(0.18))
                .foregroundStyle(entry.tier == .free ? PuzzleDesignTokens.accentBrandLight : PuzzleDesignTokens.accentGold)
                .clipShape(Capsule())

            if let remaining = access.quota.remainingPlays(for: entry, entitlement: access.entitlement), entry.tier == .free {
                Text("\(remaining)/3 left")
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(remaining == 0 ? .red : .secondary)
            }
        }
    }
}

struct DiscoverPuzzlesView: View {
    @EnvironmentObject private var access: AppAccessState
    @State private var selectedVibe: PuzzleVibe? = nil
    @State private var selectedPace: GridSizePace? = nil
    @State private var selectedFormat: PlayFormat? = nil
    @State private var isListening = false
    @State private var voiceBanner: String? = nil

    private let recommender = PreferenceRecommender()

    private var results: [RankedPuzzle] {
        recommender.recommend(PreferenceQuery(vibe: selectedVibe, pace: selectedPace, format: selectedFormat))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Menu("Vibe: \(selectedVibe?.rawValue ?? "Any")") {
                            Button("Any") { selectedVibe = nil }
                            ForEach(PuzzleVibe.allCases, id: \.self) { vibe in
                                Button(vibe.rawValue) { selectedVibe = vibe }
                            }
                        }
                        .buttonStyle(.bordered)

                        Menu("Pace: \(selectedPace?.rawValue ?? "Any")") {
                            Button("Any") { selectedPace = nil }
                            ForEach(GridSizePace.allCases, id: \.self) { pace in
                                Button(pace.rawValue) { selectedPace = pace }
                            }
                        }
                        .buttonStyle(.bordered)

                        Menu("Format: \(selectedFormat?.rawValue ?? "Any")") {
                            Button("Any") { selectedFormat = nil }
                            ForEach(PlayFormat.allCases, id: \.self) { fmt in
                                Button(fmt.rawValue) { selectedFormat = fmt }
                            }
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding(.horizontal)
                }

                if let voiceBanner {
                    Text(voiceBanner)
                        .font(.caption)
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(PuzzleDesignTokens.voiceListeningPulse.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal)
                }

                List(results, id: \.puzzle.id) { item in
                    Button {
                        access.launchGame(item.puzzle)
                    } label: {
                        HStack(spacing: 12) {
                            Image(categoryAssetName(item.puzzle.category))
                                .resizable()
                                .scaledToFill()
                                .frame(width: 48, height: 48)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(item.puzzle.name).font(.headline)
                                    TierAndQuotaBadge(entry: item.puzzle)
                                    Spacer()
                                    if let pace = item.puzzle.paces.first {
                                        PaceDifficultyBadge(pace: pace)
                                    }
                                }
                                Text(item.puzzle.description)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(.plain)
                }

                VoiceCommandBar(isListening: isListening) {
                    isListening.toggle()
                    let turn = VoiceDialogRouter.disambiguatePreferences(
                        PreferenceQuery(vibe: selectedVibe, pace: selectedPace, format: selectedFormat)
                    )
                    voiceBanner = turn.prompt
                }
                .padding(.horizontal)
                .padding(.bottom, 8)
            }
            .navigationTitle("Dokus")
            .navigationDestination(item: $access.activeGame) { entry in
                PlayableGameHostView(entry: entry, level: access.selectedDifficulty)
            }
        }
    }

    private func categoryAssetName(_ category: PuzzleCategory) -> String {
        switch category {
        case .closestNumberGridCousins: "CategoryNumberGrids"
        case .visualLoopLogicGrids: "CategoryVisualLoops"
        case .sudokuVariants, .dailyWebRoutines, .tabletopAndIndies: "CategoryTabletopVariants"
        }
    }
}

struct PlayHubView: View {
    @EnvironmentObject private var access: AppAccessState
    private let catalog = PuzzleCatalog()

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                ZStack(alignment: .bottomLeading) {
                    Image("DokusHeroBanner")
                        .resizable()
                        .scaledToFill()
                        .frame(height: 110)
                        .clipped()
                    LinearGradient(colors: [.clear, .black.opacity(0.75)], startPoint: .top, endPoint: .bottom)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Dokus • 18 No-Guessing Logic Games")
                            .font(.headline.bold())
                            .foregroundStyle(.white)
                        Text("by Neutron Binary")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.68))
                    }
                    .padding(12)
                }
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal)

                HStack {
                    Picker("Level", selection: $access.selectedDifficulty) {
                        ForEach(DifficultyLevel.allCases) { lvl in
                            Text(lvl.displayName).tag(lvl)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text(access.entitlement == .pro ? "PRO" : "FREE")
                        .font(.caption.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(access.entitlement == .pro ? Color.purple.opacity(0.2) : Color.green.opacity(0.2))
                        .clipShape(Capsule())
                }
                .padding(.horizontal)

                List {
                    ForEach(PuzzleCategory.allCases, id: \.self) { category in
                        let items = catalog.entries.filter { $0.category == category }
                        if !items.isEmpty {
                            Section(sectionTitle(category)) {
                                ForEach(items, id: \.id) { entry in
                                    Button {
                                        access.launchGame(entry)
                                    } label: {
                                        HStack {
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(entry.name).font(.headline)
                                                TierAndQuotaBadge(entry: entry)
                                            }
                                            Spacer()
                                            if let pace = entry.paces.first {
                                                PaceDifficultyBadge(pace: pace)
                                            }
                                        }
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Play")
            .navigationDestination(item: $access.activeGame) { entry in
                PlayableGameHostView(entry: entry, level: access.selectedDifficulty)
            }
        }
    }

    private func sectionTitle(_ category: PuzzleCategory) -> String {
        switch category {
        case .closestNumberGridCousins: "Closest Number & Grid Cousins"
        case .visualLoopLogicGrids: "Visual & Loop Logic Grids"
        case .sudokuVariants: "Sudoku Variants"
        case .dailyWebRoutines: "Daily Web Routines"
        case .tabletopAndIndies: "Tabletop & Newer Indies"
        }
    }
}

struct RulesAndTutorialsView: View {
    private let catalog = PuzzleCatalog()
    private let coach = TutorialCoach()
    @State private var selectedID = "classic_sudoku"

    var body: some View {
        NavigationStack {
            List {
                Section("Select Game") {
                    Picker("Game", selection: $selectedID) {
                        ForEach(catalog.entries, id: \.id) { entry in
                            Text(entry.name).tag(entry.id)
                        }
                    }
                }

                if let spec = catalog.rules(for: selectedID) {
                    Section("Rules & Setup") {
                        Text(spec.gridSetup).font(.subheadline)
                        ForEach(spec.winConditions, id: \.self) { win in
                            Label(win, systemImage: "checkmark.circle")
                        }
                        ForEach(spec.forbiddenStates, id: \.self) { bad in
                            Label(bad, systemImage: "xmark.octagon").foregroundStyle(.red)
                        }
                    }

                    Section("No-Guessing Strategy") {
                        ForEach(spec.heuristics, id: \.name) { tip in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(tip.name).font(.headline)
                                Text(tip.description).font(.subheadline).foregroundStyle(.secondary)
                            }
                        }
                    }
                }

                let steps = coach.walkthrough(for: selectedID)
                if !steps.isEmpty {
                    Section("AI Guided Walkthrough") {
                        ForEach(steps) { step in
                            InteractiveTutorialOverlayCard(step: step) {}
                        }
                    }
                }

                Section("Privacy, Disclaimers & About") {
                    NavigationLink("Privacy Policy (On-Device First)") {
                        LegalDocumentView(
                            title: "Privacy Policy",
                            sections: [
                                ("On-Device Processing", "Dokus processes puzzle boards, timers, and Vision OCR scans locally on your device. No raw voice transcripts or camera images leave your device."),
                                ("PII Redaction", "PrivacyRedactor automatically strips email addresses and phone numbers from OCR notes on-device."),
                                ("Zero Ad Tracking", "Dokus contains no third-party advertising SDKs or cross-app tracking identifiers."),
                                ("StoreKit 2 Billing", "Pro tier purchases are handled natively by Apple StoreKit 2; payment details are never shared with Neutron Binary.")
                            ]
                        )
                    }
                    NavigationLink("Disclaimers & Trademarks") {
                        LegalDocumentView(
                            title: "Disclaimers & Notices",
                            sections: [
                                ("Independent Publisher", "KenKen®, NYT Pips, Wordle, Connections, Clues by Sam, Colorku, Tiwanaku, Rondoku, Conceptis Puzzles, PuzzleMix, and Mind Games are trademarks of their respective owners. Dokus and Neutron Binary are not affiliated with or endorsed by these publishers."),
                                ("OCR & Hint Accuracy", "Always verify OCR-scanned clues in the review sheet before solving. Built-in puzzles and AI coach hints are deterministically verified."),
                                ("Free & Pro Tiers", "Free tier includes 9 core games with up to 3 plays per game per day. Dokus Pro unlocks all 18 games and unlimited daily plays.")
                            ]
                        )
                    }
                    HStack {
                        Text("Dokus v1.0")
                        Spacer()
                        Text("by Neutron Binary")
                            .foregroundStyle(.secondary)
                    }
                    .font(.caption)
                }
            }
            .navigationTitle("Rules & Coach")
        }
    }
}

struct LegalDocumentView: View {
    let title: String
    let sections: [(String, String)]

    var body: some View {
        List {
            ForEach(sections, id: \.0) { heading, bodyText in
                Section(heading) {
                    Text(bodyText)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle(title)
    }
}
