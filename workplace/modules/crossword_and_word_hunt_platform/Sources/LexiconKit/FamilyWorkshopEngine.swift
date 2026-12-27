import Foundation

// MARK: - 21. Story Loom (Interactive Storybook Fill-in-the-Blanks)

public struct StoryLoomBlank: Identifiable, Hashable, Codable, Sendable {
    public let id: Int
    public let answer: String
    public let hint: String
    public var placedWord: String?

    public init(id: Int, answer: String, hint: String, placedWord: String? = nil) {
        self.id = id
        self.answer = answer.uppercased()
        self.hint = hint
        self.placedWord = placedWord
    }
}

public struct StoryLoomState: Codable, Sendable {
    public let stage: Int
    public let topicLabel: String
    public let title: String
    public let segments: [String]
    public var blanks: [StoryLoomBlank]
    public let wordBank: [String]
    public var undoHistory: [[String?]] = []
    public var lastNotice: String?
    public var won: Bool = false

    private struct StoryTemplate {
        let topic: LexiconTopicPack
        let title: String
        let segments: [String]
        let answers: [(word: String, hint: String)]
        let decoys: [String]
    }

    private static let templates: [StoryTemplate] = [
        StoryTemplate(
            topic: .nature,
            title: "Morning in the Cedar Valley",
            segments: [
                "At ",
                ", warm silver mist drifted above the quiet ",
                " while cool spring ",
                " sparkled on tall ",
                " needles beside the mountain ",
                "."
            ],
            answers: [("DAWN", "First light of day"), ("LAKE", "Inland fresh water"), ("RAIN", "Droplets from sky"), ("PINE", "Evergreen tree"), ("PEAK", "High summit")],
            decoys: ["SAND", "WAVE"]
        ),
        StoryTemplate(
            topic: .animals,
            title: "Guardians of the Riverbend",
            segments: [
                "A playful ",
                " splashed near the reeds while an ",
                " circled high over the canyon, watching a gray ",
                " breach far out among oceanic ",
                " before a thrush sang at ",
                "."
            ],
            answers: [("OTTER", "River mammal"), ("EAGLE", "Soaring raptor"), ("WHALE", "Giant ocean swimmer"), ("WAVE", "Rolling sea swell"), ("DAWN", "Sunrise hour")],
            decoys: ["FOX", "OWL"]
        ),
        StoryTemplate(
            topic: .science,
            title: "Inside the Sunlight Lab",
            segments: [
                "Light streamed through a crystal ",
                " onto curved laboratory ",
                ", showing how each ",
                " orbits its distant ",
                " across a spinning ",
                "."
            ],
            answers: [("PRISM", "Light-splitting wedge"), ("GLASS", "Clear silica lens"), ("ATOM", "Tiny matter unit"), ("STAR", "Glowing sun"), ("GALAXY", "Billions of stars")],
            decoys: ["MOON", "HEAT"]
        ),
        StoryTemplate(
            topic: .history,
            title: "Letters by Brass Lantern",
            segments: [
                "Beneath a curved Roman ",
                ", a chronicler lit a warm brass ",
                " to open an old bound ",
                " describing how the bronze ",
                " once rang to guard a royal ",
                "."
            ],
            answers: [("ARCH", "Curved stone span"), ("LAMP", "Warm desk light"), ("BOOK", "Bound volume"), ("BELL", "Chime tower instrument"), ("CROWN", "Monarch emblem")],
            decoys: ["RELIC", "ROAD"]
        ),
        StoryTemplate(
            topic: .americana,
            title: "Autumn Across the Plains",
            segments: [
                "Crimson ",
                " trees framed a cedar ",
                " where a cozy ",
                " kept travelers warm before boarding the steel ",
                " bound for the red-rock ",
                "."
            ],
            answers: [("MAPLE", "Syrup leaf tree"), ("CABIN", "Cozy log home"), ("QUILT", "Stitched patchwork blanket"), ("RAIL", "Steel train track"), ("CANYON", "Deep western gorge")],
            decoys: ["BARN", "DINER"]
        ),
        StoryTemplate(
            topic: .europe,
            title: "Evening on the Plaza",
            segments: [
                "A graceful ",
                " echoed softly past a ",
                " terrace while a gentle boat glided along the stone ",
                " toward an ancient ",
                " bathed in ",
                " mountain light."
            ],
            answers: [("VIOLIN", "Four-string instrument"), ("CAFE", "Sidewalk coffee table"), ("CANAL", "Historic city waterway"), ("ABBEY", "Quiet stone cloister"), ("ALPINE", "High mountain air")],
            decoys: ["OPERA", "PLAZA"]
        ),
        StoryTemplate(
            topic: .asiaPacific,
            title: "Lanterns by the Lotus Pond",
            segments: [
                "In old ",
                ", warm scented ",
                " steamed inside a quiet wooden ",
                " while a floating pink ",
                " glowed beneath emerald ",
                " leaves."
            ],
            answers: [("KYOTO", "Historic temple city"), ("CHAI", "Spiced tea pour"), ("TEMPLE", "Shrine sanctuary"), ("LOTUS", "Floating pond bloom"), ("BAMBOO", "Tall hollow grass")],
            decoys: ["JADE", "SILK"]
        ),
        StoryTemplate(
            topic: .africa,
            title: "Dawn Over the Savanna",
            segments: [
                "A herd of striped ",
                " rested beside a cool palm ",
                " near the broad ",
                " river while a proud ",
                " watched beneath flat-topped ",
                " branches."
            ],
            answers: [("ZEBRA", "Striped savanna grazer"), ("OASIS", "Desert spring grove"), ("NILE", "Great African river"), ("LION", "Maned grassland cat"), ("ACACIA", "Umbrella savanna tree")],
            decoys: ["DRUM", "DELTA"]
        ),
        StoryTemplate(
            topic: .latinAmerica,
            title: "High Above the Cloud Valley",
            segments: [
                "A woolly ",
                " followed a steep trail along the rocky ",
                " while a giant ",
                " circled toward the green ",
                " canopy before evening plaza ",
                " began."
            ],
            answers: [("LLAMA", "Woolly Andean pack animal"), ("ANDES", "South American peak chain"), ("CONDOR", "High mountain glider"), ("AMAZON", "Vast tropical basin"), ("SAMBA", "Carnival street rhythm")],
            decoys: ["SALSA", "CACAO"]
        ),
        StoryTemplate(
            topic: .silkRoad,
            title: "Starlight at the Vaulted Bazaar",
            segments: [
                "Patient ",
                " trains stepped down golden ",
                " carrying sweet dates and ",
                " toward a lantern-lit ",
                " paved in glazed courtyard ",
                "."
            ],
            answers: [("CAMEL", "Resilient desert traveler"), ("DUNE", "Shifting sand ridge"), ("SAFFRON", "Crimson spice threads"), ("BAZAAR", "Vaulted merchant arcade"), ("MOSAIC", "Glazed tile pattern")],
            decoys: ["CEDAR", "AMBER"]
        )
    ]

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel = .intermediate,
        topic: LexiconTopicPack = .all,
        seed: UInt64 = 7101
    ) -> StoryLoomState {
        let filtered = topic == .all ? templates : templates.filter { $0.topic == topic }
        let pool = filtered.isEmpty ? templates : filtered
        let chosen = pool[abs(stage - 1) % pool.count]

        let blankLimit = difficulty == .beginner ? 3 : (difficulty == .intermediate ? 4 : 5)
        var builtSegments: [String] = []
        var builtBlanks: [StoryLoomBlank] = []
        for idx in 0..<blankLimit {
            builtSegments.append(chosen.segments[idx])
            let item = chosen.answers[idx]
            builtBlanks.append(StoryLoomBlank(id: idx, answer: item.word, hint: item.hint))
        }
        // Append trailing text after the last active blank so prose reads cleanly.
        var tail = ""
        for idx in blankLimit..<chosen.answers.count {
            tail += chosen.answers[idx].word.lowercased() + chosen.segments[idx + 1]
        }
        if blankLimit == chosen.answers.count {
            tail = chosen.segments[chosen.answers.count]
        } else {
            tail = chosen.segments[blankLimit] + tail
        }
        builtSegments.append(tail)

        let decoyCount = difficulty == .beginner ? 0 : (difficulty == .intermediate ? 1 : 2)
        var bank = builtBlanks.map(\.answer) + Array(chosen.decoys.prefix(decoyCount))
        var rng = LexiconSeedRNG(seed: seed &+ UInt64(stage) &* 131 &+ UInt64(blankLimit * 19))
        rng.shuffle(&bank)

        return StoryLoomState(
            stage: stage,
            topicLabel: chosen.topic.rawValue,
            title: chosen.title,
            segments: builtSegments,
            blanks: builtBlanks,
            wordBank: bank
        )
    }

    public var completedStoryText: String {
        var text = ""
        for i in 0..<blanks.count {
            text += segments[i]
            text += blanks[i].placedWord ?? "____"
        }
        if let lastSeg = segments.last {
            text += lastSeg
        }
        return text
    }

    public var usedWords: Set<String> {
        Set(blanks.compactMap(\.placedWord))
    }

    @discardableResult
    public mutating func place(_ word: String, intoBlank index: Int) -> Bool {
        guard !won, index >= 0, index < blanks.count else { return false }
        let up = word.uppercased()
        guard wordBank.contains(up) else { return false }
        undoHistory.append(blanks.map(\.placedWord))
        for i in 0..<blanks.count where blanks[i].placedWord == up {
            blanks[i].placedWord = nil
        }
        blanks[index].placedWord = up
        lastNotice = nil
        evaluateIfFilled()
        return true
    }

    public mutating func clearBlank(_ index: Int) {
        guard !won, index >= 0, index < blanks.count, blanks[index].placedWord != nil else { return }
        undoHistory.append(blanks.map(\.placedWord))
        blanks[index].placedWord = nil
        lastNotice = nil
    }

    @discardableResult
    public mutating func undo() -> Bool {
        guard !won, let prev = undoHistory.popLast(), prev.count == blanks.count else { return false }
        for i in 0..<blanks.count {
            blanks[i].placedWord = prev[i]
        }
        lastNotice = "Restored previous story weave."
        return true
    }

    private mutating func evaluateIfFilled() {
        guard blanks.allSatisfy({ $0.placedWord != nil }) else { return }
        if blanks.allSatisfy({ $0.placedWord == $0.answer }) {
            won = true
            lastNotice = "Story woven cleanly! Tap Read Story to listen together."
        } else {
            let wrongCount = blanks.filter { $0.placedWord != $0.answer }.count
            lastNotice = "\(wrongCount) blank\(wrongCount == 1 ? "" : "s") need a warmer fit — tap a word or Undo to swap."
        }
    }
}

// MARK: - 22. Syllable Bloom (Botanical Syllable Petal Assembler)

public struct SyllablePetal: Identifiable, Hashable, Codable, Sendable {
    public let id: Int
    public let text: String
    public var used: Bool = false

    public init(id: Int, text: String, used: Bool = false) {
        self.id = id
        self.text = text.uppercased()
        self.used = used
    }
}

public struct SyllableBloomState: Codable, Sendable {
    public let stage: Int
    public let topicLabel: String
    public let targetWords: [String]
    public var petals: [SyllablePetal]
    public var draftPetalIDs: [Int] = []
    public var foundWords: Set<String> = []
    public var lastNotice: String?
    public var won: Bool = false

    private struct SyllablePreset {
        let topic: LexiconTopicPack
        let words: [(word: String, parts: [String])]
    }

    private static let presets: [SyllablePreset] = [
        SyllablePreset(topic: .nature, words: [
            ("MAPLE", ["MA", "PLE"]),
            ("CANOPY", ["CA", "NO", "PY"]),
            ("FOREST", ["FOR", "EST"]),
            ("MEADOW", ["MEA", "DOW"]),
            ("WATERFALL", ["WA", "TER", "FALL"]),
            ("SUNFLOWER", ["SUN", "FLOW", "ER"])
        ]),
        SyllablePreset(topic: .animals, words: [
            ("OTTER", ["OT", "TER"]),
            ("EAGLE", ["EA", "GLE"]),
            ("FALCON", ["FAL", "CON"]),
            ("REPTILE", ["REP", "TILE"]),
            ("BUTTERFLY", ["BUT", "TER", "FLY"]),
            ("DRAGONFLY", ["DRA", "GON", "FLY"])
        ]),
        SyllablePreset(topic: .science, words: [
            ("ORBIT", ["OR", "BIT"]),
            ("FOSSIL", ["FOS", "SIL"]),
            ("NEUTRON", ["NEU", "TRON"]),
            ("GALAXY", ["GA", "LAX", "Y"]),
            ("BIOLOGY", ["BI", "OLO", "GY"]),
            ("GEOLOGY", ["GE", "OLO", "GY"])
        ]),
        SyllablePreset(topic: .history, words: [
            ("CASTLE", ["CAS", "TLE"]),
            ("RELIC", ["RE", "LIC"]),
            ("EMPIRE", ["EM", "PIRE"]),
            ("HISTORY", ["HIS", "TO", "RY"]),
            ("MONARCH", ["MON", "ARCH"]),
            ("LANTERN", ["LAN", "TERN"])
        ]),
        SyllablePreset(topic: .americana, words: [
            ("DINER", ["DI", "NER"]),
            ("CABIN", ["CA", "BIN"]),
            ("HARBOR", ["HAR", "BOR"]),
            ("CANYON", ["CAN", "YON"]),
            ("PRAIRIE", ["PRAI", "RIE"]),
            ("RAILROAD", ["RAIL", "ROAD"])
        ]),
        SyllablePreset(topic: .europe, words: [
            ("ABBEY", ["AB", "BEY"]),
            ("PLAZA", ["PLA", "ZA"]),
            ("ALPINE", ["AL", "PINE"]),
            ("BISTRO", ["BIS", "TRO"]),
            ("VIOLIN", ["VI", "O", "LIN"]),
            ("SONATA", ["SO", "NA", "TA"])
        ]),
        SyllablePreset(topic: .asiaPacific, words: [
            ("LOTUS", ["LO", "TUS"]),
            ("KYOTO", ["KYO", "TO"]),
            ("TEMPLE", ["TEM", "PLE"]),
            ("BAMBOO", ["BAM", "BOO"]),
            ("PAGODA", ["PA", "GO", "DA"]),
            ("KIMONO", ["KI", "MO", "NO"])
        ]),
        SyllablePreset(topic: .africa, words: [
            ("ZEBRA", ["ZE", "BRA"]),
            ("DELTA", ["DEL", "TA"]),
            ("RHINO", ["RHI", "NO"]),
            ("SAFARI", ["SA", "FA", "RI"]),
            ("SAHARA", ["SA", "HA", "RA"]),
            ("SAVANNA", ["SA", "VAN", "NA"])
        ]),
        SyllablePreset(topic: .latinAmerica, words: [
            ("LLAMA", ["LLA", "MA"]),
            ("CONDOR", ["CON", "DOR"]),
            ("SALSA", ["SAL", "SA"]),
            ("FIESTA", ["FI", "ES", "TA"]),
            ("AMAZON", ["AM", "A", "ZON"]),
            ("CACAO", ["CA", "CA", "O"])
        ]),
        SyllablePreset(topic: .silkRoad, words: [
            ("CAMEL", ["CA", "MEL"]),
            ("AMBER", ["AM", "BER"]),
            ("CEDAR", ["CE", "DAR"]),
            ("BAZAAR", ["BA", "ZAAR"]),
            ("MOSAIC", ["MO", "SA", "IC"]),
            ("CARAVAN", ["CAR", "A", "VAN"])
        ])
    ]

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel = .intermediate,
        topic: LexiconTopicPack = .all,
        seed: UInt64 = 7202
    ) -> SyllableBloomState {
        let filtered = topic == .all ? presets : presets.filter { $0.topic == topic }
        let pool = filtered.isEmpty ? presets : filtered
        let chosen = pool[abs(stage - 1) % pool.count]

        let wordCount = difficulty == .beginner ? 4 : (difficulty == .intermediate ? 5 : 6)
        let activeEntries = chosen.words.prefix(wordCount).filter { $0.parts.count >= 2 }
        let selected = activeEntries.count >= 3 ? Array(activeEntries) : Array(chosen.words.prefix(wordCount))

        var rawParts: [String] = []
        for entry in selected { rawParts.append(contentsOf: entry.parts) }
        var rng = LexiconSeedRNG(seed: seed &+ UInt64(stage) &* 251 &+ UInt64(wordCount * 17))
        rng.shuffle(&rawParts)

        let petals = rawParts.enumerated().map { SyllablePetal(id: $0.offset, text: $0.element) }
        return SyllableBloomState(
            stage: stage,
            topicLabel: chosen.topic.rawValue,
            targetWords: selected.map(\.word),
            petals: petals
        )
    }

    public var draftWord: String {
        draftPetalIDs.compactMap { pid in petals.first(where: { $0.id == pid })?.text }.joined()
    }

    public mutating func togglePetal(id: Int) {
        guard !won, let p = petals.first(where: { $0.id == id }), !p.used else { return }
        if let idx = draftPetalIDs.firstIndex(of: id) {
            draftPetalIDs.remove(at: idx)
        } else if draftPetalIDs.count < 5 {
            draftPetalIDs.append(id)
        }
        lastNotice = nil
    }

    @discardableResult
    public mutating func undoPetal() -> Bool {
        guard !draftPetalIDs.isEmpty else { return false }
        draftPetalIDs.removeLast()
        return true
    }

    public mutating func clearDraft() {
        draftPetalIDs.removeAll()
        lastNotice = nil
    }

    public mutating func shuffleAvailablePetals() {
        let seed = UInt64(draftPetalIDs.count + foundWords.count * 31 + stage * 97 + 17)
        var rng = LexiconSeedRNG(seed: seed)
        rng.shuffle(&petals)
    }

    @discardableResult
    public mutating func submitDraft() -> String? {
        guard !won else { return nil }
        let assembled = draftWord
        guard !assembled.isEmpty else { return nil }
        if targetWords.contains(assembled) && !foundWords.contains(assembled) {
            foundWords.insert(assembled)
            let pickedSet = Set(draftPetalIDs)
            for i in 0..<petals.count where pickedSet.contains(petals[i].id) {
                petals[i].used = true
            }
            draftPetalIDs.removeAll()
            if foundWords.count == targetWords.count {
                won = true
                lastNotice = "Full Bloom! All \(targetWords.count) words assembled."
            } else {
                lastNotice = "Bloomed '\(assembled)'!"
            }
            return assembled
        }
        lastNotice = "'\(assembled)' isn't a remaining target bloom — tap petals or Clear to rearrange."
        return nil
    }
}

// MARK: - 23. Rhyme & Sound Twins (Phonetic Word-Family Pair Mosaic)

public struct SoundTwinTile: Identifiable, Hashable, Codable, Sendable {
    public let id: Int
    public let word: String
    public let groupID: Int
    public let familyTag: String
    public let symbol: String
    public var matched: Bool = false
}

public struct SoundTwinState: Codable, Sendable {
    public let stage: Int
    public let topicLabel: String
    public var tiles: [SoundTwinTile]
    public let totalPairs: Int
    public var matchedPairs: Int = 0
    public var attempts: Int = 0
    public var lastNotice: String?
    public var won: Bool = false

    private static let symbols = ["★", "♦", "♣", "▲", "●", "■", "✦", "❖"]

    private static let banks: [LexiconTopicPack: [(String, String, String)]] = [
        .nature: [
            ("STAR", "JAR", "-AR"), ("RAIN", "TRAIN", "-AIN"), ("LAKE", "CAKE", "-AKE"),
            ("PINE", "VINE", "-INE"), ("PEAK", "CREEK", "-EEK"), ("SAND", "LAND", "-AND"),
            ("WAVE", "CAVE", "-AVE"), ("SKY", "FLY", "-Y")
        ],
        .science: [
            ("LIGHT", "BRIGHT", "-IGHT"), ("SPACE", "RACE", "-ACE"), ("GLASS", "MASS", "-ASS"),
            ("GOLD", "COLD", "-OLD"), ("HEAT", "BEAT", "-EAT"), ("SPARK", "DARK", "-ARK"),
            ("WIRE", "FIRE", "-IRE"), ("BEAM", "STEAM", "-EAM")
        ],
        .animals: [
            ("OWL", "HOWL", "-OWL"), ("FOX", "BOX", "-OX"), ("WHALE", "SNAIL", "-ALE"),
            ("BEAR", "PEAR", "-EAR"), ("DUCK", "TRUCK", "-UCK"), ("BEE", "TREE", "-EE"),
            ("FROG", "LOG", "-OG"), ("SEAL", "WHEEL", "-EEL")
        ],
        .history: [
            ("KING", "RING", "-ING"), ("CROWN", "TOWN", "-OWN"), ("FORT", "PORT", "-ORT"),
            ("BELL", "SHELL", "-ELL"), ("ARCH", "MARCH", "-ARCH"), ("BOOK", "LOOK", "-OOK"),
            ("SHIP", "TRIP", "-IP"), ("SCROLL", "ROLL", "-OLL")
        ],
        .americana: [
            ("BARN", "YARN", "-ARN"), ("CORN", "HORN", "-ORN"), ("RAIL", "TRAIL", "-AIL"),
            ("QUILT", "BUILT", "-ILT"), ("PIE", "SKY", "-Y / -IE"), ("RANCH", "BRANCH", "-ANCH"),
            ("CAKE", "LAKE", "-AKE"), ("WEST", "BEST", "-EST")
        ],
        .europe: [
            ("LUTE", "FLUTE", "-UTE"), ("ROME", "DOME", "-OME"), ("PIER", "CHEER", "-EER"),
            ("SWISS", "BLISS", "-ISS"), ("STONE", "THRONE", "-ONE"), ("BREAD", "THREAD", "-EAD"),
            ("SONG", "LONG", "-ONG"), ("PARK", "LARK", "-ARK")
        ],
        .asiaPacific: [
            ("SILK", "MILK", "-ILK"), ("JADE", "SHADE", "-ADE"), ("RICE", "SPICE", "-ICE"),
            ("CHAI", "SKY", "-I / -Y"), ("GONG", "SONG", "-ONG"), ("TEA", "SEA", "-EA"),
            ("BAY", "RAY", "-AY"), ("COVE", "GROVE", "-OVE")
        ],
        .africa: [
            ("NILE", "SMILE", "-ILE"), ("DRUM", "PLUM", "-UM"), ("SAND", "LAND", "-AND"),
            ("ROAR", "SOAR", "-OAR"), ("PLAIN", "RAIN", "-AIN"), ("HERD", "BIRD", "-IRD"),
            ("SUN", "RUN", "-UN"), ("DAWN", "LAWN", "-AWN")
        ],
        .latinAmerica: [
            ("MAIZE", "GAZE", "-AZE"), ("COAST", "TOAST", "-OAST"), ("PEAK", "CREEK", "-EEK"),
            ("GOLD", "OLD", "-OLD"), ("TRAIL", "SAIL", "-AIL"), ("HEAT", "BEAT", "-EAT"),
            ("LINE", "VINE", "-INE"), ("GREEN", "QUEEN", "-EEN")
        ],
        .silkRoad: [
            ("DUNE", "MOON", "-OON"), ("DATE", "GATE", "-ATE"), ("AMBER", "CAMBER", "-AMBER"),
            ("TILE", "MILE", "-ILE"), ("SILK", "MILK", "-ILK"), ("GEM", "STEM", "-EM"),
            ("LAMP", "CAMP", "-AMP"), ("STAR", "JAR", "-AR")
        ]
    ]

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel = .intermediate,
        topic: LexiconTopicPack = .all,
        seed: UInt64 = 7303
    ) -> SoundTwinState {
        let pairCount = difficulty == .beginner ? 4 : (difficulty == .intermediate ? 6 : 8)
        let resolvedTopic: LexiconTopicPack = {
            if topic != .all { return topic }
            let ordered: [LexiconTopicPack] = [.nature, .animals, .science, .history, .americana, .europe, .asiaPacific, .africa, .latinAmerica, .silkRoad]
            return ordered[abs(stage - 1) % ordered.count]
        }()
        let source = banks[resolvedTopic] ?? banks[.nature]!
        var list = source
        var rng = LexiconSeedRNG(seed: seed &+ UInt64(stage) &* 313 &+ UInt64(pairCount * 23))
        rng.shuffle(&list)
        let chosenPairs = Array(list.prefix(pairCount))

        var rawTiles: [SoundTwinTile] = []
        var nextID = 0
        for (idx, pair) in chosenPairs.enumerated() {
            let sym = symbols[idx % symbols.count]
            rawTiles.append(SoundTwinTile(id: nextID, word: pair.0, groupID: idx, familyTag: pair.2, symbol: sym))
            nextID += 1
            rawTiles.append(SoundTwinTile(id: nextID, word: pair.1, groupID: idx, familyTag: pair.2, symbol: sym))
            nextID += 1
        }
        rng.shuffle(&rawTiles)
        return SoundTwinState(stage: stage, topicLabel: resolvedTopic.rawValue, tiles: rawTiles, totalPairs: chosenPairs.count)
    }

    @discardableResult
    public mutating func pairTiles(firstID: Int, secondID: Int) -> Bool {
        guard !won, firstID != secondID,
              let i = tiles.firstIndex(where: { $0.id == firstID }),
              let j = tiles.firstIndex(where: { $0.id == secondID }),
              !tiles[i].matched, !tiles[j].matched else { return false }
        attempts += 1
        if tiles[i].groupID == tiles[j].groupID {
            tiles[i].matched = true
            tiles[j].matched = true
            matchedPairs += 1
            lastNotice = "Twin Rhyme! \(tiles[i].word) & \(tiles[j].word) (\(tiles[i].familyTag))"
            if matchedPairs >= totalPairs {
                won = true
                lastNotice = "All \(totalPairs) Sound Twins paired!"
            }
            return true
        }
        lastNotice = "\(tiles[i].word) and \(tiles[j].word) don't share the same ending sound."
        return false
    }
}

// MARK: - 24. Compass Word Trail (Spatial Direction + Letter-Gem Maze)

public struct CompassTrailState: Codable, Sendable {
    public let stage: Int
    public let gridSize: Int
    public let topicLabel: String
    public let walls: Set<CellCoord>
    public let letterAt: [CellCoord: String]
    public let targetWords: [String]
    public var currentPos: CellCoord
    public var trail: [CellCoord]
    public var collectedCoords: [CellCoord] = []
    public var wordIndex: Int = 0
    public var letterIndex: Int = 0
    public var completedWords: [String] = []
    public var won: Bool = false
    public var lastNotice: String?

    private struct TrailSnapshot: Codable, Sendable {
        let pos: CellCoord
        let collectedCount: Int
        let wordIndex: Int
        let letterIndex: Int
        let completedCount: Int
    }
    private var undoStack: [TrailSnapshot] = []

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel = .intermediate,
        topic: LexiconTopicPack = .all,
        seed: UInt64 = 7404
    ) -> CompassTrailState {
        let n = difficulty == .beginner ? 4 : (difficulty == .intermediate ? 5 : 6)
        let wordGoalCount = difficulty == .beginner ? 2 : (difficulty == .intermediate ? 2 : 3)
        let maxWordLen = difficulty == .beginner ? 4 : (difficulty == .intermediate ? 5 : 5)

        var rng = LexiconSeedRNG(seed: seed &+ UInt64(stage) &* 419 &+ UInt64(n * 29))
        var candidates = CleanRoomLexicon.shared.clues(for: topic).map(\.answer)
            .filter { $0.count >= 3 && $0.count <= maxWordLen }
        if candidates.count < wordGoalCount {
            candidates += CleanRoomLexicon.shared.entries.map(\.answer).filter { $0.count >= 3 && $0.count <= maxWordLen }
        }
        candidates = Array(Set(candidates)).sorted()
        rng.shuffle(&candidates)

        // Ensure combined letter count fits comfortably inside a guaranteed simple walk on n*n grid.
        var picked: [String] = []
        var totalLetters = 0
        let budget = max(6, (n * n) - (n == 4 ? 3 : 6))
        for w in candidates {
            if picked.count < wordGoalCount && (totalLetters + w.count) <= budget {
                picked.append(w)
                totalLetters += w.count
            }
        }
        if picked.isEmpty { picked = ["STAR", "OAK"] }

        // Alternate row-snake and column-snake walks across stages so boulders and trail turns vary naturally.
        var snakePath: [CellCoord] = []
        if stage % 2 == 1 {
            for r in 0..<n {
                if r % 2 == 0 {
                    for c in 0..<n { snakePath.append(CellCoord(r, c)) }
                } else {
                    for c in stride(from: n - 1, through: 0, by: -1) { snakePath.append(CellCoord(r, c)) }
                }
            }
        } else {
            for c in 0..<n {
                if c % 2 == 0 {
                    for r in 0..<n { snakePath.append(CellCoord(r, c)) }
                } else {
                    for r in stride(from: n - 1, through: 0, by: -1) { snakePath.append(CellCoord(r, c)) }
                }
            }
        }
        let flattened = picked.joined().map(String.init)
        var letters: [CellCoord: String] = [:]
        // Start beacon at snakePath[0], place collected letters sequentially starting at index 1!
        var pathCursor = 1
        var requiredCells: Set<CellCoord> = [snakePath[0]]
        for ch in flattened where pathCursor < snakePath.count {
            let coord = snakePath[pathCursor]
            letters[coord] = ch
            requiredCells.insert(coord)
            pathCursor += 1
        }
        // Any remaining cells after pathCursor can safely become optional decorative walls (as long as they are beyond requiredCells)
        var wallSet: Set<CellCoord> = []
        for idx in (pathCursor + 1)..<snakePath.count {
            if rng.nextInt(upperBound: 100) < 42 {
                wallSet.insert(snakePath[idx])
            }
        }

        let start = snakePath[0]
        return CompassTrailState(
            stage: stage,
            gridSize: n,
            topicLabel: topic.rawValue,
            walls: wallSet,
            letterAt: letters,
            targetWords: picked,
            currentPos: start,
            trail: [start]
        )
    }

    public var currentTargetWord: String? {
        guard wordIndex < targetWords.count else { return nil }
        return targetWords[wordIndex]
    }

    public var nextExpectedLetter: String? {
        guard let w = currentTargetWord else { return nil }
        let chars = Array(w)
        guard letterIndex < chars.count else { return nil }
        return String(chars[letterIndex])
    }

    @discardableResult
    public mutating func step(dr: Int, dc: Int) -> Bool {
        guard !won else { return false }
        let nr = currentPos.r + dr
        let nc = currentPos.c + dc
        let next = CellCoord(nr, nc)
        guard nr >= 0, nr < gridSize, nc >= 0, nc < gridSize else {
            lastNotice = "Edge of the map — steer another compass direction."
            return false
        }
        guard !walls.contains(next) else {
            lastNotice = "Stone boulder blocks that tile — steer around it!"
            return false
        }

        undoStack.append(TrailSnapshot(
            pos: currentPos,
            collectedCount: collectedCoords.count,
            wordIndex: wordIndex,
            letterIndex: letterIndex,
            completedCount: completedWords.count
        ))

        currentPos = next
        trail.append(next)

        if let expected = nextExpectedLetter,
           let tileChar = letterAt[next],
           tileChar == expected,
           !collectedCoords.contains(next) {
            collectedCoords.append(next)
            letterIndex += 1
            if let curWord = currentTargetWord, letterIndex >= curWord.count {
                completedWords.append(curWord)
                wordIndex += 1
                letterIndex = 0
                if wordIndex >= targetWords.count {
                    won = true
                    lastNotice = "Expedition Complete! All trail words collected."
                } else {
                    lastNotice = "Completed '\(curWord)'! Next word: \(targetWords[wordIndex])"
                }
            } else {
                lastNotice = "Collected '\(tileChar)'!"
            }
        } else {
            lastNotice = nil
        }
        return true
    }

    @discardableResult
    public mutating func stepToNeighbor(_ coord: CellCoord) -> Bool {
        let dr = coord.r - currentPos.r
        let dc = coord.c - currentPos.c
        guard abs(dr) + abs(dc) == 1 else { return false }
        return step(dr: dr, dc: dc)
    }

    @discardableResult
    public mutating func undo() -> Bool {
        guard !won, let snap = undoStack.popLast(), trail.count > 1 else { return false }
        currentPos = snap.pos
        trail.removeLast()
        while collectedCoords.count > snap.collectedCount { collectedCoords.removeLast() }
        wordIndex = snap.wordIndex
        letterIndex = snap.letterIndex
        while completedWords.count > snap.completedCount { completedWords.removeLast() }
        lastNotice = "Stepped back 1 tile."
        return true
    }
}

// MARK: - 25. Picture Clue Rebus (Visual Compound & Pictograph Riddles)

public struct PictureRebusItem: Identifiable, Hashable, Codable, Sendable {
    public let id: Int
    public let leftEmoji: String
    public let leftLabel: String
    public let rightEmoji: String
    public let rightLabel: String
    public let answer: String
    public let category: String
    public let riddleHint: String
    public var solved: Bool = false
}

public struct PictureRebusState: Codable, Sendable {
    public let stage: Int
    public let topicLabel: String
    public var items: [PictureRebusItem]
    public var currentIndex: Int = 0
    public var letterPool: [String] = []
    public var pickedPoolIndices: [Int] = []
    public var lastNotice: String?
    public var won: Bool = false

    private static let allRiddles: [(String, String, String, String, String, String, String)] = [
        ("☀️", "SUN", "🌸", "FLOWER", "SUNFLOWER", "Nature", "Golden bloom that turns toward midday light"),
        ("🌧️", "RAIN", "🎀", "BOW", "RAINBOW", "Nature", "Colorful sky arc shining after spring showers"),
        ("⭐", "STAR", "🐟", "FISH", "STARFISH", "Animals", "Five-armed ocean creature on tidal rocks"),
        ("🔥", "FIRE", "🪰", "FLY", "FIREFLY", "Animals", "Warm summer meadow beetle glowing at dusk"),
        ("🍯", "HONEY", "🐝", "BEE", "HONEYBEE", "Animals", "Pollinating hive worker carrying nectar"),
        ("💧", "WATER", "🍂", "FALL", "WATERFALL", "Nature", "Mountain stream plunging cleanly over stone cliffs"),
        ("🌲", "PINE", "🍦", "CONE", "PINECONE", "Nature", "Woody evergreen seed vessel on forest floor"),
        ("🌕", "MOON", "💡", "LIGHT", "MOONLIGHT", "Science", "Reflected solar glow illuminating night skies"),
        ("📚", "BOOK", "🐛", "WORM", "BOOKWORM", "History", "Avid library reader who devours every volume"),
        ("🌊", "SEA", "🐚", "SHELL", "SEASHELL", "Animals", "Calcium spiral home washed softly onto sand"),
        ("🔵", "BLUE", "🐦", "BIRD", "BLUEBIRD", "Animals", "Bright sky-colored songbird of North American orchards"),
        ("💡", "LIGHT", "🏠", "HOUSE", "LIGHTHOUSE", "Americana", "Coastal beacon guiding ships safely to harbor"),
        ("🚂", "RAIL", "🛣️", "ROAD", "RAILROAD", "Americana", "Steel track network uniting historic frontier towns"),
        ("🌽", "CORN", "🍞", "BREAD", "CORNBREAD", "Americana", "Warm golden skillet loaf baked at family suppers"),
        ("⛺", "CAMP", "🔥", "FIRE", "CAMPFIRE", "Americana", "Crackling outdoor hearth beneath clear starry skies"),
        ("🧈", "BUTTER", "🪰", "FLY", "BUTTERFLY", "Nature", "Four-winged garden pollinator dancing over clover"),
        ("❄️", "SNOW", "⚽", "BALL", "SNOWBALL", "Nature", "Packed winter orb tossed playfully in fresh powder"),
        ("🏖️", "SAND", "🏰", "CASTLE", "SANDCASTLE", "Europe & Culture", "Shoreline fortress sculpted along sunny beaches"),
        ("🗝️", "KEY", "🪵", "BOARD", "KEYBOARD", "Science", "Tactile rows of letter keys for writing"),
        ("⌛", "CLOCK", "⚙️", "WORK", "CLOCKWORK", "Europe & Culture", "Precision brass gears ticking steadily inside towers"),
        ("🍵", "TEA", "🫖", "POT", "TEAPOT", "Asia & Pacific", "Porcelain kettle brewing warm jasmine or oolong"),
        ("🌕", "MOON", "🍰", "CAKE", "MOONCAKE", "Asia & Pacific", "Golden lotus-paste pastry shared at autumn lantern festivals"),
        ("🧣", "SILK", "🐛", "WORM", "SILKWORM", "Silk Road & Oasis", "Mulberry-feeding caterpillar spinning shining threads")
    ]

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel = .intermediate,
        topic: LexiconTopicPack = .all,
        seed: UInt64 = 7505
    ) -> PictureRebusState {
        let count = difficulty == .beginner ? 3 : (difficulty == .intermediate ? 4 : 5)
        let scoped = topic == .all ? allRiddles : allRiddles.filter { $0.5.lowercased() == topic.rawValue.lowercased() }
        var pool = scoped.count >= 2 ? scoped : allRiddles
        var rng = LexiconSeedRNG(seed: seed &+ UInt64(stage) &* 521 &+ UInt64(count * 31))
        rng.shuffle(&pool)

        // Pad up to `count` from allRiddles without duplicates if scoped topic had fewer than `count`
        var chosen = Array(pool.prefix(count))
        if chosen.count < count {
            let existing = Set(chosen.map(\.4))
            var extras = allRiddles.filter { !existing.contains($0.4) }
            rng.shuffle(&extras)
            chosen.append(contentsOf: extras.prefix(count - chosen.count))
        }

        let items = chosen.enumerated().map { idx, row in
            PictureRebusItem(
                id: idx,
                leftEmoji: row.0,
                leftLabel: row.1,
                rightEmoji: row.2,
                rightLabel: row.3,
                answer: row.4,
                category: row.5,
                riddleHint: row.6
            )
        }
        var state = PictureRebusState(stage: stage, topicLabel: topic.rawValue, items: items)
        state.rebuildLetterPool(seed: seed &+ UInt64(stage) &* 97, decoyCount: difficulty == .expert ? 2 : 0)
        return state
    }

    public var currentItem: PictureRebusItem? {
        guard currentIndex >= 0, currentIndex < items.count else { return nil }
        return items[currentIndex]
    }

    public var draftWord: String {
        pickedPoolIndices.compactMap { idx in (idx >= 0 && idx < letterPool.count) ? letterPool[idx] : nil }.joined()
    }

    private mutating func rebuildLetterPool(seed: UInt64, decoyCount: Int) {
        pickedPoolIndices.removeAll()
        guard let item = currentItem else { letterPool = []; return }
        var chars = Array(item.answer).map(String.init)
        let decoys = ["X", "Q", "Z", "J", "M"]
        for i in 0..<decoyCount where i < decoys.count {
            chars.append(decoys[i])
        }
        var rng = LexiconSeedRNG(seed: seed &+ UInt64(currentIndex * 73 + 11))
        rng.shuffle(&chars)
        letterPool = chars
    }

    public mutating func togglePoolLetter(at index: Int) {
        guard !won, index >= 0, index < letterPool.count else { return }
        if let existing = pickedPoolIndices.firstIndex(of: index) {
            pickedPoolIndices.remove(at: existing)
        } else if let ansLen = currentItem?.answer.count, pickedPoolIndices.count < ansLen {
            pickedPoolIndices.append(index)
        }
        lastNotice = nil
    }

    @discardableResult
    public mutating func undoLetter() -> Bool {
        guard !pickedPoolIndices.isEmpty else { return false }
        pickedPoolIndices.removeLast()
        return true
    }

    public mutating func clearDraft() {
        pickedPoolIndices.removeAll()
        lastNotice = nil
    }

    @discardableResult
    public mutating func submitCurrent() -> Bool {
        guard !won, currentIndex >= 0, currentIndex < items.count else { return false }
        let target = items[currentIndex].answer
        if draftWord == target {
            items[currentIndex].solved = true
            let nextUnsolved = items.indices.first(where: { !items[$0].solved })
            if let nextIdx = nextUnsolved {
                currentIndex = nextIdx
                let decoys = letterPool.count > target.count ? (letterPool.count - target.count) : 0
                rebuildLetterPool(seed: UInt64(stage * 991 + nextIdx * 43), decoyCount: decoys)
                lastNotice = "Cracked '\(target)'! Next picture clue awaits."
            } else {
                won = true
                pickedPoolIndices.removeAll()
                lastNotice = "All \(items.count) Picture Clues solved!"
            }
            return true
        }
        lastNotice = "'\(draftWord)' isn't quite right — check the two picture halves!"
        return false
    }
}
