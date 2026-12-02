enum MindDimension {
  logic,
  memory,
  intuition,
  precision,
  creativity,
  perception,
  numerical,
  spatial,
}

enum MindOrientation { analytical, exploratory, methodical }

enum ReadinessState { unknown, awakening, revealed }

/// Strict UI DTO boundary: never exposes raw scores, percentages, rank, or IQ.
class MindIdentityViewDto {
  final String personalityId;
  final String titleKey;
  final String philosophyKey;
  final String orientationKey;
  final ReadinessState readiness;
  final List<String> recommendationIds;

  const MindIdentityViewDto({
    required this.personalityId,
    required this.titleKey,
    required this.philosophyKey,
    required this.orientationKey,
    required this.readiness,
    required this.recommendationIds,
  });
}

class IdentityOutcomeRecord {
  final MindDimension dimension;
  final double performanceSignal; // q_p in [0.0, 100.0]
  final bool isQuickPlayAutoSelected;
  final bool isValidOpportunity;

  const IdentityOutcomeRecord({
    required this.dimension,
    required this.performanceSignal,
    required this.isQuickPlayAutoSelected,
    this.isValidOpportunity = true,
  });
}

class DimensionEvidence {
  final MindDimension dimension;
  final int qualifiedCount;
  final int validOpportunities;
  final double? performanceMean; // Null when denominator == 0 (never 0 score)
  final double? behavioralPreference; // Null when Quick Play-only

  const DimensionEvidence({
    required this.dimension,
    required this.qualifiedCount,
    required this.validOpportunities,
    required this.performanceMean,
    required this.behavioralPreference,
  });
}

class IdentityEvaluationResult {
  final MindIdentityViewDto viewDto;
  final MindDimension? winningDimension;
  final int consecutiveLeadCheckpoints;

  const IdentityEvaluationResult({
    required this.viewDto,
    required this.winningDimension,
    required this.consecutiveLeadCheckpoints,
  });
}

/// Geometria Mentis classifier (F-11..F-18, DVS-002 Ch. 21-22) enforcing:
/// - Coverage gate (>= 40 qualified outcomes, >= 5/dimension, >= 3 opportunities)
/// - Quick Play signal separation (auto-selected puzzles never increment V_d / X_d)
/// - Zero-denominator rule (0 denominator -> null unavailable evidence)
/// - Orientation mean excludes the primary dimension
/// - Hysteresis (>= 3.0 point margin across 2 consecutive checkpoints)
class GeometriaMentisClassifier {
  static const int minQualifiedOutcomes = 40;
  static const int minPerDimension = 5;
  static const int minValidOpportunities = 3;
  static const double hysteresisMargin = 3.0;
  static const int requiredConsecutiveCheckpoints = 2;

  static const Map<MindOrientation, List<MindDimension>> orientationGroups = {
    MindOrientation.analytical: [
      MindDimension.logic,
      MindDimension.numerical,
      MindDimension.spatial,
    ],
    MindOrientation.exploratory: [
      MindDimension.intuition,
      MindDimension.creativity,
      MindDimension.perception,
    ],
    MindOrientation.methodical: [MindDimension.memory, MindDimension.precision],
  };

  static const Map<MindDimension, List<String>> dimensionCodexMap = {
    MindDimension.logic: ['codex_01', 'codex_08'],
    MindDimension.memory: ['codex_06', 'codex_12'],
    MindDimension.intuition: ['codex_07', 'codex_15'],
    MindDimension.precision: ['codex_05', 'codex_19'],
    MindDimension.creativity: ['codex_18', 'codex_20'],
    MindDimension.perception: ['codex_04', 'codex_11'],
    MindDimension.numerical: ['codex_03', 'codex_10'],
    MindDimension.spatial: ['codex_01', 'codex_15'],
  };

  const GeometriaMentisClassifier();

  /// Recommends up to 2 Codices targeting dimensions with lowest evidence
  /// (or the dominant dimension once balanced).
  List<String> recommendCodexIds(
    List<DimensionEvidence> evidence, {
    MindDimension? fallbackDimension,
  }) {
    if (evidence.isEmpty) return const ['codex_01', 'codex_02'];
    final sortedByLowestCount = List<DimensionEvidence>.from(evidence)
      ..sort((a, b) {
        final c = a.qualifiedCount.compareTo(b.qualifiedCount);
        if (c != 0) return c;
        return MindDimension.values
            .indexOf(a.dimension)
            .compareTo(MindDimension.values.indexOf(b.dimension));
      });
    final targetDim = sortedByLowestCount.first.qualifiedCount < minPerDimension
        ? sortedByLowestCount.first.dimension
        : (fallbackDimension ?? sortedByLowestCount.first.dimension);
    return dimensionCodexMap[targetDim] ?? const ['codex_01', 'codex_02'];
  }

  List<DimensionEvidence> aggregateEvidence(
    List<IdentityOutcomeRecord> records,
  ) {
    final results = <DimensionEvidence>[];
    for (final dim in MindDimension.values) {
      final dimRecords = records.where((r) => r.dimension == dim).toList();
      final validOpps = dimRecords.where((r) => r.isValidOpportunity).length;
      final qCount = dimRecords.length;

      final double? qMean = qCount == 0
          ? null
          : dimRecords.fold<double>(
                  0.0,
                  (sum, r) => sum + r.performanceSignal,
                ) /
                qCount;

      final manualRecords = dimRecords
          .where((r) => !r.isQuickPlayAutoSelected)
          .toList();
      final double? vMean = manualRecords.isEmpty
          ? null
          : manualRecords.length.toDouble();

      results.add(
        DimensionEvidence(
          dimension: dim,
          qualifiedCount: qCount,
          validOpportunities: validOpps,
          performanceMean: qMean,
          behavioralPreference: vMean,
        ),
      );
    }
    return results;
  }

  bool meetsCoverageGate(List<DimensionEvidence> evidence) {
    final total = evidence.fold<int>(0, (sum, e) => sum + e.qualifiedCount);
    if (total < minQualifiedOutcomes) return false;
    for (final e in evidence) {
      if (e.qualifiedCount < minPerDimension) return false;
      if (e.validOpportunities < minValidOpportunities) return false;
    }
    return true;
  }

  /// Computes supporting orientation excluding [primaryDimension] per DVS-002 Ch. 21.
  MindOrientation resolveOrientation({
    required MindDimension primaryDimension,
    required List<DimensionEvidence> evidence,
  }) {
    final scoreByDim = <MindDimension, double>{
      for (final e in evidence)
        if (e.performanceMean != null) e.dimension: e.performanceMean!,
    };

    var bestOrientation = MindOrientation.analytical;
    var bestMean = -1.0;

    for (final entry in orientationGroups.entries) {
      final supporting = entry.value
          .where((d) => d != primaryDimension && scoreByDim.containsKey(d))
          .map((d) => scoreByDim[d]!)
          .toList();
      if (supporting.isEmpty) continue;
      final mean = supporting.reduce((a, b) => a + b) / supporting.length;
      if (mean > bestMean) {
        bestMean = mean;
        bestOrientation = entry.key;
      }
    }
    return bestOrientation;
  }

  IdentityEvaluationResult evaluateCheckpoint({
    required List<IdentityOutcomeRecord> records,
    required String? currentPersonalityId,
    required MindDimension? currentDimension,
    required MindDimension? pendingDimension,
    required int priorConsecutiveCheckpoints,
  }) {
    final evidence = aggregateEvidence(records);
    final total = evidence.fold<int>(0, (sum, e) => sum + e.qualifiedCount);

    if (total == 0) {
      return const IdentityEvaluationResult(
        viewDto: MindIdentityViewDto(
          personalityId: 'undetermined',
          titleKey: 'identity.unknown.title',
          philosophyKey: 'identity.unknown.philosophy',
          orientationKey: 'analytical',
          readiness: ReadinessState.unknown,
          recommendationIds: [],
        ),
        winningDimension: null,
        consecutiveLeadCheckpoints: 0,
      );
    }

    if (!meetsCoverageGate(evidence)) {
      return IdentityEvaluationResult(
        viewDto: MindIdentityViewDto(
          personalityId: currentPersonalityId ?? 'awakening',
          titleKey: currentPersonalityId != null
              ? 'identity.${currentPersonalityId.toLowerCase()}.title'
              : 'identity.awakening.title',
          philosophyKey: 'identity.awakening.philosophy',
          orientationKey: 'analytical',
          readiness: ReadinessState.awakening,
          recommendationIds: const [],
        ),
        winningDimension: currentDimension,
        consecutiveLeadCheckpoints: 0,
      );
    }

    final scored = evidence.where((e) => e.performanceMean != null).toList()
      ..sort((a, b) {
        final cmp = b.performanceMean!.compareTo(a.performanceMean!);
        if (cmp != 0) return cmp;
        return MindDimension.values
            .indexOf(a.dimension)
            .compareTo(MindDimension.values.indexOf(b.dimension));
      });

    final leader = scored.first;
    final runnerUp = scored.length > 1 ? scored[1] : null;
    final currentScore = currentDimension == null
        ? (runnerUp?.performanceMean ?? 0.0)
        : (evidence
                  .firstWhere((e) => e.dimension == currentDimension)
                  .performanceMean ??
              0.0);

    final margin = leader.performanceMean! - currentScore;

    var nextDimension = currentDimension ?? leader.dimension;
    var nextPending = pendingDimension;
    var nextStreak = priorConsecutiveCheckpoints;

    if (currentDimension == null) {
      nextDimension = leader.dimension;
      nextPending = null;
      nextStreak = 0;
    } else if (leader.dimension != currentDimension &&
        margin >= hysteresisMargin) {
      if (pendingDimension == leader.dimension) {
        nextStreak = priorConsecutiveCheckpoints + 1;
      } else {
        nextPending = leader.dimension;
        nextStreak = 1;
      }
      if (nextStreak >= requiredConsecutiveCheckpoints) {
        nextDimension = leader.dimension;
        nextPending = null;
        nextStreak = 0;
      }
    } else {
      nextPending = null;
      nextStreak = 0;
    }

    final orientation = resolveOrientation(
      primaryDimension: nextDimension,
      evidence: evidence,
    );
    final dimIndex = MindDimension.values.indexOf(nextDimension);
    final orientIndex = MindOrientation.values.indexOf(orientation);
    final personalityNum = (dimIndex * 3) + orientIndex + 1;
    final personalityId = 'D${personalityNum.toString().padLeft(2, '0')}';

    final recommended = recommendCodexIds(
      evidence,
      fallbackDimension: nextDimension,
    );

    return IdentityEvaluationResult(
      viewDto: MindIdentityViewDto(
        personalityId: personalityId,
        titleKey: 'identity.${personalityId.toLowerCase()}.title',
        philosophyKey: 'identity.${personalityId.toLowerCase()}.philosophy',
        orientationKey: orientation.name,
        readiness: ReadinessState.revealed,
        recommendationIds: recommended,
      ),
      winningDimension: nextPending ?? nextDimension,
      consecutiveLeadCheckpoints: nextStreak,
    );
  }
}
