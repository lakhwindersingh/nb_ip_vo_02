import SwiftUI
import RoomBoardKit

public struct RoomBoardGlassyButtonStyle: ButtonStyle {
    public var tint: Color = .blue
    public init(tint: Color = .blue) { self.tint = tint }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(
                LinearGradient(
                    colors: [tint.opacity(configuration.isPressed ? 0.65 : 0.85), tint.opacity(configuration.isPressed ? 0.9 : 1.0)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color.white.opacity(0.45), lineWidth: 1)
            )
            .shadow(color: tint.opacity(0.32), radius: 4, x: 0, y: 2)
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
    }
}

public struct RoomBoardRootView: View {
    @StateObject private var session = RoomBoardSession(gameID: .chineseCheckers, seatCount: 2)
    @State private var selectedTab: Int = 0
    @State private var showP2PSheet = false
    @State private var showSplash = true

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

                RoomBoardRulesView(metadata: RoomGameCatalog.metadata(for: session.gameID))
                    .tabItem { Label("Rules & Coach", systemImage: "book.fill") }
                    .tag(2)

                RoomBoardPrivacyView()
                    .tabItem { Label("Privacy", systemImage: "hand.raised.fill") }
                    .tag(3)
            }

            if showSplash {
                RoomBoardSplashView()
                    .transition(.opacity)
                    .zIndex(10)
            }
        }
        .sheet(isPresented: $showP2PSheet) {
            RoomBoardP2PLobbySheet(session: session)
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
                withAnimation(.easeOut(duration: 0.35)) { showSplash = false }
            }
        }
    }

    // MARK: - Play Tab
    private var playTab: some View {
        let meta = RoomGameCatalog.metadata(for: session.gameID)
        return VStack(spacing: 8) {
            // Compact Top Banner
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("RoomBoard • \(meta.title)")
                        .font(.headline.weight(.bold))
                    Text(session.p2p.connectedPeers.isEmpty ? session.topology.rawValue : "P2P Room • \(session.p2p.connectedPeers.count + 1) Devices")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    showP2PSheet = true
                } label: {
                    Label("Room P2P", systemImage: "antenna.radiowaves.left.and.right")
                }
                .buttonStyle(RoomBoardGlassyButtonStyle(tint: .indigo))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(.ultraThinMaterial)

            // Controls Bar
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    Picker("Game", selection: Binding(
                        get: { session.gameID },
                        set: { session.switchGame($0) }
                    )) {
                        ForEach(RoomGameCatalog.allGames) { game in
                            Text(game.title).tag(game.id)
                        }
                    }
                    .pickerStyle(.menu)

                    Picker("Mode", selection: $session.topology) {
                        ForEach(RoomTopology.allCases) { t in
                            Text(t.rawValue).tag(t)
                        }
                    }
                    .pickerStyle(.menu)

                    if meta.maxPlayers > meta.minPlayers {
                        Picker("Players", selection: Binding(
                            get: { session.seatCount },
                            set: { session.switchGame(session.gameID, seatCount: $0) }
                        )) {
                            ForEach(meta.minPlayers...meta.maxPlayers, id: \.self) { count in
                                Text("\(count)P").tag(count)
                            }
                        }
                        .pickerStyle(.menu)
                    }

                    Picker("Board", selection: $session.boardTheme) {
                        ForEach(RoomBoardTheme.allCases) { th in
                            Text(th.rawValue).tag(th)
                        }
                    }
                    .pickerStyle(.menu)

                    if session.topology == .centerTable {
                        Toggle("Controller", isOn: $session.isControllerOnlyOnThisDevice)
                            .toggleStyle(.button)
                            .font(.caption.bold())
                    }

                    Button("New") {
                        session.resetGame()
                    }
                    .buttonStyle(RoomBoardGlassyButtonStyle(tint: .teal))
                }
                .padding(.horizontal, 12)
            }

            // Status Banner
            HStack {
                Circle()
                    .fill(seatColor(session.snapshot.currentSeat))
                    .frame(width: 12, height: 12)
                Text(session.snapshot.statusMessage)
                    .font(.footnote.weight(.semibold))
                    .lineLimit(2)
                Spacer()
                if !session.snapshot.lastDice.isEmpty {
                    Text("Dice: \(session.snapshot.lastDice.map(String.init).joined(separator: ", "))")
                        .font(.footnote.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.orange.opacity(0.2))
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 12)

            if let err = session.errorBanner {
                Text(err)
                    .font(.caption.bold())
                    .foregroundStyle(.red)
                    .padding(.horizontal, 12)
            }

            // Virtual Board or Controller
            ZStack {
                if session.topology == .centerTable && session.isControllerOnlyOnThisDevice {
                    controllerOnlyView
                } else {
                    RoomBoardCanvasView(session: session)
                        .padding(.horizontal, 8)
                }

                if let passSeat = session.passCurtainSeat {
                    VStack(spacing: 14) {
                        Text("Pass Device to Seat \(passSeat + 1)")
                            .font(.title3.bold())
                        Text("Tap Ready when Seat \(passSeat + 1) is holding the device.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Button("Seat \(passSeat + 1) Ready") {
                            session.passCurtainSeat = nil
                        }
                        .buttonStyle(RoomBoardGlassyButtonStyle(tint: seatColor(passSeat)))
                    }
                    .padding(24)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.ultraThickMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .padding(12)
                }
            }
            .frame(maxHeight: .infinity)

            // Dice Roll Action (for Ludo, Snakes & Ladders, Backgammon)
            if session.gameID == .snakesAndLadders ||
               (session.gameID == .ludo && (session.snapshot.extraData["needsRoll"] ?? 1) == 1) ||
               (session.gameID == .backgammon && (session.snapshot.extraData["needsRoll"] ?? 1) == 1) {
                Button {
                    session.rollDice()
                } label: {
                    Label("Roll Dice (Seat \(session.snapshot.currentSeat + 1))", systemImage: "die.face.5.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(RoomBoardGlassyButtonStyle(tint: seatColor(session.snapshot.currentSeat)))
                .disabled(!session.isLocalTurnAllowed)
                .padding(.horizontal, 16)
                .padding(.bottom, 6)
            }
        }
    }

    private var controllerOnlyView: some View {
        VStack(spacing: 16) {
            Image(systemName: "ipad.landscape")
                .font(.system(size: 46))
                .foregroundStyle(.indigo)
            Text("Center-Table Controller Mode")
                .font(.title3.bold())
            Text("The shared board is displayed on the center tablet. Use this phone as Seat \(session.p2p.localSeatIndex + 1)'s turn & dice controller.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.secondary.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .padding(.horizontal, 12)
    }

    // MARK: - Games List Tab (White & Grey Stripes)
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
                            .frame(width: 58, height: 58)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.black.opacity(0.12), lineWidth: 1))
                            .shadow(color: .black.opacity(0.12), radius: 3, x: 0, y: 2)

                        VStack(alignment: .leading, spacing: 3) {
                            Text(meta.title)
                                .font(.headline.weight(.bold))
                                .foregroundStyle(.primary)
                            Text(meta.subtitle)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text("\(meta.minPlayers)–\(meta.maxPlayers) Players • \(meta.origin)")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if session.gameID == meta.id {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.indigo)
                        } else {
                            Image(systemName: "play.circle")
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                    .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
                .listRowBackground(idx % 2 == 0 ? Color.white : Color(white: 0.94))
            }
            .listStyle(.plain)
            .navigationTitle("Boardless Games (12)")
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
                    Text(session.p2p.statusText)
                        .font(.subheadline)
                    HStack(spacing: 12) {
                        Button("Host Room") { session.p2p.startHosting() }
                            .buttonStyle(RoomBoardGlassyButtonStyle(tint: .indigo))
                        Button("Join Nearby") { session.p2p.startBrowsing() }
                            .buttonStyle(RoomBoardGlassyButtonStyle(tint: .teal))
                        Button("Disconnect") { session.p2p.stopAll() }
                            .buttonStyle(RoomBoardGlassyButtonStyle(tint: .gray))
                    }
                }

                if !session.p2p.discoveredHosts.isEmpty {
                    Section("Discovered Rooms Nearby") {
                        ForEach(session.p2p.discoveredHosts, id: \.self) { host in
                            Button("Join \(host)") {
                                session.p2p.joinHost(named: host)
                            }
                        }
                    }
                }

                if !session.p2p.connectedPeers.isEmpty {
                    Section("Connected Devices") {
                        Text("Local Seat: Seat \(session.p2p.localSeatIndex + 1)")
                            .font(.subheadline.bold())
                        ForEach(session.p2p.connectedPeers, id: \.self) { peer in
                            Label(peer, systemImage: "iphone.radiowaves.left.and.right")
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

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(metadata.title)
                        .font(.title2.bold())
                    Text(metadata.origin)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    groupBox(title: "How to Play", icon: "list.number") {
                        ForEach(Array(metadata.howToPlaySteps.enumerated()), id: \.offset) { idx, step in
                            HStack(alignment: .top, spacing: 8) {
                                Text("\(idx + 1).").bold().foregroundStyle(.indigo)
                                Text(step).font(.subheadline)
                            }
                        }
                    }

                    groupBox(title: "Win Condition", icon: "trophy.fill") {
                        Text(metadata.winCondition)
                            .font(.subheadline.weight(.medium))
                    }

                    groupBox(title: "Strategies & Tips", icon: "lightbulb.fill") {
                        ForEach(metadata.strategies, id: \.self) { tip in
                            HStack(alignment: .top, spacing: 8) {
                                Text("•").bold().foregroundStyle(.orange)
                                Text(tip).font(.subheadline)
                            }
                        }
                    }

                    HStack {
                        Spacer()
                        Text("NEUTRON BINARY")
                            .font(.caption.weight(.bold))
                            .tracking(2)
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                    .padding(.top, 12)
                }
                .padding(16)
            }
            .navigationTitle("Rules & Coach")
        }
    }

    private func groupBox<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(.indigo)
            content()
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.96))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

// MARK: - Privacy & Disclaimers View
public struct RoomBoardPrivacyView: View {
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    policyCard(
                        title: "Zero-Server Local P2P Privacy",
                        body: "RoomBoard requires no account, login, or internet server. Local Network and Bluetooth permissions are used exclusively to discover nearby players in the same room and synchronize board state. All match state lives in volatile memory and is discarded when the room closes."
                    )
                    policyCard(
                        title: "Public Domain & Non-Affiliation",
                        body: "All 12 games in RoomBoard implement traditional public-domain rulesets with original Neutron Binary names and 3D artwork. RoomBoard is not affiliated with, endorsed by, or associated with any commercial board game publisher or trademark holder."
                    )
                    policyCard(
                        title: "Fair-Play & RNG Transparency",
                        body: "Dice rolls in Ludo, Snakes & Ladders, and Backgammon use the host device's cryptographically seeded system random generator and are broadcast with turn sequence numbers to every connected device."
                    )
                    policyCard(
                        title: "Liability & Device Safety",
                        body: "RoomBoard is provided 'as is' without warranties of any kind. Neutron Binary is not liable for interrupted local Wi-Fi/Bluetooth connections, battery usage, or physical handling of devices during Pass & Play."
                    )

                    HStack {
                        Spacer()
                        Text("NEUTRON BINARY")
                            .font(.caption.weight(.bold))
                            .tracking(2)
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                    .padding(.top, 8)
                }
                .padding(16)
            }
            .navigationTitle("Privacy & Disclaimers")
        }
    }

    private func policyCard(title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.headline).foregroundStyle(.indigo)
            Text(body).font(.subheadline).foregroundStyle(.secondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.96))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

// MARK: - Splash Screen
private struct RoomBoardSplashView: View {
    var body: some View {
        ZStack {
            Color(red: 0.08, green: 0.11, blue: 0.16).ignoresSafeArea()
            VStack(spacing: 14) {
                Image("RoomBoardHeroBanner")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 320)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(radius: 12)
                Text("RoomBoard")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)
                Text("Boardless Near-Field P2P Tabletop")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.75))
            }
            .padding(24)
        }
    }
}
