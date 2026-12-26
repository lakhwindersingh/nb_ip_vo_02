import SwiftUI
import IndianCardKit
import IndianCardUI

@MainActor
final class ChakraAccessState: ObservableObject {
    @Published var selectedDifficulty: DifficultyLevel = .beginner
    @Published var stats: PlayerStatsStore = PlayerStatsStore.load()
    @Published var activeGame: IndianCardGameEntry? = nil
    @Published var paywallGame: IndianCardGameEntry? = nil
    @Published var quota = DailyPlayQuotaManager()
    @Published var isPro: Bool = false
    @Published var isProcessingPurchase: Bool = false
    @Published var purchaseStatus: String? = nil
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
        if entry.tier == .paid { return "Chakra Pro" }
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
struct ChakraApp: App {
    @StateObject private var access = ChakraAccessState()
    @State private var showSplash = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                TabView {
                    ChakraHomeView()
                        .tabItem { Label("Chakra", systemImage: "circle.hexagongrid.fill") }
                    ChakraPlayView()
                        .tabItem { Label("Play", systemImage: "suit.club.fill") }
                    ChakraRulesHistoryView()
                        .tabItem { Label("Rules & History", systemImage: "book.closed.fill") }
                }
                .environmentObject(access)

                if showSplash {
                    ChakraSplashOverlay()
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
                ChakraPaywallSheet(entry: entry)
                    .environmentObject(access)
            }
        }
    }
}

struct ChakraSplashOverlay: View {
    var body: some View {
        ZStack {
            ChakraDesignTokens.surfacePrimaryDark.ignoresSafeArea()
            VStack(spacing: 16) {
                Image("ChakraHeroBanner")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 320)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(color: ChakraDesignTokens.accentGold.opacity(0.30), radius: 14)
                Text("Chakra")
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

struct ChakraHomeView: View {
    @EnvironmentObject private var access: ChakraAccessState
    private let catalog = IndianCardCatalog.shared

    var body: some View {
        NavigationStack {
            VStack(spacing: 10) {
                ChakraTabBanner(title: "Chakra", subtitle: "Dashabatar, Ganjapa & Ganjifa • by Neutron Binary")
                ScrollView {
                    VStack(spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Circular Trick-Taking Heritage").font(.headline.bold())
                                Text("16 decks across Mughal Ganjifa, Bishnupur Dashabatar & Odishan Ganjapa").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            NavigationLink {
                                ChakraMatchHistoryView()
                            } label: {
                                Text(access.stats.summaryRatio)
                                    .font(.caption.monospacedDigit().bold())
                                    .padding(.horizontal, 10).padding(.vertical, 6)
                                    .background(ChakraDesignTokens.accentBrandLight.opacity(0.14))
                                    .foregroundStyle(ChakraDesignTokens.accentBrandLight)
                                    .clipShape(Capsule())
                            }
                        }
                        .modifier(ChakraStripedCardChrome(index: 0))

                        ForEach(Array(catalog.entries.prefix(6).enumerated()), id: \.element.id) { idx, entry in
                            Button {
                                access.launchGame(entry)
                            } label: {
                                HStack(spacing: 10) {
                                    Image("Game_\(entry.id)")
                                        .resizable().scaledToFill().frame(width: 40, height: 40)
                                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(entry.name).font(.system(.subheadline, design: .rounded).weight(.bold))
                                        Text(entry.summary).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                                    }
                                    Spacer()
                                    ChakraTierBadge(entry: entry)
                                }
                                .modifier(ChakraStripedCardChrome(index: idx + 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 14)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $access.activeGame) { entry in
                ChakraGameHostView(entry: entry, level: access.selectedDifficulty) { lvl, won, secs in
                    access.recordOutcome(entry: entry, level: lvl, won: won, elapsedSeconds: secs)
                }
            }
        }
    }
}

struct ChakraPlayView: View {
    @EnvironmentObject private var access: ChakraAccessState
    private let catalog = IndianCardCatalog.shared

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                ChakraTabBanner(title: "Play", subtitle: "\(catalog.entries.count) Circular Card Games • by Neutron Binary")

                HStack {
                    Text("Traditional Trick-Taking Rules")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                    Spacer()
                    NavigationLink {
                        ChakraMatchHistoryView()
                    } label: {
                        Text(access.stats.summaryRatio)
                            .font(.caption.monospacedDigit().bold())
                            .padding(.horizontal, 8).padding(.vertical, 5)
                            .background(ChakraDesignTokens.accentBrandLight.opacity(0.14))
                            .foregroundStyle(ChakraDesignTokens.accentBrandLight)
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
                                        Image("Game_\(entry.id)")
                                            .resizable().scaledToFill().frame(width: 36, height: 36)
                                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                            .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.white.opacity(0.45), lineWidth: 1))
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(entry.name)
                                                .font(.system(.subheadline, design: .rounded).weight(.bold))
                                            ChakraTierBadge(entry: entry)
                                        }
                                        Spacer()
                                        Text(entry.region).font(.caption2).foregroundStyle(.secondary)
                                    }
                                    .modifier(ChakraStripedCardChrome(index: idx))
                                }
                                .buttonStyle(.plain)
                                .listRowSeparator(.hidden).listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                            }
                        } header: {
                            Text(cat.displayName).font(.caption.weight(.bold)).textCase(.uppercase).foregroundStyle(ChakraDesignTokens.accentBrandLight)
                        }
                    }
                }
                .listStyle(.plain)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $access.activeGame) { entry in
                ChakraGameHostView(entry: entry, level: access.selectedDifficulty) { lvl, won, secs in
                    access.recordOutcome(entry: entry, level: lvl, won: won, elapsedSeconds: secs)
                }
            }
        }
    }
}

struct ChakraRulesHistoryView: View {
    private let catalog = IndianCardCatalog.shared
    @State private var selectedID = "mughal_ganjifa_day_night"

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                ChakraTabBanner(title: "Rules & History", subtitle: "Suits, Strategies & Legal • by Neutron Binary")
                List {
                    Section {
                        Picker("Game", selection: $selectedID) {
                            ForEach(catalog.entries, id: \.id) { Text($0.name).tag($0.id) }
                        }
                        .font(.system(.subheadline, design: .rounded).weight(.semibold))
                        .modifier(ChakraStripedCardChrome(index: 0))
                        .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                    } header: { headerText("Select Game") }

                    Section {
                        ChakraThemePicker()
                            .modifier(ChakraStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                    } header: { headerText("Board Appearance") }

                    if let entry = catalog.entry(for: selectedID) {
                        Section {
                            let guide = catalog.guide(for: entry)
                            VStack(alignment: .leading, spacing: 6) {
                                Text("How to Play (Step-by-Step)").font(.system(.subheadline, design: .rounded).weight(.bold))
                                ForEach(Array(guide.howToPlaySteps.enumerated()), id: \.offset) { sIdx, step in
                                    HStack(alignment: .top, spacing: 6) {
                                        Text("\(sIdx + 1)")
                                            .font(.caption2.monospacedDigit().bold())
                                            .foregroundStyle(.white)
                                            .frame(width: 18, height: 18)
                                            .background(ChakraDesignTokens.accentBrandLight)
                                            .clipShape(Circle())
                                        Text(step).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(ChakraStripedCardChrome(index: 0))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Historical Evidence & Origin").font(.system(.subheadline, design: .rounded).weight(.bold))
                                Text(guide.historyAndOrigin).font(.caption).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(ChakraStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Playable Rules & Conventions").font(.system(.subheadline, design: .rounded).weight(.bold))
                                Text(entry.playableRulesSummary).font(.caption).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(ChakraStripedCardChrome(index: 0))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 6) {
                                Text("Winning Strategies").font(.system(.subheadline, design: .rounded).weight(.bold))
                                ForEach(Array(guide.strategies.enumerated()), id: \.offset) { _, strat in
                                    HStack(alignment: .top, spacing: 6) {
                                        Image(systemName: "lightbulb.fill")
                                            .font(.caption2)
                                            .foregroundStyle(ChakraDesignTokens.accentGold)
                                            .padding(.top, 2)
                                        Text(strat).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(ChakraStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                        } header: { headerText("Rules, History & Strategy") }
                    }

                    Section {
                        NavigationLink {
                            ChakraLegalDocView(title: "Privacy Policy", sections: [
                                ("1. On-Device Processing & Zero Tracking", "Chakra runs all trick-taking engines, Hukm evaluators, and AI opponents strictly on your device. Neutron Binary collects zero personal identifiers, zero behavioral analytics, and includes no third-party advertising or tracking SDKs."),
                                ("2. Local Storage & Match History", "Win:Loss match records, daily play quotas, and theme preferences remain exclusively in local device storage and are removed if the app is deleted."),
                                ("3. StoreKit 2 & Payment Privacy", "All Chakra Pro unlocks are handled natively by Apple StoreKit 2; Neutron Binary never receives payment card details or Apple ID credentials."),
                                ("4. Children's Privacy (COPPA / GDPR-K)", "Chakra does not knowingly collect or store personal data from children under 13 or any user."),
                                ("5. Policy Updates", "Material updates to this Privacy Policy are reflected directly in this section.")
                            ])
                        } label: {
                            Text("Privacy Policy").font(.system(.subheadline, design: .rounded).weight(.bold))
                        }
                        .modifier(ChakraStripedCardChrome(index: 0))
                        .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                        NavigationLink {
                            ChakraLegalDocView(title: "Disclaimers & Terms", sections: [
                                ("1. As-Is Warranty Disclaimer", "Chakra is provided \"AS IS\" and \"AS AVAILABLE\" without express or implied warranties of merchantability, fitness for a particular purpose, non-infringement, or uninterrupted error-free operation."),
                                ("2. Limitation of Liability", "To the maximum extent permitted by applicable law, Neutron Binary and its developers shall not be liable for any indirect, incidental, special, consequential, or punitive damages, or loss of data or progress arising from use of Chakra."),
                                ("3. Recreational & Cultural Purpose Only", "Chakra is strictly for cultural education and recreational card play; no real-money wagering, gambling, or financial advice is offered."),
                                ("4. Regional Ganjifa & Ganjapa Traditions", "Mughal Ganjifa, Bishnupur Dashabatar, and Odishan Ganjapa preserve diverse regional conventions; Chakra documents its standardized playable rule choices transparently."),
                                ("5. Free & Pro Tiers", "Free Tier includes core games (3 plays/day each). Chakra Pro unlocks all 16 games and unlimited daily plays via Apple StoreKit 2."),
                                ("6. Indemnification & Governing Law", "You agree to use Chakra lawfully and indemnify Neutron Binary against claims arising from misuse, governed by applicable laws.")
                            ])
                        } label: {
                            Text("Disclaimers & Terms of Use").font(.system(.subheadline, design: .rounded).weight(.bold))
                        }
                        .modifier(ChakraStripedCardChrome(index: 1))
                        .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                    } header: { headerText("Privacy & Disclaimers") }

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
        }
    }

    private func headerText(_ t: String) -> some View {
        Text(t).font(.caption.weight(.bold)).textCase(.uppercase).foregroundStyle(ChakraDesignTokens.accentBrandLight)
    }
}

struct ChakraLegalDocView: View {
    let title: String
    let sections: [(String, String)]
    var body: some View {
        VStack(spacing: 8) {
            ChakraTabBanner(title: title, subtitle: "Documentation • by Neutron Binary")
            List {
                ForEach(Array(sections.enumerated()), id: \.element.0) { idx, sec in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(sec.0).font(.system(.subheadline, design: .rounded).weight(.bold))
                        Text(sec.1).font(.caption).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .modifier(ChakraStripedCardChrome(index: idx))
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

struct ChakraMatchHistoryView: View {
    @EnvironmentObject private var access: ChakraAccessState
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

struct ChakraTierBadge: View {
    @EnvironmentObject private var access: ChakraAccessState
    let entry: IndianCardGameEntry
    var body: some View {
        let unlocked = access.isPro || entry.tier == .free
        Text(access.remainingText(for: entry))
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 6).padding(.vertical, 2)
            .background((unlocked ? ChakraDesignTokens.accentBrandLight : ChakraDesignTokens.accentGold).opacity(0.14))
            .foregroundStyle(unlocked ? ChakraDesignTokens.accentBrandLight : ChakraDesignTokens.accentGold)
            .clipShape(Capsule())
    }
}

struct ChakraPaywallSheet: View {
    @EnvironmentObject private var access: ChakraAccessState
    @Environment(\.dismiss) private var dismiss
    let entry: IndianCardGameEntry
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image("Game_\(entry.id)").resizable().scaledToFit().frame(width: 96, height: 96).clipShape(RoundedRectangle(cornerRadius: 18))
                Text("Unlock Chakra Pro").font(.title2.bold())
                Text("Free Tier allows 3 plays/day on free decks. Activate Chakra Pro to unlock all 16 Mughal Ganjifa, Dashabatar & Odishan Ganjapa decks with unlimited daily play.")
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
                        Text("Upgrade to Chakra Pro (StoreKit 2)").frame(maxWidth: .infinity)
                    }
                }
                .disabled(access.isProcessingPurchase)
                .buttonStyle(ChakraPrimaryButtonStyle())

                Button("Restore Purchases") {
                    Task { await access.restorePurchases() }
                }
                .disabled(access.isProcessingPurchase)
                .buttonStyle(ChakraSecondaryButtonStyle())

                Button("Not Now") { dismiss() }.buttonStyle(ChakraSecondaryButtonStyle())
            }
            .padding()
        }
    }
}
