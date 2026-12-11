import 'package:da_vinci_sense/engine/sense_engine.dart';
import 'package:test/test.dart';

void main() {
  group('ProgressionRules & ExperimentSessionState', () {
    const rules = ProgressionRules();

    test('unlocks free hint at 3 wrong attempts and emergency skip at 5', () {
      var session = const ExperimentSessionState(puzzleId: 'story_a1_c01_001');
      expect(session.freeHintUnlocked, isFalse);
      expect(session.emergencySkipUnlocked, isFalse);

      session = session.recordWrongAttempt().recordWrongAttempt();
      expect(session.freeHintUnlocked, isFalse);

      session = session.recordWrongAttempt(); // 3rd wrong
      expect(session.freeHintUnlocked, isTrue);
      expect(session.emergencySkipUnlocked, isFalse);

      session = session.recordWrongAttempt().recordWrongAttempt(); // 5th wrong
      expect(session.emergencySkipUnlocked, isTrue);
    });

    test(
      'F-07 unlocks 1 initial Codex sequentially plus 1 per 25 solves up to 21',
      () {
        expect(rules.eligibleCodicesInAct(0), equals(1));
        expect(rules.eligibleCodicesInAct(24), equals(1));
        expect(rules.eligibleCodicesInAct(25), equals(2));
        expect(rules.eligibleCodicesInAct(50), equals(3));
        expect(rules.eligibleCodicesInAct(150), equals(7));
        expect(rules.eligibleCodicesInAct(250), equals(7));

        expect(rules.eligibleTotalCodices(0), equals(1));
        expect(rules.eligibleTotalCodices(24), equals(1));
        expect(rules.eligibleTotalCodices(25), equals(2));
        expect(rules.eligibleTotalCodices(175), equals(8));
        expect(rules.eligibleTotalCodices(500), equals(21));
        expect(rules.eligibleTotalCodices(999), equals(21));
      },
    );

    test('separates Eligibility vs Availability with Coming Soon state', () {
      expect(
        rules.resolveCodexState(
          codexOrderInAct: 2,
          uniqueValidSolves: 25,
          isContentPackReleased: false,
          solvedInCodex: 0,
        ),
        equals(CodexAvailabilityState.comingSoon),
      );
      expect(
        rules.resolveCodexState(
          codexOrderInAct: 2,
          uniqueValidSolves: 24,
          isContentPackReleased: true,
          solvedInCodex: 0,
        ),
        equals(CodexAvailabilityState.locked),
      );
      expect(
        rules.resolveSequentialCodexState(
          globalCodexOrder: 8,
          totalUniqueValidSolves: 174,
          isContentPackReleased: true,
          solvedInCodex: 0,
        ),
        equals(CodexAvailabilityState.locked),
      );
      expect(
        rules.resolveSequentialCodexState(
          globalCodexOrder: 8,
          totalUniqueValidSolves: 175,
          isContentPackReleased: true,
          solvedInCodex: 0,
        ),
        equals(CodexAvailabilityState.unlockedReady),
      );
      expect(
        rules.resolveCodexState(
          codexOrderInAct: 1,
          uniqueValidSolves: 0,
          isContentPackReleased: true,
          solvedInCodex: 50,
        ),
        equals(CodexAvailabilityState.completed),
      );
      expect(
        () => rules.resolveCodexState(
          codexOrderInAct: 0,
          uniqueValidSolves: 0,
          isContentPackReleased: true,
          solvedInCodex: 0,
        ),
        throwsRangeError,
      );
    });
  });
}
