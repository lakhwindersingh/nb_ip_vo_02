import SwiftUI
import IndianGamesKit
import IndianGamesUI

#if DEBUG
enum PasaCowrieTestTierMode: String, CaseIterable {
    case storeKit = "StoreKit"
    case free = "Free (Test)"
    case pro = "Pro (Test)"
}
#endif

@MainActor
final class PasaCowrieAccessState: ObservableObject {
    @Published private(set) var entitlement: EntitlementTier = .free
#if DEBUG
    @Published var testTierMode: PasaCowrieTestTierMode = .storeKit
#endif
    @Published var quota = DailyPlayQuotaManager()
    @Published var selectedDifficulty: DifficultyLevel = .beginner
    @Published var paywallReason: String?
    @Published var activeGame: IndianGameEntry?
    @Published var stats: PlayerStatsStore = PlayerStatsStore.load()
    @Published var isProcessingPurchase = false
    @Published var purchaseStatusMessage: String?
    @Published var purchaseOptions: [PasaCowriePurchaseOption] = []
    @Published var isLoadingPurchaseOptions = false

    private let storeKit = StoreKit2EntitlementService()

    var effectiveEntitlement: EntitlementTier {
#if DEBUG
        switch testTierMode {
        case .storeKit: return entitlement
        case .free: return .free
        case .pro: return .pro
        }
#else
        entitlement
#endif
    }

    init() {
        Task { [weak self, storeKit = self.storeKit] in
            await storeKit.startTransactionListener { [weak self] newTier in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    self.entitlement = newTier
                    if newTier == .pro {
                        self.paywallReason = nil
                        self.purchaseStatusMessage = "Payment verified — PasaCowrie Pro activated!"
                    } else {
                        self.purchaseStatusMessage = "No active Pro purchase found."
                    }
                }
            }
            let refreshed = await storeKit.refreshEntitlements()
            guard let self else { return }
            self.entitlement = refreshed
        }
    }

    func recordOutcome(entry: IndianGameEntry, level: DifficultyLevel, won: Bool, elapsedSeconds: Int) {
        stats.recordMatch(puzzleID: entry.id, puzzleName: entry.name, level: level, won: won, elapsedSeconds: elapsedSeconds)
        stats.save()
    }

    func launchGame(_ entry: IndianGameEntry) {
        if quota.recordPlay(for: entry, entitlement: effectiveEntitlement) {
            activeGame = entry
        } else if entry.tier == .paid {
            paywallReason = "\(entry.name) is a Pro-tier heritage game. Upgrade to Pro to unlock all \(IndianCatalog.shared.entries.count) games."
        } else {
            paywallReason = "You have used all 3 free daily plays for \(entry.name) today. Upgrade to Pro for unlimited plays."
        }
    }

    func loadPurchaseOptions() async {
        guard !isLoadingPurchaseOptions else { return }
        isLoadingPurchaseOptions = true
        purchaseOptions = await storeKit.availableProProducts()
        isLoadingPurchaseOptions = false
    }

    func upgradeToPro(productID: String) {
        guard !isProcessingPurchase else { return }
        isProcessingPurchase = true
        purchaseStatusMessage = nil
        Task {
            let outcome = await storeKit.purchase(productID: productID)
            self.entitlement = outcome.tier
            self.purchaseStatusMessage = outcome.message
            self.isProcessingPurchase = false
            if outcome.tier == .pro { self.paywallReason = nil }
        }
    }

    func restorePurchases() {
        guard !isProcessingPurchase else { return }
        isProcessingPurchase = true
        Task {
            let tier = await storeKit.restorePurchases()
            self.entitlement = tier
            self.isProcessingPurchase = false
            self.purchaseStatusMessage = tier == .pro ? "Purchases restored — PasaCowrie Pro active!" : "No active Pro purchase found."
            if tier == .pro { self.paywallReason = nil }
        }
    }
}

@main
struct PasaCowrieApp: App {
    @StateObject private var access = PasaCowrieAccessState()
    @State private var showSplash = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                PasaCowrieMainTabView()
                    .environmentObject(access)
                    .sheet(isPresented: Binding(
                        get: { access.paywallReason != nil },
                        set: { isPresented in if !isPresented { access.paywallReason = nil } }
                    )) {
                        PasaCowriePaywallSheet(message: access.paywallReason ?? "Upgrade to PasaCowrie Pro to unlock all games.")
                            .environmentObject(access)
                    }

                if showSplash {
                    PasaCowrieSplashView()
                        .transition(.opacity)
                        .zIndex(1)
                }
            }
            .task {
                if let capID = ProcessInfo.processInfo.environment["APPSTORE_CAPTURE_GAME"],
                   let entry = IndianCatalog.shared.entry(for: capID) {
                    showSplash = false
                    access.activeGame = entry
                    return
                }
                try? await Task.sleep(for: .seconds(1.5))
                withAnimation(.easeOut(duration: 0.35)) { showSplash = false }
            }
        }
    }
}

struct PasaCowrieSplashView: View {
    var body: some View {
        ZStack {
            PasaCowrieDesignTokens.surfacePrimaryDark.ignoresSafeArea()
            VStack(spacing: 18) {
                Spacer()
                Image("PasaCowrieHeroBanner")
                    .resizable().scaledToFill().allowsHitTesting(false).frame(height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(PasaCowrieDesignTokens.accentBrandDark.opacity(0.35), lineWidth: 1))
                    .padding(.horizontal, 24)
                VStack(spacing: 6) {
                    Text("PasaCowrie").font(.system(size: 34, weight: .bold, design: .rounded)).foregroundStyle(.white)
                    Text("Indian Heritage Board & War Games").font(.subheadline).foregroundStyle(PasaCowrieDesignTokens.accentBrandDark)
                }
                Spacer()
                Text("by Neutron Binary").font(.caption2).foregroundStyle(.white.opacity(0.55)).padding(.bottom, 28)
            }
        }
    }
}

struct PasaCowrieMainTabView: View {
    var body: some View {
        TabView {
            PasaCowrieDiscoverView().tabItem { Label("PasaCowrie", systemImage: "crown.fill") }
            PasaCowriePlayHubView().tabItem { Label("Play", systemImage: "play.circle.fill") }
            PasaCowrieRulesHistoryView().tabItem { Label("Rules & History", systemImage: "book.closed.fill") }
        }
    }
}

struct PasaCowrieDiscoverView: View {
    @EnvironmentObject private var access: PasaCowrieAccessState
    @AppStorage("pasacowrie.favoriteGameIDs.v1") private var favoriteIDsStorage = ""
    private let catalog = IndianCatalog.shared

    private var favoriteIDs: Set<String> { Set(favoriteIDsStorage.split(separator: ",").map(String.init)) }

    private var recentEntries: [IndianGameEntry] {
        var seen = Set<String>()
        return Array(access.stats.history.compactMap { record in
            guard seen.insert(record.puzzleID).inserted else { return nil }
            return catalog.entry(for: record.puzzleID)
        }.prefix(3))
    }

    private var favoriteEntries: [IndianGameEntry] {
        catalog.entries.filter { favoriteIDs.contains($0.id) }
    }

    private var featuredEntries: [IndianGameEntry] {
        let excluded = Set(recentEntries.map(\.id) + favoriteEntries.map(\.id))
        return Array(catalog.entries.filter { !excluded.contains($0.id) }.prefix(4))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                PasaCowrieTabBanner(title: "PasaCowrie", subtitle: "\(catalog.entries.count) Indian Board & War Games • by Neutron Binary")

                if access.effectiveEntitlement == .free {
                    let freeCount = catalog.entries.filter { $0.tier == .free }.count
                    Text("Free Tier • \(freeCount) of \(catalog.entries.count) Free Games Available")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.green)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color.green.opacity(0.12), in: Capsule())
                }

                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        if !recentEntries.isEmpty {
                            Text("Recent Games").font(.headline)
                            ForEach(Array(recentEntries.enumerated()), id: \.element.id) { index, entry in
                                PasaCowrieCatalogGameRow(favoriteIDsStorage: $favoriteIDsStorage, entry: entry, index: index)
                            }
                        }

                        Text("Favorites").font(.headline)
                        if favoriteEntries.isEmpty {
                            Text("Star games in Play to keep them here.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)
                                .modifier(PasaCowrieStripedCardChrome(index: 0))
                        } else {
                            ForEach(Array(favoriteEntries.enumerated()), id: \.element.id) { index, entry in
                                PasaCowrieCatalogGameRow(favoriteIDsStorage: $favoriteIDsStorage, entry: entry, index: index)
                            }
                        }

                        Text("Featured Games").font(.headline)
                        ForEach(Array(featuredEntries.enumerated()), id: \.element.id) { index, entry in
                            PasaCowrieCatalogGameRow(favoriteIDsStorage: $favoriteIDsStorage, entry: entry, index: index)
                        }

                        NavigationLink {
                            PasaCowrieMatchHistoryView()
                        } label: {
                            Label("View Match History", systemImage: "clock.arrow.circlepath")
                                .frame(maxWidth: .infinity, minHeight: 44)
                        }
                        .buttonStyle(PasaCowrieSecondaryButtonStyle())
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 24)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $access.activeGame) { entry in
                PasaCowrieGameHostView(entry: entry, level: access.selectedDifficulty) { lvl, won, secs in
                    access.recordOutcome(entry: entry, level: lvl, won: won, elapsedSeconds: secs)
                }
            }
        }
    }
}

struct PasaCowriePlayHubView: View {
    @EnvironmentObject private var access: PasaCowrieAccessState
    @AppStorage("pasacowrie.favoriteGameIDs.v1") private var favoriteIDsStorage = ""
    @State private var searchText = ""
    @State private var selectedCategory: IndianGameCategory?
    @State private var showFavoritesOnly = false
    private let catalog = IndianCatalog.shared

    private var favoriteIDs: Set<String> { Set(favoriteIDsStorage.split(separator: ",").map(String.init)) }

    private var filteredEntries: [IndianGameEntry] {
        catalog.entries.filter { entry in
            let matchesCategory = selectedCategory == nil || entry.category == selectedCategory
            let matchesSearch = searchText.isEmpty
                || entry.name.localizedCaseInsensitiveContains(searchText)
                || entry.summary.localizedCaseInsensitiveContains(searchText)
                || entry.region.localizedCaseInsensitiveContains(searchText)
            return matchesCategory && matchesSearch && (!showFavoritesOnly || favoriteIDs.contains(entry.id))
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                PasaCowrieTabBanner(title: "Play", subtitle: "\(catalog.entries.count) Heritage Games • by Neutron Binary")

                HStack {
                    Text("Traditional Heritage Rules")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                    Spacer()
                    NavigationLink {
                        PasaCowrieMatchHistoryView()
                    } label: {
                        Text(access.stats.summaryRatio)
                            .font(.caption.monospacedDigit().bold())
                            .padding(.horizontal, 8).padding(.vertical, 5)
                            .background(PasaCowrieDesignTokens.accentBrandLight.opacity(0.14))
                            .foregroundStyle(PasaCowrieDesignTokens.accentBrandLight)
                            .clipShape(Capsule())
                    }
                }
                .padding(.horizontal)

                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                    TextField("Search games or traditions", text: $searchText)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .accessibilityLabel("Search PasaCowrie games")
                    if !searchText.isEmpty {
                        Button("Clear search") { searchText = "" }
                            .labelStyle(.iconOnly)
                            .accessibilityLabel("Clear search")
                    }
                }
                .padding(.horizontal, 12)
                .frame(minHeight: 44)
                .background(.secondary.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal, 14)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Button("All (\(catalog.entries.count))") { selectedCategory = nil }
                            .buttonStyle(PasaCowrieSecondaryButtonStyle(isActive: selectedCategory == nil))
                        ForEach(IndianGameCategory.allCases, id: \.self) { category in
                            Button(category.displayName) { selectedCategory = category }
                                .buttonStyle(PasaCowrieSecondaryButtonStyle(isActive: selectedCategory == category))
                        }
                        Button {
                            showFavoritesOnly.toggle()
                        } label: {
                            Label("Favorites", systemImage: showFavoritesOnly ? "star.fill" : "star")
                        }
                        .buttonStyle(PasaCowrieSecondaryButtonStyle(isActive: showFavoritesOnly))
                        .accessibilityValue(showFavoritesOnly ? "Showing favorites only" : "Showing all games")
                    }
                    .padding(.horizontal)
                }

                List {
                    ForEach(IndianGameCategory.allCases, id: \.self) { cat in
                        let items = filteredEntries.filter { $0.category == cat }
                        if !items.isEmpty {
                            Section {
                            ForEach(Array(items.enumerated()), id: \.element.id) { idx, entry in
                                PasaCowrieCatalogGameRow(favoriteIDsStorage: $favoriteIDsStorage, entry: entry, index: idx)
                                .listRowSeparator(.hidden).listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                            }
                            } header: {
                                Text(cat.displayName).font(.caption.weight(.bold)).textCase(.uppercase).foregroundStyle(PasaCowrieDesignTokens.accentBrandLight)
                            }
                        }
                    }
                    if filteredEntries.isEmpty {
                        ContentUnavailableView(showFavoritesOnly ? "No Favorites Yet" : "No Matching Games", systemImage: "magnifyingglass", description: Text(showFavoritesOnly ? "Star games to save them here." : "Try another title or region."))
                    }
                }
                .listStyle(.plain)
                .scrollDismissesKeyboard(.interactively)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $access.activeGame) { entry in
                PasaCowrieGameHostView(entry: entry, level: access.selectedDifficulty) { lvl, won, secs in
                    access.recordOutcome(entry: entry, level: lvl, won: won, elapsedSeconds: secs)
                }
            }
        }
    }
}

private struct PasaCowrieCatalogGameRow: View {
    @EnvironmentObject private var access: PasaCowrieAccessState
    @Binding var favoriteIDsStorage: String
    let entry: IndianGameEntry
    let index: Int

    private var favoriteIDs: Set<String> { Set(favoriteIDsStorage.split(separator: ",").map(String.init)) }
    private var remainingFreePlays: Int? {
        guard access.effectiveEntitlement == .free, entry.tier == .free else { return nil }
        return access.quota.remainingPlays(for: entry, entitlement: .free)
    }
    private var stageSummary: String {
        "\(entry.region) · Stage \(IndianGameCampaignProgress.load().currentStage(gameID: entry.id, difficulty: access.selectedDifficulty))/\(IndianGameCampaignProgress.maximumStage) · \(access.selectedDifficulty.displayName)"
    }

    var body: some View {
        let stageStatus = stageSummary
        HStack(spacing: 8) {
            Button {
                access.launchGame(entry)
            } label: {
                HStack(spacing: 10) {
                    Image("Game_\(entry.id)")
                        .resizable().scaledToFill().frame(width: 44, height: 44)
                        .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(Color.white.opacity(0.45), lineWidth: 1))
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(entry.name)
                                .font(.system(.subheadline, design: .rounded).weight(.bold))
                                .lineLimit(1)
                                .truncationMode(.tail)
                            PasaCowrieTierBadge(entry: entry)
                        }
                        Text(entry.summary)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.tail)
                        Text(stageStatus)
                            .font(.caption2.weight(.semibold).monospacedDigit())
                            .foregroundStyle(PasaCowrieDesignTokens.accentBrandLight)
                            .lineLimit(1)
                            .truncationMode(.tail)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Play \(entry.name), \(entry.region). \(entry.summary)")
            .accessibilityValue(stageStatus)
            .accessibilityHint("Opens this board game.")

            VStack(spacing: 0) {
                Button {
                    var ids = favoriteIDs
                    if ids.remove(entry.id) == nil { ids.insert(entry.id) }
                    favoriteIDsStorage = ids.sorted().joined(separator: ",")
                } label: {
                    Image(systemName: favoriteIDs.contains(entry.id) ? "star.fill" : "star")
                        .foregroundStyle(favoriteIDs.contains(entry.id) ? PasaCowrieDesignTokens.accentGold : .secondary)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(favoriteIDs.contains(entry.id) ? "Remove \(entry.name) from favorites" : "Add \(entry.name) to favorites")
                .accessibilityIdentifier("pasacowrie.favorite.\(entry.id)")

                if let remainingFreePlays {
                    Text("\(remainingFreePlays)/3 left")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .frame(width: 72)
                        .accessibilityLabel("\(remainingFreePlays) of 3 free plays remaining today")
                }
            }
        }
        .padding(.horizontal, 10)
        .modifier(PasaCowrieStripedCardChrome(index: index))
    }
}

struct PasaCowrieRulesHistoryView: View {
    @EnvironmentObject private var access: PasaCowrieAccessState
    private let catalog = IndianCatalog.shared
    @State private var selectedID = "lau_kata_kati"

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                PasaCowrieTabBanner(title: "Rules & History", subtitle: "Historical Reconstruction & Legal • by Neutron Binary")

                List {
                    Section {
                        Menu {
                            Picker("Game", selection: $selectedID) {
                                ForEach(catalog.entries, id: \.id) { Text($0.name).tag($0.id) }
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Text("Game")
                                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                                    .foregroundStyle(.secondary)
                                Spacer(minLength: 8)
                                HStack(spacing: 5) {
                                    Image(systemName: "gamecontroller.fill")
                                    Text(catalog.entry(for: selectedID)?.name ?? "Select Game")
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.85)
                                    Image(systemName: "chevron.up.chevron.down")
                                        .font(.caption2.weight(.bold))
                                }
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(PasaCowrieDesignTokens.accentBrandLight)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(PasaCowrieDesignTokens.accentBrandLight.opacity(0.12), in: Capsule())
                                .overlay(Capsule().strokeBorder(PasaCowrieDesignTokens.accentBrandLight.opacity(0.32), lineWidth: 1))
                            }
                            .frame(minHeight: 36)
                            .contentShape(Rectangle())
                        }
                        .accessibilityLabel("Select game, \(catalog.entry(for: selectedID)?.name ?? "")")
                        .modifier(PasaCowrieStripedCardChrome(index: 0))
                        .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                        PasaCowrieThemePicker()
                            .modifier(PasaCowrieStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                    } header: { headerText("Game & Board Appearance") }

                    if let entry = catalog.entry(for: selectedID) {
                        Section {
                            let guide = catalog.guide(for: entry)

                            VStack(alignment: .leading, spacing: 6) {
                                Label("Pieces & Randomizers", systemImage: "puzzlepiece.extension.fill")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                ForEach(guide.pieces, id: \.self) { piece in
                                    HStack(alignment: .top, spacing: 6) {
                                        Image(systemName: "circle.fill")
                                            .font(.system(size: 5))
                                            .foregroundStyle(PasaCowrieDesignTokens.accentGold)
                                            .padding(.top, 5)
                                        Text(piece).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(PasaCowrieStripedCardChrome(index: 0))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 4) {
                                Label("Board & Initial Setup", systemImage: "square.grid.3x3.fill")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                Text(guide.boardSetup).font(.caption).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(PasaCowrieStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 6) {
                                Label("How to Play (Step-by-Step)", systemImage: "list.number")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                ForEach(Array(guide.howToPlaySteps.enumerated()), id: \.offset) { sIdx, step in
                                    HStack(alignment: .top, spacing: 6) {
                                        Text("\(sIdx + 1)")
                                            .font(.caption2.monospacedDigit().bold())
                                            .foregroundStyle(.white)
                                            .frame(width: 18, height: 18)
                                            .background(PasaCowrieDesignTokens.accentBrandLight)
                                            .clipShape(Circle())
                                        Text(step).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(PasaCowrieStripedCardChrome(index: 0))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 6) {
                                Label("Win, Loss & Draw Rules", systemImage: "trophy.fill")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                ForEach(guide.winAndLossRules, id: \.self) { rule in
                                    HStack(alignment: .top, spacing: 6) {
                                        Image(systemName: "flag.checkered")
                                            .font(.caption2)
                                            .foregroundStyle(PasaCowrieDesignTokens.accentGold)
                                            .padding(.top, 2)
                                        Text(rule).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(PasaCowrieStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Historical Evidence & Origin").font(.system(.subheadline, design: .rounded).weight(.bold))
                                Text(guide.historyAndOrigin).font(.caption).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(PasaCowrieStripedCardChrome(index: 0))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Playable Rules & Conventions").font(.system(.subheadline, design: .rounded).weight(.bold))
                                Text(entry.ambiguityResolution).font(.caption).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(PasaCowrieStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 6) {
                                Label("Coach & Winning Strategies", systemImage: "lightbulb.fill")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                ForEach(Array(guide.strategies.enumerated()), id: \.offset) { _, strat in
                                    HStack(alignment: .top, spacing: 6) {
                                        Image(systemName: "lightbulb.fill")
                                            .font(.caption2)
                                            .foregroundStyle(PasaCowrieDesignTokens.accentGold)
                                            .padding(.top, 2)
                                        Text(strat).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(PasaCowrieStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                        } header: { headerText("Rules, History & Strategy") }
                    }

                    Section {
                        NavigationLink {
                            PasaCowriePrivacyAndDisclaimersView()
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "lock.shield.fill")
                                    .font(.title3)
                                    .foregroundStyle(PasaCowrieDesignTokens.accentGold)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Privacy & Product Notice")
                                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                                    Text("Current data handling, StoreKit purchases, and accessibility details")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .modifier(PasaCowrieStripedCardChrome(index: 0))
                        .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                    } header: { headerText("Privacy & Product Notice") }

                    Section {
#if DEBUG
                        HStack {
                            Text("Tier Mode (Testing)")
                                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                            Spacer()
                            Picker("Tier", selection: $access.testTierMode) {
                                ForEach(PasaCowrieTestTierMode.allCases, id: \.self) { mode in
                                    Text(mode.rawValue).tag(mode)
                                }
                            }
                            .pickerStyle(.segmented)
                            .frame(maxWidth: 190)
                        }
                        .modifier(PasaCowrieStripedCardChrome(index: 0))
                        .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
#endif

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
                        .listRowSeparator(.hidden).listRowBackground(Color.clear)
                    }
                }
                .listStyle(.plain)
            }
            .toolbar(.hidden, for: .navigationBar)
            .onChange(of: access.activeGame?.id, initial: true) { _, activeID in
                guard let activeID, catalog.entry(for: activeID) != nil else { return }
                selectedID = activeID
            }
        }
    }

    private func headerText(_ t: String) -> some View {
        Text(t).font(.caption.weight(.bold)).textCase(.uppercase).foregroundStyle(PasaCowrieDesignTokens.accentBrandLight)
    }
}

struct PasaCowrieLegalDocView: View {
    let title: String
    let sections: [(String, String)]
    var body: some View {
        VStack(spacing: 8) {
            PasaCowrieTabBanner(title: title, subtitle: "Documentation • by Neutron Binary")
            List {
                ForEach(Array(sections.enumerated()), id: \.element.0) { idx, sec in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(sec.0).font(.system(.subheadline, design: .rounded).weight(.bold))
                        Text(sec.1).font(.caption).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .modifier(PasaCowrieStripedCardChrome(index: idx))
                    .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 5, leading: 14, bottom: 5, trailing: 14))
                }
            }
            .listStyle(.plain)
        }
        .navigationTitle(title)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }
}

struct PasaCowrieMatchHistoryView: View {
    @EnvironmentObject private var access: PasaCowrieAccessState
    var body: some View {
        List {
            Section("Overall Record") {
                HStack { Text("Wins : Losses"); Spacer(); Text(access.stats.summaryRatio).font(.headline.monospacedDigit()) }
                HStack { Text("Total Played"); Spacer(); Text("\(access.stats.totalPlayed)").font(.subheadline.monospacedDigit()) }
            }
            if !access.stats.history.isEmpty {
                Section("Recent Matches") {
                    ForEach(access.stats.history) { item in
                        HStack {
                            Image(systemName: item.won ? "checkmark.circle.fill" : "xmark.circle.fill").foregroundStyle(item.won ? .green : .red)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(item.puzzleName) • \(item.level.displayName)").font(.subheadline.bold())
                                Text(item.won ? "Won in \(item.elapsedSeconds)s" : "Lost after \(item.elapsedSeconds)s").font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Win : Loss History")
    }
}

struct PasaCowrieTierBadge: View {
    let entry: IndianGameEntry
    var body: some View {
        Text(entry.tier == .free ? "FREE" : "PRO")
            .font(.system(size: 10, weight: .bold))
            .padding(.horizontal, 6).padding(.vertical, 2)
            .background((entry.tier == .free ? Color.green : PasaCowrieDesignTokens.accentGold).opacity(0.16))
            .foregroundStyle(entry.tier == .free ? Color.green : PasaCowrieDesignTokens.accentGold)
            .clipShape(Capsule())
    }
}

struct PasaCowriePaywallSheet: View {
    let message: String
    @EnvironmentObject private var access: PasaCowrieAccessState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "crown.fill").font(.system(size: 48)).foregroundStyle(.yellow)
            Text("PasaCowrie Pro").font(.title2.bold())
            Text(message)
                .font(.body).multilineTextAlignment(.center).foregroundStyle(.secondary).padding(.horizontal)
            if let status = access.purchaseStatusMessage {
                Text(status)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            if access.isLoadingPurchaseOptions {
                ProgressView("Loading App Store prices…")
            } else if access.purchaseOptions.isEmpty {
                Text("PasaCowrie Pro purchase options are currently unavailable. Try again later or restore purchases.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            } else {
                ForEach(access.purchaseOptions) { option in
                    Button {
                        access.upgradeToPro(productID: option.id)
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
                    .buttonStyle(PasaCowriePrimaryButtonStyle())
                }
            }

            Button("Restore Purchases") { access.restorePurchases() }
                .buttonStyle(PasaCowrieSecondaryButtonStyle())
                .disabled(access.isProcessingPurchase)
            Button { dismiss() } label: { Text("Stay on Free Tier").frame(minWidth: 160, minHeight: 44).contentShape(Rectangle()) }.font(.footnote.weight(.medium)).foregroundStyle(.secondary)
        }
        .padding()
        .task { await access.loadPurchaseOptions() }
        .onChange(of: access.entitlement) { _, v in if v == .pro { dismiss() } }
    }
}
