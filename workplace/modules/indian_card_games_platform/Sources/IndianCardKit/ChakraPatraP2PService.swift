import Foundation
import MultipeerConnectivity

public struct ChakraPatraPlayedCardSnapshot: Codable, Sendable {
    public let seat: Int
    public let cardID: String

    public init(seat: Int, cardID: String) {
        self.seat = seat
        self.cardID = cardID
    }
}

public struct ChakraPatraMatchSnapshot: Codable, Sendable {
    public let hands: [[String]]
    public let trickWins: [Int]
    public let currentTrick: [ChakraPatraPlayedCardSnapshot]
    public let playedCardIDs: [String]
    public let currentTurnSeat: Int
    public let sequence: UInt64
    public let mistakes: Int
    public let hintsUsed: Int
    public let elapsedSeconds: Int
    public let solved: Bool
    public let isLost: Bool

    public init(
        hands: [[String]],
        trickWins: [Int],
        currentTrick: [ChakraPatraPlayedCardSnapshot],
        playedCardIDs: [String],
        currentTurnSeat: Int,
        sequence: UInt64,
        mistakes: Int,
        hintsUsed: Int,
        elapsedSeconds: Int,
        solved: Bool,
        isLost: Bool
    ) {
        self.hands = hands
        self.trickWins = trickWins
        self.currentTrick = currentTrick
        self.playedCardIDs = playedCardIDs
        self.currentTurnSeat = currentTurnSeat
        self.sequence = sequence
        self.mistakes = mistakes
        self.hintsUsed = hintsUsed
        self.elapsedSeconds = elapsedSeconds
        self.solved = solved
        self.isLost = isLost
    }
}

public struct ChakraPatraP2PMessage: Codable, Sendable {
    public enum Kind: String, Codable, Sendable {
        case seatAssignment
        case matchStart
        case playCard
        case snapshotRequest
        case resetRound
    }
    public let kind: Kind
    public let seat: Int
    public let cardID: String?
    public let seed: UInt64?
    public let sequence: UInt64?
    public let protocolVersion: Int
    public let gameID: String?
    public let level: String?
    public let settings: ChakraPatraGameSettings?
    public let snapshot: ChakraPatraMatchSnapshot?
    public let seatAssignments: [String: Int]?
    public init(
        kind: Kind,
        seat: Int,
        cardID: String? = nil,
        seed: UInt64? = nil,
        sequence: UInt64? = nil,
        protocolVersion: Int = 2,
        gameID: String? = nil,
        level: String? = nil,
        settings: ChakraPatraGameSettings? = nil,
        snapshot: ChakraPatraMatchSnapshot? = nil,
        seatAssignments: [String: Int]? = nil
    ) {
        self.kind = kind
        self.seat = seat
        self.cardID = cardID
        self.seed = seed
        self.sequence = sequence
        self.protocolVersion = protocolVersion
        self.gameID = gameID
        self.level = level
        self.settings = settings
        self.snapshot = snapshot
        self.seatAssignments = seatAssignments
    }
}

@MainActor
public final class ChakraPatraP2PService: NSObject, ObservableObject {
    private let serviceType = "chakrapatra-cards"
    private let peerID: MCPeerID
    nonisolated(unsafe) private var session: MCSession?
    private var advertiser: MCNearbyServiceAdvertiser?
    private var browser: MCNearbyServiceBrowser?

    @Published public private(set) var connectedPeers: [String] = []
    @Published public private(set) var discoveredHosts: [String] = []
    @Published public private(set) var isHosting = false
    @Published public private(set) var isBrowsing = false
    @Published public private(set) var localSeatIndex: Int = 0
    @Published public var statusText: String = "Offline — Host or Join a nearby table (no server required)."
    public var maximumRemoteSeats = 5
    public var localPeerName: String { peerID.displayName }
    public var seatAssignments: [String: Int] {
        var assignments = seatByPeerName
        assignments[peerID.displayName] = 0
        return assignments
    }

    public var onMessageReceived: ((ChakraPatraP2PMessage, String, Int?) -> Void)?
    public var onCardMessageReceived: ((ChakraPatraP2PMessage, String, Int?) -> Void)?
    public var onPeerConnected: ((String, Int) -> Void)?
    private var hostPeerMap: [String: MCPeerID] = [:]
    private var seatByPeerName: [String: Int] = [:]
    private var hostPeerName: String?

    public init(displayName: String? = nil) {
        let uniqueDisplayName = displayName ?? "ChakraPatra-\(UUID().uuidString.prefix(8))"
        self.peerID = MCPeerID(displayName: uniqueDisplayName)
        super.init()
    }

    private func ensureSession() -> MCSession {
        if let existing = session { return existing }
        let s = MCSession(peer: peerID, securityIdentity: nil, encryptionPreference: .required)
        s.delegate = self
        session = s
        return s
    }

    public func startHosting() {
        stopAll()
        _ = ensureSession()
        let adv = MCNearbyServiceAdvertiser(peer: peerID, discoveryInfo: nil, serviceType: serviceType)
        adv.delegate = self
        adv.startAdvertisingPeer()
        advertiser = adv
        isHosting = true
        localSeatIndex = 0
        statusText = "Hosting nearby table as Seat 1..."
    }

    public func startBrowsing() {
        stopAll()
        _ = ensureSession()
        let br = MCNearbyServiceBrowser(peer: peerID, serviceType: serviceType)
        br.delegate = self
        br.startBrowsingForPeers()
        browser = br
        isBrowsing = true
        statusText = "Searching for nearby ChakraPatra hosts..."
    }

    public func joinHost(named name: String) {
        guard let target = hostPeerMap[name], let br = browser else { return }
        let s = ensureSession()
        br.invitePeer(target, to: s, withContext: nil, timeout: 20)
        statusText = "Requesting to join \(name)..."
    }

    public func send(_ message: ChakraPatraP2PMessage) {
        guard let s = session, !s.connectedPeers.isEmpty,
              let data = try? JSONEncoder().encode(message) else { return }
        try? s.send(data, toPeers: s.connectedPeers, with: .reliable)
    }

    public func send(_ message: ChakraPatraP2PMessage, toPeerNamed peerName: String) {
        guard let s = session,
              let peer = s.connectedPeers.first(where: { $0.displayName == peerName }),
              let data = try? JSONEncoder().encode(message) else { return }
        try? s.send(data, toPeers: [peer], with: .reliable)
    }

    public func stopAll() {
        advertiser?.stopAdvertisingPeer(); advertiser = nil
        browser?.stopBrowsingForPeers(); browser = nil
        session?.disconnect(); session = nil
        connectedPeers = []
        discoveredHosts = []
        hostPeerMap = [:]
        seatByPeerName = [:]
        hostPeerName = nil
        isHosting = false
        isBrowsing = false
        localSeatIndex = 0
        statusText = "Disconnected from P2P table."
    }
}

private struct PeerIDBox: @unchecked Sendable {
    let peerID: MCPeerID
}

extension ChakraPatraP2PService: MCSessionDelegate {
    nonisolated public func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        let peers = session.connectedPeers.map(\.displayName)
        let peerName = peerID.displayName
        let isConnected = (state == .connected)
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.connectedPeers = peers
            self.statusText = peers.isEmpty ? "Waiting for peers..." : "Connected peers: \(peers.joined(separator: ", "))"
            if self.isHosting, isConnected {
                let seat = self.seatByPeerName[peerName] ?? (1...self.maximumRemoteSeats).first { candidate in
                    !self.seatByPeerName.values.contains(candidate)
                }
                if let seat {
                    self.seatByPeerName[peerName] = seat
                    self.send(ChakraPatraP2PMessage(kind: .seatAssignment, seat: seat), toPeerNamed: peerName)
                    self.onPeerConnected?(peerName, seat)
                } else {
                    self.statusText = "Nearby table is full."
                }
            } else if !self.isHosting, isConnected, self.hostPeerName == nil {
                self.hostPeerName = peerName
            } else if !isConnected {
                self.seatByPeerName.removeValue(forKey: peerName)
            }
        }
    }

    nonisolated public func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        guard data.count <= 1_000_000 else { return }
        guard let msg = try? JSONDecoder().decode(ChakraPatraP2PMessage.self, from: data) else { return }
        guard msg.protocolVersion == 2 else { return }
        let peerName = peerID.displayName
        Task { @MainActor [weak self] in
            guard let self else { return }
            if msg.kind == .seatAssignment {
                guard !self.isHosting, peerName == self.hostPeerName, (1...self.maximumRemoteSeats).contains(msg.seat) else { return }
                self.localSeatIndex = msg.seat
                self.statusText = "Assigned to Seat \(msg.seat + 1)."
            }
            let senderSeat = self.isHosting ? self.seatByPeerName[peerName] : (peerName == self.hostPeerName ? 0 : nil)
            self.onMessageReceived?(msg, peerName, senderSeat)
            self.onCardMessageReceived?(msg, peerName, senderSeat)
        }
    }

    nonisolated public func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {}
    nonisolated public func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {}
    nonisolated public func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {}
}

extension ChakraPatraP2PService: MCNearbyServiceAdvertiserDelegate {
    nonisolated public func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        invitationHandler(true, session)
    }
}

extension ChakraPatraP2PService: MCNearbyServiceBrowserDelegate {
    nonisolated public func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String: String]?) {
        let name = peerID.displayName
        let box = PeerIDBox(peerID: peerID)
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.hostPeerMap[name] = box.peerID
            if !self.discoveredHosts.contains(name) { self.discoveredHosts.append(name) }
        }
    }

    nonisolated public func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {
        let name = peerID.displayName
        Task { @MainActor [weak self] in
            self?.discoveredHosts.removeAll { $0 == name }
            self?.hostPeerMap.removeValue(forKey: name)
        }
    }
}
