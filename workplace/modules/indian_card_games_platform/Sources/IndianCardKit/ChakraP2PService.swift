import Foundation
import MultipeerConnectivity

public struct ChakraP2PMessage: Codable, Sendable {
    public enum Kind: String, Codable, Sendable {
        case seatAssignment
        case playCard
        case resetRound
    }
    public let kind: Kind
    public let seat: Int
    public let cardID: String?
    public let seed: UInt64?
    public init(kind: Kind, seat: Int, cardID: String? = nil, seed: UInt64? = nil) {
        self.kind = kind; self.seat = seat; self.cardID = cardID; self.seed = seed
    }
}

@MainActor
public final class ChakraP2PService: NSObject, ObservableObject {
    private let serviceType = "chakra-cards"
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

    public var onMessageReceived: ((ChakraP2PMessage) -> Void)?
    private var hostPeerMap: [String: MCPeerID] = [:]

    public init(displayName: String = "Chakra Player") {
        self.peerID = MCPeerID(displayName: displayName)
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
        statusText = "Searching for nearby Chakra hosts..."
    }

    public func joinHost(named name: String) {
        guard let target = hostPeerMap[name], let br = browser else { return }
        let s = ensureSession()
        br.invitePeer(target, to: s, withContext: nil, timeout: 20)
        statusText = "Requesting to join \(name)..."
    }

    public func send(_ message: ChakraP2PMessage) {
        guard let s = session, !s.connectedPeers.isEmpty,
              let data = try? JSONEncoder().encode(message) else { return }
        try? s.send(data, toPeers: s.connectedPeers, with: .reliable)
    }

    public func stopAll() {
        advertiser?.stopAdvertisingPeer(); advertiser = nil
        browser?.stopBrowsingForPeers(); browser = nil
        session?.disconnect(); session = nil
        connectedPeers = []
        discoveredHosts = []
        hostPeerMap = [:]
        isHosting = false
        isBrowsing = false
        localSeatIndex = 0
        statusText = "Disconnected from P2P table."
    }
}

private struct PeerIDBox: @unchecked Sendable {
    let peerID: MCPeerID
}

extension ChakraP2PService: MCSessionDelegate {
    nonisolated public func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        let peers = session.connectedPeers.map(\.displayName)
        let peerName = peerID.displayName
        let isConnected = (state == .connected)
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.connectedPeers = peers
            self.statusText = peers.isEmpty ? "Waiting for peers..." : "Connected peers: \(peers.joined(separator: ", "))"
            if self.isHosting, isConnected, let idx = peers.firstIndex(of: peerName) {
                self.send(ChakraP2PMessage(kind: .seatAssignment, seat: idx + 1))
            }
        }
    }

    nonisolated public func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        guard let msg = try? JSONDecoder().decode(ChakraP2PMessage.self, from: data) else { return }
        Task { @MainActor [weak self] in
            guard let self else { return }
            if msg.kind == .seatAssignment {
                self.localSeatIndex = msg.seat
                self.statusText = "Assigned to Seat \(msg.seat + 1)."
            }
            self.onMessageReceived?(msg)
        }
    }

    nonisolated public func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {}
    nonisolated public func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {}
    nonisolated public func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {}
}

extension ChakraP2PService: MCNearbyServiceAdvertiserDelegate {
    nonisolated public func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        invitationHandler(true, session)
    }
}

extension ChakraP2PService: MCNearbyServiceBrowserDelegate {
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
