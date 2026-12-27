import SwiftUI
import LexiconKit
import LexiconUI
#if canImport(AppIntents)
import AppIntents
#endif

@MainActor
final class LexiconAccessState: ObservableObject {
    @Published var entitlement: LexiconEntitlementTier = .free
    @Published var quota = LexiconDailyQuotaManager()
    @Published var activeGame: LexiconGameEntry? = nil
    @Published var selectedPillar: LexiconPillar? = nil
    @Published var selectedDifficulty: LexiconDifficultyLevel = .intermediate
    @Published var selectedTopic: LexiconTopicPack = .all
    @Published var paywallReason: String? = nil
    @Published var stats: LexiconStatsStore = LexiconStatsStore.load()
    @Published var isProcessingPurchase = false
    @Published var purchaseMessage: String? = nil

    private let storeKit = LexiconStoreKitEntitlementService()

    init() {
        LexiconAppleAICoach.shared.indexGamesInSpotlight()
        Task {
            let refreshed = await storeKit.refreshEntitlements()
            self.entitlement = refreshed
        }
    }

    func launch(_ entry: LexiconGameEntry) {
        if quota.recordPlay(for: entry, entitlement: entitlement) {
            activeGame = entry
        } else if entry.tier == .paid {
            paywallReason = "\(entry.name) is a LexiconForge Pro specialist game. Upgrade to unlock all 25 games and unlimited daily plays."
        } else {
            paywallReason = "All 3 free daily plays used for \(entry.name) today. Upgrade to LexiconForge Pro for unlimited sessions."
        }
    }

    func recordOutcome(entry: LexiconGameEntry, stage: Int, won: Bool, elapsedSeconds: Int) {
        stats.recordMatch(gameID: entry.id, gameName: entry.name, stage: stage, won: won, elapsedSeconds: elapsedSeconds)
        stats.save()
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
            purchaseMessage = tier == .pro ? "LexiconForge Pro restored!" : "No active Pro purchase found."
            isProcessingPurchase = false
            if tier == .pro { paywallReason = nil }
        }
    }
}

private struct LexiconPaywallItem: Identifiable { let id = UUID(); let message: String }

@main
struct LexiconForgeApp: App {
    @StateObject private var access = LexiconAccessState()
    @State private var showSplash = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                LexiconMainTabView()
                    .environmentObject(access)
                    .sheet(item: Binding(
                        get: { access.paywallReason.map { LexiconPaywallItem(message: $0) } },
                        set: { if $0 == nil { access.paywallReason = nil } }
                    )) { item in
                        LexiconPaywallSheet(message: item.message)
                            .environmentObject(access)
                    }

                if showSplash {
                    LexiconSplashView()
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

struct LexiconSplashView: View {
    var body: some View {
        ZStack {
            LexiconDesignTokens.surfacePrimaryDark.ignoresSafeArea()
            VStack(spacing: 16) {
                Image("LexiconForgeHeroBanner")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 320, maxHeight: 200)
                Text("LexiconForge")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
                Text("25 Copyright-Safe Crosswords, Word Hunts & Family Games")
                    .font(.subheadline)
                    .foregroundStyle(LexiconDesignTokens.accentGoldBright)
                Image("NeutronBinaryLogoHorizontal")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 28)
                    .padding(.top, 10)
            }
            .padding()
        }
    }
}

struct LexiconMainTabView: View {
    @EnvironmentObject private var access: LexiconAccessState
    @AppStorage("lexicon_theme") private var themeRaw = LexiconBoardTheme.editorialIvory.rawValue
    @AppStorage("lexicon_large_print") private var largePrint = false

    var body: some View {
        TabView {
            catalogTab
                .tabItem { Label("Puzzles", systemImage: "text.book.closed.fill") }
            dailyWidgetPreviewTab
                .tabItem { Label("Daily & Stats", systemImage: "calendar") }
            settingsTab
                .tabItem { Label("Settings & ADA", systemImage: "accessibility") }
        }
        .fullScreenCover(item: $access.activeGame) { entry in
            NavigationStack {
                let startStage = access.stats.byGame[entry.id]?.highestStage ?? 1
                LexiconGameRouterView(
                    entry: entry,
                    initialStage: min(entry.maxStages, max(1, startStage)),
                    difficulty: access.selectedDifficulty,
                    topic: access.selectedTopic
                ) { stage, won, secs in
                    access.recordOutcome(entry: entry, stage: stage, won: won, elapsedSeconds: secs)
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
                    Picker("Difficulty", selection: $access.selectedDifficulty) {
                        ForEach(LexiconDifficultyLevel.allCases) { lvl in
                            Text(lvl.rawValue).tag(lvl)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(LexiconTopicPack.allCases) { t in
                                let active = access.selectedTopic == t
                                Button(t.rawValue) { access.selectedTopic = t }
                                    .buttonStyle(LexiconSecondaryButtonStyle(tint: active ? LexiconDesignTokens.accentEmerald : LexiconDesignTokens.accentBrandLight))
                            }
                        }
                        .padding(.horizontal)
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            filterButton(nil, label: "All 25")
                            ForEach(LexiconPillar.allCases, id: \.self) { p in
                                filterButton(p, label: p.rawValue)
                            }
                        }
                        .padding(.horizontal)
                    }

                    let filtered = access.selectedPillar.map { WordGameCatalog.shared.games(in: $0) } ?? WordGameCatalog.shared.allGames
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: largePrint ? 240 : 180), spacing: 12)], spacing: 12) {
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
                                            Label("Pro", systemImage: "lock.fill")
                                                .font(.caption.bold())
                                                .foregroundStyle(LexiconDesignTokens.accentGold)
                                        } else {
                                            Text("Lv \(access.stats.byGame[entry.id]?.highestStage ?? 1)")
                                                .font(.caption.bold().monospacedDigit())
                                                .padding(.horizontal, 8).padding(.vertical, 3)
                                                .background(Capsule().fill(LexiconDesignTokens.accentGold.opacity(0.18)))
                                        }
                                    }
                                    Text(entry.name)
                                        .font(largePrint ? .title3.bold() : .headline)
                                        .foregroundStyle(.primary)
                                        .lineLimit(2)
                                    Text(entry.tagline)
                                        .font(largePrint ? .subheadline : .caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(2)
                                }
                                .padding(14)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(RoundedRectangle(cornerRadius: 14).fill(Color.secondary.opacity(0.10)))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("LexiconForge")
        }
    }

    private func filterButton(_ pillar: LexiconPillar?, label: String) -> some View {
        let selected = access.selectedPillar == pillar
        return Button(label) { access.selectedPillar = pillar }
            .buttonStyle(LexiconSecondaryButtonStyle(tint: selected ? LexiconDesignTokens.accentGold : LexiconDesignTokens.accentBrandLight))
    }

    private var dailyWidgetPreviewTab: some View {
        let snap = LexiconDailyWidgetSnapshot.today()
        return NavigationStack {
            List {
                Section("Daily Snapshot (Widget Feed)") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Daily Clue: \(snap.dailyCluePrompt)").font(.headline)
                        Text("Daily Target Wheel Center: \(snap.centerLetter) • \(snap.dailyWheelLetters.joined(separator: " "))")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                }
                Section("Progress Summary") {
                    LabeledContent("Record", value: access.stats.summaryRatio)
                    LabeledContent("Completed Sessions", value: "\(access.stats.totalPlayed)")
                }
                Section("Recent Games") {
                    ForEach(access.stats.history.prefix(15)) { rec in
                        HStack {
                            Text("\(rec.gameName) (Stage \(rec.stage))")
                            Spacer()
                            Text(rec.won ? "SOLVED" : "ENDED")
                                .font(.caption.bold())
                                .foregroundStyle(rec.won ? LexiconDesignTokens.accentEmerald : LexiconDesignTokens.accentHazard)
                        }
                    }
                }
            }
            .navigationTitle("Daily & Stats")
        }
    }

    private var settingsTab: some View {
        NavigationStack {
            Form {
                Section("ADA & Senior Comfort") {
                    Toggle("Large Print Tiles & Text", isOn: $largePrint)
                    Picker("Board Surface Theme", selection: $themeRaw) {
                        ForEach(LexiconBoardTheme.allCases) { t in
                            Text(t.rawValue).tag(t.rawValue)
                        }
                    }
                }
                Section("LexiconForge Pro") {
                    Text("Current Plan: \(access.entitlement.rawValue.uppercased())")
                    Button("Upgrade to Pro") { access.upgradeToPro() }
                    Button("Restore Purchases") { access.restorePurchases() }
                }
            }
            .navigationTitle("Settings & ADA")
        }
    }
}

struct LexiconPaywallSheet: View {
    let message: String
    @EnvironmentObject private var access: LexiconAccessState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image(systemName: "crown.fill")
                    .font(.largeTitle)
                    .foregroundStyle(LexiconDesignTokens.accentGoldBright)
                Text("LexiconForge Pro")
                    .font(.title2.bold())
                Text(message)
                    .multilineTextAlignment(.center)
                    .font(.body)
                    .foregroundStyle(.secondary)
                Button("Unlock All 25 Games") { access.upgradeToPro() }
                    .buttonStyle(LexiconPrimaryButtonStyle(tint: LexiconDesignTokens.accentGold))
                Button("Restore Purchases") { access.restorePurchases() }
                    .buttonStyle(LexiconSecondaryButtonStyle())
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
struct LaunchLexiconPuzzleIntent: AppIntent {
    static let title: LocalizedStringResource = "Open Puzzle in LexiconForge"
    static let openAppWhenRun: Bool = true

    @Parameter(title: "Word Puzzle Name")
    var puzzleName: String?

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let picked = WordGameCatalog.shared.allGames.first {
            guard let q = puzzleName?.lowercased(), !q.isEmpty else { return true }
            return $0.name.lowercased().contains(q) || $0.id.contains(q)
        } ?? WordGameCatalog.shared.allGames[0]
        return .result(dialog: "Opening \(picked.name) in LexiconForge.")
    }
}

@available(iOS 17.0, *)
struct LexiconForgeShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: LaunchLexiconPuzzleIntent(),
            phrases: [
                "Play a crossword in \(.applicationName)",
                "Open \(.applicationName)"
            ],
            shortTitle: "Play LexiconForge",
            systemImageName: "text.book.closed.fill"
        )
    }
}
#endif
