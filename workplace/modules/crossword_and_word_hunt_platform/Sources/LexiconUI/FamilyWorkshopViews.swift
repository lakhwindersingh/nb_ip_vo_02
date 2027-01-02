import SwiftUI
import LexiconKit

/// Renders all 5 Family & Intergenerational games (Kids + Seniors):
/// Story Loom, Syllable Bloom, Rhyme & Sound Twins, Compass Word Trail, and Picture Clue Rebus.
public struct FamilyWorkshopSuiteGameView: View {
    public let entry: LexiconGameEntry
    public let initialStage: Int
    public let onResult: (Int, Bool, Int) -> Void

    @State private var difficulty: LexiconDifficultyLevel
    @State private var topic: LexiconTopicPack
    @State private var story: StoryLoomState
    @State private var selectedBlankIndex: Int = 0
    @State private var syllable: SyllableBloomState
    @State private var soundTwin: SoundTwinState
    @State private var firstPickedTileID: Int?
    @State private var speakTilesOnTap: Bool = true
    @State private var compass: CompassTrailState
    @State private var rebus: PictureRebusState

    @State private var hintMessage: String?
    @State private var startDate = Date()
    @State private var showRules = false
    @State private var lookupTerm: String?
    @State private var reportedWonStage: Int?
    @State private var completionSummary: LexiconStageCompletionSummary?
    @State private var showCompletionBanner = false
    @State private var bannerPulse = false
    @State private var advanceTask: Task<Void, Never>?

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("lexicon_theme") private var themeRaw = LexiconBoardTheme.editorialIvory.rawValue
    @AppStorage("lexicon_large_print") private var largePrint = false
    private var theme: LexiconBoardTheme { LexiconBoardTheme(rawValue: themeRaw) ?? .editorialIvory }

    public init(
        entry: LexiconGameEntry,
        initialStage: Int = 1,
        difficulty: LexiconDifficultyLevel = .intermediate,
        topic: LexiconTopicPack = .all,
        onResult: @escaping (Int, Bool, Int) -> Void
    ) {
        self.entry = entry
        self.initialStage = initialStage
        self.onResult = onResult
        _difficulty = State(initialValue: difficulty)
        _topic = State(initialValue: topic)
        _story = State(initialValue: StoryLoomState.make(stage: initialStage, difficulty: difficulty, topic: topic, maxStages: entry.maxStages))
        _syllable = State(initialValue: SyllableBloomState.make(stage: initialStage, difficulty: difficulty, topic: topic, maxStages: entry.maxStages))
        _soundTwin = State(initialValue: SoundTwinState.make(stage: initialStage, difficulty: difficulty, topic: topic, maxStages: entry.maxStages))
        _compass = State(initialValue: CompassTrailState.make(stage: initialStage, difficulty: difficulty, topic: topic, maxStages: entry.maxStages))
        _rebus = State(initialValue: PictureRebusState.make(stage: initialStage, difficulty: difficulty, topic: topic, maxStages: entry.maxStages))
    }

    private var currentStage: Int {
        switch entry.id {
        case "story_loom_blanks": story.stage
        case "syllable_bloom_builder": syllable.stage
        case "sound_twin_echo": soundTwin.stage
        case "compass_word_maze": compass.stage
        default: rebus.stage
        }
    }

    private var currentWon: Bool {
        switch entry.id {
        case "story_loom_blanks": story.won
        case "syllable_bloom_builder": syllable.won
        case "sound_twin_echo": soundTwin.won
        case "compass_word_maze": compass.won
        default: rebus.won
        }
    }

    private var currentStatus: String {
        if let hintMessage { return hintMessage }
        switch entry.id {
        case "story_loom_blanks":
            if story.won { return "Story Complete! Tap Read Story Aloud or advance to Stage \(min(entry.maxStages, currentStage + 1))." }
            let filled = story.blanks.filter { $0.placedWord != nil }.count
            return story.lastNotice ?? "\(story.topicLabel) • Filled \(filled)/\(story.blanks.count) story blanks"
        case "syllable_bloom_builder":
            if syllable.won { return "Full Bloom! All \(syllable.targetWords.count) syllable words solved." }
            return syllable.lastNotice ?? "\(syllable.topicLabel) • Bloomed \(syllable.foundWords.count)/\(syllable.targetWords.count) words"
        case "sound_twin_echo":
            if soundTwin.won { return "All \(soundTwin.totalPairs) Sound Twins matched in \(soundTwin.attempts) tries!" }
            return soundTwin.lastNotice ?? "\(soundTwin.topicLabel) • Matched \(soundTwin.matchedPairs)/\(soundTwin.totalPairs) rhyming pairs"
        case "compass_word_maze":
            if compass.won { return "Trail Complete! Every letter gem collected." }
            let nextWord = compass.currentTargetWord ?? ""
            let nextCh = compass.nextExpectedLetter ?? ""
            return compass.lastNotice ?? "Steer to '\(nextCh)' for \(nextWord) (\(compass.completedWords.count)/\(compass.targetWords.count) words)"
        default:
            if rebus.won { return "All \(rebus.items.count) Picture Clues cracked!" }
            let solved = rebus.items.filter(\.solved).count
            return rebus.lastNotice ?? "Riddle \(rebus.currentIndex + 1) of \(rebus.items.count) • Solved \(solved)/\(rebus.items.count)"
        }
    }

    private var activeUndoHandler: (() -> Void)? {
        switch entry.id {
        case "story_loom_blanks": return { _ = story.undo() }
        case "syllable_bloom_builder": return { _ = syllable.undoPetal() }
        case "compass_word_maze": return { _ = compass.undo() }
        case "picture_rebus_forge": return { _ = rebus.undoLetter() }
        default: return nil
        }
    }

    public var body: some View {
        ZStack(alignment: .top) {
        ScrollView {
            VStack(spacing: 14) {
                LexiconGameplayHUD(
                    title: entry.name,
                    stage: currentStage,
                    maxStages: entry.maxStages,
                    status: currentStatus,
                    difficulty: $difficulty,
                    topic: $topic,
                    onPrevStage: { reload(stage: max(1, currentStage - 1)) },
                    onNextStage: { reload(stage: min(entry.maxStages, currentStage + 1)) },
                    onNew: { reload(stage: currentStage) },
                    onUndo: activeUndoHandler,
                    onHint: { triggerHint() },
                    onSpeak: { speakCurrentContext() },
                    onGuide: { showRules = true }
                )
                .onChange(of: difficulty) { _, _ in reload(stage: currentStage) }
                .onChange(of: topic) { _, _ in reload(stage: currentStage) }

                activeGameBody
                    .frame(maxWidth: 660)
                    .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .allowsHitTesting(!showCompletionBanner)
        if showCompletionBanner, let completionSummary {
            LexiconStageCompletionBanner(summary: completionSummary, isPulsing: bannerPulse) {
                advanceFromBanner()
            }
            .padding(.top, 12)
            .zIndex(2)
            .transition(.move(edge: .top).combined(with: .opacity))
        }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.82), value: showCompletionBanner)
        .onChange(of: currentWon) { _, won in
            if won { finish(won: true) }
        }
        .onDisappear {
            advanceTask?.cancel()
            advanceTask = nil
        }
        .sheet(isPresented: $showRules) { LexiconRulesGuideSheet(entry: entry) }
        #if canImport(UIKit)
        .sheet(isPresented: Binding(
            get: { lookupTerm != nil },
            set: { isPresented in if !isPresented { lookupTerm = nil } }
        )) {
            LexiconAppleDictionarySheet(term: lookupTerm ?? "")
        }
        #endif
    }

    @ViewBuilder
    private var activeGameBody: some View {
        switch entry.id {
        case "story_loom_blanks": storyLoomView
        case "syllable_bloom_builder": syllableBloomView
        case "sound_twin_echo": soundTwinView
        case "compass_word_maze": compassTrailView
        default: pictureRebusView
        }
    }

    // MARK: - 21. Story Loom

    private var storyLoomView: some View {
        VStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label(story.title, systemImage: "book.pages.fill")
                        .font(largePrint ? .title2.bold() : .title3.bold())
                    Spacer()
                    Button {
                        LexiconAppleAICoach.shared.speak(story.completedStoryText)
                    } label: {
                        Label("Read Story", systemImage: "speaker.wave.2.circle.fill")
                    }
                    .buttonStyle(LexiconSecondaryButtonStyle(tint: LexiconDesignTokens.accentBrandLight))
                }

                // Flowing story prose + clickable blank chips
                VStack(alignment: .leading, spacing: 10) {
                    Text(attributedStoryDisplay())
                        .font(.system(size: largePrint ? 21 : 18, weight: .regular, design: .serif))
                        .lineSpacing(8)
                        .fixedSize(horizontal: false, vertical: true)

                    // Explicit large tap targets for each numbered blank slot (WCAG >= 48pt)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 138), spacing: 8)], spacing: 8) {
                        ForEach(story.blanks) { blank in
                            let isSelected = selectedBlankIndex == blank.id
                            HStack(spacing: 4) {
                                Button {
                                    if selectedBlankIndex == blank.id && blank.placedWord != nil && !story.won {
                                        story.clearBlank(blank.id)
                                    } else {
                                        selectedBlankIndex = blank.id
                                    }
                                } label: {
                                    HStack(spacing: 6) {
                                        Text("#\(blank.id + 1)")
                                            .font(.caption.weight(.black))
                                            .padding(.horizontal, 6).padding(.vertical, 2)
                                            .background(Capsule().fill(isSelected ? LexiconDesignTokens.accentGold : Color.secondary.opacity(0.25)))
                                            .foregroundStyle(isSelected ? .white : .primary)
                                        Text(blank.placedWord ?? "Tap Word")
                                            .font(largePrint ? .body.bold() : .subheadline.bold())
                                            .foregroundStyle(blank.placedWord != nil ? LexiconDesignTokens.accentEmerald : .secondary)
                                        Spacer(minLength: 0)
                                    }
                                    .padding(.horizontal, 10)
                                    .frame(minHeight: LexiconDesignTokens.minTapTarget)
                                }
                                .buttonStyle(.plain)

                                if story.won, let placed = blank.placedWord {
                                    Button {
                                        lookupTerm = placed
                                    } label: {
                                        Image(systemName: "character.book.closed")
                                            .font(.caption.bold())
                                            .frame(width: 36, height: LexiconDesignTokens.minTapTarget)
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel("Define \(placed)")
                                }
                            }
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(isSelected ? LexiconDesignTokens.accentGold.opacity(0.18) : Color.secondary.opacity(0.10))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .strokeBorder(isSelected ? LexiconDesignTokens.accentGold : Color.secondary.opacity(0.35), lineWidth: isSelected ? 2.4 : 1)
                                    )
                            )
                        }
                    }
                }
            }
            .padding(16)
            .background(LexiconBoardBackdrop(theme: theme))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color.secondary.opacity(0.24), lineWidth: 1))

            if selectedBlankIndex < story.blanks.count {
                let activeBlank = story.blanks[selectedBlankIndex]
                Text("Slot #\(activeBlank.id + 1) Clue (\(activeBlank.answer.count) letters): \(activeBlank.hint)")
                    .font(largePrint ? .body.weight(.semibold) : .subheadline.weight(.semibold))
                    .foregroundStyle(LexiconDesignTokens.accentGold)
            }

            // Sculpted Word Loom Chip Dock
            LazyVGrid(columns: [GridItem(.adaptive(minimum: largePrint ? 132 : 112), spacing: 10)], spacing: 10) {
                ForEach(story.wordBank, id: \.self) { word in
                    let used = story.usedWords.contains(word)
                    Button {
                        if story.place(word, intoBlank: selectedBlankIndex) {
                            LexiconAppleAICoach.shared.playSoftFeedback(success: true)
                            if story.won {
                                finish(won: true)
                            } else if let nextEmpty = story.blanks.first(where: { $0.placedWord == nil }) {
                                selectedBlankIndex = nextEmpty.id
                            }
                        }
                    } label: {
                        Text(word)
                            .font(.system(size: largePrint ? 19 : 16, weight: .bold, design: .rounded))
                            .frame(maxWidth: .infinity, minHeight: LexiconDesignTokens.minTapTarget)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(used ? Color.secondary.opacity(0.14) : LexiconDesignTokens.accentBrandLight.opacity(0.15))
                                    .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(used ? Color.clear : LexiconDesignTokens.accentBrandLight.opacity(0.5), lineWidth: 1.5))
                            )
                            .foregroundStyle(used ? .secondary : .primary)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func attributedStoryDisplay() -> String {
        var out = ""
        for i in 0..<story.blanks.count {
            out += story.segments[i]
            let b = story.blanks[i]
            if let word = b.placedWord {
                out += "[\(i + 1): \(word)]"
            } else {
                out += "[____ #\(i + 1)]"
            }
        }
        if let tail = story.segments.last { out += tail }
        return out
    }

    // MARK: - 22. Syllable Bloom

    private var syllableBloomView: some View {
        VStack(spacing: 14) {
            // Target Flower Words Checklist
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 155), spacing: 8)], spacing: 8) {
                ForEach(syllable.targetWords, id: \.self) { word in
                    let solved = syllable.foundWords.contains(word)
                    HStack(spacing: 6) {
                        Image(systemName: solved ? "checkmark.seal.fill" : "sparkles")
                            .foregroundStyle(solved ? LexiconDesignTokens.accentEmerald : LexiconDesignTokens.accentGold)
                        if solved {
                            Text(word)
                                .font(largePrint ? .body.bold() : .subheadline.bold())
                            Spacer()
                            Button {
                                LexiconAppleAICoach.shared.speak(word.lowercased())
                            } label: {
                                Image(systemName: "speaker.wave.1.fill").font(.caption)
                            }
                            Button {
                                lookupTerm = word
                            } label: {
                                Image(systemName: "book.closed").font(.caption)
                            }
                        } else {
                            Text("\(word.count) letters • \(String(word.prefix(1)))...")
                                .font(largePrint ? .subheadline.weight(.semibold) : .caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            Spacer()
                        }
                    }
                    .padding(.horizontal, 10)
                    .frame(minHeight: LexiconDesignTokens.minTapTarget)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(solved ? LexiconDesignTokens.accentEmerald.opacity(0.20) : Color.secondary.opacity(0.10))
                    )
                }
            }

            // Bloom Assembling Tray
            VStack(spacing: 10) {
                Text(syllable.draftWord.isEmpty ? "Tap 2 or 3 syllable petals below" : syllable.draftWord)
                    .font(.system(size: largePrint ? 28 : 24, weight: .black, design: .rounded))
                    .foregroundStyle(syllable.draftWord.isEmpty ? Color.secondary : LexiconDesignTokens.accentGold)
                    .frame(maxWidth: .infinity, minHeight: 58)
                    .background(RoundedRectangle(cornerRadius: 14).fill(Color.secondary.opacity(0.12)))

                HStack(spacing: 8) {
                    Button("Clear") { syllable.clearDraft() }
                        .buttonStyle(LexiconSecondaryButtonStyle())
                    Button("Shuffle Petals") {
                        withAnimation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.8)) {
                            syllable.shuffleAvailablePetals()
                        }
                    }
                    .buttonStyle(LexiconSecondaryButtonStyle(tint: LexiconDesignTokens.accentGold))
                    Button("Bloom Word") {
                        if let word = syllable.submitDraft() {
                            LexiconAppleAICoach.shared.playSoftFeedback(success: true)
                            LexiconAppleAICoach.shared.speak(word.lowercased())
                            if syllable.won { finish(won: true) }
                        } else {
                            LexiconAppleAICoach.shared.playSoftFeedback(success: false)
                        }
                    }
                    .buttonStyle(LexiconPrimaryButtonStyle(tint: LexiconDesignTokens.accentEmerald))
                    .disabled(syllable.draftWord.isEmpty)
                }
            }
            .padding(14)
            .background(LexiconBoardBackdrop(theme: theme))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color.secondary.opacity(0.24), lineWidth: 1))

            // Botanical Syllable Petals Grid
            LazyVGrid(columns: [GridItem(.adaptive(minimum: largePrint ? 110 : 94), spacing: 10)], spacing: 10) {
                ForEach(syllable.petals) { petal in
                    let inDraft = syllable.draftPetalIDs.contains(petal.id)
                    Button {
                        syllable.togglePetal(id: petal.id)
                    } label: {
                        Text(petal.text)
                            .font(.system(size: largePrint ? 22 : 18, weight: .heavy, design: .rounded))
                            .frame(maxWidth: .infinity, minHeight: 56)
                            .background(
                                Capsule()
                                    .fill(petal.used
                                          ? LexiconDesignTokens.accentEmerald.opacity(0.18)
                                          : (inDraft ? LexiconDesignTokens.accentGold : Color.secondary.opacity(0.15)))
                                    .overlay(Capsule().strokeBorder(inDraft ? LexiconDesignTokens.accentGoldBright : Color.secondary.opacity(0.35), lineWidth: inDraft ? 2.5 : 1))
                            )
                            .foregroundStyle(inDraft ? .white : (petal.used ? .secondary : .primary))
                    }
                    .buttonStyle(.plain)
                    .disabled(petal.used)
                    .opacity(petal.used ? 0.55 : 1)
                }
            }
        }
    }

    // MARK: - 23. Rhyme & Sound Twins

    private var soundTwinView: some View {
        VStack(spacing: 12) {
            HStack {
                Toggle("Speak Tile on Tap", isOn: $speakTilesOnTap)
                    .toggleStyle(.button)
                    .buttonStyle(LexiconSecondaryButtonStyle(tint: speakTilesOnTap ? LexiconDesignTokens.accentEmerald : .secondary))
                Spacer()
                Text("Attempts: \(soundTwin.attempts)")
                    .font(.subheadline.bold().monospacedDigit())
                    .foregroundStyle(.secondary)
            }

            LazyVGrid(columns: [GridItem(.adaptive(minimum: largePrint ? 150 : 126), spacing: 10)], spacing: 10) {
                ForEach(soundTwin.tiles) { tile in
                    let isSelected = firstPickedTileID == tile.id
                    Button {
                        if speakTilesOnTap { LexiconAppleAICoach.shared.speak(tile.word.lowercased()) }
                        if let first = firstPickedTileID {
                            if first == tile.id {
                                firstPickedTileID = nil
                            } else {
                                let ok = soundTwin.pairTiles(firstID: first, secondID: tile.id)
                                LexiconAppleAICoach.shared.playSoftFeedback(success: ok)
                                firstPickedTileID = nil
                                if soundTwin.won { finish(won: true) }
                            }
                        } else {
                            firstPickedTileID = tile.id
                        }
                    } label: {
                        VStack(spacing: 4) {
                            Text(tile.word)
                                .font(.system(size: largePrint ? 23 : 19, weight: .black, design: .rounded))
                            if tile.matched {
                                Text("\(tile.symbol) \(tile.familyTag)")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(LexiconDesignTokens.accentEmerald)
                            } else if isSelected {
                                Text("1st Pick")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.white)
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 68)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(tile.matched
                                      ? LexiconDesignTokens.accentEmerald.opacity(0.20)
                                      : (isSelected ? LexiconDesignTokens.accentGold : Color.secondary.opacity(0.14)))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .strokeBorder(tile.matched ? LexiconDesignTokens.accentEmerald : (isSelected ? LexiconDesignTokens.accentGoldBright : Color.secondary.opacity(0.35)), lineWidth: isSelected || tile.matched ? 2.5 : 1)
                                )
                        )
                        .foregroundStyle(isSelected ? .white : .primary)
                        .animation(reduceMotion ? nil : .spring(response: 0.25, dampingFraction: 0.8), value: tile.matched)
                    }
                    .buttonStyle(.plain)
                    .disabled(tile.matched)
                }
            }
            .padding(12)
            .background(LexiconBoardBackdrop(theme: theme))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color.secondary.opacity(0.24), lineWidth: 1))
        }
    }

    // MARK: - 24. Compass Word Trail

    private var compassTrailView: some View {
        VStack(spacing: 12) {
            // Target Word Sequence Header
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(Array(compass.targetWords.enumerated()), id: \.offset) { idx, word in
                        let isDone = idx < compass.wordIndex
                        let isActive = idx == compass.wordIndex
                        HStack(spacing: 4) {
                            if isDone {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(LexiconDesignTokens.accentEmerald)
                            }
                            let chars = Array(word)
                            ForEach(Array(chars.enumerated()), id: \.offset) { ci, ch in
                                let collected = isDone || (isActive && ci < compass.letterIndex)
                                let isNext = isActive && ci == compass.letterIndex
                                Text(String(ch))
                                    .font(.system(size: largePrint ? 20 : 17, weight: .black, design: .rounded))
                                    .padding(.horizontal, 5).padding(.vertical, 2)
                                    .background(RoundedRectangle(cornerRadius: 5).fill(collected ? LexiconDesignTokens.accentEmerald : (isNext ? LexiconDesignTokens.accentGold : Color.clear)))
                                    .foregroundStyle((collected || isNext) ? Color.white : Color.primary)
                            }
                        }
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color.secondary.opacity(0.12)))
                    }
                }
            }

            // Scenic Maze Grid (Tap adjacent square OR use D-Pad below)
            GeometryReader { geo in
                let n = compass.gridSize
                let side = min(geo.size.width, geo.size.height)
                let cell = (side - 16) / CGFloat(n)
                VStack(spacing: 3) {
                    ForEach(0..<n, id: \.self) { r in
                        HStack(spacing: 3) {
                            ForEach(0..<n, id: \.self) { c in
                                let coord = CellCoord(r, c)
                                let isHere = compass.currentPos == coord
                                let isWall = compass.walls.contains(coord)
                                let letter = compass.letterAt[coord]
                                let isCollected = compass.collectedCoords.contains(coord)
                                let isNextTarget = !isCollected && letter != nil && letter == compass.nextExpectedLetter
                                let onTrail = compass.trail.contains(coord)
                                Button {
                                    if compass.stepToNeighbor(coord) {
                                        LexiconAppleAICoach.shared.playSoftFeedback(success: true)
                                        if compass.won { finish(won: true) }
                                    }
                                } label: {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(
                                                isWall ? Color(red: 0.22, green: 0.24, blue: 0.28) :
                                                isHere ? LexiconDesignTokens.accentGold :
                                                isCollected ? LexiconDesignTokens.accentEmerald.opacity(0.32) :
                                                onTrail ? LexiconDesignTokens.accentBrandLight.opacity(0.14) :
                                                Color.secondary.opacity(0.14)
                                            )
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 8)
                                                    .strokeBorder(isNextTarget ? LexiconDesignTokens.accentGoldBright : Color.clear, lineWidth: 2.5)
                                            )
                                        if isWall {
                                            Image(systemName: "mountain.2.fill")
                                                .font(.system(size: cell * 0.42))
                                                .foregroundStyle(.white.opacity(0.65))
                                        } else if isHere {
                                            Image(systemName: "safari.fill")
                                                .font(.system(size: cell * 0.54))
                                                .foregroundStyle(.white)
                                        } else if let letter {
                                            Text(letter)
                                                .font(.system(size: max(16, cell * 0.48), weight: .black, design: .rounded))
                                                .foregroundStyle(isCollected ? LexiconDesignTokens.accentEmerald : .primary)
                                        } else if onTrail {
                                            Circle()
                                                .fill(LexiconDesignTokens.accentBrandLight.opacity(0.45))
                                                .frame(width: 8, height: 8)
                                        }
                                    }
                                    .frame(width: cell - 3, height: cell - 3)
                                }
                                .buttonStyle(.plain)
                                .disabled(isWall)
                            }
                        }
                    }
                }
                .padding(8)
                .background(LexiconBoardBackdrop(theme: theme))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color.secondary.opacity(0.24), lineWidth: 1))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(height: 360)

            // Ergonomic Large-Button Compass D-Pad (Senior & Kid Touch-Friendly)
            VStack(spacing: 6) {
                Button { steer(-1, 0) } label: {
                    Label("North", systemImage: "arrow.up.circle.fill")
                        .frame(width: 140, height: LexiconDesignTokens.minTapTarget)
                }
                .buttonStyle(LexiconSecondaryButtonStyle(tint: LexiconDesignTokens.accentBrandLight))

                HStack(spacing: 14) {
                    Button { steer(0, -1) } label: {
                        Label("West", systemImage: "arrow.left.circle.fill")
                            .frame(width: 130, height: LexiconDesignTokens.minTapTarget)
                    }
                    .buttonStyle(LexiconSecondaryButtonStyle(tint: LexiconDesignTokens.accentBrandLight))

                    Button { steer(0, 1) } label: {
                        Label("East", systemImage: "arrow.right.circle.fill")
                            .frame(width: 130, height: LexiconDesignTokens.minTapTarget)
                    }
                    .buttonStyle(LexiconSecondaryButtonStyle(tint: LexiconDesignTokens.accentBrandLight))
                }

                Button { steer(1, 0) } label: {
                    Label("South", systemImage: "arrow.down.circle.fill")
                        .frame(width: 140, height: LexiconDesignTokens.minTapTarget)
                }
                .buttonStyle(LexiconSecondaryButtonStyle(tint: LexiconDesignTokens.accentBrandLight))
            }
        }
    }

    private func steer(_ dr: Int, _ dc: Int) {
        if compass.step(dr: dr, dc: dc) {
            LexiconAppleAICoach.shared.playSoftFeedback(success: true)
            if compass.won { finish(won: true) }
        }
    }

    // MARK: - 25. Picture Clue Rebus

    private var pictureRebusView: some View {
        VStack(spacing: 14) {
            // Clue progress pills
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(rebus.items) { item in
                        let active = item.id == rebus.currentIndex
                        Button {
                            rebus.selectItem(at: item.id)
                        } label: {
                            HStack(spacing: 4) {
                                Text("Clue \(item.id + 1)")
                                if item.solved {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(LexiconDesignTokens.accentEmerald)
                                }
                            }
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .frame(minHeight: LexiconDesignTokens.minTapTarget)
                            .background(RoundedRectangle(cornerRadius: 10).fill(active ? LexiconDesignTokens.accentGold : (item.solved ? LexiconDesignTokens.accentEmerald.opacity(0.20) : Color.secondary.opacity(0.12))))
                            .foregroundStyle(active ? .white : .primary)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if let current = rebus.currentItem {
                VStack(spacing: 12) {
                    HStack(spacing: 14) {
                        let showWordLabels = rebus.challengeProfile.targetSignature.scaffolding > 0.55
                        rebusPlaque(emoji: current.leftEmoji, label: showWordLabels ? current.leftLabel : "\(current.leftLabel.prefix(1))...")
                        Image(systemName: "plus.circle.fill")
                            .font(.title)
                            .foregroundStyle(LexiconDesignTokens.accentGold)
                        rebusPlaque(emoji: current.rightEmoji, label: showWordLabels ? current.rightLabel : "\(current.rightLabel.prefix(1))...")
                    }

                    Text("\(current.riddleHint) (\(current.answer.count) letters)")
                        .font(largePrint ? .title3.weight(.semibold) : .headline)
                        .multilineTextAlignment(.center)
                }
                .padding(16)
                .frame(maxWidth: .infinity)
                .background(LexiconBoardBackdrop(theme: theme))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color.secondary.opacity(0.24), lineWidth: 1))

                // Draft word display
                Text(rebus.draftWord.isEmpty ? String(repeating: "_ ", count: current.answer.count) : rebus.draftWord)
                    .font(.system(size: largePrint ? 28 : 24, weight: .black, design: .monospaced))
                    .foregroundStyle(rebus.draftWord.isEmpty ? .secondary : LexiconDesignTokens.accentBrandLight)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.secondary.opacity(0.12)))

                // Sculpted Letter Tiles for this riddle
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 54), spacing: 8)], spacing: 8) {
                    ForEach(Array(rebus.letterPool.enumerated()), id: \.offset) { idx, letter in
                        let picked = rebus.pickedPoolIndices.contains(idx)
                        Button {
                            rebus.togglePoolLetter(at: idx)
                        } label: {
                            Text(letter)
                                .font(.system(size: largePrint ? 23 : 20, weight: .black, design: .rounded))
                                .frame(width: 52, height: 52)
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(picked ? LexiconDesignTokens.accentGold : Color.secondary.opacity(0.16))
                                )
                                .foregroundStyle(picked ? .white : .primary)
                        }
                        .buttonStyle(.plain)
                    }
                }

                HStack(spacing: 10) {
                    Button("Clear") { rebus.clearDraft() }
                        .buttonStyle(LexiconSecondaryButtonStyle())
                    Button("Solve Riddle") {
                        let solvedWord = rebus.draftWord
                        if rebus.submitCurrent() {
                            LexiconAppleAICoach.shared.playSoftFeedback(success: true)
                            LexiconAppleAICoach.shared.speak(solvedWord.lowercased())
                            if rebus.won { finish(won: true) }
                        } else {
                            LexiconAppleAICoach.shared.playSoftFeedback(success: false)
                        }
                    }
                    .buttonStyle(LexiconPrimaryButtonStyle(tint: LexiconDesignTokens.accentEmerald))
                    .disabled(rebus.draftWord.isEmpty)
                }
            }
        }
    }

    private func rebusPlaque(emoji: String, label: String) -> some View {
        VStack(spacing: 4) {
            Text(emoji)
                .font(.system(size: largePrint ? 60 : 52))
            Text(label)
                .font(.caption.bold())
                .foregroundStyle(.secondary)
        }
        .frame(width: 118, height: 112)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(colorScheme == .dark ? Color.white.opacity(0.08) : Color.white.opacity(0.90))
                .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(LexiconDesignTokens.accentGold.opacity(0.6), lineWidth: 1.5))
        )
        .accessibilityLabel(label)
    }

    // MARK: - Helpers

    private func speakCurrentContext() {
        switch entry.id {
        case "story_loom_blanks":
            LexiconAppleAICoach.shared.speak(story.completedStoryText)
        case "syllable_bloom_builder":
            LexiconAppleAICoach.shared.speak(syllable.draftWord.isEmpty ? currentStatus : syllable.draftWord)
        case "sound_twin_echo":
            LexiconAppleAICoach.shared.speak(currentStatus)
        case "compass_word_maze":
            let nextWord = compass.currentTargetWord ?? ""
            let nextCh = compass.nextExpectedLetter ?? ""
            LexiconAppleAICoach.shared.speak("Find letter \(nextCh) for word \(nextWord).")
        default:
            if let cur = rebus.currentItem {
                LexiconAppleAICoach.shared.speak("\(cur.leftLabel) plus \(cur.rightLabel). \(cur.riddleHint)")
            }
        }
    }

    private func triggerHint() {
        switch entry.id {
        case "story_loom_blanks":
            if let blank = story.blanks.first(where: { $0.placedWord != $0.answer }) {
                selectedBlankIndex = blank.id
                hintMessage = LexiconAppleAICoach.shared.semanticNudge(for: blank.answer, category: story.topicLabel)
            }
        case "syllable_bloom_builder":
            if let rem = syllable.targetWords.first(where: { !syllable.foundWords.contains($0) }) {
                hintMessage = LexiconAppleAICoach.shared.semanticNudge(for: rem, category: syllable.topicLabel)
            }
        case "sound_twin_echo":
            if let openTile = soundTwin.tiles.first(where: { !$0.matched }) {
                hintMessage = "Coach: Look for the rhyming twin of '\(openTile.word)' ending in \(openTile.familyTag)."
            }
        case "compass_word_maze":
            if let nextCh = compass.nextExpectedLetter {
                let candidates = compass.letterAt
                    .filter { $0.value == nextCh && !compass.collectedCoords.contains($0.key) }
                    .map(\.key)
                    .sorted { a, b in
                        let da = abs(a.r - compass.currentPos.r) + abs(a.c - compass.currentPos.c)
                        let db = abs(b.r - compass.currentPos.r) + abs(b.c - compass.currentPos.c)
                        return da == db ? (a.r == b.r ? a.c < b.c : a.r < b.r) : da < db
                    }
                if let target = candidates.first {
                    let ns = target.r < compass.currentPos.r ? "North" : (target.r > compass.currentPos.r ? "South" : "")
                    let ew = target.c < compass.currentPos.c ? "West" : (target.c > compass.currentPos.c ? "East" : "")
                    let dir = [ns, ew].filter { !$0.isEmpty }.joined(separator: "-")
                    hintMessage = "Coach: Letter '\(nextCh)' lies \(dir.isEmpty ? "right beside you" : dir) of your compass."
                }
            }
        default:
            if let cur = rebus.currentItem {
                hintMessage = "Coach: Picture 1 = \(cur.leftLabel) + Picture 2 = \(cur.rightLabel)."
            }
        }
    }

    private func finish(won: Bool) {
        guard !won || reportedWonStage != currentStage else { return }
        let elapsed = max(1, Int(Date().timeIntervalSince(startDate)))
        if won {
            reportedWonStage = currentStage
            onResult(currentStage, true, elapsed)
            let nextStage = currentStage < entry.maxStages ? currentStage + 1 : nil
            completionSummary = LexiconStageCompletionSummary(
                gameName: entry.name,
                stage: currentStage,
                maximumStage: entry.maxStages,
                elapsedSeconds: elapsed,
                nextStage: nextStage
            )
            bannerPulse = false
            withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                showCompletionBanner = true
            }
            advanceTask?.cancel()
            advanceTask = Task { @MainActor in
                if !reduceMotion {
                    withAnimation(.easeInOut(duration: 0.28).repeatCount(6, autoreverses: true)) {
                        bannerPulse = true
                    }
                }
                do {
                    try await Task.sleep(for: .seconds(2.4))
                } catch {
                    return
                }
                guard !Task.isCancelled else { return }
                advanceFromBanner()
            }
        } else {
            onResult(currentStage, false, elapsed)
        }
    }

    private func advanceFromBanner() {
        let nextStage = completionSummary?.nextStage
        advanceTask?.cancel()
        advanceTask = nil
        withAnimation(.easeOut(duration: 0.2)) {
            showCompletionBanner = false
            bannerPulse = false
        }
        if let nextStage {
            reload(stage: nextStage)
        }
    }

    private func reload(stage s: Int) {
        advanceTask?.cancel()
        advanceTask = nil
        showCompletionBanner = false
        bannerPulse = false
        completionSummary = nil
        reportedWonStage = nil
        hintMessage = nil
        startDate = Date()
        firstPickedTileID = nil
        selectedBlankIndex = 0
        switch entry.id {
        case "story_loom_blanks": story = StoryLoomState.make(stage: s, difficulty: difficulty, topic: topic, maxStages: entry.maxStages)
        case "syllable_bloom_builder": syllable = SyllableBloomState.make(stage: s, difficulty: difficulty, topic: topic, maxStages: entry.maxStages)
        case "sound_twin_echo": soundTwin = SoundTwinState.make(stage: s, difficulty: difficulty, topic: topic, maxStages: entry.maxStages)
        case "compass_word_maze": compass = CompassTrailState.make(stage: s, difficulty: difficulty, topic: topic, maxStages: entry.maxStages)
        default: rebus = PictureRebusState.make(stage: s, difficulty: difficulty, topic: topic, maxStages: entry.maxStages)
        }
    }
}
