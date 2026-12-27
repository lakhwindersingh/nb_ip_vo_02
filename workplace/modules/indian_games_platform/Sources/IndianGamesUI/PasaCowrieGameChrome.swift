import SwiftUI

public struct PasaCowrieGameplayHeader: View {
    public let title: String
    public let startDate: Date
    public let isPaused: Bool
    public let frozenSeconds: Int?
    public let mistakes: Int?
    public let maxMistakes: Int

    public init(
        title: String,
        startDate: Date,
        isPaused: Bool = false,
        frozenSeconds: Int? = nil,
        mistakes: Int? = nil,
        maxMistakes: Int = 5
    ) {
        self.title = title
        self.startDate = startDate
        self.isPaused = isPaused
        self.frozenSeconds = frozenSeconds
        self.mistakes = mistakes
        self.maxMistakes = maxMistakes
    }

    public var body: some View {
        LiveSolveTimerCard(
            puzzleName: title,
            startDate: startDate,
            isPaused: isPaused,
            frozenSeconds: frozenSeconds,
            mistakes: mistakes,
            maxMistakes: maxMistakes
        )
        .varga3DBoard(cornerRadius: 14)
        .padding(.horizontal, 10)
    }
}

public struct PasaCowrieGameplayStatPanel<Content: View>: View {
    public let title: String?
    private let content: Content

    public init(title: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title {
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .varga3DBoard(cornerRadius: 14)
    }
}

public struct PasaCowrieGameplayActionRow<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        HStack(spacing: 8) {
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
    }
}

public struct PasaCowrieTopDownPeg: View {
    public let label: String
    public let tint: Color
    public let size: CGFloat

    public init(label: String, tint: Color, size: CGFloat) {
        self.label = label
        self.tint = tint
        self.size = size
    }

    public var body: some View {
        let diameter = max(12, size)
        ZStack {
            Circle()
                .fill(tint)
            Circle()
                .strokeBorder(Color.white.opacity(0.88), lineWidth: max(1, diameter * 0.055))
                .padding(diameter * 0.12)
            Text(label)
                .font(.system(size: max(8, diameter * 0.38), weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.55)
        }
        .frame(width: diameter, height: diameter)
        .accessibilityHidden(true)
    }
}

public struct PasaCowrieResponsiveBoardModifier: ViewModifier {
    public let maxWidth: CGFloat

    public init(maxWidth: CGFloat = 640) {
        self.maxWidth = maxWidth
    }

    public func body(content: Content) -> some View {
        content
            .frame(maxWidth: maxWidth)
            .aspectRatio(1, contentMode: .fit)
            .frame(maxWidth: .infinity)
    }
}

public extension View {
    func vargaResponsiveBoard(maxWidth: CGFloat = 640) -> some View {
        modifier(PasaCowrieResponsiveBoardModifier(maxWidth: maxWidth))
    }

    func vargaBoardWidth(maxWidth: CGFloat = 640) -> some View {
        frame(maxWidth: maxWidth)
            .frame(maxWidth: .infinity)
    }
}

public enum PasaCowrieGameplayStatusKind {
    case message
    case victory
    case defeat

    fileprivate var tint: Color {
        switch self {
        case .message: PasaCowrieDesignTokens.accentBrandLight
        case .victory: .green
        case .defeat: .red
        }
    }

    fileprivate var symbolName: String {
        switch self {
        case .message: "info.circle.fill"
        case .victory: "checkmark.seal.fill"
        case .defeat: "xmark.octagon.fill"
        }
    }
}

public struct PasaCowrieGameplayStatusPanel: View {
    public let message: String
    public let kind: PasaCowrieGameplayStatusKind

    public init(message: String, kind: PasaCowrieGameplayStatusKind = .message) {
        self.message = message
        self.kind = kind
    }

    public var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: kind.symbolName)
                .foregroundStyle(kind.tint)
                .accessibilityHidden(true)
            Text(message)
                .font(.footnote.weight(.medium))
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .varga3DBoard(tint: kind.tint, cornerRadius: 14)
        .padding(.horizontal, 10)
        .accessibilityElement(children: .combine)
    }
}