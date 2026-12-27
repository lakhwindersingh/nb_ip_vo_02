import Foundation

public enum LexiconDifficultyLevel: String, CaseIterable, Codable, Sendable, Identifiable {
    case beginner = "Beginner"
    case intermediate = "Intermediate"
    case expert = "Expert"

    public var id: String { rawValue }
}

public enum LexiconTopicPack: String, CaseIterable, Codable, Sendable, Identifiable {
    case all = "All Topics"
    case nature = "Nature"
    case science = "Science"
    case history = "History"
    case animals = "Animals"
    case americana = "Americana"
    case europe = "Europe & Culture"
    case asiaPacific = "Asia & Pacific"
    case africa = "Africa & Safari"
    case latinAmerica = "Latin America"
    case silkRoad = "Silk Road & Oasis"

    public var id: String { rawValue }
}

/// Deterministic SplitMix64 PRNG for reproducible word/crossword puzzle stages.
public struct LexiconSeedRNG: Codable, Sendable {
    private var state: UInt64

    public init(seed: UInt64) {
        self.state = seed == 0 ? 0x9E37_79B9_7F4A_7C15 : seed
    }

    public mutating func nextUInt64() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }

    public mutating func nextInt(upperBound: Int) -> Int {
        guard upperBound > 0 else { return 0 }
        return Int(nextUInt64() % UInt64(upperBound))
    }

    public mutating func shuffle<T>(_ array: inout [T]) {
        guard array.count > 1 else { return }
        for i in stride(from: array.count - 1, through: 1, by: -1) {
            let j = nextInt(upperBound: i + 1)
            array.swapAt(i, j)
        }
    }
}

/// Compact prefix trie for O(L) word & prefix validation (< 1 ms DFS pruning).
public final class LexiconTrie: @unchecked Sendable {
    private final class Node {
        var children: [Character: Node] = [:]
        var isWord = false
    }

    private let root = Node()
    public private(set) var wordCount = 0

    public init(words: [String]) {
        for raw in words {
            insert(raw)
        }
    }

    public func insert(_ raw: String) {
        let word = raw.uppercased().filter { $0 >= "A" && $0 <= "Z" }
        guard word.count >= 3 else { return }
        var cur = root
        for ch in word {
            if let next = cur.children[ch] {
                cur = next
            } else {
                let next = Node()
                cur.children[ch] = next
                cur = next
            }
        }
        if !cur.isWord {
            cur.isWord = true
            wordCount += 1
        }
    }

    public func contains(_ word: String) -> Bool {
        var cur = root
        for ch in word.uppercased() {
            guard let next = cur.children[ch] else { return false }
            cur = next
        }
        return cur.isWord
    }

    public func hasPrefix(_ prefix: String) -> Bool {
        var cur = root
        for ch in prefix.uppercased() {
            guard let next = cur.children[ch] else { return false }
            cur = next
        }
        return true
    }
}

public struct LexiconClueEntry: Codable, Hashable, Sendable {
    public let answer: String
    public let straightClue: String
    public let crypticClue: String
    public let category: String

    public init(answer: String, straightClue: String, crypticClue: String, category: String) {
        self.answer = answer.uppercased()
        self.straightClue = straightClue
        self.crypticClue = crypticClue
        self.category = category
    }
}

/// Clean-room public-domain offline word, clue & themed sentence bank backed by externalized JSON asset packs
/// under `Resources/LexiconData/` plus optional runtime enrichment directories.
public final class CleanRoomLexicon: @unchecked Sendable {
    public static let shared = CleanRoomLexicon()

    public private(set) var content: LexiconContentBundle
    public private(set) var entries: [LexiconClueEntry]
    public private(set) var dictionaryWords: Set<String>
    public private(set) var trie: LexiconTrie
    private let lock = NSLock()
    private var mappedCache: [String: Data] = [:]

    private init() {
        let bundle = LexiconAssetLoader.loadAll()
        self.content = bundle
        self.entries = bundle.clues
        let wordSet = Self.buildWordSet(from: bundle)
        self.dictionaryWords = wordSet
        self.trie = LexiconTrie(words: Array(wordSet))
    }

    private static func buildWordSet(from bundle: LexiconContentBundle) -> Set<String> {
        var set = Set(bundle.clues.map(\.answer))
        for w in bundle.extraWords { set.insert(w.uppercased()) }
        return set
    }

    /// Merges external JSON packs from a custom directory without recompiling or restarting the app.
    public func enrichFromExternalDirectory(_ url: URL) {
        lock.lock()
        defer { lock.unlock() }
        var updated = content
        LexiconAssetLoader.mergeDirectory(url, into: &updated)
        apply(updated)
    }

    /// Restores bundled JSON packs (plus default external directory if present).
    public func resetToBundledContent(includeDefaultExternal: Bool = true) {
        lock.lock()
        defer { lock.unlock() }
        let reloaded = LexiconAssetLoader.loadAll(externalDirectory: includeDefaultExternal ? LexiconAssetLoader.defaultExternalDirectory() : nil)
        apply(reloaded)
    }

    private func apply(_ next: LexiconContentBundle) {
        content = next
        entries = next.clues
        let wordSet = Self.buildWordSet(from: next)
        dictionaryWords = wordSet
        trie = LexiconTrie(words: Array(wordSet))
        mappedCache.removeAll()
    }

    public func isValidWord(_ word: String) -> Bool {
        let up = word.uppercased()
        return dictionaryWords.contains(up) || trie.contains(up)
    }

    public func clues(for topic: LexiconTopicPack) -> [LexiconClueEntry] {
        guard topic != .all else { return entries }
        return entries.filter { $0.category.lowercased() == topic.rawValue.lowercased() }
    }

    public func echoTargets(difficulty: LexiconDifficultyLevel, topic: LexiconTopicPack) -> [String] {
        let targetLen: Int = {
            switch difficulty {
            case .beginner: return 4
            case .intermediate: return 5
            case .expert: return 6
            }
        }()
        let scoped = clues(for: topic).map(\.answer).filter { $0.count == targetLen }
        if !scoped.isEmpty { return Array(Set(scoped)).sorted() }
        let fallbackAll = entries.map(\.answer).filter { $0.count == targetLen }
        return Array(Set(fallbackAll)).sorted()
    }

    /// Rich themed sentences for Hidden Passage Scan & Quote Acrostic sourced from `games/hidden_passages.json`.
    public func themedPassages(topic: LexiconTopicPack, difficulty: LexiconDifficultyLevel) -> [(topic: String, text: String, targets: [String])] {
        let all = content.passages
        let filtered = topic == .all ? all : all.filter { $0.topic.lowercased() == topic.rawValue.lowercased() }
        let pool = filtered.isEmpty ? all : filtered
        let limit = difficulty == .beginner ? 3 : (difficulty == .intermediate ? 4 : 5)
        return pool.map { ($0.topic, $0.text, Array($0.targets.prefix(limit))) }
    }

    /// Memory-safe cache eviction hook for low-memory pressure notifications.
    public func purgeTransientCaches() {
        lock.lock()
        mappedCache.removeAll()
        lock.unlock()
    }
}
