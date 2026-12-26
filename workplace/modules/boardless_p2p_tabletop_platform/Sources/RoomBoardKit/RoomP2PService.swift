import Foundation
import MultipeerConnectivity

public struct RoomP2PMessage: Codable, Sendable {
    public enum Kind: String, Codable, Sendable {
        case roomSnapshot
        case seatAssignment
        case turnAction
        case hintRequest
        case rematchRequest
    }

    public let kind: Kind
    public let seat: Int
    public let playerName: String?
    public let snapshot: RoomStateSnapshot?
    public let move: RoomMove?
    public let seed: UInt64?
    public let protocolVersion: Int

    public init(
        kind: Kind,
        seat: Int = 0,
        playerName: String? = nil,
        snapshot: RoomStateSnapshot? = nil,
        move: RoomMove? = nil,
        seed: UInt64? = nil,
        protocolVersion: Int = 3
    ) {
        self.kind = kind
        self.seat = seat
        self.playerName = playerName
        self.snapshot = snapshot
        self.move = move
        self.seed = seed
        self.protocolVersion = protocolVersion
    }
}

private struct RoomPeerBox: @unchecked Sendable {
    let peerID: MCPeerID
}

@MainActor
public final class RoomP2PService: NSObject, ObservableObject {
    private let serviceType = "roomboard-p2p"
    private let peerID: MCPeerID
    nonisolated(unsafe) private var session: MCSession?
    private var advertiser: MCNearbyServiceAdvertiser?
    private var browser: MCNearbyServiceBrowser?

    @Published public private(set) var connectedPeers: [String] = []
    @Published public private(set) var discoveredHosts: [String] = []
    @Published public private(set) var isHosting = false
    @Published public private(set) var isBrowsing = false
    @Published public private(set) var localSeatIndex: Int = 0
    @Published public var statusText: String = "Offline — Host or Join a nearby room (no server required)."
    public var maximumRemoteSeats = 5

    public var onMessageReceived: ((RoomP2PMessage, String, Int?) -> Void)?
    public var onPeerConnected: ((String, Int) -> Void)?
    private var hostPeerMap: [String: MCPeerID] = [:]
    private var seatByPeerName: [String: Int] = [:]
    private var hostPeerName: String?

    public init(displayName: String = "RoomBoard Player") {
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
        let adv = MCNearbyServiceAdvertiser(peer: peerID, discoveryInfo: ["app": "roomboard"], serviceType: serviceType)
        adv.delegate = self
        adv.startAdvertisingPeer()
        advertiser = adv
        isHosting = true
        localSeatIndex = 0
        statusText = "Hosting RoomBoard table as Seat 1..."
    }

    public func startBrowsing() {
        stopAll()
        _ = ensureSession()
        let br = MCNearbyServiceBrowser(peer: peerID, serviceType: serviceType)
        br.delegate = self
        br.startBrowsingForPeers()
        browser = br
        isBrowsing = true
        statusText = "Scanning nearby devices over Wi-Fi / Bluetooth..."
    }

    public func joinHost(named hostName: String) {
        guard let target = hostPeerMap[hostName] else { return }
        let s = ensureSession()
        browser?.invitePeer(target, to: s, withContext: nil, timeout: 15)
        statusText = "Joining \(hostName)..."
    }

    public func send(_ message: RoomP2PMessage) {
        guard let s = session, !s.connectedPeers.isEmpty else { return }
        guard let data = try? JSONEncoder().encode(message) else { return }
        try? s.send(data, toPeers: s.connectedPeers, with: .reliable)
    }

    public func send(_ message: RoomP2PMessage, toPeerNamed peerName: String) {
        guard let s = session,
              let peer = s.connectedPeers.first(where: { $0.displayName == peerName }),
              let data = try? JSONEncoder().encode(message) else { return }
        try? s.send(data, toPeers: [peer], with: .reliable)
    }

    public func sendToHost(_ message: RoomP2PMessage) {
        guard let hostPeerName else { return }
        send(message, toPeerNamed: hostPeerName)
    }

    public func stopAll() {
        advertiser?.stopAdvertisingPeer()
        advertiser = nil
        browser?.stopBrowsingForPeers()
        browser = nil
        session?.disconnect()
        session = nil
        connectedPeers = []
        discoveredHosts = []
        hostPeerMap = [:]
        seatByPeerName = [:]
        hostPeerName = nil
        isHosting = false
        isBrowsing = false
        localSeatIndex = 0
        statusText = "Offline — Host or Join a nearby room (no server required)."
    }
}

extension RoomP2PService: MCSessionDelegate {
    nonisolated public func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        let peers = session.connectedPeers.map(\.displayName)
        let peerName = peerID.displayName
        let isConnected = (state == .connected)
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.connectedPeers = peers
            self.statusText = peers.isEmpty ? "Waiting for nearby players..." : "Connected: \(peers.joined(separator: ", "))"
            if self.isHosting, isConnected {
                let seatLimit = min(5, max(1, self.maximumRemoteSeats))
                let assignedSeat = self.seatByPeerName[peerName] ?? (1...seatLimit).first { seat in
                    !self.seatByPeerName.values.contains(seat)
                }
                if let assignedSeat {
                    self.seatByPeerName[peerName] = assignedSeat
                    self.send(RoomP2PMessage(kind: .seatAssignment, seat: assignedSeat, playerName: peerName), toPeerNamed: peerName)
                    self.onPeerConnected?(peerName, assignedSeat)
                } else {
                    self.statusText = "Nearby room is full."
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
        guard let msg = try? JSONDecoder().decode(RoomP2PMessage.self, from: data) else { return }
        guard msg.protocolVersion == 3 else { return }
        let peerName = peerID.displayName
        Task { @MainActor [weak self] in
            guard let self else { return }
            if msg.kind == .seatAssignment {
                guard !self.isHosting,
                      peerName == self.hostPeerName,
                      (1...min(5, max(1, self.maximumRemoteSeats))).contains(msg.seat) else { return }
                self.localSeatIndex = msg.seat
                self.statusText = "Assigned to Seat \(msg.seat + 1)."
            }
            let senderSeat = self.isHosting ? self.seatByPeerName[peerName] : (peerName == self.hostPeerName ? 0 : nil)
            self.onMessageReceived?(msg, peerName, senderSeat)
        }
    }

    nonisolated public func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {}
    nonisolated public func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {}
    nonisolated public func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {}
}

extension RoomP2PService: MCNearbyServiceAdvertiserDelegate {
    nonisolated public func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        invitationHandler(true, session)
    }
}

extension RoomP2PService: MCNearbyServiceBrowserDelegate {
    nonisolated public func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String: String]?) {
        let name = peerID.displayName
        let box = RoomPeerBox(peerID: peerID)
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
