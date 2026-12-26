import SwiftUI
import TactilePlatformKit
import TactilePlatformUI

@MainActor
final class KnotasAccessState: ObservableObject {
    @Published var entitlement: EntitlementTier = .pro
    @Published var quota = DailyPlayQuotaManager()
    @Published var selectedDifficulty: DifficultyLevel = .beginner
    @Published var paywallReason: String? = nil
    @Published var activeGame: TactilePuzzleEntry? = nil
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
                        self.purchaseStatusMessage = "Payment verified — Knotas Pro activated!"
                    }
                }
            }
            let refreshed = await storeKit.refreshEntitlements()
            guard let self else { return }
            if refreshed == .pro { self.entitlement = .pro }
        }
    }

    func recordOutcome(entry: TactilePuzzleEntry, level: DifficultyLevel, won: Bool, elapsedSeconds: Int) {
        stats.recordMatch(puzzleID: entry.id, puzzleName: entry.name, level: level, won: won, elapsedSeconds: elapsedSeconds)
        stats.save()
    }

    func launchGame(_ entry: TactilePuzzleEntry) {
        if quota.recordPlay(for: entry, entitlement: entitlement) {
            activeGame = entry
        } else if entry.tier == .paid {
            paywallReason = "\(entry.name) is a Pro-tier puzzle. Upgrade to Pro to unlock all 20 games and unlimited plays."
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
            self.purchaseStatusMessage = tier == .pro ? "Purchases restored — Knotas Pro active!" : "No active Pro purchase found."
            if tier == .pro { self.paywallReason = nil }
        }
    }
}

private struct PaywallItem: Identifiable {
    let id = UUID()
    let message: String
}

@main
struct KnotasApp: App {
    @StateObject private var access = KnotasAccessState()
    @State private var showSplash = true

    var body: some Scene {
        WindowGroup {
            ZStack {
                KnotasMainTabView()
                    .environmentObject(access)
                    .sheet(item: Binding(
                        get: { access.paywallReason.map { PaywallItem(message: $0) } },
                        set: { if $0 == nil { access.paywallReason = nil } }
                    )) { item in
                        KnotasPaywallSheet(message: item.message)
                            .environmentObject(access)
                    }

                if showSplash {
                    KnotasSplashView()
                        .transition(.opacity)
                        .zIndex(1)
                }
            }
            .task {
                if let capID = ProcessInfo.processInfo.environment["APPSTORE_CAPTURE_GAME"],
                   let entry = TactileCatalog.shared.entry(for: capID) {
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

struct KnotasSplashView: View {
    var body: some View {
        ZStack {
            KnotasDesignTokens.surfacePrimaryDark.ignoresSafeArea()
            VStack(spacing: 18) {
                Spacer()
                Image("KnotasHeroBanner")
                    .resizable()
                    .scaledToFill()
                    .frame(height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(KnotasDesignTokens.accentBrandDark.opacity(0.35), lineWidth: 1))
                    .padding(.horizontal, 24)
                VStack(spacing: 6) {
                    Text("Knotas").font(.system(size: 34, weight: .bold, design: .rounded)).foregroundStyle(.white)
                    Text("Knots, Towers & Mechanical Puzzles").font(.subheadline).foregroundStyle(KnotasDesignTokens.accentBrandDark)
                }
                Spacer()
                Text("by Neutron Binary").font(.caption2).foregroundStyle(.white.opacity(0.55)).padding(.bottom, 28)
            }
        }
    }
}

struct KnotasMainTabView: View {
    var body: some View {
        TabView {
            KnotasDiscoverView()
                .tabItem { Label("Knotas", systemImage: "point.3.connected.trianglepath.dotted") }
            KnotasPlayHubView()
                .tabItem { Label("Play", systemImage: "play.circle.fill") }
            KnotasRulesCoachView()
                .tabItem { Label("Rules & Coach", systemImage: "book.closed.fill") }
        }
    }
}

struct KnotasDiscoverView: View {
    @EnvironmentObject private var access: KnotasAccessState
    @State private var selectedCategory: TactileCategory? = nil
    private let catalog = TactileCatalog.shared

    var filtered: [TactilePuzzleEntry] {
        guard let cat = selectedCategory else { return catalog.entries }
        return catalog.entries.filter { $0.category == cat }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                KnotasTabBanner(title: "Knotas", subtitle: "20 Tactile & Mechanical Puzzles • by Neutron Binary")

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        Button("All (20)") { selectedCategory = nil }
                            .buttonStyle(KnotasSecondaryButtonStyle(isActive: selectedCategory == nil))
                        ForEach(TactileCategory.allCases, id: \.self) { cat in
                            Button(cat.displayName) { selectedCategory = cat }
                                .buttonStyle(KnotasSecondaryButtonStyle(isActive: selectedCategory == cat))
                        }
                    }
                    .padding(.horizontal)
                }

                List(Array(filtered.enumerated()), id: \.element.id) { idx, entry in
                    Button {
                        access.launchGame(entry)
                    } label: {
                        HStack(spacing: 12) {
                            Image("Game_\(entry.id)")
                                .resizable()
                                .scaledToFill()
                                .frame(width: 44, height: 44)
                                .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).stroke(Color.white.opacity(0.45), lineWidth: 1))
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 6) {
                                    Text(entry.name)
                                        .font(.system(.subheadline, design: .rounded).weight(.bold))
                                        .shadow(color: KnotasDesignTokens.accentBrandLight.opacity(0.16), radius: 0.5, x: 0, y: 1)
                                    KnotasTierBadge(entry: entry)
                                    Spacer()
                                    Text(entry.parSummary)
                                        .font(.caption2.weight(.semibold))
                                        .padding(.horizontal, 7).padding(.vertical, 3)
                                        .background(KnotasDesignTokens.accentGold.opacity(0.14))
                                        .foregroundStyle(KnotasDesignTokens.accentGold)
                                        .clipShape(Capsule())
                                }
                                Text(entry.description).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                            }
                        }
                        .modifier(KnotasStripedCardChrome(index: idx))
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
                TactileGameHostView(entry: entry, level: access.selectedDifficulty) { lvl, won, secs in
                    access.recordOutcome(entry: entry, level: lvl, won: won, elapsedSeconds: secs)
                }
            }
        }
    }

    private func assetName(for category: TactileCategory) -> String {
        switch category {
        case .knotsAndRopes: "CategoryKnotsRopes"
        case .towersAndBlocks: "CategoryTowersBlocks"
        case .sortingAndState: "CategorySortingState"
        case .gearsAndLocks: "CategoryGearsLocks"
        }
    }
}

struct KnotasPlayHubView: View {
    @EnvironmentObject private var access: KnotasAccessState
    private let catalog = TactileCatalog.shared

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                KnotasTabBanner(title: "Play", subtitle: "\(catalog.entries.count) Tactile Games • by Neutron Binary")

                HStack {
                    Picker("Level", selection: $access.selectedDifficulty) {
                        ForEach(DifficultyLevel.allCases) { lvl in Text(lvl.displayName).tag(lvl) }
                    }.pickerStyle(.segmented)

                    NavigationLink {
                        KnotasHistoryView()
                    } label: {
                        Text(access.stats.summaryRatio)
                            .font(.caption.monospacedDigit().bold())
                            .padding(.horizontal, 8).padding(.vertical, 5)
                            .background(KnotasDesignTokens.accentBrandLight.opacity(0.14))
                            .foregroundStyle(KnotasDesignTokens.accentBrandLight)
                            .clipShape(Capsule())
                    }
                }
                .padding(.horizontal)

                List {
                    ForEach(TactileCategory.allCases, id: \.self) { cat in
                        let items = catalog.entries.filter { $0.category == cat }
                        Section {
                            ForEach(Array(items.enumerated()), id: \.element.id) { idx, entry in
                                Button {
                                    access.launchGame(entry)
                                } label: {
                                    HStack(spacing: 10) {
                                        Image("Game_\(entry.id)")
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 36, height: 36)
                                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                            .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(Color.white.opacity(0.45), lineWidth: 1))
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(entry.name)
                                                .font(.system(.subheadline, design: .rounded).weight(.bold))
                                                .shadow(color: KnotasDesignTokens.accentBrandLight.opacity(0.16), radius: 0.5, x: 0, y: 1)
                                            KnotasTierBadge(entry: entry)
                                        }
                                        Spacer()
                                        Text(entry.parSummary).font(.caption2).foregroundStyle(.secondary)
                                    }
                                    .modifier(KnotasStripedCardChrome(index: idx))
                                }
                                .buttonStyle(.plain)
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                            }
                        } header: {
                            Text(cat.displayName).font(.caption.weight(.bold)).textCase(.uppercase).foregroundStyle(KnotasDesignTokens.accentBrandLight)
                        }
                    }
                }
                .listStyle(.plain)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $access.activeGame) { entry in
                TactileGameHostView(entry: entry, level: access.selectedDifficulty) { lvl, won, secs in
                    access.recordOutcome(entry: entry, level: lvl, won: won, elapsedSeconds: secs)
                }
            }
        }
    }
}

struct KnotasRulesCoachView: View {
    @EnvironmentObject private var access: KnotasAccessState
    private let catalog = TactileCatalog.shared
    @State private var selectedID = "untangle_planarity"

    var body: some View {
        NavigationStack {
            VStack(spacing: 8) {
                KnotasTabBanner(title: "Rules & Coach", subtitle: "Mechanics, Par & Legal • by Neutron Binary")

                List {
                    Section {
                        Picker("Game", selection: $selectedID) {
                            ForEach(catalog.entries, id: \.id) { Text($0.name).tag($0.id) }
                        }
                        .font(.system(.subheadline, design: .rounded).weight(.semibold))
                        .modifier(KnotasStripedCardChrome(index: 0))
                        .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                    } header: { headerText("Select Game") }

                    Section {
                        KnotasThemePicker()
                            .modifier(KnotasStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                    } header: { headerText("Board Appearance") }

                    if let entry = catalog.entry(for: selectedID), let spec = catalog.rules(for: selectedID) {
                        Section {
                            let steps = [spec.setup] + spec.winConditions + spec.forbiddenMoves.map { "Avoid: \($0)" }
                            VStack(alignment: .leading, spacing: 6) {
                                Text("How to Play (Step-by-Step)").font(.system(.subheadline, design: .rounded).weight(.bold))
                                ForEach(Array(steps.enumerated()), id: \.offset) { sIdx, step in
                                    HStack(alignment: .top, spacing: 6) {
                                        Text("\(sIdx + 1)")
                                            .font(.caption2.monospacedDigit().bold())
                                            .foregroundStyle(.white)
                                            .frame(width: 18, height: 18)
                                            .background(KnotasDesignTokens.accentBrandLight)
                                            .clipShape(Circle())
                                        Text(step).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(KnotasStripedCardChrome(index: 0))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Puzzle Background & Par").font(.system(.subheadline, design: .rounded).weight(.bold))
                                Text("\(entry.description) Benchmark: \(entry.parSummary) (\(entry.category.displayName)).").font(.caption).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(KnotasStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Playable Rules & Conventions").font(.system(.subheadline, design: .rounded).weight(.bold))
                                Text("Win: \(spec.winConditions.joined(separator: " • ")) Forbidden: \(spec.forbiddenMoves.joined(separator: " • "))").font(.caption).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(KnotasStripedCardChrome(index: 0))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                            VStack(alignment: .leading, spacing: 6) {
                                Text("Winning Strategies").font(.system(.subheadline, design: .rounded).weight(.bold))
                                HStack(alignment: .top, spacing: 6) {
                                    Image(systemName: "lightbulb.fill")
                                        .font(.caption2)
                                        .foregroundStyle(KnotasDesignTokens.accentGold)
                                        .padding(.top, 2)
                                    Text(spec.strategyTip).font(.caption).foregroundStyle(.secondary)
                                }
                                HStack(alignment: .top, spacing: 6) {
                                    Image(systemName: "lightbulb.fill")
                                        .font(.caption2)
                                        .foregroundStyle(KnotasDesignTokens.accentGold)
                                        .padding(.top, 2)
                                    Text("Use Stage 1–20 progression per difficulty to master patterns from simple layouts to deep multi-step solves.").font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .modifier(KnotasStripedCardChrome(index: 1))
                            .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))
                        } header: { headerText("Rules, Background & Strategy") }
                    }

                    Section {
                        NavigationLink {
                            KnotasLegalDocView(title: "Privacy Policy", sections: [
                                ("1. On-Device Processing & Zero Tracking", "Knotas runs all topological, recursive, and state-machine solvers strictly on your device. Neutron Binary collects zero personal identifiers, zero behavioral analytics, and includes no third-party advertising or tracking SDKs."),
                                ("2. Local Storage & Match History", "Game boards, Win:Loss records, daily quotas, hints, and theme preferences remain exclusively in local device storage and are erased if the app is deleted."),
                                ("3. StoreKit 2 & Payment Privacy", "Knotas Pro subscriptions and unlocks are processed natively via Apple StoreKit 2; Neutron Binary never receives, accesses, or stores payment card or Apple ID details."),
                                ("4. Children's Privacy (COPPA / GDPR-K)", "Knotas does not knowingly collect or store personal data from children under 13 or any user."),
                                ("5. Policy Updates", "Material updates to this Privacy Policy will be reflected directly in this section of the app.")
                            ])
                        } label: {
                            Text("Privacy Policy").font(.system(.subheadline, design: .rounded).weight(.bold))
                        }
                        .modifier(KnotasStripedCardChrome(index: 0))
                        .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 4, leading: 14, bottom: 4, trailing: 14))

                        NavigationLink {
                            KnotasLegalDocView(title: "Disclaimers & Terms", sections: [
                                ("1. As-Is Warranty Disclaimer", "Knotas is provided \"AS IS\" and \"AS AVAILABLE\" without express or implied warranties of merchantability, fitness for a particular purpose, non-infringement, or uninterrupted error-free operation."),
                                ("2. Limitation of Liability", "To the maximum extent permitted by applicable law, Neutron Binary and its developers shall not be liable for any indirect, incidental, special, consequential, or punitive damages, or loss of data, progress, or device functionality arising from use of Knotas."),
                                ("3. Recreational & Educational Purpose Only", "Knotas is strictly for recreational puzzle-solving and spatial reasoning; no professional advice, wagering, or real-money rewards are offered."),
                                ("4. Classic Puzzle Heritage", "Knotas includes original digital implementations of classic mathematical and mechanical puzzles such as Tower of Hanoi, Baguenaudier (Chinese Rings), Klotski, and Knight's Tour."),
                                ("5. Free & Pro Tiers", "Free Tier offers 9 core games (3 plays/day each). Knotas Pro unlocks all 20 games and unlimited daily plays via Apple StoreKit 2, subject to Apple App Store terms."),
                                ("6. Indemnification & Governing Law", "You agree to use Knotas lawfully and indemnify Neutron Binary against claims arising from misuse, governed by applicable laws.")
                            ])
                        } label: {
                            Text("Disclaimers & Terms of Use").font(.system(.subheadline, design: .rounded).weight(.bold))
                        }
                        .modifier(KnotasStripedCardChrome(index: 1))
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
        Text(t).font(.caption.weight(.bold)).textCase(.uppercase).foregroundStyle(KnotasDesignTokens.accentBrandLight)
    }
}

struct KnotasLegalDocView: View {
    let title: String
    let sections: [(String, String)]
    var body: some View {
        VStack(spacing: 8) {
            KnotasTabBanner(title: title, subtitle: "Documentation • by Neutron Binary")
            List {
                ForEach(Array(sections.enumerated()), id: \.element.0) { idx, sec in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(sec.0).font(.system(.subheadline, design: .rounded).weight(.bold))
                        Text(sec.1).font(.caption).foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .modifier(KnotasStripedCardChrome(index: idx))
                    .listRowSeparator(.hidden).listRowBackground(Color.clear).listRowInsets(EdgeInsets(top: 5, leading: 14, bottom: 5, trailing: 14))
                }
            }
            .listStyle(.plain)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct KnotasHistoryView: View {
    @EnvironmentObject private var access: KnotasAccessState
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
                                Text(item.won ? "Solved in \(item.elapsedSeconds)s" : "Lost after \(item.elapsedSeconds)s").font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Win : Loss History")
    }
}

struct KnotasTierBadge: View {
    @EnvironmentObject private var access: KnotasAccessState
    let entry: TactilePuzzleEntry
    var body: some View {
        HStack(spacing: 4) {
            Text(entry.tier == .free ? "FREE" : "PRO")
                .font(.system(size: 10, weight: .bold))
                .padding(.horizontal, 6).padding(.vertical, 2)
                .background((entry.tier == .free ? Color.green : KnotasDesignTokens.accentGold).opacity(0.16))
                .foregroundStyle(entry.tier == .free ? Color.green : KnotasDesignTokens.accentGold)
                .clipShape(Capsule())
            if access.entitlement == .free && entry.tier == .free, let rem = access.quota.remainingPlays(for: entry, entitlement: .free) {
                Text("\(rem)/3 left").font(.system(size: 10, weight: .medium)).foregroundStyle(.secondary)
            }
        }
    }
}

struct KnotasPaywallSheet: View {
    let message: String
    @EnvironmentObject private var access: KnotasAccessState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "crown.fill").font(.system(size: 48)).foregroundStyle(.yellow)
            Text("Knotas Pro").font(.title2.bold())
            Text(message).font(.body).multilineTextAlignment(.center).foregroundStyle(.secondary).padding(.horizontal)
            Button {
                access.upgradeToPro()
            } label: {
                if access.isProcessingPurchase { ProgressView().tint(.white).frame(maxWidth: .infinity) }
                else { Text("Upgrade to Pro (StoreKit 2)").frame(maxWidth: .infinity) }
            }
            .disabled(access.isProcessingPurchase)
            .buttonStyle(KnotasPrimaryButtonStyle())
            .padding(.horizontal)

            Button("Restore Purchases") { access.restorePurchases() }.buttonStyle(KnotasSecondaryButtonStyle())
            Button("Stay on Free Tier") { dismiss() }.font(.footnote.weight(.medium)).foregroundStyle(.secondary)
        }
        .padding()
        .onChange(of: access.entitlement) { _, v in if v == .pro { dismiss() } }
    }
}
