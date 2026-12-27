import SwiftUI
import MazeGamesKit
#if canImport(CoreMotion)
import CoreMotion
#endif

/// Dead-zoned swipe modifier (18 pt minimum translation + 120ms debounce) preventing palm/thumb misfires on iPad.
public struct MazeDeadZonedSwipeModifier: ViewModifier {
    public let onDirection: (MazeDirection) -> Void
    @State private var lastFire = Date.distantPast

    public init(onDirection: @escaping (MazeDirection) -> Void) {
        self.onDirection = onDirection
    }

    public func body(content: Content) -> some View {
        content.simultaneousGesture(
            DragGesture(minimumDistance: 18)
                .onEnded { val in
                    let now = Date()
                    guard now.timeIntervalSince(lastFire) >= 0.12 else { return }
                    let dx = val.translation.width
                    let dy = val.translation.height
                    guard max(abs(dx), abs(dy)) >= 18 else { return }
                    lastFire = now
                    if abs(dx) > abs(dy) {
                        onDirection(dx > 0 ? .right : .left)
                    } else {
                        onDirection(dy > 0 ? .down : .up)
                    }
                }
        )
    }
}

public extension View {
    func mazeDeadZonedSwipe(_ onDirection: @escaping (MazeDirection) -> Void) -> some View {
        modifier(MazeDeadZonedSwipeModifier(onDirection: onDirection))
    }
}

/// Prominent >= 44 pt touch compass pad supporting reliable tap navigation + optional Wait beat.
public struct MazeCompassPad: View {
    public let title: String
    public let onDirection: (MazeDirection) -> Void
    public let onWait: (() -> Void)?

    public init(title: String = "Move", onDirection: @escaping (MazeDirection) -> Void, onWait: (() -> Void)? = nil) {
        self.title = title
        self.onDirection = onDirection
        self.onWait = onWait
    }

    public var body: some View {
        VStack(spacing: 6) {
            Button { onDirection(.up) } label: {
                Image(systemName: "arrow.up").frame(width: 52, height: 48)
            }
            .buttonStyle(MazeSecondaryButtonStyle())
            .accessibilityLabel("Move up")
            .accessibilityHint("Moves one space up if the path is clear.")

            HStack(spacing: 8) {
                Button { onDirection(.left) } label: {
                    Image(systemName: "arrow.left").frame(width: 52, height: 48)
                }
                .buttonStyle(MazeSecondaryButtonStyle())
                .accessibilityLabel("Move left")
                .accessibilityHint("Moves one space left if the path is clear.")

                if let onWait {
                    Button { onWait() } label: {
                        Text("Wait")
                            .frame(width: 56, height: 48)
                    }
                    .buttonStyle(MazeSecondaryButtonStyle(tint: MazeDesignTokens.accentGold))
                    .accessibilityLabel("Wait one turn")
                } else {
                    Text(title)
                        .font(.caption2.bold())
                        .foregroundStyle(.secondary)
                        .frame(width: 56, height: 44)
                }

                Button { onDirection(.right) } label: {
                    Image(systemName: "arrow.right").frame(width: 52, height: 48)
                }
                .buttonStyle(MazeSecondaryButtonStyle())
                .accessibilityLabel("Move right")
                .accessibilityHint("Moves one space right if the path is clear.")
            }

            Button { onDirection(.down) } label: {
                Image(systemName: "arrow.down").frame(width: 52, height: 48)
            }
            .buttonStyle(MazeSecondaryButtonStyle())
            .accessibilityLabel("Move down")
            .accessibilityHint("Moves one space down if the path is clear.")
        }
    }
}

/// Dual-mode Glitch-Free Gimbal + Calibrated CoreMotion tilt controller for Tilt Ball Maze.
@MainActor
public final class MazeTiltController: ObservableObject {
    @Published public var useSensor: Bool = false {
        didSet {
            if useSensor { startSensor() } else { stopSensor() }
        }
    }
    @Published public var tiltX: Double = 0
    @Published public var tiltY: Double = 0

    private var neutralRoll: Double = 0
    private var neutralPitch: Double = 0
    private var lastRawRoll: Double = 0
    private var lastRawPitch: Double = 0

    #if canImport(CoreMotion) && !os(macOS)
    private let motionManager = CMMotionManager()
    #endif

    public init() {}

    public func calibrateNeutral() {
        neutralRoll = lastRawRoll
        neutralPitch = lastRawPitch
    }

    public func stopSensor() {
        #if canImport(CoreMotion) && !os(macOS)
        motionManager.stopDeviceMotionUpdates()
        #endif
    }

    public func resumeSensorIfEnabled() {
        if useSensor { startSensor() }
    }

    private func startSensor() {
        #if canImport(CoreMotion) && !os(macOS)
        guard motionManager.isDeviceMotionAvailable else {
            useSensor = false
            return
        }
        guard !motionManager.isDeviceMotionActive else { return }
        motionManager.deviceMotionUpdateInterval = 1.0 / 60.0
        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] data, error in
            guard let self else { return }
            guard let att = data?.attitude else {
                if error != nil {
                    Task { @MainActor [weak self] in self?.useSensor = false }
                }
                return
            }
            MainActor.assumeIsolated {
                self.lastRawRoll = att.roll
                self.lastRawPitch = att.pitch
                self.tiltX = max(-1.0, min(1.0, (att.roll - self.neutralRoll) * 2.2))
                self.tiltY = max(-1.0, min(1.0, (att.pitch - self.neutralPitch) * 2.2))
            }
        }
        #endif
    }
}

public struct MazeVirtualGimbalPad: View {
    @ObservedObject public var controller: MazeTiltController
    @State private var knobOffset: CGSize = .zero

    public init(controller: MazeTiltController) {
        self.controller = controller
    }

    public var body: some View {
        VStack(spacing: 8) {
            HStack {
                Toggle("Tilt Sensor", isOn: $controller.useSensor)
                    .font(.caption.bold())
                if controller.useSensor {
                    Button("Calibrate") {
                        controller.calibrateNeutral()
                    }
                    .buttonStyle(MazeSecondaryButtonStyle(tint: MazeDesignTokens.accentGold))
                }
            }
            .padding(.horizontal, 12)

            if !controller.useSensor {
                ZStack {
                    Circle()
                        .fill(Color.secondary.opacity(0.14))
                        .overlay(Circle().strokeBorder(MazeDesignTokens.accentGold.opacity(0.6), lineWidth: 2))
                        .frame(width: 120, height: 120)

                    Circle()
                        .fill(MazeDesignTokens.accentGold)
                        .frame(width: 44, height: 44)
                        .offset(knobOffset)
                }
                .contentShape(Circle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { val in
                            let maxR: CGFloat = 38
                            let dx = val.translation.width
                            let dy = val.translation.height
                            let dist = hypot(dx, dy)
                            let clamped = dist > maxR ? maxR / dist : 1.0
                            let cx = dx * clamped
                            let cy = dy * clamped
                            knobOffset = CGSize(width: cx, height: cy)
                            controller.tiltX = Double(cx / maxR)
                            controller.tiltY = Double(cy / maxR)
                        }
                        .onEnded { _ in
                            withAnimation(.spring(response: 0.25)) {
                                knobOffset = .zero
                            }
                            controller.tiltX = 0
                            controller.tiltY = 0
                        }
                )
            }
        }
    }
}

/// Full-width >= 56 pt Timing Bar skill check synchronized cleanly with TimelineView.
public struct MazeTimingBarView: View {
    public let isActive: Bool
    public let onStop: (Double) -> Void
    @State private var startDate = Date()

    public init(isActive: Bool, onStop: @escaping (Double) -> Void) {
        self.isActive = isActive
        self.onStop = onStop
    }

    public var body: some View {
        TimelineView(.animation(paused: !isActive)) { ctx in
            let elapsed = ctx.date.timeIntervalSince(startDate)
            // Smooth triangle wave in [0, 1] at 1.15 cycles/sec
            let phase = (elapsed * 1.15).truncatingRemainder(dividingBy: 1.0)
            let norm = phase <= 0.5 ? (phase * 2.0) : (2.0 - phase * 2.0)

            VStack(spacing: 8) {
                GeometryReader { geo in
                    let w = geo.size.width
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.secondary.opacity(0.22))
                        // Jade zone (2 steps)
                        RoundedRectangle(cornerRadius: 8)
                            .fill(MazeDesignTokens.accentEmerald.opacity(0.45))
                            .frame(width: w * 0.56)
                            .position(x: w * 0.5, y: 14)
                        // Gold sweet spot (3 steps)
                        RoundedRectangle(cornerRadius: 8)
                            .fill(MazeDesignTokens.accentGoldBright.opacity(0.85))
                            .frame(width: w * 0.24)
                            .position(x: w * 0.5, y: 14)
                        // Marker cursor
                        Capsule()
                            .fill(Color.white)
                            .overlay(Capsule().stroke(Color.black.opacity(0.45), lineWidth: 1))
                            .frame(width: 10, height: 28)
                            .position(x: max(5, min(w - 5, w * norm)), y: 14)
                    }
                }
                .frame(height: 28)

                Button {
                    onStop(norm)
                } label: {
                    Text(isActive ? "STOP BAR (LOCK STEPS)" : "Move Remaining Steps Above")
                        .frame(maxWidth: .infinity, minHeight: 56)
                }
                .buttonStyle(MazePrimaryButtonStyle(tint: isActive ? MazeDesignTokens.accentGold : .gray))
                .disabled(!isActive)
            }
            .padding(.horizontal)
        }
    }
}
