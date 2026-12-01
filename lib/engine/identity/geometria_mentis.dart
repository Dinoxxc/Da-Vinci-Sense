enum MindDimension {
  geometrySpatial,
  numericalDeduction,
  linguisticCipher,
  chromaticPerception,
  typographicPrecision,
  deliberateReflection,
  exploratoryBreadth,
  structuralSynthesis,
}

enum MindOrientation { analytical, intuitive, balanced }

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

/// Geometria Mentis classifier (F-11..F-18) enforcing:
/// - Coverage gate (>= 40 qualified outcomes, >= 5/dimension, >= 3 opportunities)
/// - Quick Play signal separation (auto-selected puzzles never increment V_d / X_d)
/// - Zero-denominator rule (0 denominator -> null unavailable evidence)
/// - Hysteresis (>= 3.0 point margin across 2 consecutive checkpoints)
class GeometriaMentisClassifier {
  static const int minQualifiedOutcomes = 40;
  static const int minPerDimension = 5;
  static const int minValidOpportunities = 3;
  static const double hysteresisMargin = 3.0;
  static const int requiredConsecutiveCheckpoints = 2;

  const GeometriaMentisClassifier();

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
          orientationKey: 'balanced',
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
              ? 'identity.$currentPersonalityId.title'
              : 'identity.awakening.title',
          philosophyKey: 'identity.awakening.philosophy',
          orientationKey: 'balanced',
          readiness: ReadinessState.awakening,
          recommendationIds: const [],
        ),
        winningDimension: currentDimension,
        consecutiveLeadCheckpoints: 0,
      );
    }

    final scored = evidence.where((e) => e.performanceMean != null).toList()
      ..sort((a, b) => b.performanceMean!.compareTo(a.performanceMean!));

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

    final dimIndex = MindDimension.values.indexOf(nextDimension);
    final leaderEvidence = evidence.firstWhere(
      (e) => e.dimension == nextDimension,
    );
    final orientation = (leaderEvidence.behavioralPreference ?? 0.0) >= 8.0
        ? MindOrientation.analytical
        : ((leaderEvidence.performanceMean ?? 0.0) >= 75.0
              ? MindOrientation.intuitive
              : MindOrientation.balanced);
    final orientIndex = MindOrientation.values.indexOf(orientation);
    final personalityNum = (dimIndex * 3) + orientIndex + 1;
    final personalityId = 'mind_${personalityNum.toString().padLeft(2, '0')}';

    return IdentityEvaluationResult(
      viewDto: MindIdentityViewDto(
        personalityId: personalityId,
        titleKey: 'identity.$personalityId.title',
        philosophyKey: 'identity.$personalityId.philosophy',
        orientationKey: orientation.name,
        readiness: ReadinessState.revealed,
        recommendationIds: const ['codex_01', 'codex_02'],
      ),
      winningDimension: nextPending ?? nextDimension,
      consecutiveLeadCheckpoints: nextStreak,
    );
  }
}
