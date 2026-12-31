import Foundation

public struct LexiconChallengeFeatureWeights: Codable, Equatable, Sendable {
    public let reasoningDepth: Double
    public let branchingSearch: Double
    public let constraintDensity: Double
    public let memorySequenceLoad: Double
    public let scaffolding: Double

    public init(
        reasoningDepth: Double,
        branchingSearch: Double,
        constraintDensity: Double,
        memorySequenceLoad: Double,
        scaffolding: Double
    ) {
        self.reasoningDepth = Self.normalizedWeight(reasoningDepth)
        self.branchingSearch = Self.normalizedWeight(branchingSearch)
        self.constraintDensity = Self.normalizedWeight(constraintDensity)
        self.memorySequenceLoad = Self.normalizedWeight(memorySequenceLoad)
        self.scaffolding = Self.normalizedWeight(scaffolding)
    }

    fileprivate var total: Double {
        reasoningDepth + branchingSearch + constraintDensity + memorySequenceLoad + scaffolding
    }

    private static func normalizedWeight(_ value: Double) -> Double {
        guard value.isFinite else { return 0 }
        return min(max(value, 0), 1)
    }
}

public struct LexiconChallengeSignature: Codable, Equatable, Sendable {
    public let reasoningDepth: Double
    public let branchingSearch: Double
    public let constraintDensity: Double
    public let memorySequenceLoad: Double
    public let scaffolding: Double

    public init(
        reasoningDepth: Double,
        branchingSearch: Double,
        constraintDensity: Double,
        memorySequenceLoad: Double,
        scaffolding: Double
    ) {
        self.reasoningDepth = Self.normalizedFeature(reasoningDepth)
        self.branchingSearch = Self.normalizedFeature(branchingSearch)
        self.constraintDensity = Self.normalizedFeature(constraintDensity)
        self.memorySequenceLoad = Self.normalizedFeature(memorySequenceLoad)
        self.scaffolding = Self.normalizedFeature(scaffolding)
    }

    public var challengeIntensity: Double {
        (reasoningDepth + branchingSearch + constraintDensity + memorySequenceLoad + (1 - scaffolding)) / 5
    }

    private static func normalizedFeature(_ value: Double) -> Double {
        guard value.isFinite else { return 0 }
        return min(max(value, 0), 1)
    }
}

public struct LexiconChallengeCalibration: Codable, Equatable, Sendable {
    public let weights: LexiconChallengeFeatureWeights
    public let tolerance: Double

    public init(weights: LexiconChallengeFeatureWeights, tolerance: Double = 0.16) {
        self.weights = weights
        self.tolerance = tolerance.isFinite ? min(max(tolerance, 0.08), 0.30) : 0.16
    }

    public func score(_ signature: LexiconChallengeSignature) -> Double {
        let totalWeight = weights.total
        guard totalWeight > 0 else { return signature.challengeIntensity }

        let weightedScore =
            signature.reasoningDepth * weights.reasoningDepth
            + signature.branchingSearch * weights.branchingSearch
            + signature.constraintDensity * weights.constraintDensity
            + signature.memorySequenceLoad * weights.memorySequenceLoad
            + (1 - signature.scaffolding) * weights.scaffolding
        return min(max(weightedScore / totalWeight, 0), 1)
    }
}

public struct LexiconChallengeProfile: Codable, Equatable, Sendable {
    public let stage: Int
    public let maxStages: Int
    public let difficulty: LexiconDifficultyLevel
    public let normalizedStageProgress: Double
    public let targetSignature: LexiconChallengeSignature

    public static func make(
        stage: Int,
        difficulty: LexiconDifficultyLevel,
        maxStages: Int
    ) -> LexiconChallengeProfile {
        let safeMaxStages = max(maxStages, 1)
        let safeStage = min(max(stage, 1), safeMaxStages)
        let progress = safeMaxStages == 1
            ? 0
            : Double(safeStage - 1) / Double(safeMaxStages - 1)
        let difficultyLift: Double = switch difficulty {
        case .beginner: 0
        case .intermediate: 0.08
        case .expert: 0.16
        }
        let intensity = min(0.96, 0.12 + progress * 0.68 + difficultyLift)

        return LexiconChallengeProfile(
            stage: safeStage,
            maxStages: safeMaxStages,
            difficulty: difficulty,
            normalizedStageProgress: progress,
            targetSignature: LexiconChallengeSignature(
                reasoningDepth: 0.10 + intensity * 0.85,
                branchingSearch: 0.08 + intensity * 0.85,
                constraintDensity: 0.06 + intensity * 0.82,
                memorySequenceLoad: 0.10 + intensity * 0.75,
                scaffolding: 0.92 - intensity * 0.82
            )
        )
    }

    public func targetBand(using calibration: LexiconChallengeCalibration) -> ClosedRange<Double> {
        let center = calibration.score(targetSignature)
        return max(0, center - calibration.tolerance)...min(1, center + calibration.tolerance)
    }

    public func realizedSignature(
        reasoningDepth: Double,
        branchingSearch: Double,
        constraintDensity: Double,
        memorySequenceLoad: Double,
        scaffolding: Double
    ) -> LexiconChallengeSignature {
        let measured = LexiconChallengeSignature(
            reasoningDepth: reasoningDepth,
            branchingSearch: branchingSearch,
            constraintDensity: constraintDensity,
            memorySequenceLoad: memorySequenceLoad,
            scaffolding: scaffolding
        )
        return LexiconChallengeSignature(
            reasoningDepth: max(targetSignature.reasoningDepth, measured.reasoningDepth),
            branchingSearch: max(targetSignature.branchingSearch, measured.branchingSearch),
            constraintDensity: max(targetSignature.constraintDensity, measured.constraintDensity),
            memorySequenceLoad: max(targetSignature.memorySequenceLoad, measured.memorySequenceLoad),
            scaffolding: min(targetSignature.scaffolding, measured.scaffolding)
        )
    }

    public func contains(
        _ realizedSignature: LexiconChallengeSignature,
        using calibration: LexiconChallengeCalibration
    ) -> Bool {
        targetBand(using: calibration).contains(calibration.score(realizedSignature))
    }
}

public enum LexiconChallengeCalibrationRegistry {
    private static let specializations: [String: LexiconChallengeCalibration] = [
        "cryptic_crossword": calibration(reasoning: 0.34, branching: 0.16, constraints: 0.24, memory: 0.10, scaffolding: 0.16),
        "cipher_codeword": calibration(reasoning: 0.20, branching: 0.16, constraints: 0.36, memory: 0.20, scaffolding: 0.08),
        "rebus_relay_crossword": calibration(reasoning: 0.30, branching: 0.16, constraints: 0.28, memory: 0.12, scaffolding: 0.14),
        "meta_key_crossword": calibration(reasoning: 0.34, branching: 0.14, constraints: 0.18, memory: 0.22, scaffolding: 0.12),
        "twin_grid_interlock": calibration(reasoning: 0.22, branching: 0.26, constraints: 0.26, memory: 0.16, scaffolding: 0.10),
        "word_square_cross": calibration(reasoning: 0.24, branching: 0.18, constraints: 0.34, memory: 0.14, scaffolding: 0.10),
        "chain_link_crossword": calibration(reasoning: 0.30, branching: 0.18, constraints: 0.22, memory: 0.20, scaffolding: 0.10),
    ]

    private static let registry: [String: LexiconChallengeCalibration] = {
        var result: [String: LexiconChallengeCalibration] = [:]
        for entry in WordGameCatalog.shared.allGames {
            result[entry.id] = specializations[entry.id] ?? defaultCalibration(for: entry.pillar)
        }
        return result
    }()

    public static var registeredGameIDs: Set<String> { Set(registry.keys) }

    public static func calibration(for gameID: String) -> LexiconChallengeCalibration? {
        registry[gameID]
    }

    public static func calibration(for entry: LexiconGameEntry) -> LexiconChallengeCalibration? {
        calibration(for: entry.id)
    }

    private static func defaultCalibration(for pillar: LexiconPillar) -> LexiconChallengeCalibration {
        switch pillar {
        case .crosswordGrids:
            calibration(reasoning: 0.28, branching: 0.20, constraints: 0.28, memory: 0.12, scaffolding: 0.16)
        case .wordHunts:
            calibration(reasoning: 0.18, branching: 0.27, constraints: 0.12, memory: 0.27, scaffolding: 0.20)
        case .familyWorkshop:
            calibration(reasoning: 0.18, branching: 0.16, constraints: 0.12, memory: 0.32, scaffolding: 0.26)
        }
    }

    private static func calibration(
        reasoning: Double,
        branching: Double,
        constraints: Double,
        memory: Double,
        scaffolding: Double
    ) -> LexiconChallengeCalibration {
        LexiconChallengeCalibration(
            weights: LexiconChallengeFeatureWeights(
                reasoningDepth: reasoning,
                branchingSearch: branching,
                constraintDensity: constraints,
                memorySequenceLoad: memory,
                scaffolding: scaffolding
            )
        )
    }
}

public protocol LexiconChallengeReporting: Sendable {
    var stage: Int { get }
    var configuredDifficulty: LexiconDifficultyLevel? { get }
    var configuredMaxStages: Int? { get }
}

public extension LexiconChallengeReporting {
    var challengeProfile: LexiconChallengeProfile {
        .make(
            stage: stage,
            difficulty: configuredDifficulty ?? .intermediate,
            maxStages: configuredMaxStages ?? 10
        )
    }

    var realizedChallengeSignature: LexiconChallengeSignature {
        challengeProfile.targetSignature
    }
}
