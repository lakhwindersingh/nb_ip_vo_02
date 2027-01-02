import SwiftUI
import MazeGamesKit
import MazeGamesUI
#if canImport(AppIntents)
import AppIntents
#endif

@MainActor
final class MazeShiftAccessState: ObservableObject {
    @Published var entitlement: MazeEntitlementTier = .free
    @Published var quota = MazeDailyPlayQuotaManager()
    @Published var activeGame: MazeGameEntry?
    @Published var selectedPillar: MazePillar?
    @Published var paywallReason: String?
    @Published var stats: MazeStatsStore
    @Published var campaignProgress: MazeCampaignProgress
    @Published var isProcessingPurchase = false
    @Published var purchaseMessage: String?

    private let storeKit = MazeStoreKitEntitlementService()

    init() {
        let savedStats = MazeStatsStore.load()
        stats = savedStats
        campaignProgress = MazeCampaignProgress.load(
            legacyIntermediateStages: savedStats.byGame.mapValues(\.highestStage)
        )
        Task {
            let refreshed = await storeKit.refreshEntitlements()
            self.entitlement = refreshed
        }
    }

    func launch(_ entry: MazeGameEntry) {
        if quota.recordPlay(for: entry, entitlement: entitlement) {
            activeGame = entry
        } else if entry.tier == .paid {
            paywallReason = "\(entry.name) is a Pro-tier progressive maze. Upgrade to MazeShift Pro to unlock all 20 games."
        } else {
            paywallReason = "All 3 daily free plays used for \(entry.name) today. Upgrade to MazeShift Pro for unlimited stages."
        }
    }

    func recordOutcome(
        entry: MazeGameEntry,
        difficulty: MazeDifficulty,
        campaignStage: Int,
        gameplayStage: Int,
        won: Bool,
        elapsedSeconds: Int
    ) {
        stats.recordMatch(gameID: entry.id, gameName: entry.name, stage: gameplayStage, won: won, elapsedSeconds: elapsedSeconds)
        stats.save()
        if won {
            campaignProgress.recordWin(
                gameID: entry.id,
                difficulty: difficulty,
                completedStage: campaignStage,
                completedGameplayStage: gameplayStage,
                maximumStage: entry.maxCampaignLevels
            )
            campaignProgress.save()
        }
    }

    func upgradeToPro() {
        guard !isProcessingPurchase else { return }
        isProcessingPurchase = true
        Task {
            let res = await storeKit.purchasePro()
            entitlement = res.tier
            purchaseMessage = res.message
            isProcessingPurchase = false
            if res.tier == .pro { paywallReason = nil }
        }
    }

    func restorePurchases() {
        guard !isProcessingPurchase else { return }
        isProcessingPurchase = true
        Task {
            let tier = await storeKit.restorePurchases()
            entitlement = tier
            purchaseMessage = tier == .pro ? "MazeShift Pro restored!" : "No active Pro purchase found."
            isProcessingPurchase = false
            if tier == .pro { paywallReason = nil }
        }
    }
}

@main
struct MazeShiftApp: App {
    @StateObject private var access = MazeShiftAccessState()
    @State private var showSplash = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                MazeShiftMainTabView()
                    .environmentObject(access)
                    .sheet(isPresented: Binding(
                        get: { access.paywallReason != nil },
                        set: { isPresented in if !isPresented { access.paywallReason = nil } }
                    )) {
                        MazeShiftPaywallSheet(message: access.paywallReason ?? "Upgrade to MazeShift Pro to unlock all games.")
                            .environmentObject(access)
                    }

                if showSplash {
                    MazeShiftSplashView()
                        .transition(.opacity)
                        .zIndex(1)
                }
            }
            .task {
                try? await Task.sleep(for: .seconds(1.2))
                withAnimation(.easeOut(duration: 0.3)) { showSplash = false }
            }
        }
    }
}

struct MazeShiftSplashView: View {
    var body: some View {
        ZStack {
            MazeDesignTokens.surfacePrimaryDark.ignoresSafeArea()
            VStack(spacing: 16) {
                Image("MazeShiftHeroBanner")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 320, maxHeight: 200)
                Text("MazeShift")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
                Text("20 Twist-Mechanic Progressive Mazes")
                    .font(.subheadline)
                    .foregroundStyle(MazeDesignTokens.accentGoldBright)
                Image("NeutronBinaryLogoHorizontal")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 28)
                    .padding(.top, 12)
            }
            .padding()
        }
    }
}

struct MazeShiftMainTabView: View {
    @EnvironmentObject private var access: MazeShiftAccessState
    @AppStorage("mazeshift_theme") private var themeRaw = MazeBoardTheme.obsidianSlate.rawValue
    @AppStorage("mazeshift_difficulty") private var difficultyRaw = MazeDifficulty.intermediate.rawValue

    private var selectedDifficulty: MazeDifficulty {
        MazeDifficulty(rawValue: difficultyRaw) ?? .intermediate
    }

    var body: some View {
        TabView {
            catalogTab
                .tabItem { Label("Mazes", systemImage: "square.grid.3x3.topleft.filled") }
            statsTab
                .tabItem { Label("Progress", systemImage: "chart.bar.fill") }
            settingsTab
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
        }
        .fullScreenCover(item: $access.activeGame) { entry in
            NavigationStack {
                let initialStage = access.campaignProgress.currentGameplayStage(
                    gameID: entry.id,
                    difficulty: selectedDifficulty,
                    maximumStage: entry.maxCampaignLevels
                )
                MazeGameRouterView(
                    entry: entry,
                    initialStage: initialStage
                ) { gameplayStage, won, secs in
                    let campaignStage = min(
                        entry.maxCampaignLevels,
                        access.campaignProgress.currentStage(
                            gameID: entry.id,
                            difficulty: selectedDifficulty
                        )
                    )
                    access.recordOutcome(
                        entry: entry,
                        difficulty: selectedDifficulty,
                        campaignStage: campaignStage,
                        gameplayStage: gameplayStage,
                        won: won,
                        elapsedSeconds: secs
                    )
                }
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Catalog") { access.activeGame = nil }
                    }
                }
            }
        }
    }

    private var catalogTab: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if access.entitlement == .free {
                        let freeCount = MazeCatalog.shared.allGames.filter { $0.tier == .free }.count
                        Text("Free Tier • \(freeCount) of \(MazeCatalog.shared.allGames.count) Free Games Available")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.green)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(Color.green.opacity(0.12), in: Capsule())
                            .padding(.horizontal)
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            pillarChip(nil, title: "All 20")
                            ForEach(MazePillar.allCases, id: \.self) { p in
                                pillarChip(p, title: p.rawValue)
                            }
                        }
                        .padding(.horizontal)
                    }

                    let filtered = access.selectedPillar.map { MazeCatalog.shared.games(in: $0) } ?? MazeCatalog.shared.allGames
                    LazyVStack(spacing: 12) {
                        ForEach(filtered) { entry in
                            Button {
                                access.launch(entry)
                            } label: {
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Image(entry.iconAssetName)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 64, height: 64)
                                        Spacer()
                                        if entry.tier == .paid && access.entitlement == .free {
                                            Image(systemName: "lock.fill")
                                                .foregroundStyle(MazeDesignTokens.accentGold)
                                        } else {
                                            let campaignStage = access.campaignProgress.currentStage(
                                                gameID: entry.id,
                                                difficulty: selectedDifficulty
                                            )
                                            Text("\(selectedDifficulty.rawValue) · Lv \(min(entry.maxCampaignLevels, campaignStage))")
                                                .font(.caption2.bold().monospacedDigit())
                                                .padding(.horizontal, 6).padding(.vertical, 2)
                                                .background(Capsule().fill(MazeDesignTokens.accentGold.opacity(0.2)))
                                        }
                                    }
                                    Text(entry.name)
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                        .lineLimit(1)
                                    Text(entry.tagline)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                }
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(RoundedRectangle(cornerRadius: 14).fill(Color.secondary.opacity(0.12)))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("MazeShift")
        }
    }

    private func pillarChip(_ pillar: MazePillar?, title: String) -> some View {
        let selected = access.selectedPillar == pillar
        return Button(title) {
            access.selectedPillar = pillar
        }
        .buttonStyle(MazeSecondaryButtonStyle(tint: selected ? MazeDesignTokens.accentGold : MazeDesignTokens.accentBrandLight))
    }

    private var statsTab: some View {
        NavigationStack {
            List {
                Section("Summary") {
                    LabeledContent("Record", value: access.stats.summaryRatio)
                    LabeledContent("Total Runs", value: "\(access.stats.totalPlayed)")
                }
                Section("Recent History") {
                    ForEach(access.stats.history.prefix(20)) { rec in
                        HStack {
                            Text("\(rec.gameName) (Stage \(rec.stage))")
                            Spacer()
                            Text(rec.won ? "WON • \(rec.elapsedSeconds)s" : "LOST")
                                .font(.caption.bold())
                                .foregroundStyle(rec.won ? MazeDesignTokens.accentEmerald : MazeDesignTokens.accentHazard)
                        }
                    }
                }
            }
            .navigationTitle("Progress")
        }
    }

    private var settingsTab: some View {
        NavigationStack {
            Form {
                Section("Game Difficulty") {
                    Menu {
                        Picker("Level", selection: $difficultyRaw) {
                            ForEach(MazeDifficulty.allCases) { difficulty in
                                Text(difficulty.rawValue).tag(difficulty.rawValue)
                            }
                        }
                    } label: {
                        HStack {
                            Text("Level").foregroundStyle(.primary)
                            Spacer()
                            HStack(spacing: 5) {
                                Image(systemName: "slider.horizontal.3")
                                Text(selectedDifficulty.rawValue)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)
                                Image(systemName: "chevron.up.chevron.down")
                                    .font(.caption2.weight(.bold))
                            }
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(MazeDesignTokens.accentBrandLight)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(MazeDesignTokens.accentBrandLight.opacity(0.12), in: Capsule())
                            .overlay(Capsule().strokeBorder(MazeDesignTokens.accentBrandLight.opacity(0.32), lineWidth: 1))
                        }
                    }
                    Text(selectedDifficulty.guidance)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Section("Board Theme") {
                    Menu {
                        Picker("Surface", selection: $themeRaw) {
                            ForEach(MazeBoardTheme.allCases) { t in
                                Text(t.rawValue).tag(t.rawValue)
                            }
                        }
                    } label: {
                        HStack {
                            Text("Surface").foregroundStyle(.primary)
                            Spacer()
                            HStack(spacing: 5) {
                                Image(systemName: "paintpalette.fill")
                                Text(themeRaw)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)
                                Image(systemName: "chevron.up.chevron.down")
                                    .font(.caption2.weight(.bold))
                            }
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(MazeDesignTokens.accentBrandLight)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(MazeDesignTokens.accentBrandLight.opacity(0.12), in: Capsule())
                            .overlay(Capsule().strokeBorder(MazeDesignTokens.accentBrandLight.opacity(0.32), lineWidth: 1))
                        }
                    }
                }
                Section("MazeShift Pro") {
                    Text("Tier: \(access.entitlement.rawValue.uppercased())")
                    Button("Upgrade to Pro") { access.upgradeToPro() }
                    Button("Restore Purchases") { access.restorePurchases() }
                }
                Section("Privacy & Product Notice") {
                    NavigationLink {
                        MazeShiftPrivacyAndDisclaimersView()
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "lock.shield.fill")
                                .font(.title3)
                                .foregroundStyle(MazeDesignTokens.accentGold)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Privacy, Data & Accessibility Details")
                                    .font(.subheadline.weight(.semibold))
                                Text("Current storage, purchase, and sensory-feedback information")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                Section("About MazeShift") {
                    LabeledContent("Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown")
                    LabeledContent("Game Catalog", value: "\(MazeCatalog.shared.allGames.count) maze games")
                    LabeledContent("Developer", value: "Neutron Binary")
                    LabeledContent("Accessibility", value: "Features vary by game and device")
                }
            }
            .navigationTitle("Settings")
        }
    }
}

struct MazeShiftPaywallSheet: View {
    let message: String
    @EnvironmentObject private var access: MazeShiftAccessState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image(systemName: "crown.fill")
                    .font(.largeTitle)
                    .foregroundStyle(MazeDesignTokens.accentGoldBright)
                Text("MazeShift Pro")
                    .font(.title2.bold())
                Text(message)
                    .multilineTextAlignment(.center)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Button("Unlock All 20 Mazes") { access.upgradeToPro() }
                    .buttonStyle(MazePrimaryButtonStyle(tint: MazeDesignTokens.accentGold))
                Button("Restore Purchases") { access.restorePurchases() }
                    .buttonStyle(MazeSecondaryButtonStyle())
            }
            .padding()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}

#if canImport(AppIntents)
@available(iOS 17.0, *)
struct LaunchMazeGameIntent: AppIntent {
    static let title: LocalizedStringResource = "Open Maze in MazeShift"
    static let openAppWhenRun: Bool = true

    @Parameter(title: "Maze Game")
    var gameName: String?

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let chosen = MazeCatalog.shared.allGames.first {
            guard let query = gameName?.lowercased(), !query.isEmpty else { return true }
            return $0.name.lowercased().contains(query) || $0.id.contains(query)
        } ?? MazeCatalog.shared.allGames[0]
        return .result(dialog: "Opening \(chosen.name) in MazeShift.")
    }
}

@available(iOS 17.0, *)
struct MazeShiftShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: LaunchMazeGameIntent(),
            phrases: [
                "Play a maze in \(.applicationName)",
                "Open \(.applicationName)"
            ],
            shortTitle: "Play MazeShift",
            systemImageName: "square.grid.3x3.topleft.filled"
        )
    }
}
#endif
