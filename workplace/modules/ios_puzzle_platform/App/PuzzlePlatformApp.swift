import SwiftUI
import PuzzlePlatformKit
import PuzzlePlatformUI
import SiriFoundationKit

@MainActor
final class AppAccessState: ObservableObject {
    @Published var entitlement: EntitlementTier = .pro
    @Published var quota = DailyPlayQuotaManager()
    @Published var selectedDifficulty: DifficultyLevel = .beginner
    @Published var paywallReason: String? = nil
    @Published var activeGame: PuzzleEntry? = nil
    @Published var stats: PlayerStatsStore = PlayerStatsStore.load()

    @Published var isProcessingPurchase = false
    @Published var purchaseStatusMessage: String? = nil

    private let storeKit = StoreKit2EntitlementService(initialTier: .free)

    init() {
        Task { [weak self, storeKit = self.storeKit] in
            await storeKit.startTransactionListener { [weak self] newTier in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    self.entitlement = newTier
                    if newTier == .pro {
                        self.paywallReason = nil
                        self.purchaseStatusMessage = "Payment verified — Udokus Pro activated!"
                    }
                }
            }
            let refreshed = await storeKit.refreshEntitlements()
            guard let self else { return }
            if refreshed == .pro {
                self.entitlement = .pro
            }
        }
    }

    func recordOutcome(entry: PuzzleEntry, level: DifficultyLevel, won: Bool, elapsedSeconds: Int) {
        stats.recordMatch(
            puzzleID: entry.id,
            puzzleName: entry.name,
            level: level,
            won: won,
            elapsedSeconds: elapsedSeconds
        )
        stats.save()
    }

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
        guard !isProcessingPurchase else { return }
        isProcessingPurchase = true
        purchaseStatusMessage = nil
        Task {
            let outcome = await storeKit.purchasePro()
            self.entitlement = outcome.tier
            self.purchaseStatusMessage = outcome.message
            self.isProcessingPurchase = false
            if outcome.tier == .pro {
                self.paywallReason = nil
            }
        }
    }

    func restorePurchases() {
        guard !isProcessingPurchase else { return }
        isProcessingPurchase = true
        Task {
            let tier = await storeKit.restorePurchases()
            self.entitlement = tier
            self.isProcessingPurchase = false
            self.purchaseStatusMessage = tier == .pro
                ? "Purchases restored — Udokus Pro active!"
                : "No active Pro purchase found."
            if tier == .pro {
                self.paywallReason = nil
            }
        }
    }
}

@main
struct PuzzlePlatformApp: App {
    @StateObject private var access = AppAccessState()
    @State private var showSplash = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                MainTabView()
                    .environmentObject(access)
                    .sheet(item: Binding(
                        get: { access.paywallReason.map { PaywallItem(message: $0) } },
                        set: { if $0 == nil { access.paywallReason = nil } }
                    )) { item in
                        TierPaywallSheet(message: item.message)
                            .environmentObject(access)
                    }

                if showSplash {
                    DokusSplashView()
                        .transition(.opacity)
                        .zIndex(1)
                }
            }
            .task {
                if let capID = ProcessInfo.processInfo.environment["APPSTORE_CAPTURE_GAME"],
                   let entry = PuzzleCatalog.shared.entry(for: capID) {
                    showSplash = false
                    access.activeGame = entry
                    return
                }
                try? await Task.sleep(for: .seconds(1.5))
                withAnimation(.easeOut(duration: 0.35)) {
                    showSplash = false
                }
            }
        }
    }
}

struct DokusSplashView: View {
    var body: some View {
        ZStack {
            PuzzleDesignTokens.surfacePrimaryDark.ignoresSafeArea()

            VStack(spacing: 18) {
                Spacer()

                Image("DokusHeroBanner")
                    .resizable()
                    .scaledToFill()
                    .frame(height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(PuzzleDesignTokens.accentBrandDark.opacity(0.35), lineWidth: 1)
                    )
                    .padding(.horizontal, 24)

                VStack(spacing: 6) {
                    Text("Udokus")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text("No-Guessing Logic Puzzles")
                        .font(.subheadline)
                        .foregroundStyle(PuzzleDesignTokens.accentBrandDark)
                }

                Spacer()

                Text("by Neutron Binary")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.55))
                    .padding(.bottom, 28)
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
    @EnvironmentObject private var access: AppAccessState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "crown.fill")
                .font(.system(size: 48))
                .foregroundStyle(.yellow)
            Text("Udokus Pro")
                .font(.title2.bold())
            Text(message)
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal)

            VStack(alignment: .leading, spacing: 8) {
                Label("All 21 no-guessing logic puzzle games", systemImage: "checkmark.circle.fill")
                Label("Unlimited plays per day (no 3/day cap)", systemImage: "checkmark.circle.fill")
                Label("Beginner, Intermediate & Expert levels", systemImage: "checkmark.circle.fill")
                Label("Automatic activation upon StoreKit 2 payment", systemImage: "checkmark.circle.fill")
            }
            .font(.subheadline)

            if let status = access.purchaseStatusMessage {
                Text(status)
                    .font(.caption)
                    .foregroundStyle(access.entitlement == .pro ? .green : .secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Button {
                access.upgradeToPro()
            } label: {
                if access.isProcessingPurchase {
                    ProgressView()
                        .tint(.white)
                        .frame(maxWidth: .infinity)
                } else {
                    Text("Upgrade to Pro (StoreKit 2)")
                        .frame(maxWidth: .infinity)
                }
            }
            .disabled(access.isProcessingPurchase)
            .buttonStyle(DokusPrimaryButtonStyle())
            .padding(.horizontal)

            Button("Restore Purchases") {
                access.restorePurchases()
            }
            .disabled(access.isProcessingPurchase)
            .buttonStyle(DokusSecondaryButtonStyle())

            Button("Stay on Free Tier") {
                dismiss()
            }
            .font(.footnote.weight(.medium))
            .foregroundStyle(.secondary)

            Text("Udokus • by Neutron Binary")
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .padding(.top, 4)
        }
        .padding()
        .onChange(of: access.entitlement) { _, newValue in
            if newValue == .pro { dismiss() }
        }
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

struct DokusTabBanner: View {
    let title: String
    let subtitle: String

    var body: some View {
        ZStack(alignment: .leading) {
            Image("DokusHeroBanner")
                .resizable()
                .scaledToFill()
                .frame(height: 54)
                .clipped()
            LinearGradient(colors: [.black.opacity(0.78), .black.opacity(0.25)], startPoint: .leading, endPoint: .trailing)
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.80))
                }
                Spacer()
                Image("NeutronBinaryIcon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 26, height: 26)
                    .opacity(0.90)
            }
            .padding(.horizontal, 14)
        }
        .frame(height: 54)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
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
            VStack(spacing: 10) {
                DokusTabBanner(title: "Udokus", subtitle: "No-Guessing Logic • by Neutron Binary")

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Menu {
                            Button("Any Vibe") { selectedVibe = nil }
                            ForEach(PuzzleVibe.allCases, id: \.self) { vibe in
                                Button(vibe.displayName) { selectedVibe = vibe }
                            }
                        } label: {
                            Label("Vibe: \(selectedVibe?.displayName ?? "Any")", systemImage: "chevron.down")
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .background(PuzzleDesignTokens.accentBrandLight.opacity(0.11))
                                .foregroundStyle(PuzzleDesignTokens.accentBrandLight)
                                .clipShape(Capsule())
                        }

                        Menu {
                            Button("Any Pace") { selectedPace = nil }
                            ForEach(GridSizePace.allCases, id: \.self) { pace in
                                Button(pace.displayName) { selectedPace = pace }
                            }
                        } label: {
                            Label("Pace: \(selectedPace?.displayName ?? "Any")", systemImage: "chevron.down")
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .background(PuzzleDesignTokens.accentBrandLight.opacity(0.11))
                                .foregroundStyle(PuzzleDesignTokens.accentBrandLight)
                                .clipShape(Capsule())
                        }

                        Menu {
                            Button("Any Format") { selectedFormat = nil }
                            ForEach(PlayFormat.allCases, id: \.self) { fmt in
                                Button(fmt.displayName) { selectedFormat = fmt }
                            }
                        } label: {
                            Label("Format: \(selectedFormat?.displayName ?? "Any")", systemImage: "chevron.down")
                                .font(.caption.weight(.semibold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .background(PuzzleDesignTokens.accentBrandLight.opacity(0.11))
                                .foregroundStyle(PuzzleDesignTokens.accentBrandLight)
                                .clipShape(Capsule())
                        }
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

                List(Array(results.enumerated()), id: \.element.puzzle.id) { idx, item in
                    Button {
                        access.launchGame(item.puzzle)
                    } label: {
                        DokusStripedGameCard(
                            index: idx,
                            title: item.puzzle.name,
                            subtitle: item.puzzle.description,
                            entry: item.puzzle,
                            thumbnailName: "Game_\(item.puzzle.id)"
                        )
                    }
                    .buttonStyle(.plain)
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 5, leading: 14, bottom: 5, trailing: 14))
                }
                .listStyle(.plain)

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
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $access.activeGame) { entry in
                PlayableGameHostView(entry: entry, level: access.selectedDifficulty) { lvl, won, secs in
                    access.recordOutcome(entry: entry, level: lvl, won: won, elapsedSeconds: secs)
                }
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
    private let catalog = PuzzleCatalog.shared

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                DokusTabBanner(title: "Play", subtitle: "\(catalog.entries.count) Logic Games • by Neutron Binary")

                HStack {
                    Picker("Level", selection: $access.selectedDifficulty) {
                        ForEach(DifficultyLevel.allCases) { lvl in
                            Text(lvl.displayName).tag(lvl)
                        }
                    }
                    .pickerStyle(.segmented)

                    NavigationLink {
                        PlayerHistoryView()
                    } label: {
                        Text(access.stats.summaryRatio)
                            .font(.caption.monospacedDigit().bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(PuzzleDesignTokens.accentBrandLight.opacity(0.14))
                            .foregroundStyle(PuzzleDesignTokens.accentBrandLight)
                            .clipShape(Capsule())
                    }
                }
                .padding(.horizontal)

                List {
                    ForEach(PuzzleCategory.allCases, id: \.self) { category in
                        let items = catalog.entries.filter { $0.category == category }
                        if !items.isEmpty {
                            Section {
                                ForEach(Array(items.enumerated()), id: \.element.id) { idx, entry in
                                    Button {
                                        access.launchGame(entry)
                                    } label: {
                                        DokusStripedGameCard(
                                            index: idx,
                                            title: entry.name,
                                            subtitle: nil,
                                            entry: entry,
                                            thumbnailName: "Game_\(entry.id)"
                                        )
                                    }
                                    .buttonStyle(.plain)
                                    .listRowSeparator(.hidden)
                                    .listRowBackground(Color.clear)
                                    .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                                }
                            } header: {
                                Text(sectionTitle(category))
                                    .font(.caption.weight(.bold))
                                    .textCase(.uppercase)
                                    .foregroundStyle(PuzzleDesignTokens.accentBrandLight)
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $access.activeGame) { entry in
                PlayableGameHostView(entry: entry, level: access.selectedDifficulty) { lvl, won, secs in
                    access.recordOutcome(entry: entry, level: lvl, won: won, elapsedSeconds: secs)
                }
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
    @EnvironmentObject private var access: AppAccessState
    private let catalog = PuzzleCatalog.shared
    private let coach = TutorialCoach.shared
    @State private var selectedID = "classic_sudoku"

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                DokusTabBanner(title: "Rules & Coach", subtitle: "Guides, Tutorials & Legal • by Neutron Binary")

                List {
                    Section {
                        Picker("Game", selection: $selectedID) {
                            ForEach(catalog.entries, id: \.id) { entry in
                                Text(entry.name).tag(entry.id)
                            }
                        }
                        .font(.system(.subheadline, design: .rounded).weight(.semibold))
                        .modifier(DokusStripedCardChrome(index: 0))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                    } header: {
                        rulesSectionHeader("Select Game")
                    }

                    if let entry = catalog.entry(for: selectedID), let spec = catalog.rules(for: selectedID) {
                        Section {
                            let steps = [spec.gridSetup] + spec.winConditions + spec.forbiddenStates.map { "Avoid: \($0)" }
                            VStack(alignment: .leading, spacing: 6) {
                                Text("How to Play (Step-by-Step)")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                ForEach(Array(steps.enumerated()), id: \.offset) { sIdx, step in
                                    HStack(alignment: .top, spacing: 6) {
                                        Text("\(sIdx + 1)")
                                            .font(.caption2.monospacedDigit().bold())
                                            .foregroundStyle(.white)
                                            .frame(width: 18, height: 18)
                                            .background(PuzzleDesignTokens.accentBrandLight)
                                            .clipShape(Circle())
                                        Text(step).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(DokusStripedCardChrome(index: 0))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Puzzle Background & Heritage")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                Text("\(entry.name) — \(entry.vibes.map(\.displayName).joined(separator: ", ")) • Grids: \(entry.typicalGridSizes.joined(separator: ", "))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(DokusStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Playable Rules & Conventions")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                Text("Setup: \(spec.gridSetup) Win: \(spec.winConditions.joined(separator: " • "))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(DokusStripedCardChrome(index: 0))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 6) {
                                Text("Winning Strategies")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                ForEach(Array(spec.heuristics.enumerated()), id: \.element.name) { _, tip in
                                    HStack(alignment: .top, spacing: 6) {
                                        Image(systemName: "lightbulb.fill")
                                            .font(.caption2)
                                            .foregroundStyle(PuzzleDesignTokens.accentGold)
                                            .padding(.top, 2)
                                        Text("\(tip.name): \(tip.description)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(DokusStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                        } header: {
                            rulesSectionHeader("Rules, Background & Strategy")
                        }
                    }

                    let steps = coach.walkthrough(for: selectedID)
                    if !steps.isEmpty {
                        Section {
                            ForEach(Array(steps.enumerated()), id: \.element.id) { idx, step in
                                InteractiveTutorialOverlayCard(step: step) {}
                                    .modifier(DokusStripedCardChrome(index: idx))
                                    .listRowSeparator(.hidden)
                                    .listRowBackground(Color.clear)
                                    .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                            }
                        } header: {
                            rulesSectionHeader("AI Guided Walkthrough")
                        }
                    }

                    Section {
                        NavigationLink {
                            LegalDocumentView(
                                title: "Privacy Policy",
                                sections: [
                                    ("1. On-Device Architecture", "Udokus is engineered around local, on-device processing. Your puzzle boards, solve timers, daily streaks, and voice or camera inputs remain on your device by default."),
                                    ("2. Data We Do Not Collect", "No raw voice transcripts leave your device (Siri App Intents & Gemini App Functions run locally). No camera or screenshot OCR images are uploaded to cloud servers. Udokus contains zero third-party ad SDKs or cross-app tracking."),
                                    ("3. On-Device PII Redaction", "Before any OCR caption or diagnostic note is stored locally, PrivacyRedactor automatically strips email addresses and phone numbers on-device."),
                                    ("4. Optional Permissions", "Camera/Photos (only for scanning physical puzzles), Calendar/Reminders (only for scheduling 5-minute daily logic breaks), and Siri/Assistant (only for hands-free discovery and hints)."),
                                    ("5. Local Storage & StoreKit 2", "Game state, pencilmarks, Win:Loss history, and daily 3-play quotas are stored locally. Pro purchases are handled natively by Apple StoreKit 2; Neutron Binary never receives payment card details."),
                                    ("6. App Store Privacy Summary", "Data Not Collected / Data Not Linked to You for core offline gameplay and on-device OCR.")
                                ]
                            )
                        } label: {
                            Text("Privacy Policy")
                                .font(.system(.subheadline, design: .rounded).weight(.bold))
                        }
                        .modifier(DokusStripedCardChrome(index: 0))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                        NavigationLink {
                            LegalDocumentView(
                                title: "Disclaimers & Terms",
                                sections: [
                                    ("1. Third-Party Trademarks & Portals", "KenKen® / CalcuDoku, The New York Times (Pips, Wordle, Connections), Clues by Sam, Colorku, Tiwanaku, Rondoku, Conceptis Puzzles, PuzzleMix, and Mind Games are trademarks of their respective owners. Udokus and Neutron Binary are not affiliated with, endorsed by, or sponsored by these publishers."),
                                    ("2. External Links", "External portal links open in your system browser and are governed by each provider's own terms and privacy policies."),
                                    ("3. Gameplay & OCR Accuracy", "Built-in puzzles, validators, and AI Tutorial Coach hints are deterministically verified. Always review OCR-scanned clues in the diff review sheet before solving."),
                                    ("4. Free & Pro Tier Terms", "Free Tier includes core games with up to 3 plays per game per day. Udokus Pro unlocks all 21 games and unlimited daily plays via StoreKit 2. Subscriptions auto-renew unless canceled at least 24 hours before renewal in App Store settings."),
                                    ("5. As-Is Warranty Disclaimer", "Udokus is provided \"AS IS\" and \"AS AVAILABLE\" without express or implied warranties of merchantability, fitness for a particular purpose, non-infringement, or uninterrupted error-free operation."),
                                    ("6. Limitation of Liability", "To the maximum extent permitted by applicable law, Neutron Binary and its developers shall not be liable for any indirect, incidental, special, consequential, or punitive damages, or loss of data, solve history, or device functionality arising from use of Udokus."),
                                    ("7. Indemnification & Governing Law", "You agree to use Udokus solely for lawful personal entertainment and cognitive training and indemnify Neutron Binary against claims arising from misuse.")
                                ]
                            )
                        } label: {
                            Text("Disclaimers & Terms of Use")
                                .font(.system(.subheadline, design: .rounded).weight(.bold))
                        }
                        .modifier(DokusStripedCardChrome(index: 1))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                    } header: {
                        rulesSectionHeader("Privacy, Disclaimers & Documentation")
                    }
                    NavigationLink("Compliance & Accessibility") {
                        LegalDocumentView(
                            title: "Compliance & Accessibility",
                            sections: [
                                ("WCAG AA & AAA Modes", "Udokus supports WCAG AA (>= 4.5:1) by default and a one-tap AAA High-Contrast mode (>= 7.0:1) on number grids, with 44pt–48pt interactive tap targets."),
                                ("Voice & Silent Headset Policy", "Supports hands-free Siri discovery and silent AirPods/Bluetooth chime mode for distraction-free focus."),
                                ("Publisher Attribution", "Udokus v1.0 • © 2026 Neutron Binary. All core documentation is maintained under workplace/docs/.")
                            ]
                        )
                    }
                    HStack {
                        Text("Tier Mode (Testing)")
                            .font(.system(.subheadline, design: .rounded).weight(.semibold))
                        Spacer()
                        Picker("Tier", selection: $access.entitlement) {
                            Text("Free (3/day)").tag(EntitlementTier.free)
                            Text("Pro (All 21)").tag(EntitlementTier.pro)
                        }
                        .pickerStyle(.segmented)
                        .frame(maxWidth: 190)
                    }
                    .modifier(DokusStripedCardChrome(index: 0))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                    HStack {
                        Text("Udokus v1.0")
                            .font(.system(.caption, design: .rounded).weight(.semibold))
                        Spacer()
                        Text("by Neutron Binary")
                            .foregroundStyle(.secondary)
                    }
                    .font(.caption)
                    .modifier(DokusStripedCardChrome(index: 1))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                    Section {
                        HStack {
                            Spacer()
                            Image("NeutronBinaryLogoHorizontal")
                                .resizable()
                                .scaledToFit()
                                .frame(height: 44)
                                .opacity(0.88)
                            Spacer()
                        }
                        .padding(.vertical, 8)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    }
                }
                .listStyle(.plain)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func rulesSectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.caption.weight(.bold))
            .textCase(.uppercase)
            .foregroundStyle(PuzzleDesignTokens.accentBrandLight)
    }
}

struct DokusStripedCardChrome: ViewModifier {
    let index: Int

    private var stripeColor: Color {
        index.isMultiple(of: 2) ? Color.white : Color(white: 0.56)
    }

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        content
            .padding(.leading, 14)
            .padding(.trailing, 12)
            .padding(.vertical, 10)
            .background {
                ZStack {
                    shape.fill(.ultraThinMaterial)
                    shape.fill(
                        LinearGradient(
                            colors: [
                                stripeColor.opacity(index.isMultiple(of: 2) ? 0.20 : 0.16),
                                stripeColor.opacity(0.05),
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                }
            }
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [stripeColor, stripeColor.opacity(0.75)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 4.5)
            }
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(stripeColor.opacity(0.22))
                    .frame(height: 1.5)
            }
            .overlay {
                shape.strokeBorder(
                    LinearGradient(
                        colors: [Color.white.opacity(0.55), stripeColor.opacity(0.25)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )
            }
            .clipShape(shape)
            .shadow(color: Color.black.opacity(0.07), radius: 3, x: 0, y: 2)
    }
}

struct LegalDocumentView: View {
    let title: String
    let sections: [(String, String)]

    var body: some View {
        VStack(spacing: 8) {
            DokusTabBanner(title: title, subtitle: "Documentation • by Neutron Binary")

            List {
                ForEach(Array(sections.enumerated()), id: \.element.0) { idx, section in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(section.0)
                            .font(.system(.subheadline, design: .rounded).weight(.bold))
                            .foregroundStyle(.primary)
                            .shadow(
                                color: (idx.isMultiple(of: 2) ? PuzzleDesignTokens.accentBrandLight : PuzzleDesignTokens.accentGold).opacity(0.18),
                                radius: 0.5,
                                x: 0,
                                y: 1
                            )
                        Text(section.1)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .modifier(DokusStripedCardChrome(index: idx))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 5, leading: 14, bottom: 5, trailing: 14))
                }
            }
            .listStyle(.plain)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct PlayerHistoryView: View {
    @EnvironmentObject private var access: AppAccessState

    var body: some View {
        List {
            Section("Overall Record") {
                HStack {
                    Text("Wins : Losses")
                    Spacer()
                    Text(access.stats.summaryRatio)
                        .font(.headline.monospacedDigit())
                }
                HStack {
                    Text("Total Games Played")
                    Spacer()
                    Text("\(access.stats.totalPlayed)")
                        .font(.subheadline.monospacedDigit())
                }
            }

            if !access.stats.byGame.isEmpty {
                Section("By Game") {
                    ForEach(access.stats.byGame.keys.sorted(), id: \.self) { id in
                        if let rec = access.stats.byGame[id] {
                            HStack {
                                Text(id.replacingOccurrences(of: "_", with: " ").capitalized)
                                Spacer()
                                Text("\(rec.wins)W : \(rec.losses)L (\(rec.winRatePercent)%)")
                                    .font(.caption.monospacedDigit())
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }

            Section("Recent Match History") {
                if access.stats.history.isEmpty {
                    Text("No completed or forfeited games yet.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(access.stats.history) { item in
                        HStack {
                            Image(systemName: item.won ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .foregroundStyle(item.won ? .green : .red)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(item.puzzleName) • \(item.level.displayName)")
                                    .font(.subheadline.bold())
                                Text(item.won ? "Won in \(item.elapsedSeconds)s" : "Forfeited after \(item.elapsedSeconds)s")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Win : Loss History")
    }
}

struct DokusStripedGameCard: View {
    let index: Int
    let title: String
    let subtitle: String?
    let entry: PuzzleEntry
    let thumbnailName: String?

    var body: some View {
        HStack(spacing: 10) {
            if let thumbnailName {
                Image(thumbnailName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 36, height: 36)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(Color.white.opacity(0.45), lineWidth: 1)
                    )
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                    .foregroundStyle(.primary)
                TierAndQuotaBadge(entry: entry)
                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
            Spacer()
            if let pace = entry.paces.first {
                Text(pace.displayName)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .modifier(DokusStripedCardChrome(index: index))
    }
}
