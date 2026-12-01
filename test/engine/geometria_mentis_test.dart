import 'package:da_vinci_sense/engine/sense_engine.dart';
import 'package:test/test.dart';

void main() {
  group('GeometriaMentisClassifier', () {
    const classifier = GeometriaMentisClassifier();

    List<IdentityOutcomeRecord> buildBalancedRecords({
      required double geometryScore,
      required double baselineScore,
      bool quickPlayOnly = false,
    }) {
      final list = <IdentityOutcomeRecord>[];
      for (final dim in MindDimension.values) {
        final score = dim == MindDimension.geometrySpatial
            ? geometryScore
            : baselineScore;
        for (var i = 0; i < 5; i++) {
          list.add(
            IdentityOutcomeRecord(
              dimension: dim,
              performanceSignal: score,
              isQuickPlayAutoSelected: quickPlayOnly,
            ),
          );
        }
      }
      return list;
    }

    test(
      'enforces zero-denominator rule and Quick Play behavioral isolation',
      () {
        final evidence = classifier.aggregateEvidence([
          const IdentityOutcomeRecord(
            dimension: MindDimension.geometrySpatial,
            performanceSignal: 88.0,
            isQuickPlayAutoSelected: true,
          ),
        ]);

        final geo = evidence.firstWhere(
          (e) => e.dimension == MindDimension.geometrySpatial,
        );
        final numEv = evidence.firstWhere(
          (e) => e.dimension == MindDimension.numericalDeduction,
        );

        expect(geo.performanceMean, equals(88.0));
        expect(
          geo.behavioralPreference,
          isNull,
        ); // Quick Play never increments V_d
        expect(
          numEv.performanceMean,
          isNull,
        ); // Zero denominator -> unavailable
      },
    );

    test(
      'stays awakening below 40 outcomes and reveals when coverage gate met',
      () {
        final underGate = buildBalancedRecords(
          geometryScore: 90,
          baselineScore: 70,
        ).sublist(0, 39);

        final early = classifier.evaluateCheckpoint(
          records: underGate,
          currentPersonalityId: null,
          currentDimension: null,
          pendingDimension: null,
          priorConsecutiveCheckpoints: 0,
        );
        expect(early.viewDto.readiness, equals(ReadinessState.awakening));

        final fullGate = buildBalancedRecords(
          geometryScore: 90,
          baselineScore: 70,
        );
        final revealed = classifier.evaluateCheckpoint(
          records: fullGate,
          currentPersonalityId: null,
          currentDimension: null,
          pendingDimension: null,
          priorConsecutiveCheckpoints: 0,
        );
        expect(revealed.viewDto.readiness, equals(ReadinessState.revealed));
        expect(revealed.viewDto.personalityId, startsWith('mind_'));
      },
    );

    test('requires >= 3 margin across 2 consecutive checkpoints to shift identity', () {
      final records = <IdentityOutcomeRecord>[];
      for (final dim in MindDimension.values) {
        final score = dim == MindDimension.numericalDeduction ? 92.0 : 75.0;
        for (var i = 0; i < 5; i++) {
          records.add(
            IdentityOutcomeRecord(
              dimension: dim,
              performanceSignal: score,
              isQuickPlayAutoSelected: false,
            ),
          );
        }
      }

      // First checkpoint where numericalDeduction leads geometrySpatial by > 3
      final cp1 = classifier.evaluateCheckpoint(
        records: records,
        currentPersonalityId: 'mind_01',
        currentDimension: MindDimension.geometrySpatial,
        pendingDimension: null,
        priorConsecutiveCheckpoints: 0,
      );
      expect(
        cp1.viewDto.personalityId,
        startsWith('mind_0'),
      ); // still geometrySpatial (1..3)
      expect(cp1.consecutiveLeadCheckpoints, equals(1));
      expect(cp1.winningDimension, equals(MindDimension.numericalDeduction));

      // Second consecutive checkpoint shifts to numericalDeduction (4..6)
      final cp2 = classifier.evaluateCheckpoint(
        records: records,
        currentPersonalityId: cp1.viewDto.personalityId,
        currentDimension: MindDimension.geometrySpatial,
        pendingDimension: cp1.winningDimension,
        priorConsecutiveCheckpoints: cp1.consecutiveLeadCheckpoints,
      );
      expect(
        ['mind_04', 'mind_05', 'mind_06'].contains(cp2.viewDto.personalityId),
        isTrue,
      );
      expect(cp2.consecutiveLeadCheckpoints, equals(0));
    });
  });
}
