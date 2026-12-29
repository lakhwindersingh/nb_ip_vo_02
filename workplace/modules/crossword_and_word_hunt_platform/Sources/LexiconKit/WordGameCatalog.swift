import Foundation

public enum LexiconPillar: String, CaseIterable, Codable, Sendable {
    case crosswordGrids = "Crossword Grids"
    case wordHunts = "Word Hunts"
    case familyWorkshop = "Family & Innovative"

    public var subtitle: String {
        switch self {
        case .crosswordGrids: "15 classic and constraint-based grid variants with original clean-room clues"
        case .wordHunts: "10 letter-connection, search & deduction challenges"
        case .familyWorkshop: "5 interactive story, syllable, rhyme, maze & picture games for kids and seniors"
        }
    }
}

public enum LexiconTier: String, Codable, Sendable {
    case free
    case paid
}

public struct LexiconGameEntry: Identifiable, Hashable, Codable, Sendable {
    public let id: String
    public let name: String
    public let pillar: LexiconPillar
    public let tagline: String
    public let summary: String
    public let tier: LexiconTier
    public let touchMechanism: String
    public let adaNote: String
    public let boundaryRule: String
    public let howToPlay: [String]
    public let strategies: [String]
    public let maxStages: Int
    public var iconAssetName: String { "Tile_\(id)" }

    public init(
        id: String,
        name: String,
        pillar: LexiconPillar,
        tagline: String,
        summary: String,
        tier: LexiconTier,
        touchMechanism: String,
        adaNote: String,
        boundaryRule: String,
        howToPlay: [String],
        strategies: [String],
        maxStages: Int = 10
    ) {
        self.id = id
        self.name = name
        self.pillar = pillar
        self.tagline = tagline
        self.summary = summary
        self.tier = tier
        self.touchMechanism = touchMechanism
        self.adaNote = adaNote
        self.boundaryRule = boundaryRule
        self.howToPlay = howToPlay
        self.strategies = strategies
        self.maxStages = maxStages
    }
}

public final class WordGameCatalog: Sendable {
    public static let shared = WordGameCatalog()

    public let allGames: [LexiconGameEntry]

    public func entry(for id: String) -> LexiconGameEntry? {
        allGames.first { $0.id == id }
    }

    public func games(in pillar: LexiconPillar) -> [LexiconGameEntry] {
        allGames.filter { $0.pillar == pillar }
    }

    private init() {
        self.allGames = [
            // MARK: Pillar 1 — Crossword-Style Grid Games (15 Games: 5 Free + 10 Pro)
            LexiconGameEntry(
                id: "american_crossword",
                name: "American Symmetrical Crossword",
                pillar: .crosswordGrids,
                tagline: "180° symmetrical grid with 100% checked Across & Down crossings",
                summary: "Solve symmetrical black-and-white crossword grids where every white cell belongs to both an Across and Down entry.",
                tier: .free,
                touchMechanism: "Tap any white cell to select it; tap again to flip Across ↔ Down, or use the sticky Clue Banner arrows.",
                adaNote: "Large-print zoom focus, high-contrast solid cell fill (≥ 7:1), native Apple text entry, and VoiceOver coordinate readouts.",
                boundaryRule: "Check Letter / Check Word never locks completed squares; black barrier squares cannot receive input.",
                howToPlay: [
                    "Tap a white square or pick a clue from the Clue Drawer.",
                    "Tap a square and enter letters with the standard Apple keyboard; the cursor skips black blocks automatically.",
                    "Fill every white square accurately to clear the stage."
                ],
                strategies: [
                    "Solve short 3-letter and 4-letter fill entries first to unlock crossing consonants.",
                    "Tap Check Current Word anytime if a long crossing feels uncertain."
                ]
            ),
            LexiconGameEntry(
                id: "cryptic_crossword",
                name: "Cryptic Wordplay Crossword",
                pillar: .crosswordGrids,
                tagline: "Definition + original wordplay indicator in every clue",
                summary: "Each clue pairs a straight definition at one end with an anagram, hidden-word, or reversal wordplay clue.",
                tier: .paid,
                touchMechanism: "Tap cells + toggle AI Wordplay Breakdown Coach to highlight indicator vs. definition.",
                adaNote: "Senior-friendly wordplay chips break complex clues into plain steps without squinting.",
                boundaryRule: "Every cryptic clue uses clean-room original wording and verified length counts.",
                howToPlay: [
                    "Read the straight definition (often first or last words) plus wordplay indicator ('scrambled', 'backwards').",
                    "Enter matching letters into the grid and cross-check intersections.",
                    "Use Cryptic Coach whenever you want a non-spoiler clue split."
                ],
                strategies: [
                    "Spot trigger words like 'altered', 'rearranged', or 'spun' pointing to anagrams.",
                    "Look at the letter count in parentheses before testing candidates."
                ]
            ),
            LexiconGameEntry(
                id: "lattice_crossword",
                name: "British-Style Lattice Crossword",
                pillar: .crosswordGrids,
                tagline: "Classic lattice layout with ~50% checked intersections",
                summary: "High-contrast lattice crosswords featuring distinct shaded unchecked letters alongside shared crossings.",
                tier: .free,
                touchMechanism: "Tap cells or select clues cleanly with Across/Down toggle.",
                adaNote: "Dashed border cue distinguishes unchecked letters without relying on color alone.",
                boundaryRule: "Unchecked letters are clearly shaded and included in final whole-grid verification.",
                howToPlay: [
                    "Fill Across and Down entries across the lattice.",
                    "Notice subtly shaded unchecked squares that do not intersect a perpendicular word.",
                    "Complete all entries cleanly."
                ],
                strategies: [
                    "Establish the long perimeter spine words before guessing unchecked vowels.",
                    "Verify verb tenses and plurals at unchecked ends carefully."
                ]
            ),
            LexiconGameEntry(
                id: "acrostic_quote",
                name: "Quote Acrostic Grid",
                pillar: .crosswordGrids,
                tagline: "Solved clues transfer by number into a historical quote",
                summary: "Answer miniature clues and watch every letter automatically transfer by cell number to reveal a public-domain quotation.",
                tier: .paid,
                touchMechanism: "Bidirectional sync: tap any Quote cell to highlight its matching Clue slot or vice versa.",
                adaNote: "Bi-directional auto-sync reduces working-memory strain for seniors.",
                boundaryRule: "Guaranteed 1-to-1 bijection between clue letter slots and quote cells.",
                howToPlay: [
                    "Tap any clue row or quote slot and type your answer letters.",
                    "Matching numbers mirror automatically between the Clue panel and Quote grid.",
                    "Read the emerging public-domain quote for context clues back into unsolved clues!"
                ],
                strategies: [
                    "Identify short words in the quote ('THE', 'AND', 'IN') and work backward into the clue letters.",
                    "Check partial words with 1 missing letter first."
                ]
            ),
            LexiconGameEntry(
                id: "arrowword_scandi",
                name: "Scandinavian Arrowword",
                pillar: .crosswordGrids,
                tagline: "Short clues & directional arrows embedded right inside cells",
                summary: "Compact Scandinavian-style grids where clues and arrows live directly inside divider tiles next to their answer slots.",
                tier: .free,
                touchMechanism: "Tap a Clue divider square directly to select and illuminate its entire directional answer track.",
                adaNote: "Large high-contrast arrows (→ / ↓) paired with expandable full-clue bar on tap.",
                boundaryRule: "Clue divider cells remain read-only; arrows always point along valid contiguous tracks.",
                howToPlay: [
                    "Tap any shaded Clue square to read its full crisp prompt and highlight the arrow direction.",
                    "Type letters along the highlighted run.",
                    "Fill all white cells accurately."
                ],
                strategies: [
                    "Look for intersecting 3-letter runs branching directly beneath top clue cells.",
                    "Tap any clue square to expand it into Large Print at the top of the screen."
                ]
            ),
            LexiconGameEntry(
                id: "criss_cross_fill_in",
                name: "Fill-In Criss-Cross",
                pillar: .crosswordGrids,
                tagline: "Categorized word bank slotted into a blank grid with zero clues",
                summary: "Use logic and letter intersections to place every word from length-sorted categories into the blank grid.",
                tier: .free,
                touchMechanism: "Tap an open slot + tap a matching-length word chip from the dock (zero tedious typing required!).",
                adaNote: "Tap-to-slot word chips eliminate keyboard fatigue for seniors and arthritis comfort.",
                boundaryRule: "Strict crossing-letter conflict guard highlights clashes before overwriting locked intersections.",
                howToPlay: [
                    "Tap a white run on the board (highlights green/gold with its target letter count).",
                    "Tap any unused word of that exact length from the Word Bank.",
                    "Use intersections to place every word until the grid is filled."
                ],
                strategies: [
                    "Start with any length group that has only 1 unique word left!",
                    "Check common shared letters at crossings before committing."
                ]
            ),
            LexiconGameEntry(
                id: "cipher_codeword",
                name: "Cipher Codeword 1–26",
                pillar: .crosswordGrids,
                tagline: "Decode numbers 1–26 uniquely to letters A–Z without clues",
                summary: "Every cell carries a cipher number (1–26). Assign a letter to a number once and watch all matching numbered cells update simultaneously.",
                tier: .free,
                touchMechanism: "Tap any numbered cell + pick a letter; duplicate letter assignments are blocked clearly.",
                adaNote: "Auto-propagates across the whole board with clear numeral badges and Undo.",
                boundaryRule: "Bijective 1–26 <-> A–Z mapping enforced strictly (cannot assign the same letter to two numbers).",
                howToPlay: [
                    "Start from the 2 revealed starter cipher numbers.",
                    "Tap any numbered tile and type its candidate letter with the standard Apple keyboard.",
                    "Decode all active cipher numbers across the board to win."
                ],
                strategies: [
                    "Scan for common 3-letter words ('THE', 'AND') and double-letter endings.",
                    "Look at how frequent cipher numbers behave as vowels (E, A, O)."
                ]
            ),
            LexiconGameEntry(
                id: "diagramless_grid",
                name: "Diagramless Mystery Grid",
                pillar: .crosswordGrids,
                tagline: "Place black blocks yourself as answers emerge",
                summary: "Only the grid bounds and Across/Down clues are given—deduce where black barrier squares belong while filling the answers.",
                tier: .paid,
                touchMechanism: "Explicit Block / Letter segmented toggle prevents accidental black-square taps.",
                adaNote: "Includes single-step Undo + orphan 1-letter warning banner.",
                boundaryRule: "Orphan warning flags isolated 1-cell white pockets; Undo restores exact block & letter state.",
                howToPlay: [
                    "Toggle between Letter Mode and Block Mode above the board.",
                    "Use the standard Apple keyboard in Letter Mode; use Block Mode to stamp black squares.",
                    "Match all hidden words accurately."
                ],
                strategies: [
                    "Across Clue #1 normally begins at top-left (Row 1, Col 1) unless offset — check length vs grid width.",
                    "Use 180° rotational symmetry to mirror black squares automatically in your head!"
                ]
            ),
            LexiconGameEntry(
                id: "skeleton_crossword",
                name: "Skeleton Numberless Grid",
                pillar: .crosswordGrids,
                tagline: "Blank numbered-free grid + unnumbered clues to match",
                summary: "Black squares are provided, but clue numbers are hidden—deduce which unnumbered clue fits each Across or Down slot.",
                tier: .paid,
                touchMechanism: "Tap a clue chip + tap the matching slot run to snap/assign cleanly.",
                adaNote: "Shows exact character-count badges beside every clue chip.",
                boundaryRule: "Prevents assigning a clue of wrong length to a grid slot.",
                howToPlay: [
                    "Inspect slot lengths on the black-and-white skeleton grid.",
                    "Select an unnumbered clue matching the slot length and enter/fill its answer.",
                    "Solve every slot to complete the grid."
                ],
                strategies: [
                    "Look for unique long slots (6+ letters) first to anchor crossings.",
                    "Verify Down crossings match candidate clue answers."
                ]
            ),
            LexiconGameEntry(
                id: "spiral_crossword",
                name: "Spiral & Cross Lattice",
                pillar: .crosswordGrids,
                tagline: "Inward-winding word spiral intersecting Across & Down words",
                summary: "Words wind continuously inward toward the center star while simultaneously crossing vertical and horizontal grid entries.",
                tier: .paid,
                touchMechanism: "Toggle Spiral Path vs. Cross Entry stepping cleanly.",
                adaNote: "Soft gold directional breadcrumb chevron marks the spiral winding sequence.",
                boundaryRule: "Spiral boundary locks tightly to valid spiral coordinates; zero ambiguity on turns.",
                howToPlay: [
                    "Follow the numbered spiral path inward from cell 1 toward the center.",
                    "Cross-check every letter against straight horizontal/vertical clues.",
                    "Complete both spiral chain and cross words."
                ],
                strategies: [
                    "Remember words in the spiral end right where the next spiral word begins — use crossings to spot word seams!"
                ]
            ),
            LexiconGameEntry(
                id: "rebus_relay_crossword",
                name: "Rebus Relay Crossword",
                pillar: .crosswordGrids,
                tagline: "One multi-letter square unlocks two crossing words",
                summary: "Solve two crossing entries that share a single rebus square containing a two-letter token; ordinary squares remain one letter each.",
                tier: .paid,
                touchMechanism: "Tap a square and enter one letter; the marked rebus square accepts a short alphabetic token.",
                adaNote: "The shared rebus is identified by a double border and VoiceOver explains its token length.",
                boundaryRule: "Only the marked square accepts 2–3 letters; the crossing answers must agree on the same token.",
                howToPlay: [
                    "Read the Across and Down clues and fill their crossing squares.",
                    "Enter the shared multi-letter rebus token in the marked center square.",
                    "Complete both entries using the same token to finish the puzzle."
                ],
                strategies: [
                    "Try a short letter sequence that fits both clue answers at the crossing."
                ]
            ),
            LexiconGameEntry(
                id: "meta_key_crossword",
                name: "Meta-Key Crossword",
                pillar: .crosswordGrids,
                tagline: "Extract a final answer from four solved theme entries",
                summary: "Solve four clued entries, take the explicitly numbered letter from each in order, and use the resulting key to answer a final meta clue.",
                tier: .paid,
                touchMechanism: "Enter each answer in its labeled clue row; extraction indices are visible and selectable by VoiceOver.",
                adaNote: "Each source answer and extraction index is separately labeled; the final answer stays locked until all four entries are correct.",
                boundaryRule: "Extraction positions are 1-based and validated against answer length before the meta key is formed.",
                howToPlay: [
                    "Solve the four theme clues in any order.",
                    "Read the numbered extraction position on each solved clue to reveal the ordered key.",
                    "Answer the final clue with the key to complete the stage."
                ],
                strategies: [
                    "Use the extraction positions as a second check on every source answer."
                ]
            ),
            LexiconGameEntry(
                id: "twin_grid_interlock",
                name: "Twin-Grid Interlock",
                pillar: .crosswordGrids,
                tagline: "Two mini crosswords share marked bridge entries",
                summary: "Complete two independent word-square crosswords; matching bridge entries synchronize letter-by-letter and constrain both grids.",
                tier: .paid,
                touchMechanism: "Tap a cell on either compact grid and enter a letter; bridge-row letters are mirrored to the matching cell in its twin.",
                adaNote: "Grid A and Grid B have explicit VoiceOver names, bridge squares use a paired-rings symbol, and both layouts adapt on iPad.",
                boundaryRule: "Only designated bridge rows synchronize; undo restores both grids to the exact prior state.",
                howToPlay: [
                    "Solve the Across and Down clues on either grid.",
                    "Use the paired bridge entries to transfer confirmed letters between the two grids.",
                    "Complete both grids and keep the shared entries identical."
                ],
                strategies: [
                    "Start with a bridge row to give both grids useful crossing letters."
                ]
            ),
            LexiconGameEntry(
                id: "word_square_cross",
                name: "Word-Square Cross",
                pillar: .crosswordGrids,
                tagline: "Every row and column must form a clued word",
                summary: "Fill the square so each row and each column is a valid, individually clued word; the column answers must match the row answers in order.",
                tier: .paid,
                touchMechanism: "Tap any square and enter letters with the standard Apple keyboard; row and column clues remain visible beside the board when space permits.",
                adaNote: "Cells expose row/column coordinates and clue context; board scales as a square without stretching.",
                boundaryRule: "A stage is complete only when every row and column matches its authored answer and row-column symmetry holds.",
                howToPlay: [
                    "Read the clues for each row and column.",
                    "Fill the square and use crossings to test candidate letters.",
                    "Complete all rows and columns; each down answer must equal the corresponding across word."
                ],
                strategies: [
                    "Begin with the most distinctive clue and reuse its letters in both directions."
                ]
            ),
            LexiconGameEntry(
                id: "chain_link_crossword",
                name: "Chain-Link Crossword",
                pillar: .crosswordGrids,
                tagline: "Clued entries form a rule-governed word chain",
                summary: "Solve three ordered theme entries and their crossing clues; adjacent theme answers must obey the displayed one-letter insertion, deletion, or substitution rule.",
                tier: .paid,
                touchMechanism: "Enter answers in labeled clue rows; common crossing fragments are shown as separate clued entries.",
                adaNote: "The transformation rule is spoken with each linked clue, and correct/incorrect status uses symbols as well as color.",
                boundaryRule: "Every clue answer is checked independently and every neighboring pair must satisfy exactly its declared edit operation.",
                howToPlay: [
                    "Solve the three theme clues in their displayed order.",
                    "Solve the crossing-fragment clues shared by adjacent entries.",
                    "Confirm each one-letter transformation to finish the chain."
                ],
                strategies: [
                    "Compare adjacent answer lengths first to distinguish an insertion or deletion from a substitution."
                ]
            ),

            // MARK: Pillar 2 — Word Hunt & Letter-Connection Games (10 Games: 9 Free + 1 Pro)
            LexiconGameEntry(
                id: "classic_word_search",
                name: "Classic 8-Way Word Search",
                pillar: .wordHunts,
                tagline: "8-direction search with magnetic 45°/90° snap tracing & tap fallback",
                summary: "Find hidden theme words running horizontally, vertically, and diagonally (forwards or backwards) across a crisp letter grid.",
                tier: .free,
                touchMechanism: "Either Swipe across letters (magnetic 45° snap) OR Tap Start Letter then Tap End Letter (zero drag tremor needed!).",
                adaNote: "Tap-Start → Tap-End dual mode guarantees 100% accessibility for seniors with hand tremors.",
                boundaryRule: "Diagonal paths validate exact straight 45° line geometry.",
                howToPlay: [
                    "Pick a target word from the checklist below or scan the grid.",
                    "Drag smoothly across the word OR tap its first letter and then its last letter.",
                    "Find every word on the list to clear the stage."
                ],
                strategies: [
                    "Scan rows for rare initial letters like Q, X, Z, K, or double letters first.",
                    "Use Tap-Start → Tap-End on iPad for effortless precision."
                ]
            ),
            LexiconGameEntry(
                id: "theme_path_weave",
                name: "Theme Path Weave",
                pillar: .wordHunts,
                tagline: "Twisting paths consume 100% of grid letters around one Anchor Theme",
                summary: "Every single letter tile on the board belongs to twisting non-overlapping theme words plus one Golden Anchor Span word.",
                tier: .paid,
                touchMechanism: "Tap adjacent letters step-by-step (with Submit) OR drag-connect with automatic backtrack-pop.",
                adaNote: "Semantic Apple NaturalLanguage nudge hints available cleanly without spoiling the answer.",
                boundaryRule: "Non-overlapping path lock: letters of solved words stay emerald-locked so remaining tiles narrow quickly.",
                howToPlay: [
                    "Read the category theme banner above the grid.",
                    "Connect adjacent tiles (including corners) to trace theme words until all tiles are illuminated.",
                    "Uncover the Golden Anchor word tying every category entry together."
                ],
                strategies: [
                    "Solve isolated corner pockets first — remaining unused letters almost spell themselves!"
                ]
            ),
            LexiconGameEntry(
                id: "boggle_adjacent_rush",
                name: "Adjacent Letter Rush",
                pillar: .wordHunts,
                tagline: "4×4 / 5×5 adjacent-letter word hunt with Untimed Comfort toggle",
                summary: "Trace valid 3+ letter words through adjacent neighbor dice in a fast timed rush — or toggle Untimed Comfort Mode anytime.",
                tier: .free,
                touchMechanism: "Tap adjacent letters step-by-step + Submit (or Swipe-trace cleanly) + Shuffle board view.",
                adaNote: "Includes prominent Untimed Comfort Mode toggle for stress-free senior play.",
                boundaryRule: "Each grid cell may only be visited once per word; trie validation verifies every word in O(L) time.",
                howToPlay: [
                    "Trace or tap adjacent letters (horizontally, vertically, diagonally) to form 3+ letter words.",
                    "Tap Submit to score points; reach the target word count or score before the timer (if enabled) runs out."
                ],
                strategies: [
                    "Look for common suffixes (-ING, -ER, -ED, -S) attached to 3-letter roots to double your score quickly."
                ]
            ),
            LexiconGameEntry(
                id: "target_letter_wheel",
                name: "Target Letter Wheel",
                pillar: .wordHunts,
                tagline: "Circular wheel with mandatory Golden Center Letter",
                summary: "Build 4+ letter words from a circular wheel of letters—every word must include the central Gold letter at least once.",
                tier: .free,
                touchMechanism: "≥ 48 pt circular spokes supporting tap-letter buttons OR continuous radial swipe.",
                adaNote: "Clear ring spacing + tap-to-append buttons + Shuffle button.",
                boundaryRule: "Valid words must have length >= 4, appear in CleanRoomLexicon, and contain the mandatory center letter.",
                howToPlay: [
                    "Tap wheel letters (in any order, repeats allowed) ensuring the Center Gold letter is included.",
                    "Tap Enter to bank valid words; reach the stage target (or spot the full Pangram) to win."
                ],
                strategies: [
                    "Build outward from prefixes/suffixes around the center letter ('S', 'E', 'R', 'T')."
                ]
            ),
            LexiconGameEntry(
                id: "word_ladder",
                name: "One-Step Word Ladder",
                pillar: .wordHunts,
                tagline: "Morph Start word to Goal word 1 letter per valid rung",
                summary: "Transform the top word into the target word below by changing strictly one letter per rung through valid English words.",
                tier: .free,
                touchMechanism: "Tap the letter slot you want to swap, type its replacement with the standard Apple keyboard, and press Step Rung.",
                adaNote: "Highlights the changed letter index automatically with Undo support.",
                boundaryRule: "Every rung must differ by Hamming distance == 1 from prior rung and be a valid lexicon word.",
                howToPlay: [
                    "Inspect the Start word (top) and Goal word (bottom).",
                    "Tap one letter in your active rung and change it to form a valid dictionary word.",
                    "Reach the Goal word in as few rungs as possible."
                ],
                strategies: [
                    "Match vowel positions early — changing consonants around matching vowels usually bridges in 3–4 steps."
                ]
            ),
            LexiconGameEntry(
                id: "anagram_pangram_hunt",
                name: "Anagram Twist Hunt",
                pillar: .wordHunts,
                tagline: "Unscramble 6–7 tiles into sub-words and the full Pangram",
                summary: "Rearrange a rack of scrambled letter tiles to discover sub-words of 3+ letters and the full-rack anchor word.",
                tier: .free,
                touchMechanism: "Tap tiles to move them into the answer tray + Twist/Shuffle button + Undo/Clear.",
                adaNote: "Zero-timer comfort with ≥ 48 pt sculpted ivory letter tiles.",
                boundaryRule: "Each rack tile can be used at most once per sub-word (exact multiset subset check).",
                howToPlay: [
                    "Tap letter tiles to spell words of 3 or more letters.",
                    "Press Submit to lock found words into the sorted Length Slots.",
                    "Find the target count or full-length word to advance."
                ],
                strategies: [
                    "Tap Twist frequently — seeing fresh letter pairs unlocks hidden prefixes immediately."
                ]
            ),
            LexiconGameEntry(
                id: "shiritori_word_chain",
                name: "End-Link Word Chain",
                pillar: .wordHunts,
                tagline: "Link each word to the final letter of the previous word",
                summary: "Build an unbroken chain of valid words where every new entry starts with the last letter of the previous word.",
                tier: .free,
                touchMechanism: "Type the next word with the standard Apple keyboard; its required starting letter is kept in the entry field.",
                adaNote: "Pre-fills the mandatory starting letter automatically so seniors never mistype it.",
                boundaryRule: "Disallows duplicate words within a round and verifies starting-letter chaining strictly.",
                howToPlay: [
                    "Observe the starting Gold anchor letter (carried from the end of the previous word).",
                    "Build a valid 3+ letter word and tap Link Word.",
                    "Complete the required chain length (6–10 links) to clear the stage."
                ],
                strategies: [
                    "Steer endings onto generous letters like E, S, T, R, N instead of Q, X, or Z."
                ]
            ),
            LexiconGameEntry(
                id: "hidden_passage_hunt",
                name: "Hidden Passage Scan",
                pillar: .wordHunts,
                tagline: "Target words hidden across adjacent word boundaries in prose",
                summary: "Read a short charming literary passage and spot target words concealed continuously across consecutive word boundaries.",
                tier: .free,
                touchMechanism: "Tap the first and last letters inside the Large-Print passage block (no tricky text-cursor handles!).",
                adaNote: "Tap-Start → Tap-End character spans replace tiny OS text-selection loupes cleanly.",
                boundaryRule: "Matches case-insensitively across whitespace/punctuation boundaries strictly in reading order.",
                howToPlay: [
                    "Check the hidden target words listed below the story passage.",
                    "Find where the letters spell a hidden word across two neighboring words (e.g., '...stARE At...').",
                    "Tap the starting word-span or letter pair to claim every hidden word."
                ],
                strategies: [
                    "Read syllable seams aloud ('car+pet', 'pea+cock', 'ear+th') to spot hidden joins quickly."
                ]
            ),
            LexiconGameEntry(
                id: "perimeter_chain_box",
                name: "Perimeter Side-Hop",
                pillar: .wordHunts,
                tagline: "Connect 4 box sides using all 12 perimeter letters",
                summary: "Spell valid words chaining letters around a 4-sided square—you cannot pick two consecutive letters from the same side!",
                tier: .free,
                touchMechanism: "Tap any glowing valid perimeter letter; same-side letters automatically dim & lock (with ✕ icon) for clear guidance.",
                adaNote: "Same-side locks pair color with ✕ indicator + dashed border (WCAG 1.4.1).",
                boundaryRule: "Consecutive letters must belong to different box sides; next word starts with previous word's final letter.",
                howToPlay: [
                    "Tap any perimeter letter to begin, then hop to letters on the *other three* sides.",
                    "Submit a valid 3+ letter word; its last letter automatically starts your next word.",
                    "Light up all 12 perimeter letters within the Par word budget."
                ],
                strategies: [
                    "Knock out awkward letters on crowded sides early by ending your first word cleanly onto a bridge letter."
                ]
            ),
            LexiconGameEntry(
                id: "logic_word_deduction",
                name: "EchoWord Deduction Grid",
                pillar: .wordHunts,
                tagline: "Classic 5-letter logic deduction with Gold ✓ & Sapphire ≈ feedback",
                summary: "Deduce the secret 5-letter lexicon word in 6 attempts using strict Gold (exact position) and Sapphire (wrong position) feedback.",
                tier: .free,
                touchMechanism: "Enter guesses with the standard Apple keyboard; evaluated letters receive Gold (✓), Sapphire (≈), or Grey (✕) feedback.",
                adaNote: "Every evaluated tile renders ✓ / ≈ / ✕ symbols alongside high-contrast color + ReduceMotion crossfade.",
                boundaryRule: "Strict multiset frequency bag scoring: duplicate guess letters never over-award Gold/Sapphire.",
                howToPlay: [
                    "Type a valid 5-letter word with the standard Apple keyboard and tap Guess.",
                    "Gold (✓) = right letter in exact spot; Sapphire (≈) = in the word elsewhere; Grey (✕) = not in word.",
                    "Solve the secret word within 6 rows."
                ],
                strategies: [
                    "Open with vowel-rich, non-repeating words like STONE or HEART + CALM to eliminate 10 distinct letters immediately."
                ]
            ),

            // MARK: Pillar 3 — Family & Intergenerational Games (5 Games: 3 Free + 2 Pro)
            LexiconGameEntry(
                id: "story_loom_blanks",
                name: "Story Loom",
                pillar: .familyWorkshop,
                tagline: "Weave missing theme words into cozy read-aloud storybooks",
                summary: "Complete charming Nature, Science, History, Americana, and European stories by slotting sculpted word chips into glowing blanks—then listen to your finished story read aloud.",
                tier: .free,
                touchMechanism: "Tap any numbered blank slot, then tap a Word Loom chip (zero keyboard typing needed) + one-tap Read Story Aloud.",
                adaNote: "High-contrast serif story typography, zero time pressure, single-step Undo, and AVSpeechSynthesizer full-story narration.",
                boundaryRule: "Difficulty tiers scale decoy words cleanly (0 decoys on Beginner, 1 on Intermediate, 2 on Expert) while keeping story context clear.",
                howToPlay: [
                    "Read the story passage and inspect the active numbered blank slot clue.",
                    "Tap a word chip from the Word Bank below to weave it into the blank.",
                    "Complete every blank accurately and tap Read Story to enjoy the narration together."
                ],
                strategies: [
                    "Check each blank's letter-count and meaning clue before picking between close theme words.",
                    "Read the full sentence aloud mentally to test grammar and flow."
                ]
            ),
            LexiconGameEntry(
                id: "syllable_bloom_builder",
                name: "Syllable Bloom",
                pillar: .familyWorkshop,
                tagline: "Snap botanical root & suffix syllable petals into whole words",
                summary: "Combine chunky 2- and 3-syllable petal chips to assemble themed multi-syllable words while kids build phonics mastery and seniors enjoy effortless tap-to-spell play.",
                tier: .free,
                touchMechanism: "Tap petal chips in order to assemble a word in the Bloom Tray, then press Bloom Word.",
                adaNote: "Chunky >= 56 pt pill petals replace 26 small keys; every bloomed word reads aloud and supports offline Dictionary lookup.",
                boundaryRule: "All available petals partition the exact stage target words cleanly so solved words never strand remaining petals.",
                howToPlay: [
                    "Check the target word clues above the petal tray.",
                    "Tap 2 or 3 syllable petals in reading order (e.g., WA + TER + FALL).",
                    "Press Bloom Word to lock the completed flower word and hear it spoken."
                ],
                strategies: [
                    "Use Shuffle Petals to group familiar prefixes like AL-, CAN-, or SUN- next to their endings.",
                    "Match short 2-syllable words first to narrow the remaining 3-syllable petals."
                ]
            ),
            LexiconGameEntry(
                id: "sound_twin_echo",
                name: "Rhyme & Sound Twins",
                pillar: .familyWorkshop,
                tagline: "Pair sculptural word tiles that share matching ending rhymes",
                summary: "Match pairs of words belonging to crisp phonetic rhyme families (such as RAIN & TRAIN or KING & RING) with optional Speak-on-Tap audio support for early readers and low vision.",
                tier: .free,
                touchMechanism: "Tap any first tile, then tap its rhyming twin tile—paired cards lock Emerald with matching geometric shape badges.",
                adaNote: "Zero-timer associative calm with Speak-on-Tap phonics narration and WCAG color+symbol badges (★, ♦, ♣, ▲).",
                boundaryRule: "Every pair is curated for unambiguous standard pronunciation with zero silent homograph traps.",
                howToPlay: [
                    "Tap any open word tile to select it (and optionally hear it spoken).",
                    "Tap a second tile sharing the same ending sound to lock the Rhyme Twin pair.",
                    "Match all pairs across the mosaic to complete the stage."
                ],
                strategies: [
                    "Pay close attention to ending consonant sounds—words with different spellings like WHALE & SNAIL can still be crisp twins!"
                ]
            ),
            LexiconGameEntry(
                id: "compass_word_maze",
                name: "Compass Word Trail",
                pillar: .familyWorkshop,
                tagline: "Steer a scenic labyrinth collecting letter gems in spelling order",
                summary: "Navigate across stone-walled scenic tiles using big Compass buttons or direct neighbor taps to collect glowing letter gems in order for 2–3 expedition words.",
                tier: .paid,
                touchMechanism: "Tap any adjacent open square directly on the map OR use the ergonomic N / S / E / W Compass D-Pad below.",
                adaNote: "Large directional D-Pad eliminates drag gestures; next needed letter gem pulses with a high-contrast Gold border plus AI Compass Hint.",
                boundaryRule: "Maze builder guarantees an unobstructed valid sequential path for all target letters with single-step Undo.",
                howToPlay: [
                    "Follow the highlighted Next Letter badge at the top of the expedition map.",
                    "Step orthogonally around stone boulders onto the matching letter gem.",
                    "Collect all letters for every word in sequence to finish the trail."
                ],
                strategies: [
                    "Watch which letter glows Gold on the map and use Undo anytime if you overshoot a turn."
                ]
            ),
            LexiconGameEntry(
                id: "picture_rebus_forge",
                name: "Picture Clue Rebus",
                pillar: .familyWorkshop,
                tagline: "Combine two illustrated pictographs to crack compound word riddles",
                summary: "Solve joyful visual riddles where two crisp Picture Plaques combine phonetically or semantically into classic compound words (such as Sun + Flower = SUNFLOWER).",
                tier: .paid,
                touchMechanism: "Tap big sculpted letter tiles from the riddle rack to spell the compound answer; Beginner shows full picture labels while Intermediate/Expert challenge your deduction.",
                adaNote: "Huge pictographs paired with semantic riddle text, Speak Riddle button, and color-blind safe Clue status pills.",
                boundaryRule: "Strict letter-pool construction ensures every riddle can be solved directly from the visible sculpted rack.",
                howToPlay: [
                    "Study the two side-by-side picture plaques and read the riddle hint.",
                    "Tap sculpted letter tiles in order to form the combined compound word.",
                    "Press Solve Riddle to lock the answer and advance through all picture clues."
                ],
                strategies: [
                    "Say both picture names aloud right next to each other (e.g., 'Rain' + 'Bow') to hear the compound word snap into focus!"
                ]
            )
        ]
    }
}

public extension LexiconGameEntry {
    var pieces: [String] {
        switch pillar {
        case .crosswordGrids:
            if id == "cipher_codeword" {
                return [
                    "A–Z letter tiles mapped 1-to-1 to cipher numbers 1–26.",
                    "1–2 starter decoded cipher numbers to anchor your deduction."
                ]
            } else if id == "diagramless_grid" {
                return [
                    "A–Z letter tiles plus toggleable Black Barrier (#) blocks.",
                    "Clue list with numbered Across/Down entries."
                ]
            } else if id == "criss_cross_fill_in" {
                return [
                    "Fixed Word Bank tiles grouped by exact slot length.",
                    "Intersecting crossword frame with pre-cut barrier cells."
                ]
            }
            return [
                "A–Z letters entered through the standard Apple text field.",
                "Clue Drawer with numbered Across & Down prompts and non-spoiler AI Coach nudges."
            ]
        case .wordHunts:
            switch id {
            case "perimeter_chain_box":
                return ["12 unique perimeter letters arranged 3 per side around a square box."]
            case "target_letter_wheel":
                return ["7-letter wheel: 1 mandatory center Gold letter + 6 outer petal letters."]
            case "boggle_adjacent_rush":
                return ["4×4, 5×5, or 6×6 grid of weighted A–Z letter dice + optional countdown timer."]
            case "echo_word_deduction":
                return ["4-, 5-, or 6-letter secret target word + 6 guess rows with Gold (exact) and Sapphire (present) tiles."]
            default:
                return ["A–Z letter tiles, grid cells, or story word tokens depending on the hunt mode."]
            }
        case .familyWorkshop:
            switch id {
            case "picture_clue_rebus":
                return ["Side-by-side emoji picture plaques + sculpted letter-pool tiles (with decoys on Expert)."]
            case "syllable_bloom_garden":
                return ["Multi-letter syllable petals arranged around a target word bloom."]
            case "sound_twin_rhyme":
                return ["Rhyming word tiles grouped by shared phonetic ending families."]
            case "compass_letter_trail":
                return ["Grid of letter tiles, wall obstacles, and a movable Explorer compass marker."]
            default:
                return ["Themed story word tiles and blank-slot sentence frames."]
            }
        }
    }

    var boardSetup: String {
        switch pillar {
        case .crosswordGrids:
            return "Symmetric or themed crossword grid (Beginner 5×5 to Expert 9×9) with numbered Across/Down slots and black barrier cells."
        case .wordHunts:
            return "Deterministic seeded board, wheel, box, or story passage scaled to the active stage (1–\(maxStages)) and difficulty."
        case .familyWorkshop:
            return "Large-print accessible workspace with sculpted touch tiles, clear status banner, and optional VoiceOver/Speech readback."
        }
    }

    var winAndLossRules: [String] {
        var rules = ["Win: Complete the stage objective (\(howToPlay.last ?? summary))."]
        if id == "echo_word_deduction" {
            rules.append("Loss: Exhausting all 6 guess rows without matching the secret word records a loss.")
        } else if id == "boggle_adjacent_rush" {
            rules.append("Loss: In Timed mode, letting the countdown reach 0s before reaching the target word count records a loss (switch to Untimed Comfort to play stress-free).")
        } else {
            rules.append("No-Trap Guarantee: Undo, Clear, and Hint/Check tools remain available without arbitrary loss penalties.")
        }
        return rules
    }
}
