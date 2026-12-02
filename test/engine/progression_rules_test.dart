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
      'F-07 unlocks 3 initial Codices per Act plus 1 per 25 solves up to 7',
      () {
        expect(rules.eligibleCodicesInAct(0), equals(3));
        expect(rules.eligibleCodicesInAct(24), equals(3));
        expect(rules.eligibleCodicesInAct(25), equals(4));
        expect(rules.eligibleCodicesInAct(50), equals(5));
        expect(rules.eligibleCodicesInAct(75), equals(6));
        expect(rules.eligibleCodicesInAct(100), equals(7));
        expect(rules.eligibleCodicesInAct(250), equals(7));
      },
    );

    test('separates Eligibility vs Availability with Coming Soon state', () {
      expect(
        rules.resolveCodexState(
          codexOrderInAct: 4,
          uniqueValidSolves: 25,
          isContentPackReleased: false,
          solvedInCodex: 0,
        ),
        equals(CodexAvailabilityState.comingSoon),
      );
      expect(
        rules.resolveCodexState(
          codexOrderInAct: 4,
          uniqueValidSolves: 24,
          isContentPackReleased: true,
          solvedInCodex: 0,
        ),
        equals(CodexAvailabilityState.locked),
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
