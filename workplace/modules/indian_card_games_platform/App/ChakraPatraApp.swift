import SwiftUI
import IndianCardKit
import IndianCardUI

@MainActor
final class ChakraPatraAccessState: ObservableObject {
    @Published var selectedDifficulty: DifficultyLevel = .beginner
    @Published var stats: PlayerStatsStore = PlayerStatsStore.load()
    @Published var activeGame: IndianCardGameEntry?
    @Published var paywallGame: IndianCardGameEntry?
    @Published var quota = DailyPlayQuotaManager()
    @Published var isPro: Bool = false
    @Published var isProcessingPurchase: Bool = false
    @Published var purchaseStatus: String?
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
            activeGame = entry
        } else {
            paywallGame = entry
        }
    }

    func remainingText(for entry: IndianCardGameEntry) -> String {
        if isPro { return "Pro • Unlimited" }
        if entry.tier == .paid { return "ChakraPatra Pro" }
        let rem = quota.remainingPlays(for: entry, isProUnlocked: false)
        return "Free • \(rem)/3 today"
    }

    func recordOutcome(entry: IndianCardGameEntry, level: DifficultyLevel, won: Bool, elapsedSeconds: Int) {
        stats.recordMatch(puzzleID: entry.id, puzzleName: entry.name, level: level, won: won, elapsedSeconds: elapsedSeconds)
        stats.save()
    }

    func unlockPro() async {
        guard !isProcessingPurchase else { return }
        isProcessingPurchase = true
        let result = await storeKit.purchasePro()
        isPro = (result.tier == .pro)
        purchaseStatus = result.message
        isProcessingPurchase = false
        if isPro, let pending = paywallGame {
            paywallGame = nil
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
            activeGame = pending
        }
    }
}

@main
struct ChakraPatraApp: App {
    @StateObject private var access = ChakraPatraAccessState()
    @State private var showSplash = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                TabView {
                    ChakraPatraHomeView()
                        .tabItem { Label("ChakraPatra", systemImage: "circle.hexagongrid.fill") }
                    ChakraPatraPlayView()
                        .tabItem { Label("Play", systemImage: "suit.club.fill") }
                    ChakraPatraRulesHistoryView()
                        .tabItem { Label("Rules & History", systemImage: "book.closed.fill") }
                }
                .environmentObject(access)

                if showSplash {
                    ChakraPatraSplashOverlay()
                        .transition(.opacity)
                        .zIndex(1)
                }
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
                ChakraPatraPaywallSheet(entry: entry)
                    .environmentObject(access)
            }
        }
    }
}

struct ChakraPatraSplashOverlay: View {
    var body: some View {
        ZStack {
            ChakraPatraDesignTokens.surfacePrimaryDark.ignoresSafeArea()
            VStack(spacing: 16) {
                Image("ChakraPatraHeroBanner")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 320)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(color: ChakraPatraDesignTokens.accentGold.opacity(0.30), radius: 14)
                Text("ChakraPatra")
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

struct ChakraPatraHomeView: View {
    @EnvironmentObject private var access: ChakraPatraAccessState
    private let catalog = IndianCardCatalog.shared

    var body: some View {
        NavigationStack {
            VStack(spacing: 10) {
                ChakraPatraTabBanner(title: "ChakraPatra", subtitle: "Ganjifa Heritage & Indian Card Games • by Neutron Binary")
                ScrollView {
                    VStack(spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Indian Card Traditions & Games").font(.headline.bold())
                                Text("20 games: Ganjifa heritage, Court Piece, Mendikot, Teen Patti & Paplu").font(.caption).foregroundStyle(.secondary)
                                if !access.isPro {
                                    let freeCount = catalog.entries.filter { $0.tier == .free }.count
                                    Text("Free Tier • \(freeCount) of \(catalog.entries.count) Free Games Available")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(.green)
                                }
                            }
                            Spacer()
                            NavigationLink {
                                ChakraPatraMatchHistoryView()
                            } label: {
                                Text(access.stats.summaryRatio)
                                    .font(.caption.monospacedDigit().bold())
                                    .padding(.horizontal, 10).padding(.vertical, 6)
                                    .background(ChakraPatraDesignTokens.accentBrandLight.opacity(0.14))
                                    .foregroundStyle(ChakraPatraDesignTokens.accentBrandLight)
                                    .clipShape(Capsule())
                            }
                        }
                        .modifier(ChakraPatraStripedCardChrome(index: 0))

                        LazyVStack(spacing: 12) {
                            ForEach(Array(catalog.entries.enumerated()), id: \.element.id) { idx, entry in
                                Button {
                                    access.launchGame(entry)
                                } label: {
                                    HStack(spacing: 10) {
                                        ChakraPatraCatalogArtwork(entry: entry, size: 40)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(entry.name).font(.system(.subheadline, design: .rounded).weight(.bold))
                                            Text(entry.summary).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                                            let wonCount = access.stats.history.filter { $0.puzzleID == entry.id && $0.won }.count
                                            Text("Level: \(access.selectedDifficulty.displayName) • \(wonCount) Won")
                                                .font(.caption2.weight(.semibold).monospacedDigit())
                                                .foregroundStyle(ChakraPatraDesignTokens.accentBrandLight)
                                        }
                                        Spacer()
                                        ChakraPatraTierBadge(entry: entry)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .modifier(ChakraPatraStripedCardChrome(index: idx + 1))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.bottom, 24)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $access.activeGame) { entry in
                ChakraPatraGameHostView(entry: entry, level: access.selectedDifficulty) { lvl, won, secs in
                    access.recordOutcome(entry: entry, level: lvl, won: won, elapsedSeconds: secs)
                }
            }
        }
    }
}

struct ChakraPatraPlayView: View {
    @EnvironmentObject private var access: ChakraPatraAccessState
    private let catalog = IndianCardCatalog.shared

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                ChakraPatraTabBanner(title: "Play", subtitle: "\(catalog.entries.count) Indian Card Games • by Neutron Binary")

                HStack {
                    Text("Ganjifa • Trick-Taking • Hand Ranking • Rummy")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                    Spacer()
                    NavigationLink {
                        ChakraPatraMatchHistoryView()
                    } label: {
                        Text(access.stats.summaryRatio)
                            .font(.caption.monospacedDigit().bold())
                            .padding(.horizontal, 8).padding(.vertical, 5)
                            .background(ChakraPatraDesignTokens.accentBrandLight.opacity(0.14))
                            .foregroundStyle(ChakraPatraDesignTokens.accentBrandLight)
                            .clipShape(Capsule())
                    }
                }
                .padding(.horizontal)

                List {
                    ForEach(CardTraditionCategory.allCases, id: \.self) { cat in
                        let items = catalog.entries.filter { $0.category == cat }
                        Section {
                            ForEach(Array(items.enumerated()), id: \.element.id) { idx, entry in
                                Button {
                                    access.launchGame(entry)
                                } label: {
                                    HStack(spacing: 10) {
                                        ChakraPatraCatalogArtwork(entry: entry, size: 36)
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(entry.name)
                                                .font(.system(.subheadline, design: .rounded).weight(.bold))
                                            ChakraPatraTierBadge(entry: entry)
                                        }
                                        Spacer()
                                        Text(entry.region).font(.caption2).foregroundStyle(.secondary)
                                    }
                                    .modifier(ChakraPatraStripedCardChrome(index: idx))
                                }
                                .buttonStyle(.plain)
                                .listRowSeparator(.hidden).listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                            }
                        } header: {
                            Text(cat.displayName).font(.caption.weight(.bold)).textCase(.uppercase).foregroundStyle(ChakraPatraDesignTokens.accentBrandLight)
                        }
                    }
                }
                .listStyle(.plain)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $access.activeGame) { entry in
                ChakraPatraGameHostView(entry: entry, level: access.selectedDifficulty) { lvl, won, secs in
                    access.recordOutcome(entry: entry, level: lvl, won: won, elapsedSeconds: secs)
                }
            }
        }
    }
}

struct ChakraPatraRulesHistoryView: View {
    @EnvironmentObject private var access: ChakraPatraAccessState
    private let catalog = IndianCardCatalog.shared
    @State private var selectedID = "mughal_ganjifa_day_night"

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                ChakraPatraTabBanner(title: "Rules & History", subtitle: "Suits, Strategies & Legal • by Neutron Binary")
                List {
                    Section {
                        Picker("Game", selection: $selectedID) {
                            ForEach(catalog.entries, id: \.id) { Text($0.name).tag($0.id) }
                        }
                        .font(.system(.subheadline, design: .rounded).weight(.semibold))
                        .modifier(ChakraPatraStripedCardChrome(index: 0))
                        .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                    } header: { headerText("Select Game") }

                    Section {
                        ChakraPatraThemePicker()
                            .modifier(ChakraPatraStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                    } header: { headerText("Board Appearance") }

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
                                            .foregroundStyle(ChakraPatraDesignTokens.accentGold)
                                            .padding(.top, 5)
                                        Text(piece).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(ChakraPatraStripedCardChrome(index: 0))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 4) {
                                Label("Table & Initial Setup", systemImage: "square.grid.3x3.fill")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                Text(guide.boardSetup).font(.caption).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(ChakraPatraStripedCardChrome(index: 1))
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
                                            .background(ChakraPatraDesignTokens.accentBrandLight)
                                            .clipShape(Circle())
                                        Text(step).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(ChakraPatraStripedCardChrome(index: 0))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 6) {
                                Label("Win, Loss & Tie Rules", systemImage: "trophy.fill")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                ForEach(guide.winAndLossRules, id: \.self) { rule in
                                    HStack(alignment: .top, spacing: 6) {
                                        Image(systemName: "flag.checkered")
                                            .font(.caption2)
                                            .foregroundStyle(ChakraPatraDesignTokens.accentGold)
                                            .padding(.top, 2)
                                        Text(rule).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(ChakraPatraStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Historical Evidence & Origin").font(.system(.subheadline, design: .rounded).weight(.bold))
                                Text(guide.historyAndOrigin).font(.caption).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(ChakraPatraStripedCardChrome(index: 0))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Playable Rules & Conventions").font(.system(.subheadline, design: .rounded).weight(.bold))
                                Text(entry.playableRulesSummary).font(.caption).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(ChakraPatraStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 6) {
                                Label("Coach & Winning Strategies", systemImage: "lightbulb.fill")
                                    .font(.system(.subheadline, design: .rounded).weight(.bold))
                                ForEach(Array(guide.strategies.enumerated()), id: \.offset) { _, strat in
                                    HStack(alignment: .top, spacing: 6) {
                                        Image(systemName: "lightbulb.fill")
                                            .font(.caption2)
                                            .foregroundStyle(ChakraPatraDesignTokens.accentGold)
                                            .padding(.top, 2)
                                        Text(strat).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(ChakraPatraStripedCardChrome(index: 1))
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
                                .modifier(ChakraPatraStripedCardChrome(index: 0))
                                .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                            }
                        } header: { headerText("Rules, History & Strategy") }
                    }

                    Section {
                        NavigationLink {
                            ChakraPatraPrivacyAndDisclaimersView()
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "lock.shield.fill")
                                    .font(.title3)
                                    .foregroundStyle(ChakraPatraDesignTokens.accentGold)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Privacy & Legal Disclaimers")
                                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                                    Text("100% On-Device • Simulated Play • NO Real-Money Gambling • Standards")
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .modifier(ChakraPatraStripedCardChrome(index: 0))
                        .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                    } header: { headerText("Privacy, Disclaimers & Standards") }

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
        Text(t).font(.caption.weight(.bold)).textCase(.uppercase).foregroundStyle(ChakraPatraDesignTokens.accentBrandLight)
    }
}

struct ChakraPatraLegalDocView: View {
    let title: String
    let sections: [(String, String)]
    var body: some View {
        VStack(spacing: 8) {
            ChakraPatraTabBanner(title: title, subtitle: "Documentation • by Neutron Binary")
            List {
                ForEach(Array(sections.enumerated()), id: \.element.0) { idx, sec in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(sec.0).font(.system(.subheadline, design: .rounded).weight(.bold))
                        Text(sec.1).font(.caption).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .modifier(ChakraPatraStripedCardChrome(index: idx))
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

struct ChakraPatraMatchHistoryView: View {
    @EnvironmentObject private var access: ChakraPatraAccessState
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

struct ChakraPatraTierBadge: View {
    @EnvironmentObject private var access: ChakraPatraAccessState
    let entry: IndianCardGameEntry
    var body: some View {
        let unlocked = access.isPro || entry.tier == .free
        Text(access.remainingText(for: entry))
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 6).padding(.vertical, 2)
            .background((unlocked ? ChakraPatraDesignTokens.accentBrandLight : ChakraPatraDesignTokens.accentGold).opacity(0.14))
            .foregroundStyle(unlocked ? ChakraPatraDesignTokens.accentBrandLight : ChakraPatraDesignTokens.accentGold)
            .clipShape(Capsule())
    }
}

struct ChakraPatraPaywallSheet: View {
    @EnvironmentObject private var access: ChakraPatraAccessState
    @Environment(\.dismiss) private var dismiss
    let entry: IndianCardGameEntry
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image("Game_\(entry.id)").resizable().scaledToFit().frame(width: 96, height: 96).clipShape(RoundedRectangle(cornerRadius: 18))
                Text("Unlock ChakraPatra Pro").font(.title2.bold())
                Text("Free Tier allows 3 plays/day on free decks. Activate ChakraPatra Pro to unlock all 16 Mughal Ganjifa, Dashabatar & Odishan Ganjapa decks with unlimited daily play.")
                    .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center).padding(.horizontal)
                if let status = access.purchaseStatus {
                    Text(status)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                Button {
                    Task { await access.unlockPro() }
                } label: {
                    if access.isProcessingPurchase {
                        ProgressView().tint(.white).frame(maxWidth: .infinity)
                    } else {
                        Text("Upgrade to ChakraPatra Pro (StoreKit 2)").frame(maxWidth: .infinity)
                    }
                }
                .disabled(access.isProcessingPurchase)
                .buttonStyle(ChakraPatraPrimaryButtonStyle())

                Button("Restore Purchases") {
                    Task { await access.restorePurchases() }
                }
                .disabled(access.isProcessingPurchase)
                .buttonStyle(ChakraPatraSecondaryButtonStyle())

                Button("Not Now") { dismiss() }.buttonStyle(ChakraPatraSecondaryButtonStyle())
            }
            .padding()
        }
    }
}
