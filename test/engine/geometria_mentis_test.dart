import 'package:da_vinci_sense/engine/sense_engine.dart';
import 'package:test/test.dart';

void main() {
  group('GeometriaMentisClassifier', () {
    const classifier = GeometriaMentisClassifier();

    List<IdentityOutcomeRecord> buildBalancedRecords({
      required double primaryScore,
      required double baselineScore,
      MindDimension primary = MindDimension.spatial,
      bool quickPlayOnly = false,
      Map<MindDimension, double> overrides = const {},
    }) {
      final list = <IdentityOutcomeRecord>[];
      for (final dim in MindDimension.values) {
        final score =
            overrides[dim] ?? (dim == primary ? primaryScore : baselineScore);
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
            dimension: MindDimension.spatial,
            performanceSignal: 88.0,
            isQuickPlayAutoSelected: true,
          ),
        ]);

        final spa = evidence.firstWhere(
          (e) => e.dimension == MindDimension.spatial,
        );
        final numEv = evidence.firstWhere(
          (e) => e.dimension == MindDimension.numerical,
        );

        expect(spa.performanceMean, equals(88.0));
        expect(
          spa.behavioralPreference,
          isNull,
        ); // Quick Play never increments V_d
        expect(
          numEv.performanceMean,
          isNull,
        ); // Zero denominator -> unavailable
      },
    );

    test(
      'stays awakening below 40 outcomes and reveals D01..D24 when gate met',
      () {
        final underGate = buildBalancedRecords(
          primaryScore: 90,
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

        // Spatial primary + Methodical (memory/precision) supporting -> D24 The Sculptor
        final fullGate = buildBalancedRecords(
          primaryScore: 92,
          baselineScore: 65,
          primary: MindDimension.spatial,
          overrides: const {
            MindDimension.memory: 86,
            MindDimension.precision: 84,
          },
        );
        final revealed = classifier.evaluateCheckpoint(
          records: fullGate,
          currentPersonalityId: null,
          currentDimension: null,
          pendingDimension: null,
          priorConsecutiveCheckpoints: 0,
        );
        expect(revealed.viewDto.readiness, equals(ReadinessState.revealed));
        expect(revealed.viewDto.personalityId, equals('D24'));
        expect(revealed.viewDto.orientationKey, equals('methodical'));
      },
    );

    test(
      'requires >= 3 margin across 2 consecutive checkpoints to shift identity',
      () {
        final records = buildBalancedRecords(
          primary: MindDimension.numerical,
          primaryScore: 92.0,
          baselineScore: 75.0,
        );

        // First checkpoint where numerical leads spatial by > 3
        final cp1 = classifier.evaluateCheckpoint(
          records: records,
          currentPersonalityId: 'D22',
          currentDimension: MindDimension.spatial,
          pendingDimension: null,
          priorConsecutiveCheckpoints: 0,
        );
        expect(
          ['D22', 'D23', 'D24'].contains(cp1.viewDto.personalityId),
          isTrue,
        );
        expect(cp1.consecutiveLeadCheckpoints, equals(1));
        expect(cp1.winningDimension, equals(MindDimension.numerical));

        // Second consecutive checkpoint shifts to numerical (D19..D21)
        final cp2 = classifier.evaluateCheckpoint(
          records: records,
          currentPersonalityId: cp1.viewDto.personalityId,
          currentDimension: MindDimension.spatial,
          pendingDimension: cp1.winningDimension,
          priorConsecutiveCheckpoints: cp1.consecutiveLeadCheckpoints,
        );
        expect(
          ['D19', 'D20', 'D21'].contains(cp2.viewDto.personalityId),
          isTrue,
        );
        expect(cp2.consecutiveLeadCheckpoints, equals(0));
      },
    );
  });
}
