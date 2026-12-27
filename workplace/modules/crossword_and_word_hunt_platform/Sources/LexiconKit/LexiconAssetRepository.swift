import Foundation

// MARK: - Externalizable JSON Asset DTOs

public struct LexiconCluePackFile: Codable, Sendable {
    public let topic: String?
    public let entries: [LexiconClueEntry]
}

public struct LexiconPassageData: Codable, Hashable, Sendable {
    public let topic: String
    public let text: String
    public let targets: [String]
}

private struct LexiconPassagesFile: Codable {
    let passages: [LexiconPassageData]
}

private struct LexiconQuotesFile: Codable {
    let quotesByTopic: [String: String]
}

private struct LexiconTemplatesFile: Codable {
    let templatesByDifficulty: [String: [[String]]]
    let templatesByTopic: [String: [String: [[String]]]]?
}

public struct LexiconThemeWeaveData: Codable, Hashable, Sendable {
    public let themeName: String
    public let words: [String]
    public let anchorWord: String
}

public struct LexiconTargetWheelData: Codable, Hashable, Sendable {
    public let center: String
    public let outer: [String]
}

public struct LexiconWordLadderPairData: Codable, Hashable, Sendable {
    public let start: String
    public let target: String
}

private struct LexiconWordHuntPresetsFile: Codable {
    let themeWeaves: [String: [LexiconThemeWeaveData]]?
    let targetWheels: [String: [LexiconTargetWheelData]]?
    let anagramRacks: [String: [String]]?
    let wordLadders: [LexiconWordLadderPairData]?
    let endLinkStarters: [String]?
    let perimeterBoxes: [[[String]]]?
}

public struct LexiconStoryAnswerData: Codable, Hashable, Sendable {
    public let word: String
    public let hint: String
}

public struct LexiconStoryTemplateData: Codable, Hashable, Sendable {
    public let topic: String
    public let title: String
    public let segments: [String]
    public let answers: [LexiconStoryAnswerData]
    public let decoys: [String]
}

private struct LexiconStoriesFile: Codable {
    let stories: [LexiconStoryTemplateData]
}

public struct LexiconSyllableWordData: Codable, Hashable, Sendable {
    public let word: String
    public let parts: [String]
}

public struct LexiconSyllablePresetData: Codable, Hashable, Sendable {
    public let topic: String
    public let words: [LexiconSyllableWordData]
}

private struct LexiconSyllablesFile: Codable {
    let presets: [LexiconSyllablePresetData]
}

public struct LexiconSoundTwinPairData: Codable, Hashable, Sendable {
    public let first: String
    public let second: String
    public let family: String
}

private struct LexiconSoundTwinsFile: Codable {
    let banksByTopic: [String: [LexiconSoundTwinPairData]]
}

public struct LexiconRebusData: Codable, Hashable, Sendable {
    public let leftEmoji: String
    public let leftLabel: String
    public let rightEmoji: String
    public let rightLabel: String
    public let answer: String
    public let category: String
    public let riddleHint: String
}

private struct LexiconRebusFile: Codable {
    let riddles: [LexiconRebusData]
}

// MARK: - Unified Content Repository Snapshot

public struct LexiconContentBundle: Sendable {
    public var clues: [LexiconClueEntry] = []
    public var extraWords: [String] = []
    public var passages: [LexiconPassageData] = []
    public var quotesByTopic: [String: String] = [:]
    public var templatesByDifficulty: [String: [[String]]] = [:]
    public var templatesByTopic: [String: [String: [[String]]]] = [:]
    public var themeWeaves: [String: [LexiconThemeWeaveData]] = [:]
    public var targetWheels: [String: [LexiconTargetWheelData]] = [:]
    public var anagramRacks: [String: [String]] = [:]
    public var wordLadders: [LexiconWordLadderPairData] = []
    public var endLinkStarters: [String] = []
    public var perimeterBoxes: [[[String]]] = []
    public var stories: [LexiconStoryTemplateData] = []
    public var syllablePresets: [LexiconSyllablePresetData] = []
    public var rhymeBanksByTopic: [String: [LexiconSoundTwinPairData]] = [:]
    public var rebusRiddles: [LexiconRebusData] = []

    public init() {}
}

// MARK: - Bundle + External Drop-In JSON Loader

public enum LexiconAssetLoader {
    public static func defaultExternalDirectory() -> URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("LexiconForge/CustomLexicon", isDirectory: true)
    }

    public static func bundledDataDirectory() -> URL? {
        if let direct = Bundle.module.url(forResource: "LexiconData", withExtension: nil) {
            return direct
        }
        if let resURL = Bundle.module.resourceURL {
            let candidate = resURL.appendingPathComponent("LexiconData", isDirectory: true)
            if FileManager.default.fileExists(atPath: candidate.path) {
                return candidate
            }
        }
        return nil
    }

    public static func loadAll(externalDirectory: URL? = defaultExternalDirectory()) -> LexiconContentBundle {
        var content = LexiconContentBundle()
        if let bundled = bundledDataDirectory() {
            mergeDirectory(bundled, into: &content)
        }
        if let external = externalDirectory, FileManager.default.fileExists(atPath: external.path) {
            mergeDirectory(external, into: &content)
        }
        return content
    }

    public static func mergeDirectory(_ root: URL, into content: inout LexiconContentBundle) {
        let fm = FileManager.default
        let decoder = JSONDecoder()

        // 1. clues/*.json (any topic pack dropped here is loaded dynamically)
        let cluesDir = root.appendingPathComponent("clues", isDirectory: true)
        if let clueFiles = try? fm.contentsOfDirectory(at: cluesDir, includingPropertiesForKeys: nil)
            .filter({ $0.pathExtension.lowercased() == "json" })
            .sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
            var seenAnswers = Set(content.clues.map(\.answer))
            for file in clueFiles {
                guard let data = try? Data(contentsOf: file),
                      let pack = try? decoder.decode(LexiconCluePackFile.self, from: data) else { continue }
                for entry in pack.entries {
                    let norm = LexiconClueEntry(
                        answer: entry.answer,
                        straightClue: entry.straightClue,
                        crypticClue: entry.crypticClue,
                        category: entry.category
                    )
                    if seenAnswers.insert(norm.answer).inserted {
                        content.clues.append(norm)
                    } else if let idx = content.clues.firstIndex(where: { $0.answer == norm.answer }) {
                        // External override replaces existing entry smoothly
                        content.clues[idx] = norm
                    }
                }
            }
        }

        // 2. vocabulary/*.json (either {"group": ["WORD", ...]} or ["WORD", ...])
        let vocabDir = root.appendingPathComponent("vocabulary", isDirectory: true)
        if let vocabFiles = try? fm.contentsOfDirectory(at: vocabDir, includingPropertiesForKeys: nil)
            .filter({ $0.pathExtension.lowercased() == "json" })
            .sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
            var seenWords = Set(content.extraWords)
            for file in vocabFiles {
                guard let data = try? Data(contentsOf: file) else { continue }
                if let grouped = try? decoder.decode([String: [String]].self, from: data) {
                    for key in grouped.keys.sorted() {
                        for raw in grouped[key] ?? [] {
                            let up = raw.uppercased()
                            if seenWords.insert(up).inserted { content.extraWords.append(up) }
                        }
                    }
                } else if let flat = try? decoder.decode([String].self, from: data) {
                    for raw in flat {
                        let up = raw.uppercased()
                        if seenWords.insert(up).inserted { content.extraWords.append(up) }
                    }
                }
            }
        }

        // 3. games/*.json
        let gamesDir = root.appendingPathComponent("games", isDirectory: true)
        if let gameFiles = try? fm.contentsOfDirectory(at: gamesDir, includingPropertiesForKeys: nil)
            .filter({ $0.pathExtension.lowercased() == "json" })
            .sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
            for file in gameFiles {
                guard let data = try? Data(contentsOf: file) else { continue }
                let name = file.lastPathComponent.lowercased()
                if name.contains("passage"), let pf = try? decoder.decode(LexiconPassagesFile.self, from: data) {
                    content.passages.append(contentsOf: pf.passages)
                } else if name.contains("quote"), let qf = try? decoder.decode(LexiconQuotesFile.self, from: data) {
                    for (k, v) in qf.quotesByTopic { content.quotesByTopic[k] = v }
                } else if name.contains("crossword_template"), let tf = try? decoder.decode(LexiconTemplatesFile.self, from: data) {
                    for (k, v) in tf.templatesByDifficulty {
                        content.templatesByDifficulty[k, default: []].append(contentsOf: v)
                    }
                    if let byTopic = tf.templatesByTopic {
                        for (top, diffDict) in byTopic {
                            for (diff, templates) in diffDict {
                                content.templatesByTopic[top, default: [:]][diff, default: []].append(contentsOf: templates)
                            }
                        }
                    }
                } else if name.contains("word_hunt"), let hf = try? decoder.decode(LexiconWordHuntPresetsFile.self, from: data) {
                    if let tw = hf.themeWeaves {
                        for (k, v) in tw { content.themeWeaves[k, default: []].append(contentsOf: v) }
                    }
                    if let wheels = hf.targetWheels {
                        for (k, v) in wheels { content.targetWheels[k, default: []].append(contentsOf: v) }
                    }
                    if let racks = hf.anagramRacks {
                        for (k, v) in racks { content.anagramRacks[k, default: []].append(contentsOf: v) }
                    }
                    if let ladders = hf.wordLadders {
                        content.wordLadders.append(contentsOf: ladders)
                    }
                    if let starters = hf.endLinkStarters {
                        content.endLinkStarters.append(contentsOf: starters)
                    }
                    if let boxes = hf.perimeterBoxes {
                        content.perimeterBoxes.append(contentsOf: boxes)
                    }
                } else if name.contains("story_loom"), let sf = try? decoder.decode(LexiconStoriesFile.self, from: data) {
                    content.stories.append(contentsOf: sf.stories)
                } else if name.contains("syllable_bloom"), let syf = try? decoder.decode(LexiconSyllablesFile.self, from: data) {
                    content.syllablePresets.append(contentsOf: syf.presets)
                } else if name.contains("sound_twin"), let rf = try? decoder.decode(LexiconSoundTwinsFile.self, from: data) {
                    for (k, v) in rf.banksByTopic {
                        content.rhymeBanksByTopic[k, default: []].append(contentsOf: v)
                    }
                } else if name.contains("picture_rebus"), let ref = try? decoder.decode(LexiconRebusFile.self, from: data) {
                    content.rebusRiddles.append(contentsOf: ref.riddles)
                }
            }
        }
    }
}
