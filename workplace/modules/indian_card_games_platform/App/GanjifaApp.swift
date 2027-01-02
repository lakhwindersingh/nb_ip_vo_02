import SwiftUI
import IndianCardKit
import IndianCardUI

@MainActor
final class GanjifaAccessState: ObservableObject {
    @Published var selectedDifficulty: DifficultyLevel = .beginner
    @Published var stats: PlayerStatsStore = PlayerStatsStore.load()
    @Published var activeGame: IndianCardGameEntry?
    @Published private(set) var activeGameSessionID = UUID()
    @Published var paywallGame: IndianCardGameEntry?
    @Published var quota = DailyPlayQuotaManager()
    @Published var isPro: Bool = false
    @Published var isProcessingPurchase: Bool = false
    @Published var purchaseStatus: String?
    @Published var purchaseOptions: [CardPurchaseOption] = []
    @Published var isLoadingPurchaseOptions = false
    private let storeKit = StoreKit2EntitlementService()

    init() {
        Task { [weak self, storeKit = self.storeKit] in
            let tier = await storeKit.refreshEntitlements()
            self?.isPro = (tier == .pro)
            await storeKit.startTransactionListener { [weak self] updatedTier in
                Task { @MainActor [weak self] in
                    self?.isPro = (updatedTier == .pro)
                }
            }
        }
    }

    func launchGame(_ entry: IndianCardGameEntry) {
        if quota.consumePlay(for: entry, isProUnlocked: isPro) {
            activeGameSessionID = UUID()
            activeGame = entry
        } else {
            paywallGame = entry
        }
    }

    func recordOutcome(entry: IndianCardGameEntry, level: DifficultyLevel, won: Bool, elapsedSeconds: Int) {
        stats.recordMatch(puzzleID: entry.id, puzzleName: entry.name, level: level, won: won, elapsedSeconds: elapsedSeconds)
        stats.save()
    }

    func loadPurchaseOptions() async {
        guard !isLoadingPurchaseOptions else { return }
        isLoadingPurchaseOptions = true
        purchaseOptions = await storeKit.availableProProducts()
        isLoadingPurchaseOptions = false
    }

    func unlockPro(productID: String) async {
        guard !isProcessingPurchase else { return }
        isProcessingPurchase = true
        let result = await storeKit.purchase(productID: productID)
        isPro = (result.tier == .pro)
        purchaseStatus = result.message
        isProcessingPurchase = false
        if isPro, let pending = paywallGame {
            paywallGame = nil
            activeGameSessionID = UUID()
            activeGame = pending
        }
    }

    func restorePurchases() async {
        guard !isProcessingPurchase else { return }
        isProcessingPurchase = true
        let result = await storeKit.restorePurchases()
        isPro = (result.tier == .pro)
        purchaseStatus = result.message
        isProcessingPurchase = false
        if isPro, let pending = paywallGame {
            paywallGame = nil
            activeGameSessionID = UUID()
            activeGame = pending
        }
    }
}

@main
struct GanjifaApp: App {
    @StateObject private var access = GanjifaAccessState()
    @State private var showSplash = true

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                ZStack {
                    TabView {
                        GanjifaHomeView()
                            .tabItem { Label("Ganjifa", systemImage: "circle.hexagongrid.fill") }
                        GanjifaPlayView()
                            .tabItem { Label("Play", systemImage: "suit.club.fill") }
                        GanjifaRulesHistoryView()
                            .tabItem { Label("Rules & History", systemImage: "book.closed.fill") }
                    }
                    .environmentObject(access)

                    if showSplash {
                        GanjifaSplashOverlay()
                            .transition(.opacity)
                            .zIndex(1)
                    }
                }
                .navigationDestination(item: $access.activeGame) { entry in
                    GanjifaGameHostView(entry: entry, level: access.selectedDifficulty) { lvl, won, secs in
                        access.recordOutcome(entry: entry, level: lvl, won: won, elapsedSeconds: secs)
                    }
                    .id(access.activeGameSessionID)
                }
                .task {
                    if let capID = ProcessInfo.processInfo.environment["APPSTORE_CAPTURE_GAME"],
                       let entry = IndianCardCatalog.shared.entry(for: capID) {
                        showSplash = false
                        access.activeGame = entry
                        return
                    }
                    try? await Task.sleep(nanoseconds: 1_400_000_000)
                    withAnimation(.easeOut(duration: 0.35)) { showSplash = false }
                }
                .sheet(item: $access.paywallGame) { entry in
                    GanjifaPaywallSheet(entry: entry)
                        .environmentObject(access)
                }
            }
        }
    }
}

struct GanjifaSplashOverlay: View {
    var body: some View {
        ZStack {
            GanjifaDesignTokens.surfacePrimaryDark.ignoresSafeArea()
            VStack(spacing: 16) {
                Image("GanjifaHeroBanner")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 320)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(color: GanjifaDesignTokens.accentGold.opacity(0.30), radius: 14)
                Text("Ganjifa")
                    .font(.system(.largeTitle, design: .rounded).weight(.bold))
                    .foregroundStyle(.white)
                Text("Indian Circular Card Heritage • by Neutron Binary")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.white.opacity(0.75))
            }
            .padding()
        }
    }
}

struct GanjifaHomeView: View {
    @EnvironmentObject private var access: GanjifaAccessState
    @AppStorage("ganjifa.favoriteGameIDs.v1") private var favoriteIDsStorage = ""
    private let catalog = IndianCardCatalog.shared

    private var favoriteIDs: Set<String> { Set(favoriteIDsStorage.split(separator: ",").map(String.init)) }

    private var recentEntries: [IndianCardGameEntry] {
        var seen = Set<String>()
        return Array(access.stats.history.compactMap { record in
            guard seen.insert(record.puzzleID).inserted else { return nil }
            return catalog.entry(for: record.puzzleID)
        }.prefix(3))
    }

    private var favoriteEntries: [IndianCardGameEntry] {
        catalog.entries.filter { favoriteIDs.contains($0.id) }
    }

    private var featuredEntries: [IndianCardGameEntry] {
        let excluded = Set(recentEntries.map(\.id) + favoriteEntries.map(\.id))
        return Array(catalog.entries.filter { !excluded.contains($0.id) }.prefix(4))
    }

    var body: some View {
        VStack(spacing: 10) {
                GanjifaTabBanner(title: "Ganjifa", subtitle: "Ganjifa Heritage & Indian Card Games • by Neutron Binary")
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Indian Card Traditions & Games").font(.headline.bold())
                                Text("\(catalog.entries.count) games: Ganjifa heritage, Court Piece, Mendikot, Teen Patti & Paplu").font(.caption).foregroundStyle(.secondary)
                                if !access.isPro {
                                    let freeCount = catalog.entries.filter { $0.tier == .free }.count
                                    Text("Free Tier • \(freeCount) of \(catalog.entries.count) Free Games Available")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(.green)
                                }
                            }
                            Spacer()
                            NavigationLink {
                                GanjifaMatchHistoryView()
                            } label: {
                                Text(access.stats.summaryRatio)
                                    .font(.caption.monospacedDigit().bold())
                                    .padding(.horizontal, 10).padding(.vertical, 6)
                                    .background(GanjifaDesignTokens.accentBrandLight.opacity(0.14))
                                    .foregroundStyle(GanjifaDesignTokens.accentBrandLight)
                                    .clipShape(Capsule())
                            }
                        }
                        .modifier(GanjifaStripedCardChrome(index: 0))

                        if !recentEntries.isEmpty {
                            Text("Recent Games").font(.headline)
                            ForEach(Array(recentEntries.enumerated()), id: \.element.id) { index, entry in
                                GanjifaCatalogGameRow(favoriteIDsStorage: $favoriteIDsStorage, entry: entry, index: index)
                            }
                        }

                        Text("Favorites").font(.headline)
                        if favoriteEntries.isEmpty {
                            Text("Star games in Play to keep them here.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)
                                .modifier(GanjifaStripedCardChrome(index: 0))
                        } else {
                            ForEach(Array(favoriteEntries.enumerated()), id: \.element.id) { index, entry in
                                GanjifaCatalogGameRow(favoriteIDsStorage: $favoriteIDsStorage, entry: entry, index: index)
                            }
                        }

                        Text("Featured Traditions").font(.headline)
                        ForEach(Array(featuredEntries.enumerated()), id: \.element.id) { index, entry in
                            GanjifaCatalogGameRow(favoriteIDsStorage: $favoriteIDsStorage, entry: entry, index: index)
                        }

                        NavigationLink {
                            GanjifaMatchHistoryView()
                        } label: {
                            Label("View Match History", systemImage: "clock.arrow.circlepath")
                                .frame(maxWidth: .infinity, minHeight: 44)
                        }
                        .buttonStyle(GanjifaSecondaryButtonStyle())
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 24)
                }
            }
        .toolbar(.hidden, for: .navigationBar)
    }
}

struct GanjifaPlayView: View {
    @EnvironmentObject private var access: GanjifaAccessState
    @AppStorage("ganjifa.favoriteGameIDs.v1") private var favoriteIDsStorage = ""
    @State private var searchText = ""
    @State private var showFavoritesOnly = false
    private let catalog = IndianCardCatalog.shared

    private var favoriteIDs: Set<String> { Set(favoriteIDsStorage.split(separator: ",").map(String.init)) }

    private var filteredEntries: [IndianCardGameEntry] {
        catalog.entries.filter { entry in
            let matchesSearch = searchText.isEmpty
                || entry.name.localizedCaseInsensitiveContains(searchText)
                || entry.summary.localizedCaseInsensitiveContains(searchText)
                || entry.region.localizedCaseInsensitiveContains(searchText)
            return matchesSearch && (!showFavoritesOnly || favoriteIDs.contains(entry.id))
        }
    }

    var body: some View {
        VStack(spacing: 8) {
            GanjifaTabBanner(title: "Play", subtitle: "\(catalog.entries.count) Indian Card Games • by Neutron Binary")

            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Search games or traditions", text: $searchText)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .accessibilityLabel("Search Indian card games")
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

            HStack {
                Text("Ganjifa • Trick-Taking • Hand Ranking • Rummy")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    showFavoritesOnly.toggle()
                } label: {
                    Label("Favorites", systemImage: showFavoritesOnly ? "star.fill" : "star")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(GanjifaSecondaryButtonStyle())
                .accessibilityValue(showFavoritesOnly ? "Showing favorites only" : "Showing all games")
                NavigationLink {
                    GanjifaMatchHistoryView()
                } label: {
                    Text(access.stats.summaryRatio)
                        .font(.caption.monospacedDigit().bold())
                        .padding(.horizontal, 8).padding(.vertical, 5)
                        .background(GanjifaDesignTokens.accentBrandLight.opacity(0.14))
                        .foregroundStyle(GanjifaDesignTokens.accentBrandLight)
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal)

            List {
                ForEach(CardTraditionCategory.allCases, id: \.self) { category in
                    let items = filteredEntries.filter { $0.category == category }
                    if !items.isEmpty {
                        Section {
                            ForEach(Array(items.enumerated()), id: \.element.id) { index, entry in
                                GanjifaCatalogGameRow(favoriteIDsStorage: $favoriteIDsStorage, entry: entry, index: index)
                                    .listRowSeparator(.hidden).listRowBackground(Color.clear)
                                    .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                            }
                        } header: {
                            Text(category.displayName).font(.caption.weight(.bold)).textCase(.uppercase).foregroundStyle(GanjifaDesignTokens.accentBrandLight)
                        }
                    }
                }
                if filteredEntries.isEmpty {
                    ContentUnavailableView(showFavoritesOnly ? "No Favorites Yet" : "No Matching Games", systemImage: "magnifyingglass", description: Text(showFavoritesOnly ? "Star games to save them here." : "Try another title or tradition."))
                }
            }
            .listStyle(.plain)
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}

private struct GanjifaCatalogGameRow: View {
    @EnvironmentObject private var access: GanjifaAccessState
    @Binding var favoriteIDsStorage: String
    let entry: IndianCardGameEntry
    let index: Int

    private var favoriteIDs: Set<String> { Set(favoriteIDsStorage.split(separator: ",").map(String.init)) }

    @ViewBuilder
    private var quotaCaption: some View {
        if entry.tier == .free {
            let remaining = access.quota.remainingPlays(for: entry, isProUnlocked: access.isPro)
            Text(access.isPro ? "Unlimited" : "\(remaining)/3 today")
                .font(.caption2.monospacedDigit())
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .frame(width: 72)
                .accessibilityLabel(access.isPro ? "Unlimited plays" : "\(remaining) of 3 free plays remaining today")
        }
    }

    var body: some View {
        HStack(spacing: 8) {
            Button {
                access.launchGame(entry)
            } label: {
                HStack(spacing: 10) {
                    GanjifaCatalogArtwork(entry: entry, size: 40)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.name).font(.system(.subheadline, design: .rounded).weight(.bold))
                        Text(entry.summary).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                        let wonCount = access.stats.history.filter { $0.puzzleID == entry.id && $0.won }.count
                        Text("Level: \(access.selectedDifficulty.displayName) • \(wonCount) Won")
                            .font(.caption2.weight(.semibold).monospacedDigit())
                            .foregroundStyle(GanjifaDesignTokens.accentBrandLight)
                    }
                    Spacer(minLength: 4)
                    GanjifaTierBadge(entry: entry)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Play \(entry.name). \(entry.summary)")
            .accessibilityHint("Opens this card game.")

            VStack(spacing: 0) {
                Button {
                    var ids = favoriteIDs
                    if ids.remove(entry.id) == nil { ids.insert(entry.id) }
                    favoriteIDsStorage = ids.sorted().joined(separator: ",")
                } label: {
                    Image(systemName: favoriteIDs.contains(entry.id) ? "star.fill" : "star")
                        .foregroundStyle(favoriteIDs.contains(entry.id) ? GanjifaDesignTokens.accentGold : .secondary)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(favoriteIDs.contains(entry.id) ? "Remove \(entry.name) from favorites" : "Add \(entry.name) to favorites")
                .accessibilityIdentifier("ganjifa.favorite.\(entry.id)")
                quotaCaption
            }
        }
        .padding(.horizontal, 10)
        .modifier(GanjifaStripedCardChrome(index: index))
    }
}

struct GanjifaRulesHistoryView: View {
    @EnvironmentObject private var access: GanjifaAccessState
    private let catalog = IndianCardCatalog.shared
    @State private var selectedID = "mughal_ganjifa_day_night"

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                GanjifaTabBanner(title: "Rules & History", subtitle: "Suits, Strategies & Legal • by Neutron Binary")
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
                                .foregroundStyle(GanjifaDesignTokens.accentBrandLight)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(GanjifaDesignTokens.accentBrandLight.opacity(0.12), in: Capsule())
                                .overlay(Capsule().strokeBorder(GanjifaDesignTokens.accentBrandLight.opacity(0.32), lineWidth: 1))
                            }
                            .frame(minHeight: 36)
                            .contentShape(Rectangle())
                        }
                        .accessibilityLabel("Select game, \(catalog.entry(for: selectedID)?.name ?? "")")
                        .accessibilityIdentifier("ganjifa.rules.gamePicker")
                        .modifier(GanjifaStripedCardChrome(index: 0))
                        .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                        GanjifaThemePicker()
                            .modifier(GanjifaStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                    } header: { headerText("Game & Board Appearance") }

                    if let entry = catalog.entry(for: selectedID) {
                        Section {
                            let guide = catalog.guide(for: entry)

                            VStack(alignment: .leading, spacing: 6) {
                                Label("Pieces & Deck", systemImage: "suit.spade.fill")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                ForEach(guide.pieces, id: \.self) { piece in
                                    HStack(alignment: .top, spacing: 6) {
                                        Image(systemName: "circle.fill")
                                            .font(.system(size: 5))
                                            .foregroundStyle(GanjifaDesignTokens.accentGold)
                                            .padding(.top, 5)
                                        Text(piece).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(GanjifaStripedCardChrome(index: 0))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 4) {
                                Label("Table & Initial Setup", systemImage: "square.grid.3x3.fill")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                Text(guide.boardSetup).font(.caption).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(GanjifaStripedCardChrome(index: 1))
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
                                            .background(GanjifaDesignTokens.accentBrandLight)
                                            .clipShape(Circle())
                                        Text(step).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(GanjifaStripedCardChrome(index: 0))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 6) {
                                Label("Win, Loss & Tie Rules", systemImage: "trophy.fill")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                ForEach(guide.winAndLossRules, id: \.self) { rule in
                                    HStack(alignment: .top, spacing: 6) {
                                        Image(systemName: "flag.checkered")
                                            .font(.caption2)
                                            .foregroundStyle(GanjifaDesignTokens.accentGold)
                                            .padding(.top, 2)
                                        Text(rule).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(GanjifaStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Historical Evidence & Origin").font(.system(.subheadline, design: .rounded).weight(.bold))
                                Text(guide.historyAndOrigin).font(.caption).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(GanjifaStripedCardChrome(index: 0))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Playable Rules & Conventions").font(.system(.subheadline, design: .rounded).weight(.bold))
                                Text(entry.playableRulesSummary).font(.caption).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(GanjifaStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 6) {
                                Label("Coach & Winning Strategies", systemImage: "lightbulb.fill")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                ForEach(Array(guide.strategies.enumerated()), id: \.offset) { _, strat in
                                    HStack(alignment: .top, spacing: 6) {
                                        Image(systemName: "lightbulb.fill")
                                            .font(.caption2)
                                            .foregroundStyle(GanjifaDesignTokens.accentGold)
                                            .padding(.top, 2)
                                        Text(strat).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(GanjifaStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            if !guide.references.isEmpty {
                                VStack(alignment: .leading, spacing: 6) {
                                    Text("References").font(.system(.subheadline, design: .rounded).weight(.bold))
                                    ForEach(guide.references) { source in
                                        Link(destination: source.url) {
                                            Label(source.title, systemImage: "arrow.up.right.square")
                                                .font(.caption)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .modifier(GanjifaStripedCardChrome(index: 0))
                                .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                            }
                        } header: { headerText("Rules, History & Strategy") }
                        .id(entry.id)
                    }

                    Section {
                        NavigationLink {
                            GanjifaPrivacyAndDisclaimersView()
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "lock.shield.fill")
                                    .font(.title3)
                                    .foregroundStyle(GanjifaDesignTokens.accentGold)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Privacy & Product Notice")
                                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                                    Text("Current data handling, StoreKit purchases, and accessibility details")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .modifier(GanjifaStripedCardChrome(index: 0))
                        .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                    } header: { headerText("Privacy & Product Notice") }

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
        Text(t).font(.caption.weight(.bold)).textCase(.uppercase).foregroundStyle(GanjifaDesignTokens.accentBrandLight)
    }
}

struct GanjifaLegalDocView: View {
    let title: String
    let sections: [(String, String)]
    var body: some View {
        VStack(spacing: 8) {
            GanjifaTabBanner(title: title, subtitle: "Documentation • by Neutron Binary")
            List {
                ForEach(Array(sections.enumerated()), id: \.element.0) { idx, sec in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(sec.0).font(.system(.subheadline, design: .rounded).weight(.bold))
                        Text(sec.1).font(.caption).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .modifier(GanjifaStripedCardChrome(index: idx))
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

struct GanjifaMatchHistoryView: View {
    @EnvironmentObject private var access: GanjifaAccessState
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

struct GanjifaTierBadge: View {
    let entry: IndianCardGameEntry
    var body: some View {
        Text(entry.tier == .free ? "FREE" : "PRO")
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 6).padding(.vertical, 2)
            .background((entry.tier == .free ? GanjifaDesignTokens.accentBrandLight : GanjifaDesignTokens.accentGold).opacity(0.14))
            .foregroundStyle(entry.tier == .free ? GanjifaDesignTokens.accentBrandLight : GanjifaDesignTokens.accentGold)
            .clipShape(Capsule())
    }
}

struct GanjifaPaywallSheet: View {
    @EnvironmentObject private var access: GanjifaAccessState
    @Environment(\.dismiss) private var dismiss
    let entry: IndianCardGameEntry
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image("Game_\(entry.id)").resizable().scaledToFit().frame(width: 96, height: 96).clipShape(RoundedRectangle(cornerRadius: 18))
                Text("Unlock Ganjifa Pro").font(.title2.bold())
                Text("Free Tier allows 3 plays/day on free games. Activate Ganjifa Pro to unlock all \(IndianCardCatalog.shared.entries.count) games and unlimited daily play.")
                    .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center).padding(.horizontal)
                if let status = access.purchaseStatus {
                    Text(status)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                if access.isLoadingPurchaseOptions {
                    ProgressView("Loading App Store prices…")
                } else if access.purchaseOptions.isEmpty {
                    Text("Ganjifa Pro purchase options are currently unavailable. Try again later or restore purchases.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                } else {
                    ForEach(access.purchaseOptions) { option in
                        Button {
                            Task { await access.unlockPro(productID: option.id) }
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
                        .buttonStyle(GanjifaPrimaryButtonStyle())
                    }
                }

                Button("Restore Purchases") {
                    Task { await access.restorePurchases() }
                }
                .disabled(access.isProcessingPurchase)
                .buttonStyle(GanjifaSecondaryButtonStyle())

                Button("Not Now") { dismiss() }.buttonStyle(GanjifaSecondaryButtonStyle())
            }
            .padding()
            .task { await access.loadPurchaseOptions() }
        }
    }
}
