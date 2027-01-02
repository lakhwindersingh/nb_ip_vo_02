import SwiftUI
import AppIntents
import PuzzlePlatformKit
import PuzzlePlatformUI
import SiriFoundationKit

@MainActor
final class AppAccessState: ObservableObject {
    @Published var entitlement: EntitlementTier = .free
    @Published var quota = DailyPlayQuotaManager()
    @Published var selectedDifficulty: DifficultyLevel = .beginner
    @Published var paywallReason: String?
    @Published var activeGame: PuzzleEntry?
    @Published var stats: PlayerStatsStore = PlayerStatsStore.load()

    @Published var isProcessingPurchase = false
    @Published var purchaseStatusMessage: String?
    @Published var proProductOptions: [ProProductOption] = []

    private let storeKit = StoreKit2EntitlementService(productIDs: StoreKit2EntitlementService.proProductIDs)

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
            let products = await storeKit.availableProProducts()
            let refreshed = await storeKit.refreshEntitlements()
            guard let self else { return }
            self.proProductOptions = products.sorted { $0.id < $1.id }
            self.entitlement = refreshed
            if let pendingEntry = PendingPuzzleIntentRoute.consume() {
                self.launchGame(pendingEntry)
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

    func upgradeToPro(productID: String) {
        guard !isProcessingPurchase else { return }
        isProcessingPurchase = true
        purchaseStatusMessage = nil
        Task {
            let outcome = await storeKit.purchasePro(productID: productID)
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
                    .sheet(isPresented: Binding(
                        get: { access.paywallReason != nil },
                        set: { isPresented in if !isPresented { access.paywallReason = nil } }
                    )) {
                        TierPaywallSheet(message: access.paywallReason ?? "Upgrade to Udokus Pro to unlock all games.")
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
                    .scaledToFill().allowsHitTesting(false)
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

            Group {
                if access.proProductOptions.isEmpty {
                    Text("Purchase options are unavailable right now. Check your connection or try again later.")
                        .font(.caption)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                } else {
                    VStack(spacing: 10) {
                        ForEach(access.proProductOptions) { product in
                            Button {
                                access.upgradeToPro(productID: product.id)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(product.displayName)
                                            .font(.subheadline.weight(.semibold))
                                        Text(product.billingPeriod ?? "One-time purchase")
                                            .font(.caption)
                                            .foregroundStyle(.white.opacity(0.82))
                                    }
                                    Spacer()
                                    if access.isProcessingPurchase {
                                        ProgressView().tint(.white)
                                    } else {
                                        Text(product.displayPrice)
                                            .font(.headline.monospacedDigit())
                                    }
                                }
                                .frame(maxWidth: .infinity, minHeight: 44)
                            }
                            .disabled(access.isProcessingPurchase || access.entitlement == .pro)
                            .buttonStyle(DokusPrimaryButtonStyle())
                        }
                    }
                }
            }
            .padding(.horizontal)

            Button("Restore Purchases") {
                access.restorePurchases()
            }
            .disabled(access.isProcessingPurchase)
            .buttonStyle(DokusSecondaryButtonStyle())

            Button {
                dismiss()
            } label: {
                Text("Stay on Free Tier")
                    .frame(minWidth: 160, minHeight: 44)
                    .contentShape(Rectangle())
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
                    Label("Play (\(PuzzleCatalog.shared.entries.count))", systemImage: "gamecontroller")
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
                .scaledToFill().allowsHitTesting(false)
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

    private let recommender = PreferenceRecommender()

    private var results: [RankedPuzzle] {
        recommender.recommend(PreferenceQuery())
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 10) {
                DokusTabBanner(title: "Udokus", subtitle: "No-Guessing Logic • by Neutron Binary")

                if access.entitlement == .free {
                    let freeCount = results.filter { $0.puzzle.tier == .free }.count
                    Text("Free Tier • \(freeCount) of \(results.count) Free Games Available")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.green)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color.green.opacity(0.12), in: Capsule())
                }

                List(results, id: \.puzzle.id) { item in
                    Button {
                        access.launchGame(item.puzzle)
                    } label: {
                        DokusGameCatalogCard(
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
                                ForEach(items, id: \.id) { entry in
                                    Button {
                                        access.launchGame(entry)
                                    } label: {
                                        DokusGameCatalogCard(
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
                        Menu {
                            Picker("Game", selection: $selectedID) {
                                ForEach(catalog.entries, id: \.id) { entry in
                                    Text(entry.name).tag(entry.id)
                                }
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
                                .foregroundStyle(PuzzleDesignTokens.accentBrandLight)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(PuzzleDesignTokens.accentBrandLight.opacity(0.12), in: Capsule())
                                .overlay(Capsule().strokeBorder(PuzzleDesignTokens.accentBrandLight.opacity(0.32), lineWidth: 1))
                            }
                            .frame(minHeight: 36)
                            .contentShape(Rectangle())
                        }
                        .accessibilityLabel("Select game, \(catalog.entry(for: selectedID)?.name ?? "")")
                        .modifier(DokusStripedCardChrome(index: 0))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                        DokusThemePicker()
                            .modifier(DokusStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                    } header: {
                        rulesSectionHeader("Game & Board Appearance")
                    }

                    if let entry = catalog.entry(for: selectedID), let spec = catalog.rules(for: selectedID) {
                        Section {
                            let piecesList = spec.pieces(for: entry)
                            VStack(alignment: .leading, spacing: 6) {
                                Label("Pieces & Symbols", systemImage: "puzzlepiece.extension.fill")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                ForEach(piecesList, id: \.self) { piece in
                                    HStack(alignment: .top, spacing: 6) {
                                        Image(systemName: "circle.fill")
                                            .font(.system(size: 5))
                                            .foregroundStyle(PuzzleDesignTokens.accentGold)
                                            .padding(.top, 5)
                                        Text(piece).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(DokusStripedCardChrome(index: 0))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 4) {
                                Label("Board & Grid Setup", systemImage: "square.grid.3x3.fill")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                Text("\(spec.gridSetup) Sizes: \(entry.typicalGridSizes.joined(separator: ", ")).")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(DokusStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            let steps = [spec.gridSetup] + spec.winConditions + spec.forbiddenStates.map { "Avoid: \($0)" }
                            VStack(alignment: .leading, spacing: 6) {
                                Label("How to Play (Step-by-Step)", systemImage: "list.number")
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

                            VStack(alignment: .leading, spacing: 6) {
                                Label("Win & Loss Rules", systemImage: "trophy.fill")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                ForEach(spec.lossRules, id: \.self) { rule in
                                    HStack(alignment: .top, spacing: 6) {
                                        Image(systemName: "flag.checkered")
                                            .font(.caption2)
                                            .foregroundStyle(PuzzleDesignTokens.accentGold)
                                            .padding(.top, 2)
                                        Text(rule).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(DokusStripedCardChrome(index: 1))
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
                            .modifier(DokusStripedCardChrome(index: 0))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 6) {
                                Label("Coach & Winning Strategies", systemImage: "lightbulb.fill")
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
                            PuzzlePrivacyAndDisclaimersView()
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "lock.shield.fill")
                                    .font(.title3)
                                    .foregroundStyle(PuzzleDesignTokens.accentGold)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Privacy & Legal Disclaimers")
                                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                                    Text("Local Progress • Apple Purchases • External Links")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .modifier(DokusStripedCardChrome(index: 0))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                    } header: {
                        rulesSectionHeader("Privacy, Disclaimers & Accessibility")
                    }
                    HStack {
                        Text("Udokus v\(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown")")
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
            .onChange(of: access.activeGame?.id, initial: true) { _, activeID in
                guard let activeID, catalog.entry(for: activeID) != nil else { return }
                selectedID = activeID
            }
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

struct DokusGameCatalogCard: View {
    @EnvironmentObject private var access: AppAccessState
    let title: String
    let subtitle: String?
    let entry: PuzzleEntry
    let thumbnailName: String?
    @Environment(\.colorScheme) private var colorScheme

    private var accentColor: Color {
        colorScheme == .dark ? PuzzleDesignTokens.accentBrandDark : PuzzleDesignTokens.accentBrandLight
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)

        HStack(spacing: 13) {
            if let thumbnailName {
                ZStack(alignment: .bottomTrailing) {
                    RoundedRectangle(cornerRadius: 17, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [accentColor.opacity(0.22), PuzzleDesignTokens.accentGold.opacity(0.16)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    Image(thumbnailName)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 56, height: 56)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(Color.white.opacity(colorScheme == .dark ? 0.32 : 0.72), lineWidth: 1)
                        }

                    Circle()
                        .fill(PuzzleDesignTokens.accentGold)
                        .frame(width: 10, height: 10)
                        .overlay(Circle().strokeBorder(colorScheme == .dark ? Color.black : Color.white, lineWidth: 2))
                        .offset(x: 2, y: 2)
                }
                .frame(width: 60, height: 60)
                .accessibilityHidden(true)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.system(.headline, design: .rounded).weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                TierAndQuotaBadge(entry: entry)

                if let pace = entry.paces.first {
                    Label("\(pace.displayName) • Level: \(access.selectedDifficulty.displayName)", systemImage: "speedometer")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.secondary)
                }

                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Spacer(minLength: 4)

            Image(systemName: "arrow.up.right")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(accentColor)
                .frame(width: 34, height: 34)
                .background(accentColor.opacity(colorScheme == .dark ? 0.20 : 0.10), in: Circle())
                .overlay(Circle().strokeBorder(accentColor.opacity(0.24), lineWidth: 1))
                .accessibilityHidden(true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 84, alignment: .leading)
        .background {
            ZStack(alignment: .topTrailing) {
                shape.fill(.regularMaterial)
                shape.fill(
                    LinearGradient(
                        colors: [
                            accentColor.opacity(colorScheme == .dark ? 0.12 : 0.055),
                            PuzzleDesignTokens.accentGold.opacity(colorScheme == .dark ? 0.07 : 0.035),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                Circle()
                    .strokeBorder(accentColor.opacity(0.10), lineWidth: 10)
                    .frame(width: 58, height: 58)
                    .offset(x: 22, y: -27)
            }
            .clipShape(shape)
        }
        .overlay {
            shape.strokeBorder(
                Color.primary.opacity(0.18),
                lineWidth: 1.25
            )
        }
        .clipShape(shape)
        .shadow(color: Color.black.opacity(colorScheme == .dark ? 0.20 : 0.07), radius: 8, x: 0, y: 4)
        .contentShape(shape)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens \(title)")
    }
}

@available(iOS 16.0, *)
struct UdokusAppShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: OpenLogicPuzzleIntent(),
            phrases: ["Open \(\.$puzzle) in \(.applicationName)"],
            shortTitle: "Open Puzzle",
            systemImageName: "puzzlepiece"
        )
    }
}
