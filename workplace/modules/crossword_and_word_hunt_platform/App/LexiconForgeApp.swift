import SwiftUI
import LexiconKit
import LexiconUI
#if canImport(AppIntents)
import AppIntents
#endif

@MainActor
final class LexiconAccessState: ObservableObject {
    @Published var storeKitEntitlement: LexiconEntitlementTier = .free
    @Published var quota = LexiconDailyQuotaManager()
    @Published var activeGame: LexiconGameEntry?
    @Published var selectedPillar: LexiconPillar?
    @Published var selectedDifficulty: LexiconDifficultyLevel = .intermediate
    @Published var selectedTopic: LexiconTopicPack = .all
    @Published var paywallReason: String?
    @Published var stats: LexiconStatsStore = LexiconStatsStore.load()
    @Published var isProcessingPurchase = false
    @Published var purchaseMessage: String?
    @Published var purchaseOptions: [LexiconPurchaseOption] = []
    @Published var isLoadingPurchaseOptions = false
#if DEBUG
    @AppStorage(LexiconTestTierMode.storageKey) var testTierRaw = LexiconTestTierMode.live.rawValue {
        didSet { objectWillChange.send() }
    }
#endif

    var effectiveEntitlement: LexiconEntitlementTier {
#if DEBUG
        switch LexiconTestTierMode(rawValue: testTierRaw) ?? .live {
        case .live: return storeKitEntitlement
        case .forceFree: return .free
        case .forcePro: return .pro
        }
#else
        storeKitEntitlement
#endif
    }

    private let storeKit = LexiconStoreKitEntitlementService()

    init() {
        LexiconAppleAICoach.shared.indexGamesInSpotlight()
        Task {
            let refreshed = await storeKit.refreshEntitlements()
            self.storeKitEntitlement = refreshed
        }
    }

    func launch(_ entry: LexiconGameEntry) {
        if quota.recordPlay(for: entry, entitlement: effectiveEntitlement) {
            activeGame = entry
        } else if entry.tier == .paid {
            paywallReason = "\(entry.name) is a LexiconForge Pro specialist game. Upgrade to unlock all \(WordGameCatalog.shared.allGames.count) games and unlimited daily plays."
        } else {
            paywallReason = "All 3 free daily plays used for \(entry.name) today. Upgrade to LexiconForge Pro for unlimited sessions."
        }
    }

    func recordOutcome(entry: LexiconGameEntry, stage: Int, won: Bool, elapsedSeconds: Int) {
        stats.recordMatch(gameID: entry.id, gameName: entry.name, stage: stage, won: won, elapsedSeconds: elapsedSeconds)
        stats.save()
    }

    func loadPurchaseOptions() async {
        guard !isLoadingPurchaseOptions else { return }
        isLoadingPurchaseOptions = true
        purchaseOptions = await storeKit.availablePurchaseOptions()
        isLoadingPurchaseOptions = false
    }

    func purchasePro(productID: String) {
        guard !isProcessingPurchase else { return }
        isProcessingPurchase = true
        Task {
            let res = await storeKit.purchase(productID: productID)
            storeKitEntitlement = res.tier
            purchaseMessage = res.message
            isProcessingPurchase = false
            if effectiveEntitlement == .pro { paywallReason = nil }
        }
    }

    func restorePurchases() {
        guard !isProcessingPurchase else { return }
        isProcessingPurchase = true
        Task {
            let tier = await storeKit.restorePurchases()
            storeKitEntitlement = tier
            purchaseMessage = tier == .pro ? "LexiconForge Pro restored!" : "No active Pro purchase found."
            isProcessingPurchase = false
            if effectiveEntitlement == .pro { paywallReason = nil }
        }
    }
}

@main
struct LexiconForgeApp: App {
    @StateObject private var access = LexiconAccessState()
    @State private var showSplash = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                LexiconMainTabView()
                    .environmentObject(access)
                    .sheet(isPresented: Binding(
                        get: { access.paywallReason != nil },
                        set: { isPresented in if !isPresented { access.paywallReason = nil } }
                    )) {
                        LexiconPaywallSheet(message: access.paywallReason ?? "Upgrade to LexiconForge Pro to unlock all games.")
                            .environmentObject(access)
                    }

                if showSplash {
                    LexiconSplashView()
                        .transition(.opacity)
                        .zIndex(1)
                }
            }
            .task {
                if let capID = ProcessInfo.processInfo.environment["APPSTORE_CAPTURE_GAME"],
                   let entry = WordGameCatalog.shared.entry(for: capID) {
                    showSplash = false
                    access.activeGame = entry
                    return
                }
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
                Text("30 Copyright-Safe Crosswords, Word Hunts & Family Games")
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
                    if access.effectiveEntitlement == .free {
                        let freeCount = WordGameCatalog.shared.allGames.filter { $0.tier == .free }.count
                        Text("Free Tier • \(freeCount) of \(WordGameCatalog.shared.allGames.count) Free Games Available")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.green)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(Color.green.opacity(0.12), in: Capsule())
                            .padding(.horizontal)
                    }

                    HStack(spacing: 10) {
                        Menu {
                            ForEach(LexiconTopicPack.allCases) { t in
                                Button {
                                    access.selectedTopic = t
                                } label: {
                                    if access.selectedTopic == t {
                                        Label(t.rawValue, systemImage: "checkmark")
                                    } else {
                                        Text(t.rawValue)
                                    }
                                }
                            }
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "tag.fill")
                                Text(access.selectedTopic.rawValue)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)
                                Spacer(minLength: 2)
                                Image(systemName: "chevron.up.chevron.down")
                                    .font(.caption2.weight(.bold))
                            }
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(LexiconDesignTokens.accentBrandLight)
                            .padding(.horizontal, 12)
                            .frame(maxWidth: .infinity, minHeight: 40)
                            .background(LexiconDesignTokens.accentBrandLight.opacity(0.12), in: Capsule())
                            .overlay(Capsule().strokeBorder(LexiconDesignTokens.accentBrandLight.opacity(0.32), lineWidth: 1))
                        }
                        .accessibilityLabel("Topic filter: \(access.selectedTopic.rawValue)")

                        Menu {
                            Button {
                                access.selectedPillar = nil
                            } label: {
                                if access.selectedPillar == nil {
                                    Label("All 30", systemImage: "checkmark")
                                } else {
                                    Text("All 30")
                                }
                            }
                            ForEach(LexiconPillar.allCases, id: \.self) { p in
                                Button {
                                    access.selectedPillar = p
                                } label: {
                                    if access.selectedPillar == p {
                                        Label(p.rawValue, systemImage: "checkmark")
                                    } else {
                                        Text(p.rawValue)
                                    }
                                }
                            }
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "square.grid.2x2.fill")
                                Text(access.selectedPillar?.rawValue ?? "All 30")
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)
                                Spacer(minLength: 2)
                                Image(systemName: "chevron.up.chevron.down")
                                    .font(.caption2.weight(.bold))
                            }
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(LexiconDesignTokens.accentBrandLight)
                            .padding(.horizontal, 12)
                            .frame(maxWidth: .infinity, minHeight: 40)
                            .background(LexiconDesignTokens.accentBrandLight.opacity(0.12), in: Capsule())
                            .overlay(Capsule().strokeBorder(LexiconDesignTokens.accentBrandLight.opacity(0.32), lineWidth: 1))
                        }
                        .accessibilityLabel("Category filter: \(access.selectedPillar?.rawValue ?? "All 30")")
                    }
                    .padding(.horizontal)

                    let filtered = access.selectedPillar.map { WordGameCatalog.shared.games(in: $0) } ?? WordGameCatalog.shared.allGames
                    LazyVStack(spacing: 8) {
                        ForEach(filtered) { entry in
                            Button {
                                access.launch(entry)
                            } label: {
                                LexiconCatalogRow(
                                    entry: entry,
                                    largePrint: largePrint,
                                    isLocked: entry.tier == .paid && access.effectiveEntitlement == .free,
                                    stageSummary: stageSummary(for: entry)
                                )
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("\(entry.name), \(entry.tier == .paid ? "Pro game" : "Free game")\(entry.tier == .paid && access.effectiveEntitlement == .free ? ", locked" : ""). \(entry.tagline)")
                            .accessibilityHint(entry.tier == .paid && access.effectiveEntitlement == .free ? "Opens the LexiconForge Pro upgrade sheet." : "Starts this game.")
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .navigationTitle("LexiconForge")
        }
    }

    private func stageSummary(for entry: LexiconGameEntry) -> String {
        let rawStage: Int = access.stats.byGame[entry.id]?.highestStage ?? 1
        let clamped: Int = min(entry.maxStages, max(1, rawStage))
        return "Stage \(clamped)/\(entry.maxStages) • \(access.selectedDifficulty.rawValue)"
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
                Section("Accessibility & Display") {
                    Toggle("Large Print Tiles & Text", isOn: $largePrint)
                    Menu {
                        Picker("Board Surface Theme", selection: $themeRaw) {
                            ForEach(LexiconBoardTheme.allCases) { t in
                                Text(t.rawValue).tag(t.rawValue)
                            }
                        }
                    } label: {
                        HStack {
                            Text("Board Surface Theme").foregroundStyle(.primary)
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
                            .foregroundStyle(LexiconDesignTokens.accentBrandLight)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(LexiconDesignTokens.accentBrandLight.opacity(0.12), in: Capsule())
                            .overlay(Capsule().strokeBorder(LexiconDesignTokens.accentBrandLight.opacity(0.32), lineWidth: 1))
                        }
                    }
                }
                Section("LexiconForge Pro") {
                    Text("Effective Plan: \(access.effectiveEntitlement.rawValue.uppercased())")
#if DEBUG
                    Picker("Tier Testing Mode", selection: $access.testTierRaw) {
                        ForEach(LexiconTestTierMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
#endif
                    Button("View Pro Options") {
                        access.paywallReason = "Unlock all \(WordGameCatalog.shared.allGames.count) games and remove the daily play limit."
                    }
                    Button("Restore Purchases") { access.restorePurchases() }
                }
                Section("Privacy & Product Notice") {
                    NavigationLink {
                        LexiconPrivacyAndDisclaimersView()
                    } label: {
                        Label("Review Privacy & Accessibility Details", systemImage: "lock.shield.fill")
                            .font(.body.weight(.medium))
                    }
                    Text("The notice describes current data handling, purchases, external links, and accessibility behavior.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Section("About LexiconForge") {
                    LabeledContent("Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown")
                    LabeledContent("Game Catalog", value: "\(WordGameCatalog.shared.allGames.count) puzzle types")
                    LabeledContent("Developer", value: "Neutron Binary")
                    LabeledContent("Accessibility", value: "Features vary by game and device")
                }
            }
            .navigationTitle("Settings")
        }
    }
}

private struct LexiconCatalogRow: View {
    let entry: LexiconGameEntry
    let largePrint: Bool
    let isLocked: Bool
    let stageSummary: String

    private var tierColor: Color {
        entry.tier == .paid ? LexiconDesignTokens.accentGold : LexiconDesignTokens.accentEmerald
    }

    private var tierSymbol: String {
        if entry.tier == .free { return "checkmark.circle.fill" }
        return isLocked ? "lock.fill" : "crown.fill"
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(entry.iconAssetName)
                .resizable()
                .scaledToFit()
                .frame(width: 52, height: 52)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.10), lineWidth: 1)
                }
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(entry.name)
                    .font(largePrint ? .title3.bold() : .headline)
                    .foregroundStyle(.primary)
                    .lineLimit(largePrint ? nil : 2)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 6) {
                    Label(entry.tier == .paid ? "PRO" : "FREE", systemImage: tierSymbol)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(tierColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(tierColor.opacity(0.12))
                        .clipShape(Capsule())

                    Text(stageSummary)
                        .font(.caption2.weight(.semibold).monospacedDigit())
                        .foregroundStyle(.secondary)
                }

                Text(entry.tagline)
                    .font(largePrint ? .subheadline : .caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(largePrint ? nil : 2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 2)

            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.secondary.opacity(0.08))
                .overlay {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.07), lineWidth: 1)
                }
        }
        .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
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
                if let status = access.purchaseMessage {
                    Text(status)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                if access.isLoadingPurchaseOptions {
                    ProgressView("Loading App Store price…")
                } else if access.purchaseOptions.isEmpty {
                    Text("The App Store purchase option is currently unavailable. Try again later or restore purchases.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                } else {
                    ForEach(access.purchaseOptions) { option in
                        Button {
                            access.purchasePro(productID: option.id)
                        } label: {
                            HStack(alignment: .center, spacing: 12) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(option.displayName).font(.headline)
                                    Text(option.billingTerms).font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer(minLength: 8)
                                Text(option.displayPrice).font(.headline.monospacedDigit())
                            }
                            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                        }
                        .disabled(access.isProcessingPurchase)
                        .buttonStyle(LexiconPrimaryButtonStyle(tint: LexiconDesignTokens.accentGold))
                    }
                }
                Button("Restore Purchases") { access.restorePurchases() }
                    .buttonStyle(LexiconSecondaryButtonStyle())
                    .disabled(access.isProcessingPurchase)
            }
            .padding()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
        .task { await access.loadPurchaseOptions() }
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
