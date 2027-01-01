import CoreTransferable
import Foundation
import UniformTypeIdentifiers

public struct UserSharedPuzzleContext: Codable, Hashable, Sendable, Transferable {
    public static let maximumTextLength = 20_000
    public static let maximumTransferByteCount = 256 * 1_024

    public let text: String?
    public let webURL: URL?

    public init(text: String? = nil, webURL: URL? = nil) {
        if let text {
            let boundedText = String(text.prefix(Self.maximumTextLength))
            self.text = PrivacyRedactor.redact(boundedText)
        } else {
            self.text = nil
        }
        self.webURL = Self.sanitizedWebURL(webURL)
    }

    private enum CodingKeys: String, CodingKey {
        case text
        case webURL
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            text: try container.decodeIfPresent(String.self, forKey: .text),
            webURL: try container.decodeIfPresent(URL.self, forKey: .webURL)
        )
    }

    public static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(importedContentType: .json) { data in
            try Self.decodeTransferData(data)
        }
        DataRepresentation(exportedContentType: .json) { context in
            try context.encodedTransferData()
        }
    }

    public static func decodeTransferData(_ data: Data) throws -> Self {
        guard data.count <= maximumTransferByteCount else {
            throw SharedPuzzleContextError.contextTooLarge
        }
        return try JSONDecoder().decode(Self.self, from: data)
    }

    public func encodedTransferData() throws -> Data {
        let data = try JSONEncoder().encode(self)
        guard data.count <= Self.maximumTransferByteCount else {
            throw SharedPuzzleContextError.contextTooLarge
        }
        return data
    }

    private static func sanitizedWebURL(_ url: URL?) -> URL? {
        guard let url,
              let scheme = url.scheme?.lowercased(),
              scheme == "https" || scheme == "http",
              let host = url.host,
              !host.isEmpty else {
            return nil
        }

        var components = URLComponents()
        components.scheme = scheme
        components.host = host
        components.port = url.port
        components.path = url.path
        return components.url
    }
}

public struct SharedPuzzleImage: Sendable, Transferable {
    public static let maximumByteCount = 24 * 1_024 * 1_024

    public let data: Data

    public init(data: Data) throws {
        guard !data.isEmpty, data.count <= Self.maximumByteCount else {
            throw SharedPuzzleContextError.imageTooLarge
        }
        self.data = data
    }

    public static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(importedContentType: .image) { data in
            try SharedPuzzleImage(data: data)
        }
    }
}

public enum SharedPuzzleContextError: Error, Equatable {
    case contextTooLarge
    case imageTooLarge
    case invalidImage
    case imageDimensionsExceeded
}
