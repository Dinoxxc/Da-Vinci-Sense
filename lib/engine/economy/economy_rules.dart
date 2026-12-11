enum GameMode {
  chronicle,
  quickPlay,
  infiniteMixed,
  zen,
  brainMadness,
  dailyMystery,
  masteryTrial,
  archive,
  myMind,
  finalEnigma,
}

class InsightMutation {
  final String idempotencyKey;
  final int delta;
  final int resultingBalance;

  const InsightMutation({
    required this.idempotencyKey,
    required this.delta,
    required this.resultingBalance,
  });
}

/// 3-Track Economy & Attempt Penalty Rules (v1.1 Hybrid Casual).
class InsightEconomyRules {
  static const int storySolveMaxReward = 5;
  static const int proceduralSolveMaxReward = 5;
  static const int dailyProceduralInsightCap = 30;
  static const int rewardedAdGrant = 25;
  static const int hintCost = 25;
  static const int skipCost = 60;
  static const int madnessContinueCost = 30;
  static const int wrongAttemptPenalty = 2;
  static const int apprenticeThemeCost = 450;

  const InsightEconomyRules();

  /// Diminishing solve reward (Combo A):
  /// 0 wrong -> +5, 1 wrong -> +3, 2 wrong -> +1, 3+ wrong -> 0.
  static int solveRewardForWrongAttempts(int wrongAttempts) {
    if (wrongAttempts <= 0) return storySolveMaxReward;
    if (wrongAttempts == 1) return 3;
    if (wrongAttempts == 2) return 1;
    return 0;
  }

  /// Wrong-attempt balance penalty (Combo B):
  /// 1st wrong attempt is free; 2nd+ wrong attempt deducts 2 Insight (0 in Zen).
  static int wrongPenaltyForAttempt({
    required int wrongAttempts,
    required bool isZenMode,
  }) {
    if (isZenMode || wrongAttempts < 2) return 0;
    return wrongAttemptPenalty;
  }
}

/// F-25 Insight Wallet rules:
/// - Non-negative integer balances (B >= 0)
/// - Zero silent debit clamping (insufficient balance throws StateError)
/// - Idempotent transaction keys
class InsightLedger {
  int _balance;
  final Set<String> _appliedKeys = <String>{};

  InsightLedger({int initialBalance = 0}) : _balance = initialBalance {
    if (initialBalance < 0) {
      throw ArgumentError.value(
        initialBalance,
        'initialBalance',
        'Balance cannot be negative',
      );
    }
  }

  int get balance => _balance;

  InsightMutation apply({required String idempotencyKey, required int delta}) {
    if (idempotencyKey.trim().isEmpty) {
      throw ArgumentError.value(
        idempotencyKey,
        'idempotencyKey',
        'Must not be empty',
      );
    }
    if (_appliedKeys.contains(idempotencyKey)) {
      return InsightMutation(
        idempotencyKey: idempotencyKey,
        delta: 0,
        resultingBalance: _balance,
      );
    }
    final next = _balance + delta;
    if (next < 0) {
      throw StateError(
        'Insufficient Insight balance: $_balance for delta $delta',
      );
    }
    _balance = next;
    _appliedKeys.add(idempotencyKey);
    return InsightMutation(
      idempotencyKey: idempotencyKey,
      delta: delta,
      resultingBalance: _balance,
    );
  }
}

class AdCheckContext {
  final bool ftueCompleted;
  final bool isNaturalBreakPostExplanation;
  final GameMode mode;
  final bool isActiveGameplay;
  final bool isWrongAnswer;
  final bool isCelebrationOrRevelation;
  final int validSolvesSinceLastAd;
  final int activeSecondsSinceLastAd;
  final int sessionAdsShown;
  final int utcDayAdsShown;
  final bool hasAdFreeEntitlement;

  const AdCheckContext({
    required this.ftueCompleted,
    required this.isNaturalBreakPostExplanation,
    required this.mode,
    required this.isActiveGameplay,
    required this.isWrongAnswer,
    required this.isCelebrationOrRevelation,
    required this.validSolvesSinceLastAd,
    required this.activeSecondsSinceLastAd,
    required this.sessionAdsShown,
    required this.utcDayAdsShown,
    this.hasAdFreeEntitlement = false,
  });
}

class AdEligibilityResult {
  final bool permitted;
  final String reason;

  const AdEligibilityResult({required this.permitted, required this.reason});
}

/// F-26 Advertising & Monetization Guardrails.
class AdGatekeeper {
  static const int minSolvesBetweenInterstitials = 5;
  static const int minActiveSecondsBetweenInterstitials = 120;
  static const int maxInterstitialsPerSession = 3;
  static const int maxInterstitialsPerUtcDay = 6;
  static const int maxRewardedPerUtcDay = 12;
  static const int maxEarnAdsPerUtcDay = 5;
  static const int earnAdInsightGrant = 25;
  static const int minSecondsBetweenRewarded = 30;

  const AdGatekeeper();

  AdEligibilityResult evaluateInterstitial(AdCheckContext ctx) {
    if (ctx.hasAdFreeEntitlement) {
      return const AdEligibilityResult(permitted: false, reason: 'ad_free');
    }
    if (!ctx.ftueCompleted) {
      return const AdEligibilityResult(
        permitted: false,
        reason: 'ftue_protected',
      );
    }
    if (ctx.isActiveGameplay ||
        ctx.isWrongAnswer ||
        ctx.isCelebrationOrRevelation) {
      return const AdEligibilityResult(
        permitted: false,
        reason: 'protected_moment',
      );
    }
    if (!ctx.isNaturalBreakPostExplanation) {
      return const AdEligibilityResult(
        permitted: false,
        reason: 'not_natural_break',
      );
    }
    if (ctx.mode == GameMode.zen ||
        ctx.mode == GameMode.brainMadness ||
        ctx.mode == GameMode.archive ||
        ctx.mode == GameMode.myMind ||
        ctx.mode == GameMode.finalEnigma) {
      return const AdEligibilityResult(
        permitted: false,
        reason: 'protected_mode',
      );
    }
    if (ctx.validSolvesSinceLastAd < minSolvesBetweenInterstitials) {
      return const AdEligibilityResult(
        permitted: false,
        reason: 'insufficient_solves',
      );
    }
    if (ctx.activeSecondsSinceLastAd < minActiveSecondsBetweenInterstitials) {
      return const AdEligibilityResult(
        permitted: false,
        reason: 'insufficient_active_time',
      );
    }
    if (ctx.sessionAdsShown >= maxInterstitialsPerSession ||
        ctx.utcDayAdsShown >= maxInterstitialsPerUtcDay) {
      return const AdEligibilityResult(permitted: false, reason: 'cap_reached');
    }
    return const AdEligibilityResult(permitted: true, reason: 'eligible');
  }

  AdEligibilityResult evaluateRewarded({
    required int utcDayRewardedCount,
    required int utcDayEarnAdCount,
    required int activeSecondsSinceLastRewarded,
    required bool isEarnInsightAd,
    bool alreadyGrantedForAction = false,
  }) {
    if (alreadyGrantedForAction) {
      return const AdEligibilityResult(
        permitted: false,
        reason: 'duplicate_action',
      );
    }
    if (utcDayRewardedCount >= maxRewardedPerUtcDay) {
      return const AdEligibilityResult(
        permitted: false,
        reason: 'daily_rewarded_cap',
      );
    }
    if (isEarnInsightAd && utcDayEarnAdCount >= maxEarnAdsPerUtcDay) {
      return const AdEligibilityResult(
        permitted: false,
        reason: 'daily_earn_cap',
      );
    }
    if (activeSecondsSinceLastRewarded < minSecondsBetweenRewarded) {
      return const AdEligibilityResult(
        permitted: false,
        reason: 'cooldown_active',
      );
    }
    return const AdEligibilityResult(permitted: true, reason: 'eligible');
  }
}
