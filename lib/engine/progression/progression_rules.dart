enum ExperimentStatus { active, solved, skipped }

enum CodexAvailabilityState { locked, unlockedReady, comingSoon, completed }

/// Tracks an active experiment's wrong-attempt recovery gates:
/// - 3 wrong attempts -> free hint unlocked
/// - 5 wrong attempts -> emergency skip unlocked
class ExperimentSessionState {
  final String puzzleId;
  final int wrongAttempts;
  final ExperimentStatus status;

  const ExperimentSessionState({
    required this.puzzleId,
    this.wrongAttempts = 0,
    this.status = ExperimentStatus.active,
  });

  bool get freeHintUnlocked => wrongAttempts >= 3;
  bool get emergencySkipUnlocked => wrongAttempts >= 5;

  ExperimentSessionState recordWrongAttempt() {
    if (status != ExperimentStatus.active) return this;
    return ExperimentSessionState(
      puzzleId: puzzleId,
      wrongAttempts: wrongAttempts + 1,
      status: status,
    );
  }

  ExperimentSessionState markSolved() {
    return ExperimentSessionState(
      puzzleId: puzzleId,
      wrongAttempts: wrongAttempts,
      status: ExperimentStatus.solved,
    );
  }

  ExperimentSessionState markSkipped() {
    return ExperimentSessionState(
      puzzleId: puzzleId,
      wrongAttempts: wrongAttempts,
      status: ExperimentStatus.skipped,
    );
  }
}

/// Milestone & Frontier progression rules (F-07) with Eligibility vs Availability separation.
class ProgressionRules {
  static const int initialUnlockedPerAct = 1;
  static const int initialUnlockedGlobal = 1;
  static const int codicesPerAct = 7;
  static const int totalCodices = 21;
  static const int solvesPerUnlock = 25;

  const ProgressionRules();

  /// Computes how many Codices are eligible within an Act given [uniqueValidSolves].
  /// Formula F-07 (Linear Milestone): min(7, 1 + floor(uniqueValidSolves / 25)).
  int eligibleCodicesInAct(int uniqueValidSolves) {
    if (uniqueValidSolves < 0) return initialUnlockedPerAct;
    final bonus = uniqueValidSolves ~/ solvesPerUnlock;
    final total = initialUnlockedPerAct + bonus;
    return total > codicesPerAct ? codicesPerAct : total;
  }

  /// Computes how many Codices are eligible sequentially across the full 21-Codex Chronicle.
  /// Only Codex 1 is open initially; each subsequent Codex (2..21) unlocks after 25 valid solves.
  /// Formula F-07 (Global Sequential): min(21, 1 + floor(totalUniqueValidSolves / 25)).
  int eligibleTotalCodices(int totalUniqueValidSolves) {
    if (totalUniqueValidSolves < 0) return initialUnlockedGlobal;
    final bonus = totalUniqueValidSolves ~/ solvesPerUnlock;
    final total = initialUnlockedGlobal + bonus;
    return total > totalCodices ? totalCodices : total;
  }

  /// Resolves UI availability state for a Codex in sequential global order (1..21).
  CodexAvailabilityState resolveSequentialCodexState({
    required int globalCodexOrder,
    required int totalUniqueValidSolves,
    required bool isContentPackReleased,
    required int solvedInCodex,
    int totalExperimentsInCodex = 50,
  }) {
    if (globalCodexOrder < 1 || globalCodexOrder > totalCodices) {
      throw RangeError.range(
        globalCodexOrder,
        1,
        totalCodices,
        'globalCodexOrder',
      );
    }
    final eligibleCount = eligibleTotalCodices(totalUniqueValidSolves);
    if (globalCodexOrder > eligibleCount) {
      return CodexAvailabilityState.locked;
    }
    if (!isContentPackReleased) {
      return CodexAvailabilityState.comingSoon;
    }
    if (solvedInCodex >= totalExperimentsInCodex) {
      return CodexAvailabilityState.completed;
    }
    return CodexAvailabilityState.unlockedReady;
  }

  /// Resolves UI availability state within a single Act without ever deadlocking unreleased content.
  CodexAvailabilityState resolveCodexState({
    required int codexOrderInAct,
    required int uniqueValidSolves,
    required bool isContentPackReleased,
    required int solvedInCodex,
    int totalExperimentsInCodex = 50,
  }) {
    if (codexOrderInAct < 1 || codexOrderInAct > codicesPerAct) {
      throw RangeError.range(
        codexOrderInAct,
        1,
        codicesPerAct,
        'codexOrderInAct',
      );
    }
    final eligibleCount = eligibleCodicesInAct(uniqueValidSolves);
    if (codexOrderInAct > eligibleCount) {
      return CodexAvailabilityState.locked;
    }
    if (!isContentPackReleased) {
      return CodexAvailabilityState.comingSoon;
    }
    if (solvedInCodex >= totalExperimentsInCodex) {
      return CodexAvailabilityState.completed;
    }
    return CodexAvailabilityState.unlockedReady;
  }
}
