import Foundation

public enum SpatialPracticeRoute {
    public static let scheme = "spatialform"
    public static let host = "practice"
    public static let minimumStage = 1
    public static let maximumStage = 3

    public static func url(for stage: Int) -> URL? {
        guard (minimumStage...maximumStage).contains(stage) else { return nil }
        var components = URLComponents()
        components.scheme = scheme
        components.host = host
        components.path = "/\(stage)"
        return components.url
    }

    public static func stage(from url: URL) -> Int? {
        guard url.scheme == scheme,
              url.host == host,
              let value = Int(url.lastPathComponent),
              (minimumStage...maximumStage).contains(value) else {
            return nil
        }
        return value
    }
}
