import 'package:da_vinci_sense/engine/sense_engine.dart';
import 'package:test/test.dart';

void main() {
  group('InsightLedger & AdGatekeeper', () {
    test('Combo A+B diminishing rewards and 2nd+ wrong-attempt penalties', () {
      expect(InsightEconomyRules.solveRewardForWrongAttempts(0), equals(5));
      expect(InsightEconomyRules.solveRewardForWrongAttempts(1), equals(3));
      expect(InsightEconomyRules.solveRewardForWrongAttempts(2), equals(1));
      expect(InsightEconomyRules.solveRewardForWrongAttempts(3), equals(0));

      expect(
        InsightEconomyRules.wrongPenaltyForAttempt(
          wrongAttempts: 1,
          isZenMode: false,
        ),
        equals(0),
      );
      expect(
        InsightEconomyRules.wrongPenaltyForAttempt(
          wrongAttempts: 2,
          isZenMode: false,
        ),
        equals(2),
      );
      expect(
        InsightEconomyRules.wrongPenaltyForAttempt(
          wrongAttempts: 3,
          isZenMode: true,
        ),
        equals(0),
      );
      expect(AdGatekeeper.earnAdInsightGrant, equals(25));
    });

    test('F-25 prevents negative balance and enforces idempotency keys', () {
      final ledger = InsightLedger(initialBalance: 20);
      final grant1 = ledger.apply(idempotencyKey: 'solve_01', delta: 15);
      final grantDup = ledger.apply(idempotencyKey: 'solve_01', delta: 15);

      expect(grant1.resultingBalance, equals(35));
      expect(grantDup.delta, equals(0));
      expect(ledger.balance, equals(35));

      expect(
        () => ledger.apply(idempotencyKey: 'spend_too_much', delta: -40),
        throwsStateError,
      );
      expect(
        () => ledger.apply(idempotencyKey: '   ', delta: 5),
        throwsArgumentError,
      );
      expect(ledger.balance, equals(35));
    });

    test(
      'F-26 blocks FTUE, protected modes, and enforces interstitial caps',
      () {
        const gate = AdGatekeeper();

        const validCtx = AdCheckContext(
          ftueCompleted: true,
          isNaturalBreakPostExplanation: true,
          mode: GameMode.chronicle,
          isActiveGameplay: false,
          isWrongAnswer: false,
          isCelebrationOrRevelation: false,
          validSolvesSinceLastAd: 5,
          activeSecondsSinceLastAd: 120,
          sessionAdsShown: 0,
          utcDayAdsShown: 0,
        );
        expect(gate.evaluateInterstitial(validCtx).permitted, isTrue);

        const zenCtx = AdCheckContext(
          ftueCompleted: true,
          isNaturalBreakPostExplanation: true,
          mode: GameMode.zen,
          isActiveGameplay: false,
          isWrongAnswer: false,
          isCelebrationOrRevelation: false,
          validSolvesSinceLastAd: 10,
          activeSecondsSinceLastAd: 300,
          sessionAdsShown: 0,
          utcDayAdsShown: 0,
        );
        expect(gate.evaluateInterstitial(zenCtx).permitted, isFalse);

        const ftueCtx = AdCheckContext(
          ftueCompleted: false,
          isNaturalBreakPostExplanation: true,
          mode: GameMode.chronicle,
          isActiveGameplay: false,
          isWrongAnswer: false,
          isCelebrationOrRevelation: false,
          validSolvesSinceLastAd: 10,
          activeSecondsSinceLastAd: 300,
          sessionAdsShown: 0,
          utcDayAdsShown: 0,
        );
        expect(gate.evaluateInterstitial(ftueCtx).permitted, isFalse);

        expect(
          gate
              .evaluateRewarded(
                utcDayRewardedCount: 5,
                utcDayEarnAdCount: 5,
                activeSecondsSinceLastRewarded: 40,
                isEarnInsightAd: true,
              )
              .permitted,
          isFalse,
        );
        expect(
          gate
              .evaluateRewarded(
                utcDayRewardedCount: 1,
                utcDayEarnAdCount: 1,
                activeSecondsSinceLastRewarded: 60,
                isEarnInsightAd: false,
                alreadyGrantedForAction: true,
              )
              .permitted,
          isFalse,
        );
      },
    );
  });
}
