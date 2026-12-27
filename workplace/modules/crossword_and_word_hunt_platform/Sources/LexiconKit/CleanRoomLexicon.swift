import Foundation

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

/// Clean-room public-domain offline word & clue bank (zero trademarked brand strings).
public final class CleanRoomLexicon: @unchecked Sendable {
    public static let shared = CleanRoomLexicon()

    public let entries: [LexiconClueEntry]
    public let dictionaryWords: Set<String>
    public let fiveLetterTargets: [String]
    public let fourLetterLadderWords: [String]
    public let trie: LexiconTrie
    private let lock = NSLock()
    private var mappedCache: [String: Data] = [:]

    private init() {
        let curated: [LexiconClueEntry] = [
            LexiconClueEntry(answer: "STAR", straightClue: "Luminous sun in the night sky", crypticClue: "Arts arranged for celestial body (4)", category: "Astronomy"),
            LexiconClueEntry(answer: "ARTS", straightClue: "Creative humanities such as painting", crypticClue: "Start losing head becomes fine crafts (4)", category: "Culture"),
            LexiconClueEntry(answer: "TONE", straightClue: "Musical pitch or vocal timbre", crypticClue: "Note scrambled to sound right (4)", category: "Music"),
            LexiconClueEntry(answer: "NOTE", straightClue: "Brief written memo or sound", crypticClue: "Tone shifts into a short letter (4)", category: "Music"),
            LexiconClueEntry(answer: "TIME", straightClue: "Measured hours and minutes", crypticClue: "Item spun into passing hours (4)", category: "General"),
            LexiconClueEntry(answer: "MINT", straightClue: "Cooling herb or coin workshop", crypticClue: "Fresh leaf at the coin factory (4)", category: "Botany"),
            LexiconClueEntry(answer: "RAIN", straightClue: "Water droplets falling from clouds", crypticClue: "Iran weather turns into shower (4)", category: "Nature"),
            LexiconClueEntry(answer: "LAKE", straightClue: "Inland body of fresh water", crypticClue: "Leak flows into calm basin (4)", category: "Nature"),
            LexiconClueEntry(answer: "PEAK", straightClue: "Mountain summit or top point", crypticClue: "Keep a head swapped for mountain top (4)", category: "Nature"),
            LexiconClueEntry(answer: "PINE", straightClue: "Evergreen needle-bearing tree", crypticClue: "Long deeply like an evergreen (4)", category: "Botany"),
            LexiconClueEntry(answer: "READ", straightClue: "Peruse ink on a quiet afternoon", crypticClue: "Dare altered to study pages (4)", category: "Literature"),
            LexiconClueEntry(answer: "ROSE", straightClue: "Thorny fragrant garden flower", crypticClue: "Stood up like a crimson bloom (4)", category: "Botany"),
            LexiconClueEntry(answer: "GOLD", straightClue: "Warm precious yellow metal", crypticClue: "Old treasure holding quiet wealth (4)", category: "Mineral"),
            LexiconClueEntry(answer: "LAMP", straightClue: "Tabletop reading light source", crypticClue: "Palm rearranged for bedside light (4)", category: "Home"),
            LexiconClueEntry(answer: "BOOK", straightClue: "Bound pages of stories or essays", crypticClue: "Reserve a printed volume (4)", category: "Literature"),
            LexiconClueEntry(answer: "BELL", straightClue: "Resonant chime rung at noon", crypticClue: "Tower instrument with clear ring (4)", category: "Music"),
            LexiconClueEntry(answer: "WIND", straightClue: "Breeze swaying autumn branches", crypticClue: "Turn tightly or outdoor gust (4)", category: "Nature"),
            LexiconClueEntry(answer: "WAVE", straightClue: "Rolling crest across the sea", crypticClue: "Greet ashore with ocean swell (4)", category: "Ocean"),
            LexiconClueEntry(answer: "SAND", straightClue: "Warm grains along the shoreline", crypticClue: "Smooth beach grains (4)", category: "Ocean"),
            LexiconClueEntry(answer: "TREE", straightClue: "Oak, maple, or cedar trunk", crypticClue: "Tall wooden shade giver (4)", category: "Nature"),
            LexiconClueEntry(answer: "CALM", straightClue: "Peaceful stillness without storms", crypticClue: "Clam cracked for tranquil sea (4)", category: "Mood"),
            LexiconClueEntry(answer: "WARM", straightClue: "Cozy heat from a wool blanket", crypticClue: "Cozy, nearly like gentle arm inside W (4)", category: "Home"),
            LexiconClueEntry(answer: "MOON", straightClue: "Silver crescent orbiting Earth", crypticClue: "Noon's opposite in silver night (4)", category: "Astronomy"),
            LexiconClueEntry(answer: "LEAF", straightClue: "Green blade on a spring branch", crypticClue: "Flea hops onto garden foliage (4)", category: "Botany"),
            LexiconClueEntry(answer: "SONG", straightClue: "Lyrical melody sung aloud", crypticClue: "Tune heard at morning chorus (4)", category: "Music"),
            LexiconClueEntry(answer: "BIRD", straightClue: "Feathered flyer at the feeder", crypticClue: "Winged visitor atop garden perch (4)", category: "Nature"),
            LexiconClueEntry(answer: "DAWN", straightClue: "First pink glow of morning", crypticClue: "Wand waved for early light (4)", category: "Time"),
            LexiconClueEntry(answer: "EAST", straightClue: "Compass bearing of sunrise", crypticClue: "Seat moved to morning direction (4)", category: "Geography"),
            LexiconClueEntry(answer: "WEST", straightClue: "Compass bearing of sunset", crypticClue: "Stew cooked in evening quarter (4)", category: "Geography"),
            LexiconClueEntry(answer: "GARDEN", straightClue: "Cultivated plot of flowers and herbs", crypticClue: "Ranged out into flower plot (6)", category: "Botany"),
            LexiconClueEntry(answer: "BRIDGE", straightClue: "Stone span crossing a river", crypticClue: "River crossing or trick-taking game (6)", category: "Travel"),
            LexiconClueEntry(answer: "HARBOR", straightClue: "Sheltered bay for anchored boats", crypticClue: "Safe haven along rugged coast (6)", category: "Ocean"),
            LexiconClueEntry(answer: "SILVER", straightClue: "Lustrous gray precious metal", crypticClue: "Liver mixed with tip of snow turns metallic (6)", category: "Mineral"),
            LexiconClueEntry(answer: "LANTERN", straightClue: "Portable glass-cased light", crypticClue: "Handy porch beacon for twilight walks (7)", category: "Home"),
            LexiconClueEntry(answer: "MEADOW", straightClue: "Open grassy field dotted with wildflowers", crypticClue: "Sunny pasture beyond the orchard (6)", category: "Nature"),
            LexiconClueEntry(answer: "QUIET", straightClue: "Hushed library atmosphere", crypticClue: "Quite upset yet peaceful (5)", category: "Mood"),
            LexiconClueEntry(answer: "LIGHT", straightClue: "Brightness dispelling shadows", crypticClue: "Not heavy, illuminating room (5)", category: "General"),
            LexiconClueEntry(answer: "HEART", straightClue: "Steady beating center of warmth", crypticClue: "Earth reshaped with core affection (5)", category: "Health"),
            LexiconClueEntry(answer: "STONE", straightClue: "Smooth river pebble or granite", crypticClue: "Tones turned to solid rock (5)", category: "Nature"),
            LexiconClueEntry(answer: "BREAD", straightClue: "Warm crusty loaf from the oven", crypticClue: "Bared freshly baked loaf (5)", category: "Food"),
            LexiconClueEntry(answer: "TEA", straightClue: "Steeped herbal or black drink", crypticClue: "Eat shuffled for afternoon cup (3)", category: "Food"),
            LexiconClueEntry(answer: "OAK", straightClue: "Sturdy acorn-bearing tree", crypticClue: "KO'd backwards with A gives mighty wood (3)", category: "Nature"),
            LexiconClueEntry(answer: "SUN", straightClue: "Warm star lighting midday", crypticClue: "Midday orb warming terrace (3)", category: "Astronomy"),
            LexiconClueEntry(answer: "SEA", straightClue: "Salty expanse of blue tides", crypticClue: "Ocean basin heard like letter C (3)", category: "Ocean"),
            LexiconClueEntry(answer: "PEN", straightClue: "Fountain writing instrument", crypticClue: "Nudge backwards into ink writer (3)", category: "Literature"),
            LexiconClueEntry(answer: "MAP", straightClue: "Folded chart of roads and towns", crypticClue: "Pam reversed for travel guide (3)", category: "Travel"),
            LexiconClueEntry(answer: "ERA", straightClue: "Distinct historical age or epoch", crypticClue: "Ear twisted into long chapter (3)", category: "History"),
            LexiconClueEntry(answer: "ORE", straightClue: "Unrefined mineral-rich rock", crypticClue: "Sound of boat paddle in vein (3)", category: "Mineral"),
            LexiconClueEntry(answer: "SHORE", straightClue: "Sandy edge beside rolling waves", crypticClue: "Heron left out for coastal bank (5)", category: "Ocean"),
            LexiconClueEntry(answer: "TONES", straightClue: "Warm musical hues and pitches", crypticClue: "Notes arranged into soft sounds (5)", category: "Music"),
            LexiconClueEntry(answer: "ARENA", straightClue: "Circular stage for crowded games", crypticClue: "Area holds north side of stadium (5)", category: "Sports"),
            LexiconClueEntry(answer: "REST", straightClue: "Quiet pause after a brisk walk", crypticClue: "Break at end of forest path (4)", category: "Mood"),
            LexiconClueEntry(answer: "EMBER", straightClue: "Glowing coal inside the hearth", crypticClue: "Quiet glow remembered softly (5)", category: "Home"),
            LexiconClueEntry(answer: "ABOVE", straightClue: "Higher overhead in the sky", crypticClue: "Over and higher than before (5)", category: "General"),
            LexiconClueEntry(answer: "REVEL", straightClue: "Joyful celebration and festivity", crypticClue: "Palindromic lever turned for merriment (5)", category: "Culture"),
            LexiconClueEntry(answer: "TREES", straightClue: "Shady oaks, pines, and elms", crypticClue: "Steer shuffled into wooden grove (5)", category: "Nature"),
            LexiconClueEntry(answer: "PARK", straightClue: "Leafy public square with benches", crypticClue: "Place to stroll or leave your car (4)", category: "Travel"),
            LexiconClueEntry(answer: "PLANE", straightClue: "High-flying wing or woodworking tool", crypticClue: "Panel reshaped into flying craft (5)", category: "Travel"),
            LexiconClueEntry(answer: "ALONE", straightClue: "Solitary on a quiet bench", crypticClue: "Lend A inside one solitary figure (5)", category: "Mood"),
            LexiconClueEntry(answer: "RANGE", straightClue: "Open mountain chain or kitchen stove", crypticClue: "Anger scrambled across open prairie (5)", category: "Nature"),
            LexiconClueEntry(answer: "KNEE", straightClue: "Hinge joint in the middle of the leg", crypticClue: "Keen reformed on leg joint (4)", category: "Health"),
            LexiconClueEntry(answer: "GLASS", straightClue: "Clear tumbler on the dining table", crypticClue: "Window pane or morning beverage vessel (5)", category: "Home"),
            LexiconClueEntry(answer: "LADEN", straightClue: "Heavily loaded with parcels", crypticClue: "Elan dressed with heavy cargo (5)", category: "General"),
            LexiconClueEntry(answer: "ADORE", straightClue: "Cherish deeply with warm affection", crypticClue: "Oared smoothly toward heartfelt love (5)", category: "Mood"),
            LexiconClueEntry(answer: "SERVE", straightClue: "Present hot tea or open in tennis", crypticClue: "Verse arranged for dinner table duty (5)", category: "Food"),
            LexiconClueEntry(answer: "SNEER", straightClue: "Haughty curl of the upper lip", crypticClue: "Green less good turns into scornful look (5)", category: "Mood"),
            LexiconClueEntry(answer: "CAST", straightClue: "Actors assembled for a stage play", crypticClue: "Throw fishing line or theatre troupe (4)", category: "Culture"),
            LexiconClueEntry(answer: "CATER", straightClue: "Prepare and serve buffet meals for guests", crypticClue: "React clumsily around banquet host (5)", category: "Food"),
            LexiconClueEntry(answer: "ATONE", straightClue: "Make amends for an old mistake", crypticClue: "At one with peaceful reconciliation (5)", category: "Mood"),
            LexiconClueEntry(answer: "SENSE", straightClue: "Sight, hearing, or quiet intuition", crypticClue: "Good judgment heard across five faculties (5)", category: "General"),
            LexiconClueEntry(answer: "ELDER", straightClue: "Respected senior family member or berry tree", crypticClue: "Led re-formed community veteran (5)", category: "Family"),
            LexiconClueEntry(answer: "ENTER", straightClue: "Step inside through the front doorway", crypticClue: "Press return key or walk indoors (5)", category: "General"),
        ]

        let extraWords = [
            "ACE", "ACT", "ADD", "AGE", "AID", "AIM", "AIR", "ALE", "ALL", "AND", "ANT", "ANY", "APE", "APT", "ARC", "ARE", "ARK", "ARM", "ART", "ASH", "ASK", "ATE",
            "BAD", "BAG", "BAN", "BAR", "BAT", "BAY", "BED", "BEE", "BEG", "BET", "BID", "BIG", "BIN", "BIT", "BOW", "BOX", "BOY", "BUD", "BUG", "BUS", "BUT", "BUY",
            "CAB", "CAD", "CAM", "CAN", "CAP", "CAR", "CAT", "COB", "COD", "COG", "COP", "COT", "COW", "CRY", "CUB", "CUD", "CUP", "CUR", "CUT",
            "DAB", "DAD", "DAM", "DAY", "DEN", "DEW", "DID", "DIE", "DIG", "DIM", "DIN", "DIP", "DOE", "DOG", "DON", "DOT", "DRY", "DUB", "DUD", "DUE", "DUG", "DUN", "DYE",
            "EAR", "EAT", "EBB", "EEL", "EGG", "ELF", "ELK", "ELM", "END", "ERA", "EVE", "EYE",
            "FAN", "FAR", "FAT", "FED", "FEE", "FEN", "FEW", "FIG", "FIN", "FIR", "FIT", "FIX", "FLY", "FOB", "FOE", "FOG", "FOR", "FOX", "FRY", "FUN", "FUR",
            "BARK", "BARN", "BASE", "BASS", "BATH", "BEAD", "BEAM", "BEAN", "BEAR", "BEAT", "BELL", "BELT", "BEND", "BEST", "BIKE", "BILL", "BIRD", "BITE", "BLOW", "BLUE",
            "BOAT", "BOLD", "BOLT", "BOND", "BONE", "BOOK", "BOOM", "BOOT", "BORE", "BORN", "BOTH", "BOWL", "BULB", "BURN", "BUSH", "BUSY",
            "CAGE", "CAKE", "CALL", "CALM", "CAME", "CAMP", "CANE", "CAPE", "CARD", "CARE", "CART", "CASE", "CASH", "CAST", "CAVE", "CHAT", "CHEF", "CHIN", "CHIP", "CITY",
            "CLAD", "CLAM", "CLAP", "CLAY", "CLIP", "CLUB", "CLUE", "COAL", "COAT", "CODE", "COIL", "COIN", "COLD", "COLE", "COMB", "COME", "CONE", "COOK", "COOL", "COPE",
            "COPY", "CORD", "CORE", "CORK", "CORN", "COST", "COVE", "CRAB", "CREW", "CROP", "CROW", "CUBE", "CULT", "CURB", "CURE", "CURL", "CUTE",
            "DAME", "DAMP", "DARE", "DARK", "DARN", "DART", "DASH", "DATA", "DATE", "DAWN", "DAYS", "DEAD", "DEAL", "DEAN", "DEAR", "DEBT", "DECK", "DEED", "DEEP", "DEER",
            "DENT", "DESK", "DIAL", "DICE", "DIED", "DIET", "DIME", "DINE", "DIRE", "DIRT", "DISC", "DISH", "DISK", "DIVE", "DOCK", "DOES", "DOLL", "DOME", "DONE", "DOOR",
            "DOSE", "DOVE", "DOWN", "DOZE", "DRAB", "DRAG", "DRAM", "DRAW", "DREW", "DRIP", "DROP", "DRUM", "DUAL", "DUCK", "DUCT", "DUDE", "DUEL", "DUET", "DUKE", "DULL",
            "DUMB", "DUMP", "DUNE", "DUSK", "DUST", "DUTY",
            "EACH", "EARL", "EARN", "EASE", "EAST", "EASY", "ECHO", "EDGE", "EDIT", "EELS", "ELSE", "EMIT", "ENDS", "ENVY", "EPIC", "EVEN", "EVER", "EVIL", "EXAM", "EXIT",
            "FACE", "FACT", "FADE", "FAIL", "FAIR", "FAKE", "FALL", "FAME", "FANG", "FARE", "FARM", "FAST", "FATE", "FAWN", "FEAR", "FEAT", "FEED", "FEEL", "FEET", "FELL",
            "FELT", "FERN", "FEST", "FEUD", "FILE", "FILL", "FILM", "FIND", "FINE", "FIRE", "FIRM", "FISH", "FIST", "FIVE", "FLAG", "FLAM", "FLAP", "FLAT", "FLAW", "FLED",
            "FLEE", "FLEW", "FLEX", "FLIP", "FLIT", "FLOG", "FLOW", "FOAM", "FOIL", "FOLD", "FOLK", "FOND", "FONT", "FOOD", "FOOL", "FOOT", "FORD", "FORE", "FORK", "FORM",
            "FORT", "FOUL", "FOUR", "FOWL", "FRAY", "FREE", "FRET", "FROG", "FROM", "FUEL", "FULL", "FUME", "FUND", "FUSE", "FUSS",
            "GALE", "GAME", "GANG", "GAPE", "GARB", "GATE", "GAZE", "GEAR", "GEMS", "GENE", "GENT", "GERM", "GIFT", "GILD", "GILL", "GILT", "GIRL", "GIVE", "GLAD", "GLEE",
            "GLEN", "GLOW", "GLUE", "GOAL", "GOAT", "GOLD", "GOLF", "GONE", "GOOD", "GORE", "GOWN", "GRAB", "GRAD", "GRAM", "GRAY", "GREW", "GREY", "GRID", "GRIM", "GRIN",
            "GRIP", "GRIT", "GROW", "GRUB", "GULF", "GULL", "GULP", "GUSH", "GUST",
            "HEAD", "HEAL", "HEAP", "HEAR", "HEAT", "HEED", "HEEL", "HEFT", "HEIR", "HELD", "HELM", "HELP", "HERB", "HERD", "HERE", "HERO", "HIDE", "HIGH", "HIKE", "HILL",
            "HINT", "HIRE", "HIVE", "HOLD", "HOLE", "HOME", "HOOD", "HOOK", "HOOP", "HOOT", "HOPE", "HORN", "HOSE", "HOST", "HOUR", "HOWL", "HUGE", "HULL", "HUMP", "HUNG",
            "HUNT", "HURL", "HURT", "HUSH", "HUSK", "HYMN",
            "COLD", "CORD", "WORD", "WARD", "WARM", "WORM", "FORM", "FOAM", "ROAM", "ROAD", "LOAD", "LEAD", "LEND", "LAND", "HAND", "BAND", "SAND", "SAID", "SAIL", "MAIL",
            "TAIL", "TALL", "TELL", "BELL", "WELL", "WALL", "WALK", "TALK", "TALE", "PALE", "PINE", "LINE", "FINE", "FIND", "MIND", "WIND", "WING", "RING", "KING", "SING",
            "FIVE", "STONE", "QUIET", "LIGHT", "HEART", "BREAD", "CHAIR", "TABLE", "CLOUD", "RIVER", "PLANT", "MUSIC", "OCEAN", "BRUSH", "PAINT", "SMILE", "APPLE", "GRAPE",
            "PEACH", "BERRY", "CRISP", "FRESH", "SWEET", "CLEAN", "CLEAR", "GREEN", "BROWN", "WHITE", "BLACK", "SHARP", "ROUND", "SOUND", "BOUND", "FOUND", "POUND", "GRACE",
            "TRACE", "PEACE", "SPACE", "PLACE", "FRAME", "FLAME", "BRAVE", "CRANE", "TRAIN", "BRAIN", "CHAIN", "PLAIN", "GRAIN", "STAIN", "SPARK", "CHARM", "DREAM", "STEAM",
            "STREAM", "GARDEN", "HARBOR", "SILVER", "BRIDGE", "MEADOW", "LANTERN", "ORCHARD", "COMPASS", "HORIZON", "FEATHER", "READING", "PUZZLES", "MORNING", "EVENING", "JOURNEY"
        ]

        self.entries = curated
        var set = Set(curated.map(\.answer))
        for w in extraWords { set.insert(w.uppercased()) }
        self.dictionaryWords = set
        self.fiveLetterTargets = set.filter { $0.count == 5 }.sorted()
        self.fourLetterLadderWords = set.filter { $0.count == 4 }.sorted()
        self.trie = LexiconTrie(words: Array(set))
    }

    public func isValidWord(_ word: String) -> Bool {
        let up = word.uppercased()
        return dictionaryWords.contains(up) || trie.contains(up)
    }

    /// Memory-safe weak cache purge hook for iOS memory pressure notifications.
    public func purgeTransientCaches() {
        lock.lock()
        mappedCache.removeAll()
        lock.unlock()
    }
}
