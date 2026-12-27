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

/// Clean-room public-domain offline word, clue & themed sentence bank across Nature, Science, History & Animals.
public final class CleanRoomLexicon: @unchecked Sendable {
    public static let shared = CleanRoomLexicon()

    public let entries: [LexiconClueEntry]
    public let dictionaryWords: Set<String>
    public let trie: LexiconTrie
    private let lock = NSLock()
    private var mappedCache: [String: Data] = [:]

    private init() {
        let curated: [LexiconClueEntry] = [
            // Beginner 3-5 letter words + Nature/Science/History/Animals domain bank
            LexiconClueEntry(answer: "STAR", straightClue: "Luminous sun shining across the night sky", crypticClue: "Arts arranged for celestial body (4)", category: "Science"),
            LexiconClueEntry(answer: "ARTS", straightClue: "Creative humanities such as painting and sculpture", crypticClue: "Start losing head becomes fine crafts (4)", category: "History"),
            LexiconClueEntry(answer: "TONE", straightClue: "Musical pitch or vocal timbre", crypticClue: "Note scrambled to sound right (4)", category: "History"),
            LexiconClueEntry(answer: "NOTE", straightClue: "Brief written memo or musical sound", crypticClue: "Tone shifts into a short letter (4)", category: "History"),
            LexiconClueEntry(answer: "TIME", straightClue: "Measured hours and eras across history", crypticClue: "Item spun into passing hours (4)", category: "Science"),
            LexiconClueEntry(answer: "MINT", straightClue: "Cooling garden herb or coin workshop", crypticClue: "Fresh leaf at the coin factory (4)", category: "Nature"),
            LexiconClueEntry(answer: "RAIN", straightClue: "Water droplets falling from thunderheads", crypticClue: "Iran weather turns into shower (4)", category: "Nature"),
            LexiconClueEntry(answer: "LAKE", straightClue: "Inland basin of fresh water", crypticClue: "Leak flows into calm basin (4)", category: "Nature"),
            LexiconClueEntry(answer: "PEAK", straightClue: "Alpine mountain summit", crypticClue: "Keep head swapped for mountain top (4)", category: "Nature"),
            LexiconClueEntry(answer: "PINE", straightClue: "Evergreen needle-bearing conifer", crypticClue: "Long deeply like an evergreen (4)", category: "Nature"),
            LexiconClueEntry(answer: "READ", straightClue: "Study history pages on a quiet afternoon", crypticClue: "Dare altered to study pages (4)", category: "History"),
            LexiconClueEntry(answer: "ROSE", straightClue: "Thorny fragrant garden flower", crypticClue: "Stood up like a crimson bloom (4)", category: "Nature"),
            LexiconClueEntry(answer: "GOLD", straightClue: "Dense metallic element sought by explorers", crypticClue: "Old treasure holding quiet wealth (4)", category: "Science"),
            LexiconClueEntry(answer: "LAMP", straightClue: "Warm reading light on an oak desk", crypticClue: "Palm rearranged for bedside light (4)", category: "History"),
            LexiconClueEntry(answer: "BOOK", straightClue: "Bound volume of natural history essays", crypticClue: "Reserve a printed volume (4)", category: "History"),
            LexiconClueEntry(answer: "BELL", straightClue: "Bronze tower chime rung at noon", crypticClue: "Tower instrument with clear ring (4)", category: "History"),
            LexiconClueEntry(answer: "WIND", straightClue: "Atmospheric current swaying coastal pines", crypticClue: "Turn tightly or outdoor gust (4)", category: "Nature"),
            LexiconClueEntry(answer: "WAVE", straightClue: "Rolling ocean crest or physics oscillation", crypticClue: "Greet ashore with ocean swell (4)", category: "Science"),
            LexiconClueEntry(answer: "SAND", straightClue: "Weathered quartz grains along a shoreline", crypticClue: "Smooth beach grains (4)", category: "Nature"),
            LexiconClueEntry(answer: "TREE", straightClue: "Canopy giant with rings recording rainfall", crypticClue: "Tall wooden shade giver (4)", category: "Nature"),
            LexiconClueEntry(answer: "CALM", straightClue: "Peaceful stillness before a front arrives", crypticClue: "Clam cracked for tranquil sea (4)", category: "Nature"),
            LexiconClueEntry(answer: "WARM", straightClue: "Mild temperate thermal reading", crypticClue: "Gentle arm tucked into cozy W (4)", category: "Science"),
            LexiconClueEntry(answer: "MOON", straightClue: "Rocky natural satellite driving ocean tides", crypticClue: "Noon's opposite in silver night (4)", category: "Science"),
            LexiconClueEntry(answer: "LEAF", straightClue: "Photosynthetic blade on a spring branch", crypticClue: "Flea hops onto garden foliage (4)", category: "Nature"),
            LexiconClueEntry(answer: "SONG", straightClue: "Dawn chorus melody from a thrush", crypticClue: "Tune heard at morning chorus (4)", category: "Animals"),
            LexiconClueEntry(answer: "BIRD", straightClue: "Feathered vertebrate built for flight", crypticClue: "Winged visitor atop garden perch (4)", category: "Animals"),
            LexiconClueEntry(answer: "DAWN", straightClue: "First golden light as Earth turns east", crypticClue: "Wand waved for early light (4)", category: "Nature"),
            LexiconClueEntry(answer: "EAST", straightClue: "Compass bearing of morning sunrise", crypticClue: "Seat moved to morning direction (4)", category: "Nature"),
            LexiconClueEntry(answer: "WEST", straightClue: "Compass bearing of evening sunset", crypticClue: "Stew cooked in evening quarter (4)", category: "Nature"),
            LexiconClueEntry(answer: "CAST", straightClue: "Fossil mold or troupe of stage performers", crypticClue: "Throw fishing line or theatre troupe (4)", category: "History"),
            LexiconClueEntry(answer: "CATER", straightClue: "Prepare and serve banquet meals", crypticClue: "React clumsily around banquet host (5)", category: "History"),
            LexiconClueEntry(answer: "ATONE", straightClue: "Make peaceful amends for past wrongs", crypticClue: "At one with quiet reconciliation (5)", category: "History"),
            LexiconClueEntry(answer: "SENSE", straightClue: "Sight, hearing, echolocation, or touch", crypticClue: "Judgment shared across five faculties (5)", category: "Science"),
            LexiconClueEntry(answer: "ELDER", straightClue: "Senior historian or wild Sambucus shrub", crypticClue: "Led re-formed village veteran (5)", category: "Nature"),
            LexiconClueEntry(answer: "ENTER", straightClue: "Step inside a museum archway", crypticClue: "Walk indoors or press return key (5)", category: "History"),
            LexiconClueEntry(answer: "GLASS", straightClue: "Silica-fused lens for magnifying specimens", crypticClue: "Smooth melted sand in telescope (5)", category: "Science"),
            LexiconClueEntry(answer: "LADEN", straightClue: "Heavily burdened with field equipment", crypticClue: "Elan dressed with heavy cargo (5)", category: "History"),
            LexiconClueEntry(answer: "ADORE", straightClue: "Cherish wildlife and landscapes deeply", crypticClue: "Oared smoothly toward warm affection (5)", category: "Nature"),
            LexiconClueEntry(answer: "SERVE", straightClue: "Provide civic duty or hospitality", crypticClue: "Verse arranged for noble duty (5)", category: "History"),
            LexiconClueEntry(answer: "SNEER", straightClue: "Scornful curl of the upper lip", crypticClue: "Scornful expression in debate (5)", category: "History"),

            // 7x7 Intermediate Crossword Entries (Science, History, Animals, Nature)
            LexiconClueEntry(answer: "BIOLOGY", straightClue: "Scientific study of living cells and organisms", crypticClue: "Life science mixed with logy and bio (7)", category: "Science"),
            LexiconClueEntry(answer: "GEOLOGY", straightClue: "Earth science exploring rock strata and faults", crypticClue: "Log inside ego rearranged for stone study (7)", category: "Science"),
            LexiconClueEntry(answer: "HISTORY", straightClue: "Chronicle of past civilizations and treaties", crypticClue: "Story following hi for human past (7)", category: "History"),
            LexiconClueEntry(answer: "REPTILE", straightClue: "Cold-blooded scaled creature like a tortoise", crypticClue: "Peril set inside tee for scaled animal (7)", category: "Animals"),
            LexiconClueEntry(answer: "BRIG", straightClue: "Two-masted square-rigged historic sailing ship", crypticClue: "Rib rearranged by G for sailing vessel (4)", category: "History"),
            LexiconClueEntry(answer: "LONE", straightClue: "Solitary wolf roaming an alpine ridge", crypticClue: "Noel turned around for solitary (4)", category: "Animals"),
            LexiconClueEntry(answer: "OTTO", straightClue: "Historic medieval Roman imperial name", crypticClue: "Palindromic German emperor (4)", category: "History"),
            LexiconClueEntry(answer: "BLOB", straightClue: "Amoeba-like gelatinous organism shape", crypticClue: "Gelatinous drop floating in lab dish (4)", category: "Science"),
            LexiconClueEntry(answer: "ROTI", straightClue: "Traditional flatbread baked across South Asia", crypticClue: "Riot adjusted for warm griddle bread (4)", category: "History"),
            LexiconClueEntry(answer: "INTO", straightClue: "Moving inside a limestone cavern", crypticClue: "Toward the interior of a biome (4)", category: "Nature"),
            LexiconClueEntry(answer: "OGLE", straightClue: "Stare curiously at rare museum artifacts", crypticClue: "Log rotated with E for wide gaze (4)", category: "History"),
            LexiconClueEntry(answer: "GREW", straightClue: "Sprouted upward from a wild acorn", crypticClue: "Expanded over seasons in rich soil (4)", category: "Nature"),
            LexiconClueEntry(answer: "YENS", straightClue: "Strong natural curiosity or cravings", crypticClue: "Longings from northern tundra (4)", category: "Nature"),
            LexiconClueEntry(answer: "OGRE", straightClue: "Mythological giant of ancient folklore", crypticClue: "Gore rewritten for storybook beast (4)", category: "History"),
            LexiconClueEntry(answer: "GLEN", straightClue: "Narrow quiet mountain valley with ferns", crypticClue: "Highland hollow beside babbling brook (4)", category: "Nature"),
            LexiconClueEntry(answer: "YEWS", straightClue: "Long-lived ancient evergreen churchyard trees", crypticClue: "Sturdy bow-making evergreens (4)", category: "Nature"),
            LexiconClueEntry(answer: "HUSH", straightClue: "Whisper-quiet stillness in a nocturnal forest", crypticClue: "Gentle call for silence near owl nests (4)", category: "Nature"),
            LexiconClueEntry(answer: "ANTI", straightClue: "Opposite particle or opposing prefix in physics", crypticClue: "Counter-prefix against matter (4)", category: "Science"),
            LexiconClueEntry(answer: "IDES", straightClue: "Roman calendar date marking mid-March", crypticClue: "Side turned inside Roman calendar (4)", category: "History"),
            LexiconClueEntry(answer: "HAIR", straightClue: "Mammalian keratin filaments for warmth", crypticClue: "Coarse coat insulating tundra mammals (4)", category: "Animals"),
            LexiconClueEntry(answer: "UNDE", straightClue: "Wavy heraldic shield border pattern", crypticClue: "Rippled medieval crest contour (4)", category: "History"),
            LexiconClueEntry(answer: "STEP", straightClue: "Terraced plateau or footprint in sandstone", crypticClue: "Pets backwards across canyon trail (4)", category: "Nature"),
            LexiconClueEntry(answer: "ODOR", straightClue: "Scent trail tracked swiftly by bloodhounds", crypticClue: "Door reshaped for lingering forest scent (4)", category: "Animals"),
            LexiconClueEntry(answer: "REAR", straightClue: "Nurture young cubs or hind quarters", crypticClue: "Raise wildlife offspring safely (4)", category: "Animals"),
            LexiconClueEntry(answer: "YAMS", straightClue: "Starchy climbing vine tubers", crypticClue: "Mays rearranged for edible roots (4)", category: "Nature"),
            LexiconClueEntry(answer: "IDEA", straightClue: "Scientific hypothesis sparked by observation", crypticClue: "Aide transformed into flash of insight (4)", category: "Science"),
            LexiconClueEntry(answer: "LOAM", straightClue: "Fertile dark topsoil blending sand, silt, and clay", crypticClue: "Rich garden soil sustaining earthworms (4)", category: "Nature"),
            LexiconClueEntry(answer: "ERRS", straightClue: "Deviates slightly in manual lab measurements", crypticClue: "Slips slightly during star calculations (4)", category: "Science"),

            // 9x9 Expert Crossword Entries (Science, Animals, History, Nature)
            LexiconClueEntry(answer: "BASS", straightClue: "Freshwater fish inhabiting clear rocky lakes", crypticClue: "Deep-toned reef and lake swimmer (4)", category: "Animals"),
            LexiconClueEntry(answer: "ATOP", straightClue: "Perched high on an alpine granite crag", crypticClue: "Resting right upon the summit plateau (4)", category: "Nature"),
            LexiconClueEntry(answer: "ROAR", straightClue: "Low-frequency territorial call of African lions", crypticClue: "Savanna thunder heard miles away (4)", category: "Animals"),
            LexiconClueEntry(answer: "BARE", straightClue: "Exposed bedrock scrubbed by ancient glaciers", crypticClue: "Bear rearranged atop barren granite (4)", category: "Nature"),
            LexiconClueEntry(answer: "ATOM", straightClue: "Fundamental unit composed of protons, neutrons & electrons", crypticClue: "Moat restructured into tiny matter core (4)", category: "Science"),
            LexiconClueEntry(answer: "SOAP", straightClue: "Surfactant created from natural fats and alkali", crypticClue: "Lab-made cleanser lowering water tension (4)", category: "Science"),
            LexiconClueEntry(answer: "EMPIRE", straightClue: "Vast historical civilization spanning continents", crypticClue: "Prime E reorganized into ancient realm (6)", category: "History"),
            LexiconClueEntry(answer: "SPRING", straightClue: "Vernal season of migration and natural aquifers", crypticClue: "Season when hibernating mammals awaken (6)", category: "Nature"),
            LexiconClueEntry(answer: "NUT", straightClue: "Hard-shelled seed stored by red squirrels", crypticClue: "Acorn or walnut buried for winter (3)", category: "Nature"),
            LexiconClueEntry(answer: "RUN", straightClue: "Salmon migration upstream to mountain spawning beds", crypticClue: "Rapid sprint or spawning journey (3)", category: "Animals"),
            LexiconClueEntry(answer: "GNAWER", straightClue: "Rodent like a beaver or porcupine with chiseling incisors", crypticClue: "Wood-chewing mammal felling river aspens (6)", category: "Animals"),
            LexiconClueEntry(answer: "ETALON", straightClue: "Precision parallel-plate optical cavity in spectroscopy", crypticClue: "A lone T arranged into laser optics plate (6)", category: "Science"),
            LexiconClueEntry(answer: "LANE", straightClue: "Narrow hedged country road between wild meadows", crypticClue: "Lean shifted into country path (4)", category: "Nature"),
            LexiconClueEntry(answer: "ODDS", straightClue: "Statistical probability ratio in Mendelian genetics", crypticClue: "Unlikely balance weighed in science data (4)", category: "Science"),
            LexiconClueEntry(answer: "NEST", straightClue: "Woven twig cradle built high by ospreys", crypticClue: "Sent back cleanly for bird habitat (4)", category: "Animals"),
            LexiconClueEntry(answer: "WADE", straightClue: "Step carefully through shallow tidal flats", crypticClue: "Forage beside herons in marshland (4)", category: "Animals"),
            LexiconClueEntry(answer: "ENDS", straightClue: "Distal tips of volcanic island chains", crypticClue: "Send scrambled to outer frontiers (4)", category: "Nature"),
            LexiconClueEntry(answer: "REST", straightClue: "State of zero net force in classical mechanics", crypticClue: "Quiet equilibrium or alpine pause (4)", category: "Science"),

            // Rich multi-domain vocabulary for Hunts, Ladders, Wheels, EchoWord (4, 5, 6 letter)
            LexiconClueEntry(answer: "ORBIT", straightClue: "Curved gravitational trajectory around a star", crypticClue: "Loop traced by planets around suns (5)", category: "Science"),
            LexiconClueEntry(answer: "PRISM", straightClue: "Triangular glass wedge refracting sunlight into rainbows", crypticClue: "Spectral crystal splitting white beams (5)", category: "Science"),
            LexiconClueEntry(answer: "OTTER", straightClue: "Playful aquatic mammal cracking shells with stones", crypticClue: "River swimmer resting among kelp (5)", category: "Animals"),
            LexiconClueEntry(answer: "EAGLE", straightClue: "Soaring raptor scanning canyon thermals", crypticClue: "Keen-eyed sovereign bird of peaks (5)", category: "Animals"),
            LexiconClueEntry(answer: "WHALE", straightClue: "Deep-diving marine cetacean singing across oceans", crypticClue: "Ocean giant navigating magnetic poles (5)", category: "Animals"),
            LexiconClueEntry(answer: "CROWN", straightClue: "Ceremonial royal diadem in medieval archives", crypticClue: "Monarch emblem forged in gold (5)", category: "History"),
            LexiconClueEntry(answer: "RELIC", straightClue: "Preserved artifact uncovered at an ancient dig", crypticClue: "Ancient survival clue beneath stone (5)", category: "History"),
            LexiconClueEntry(answer: "STONE", straightClue: "Mineral rock shaped by erosion or masons", crypticClue: "Tones hardened into granite (5)", category: "Nature"),
            LexiconClueEntry(answer: "HEART", straightClue: "Muscular pump circulating oxygenated blood", crypticClue: "Earth reorganized at center of life (5)", category: "Science"),
            LexiconClueEntry(answer: "FOSSIL", straightClue: "Mineralized imprint of prehistoric ferns or trilobites", crypticClue: "Stone archive of extinct species (6)", category: "Science"),
            LexiconClueEntry(answer: "GALAXY", straightClue: "Spinning island of billions of stars and nebulae", crypticClue: "Cosmic spiral far beyond our moon (6)", category: "Science"),
            LexiconClueEntry(answer: "CASTLE", straightClue: "Fortified stone keep guarding an ancient pass", crypticClue: "Medieval fortress with stone ramparts (6)", category: "History"),
            LexiconClueEntry(answer: "FALCON", straightClue: "Swift bird of prey capable of high-speed stoops", crypticClue: "Winged hunter perched on basalt cliffs (6)", category: "Animals"),
            LexiconClueEntry(answer: "FOREST", straightClue: "Dense woodland biome cycling carbon and rain", crypticClue: "Fosters R within shady evergreens (6)", category: "Nature"),
            LexiconClueEntry(answer: "QUARTZ", straightClue: "Hexagonal crystalline silicon dioxide mineral", crypticClue: "Resonant watch mineral in granite (6)", category: "Science"),
            LexiconClueEntry(answer: "CANOPY", straightClue: "Sunlit uppermost leafy layer of a rainforest", crypticClue: "High tree roof sheltering macaws (6)", category: "Nature"),

            // Americana & Everyday North American Favorites (4, 5, 6 letters)
            LexiconClueEntry(answer: "JAZZ", straightClue: "Syncopated brass and piano music born in New Orleans", crypticClue: "Lively improvisation from Louisiana clubs (4)", category: "Americana"),
            LexiconClueEntry(answer: "BARN", straightClue: "Red timber homestead building storing hay bales", crypticClue: "Farm shelter painted classic crimson (4)", category: "Americana"),
            LexiconClueEntry(answer: "CORN", straightClue: "Golden summer maize harvested across the Midwest", crypticClue: "Prairie crop served warm with butter (4)", category: "Americana"),
            LexiconClueEntry(answer: "RAIL", straightClue: "Steel transcontinental track linking frontier towns", crypticClue: "Iron track crossing the plains (4)", category: "Americana"),
            LexiconClueEntry(answer: "QUILT", straightClue: "Hand-stitched patchwork heirloom blanket", crypticClue: "Until Q rewoven into warm patchwork (5)", category: "Americana"),
            LexiconClueEntry(answer: "MAPLE", straightClue: "Sugar-sap deciduous tree glowing crimson in October", crypticClue: "Ample rearrangement yielding sweet syrup tree (5)", category: "Americana"),
            LexiconClueEntry(answer: "DINER", straightClue: "Chrome-trimmed roadside eatery serving apple pie", crypticClue: "Classic booth cafe with bottomless coffee (5)", category: "Americana"),
            LexiconClueEntry(answer: "CABIN", straightClue: "Cozy cedar log retreat nestled beside a mountain lake", crypticClue: "Frontier log home among tall pines (5)", category: "Americana"),
            LexiconClueEntry(answer: "TRAIL", straightClue: "Marked scenic footpath winding across national parks", crypticClue: "Trial altered into mountain hiking path (5)", category: "Americana"),
            LexiconClueEntry(answer: "RODEO", straightClue: "Western arena showcase of horsemanship and lassos", crypticClue: "Outlawed order spun for ranch contest (5)", category: "Americana"),
            LexiconClueEntry(answer: "CANYON", straightClue: "Deep red-rock gorge carved slowly by rivers", crypticClue: "Steep western gorge glowing at sunset (6)", category: "Americana"),
            LexiconClueEntry(answer: "HARBOR", straightClue: "Sheltered Atlantic port lined with lighthouses", crypticClue: "New England boat haven along rocky coast (6)", category: "Americana"),
            LexiconClueEntry(answer: "PRAIRIE", straightClue: "Rolling tallgrass plain stretching under wide skies", crypticClue: "Vast flat grassland of buffalo and meadowlarks (7)", category: "Americana"),

            // European Classics, Culture, Music & Travel Favorites (4, 5, 6 letters)
            LexiconClueEntry(answer: "CAFE", straightClue: "Sidewalk terrace table pouring morning espresso", crypticClue: "Face turned toward sunlit coffee corner (4)", category: "Europe & Culture"),
            LexiconClueEntry(answer: "ARCH", straightClue: "Vaulted Roman stone span framing a courtyard", crypticClue: "Curved bridge support seen across Europe (4)", category: "Europe & Culture"),
            LexiconClueEntry(answer: "LUTE", straightClue: "Pear-shaped Renaissance plucked string instrument", crypticClue: "Minstrel strings tuned softly at court (4)", category: "Europe & Culture"),
            LexiconClueEntry(answer: "OPERA", straightClue: "Orchestral stage drama sung in Milan and Vienna", crypticClue: "Pare O back for grand singing theatre (5)", category: "Europe & Culture"),
            LexiconClueEntry(answer: "WALTZ", straightClue: "Graceful three-beat ballroom dance from Vienna", crypticClue: "Classic 3/4 ballroom glide (5)", category: "Europe & Culture"),
            LexiconClueEntry(answer: "PLAZA", straightClue: "Cobblestone town square framed by fountains", crypticClue: "Sunny European gathering square (5)", category: "Europe & Culture"),
            LexiconClueEntry(answer: "CANAL", straightClue: "Scenic barge waterway winding through Amsterdam", crypticClue: "Venetian boat avenue carved in stone (5)", category: "Europe & Culture"),
            LexiconClueEntry(answer: "ABBEY", straightClue: "Historic stone cloister famed for choral vespers", crypticClue: "Quiet arched monastery library (5)", category: "Europe & Culture"),
            LexiconClueEntry(answer: "FJORD", straightClue: "Steep-cliffed glacial sea inlet of Norway", crypticClue: "Deep Nordic blue coastal inlet (5)", category: "Europe & Culture"),
            LexiconClueEntry(answer: "ALPINE", straightClue: "High snowy European mountain range or meadow", crypticClue: "Painful El slipped around Swiss peaks (6)", category: "Europe & Culture"),
            LexiconClueEntry(answer: "BISTRO", straightClue: "Intimate neighborhood Paris dining room", crypticClue: "Cozy corner tavern serving warm bread (6)", category: "Europe & Culture"),
            LexiconClueEntry(answer: "VIOLIN", straightClue: "Crafted spruce-and-maple quartet instrument", crypticClue: "Classical four-stringed concert lead (6)", category: "Europe & Culture"),
            LexiconClueEntry(answer: "SONATA", straightClue: "Classical solo chamber piece in three movements", crypticClue: "Keyboard and strings concert composition (6)", category: "Europe & Culture"),

            // Asia & Pacific Favorites (4, 5, 6, 7 letters)
            LexiconClueEntry(answer: "SILK", straightClue: "Lustrous natural fiber woven along eastern looms", crypticClue: "Fine spun shimmer worn at court (4)", category: "Asia & Pacific"),
            LexiconClueEntry(answer: "JADE", straightClue: "Cool green gemstone carved into ancestral pendants", crypticClue: "Precious green river carving stone (4)", category: "Asia & Pacific"),
            LexiconClueEntry(answer: "RICE", straightClue: "Steamed paddy grain stapled across Asian kitchens", crypticClue: "Terraced hillside grain harvest (4)", category: "Asia & Pacific"),
            LexiconClueEntry(answer: "CHAI", straightClue: "Fragrant spiced milk tea simmered with cardamom", crypticClue: "Warm spiced saucer pour in India (4)", category: "Asia & Pacific"),
            LexiconClueEntry(answer: "LOTUS", straightClue: "Sacred floating blossom opening above quiet ponds", crypticClue: "Lost U settles atop calm pond bloom (5)", category: "Asia & Pacific"),
            LexiconClueEntry(answer: "KYOTO", straightClue: "Historic Japanese imperial capital of wooden shrines", crypticClue: "Old temple city framed by maples (5)", category: "Asia & Pacific"),
            LexiconClueEntry(answer: "CORAL", straightClue: "Living limestone reef thriving in warm Pacific lagoons", crypticClue: "Carol shifted into ocean reef builder (5)", category: "Asia & Pacific"),
            LexiconClueEntry(answer: "BAMBOO", straightClue: "Fast-growing hollow grass swaying in Asian groves", crypticClue: "Giant panda staple bending in breeze (6)", category: "Asia & Pacific"),
            LexiconClueEntry(answer: "TEMPLE", straightClue: "Carved stone sanctuary crowned with bell eaves", crypticClue: "Let me P arrange a peaceful shrine (6)", category: "Asia & Pacific"),
            LexiconClueEntry(answer: "PAGODA", straightClue: "Tiered timber spire overlooking terraced valleys", crypticClue: "Multi-eaved hillside tower (6)", category: "Asia & Pacific"),
            LexiconClueEntry(answer: "KIMONO", straightClue: "Long belted silk robe painted with crane motifs", crypticClue: "Moon KI woven into traditional robe (6)", category: "Asia & Pacific"),
            LexiconClueEntry(answer: "MONSOON", straightClue: "Seasonal ocean wind bringing nourishing tropical rains", crypticClue: "Summer rainstorm sweeping coastal bays (7)", category: "Asia & Pacific"),

            // Africa & Safari Favorites (4, 5, 6, 7 letters)
            LexiconClueEntry(answer: "NILE", straightClue: "Northward-flowing river ribbon watering Egypt", crypticClue: "Line bent northward through the desert (4)", category: "Africa & Safari"),
            LexiconClueEntry(answer: "LION", straightClue: "Golden-maned big cat resting beneath thorny trees", crypticClue: "Loin rearranged into savanna monarch (4)", category: "Africa & Safari"),
            LexiconClueEntry(answer: "DRUM", straightClue: "Resonant wooden percussion echoing village gatherings", crypticClue: "Rhythm instrument carved from hardwood (4)", category: "Africa & Safari"),
            LexiconClueEntry(answer: "OASIS", straightClue: "Spring-fed date palm grove ringed by golden sand", crypticClue: "Green water refuge amidst Sahara dunes (5)", category: "Africa & Safari"),
            LexiconClueEntry(answer: "ZEBRA", straightClue: "Striped savanna equine grazing in close herds", crypticClue: "Bare Z pattern trotting across plains (5)", category: "Africa & Safari"),
            LexiconClueEntry(answer: "DELTA", straightClue: "Fan-shaped wetland channels meeting the sea", crypticClue: "Later altered without R for river mouth (5)", category: "Africa & Safari"),
            LexiconClueEntry(answer: "RHINO", straightClue: "Armored horned herbivore roaming grassland reserves", crypticClue: "Heavy grassland grazer with horn (5)", category: "Africa & Safari"),
            LexiconClueEntry(answer: "IVORY", straightClue: "Warm cream carving hue named for tusk tones", crypticClue: "Piano-key cream shade (5)", category: "Africa & Safari"),
            LexiconClueEntry(answer: "SAFARI", straightClue: "Guided wildlife expedition across open reserves", crypticClue: "Far Asia minus A becomes trail watch (6)", category: "Africa & Safari"),
            LexiconClueEntry(answer: "BAOBAB", straightClue: "Massive bottle-trunked ancient tree of savanna plains", crypticClue: "Upside-down-looking African tree giant (6)", category: "Africa & Safari"),
            LexiconClueEntry(answer: "ACACIA", straightClue: "Flat-topped umbrella tree shading grazing herds", crypticClue: "Umbrella canopy over savanna trails (6)", category: "Africa & Safari"),
            LexiconClueEntry(answer: "SAHARA", straightClue: "Vast sun-washed erg and stone plateau of North Africa", crypticClue: "A rash A shifts into great desert (6)", category: "Africa & Safari"),
            LexiconClueEntry(answer: "SAVANNA", straightClue: "Sunlit golden grassland dotted with umbrella trees", crypticClue: "Open tropical plain with seasonal rains (7)", category: "Africa & Safari"),

            // Latin America Favorites (4, 5, 6 letters)
            LexiconClueEntry(answer: "INCA", straightClue: "Master dry-stone builders of high Machu Picchu", crypticClue: "Cain shifts back to Andean civilization (4)", category: "Latin America"),
            LexiconClueEntry(answer: "MAYA", straightClue: "Ancient astronomers of forested limestone pyramids", crypticClue: "Star-charting Yucatán builders (4)", category: "Latin America"),
            LexiconClueEntry(answer: "ANDES", straightClue: "Longest continental mountain spine along western South America", crypticClue: "Danes shifted onto South American peaks (5)", category: "Latin America"),
            LexiconClueEntry(answer: "LLAMA", straightClue: "Woolly sure-footed pack animal of mountain passes", crypticClue: "Double-L grazer of high Peru (5)", category: "Latin America"),
            LexiconClueEntry(answer: "SALSA", straightClue: "Zesty tomato sauce or lively brass Caribbean dance", crypticClue: "Brass rhythm or garden dip (5)", category: "Latin America"),
            LexiconClueEntry(answer: "SAMBA", straightClue: "Upbeat Afro-Brazilian carnival street rhythm", crypticClue: "Rio festival drumbeat (5)", category: "Latin America"),
            LexiconClueEntry(answer: "TANGO", straightClue: "Dramatic partnered ballroom dance born in Buenos Aires", crypticClue: "Coat G on tan turns into Argentine dance (5)", category: "Latin America"),
            LexiconClueEntry(answer: "CACAO", straightClue: "Tropical orchard pod yielding pure dark chocolate", crypticClue: "Rainforest bean brewed into chocolate (5)", category: "Latin America"),
            LexiconClueEntry(answer: "GUAVA", straightClue: "Fragrant rose-fleshed tropical orchard fruit", crypticClue: "Sweet tropical juice nectar fruit (5)", category: "Latin America"),
            LexiconClueEntry(answer: "MAIZE", straightClue: "Multi-colored ancestral corn domesticated in Mesoamerica", crypticClue: "Ancient multicolored corn ears (5)", category: "Latin America"),
            LexiconClueEntry(answer: "FIESTA", straightClue: "Joyful lantern-lit town celebration with music", crypticClue: "Is fate spun into plaza festival (6)", category: "Latin America"),
            LexiconClueEntry(answer: "CONDOR", straightClue: "Giant black-and-white vulture riding Andean thermals", crypticClue: "No cord stops massive peak glider (6)", category: "Latin America"),
            LexiconClueEntry(answer: "AMAZON", straightClue: "Earth's largest tropical river basin and rainforest", crypticClue: "Deep green basin of winding waters (6)", category: "Latin America"),

            // Silk Road & Oasis Favorites (4, 5, 6, 7 letters)
            LexiconClueEntry(answer: "DUNE", straightClue: "Wind-sculpted crescent crest of golden sand", crypticClue: "Shifting golden desert hill (4)", category: "Silk Road & Oasis"),
            LexiconClueEntry(answer: "DATE", straightClue: "Honey-sweet palm fruit packed by caravan travelers", crypticClue: "Oasis palm harvest or calendar mark (4)", category: "Silk Road & Oasis"),
            LexiconClueEntry(answer: "SPICE", straightClue: "Cinnamon, cardamom, or pepper traded across continents", crypticClue: "Fragrant seasoning from ancient markets (5)", category: "Silk Road & Oasis"),
            LexiconClueEntry(answer: "AMBER", straightClue: "Warm golden fossilized resin beads on merchant scales", crypticClue: "Beam R polished into honey gem (5)", category: "Silk Road & Oasis"),
            LexiconClueEntry(answer: "CEDAR", straightClue: "Aromatic Levantine highland timber of ancient fleets", crypticClue: "Raced around fragrant mountain pine (5)", category: "Silk Road & Oasis"),
            LexiconClueEntry(answer: "CAMEL", straightClue: "Resilient desert pack traveler built for sandy crossings", crypticClue: "Calm E crossing arid dunes (5)", category: "Silk Road & Oasis"),
            LexiconClueEntry(answer: "MYRRH", straightClue: "Aromatic desert tree resin prized in ancient apothecaries", crypticClue: "Fragrant resin packed beside frankincense (5)", category: "Silk Road & Oasis"),
            LexiconClueEntry(answer: "BAZAAR", straightClue: "Vaulted merchant arcade filled with carpets and copper", crypticClue: "Covered lantern market alley (6)", category: "Silk Road & Oasis"),
            LexiconClueEntry(answer: "MOSAIC", straightClue: "Geometric courtyard pattern inlaid with glazed tiles", crypticClue: "Tiled wall art shimmering in courtyards (6)", category: "Silk Road & Oasis"),
            LexiconClueEntry(answer: "DESERT", straightClue: "Sun-baked arid expanse cooled by starlit nights", crypticClue: "Treed S flipped into dry dunes (6)", category: "Silk Road & Oasis"),
            LexiconClueEntry(answer: "CARAVAN", straightClue: "Long merchant convoy crossing mountain passes together", crypticClue: "Traders uniting across desert trails (7)", category: "Silk Road & Oasis"),
            LexiconClueEntry(answer: "SAFFRON", straightClue: "Crimson crocus threads dyeing rice golden", crypticClue: "Precious red threads seasoning pilaf (7)", category: "Silk Road & Oasis"),
        ]

        let extraWords = [
            "ACE","ACT","ADD","AGE","AID","AIM","AIR","AND","ANT","ANY","APT","ARC","ARE","ARK","ARM","ART","ASH","ASK","ATE","ALE","APE","AWE",
            "BAD","BAG","BAN","BAR","BAT","BAY","BED","BEE","BEG","BET","BID","BIG","BIN","BIT","BOW","BOX","BOY","BUD","BUG","BUS","BUT","BUY",
            "CAB","CAN","CAP","CAR","CAT","COB","COD","COG","COP","COT","COW","CRY","CUB","CUP","CUT","CAY",
            "DAB","DAM","DAY","DEN","DEW","DID","DIE","DIG","DIM","DIP","DOE","DOG","DON","DOT","DRY","DUE","DUG","DYE",
            "EAR","EAT","EBB","EEL","EGG","ELF","ELK","ELM","END","ERA","EVE","EYE","EMU","FOG","FOX","FRY","FUN","FUR","GAS","GEM","ICE","ION","KOI","LAW","LIE","LIP","LOG","MAP","MUD","NAP","NAY","NIL","NOT","OAK","OAT","OIL","ORB","ORE","OWL","PAN","PAW","PEA","PEN","PIE","PIN","PIT","POT","RAG","RAN","RAT","RAY","RED","ROB","ROD","ROW","SAT","SEA","SIP","SIT","SKY","SON","SUN","TAN","TEA","TEN","TIN","TOE","TON","TOP","TOY","TUB","VAN","VAT","WAR","WET","WIN","WIT","YON",
            "COLD","CORD","WORD","WARD","WORM","FORM","FOAM","ROAM","ROAD","LOAD","LEAD","LEND","LAND","HAND","BAND","BOND","POND","FONT","FOOT","FORT","BOAT","COAT","BEAT","HEAT","HEAD","BARD","HARD","CARD","BONE","CONE","SAID","SAIL","MAIL","TAIL","TALL","TELL","WELL","WALL","WALK","TALK","TALE","PALE","LINE","FINE","FIND","MIND","WING","RING","KING","SING",
            "BORE","ROBE","DOOR","GOOD","BOAR","SOAR","OARS","OATS","SILT","SLIT","LIST","STIR","TILE","TILT","TIRE","RITE","SITE","LIVE","LIVES","LIVER","SLIVER","VEIL","VILE","LOIN","OIL","OILS","SOIL","SILO","NOEL","OVEN","SOLO","OLIVE","NOVEL","SOLVE","LOOSE","NOISE","VOLE","VIOL","ANON","SNOT","STAN","SLATE","LATER","STONE","SHORE","ROAST","HERBS","PIER","PALM","GONG","ISLE","COVE",
            "QUIET","LIGHT","BREAD","CHAIR","TABLE","CLOUD","RIVER","PLANT","MUSIC","OCEAN","BRUSH","PAINT","SMILE","APPLE","GRAPE","PEACH","BERRY","CRISP","FRESH","SWEET","CLEAN","CLEAR","GREEN","BROWN","WHITE","BLACK","SHARP","ROUND","SOUND","FOUND","GRACE","TRACE","PEACE","SPACE","PLACE","FRAME","FLAME","BRAVE","CRANE","TRAIN","BRAIN","CHAIN","PLAIN","GRAIN","SPARK","CHARM","DREAM","STEAM",
            "GARDEN","HARBOR","SILVER","BRIDGE","MEADOW","LANTERN","COMPASS","HORIZON","ORCHARD","FEATHER","VOLCANO","GLACIER","HABITAT","KINGDOM","MONARCH","PLANETS","HISTORY","SCIENCE","ANIMALS","NATURAL","MAMMALS","SPECIES","NEUTRON","MINERAL","CRYSTAL","ECLIPSE","WEATHER","CLIMATE",
            "JAZZ","BARN","CORN","RAIL","CAFE","LUTE","QUILT","MAPLE","DINER","CABIN","TRAIL","RODEO","OPERA","WALTZ","PLAZA","CANAL","ABBEY","FJORD","CANYON","PRAIRIE","ALPINE","BISTRO","VIOLIN","SONATA","MAPLES",
            "SILK","JADE","RICE","CHAI","LOTUS","KYOTO","CORAL","BAMBOO","TEMPLE","PAGODA","KIMONO","MONSOON","NILE","LION","DRUM","OASIS","ZEBRA","DELTA","RHINO","IVORY","SAFARI","BAOBAB","ACACIA","SAHARA","SAVANNA",
            "INCA","MAYA","ANDES","LLAMA","SALSA","SAMBA","TANGO","CACAO","GUAVA","MAIZE","FIESTA","CONDOR","AMAZON","DUNE","DATE","SPICE","AMBER","CEDAR","CAMEL","MYRRH","BAZAAR","MOSAIC","DESERT","CARAVAN","SAFFRON",
            "SUNFLOWER","RAINBOW","STARFISH","FIREFLY","HONEYBEE","WATERFALL","PINECONE","MOONLIGHT","BOOKWORM","SEASHELL","BLUEBIRD","LIGHTHOUSE","RAILROAD","CORNBREAD","CAMPFIRE","BUTTERFLY","DRAGONFLY","SNOWBALL","SANDCASTLE","KEYBOARD","CLOCKWORK","TEAPOT","MOONCAKE","SILKWORM",
            "FLUTE","THRONE","BRIGHT","YARN","VINE","CREEK","RANCH","BRANCH","SHELL","HOWL","SNAIL","TRUCK","WHEEL","THREAD","LARK"
        ]

        self.entries = curated
        var set = Set(curated.map(\.answer))
        for w in extraWords { set.insert(w.uppercased()) }
        self.dictionaryWords = set
        self.trie = LexiconTrie(words: Array(set))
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

    /// Rich themed sentences for Hidden Passage Scan & Quote Acrostic across Nature, Science, History & Animals.
    public func themedPassages(topic: LexiconTopicPack, difficulty: LexiconDifficultyLevel) -> [(topic: String, text: String, targets: [String])] {
        let nature = [
            ("Nature", "Beneath old cedar pines, warm rain feeds the quiet mountain meadow while clear streams wind past limestone peaks.", ["OLD", "PINE", "RAIN", "WIND", "PEAK"]),
            ("Nature", "Early morning frost melts across coastal dunes as gentle ocean tides carve calm pools beside mossy rocks.", ["FROST", "DUNE", "TIDE", "CALM", "MOSS"])
        ]
        let science = [
            ("Science", "Inside each crystal prism, white solar light refracts through dense glass while planets trace elliptic orbits around stars.", ["PRISM", "SOLAR", "GLASS", "ORBIT", "STAR"]),
            ("Science", "Curious scholars measure atomic mass, heat waves, and magnetic fields beneath silver observatory domes at dawn.", ["ATOM", "MASS", "WAVE", "DOME", "DAWN"])
        ]
        let history = [
            ("History", "Roman stone arches guarded ancient trade roads while bronze bells rang over busy harbor markets and library scrolls.", ["ARCH", "ROAD", "BELL", "HARBOR", "SCROLL"]),
            ("History", "Medieval chroniclers lit brass lamps inside quiet abbeys to record treaties, sailing voyages, and royal crowns.", ["LAMP", "TREATY", "CROWN", "SAIL", "BOOK"])
        ]
        let animals = [
            ("Animals", "Playful river otters glide past heron nests while gray whales dive deep beneath cold northern waves at dusk.", ["OTTER", "NEST", "WHALE", "WAVE", "DUSK"]),
            ("Animals", "Swift canyon falcons soar above grazing bison herds as timber wolves prowl quietly along pine ridges.", ["FALCON", "BISON", "WOLF", "PINE", "RIDGE"])
        ]
        let americana = [
            ("Americana", "Autumn maples glow beside a cedar cabin where stitched quilts warm tired hikers resting along the desert canyon trail.", ["MAPLE", "CABIN", "QUILT", "CANYON", "TRAIL"]),
            ("Americana", "Evening jazz drifted from the harbor diner while steel rails carried passengers across vast golden prairie towns.", ["JAZZ", "HARBOR", "DINER", "RAIL", "PRAIRIE"])
        ]
        let europe = [
            ("Europe & Culture", "String violins echoed softly across the cobbled plaza while canal barges glided past an ancient stone abbey and bistro.", ["VIOLIN", "PLAZA", "CANAL", "ABBEY", "BISTRO"]),
            ("Europe & Culture", "Snowy alpine peaks towered over deep blue fjords as evening travelers gathered inside Vienna halls for waltzes and opera.", ["ALPINE", "FJORD", "WALTZ", "OPERA", "ARCH"])
        ]
        let asiaPacific = [
            ("Asia & Pacific", "Quiet lotus ponds mirror wooden temple eaves while warm jade tea steeps beneath slender bamboo groves in Kyoto.", ["LOTUS", "TEMPLE", "JADE", "BAMBOO", "KYOTO"]),
            ("Asia & Pacific", "Lush monsoon rains water hillside rice paddies before glowing coral lagoons frame every silk harbor.", ["MONSOON", "RICE", "CORAL", "SILK", "HARBOR"])
        ]
        let africa = [
            ("Africa & Safari", "Herds of striped zebra gather near a shady acacia oasis while steady village drums echo down the Nile delta.", ["ZEBRA", "ACACIA", "OASIS", "DRUM", "NILE"]),
            ("Africa & Safari", "Morning safari guides track proud savanna lions past ancient baobab trunks beneath wide Sahara skies.", ["SAFARI", "SAVANNA", "LION", "BAOBAB", "SAHARA"])
        ]
        let latinAmerica = [
            ("Latin America", "Graceful condors soar over wooly llamas along high Andes ridges above forested Amazon valleys.", ["CONDOR", "LLAMA", "ANDES", "AMAZON", "MAIZE"]),
            ("Latin America", "Bright street fiesta lanterns glow with lively samba drums as cacao beans roast across warm plaza stalls.", ["FIESTA", "SAMBA", "CACAO", "PLAZA", "SALSA"])
        ]
        let silkRoad = [
            ("Silk Road & Oasis", "Merchant camels cross crescent golden dunes carrying saffron, cedar chest spices, and warm amber into vaulted bazaars.", ["CAMEL", "DUNE", "SAFFRON", "CEDAR", "BAZAAR"]),
            ("Silk Road & Oasis", "Starlit desert caravans unpack glazed mosaic lanterns and sweet palm dates beside quiet oasis springs.", ["DESERT", "CARAVAN", "MOSAIC", "DATE", "SPICE"])
        ]
        let pool: [(String, String, [String])] = {
            switch topic {
            case .nature: return nature
            case .science: return science
            case .history: return history
            case .animals: return animals
            case .americana: return americana
            case .europe: return europe
            case .asiaPacific: return asiaPacific
            case .africa: return africa
            case .latinAmerica: return latinAmerica
            case .silkRoad: return silkRoad
            case .all: return nature + science + history + animals + americana + europe + asiaPacific + africa + latinAmerica + silkRoad
            }
        }()
        let limit = difficulty == .beginner ? 3 : (difficulty == .intermediate ? 4 : 5)
        return pool.map { ($0.0, $0.1, Array($0.2.prefix(limit))) }
    }

    /// Memory-safe cache eviction hook for low-memory pressure notifications.
    public func purgeTransientCaches() {
        lock.lock()
        mappedCache.removeAll()
        lock.unlock()
    }
}
