import SwiftUI
import RoomBoardKit

private enum RoomBoardAdaptiveColors {
    static func page(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark
            ? Color(red: 0.08, green: 0.09, blue: 0.12)
            : Color(red: 0.96, green: 0.97, blue: 0.98)
    }

    static func card(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark
            ? Color(red: 0.14, green: 0.16, blue: 0.20)
            : .white
    }

    static func gameRow(_ index: Int, for colorScheme: ColorScheme) -> Color {
        if colorScheme == .dark {
            return index % 2 == 0
                ? Color(red: 0.14, green: 0.16, blue: 0.20)
                : Color(red: 0.17, green: 0.19, blue: 0.24)
        }
        return index % 2 == 0 ? .white : Color(red: 0.95, green: 0.96, blue: 0.97)
    }

    static func badge(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? .white.opacity(0.10) : .black.opacity(0.06)
    }

    static func outline(for colorScheme: ColorScheme, highContrast: Bool = false) -> Color {
        colorScheme == .dark ? .white.opacity(highContrast ? 0.48 : 0.12) : .black.opacity(highContrast ? 0.42 : 0.08)
    }

    static func accent(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark
            ? Color(red: 0.66, green: 0.75, blue: 1.0)
            : Color(red: 0.24, green: 0.34, blue: 0.68)
    }
}

// MARK: - Neutron Binary Standardized 3D Glassy Button & Pill Styles
public struct RoomBoardGlassyButtonStyle: ButtonStyle {
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    public var tint: Color = Color(red: 0.24, green: 0.34, blue: 0.68)
    public var compact: Bool = false

    public init(tint: Color = Color(red: 0.24, green: 0.34, blue: 0.68), compact: Bool = false) {
        self.tint = tint
        self.compact = compact
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(compact ? .caption.weight(.semibold) : .subheadline.weight(.semibold))
            .fontDesign(.rounded)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, compact ? 11 : 14)
            .padding(.vertical, compact ? 7 : 9)
            .frame(minWidth: 48, minHeight: 48)
            .background(
                ZStack {
                    LinearGradient(
                        colors: [
                            tint.opacity(configuration.isPressed ? 0.72 : 0.92),
                            tint.opacity(configuration.isPressed ? 0.95 : 1.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    LinearGradient(
                        colors: [Color.white.opacity(0.28), Color.clear],
                        startPoint: .top,
                        endPoint: .center
                    )
                }
            )
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .stroke(Color.white.opacity(accessibilityContrast == .increased ? 0.9 : 0.45), lineWidth: accessibilityContrast == .increased ? 2 : 1)
            )
            .shadow(color: tint.opacity(0.28), radius: 3, x: 0, y: 2)
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
    }
}

private struct RoomBoardControlPillModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast

    func body(content: Content) -> some View {
        let accent = RoomBoardAdaptiveColors.accent(for: colorScheme)
        content
            .font(.caption.weight(.semibold))
            .fontDesign(.rounded)
            .foregroundStyle(accent)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .frame(maxWidth: .infinity, minHeight: 40)
            .background(accent.opacity(0.12), in: Capsule())
            .overlay(
                Capsule()
                    .strokeBorder(accent.opacity(accessibilityContrast == .increased ? 0.72 : 0.32), lineWidth: accessibilityContrast == .increased ? 1.8 : 1)
            )
    }
}

public struct RoomBoardRootView: View {
    @StateObject private var session = RoomBoardSession(gameID: .chineseCheckers, seatCount: 2)
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var accessibilityContrast
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var selectedTab: Int = 0
    @State private var showP2PSheet = false
    @State private var showSplash = true
    @State private var matchAdvanceTask: Task<Void, Never>?
    @State private var bannerPulse = false

    public init() {}

    public var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                playTab
                    .tabItem { Label("Play", systemImage: "gamecontroller.fill") }
                    .tag(0)

                gamesListTab
                    .tabItem { Label("Games", systemImage: "square.grid.2x2.fill") }
                    .tag(1)

                RoomBoardRulesView(metadata: RoomGameCatalog.metadata(for: session.gameID), boardTheme: $session.boardTheme, boardZoom: $session.boardZoom)
                    .tabItem { Label("Rules & Coach", systemImage: "book.fill") }
                    .tag(2)

                RoomBoardPrivacyView()
                    .tabItem { Label("Privacy", systemImage: "hand.raised.fill") }
                    .tag(3)
            }
            .tint(RoomBoardAdaptiveColors.accent(for: colorScheme))

            if showSplash {
                RoomBoardSplashView {
                    withAnimation(.easeOut(duration: 0.3)) { showSplash = false }
                }
                .transition(.opacity)
                .zIndex(10)
            }
        }
        .sheet(isPresented: $showP2PSheet) {
            RoomBoardP2PLobbySheet(session: session)
        }
        .onAppear {
            if let capID = ProcessInfo.processInfo.environment["APPSTORE_CAPTURE_GAME"],
               let gid = RoomGameID(rawValue: capID) {
                showSplash = false
                session.switchGame(gid)
                return
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
                withAnimation(.easeOut(duration: 0.35)) { showSplash = false }
            }
        }
    }

    // MARK: - Play Tab
    private var playTab: some View {
        let meta = RoomGameCatalog.metadata(for: session.gameID)
        return VStack(spacing: 8) {
            VStack(spacing: 6) {
            // Compact Top Banner
            HStack(spacing: 10) {
                Image(meta.tileAssetName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 34, height: 34)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.black.opacity(0.15), lineWidth: 1))
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 1) {
                    Text(meta.title)
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .shadow(color: .black.opacity(0.08), radius: 1, x: 0, y: 1)
                    Text(session.p2p.connectedPeers.isEmpty ? "RoomBoard • \(session.topology.rawValue)" : "P2P Room • \(session.p2p.connectedPeers.count + 1) Devices")
                        .font(.system(.caption2, design: .rounded).weight(.medium))
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    showP2PSheet = true
                } label: {
                    Label("Room P2P", systemImage: "antenna.radiowaves.left.and.right")
                }
                .buttonStyle(RoomBoardGlassyButtonStyle(tint: Color(red: 0.24, green: 0.34, blue: 0.68), compact: true))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)

            // Uniform Control Pills
            controlPills(meta)

            // Status Pill
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .top, spacing: 8) {
                    Circle()
                        .fill(seatColor(session.snapshot.currentSeat))
                        .frame(width: 11, height: 11)
                        .overlay(Circle().stroke(Color.white.opacity(0.6), lineWidth: 1))
                        .accessibilityHidden(true)
                    Text(session.snapshot.statusMessage)
                        .font(.system(.footnote, design: .rounded).weight(.medium))
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !session.snapshot.lastDice.isEmpty {
                    Text("Dice: \(session.snapshot.lastDice.map(String.init).joined(separator: ", "))")
                        .font(.system(.caption, design: .rounded).weight(.bold))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(Color.orange.opacity(0.18))
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Game status")
            .accessibilityValue(session.snapshot.statusMessage + (session.snapshot.lastDice.isEmpty ? "" : ", dice: \(session.snapshot.lastDice.map(String.init).joined(separator: ", "))"))

            if let err = session.errorBanner {
                Text(err)
                    .font(.system(.caption, design: .rounded).weight(.semibold))
                    .foregroundStyle(.red)
                    .padding(.horizontal, 12)
                    .accessibilityLabel("Error: \(err)")
            }
            }
            .padding(.vertical, 6)
            .background(RoomBoardAdaptiveColors.card(for: colorScheme))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(RoomBoardAdaptiveColors.outline(for: colorScheme, highContrast: accessibilityContrast == .increased), lineWidth: accessibilityContrast == .increased ? 2 : 1)
                    .allowsHitTesting(false)
            }
            .padding(.horizontal, 10)

            // Virtual Board or Controller
            ZStack {
                if session.topology == .centerTable && session.isControllerOnlyOnThisDevice {
                    controllerOnlyView
                } else {
                    RoomBoardCanvasView(session: session)
                        .padding(.horizontal, 8)
                        .frame(maxWidth: 900)
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                        .clipped()
                        .zIndex(0)
                        .disabled(!session.isLocalTurnAllowed)
                }

                if session.snapshot.isFinished {
                    Button {
                        startNextMatch()
                    } label: {
                        VStack(spacing: 5) {
                            HStack(spacing: 8) {
                                Image(systemName: "sparkles")
                                    .foregroundStyle(.yellow)
                                Text(session.snapshot.winnerSeat.map { "Seat \($0 + 1) Wins!" } ?? "Match Complete!")
                                    .font(.headline.weight(.bold))
                                    .foregroundStyle(.primary)
                            }
                            Text(meta.title)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.primary)
                            Text(session.snapshot.statusMessage)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                            Text("Tap for next match")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(RoomBoardAdaptiveColors.accent(for: colorScheme))
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .frame(minWidth: 260, minHeight: 48)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(Color.yellow.opacity(0.85), lineWidth: 1.5))
                        .shadow(color: .black.opacity(0.18), radius: 12, y: 5)
                        .scaleEffect(!reduceMotion && bannerPulse ? 1.04 : 1.0)
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 18)
                    .zIndex(2)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .accessibilityElement(children: .combine)
                    .accessibilityHint("Double tap to start the next match immediately.")
                }

                if let passSeat = session.passCurtainSeat {
                    VStack(spacing: 14) {
                        Text("Pass Device to Seat \(passSeat + 1)")
                            .font(.system(.title3, design: .rounded).weight(.bold))
                        Text("Tap Ready when Seat \(passSeat + 1) is holding the device.")
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(.secondary)
                        Button("Seat \(passSeat + 1) Ready") {
                            session.passCurtainSeat = nil
                        }
                        .buttonStyle(RoomBoardGlassyButtonStyle(tint: seatColor(passSeat)))
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.ultraThickMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .padding(12)
                }
            }
            .frame(maxHeight: .infinity)

            // Fixed-height area so selecting a piece never moves the board
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    if session.isLocalTurnAllowed {
                        ForEach(session.legalTargets.sorted(), id: \.self) { target in
                            Button("Position \(target + 1)") {
                                session.handleTap(cell: target)
                            }
                            .buttonStyle(RoomBoardGlassyButtonStyle(compact: true))
                            .accessibilityLabel("Move to position \(target + 1)")
                            .accessibilityHint("Activates this legal board target.")
                        }
                    }
                }
                .padding(.horizontal, 12)
            }
            .frame(height: 56)
            .accessibilityLabel("Available legal moves")

            actionBar
        }
        .onChange(of: session.snapshot.isFinished) { _, finished in
            matchAdvanceTask?.cancel()
            matchAdvanceTask = nil
            bannerPulse = false
            guard finished, session.p2p.connectedPeers.isEmpty else { return }
            matchAdvanceTask = Task { @MainActor in
                if !reduceMotion {
                    withAnimation(.easeInOut(duration: 0.28).repeatCount(6, autoreverses: true)) {
                        bannerPulse = true
                    }
                }
                do {
                    try await Task.sleep(for: .seconds(3.0))
                } catch {
                    return
                }
                guard !Task.isCancelled, session.snapshot.isFinished else { return }
                startNextMatch()
            }
        }
        .onDisappear {
            matchAdvanceTask?.cancel()
            matchAdvanceTask = nil
        }
    }

    private func startNextMatch() {
        matchAdvanceTask?.cancel()
        matchAdvanceTask = nil
        bannerPulse = false
        session.resetGame()
    }

    private var needsDiceRoll: Bool {
        session.gameID == .snakesAndLadders ||
            (session.gameID == .ludo && (session.snapshot.extraData["needsRoll"] ?? 1) == 1) ||
            (session.gameID == .backgammon && (session.snapshot.extraData["needsRoll"] ?? 1) == 1) ||
            (session.gameID == .royalGameOfUr && (session.snapshot.extraData["needsRoll"] ?? 1) == 1) ||
            (session.gameID == .senet && (session.snapshot.extraData["needsRoll"] ?? 1) == 1) ||
            (session.gameID == .yacht && (session.snapshot.extraData["rollsUsed"] ?? 0) < 3)
    }

    private var actionBar: some View {
        HStack(spacing: 10) {
            Button {
                session.triggerHint()
            } label: {
                Text("Hint (\(session.hintsUsed)/5)").frame(maxWidth: .infinity)
            }
            .buttonStyle(RoomBoardGlassyButtonStyle(tint: Color(red: 0.16, green: 0.56, blue: 0.32)))
            .disabled(!session.isLocalTurnAllowed || session.hintsUsed >= 5)

            if needsDiceRoll {
                Button {
                    session.rollDice()
                } label: {
                    HStack(spacing: 6) {
                        Image("InGame_RoomDice")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 22, height: 22)
                        Text("Roll Dice")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(RoomBoardGlassyButtonStyle(tint: seatColor(session.snapshot.currentSeat)))
                .disabled(!session.isLocalTurnAllowed)
                .accessibilityLabel("Roll Dice (Seat \(session.snapshot.currentSeat + 1))")
            }

            Button {
                session.resetGame()
            } label: {
                Text("New").frame(maxWidth: .infinity)
            }
            .buttonStyle(RoomBoardGlassyButtonStyle(tint: Color(red: 0.08, green: 0.52, blue: 0.48)))
            .disabled(!session.p2p.connectedPeers.isEmpty && !session.p2p.isHosting)
        }
        .frame(maxWidth: 720)
        .padding(.horizontal, 14)
        .padding(.bottom, 8)
    }

    private func controlPills(_ meta: RoomGameMetadata) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 8)], spacing: 8) {
            pillMenu("Game", value: meta.title) {
                Picker("Game", selection: Binding(
                    get: { session.gameID },
                    set: { session.switchGame($0) }
                )) {
                    ForEach(RoomGameCatalog.allGames) { game in
                        Text(game.title).tag(game.id)
                    }
                }
            }
            .disabled(!session.p2p.connectedPeers.isEmpty && !session.p2p.isHosting)

            pillMenu("Mode", value: session.topology.rawValue) {
                Picker("Mode", selection: $session.topology) {
                    ForEach(RoomTopology.allCases) { t in
                        Text(t.rawValue).tag(t)
                    }
                }
            }
            .disabled(!session.p2p.connectedPeers.isEmpty && !session.p2p.isHosting)

            if meta.maxPlayers > meta.minPlayers {
                pillMenu("Players", value: "\(session.seatCount)P") {
                    Picker("Players", selection: Binding(
                        get: { session.seatCount },
                        set: { session.switchGame(session.gameID, seatCount: $0) }
                    )) {
                        ForEach(meta.minPlayers...meta.maxPlayers, id: \.self) { count in
                            Text("\(count)P").tag(count)
                        }
                    }
                }
                .disabled(!session.p2p.connectedPeers.isEmpty && !session.p2p.isHosting)
            }

            if session.topology == .centerTable {
                Toggle("Controller", isOn: $session.isControllerOnlyOnThisDevice)
                    .toggleStyle(.button)
                    .font(.system(.caption, design: .rounded).weight(.semibold))
            }
        }
        .frame(maxWidth: 720)
        .padding(.horizontal, 12)
    }

    private func pillMenu<Content: View>(_ name: String, value: String, @ViewBuilder content: () -> Content) -> some View {
        Menu {
            content()
        } label: {
            HStack(spacing: 4) {
                Text(value)
                Image(systemName: "chevron.up.chevron.down")
                    .accessibilityHidden(true)
            }
            .modifier(RoomBoardControlPillModifier())
            .contentShape(Rectangle())
        }
        .accessibilityLabel("\(name), \(value)")
    }

    private var controllerOnlyView: some View {
        VStack(spacing: 14) {
            Image(systemName: "ipad.landscape")
                .font(.system(size: 44))
                .foregroundStyle(RoomBoardAdaptiveColors.accent(for: colorScheme))
            Text("Center-Table Controller Mode")
                .font(.system(.title3, design: .rounded).weight(.bold))
            Text("The shared board is displayed on the center tablet. Use this phone as Seat \(session.p2p.localSeatIndex + 1)'s turn & dice controller.")
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(RoomBoardAdaptiveColors.page(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(RoomBoardAdaptiveColors.outline(for: colorScheme), lineWidth: 1))
        .padding(.horizontal, 12)
    }

    // MARK: - Games List Tab
    private var gamesListTab: some View {
        NavigationStack {
            List(Array(RoomGameCatalog.allGames.enumerated()), id: \.element.id) { idx, meta in
                Button {
                    session.switchGame(meta.id)
                    selectedTab = 0
                } label: {
                    HStack(spacing: 12) {
                        Image(meta.tileAssetName)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 56, height: 56)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.black.opacity(0.14), lineWidth: 1))
                            .shadow(color: .black.opacity(0.12), radius: 3, x: 0, y: 2)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(meta.title)
                                .font(.system(.headline, design: .rounded).weight(.bold))
                                .foregroundStyle(.primary)
                                .shadow(color: .black.opacity(0.06), radius: 0.5, x: 0, y: 1)
                            Text(meta.subtitle)
                                .font(.system(.subheadline, design: .rounded))
                                .foregroundStyle(.secondary)
                            HStack(spacing: 6) {
                                Text("FREE")
                                    .font(.system(.caption2, design: .rounded).weight(.bold))
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.green.opacity(0.15))
                                    .foregroundStyle(.green)
                                    .clipShape(Capsule())
                                Text("\(meta.minPlayers)–\(meta.maxPlayers)P")
                                    .font(.system(.caption2, design: .rounded).weight(.semibold))
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(RoomBoardAdaptiveColors.badge(for: colorScheme))
                                    .clipShape(Capsule())
                                Text(meta.origin)
                                    .font(.system(.caption2, design: .rounded))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                        }
                        Spacer()
                        if session.gameID == meta.id {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title3)
                                .foregroundStyle(RoomBoardAdaptiveColors.accent(for: colorScheme))
                        } else {
                            Image(systemName: "play.circle.fill")
                                .font(.title3)
                                .foregroundStyle(.secondary.opacity(0.55))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                    .padding(.vertical, 5)
                }
                .buttonStyle(.plain)
                .disabled(!session.p2p.connectedPeers.isEmpty && !session.p2p.isHosting)
                .listRowBackground(RoomBoardAdaptiveColors.gameRow(idx, for: colorScheme))
            }
            .listStyle(.plain)
            .navigationTitle("Boardless Games (\(RoomGameCatalog.allGames.count))")
        }
    }
}

// MARK: - P2P Lobby Sheet
public struct RoomBoardP2PLobbySheet: View {
    @ObservedObject public var session: RoomBoardSession
    @Environment(\.dismiss) private var dismiss

    public var body: some View {
        NavigationStack {
            List {
                Section("Near-Field Room Status (Zero Server)") {
                    Text("Designed for players in the same room in close proximity. Nearby devices act as synchronized virtual boards and enforce turn-by-turn fair-play rules automatically.")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(.secondary)
                    Text(session.p2p.statusText)
                        .font(.system(.subheadline, design: .rounded))
                    HStack(spacing: 10) {
                        Button("Host Room") { session.p2p.startHosting() }
                            .buttonStyle(RoomBoardGlassyButtonStyle(tint: Color(red: 0.24, green: 0.34, blue: 0.68), compact: true))
                            .disabled(session.p2p.isHosting || session.p2p.isBrowsing || !session.p2p.connectedPeers.isEmpty)
                        Button("Join Nearby") { session.p2p.startBrowsing() }
                            .buttonStyle(RoomBoardGlassyButtonStyle(tint: Color(red: 0.08, green: 0.52, blue: 0.48), compact: true))
                            .disabled(session.p2p.isHosting || session.p2p.isBrowsing || !session.p2p.connectedPeers.isEmpty)
                        Button("Disconnect") { session.p2p.stopAll() }
                            .buttonStyle(RoomBoardGlassyButtonStyle(tint: .gray, compact: true))
                            .disabled(!session.p2p.isHosting && !session.p2p.isBrowsing && session.p2p.connectedPeers.isEmpty)
                    }
                    .padding(.vertical, 4)
                }

                if !session.p2p.discoveredHosts.isEmpty {
                    Section("Discovered Rooms Nearby") {
                        ForEach(session.p2p.discoveredHosts, id: \.self) { host in
                            Button("Join \(host)") {
                                session.p2p.joinHost(named: host)
                            }
                            .font(.system(.subheadline, design: .rounded).weight(.semibold))
                            .disabled(session.p2p.isHosting || !session.p2p.connectedPeers.isEmpty)
                        }
                    }
                }

                if !session.p2p.connectedPeers.isEmpty {
                    Section("Connected Devices") {
                        Text("Local Seat: Seat \(session.p2p.localSeatIndex + 1)")
                            .font(.system(.subheadline, design: .rounded).weight(.bold))
                        ForEach(session.p2p.connectedPeers, id: \.self) { peer in
                            Label(peer, systemImage: "iphone.radiowaves.left.and.right")
                                .font(.system(.subheadline, design: .rounded))
                        }
                    }
                }
            }
            .navigationTitle("Near P2P Room Lobby")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Rules & Coach View
public struct RoomBoardRulesView: View {
    public let metadata: RoomGameMetadata
    @Binding public var boardTheme: RoomBoardTheme
    @Binding public var boardZoom: Double
    @Environment(\.colorScheme) private var colorScheme

    public init(metadata: RoomGameMetadata, boardTheme: Binding<RoomBoardTheme>, boardZoom: Binding<Double> = .constant(1.0)) {
        self.metadata = metadata
        self._boardTheme = boardTheme
        self._boardZoom = boardZoom
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 12) {
                        Image(metadata.tileAssetName)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 54, height: 54)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.black.opacity(0.12), lineWidth: 1))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(metadata.title)
                                .font(.system(.title3, design: .rounded).weight(.bold))
                            Text(metadata.origin)
                                .font(.system(.caption, design: .rounded))
                                .foregroundStyle(.secondary)
                        }
                    }

                    sectionCard(title: "Board Appearance", icon: "square.3.layers.3d") {
                        HStack(alignment: .top, spacing: 10) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Theme")
                                    .font(.caption.weight(.semibold))
                                Menu {
                                    Picker("Board theme", selection: $boardTheme) {
                                        ForEach(RoomBoardTheme.allCases) { theme in
                                            Text(theme.rawValue).tag(theme)
                                        }
                                    }
                                } label: {
                                    HStack(spacing: 4) {
                                        Text(boardTheme.rawValue)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.85)
                                        Spacer(minLength: 0)
                                        Image(systemName: "chevron.up.chevron.down")
                                            .font(.caption2.weight(.bold))
                                            .accessibilityHidden(true)
                                    }
                                    .modifier(RoomBoardControlPillModifier())
                                }
                                .accessibilityLabel("Board theme")
                                .accessibilityValue(boardTheme.rawValue)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)

                            VStack(alignment: .leading, spacing: 6) {
                                Text("Board size")
                                    .font(.caption.weight(.semibold))
                                Menu {
                                    Picker("Board size", selection: $boardZoom) {
                                        Text("80%").tag(0.8)
                                        Text("90%").tag(0.9)
                                        Text("100%").tag(1.0)
                                        Text("115%").tag(1.15)
                                        Text("130%").tag(1.3)
                                    }
                                } label: {
                                    HStack(spacing: 4) {
                                        Text("\(Int((boardZoom * 100).rounded()))%")
                                        Spacer(minLength: 0)
                                        Image(systemName: "chevron.up.chevron.down")
                                            .font(.caption2.weight(.bold))
                                            .accessibilityHidden(true)
                                    }
                                    .modifier(RoomBoardControlPillModifier())
                                }
                                .accessibilityLabel("Board size")
                                .accessibilityValue("\(Int((boardZoom * 100).rounded())) percent")
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }

                    if !metadata.pieces.isEmpty {
                        sectionCard(title: "Pieces & Components", icon: "puzzlepiece.extension.fill") {
                            ForEach(metadata.pieces, id: \.self) { piece in
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: "circle.fill")
                                        .font(.system(size: 6))
                                        .foregroundStyle(Color(red: 0.24, green: 0.34, blue: 0.68))
                                        .padding(.top, 6)
                                    Text(piece)
                                        .font(.system(.subheadline, design: .rounded))
                                        .lineSpacing(2)
                                }
                            }
                        }
                    }

                    if !metadata.boardSetup.isEmpty {
                        sectionCard(title: "Board & Initial Setup", icon: "square.grid.3x3.fill") {
                            Text(metadata.boardSetup)
                                .font(.system(.subheadline, design: .rounded))
                                .lineSpacing(2)
                        }
                    }

                    sectionCard(title: "How to Play (Step-by-Step)", icon: "list.number") {
                        ForEach(Array(metadata.howToPlaySteps.enumerated()), id: \.offset) { idx, step in
                            HStack(alignment: .top, spacing: 10) {
                                Text("\(idx + 1)")
                                    .font(.system(.caption, design: .rounded).weight(.bold))
                                    .foregroundStyle(.white)
                                    .frame(width: 22, height: 22)
                                    .background(Color(red: 0.24, green: 0.34, blue: 0.68))
                                    .clipShape(Circle())
                                Text(step)
                                    .font(.system(.subheadline, design: .rounded))
                                    .lineSpacing(2)
                            }
                        }
                    }

                    sectionCard(title: "Win, Loss & Draw Rules", icon: "trophy.fill") {
                        Text("Win: \(metadata.winCondition)")
                            .font(.system(.subheadline, design: .rounded).weight(.semibold))
                            .lineSpacing(2)
                        ForEach(metadata.lossAndDrawRules, id: \.self) { rule in
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "flag.checkered")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .padding(.top, 3)
                                Text(rule)
                                    .font(.system(.subheadline, design: .rounded))
                                    .foregroundStyle(.secondary)
                                    .lineSpacing(2)
                            }
                        }
                    }

                    sectionCard(title: "Coach & Winning Strategies", icon: "lightbulb.fill") {
                        ForEach(metadata.strategies, id: \.self) { tip in
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "sparkle")
                                    .font(.caption)
                                    .foregroundStyle(.orange)
                                    .padding(.top, 3)
                                Text(tip)
                                    .font(.system(.subheadline, design: .rounded))
                                    .lineSpacing(2)
                            }
                        }
                    }

                    HStack {
                        Spacer()
                        Image("NeutronBinaryLogoHorizontal")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 34)
                            .opacity(0.9)
                        Spacer()
                    }
                    .padding(.top, 8)
                }
                .padding(16)
            }
            .background(RoomBoardAdaptiveColors.page(for: colorScheme))
            .navigationTitle("Rules & Coach")
        }
    }

    private func sectionCard<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon)
                .font(.system(.headline, design: .rounded).weight(.bold))
                .foregroundStyle(RoomBoardAdaptiveColors.accent(for: colorScheme))
            content()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoomBoardAdaptiveColors.card(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(RoomBoardAdaptiveColors.outline(for: colorScheme), lineWidth: 1))
        .shadow(color: .black.opacity(0.05), radius: 3, x: 0, y: 2)
    }
}

// MARK: - Privacy & Disclaimers View
public struct RoomBoardPrivacyView: View {
    @State private var selectedCategory: RoomBoardLegalCategory = .privacy
    @State private var expandedSectionIDs: Set<String> = []
    @Environment(\.colorScheme) private var colorScheme

    private let registry = RoomBoardLegalRegistry.shared

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    headerBanner
                    quickAssuranceBadges
                    categorySegmentedPicker
                    sectionsList
                    platformFooter
                }
                .padding(16)
            }
            .background(RoomBoardAdaptiveColors.page(for: colorScheme))
            .navigationTitle("Privacy & Disclaimers")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
        }
    }

    private var headerBanner: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "wifi.router.fill")
                    .font(.title2)
                    .foregroundStyle(RoomBoardAdaptiveColors.accent(for: colorScheme))
                VStack(alignment: .leading, spacing: 2) {
                    Text("RoomBoard Privacy & Legal Notice")
                        .font(.system(.headline, design: .rounded).weight(.bold))
                    Text("Version \(registry.appVersion) • Effective \(registry.effectiveDate)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Text("This notice describes RoomBoard's in-memory session state, nearby multiplayer, and accessibility behavior. Peer-to-peer play shares match data with connected devices; this screen does not claim legal or accessibility certification.")
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(.secondary)
                .lineSpacing(2)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoomBoardAdaptiveColors.card(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(RoomBoardAdaptiveColors.outline(for: colorScheme), lineWidth: 1))
    }

    private var quickAssuranceBadges: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Key Product Facts")
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    assurancePill(title: "Nearby Multiplayer", icon: "wifi.router.fill")
                    assurancePill(title: "In-Memory Session", icon: "memorychip.fill")
                    assurancePill(title: "No Cash Wagers", icon: "xmark.shield.fill")
                    assurancePill(title: "Third-Party Game Names", icon: "building.columns.fill")
                    assurancePill(title: "Accessibility Varies", icon: "accessibility")
                }
            }
        }
    }

    private func assurancePill(title: String, icon: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption2.weight(.bold))
            Text(title)
                .font(.caption2.weight(.semibold))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(RoomBoardAdaptiveColors.accent(for: colorScheme).opacity(0.12))
        .foregroundStyle(RoomBoardAdaptiveColors.accent(for: colorScheme))
        .clipShape(Capsule())
    }

    private var categorySegmentedPicker: some View {
        Picker("Category", selection: $selectedCategory) {
            ForEach(RoomBoardLegalCategory.allCases) { category in
                Text(category.rawValue).tag(category)
            }
        }
        .pickerStyle(.segmented)
        .padding(.vertical, 4)
    }

    private var sectionsList: some View {
        VStack(spacing: 12) {
            let activeSections = registry.sections(for: selectedCategory)
            ForEach(activeSections) { section in
                sectionCard(section)
            }
        }
    }

    private func sectionCard(_ section: RoomBoardLegalSection) -> some View {
        let isExpanded = expandedSectionIDs.contains(section.id)

        return VStack(alignment: .leading, spacing: 10) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    if isExpanded {
                        expandedSectionIDs.remove(section.id)
                    } else {
                        expandedSectionIDs.insert(section.id)
                    }
                }
            } label: {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: section.iconName)
                        .font(.title3)
                        .foregroundStyle(RoomBoardAdaptiveColors.accent(for: colorScheme))
                        .frame(width: 28, height: 28)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(section.title)
                            .font(.system(.headline, design: .rounded).weight(.semibold))
                            .foregroundStyle(.primary)
                            .multilineTextAlignment(.leading)

                        Text(section.summary)
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.leading)
                    }

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up.circle.fill" : "chevron.down.circle")
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)

            if isExpanded {
                Divider()
                    .padding(.vertical, 2)

                VStack(alignment: .leading, spacing: 8) {
                    ForEach(section.details, id: \.self) { bullet in
                        HStack(alignment: .top, spacing: 8) {
                            Circle()
                                .fill(RoomBoardAdaptiveColors.accent(for: colorScheme))
                                .frame(width: 5, height: 5)
                                .padding(.top, 6)
                            Text(bullet)
                                .font(.system(.footnote, design: .rounded))
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoomBoardAdaptiveColors.card(for: colorScheme))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(RoomBoardAdaptiveColors.outline(for: colorScheme), lineWidth: 1))
        .shadow(color: .black.opacity(0.04), radius: 3, x: 0, y: 2)
    }

    private var platformFooter: some View {
        VStack(spacing: 8) {
            Image("NeutronBinaryLogoHorizontal")
                .resizable()
                .scaledToFit()
                .frame(height: 32)
                .opacity(0.85)

            Text("© 2027 Neutron Binary. All rights reserved.")
                .font(.caption2)
                .foregroundStyle(.secondary)

            Text("Privacy, gameplay, and accessibility details are summarized above.")
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 16)
        .padding(.bottom, 24)
    }
}

// MARK: - Splash Screen
private struct RoomBoardSplashView: View {
    var onDismiss: () -> Void

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.07, green: 0.10, blue: 0.16), Color(red: 0.12, green: 0.16, blue: 0.24)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 16) {
                Spacer()
                Image("RoomBoardHeroBanner")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 310)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.white.opacity(0.18), lineWidth: 1))
                    .shadow(color: .black.opacity(0.45), radius: 14, x: 0, y: 6)

                Text("RoomBoard")
                    .font(.system(.largeTitle, design: .rounded).weight(.bold))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.35), radius: 2, x: 0, y: 2)

                Text("Boardless Near-Field P2P Tabletop")
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(Color(red: 0.78, green: 0.85, blue: 1.0))

                VStack(spacing: 6) {
                    Label("Play Together in Close Proximity", systemImage: "person.2.wave.2.fill")
                        .font(.system(.footnote, design: .rounded).weight(.bold))
                        .foregroundStyle(.white)
                    Text("Designed to be played in the same room without a physical board. Nearby devices mimic the tabletop board and enforce fair-play rules automatically.")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(.white.opacity(0.82))
                        .multilineTextAlignment(.center)
                        .lineSpacing(2)
                }
                .padding(14)
                .background(Color.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.white.opacity(0.16), lineWidth: 1))

                Spacer()

                Image("NeutronBinaryLogoHorizontal")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 34)
                    .padding(.bottom, 8)
            }
            .padding(24)
        }
        .contentShape(Rectangle())
        .onTapGesture { onDismiss() }
    }
}
