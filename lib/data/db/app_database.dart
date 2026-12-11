import 'package:drift/drift.dart';

import '../../engine/sense_engine.dart';
import 'tables.dart';

part 'app_database.g.dart';

class ResolutionCommitResult {
  final int walletBalance;
  final bool insightApplied;
  final bool xpApplied;
  final int uniqueActSolves;
  final int eligibleCodicesInAct;

  const ResolutionCommitResult({
    required this.walletBalance,
    required this.insightApplied,
    required this.xpApplied,
    required this.uniqueActSolves,
    required this.eligibleCodicesInAct,
  });
}

@DriftDatabase(
  tables: [
    PlayerProfiles,
    LevelProgresses,
    PuzzleAttempts,
    CodexProgresses,
    InsightWallets,
    InsightTransactions,
    KnowledgeXpLedgers,
    ProceduralOutcomes,
    KnowledgeSeals,
    MindIdentityHistories,
    AdLedgers,
    SelectionHistories,
  ],
)
class AppDatabase extends _$AppDatabase {
  static const int dailyProceduralInsightCap = 30;

  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_pa_assess_result '
        'ON puzzle_attempts (assessment_eligible, result)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_lp_status_revealed '
        'ON level_progress (status, revealed)',
      );
    },
  );

  /// Ensures default local profile and wallet exist atomically.
  Future<void> ensureLocalProfile({
    String profileId = 'local_default',
    int nowEpochMs = 0,
  }) async {
    await transaction(() async {
      final existingProfile = await (select(
        playerProfiles,
      )..where((t) => t.localId.equals(profileId))).getSingleOrNull();
      if (existingProfile == null) {
        await into(playerProfiles).insert(
          PlayerProfilesCompanion.insert(
            localId: profileId,
            createdAt: nowEpochMs,
          ),
        );
      }

      final existingWallet = await (select(
        insightWallets,
      )..where((t) => t.profileId.equals(profileId))).getSingleOrNull();
      if (existingWallet == null) {
        await into(insightWallets).insert(
          InsightWalletsCompanion.insert(
            profileId: profileId,
            updatedAt: nowEpochMs,
          ),
        );
      }
    });
  }

  /// Atomically commits puzzle resolution, attempt history, Insight wallet,
  /// XP ledger, and F-07 Codex unlock eligibility within a single SQLite txn.
  Future<ResolutionCommitResult> commitStoryResolution({
    required String profileId,
    required String attemptId,
    required String puzzleId,
    required int act,
    required int codex,
    required String entryPath,
    required String mode,
    required String result, // 'independent' | 'assisted' | 'skipped'
    required bool isSolved,
    required int wrongCount,
    required int hintsUsed,
    required bool revealed,
    required int activeDurationMs,
    required String idempotencyKey,
    required int insightDelta,
    required String xpEventId,
    required int xpDelta,
    required int nowEpochMs,
    ProgressionRules progressionRules = const ProgressionRules(),
  }) async {
    if (idempotencyKey.trim().isEmpty) {
      throw ArgumentError.value(
        idempotencyKey,
        'idempotencyKey',
        'Must not be empty',
      );
    }

    return transaction(() async {
      await ensureLocalProfile(profileId: profileId, nowEpochMs: nowEpochMs);

      final existingAttempt = await (select(
        puzzleAttempts,
      )..where((t) => t.attemptId.equals(attemptId))).getSingleOrNull();
      if (existingAttempt == null) {
        await into(puzzleAttempts).insert(
          PuzzleAttemptsCompanion.insert(
            attemptId: attemptId,
            puzzleId: puzzleId,
            entryPath: entryPath,
            mode: mode,
            result: result,
            activeDurationMs: activeDurationMs,
            assessmentEligible: Value(entryPath != 'quick'),
            createdAt: nowEpochMs,
          ),
        );
      }

      final existingProgress = await (select(
        levelProgresses,
      )..where((t) => t.puzzleId.equals(puzzleId))).getSingleOrNull();

      final alreadySolved =
          existingProgress != null && existingProgress.status != 'unresolved';
      final blockedByReveal = revealed || (existingProgress?.revealed ?? false);
      final grantFirstSolve = isSolved && !alreadySolved && !blockedByReveal;

      if (existingProgress == null) {
        await into(levelProgresses).insert(
          LevelProgressesCompanion.insert(
            puzzleId: puzzleId,
            act: act,
            codex: codex,
            status: Value(isSolved && !blockedByReveal ? result : 'unresolved'),
            firstAttemptClean: Value(
              grantFirstSolve && wrongCount == 0 && hintsUsed == 0,
            ),
            wrongCount: Value(wrongCount),
            hintsUsed: Value(hintsUsed),
            revealed: Value(revealed),
            solvedAt: Value(grantFirstSolve ? nowEpochMs : null),
          ),
        );
      } else if (!alreadySolved) {
        await (update(
          levelProgresses,
        )..where((t) => t.puzzleId.equals(puzzleId))).write(
          LevelProgressesCompanion(
            status: Value(grantFirstSolve ? result : existingProgress.status),
            wrongCount: Value(wrongCount),
            hintsUsed: Value(hintsUsed),
            revealed: Value(blockedByReveal),
            solvedAt: Value(
              grantFirstSolve ? nowEpochMs : existingProgress.solvedAt,
            ),
          ),
        );
      }

      // Idempotent Insight wallet mutation (F-25)
      var insightApplied = false;
      final wallet = await (select(
        insightWallets,
      )..where((t) => t.profileId.equals(profileId))).getSingle();
      var currentBalance = wallet.balance;

      if (insightDelta != 0) {
        final existingTx =
            await (select(insightTransactions)
                  ..where((t) => t.idempotencyKey.equals(idempotencyKey)))
                .getSingleOrNull();

        if (existingTx == null && (insightDelta < 0 || grantFirstSolve)) {
          final nextBalance = currentBalance + insightDelta;
          if (nextBalance < 0) {
            throw StateError(
              'Insufficient Insight balance: $currentBalance for delta $insightDelta',
            );
          }
          await into(insightTransactions).insert(
            InsightTransactionsCompanion.insert(
              transactionId: 'tx_$idempotencyKey',
              idempotencyKey: idempotencyKey,
              delta: insightDelta,
              source: mode,
              referenceId: puzzleId,
              createdAt: nowEpochMs,
            ),
          );
          await (update(
            insightWallets,
          )..where((t) => t.profileId.equals(profileId))).write(
            InsightWalletsCompanion(
              balance: Value(nextBalance),
              updatedAt: Value(nowEpochMs),
            ),
          );
          currentBalance = nextBalance;
          insightApplied = true;
        }
      }

      // Idempotent XP ledger
      var xpApplied = false;
      if (xpDelta > 0 && grantFirstSolve) {
        final existingXp = await (select(
          knowledgeXpLedgers,
        )..where((t) => t.eventId.equals(xpEventId))).getSingleOrNull();
        if (existingXp == null) {
          await into(knowledgeXpLedgers).insert(
            KnowledgeXpLedgersCompanion.insert(
              eventId: xpEventId,
              delta: xpDelta,
              signature: puzzleId,
              origin: mode,
              createdAt: nowEpochMs,
            ),
          );
          xpApplied = true;
        }
      }

      // Recompute unique valid solves in this Act for F-07
      final solvedInActRows =
          await (select(levelProgresses)..where(
                (t) =>
                    t.act.equals(act) &
                    t.status.isNotValue('unresolved') &
                    t.revealed.equals(false),
              ))
              .get();

      final uniqueActSolves = solvedInActRows.length;
      final eligibleCodices = progressionRules.eligibleCodicesInAct(
        uniqueActSolves,
      );

      return ResolutionCommitResult(
        walletBalance: currentBalance,
        insightApplied: insightApplied,
        xpApplied: xpApplied,
        uniqueActSolves: uniqueActSolves,
        eligibleCodicesInAct: eligibleCodices,
      );
    });
  }

  /// Atomic, idempotent wallet mutation for non-story sources (hints, ads, milestones).
  Future<int> applyWalletTransaction({
    required String profileId,
    required String idempotencyKey,
    required int delta,
    required String source,
    required String referenceId,
    required int nowEpochMs,
  }) async {
    if (idempotencyKey.trim().isEmpty) {
      throw ArgumentError.value(
        idempotencyKey,
        'idempotencyKey',
        'Must not be empty',
      );
    }
    return transaction(() async {
      await ensureLocalProfile(profileId: profileId, nowEpochMs: nowEpochMs);
      final wallet = await (select(
        insightWallets,
      )..where((t) => t.profileId.equals(profileId))).getSingle();

      if (delta == 0) return wallet.balance;

      final existingTx =
          await (select(insightTransactions)
                ..where((t) => t.idempotencyKey.equals(idempotencyKey)))
              .getSingleOrNull();
      if (existingTx != null) return wallet.balance;

      final nextBalance = wallet.balance + delta;
      if (nextBalance < 0) {
        throw StateError(
          'Insufficient Insight balance: ${wallet.balance} for delta $delta',
        );
      }

      await into(insightTransactions).insert(
        InsightTransactionsCompanion.insert(
          transactionId: 'tx_$idempotencyKey',
          idempotencyKey: idempotencyKey,
          delta: delta,
          source: source,
          referenceId: referenceId,
          createdAt: nowEpochMs,
        ),
      );
      await (update(
        insightWallets,
      )..where((t) => t.profileId.equals(profileId))).write(
        InsightWalletsCompanion(
          balance: Value(nextBalance),
          updatedAt: Value(nowEpochMs),
        ),
      );
      return nextBalance;
    });
  }

  /// Deducts a wrong-attempt penalty up to [penaltyAmount] without ever going below 0.
  /// Returns the actual non-negative amount deducted (0 if balance was already 0).
  Future<int> applyWrongAttemptPenalty({
    required String profileId,
    required String idempotencyKey,
    required int penaltyAmount,
    required String referenceId,
    required int nowEpochMs,
  }) async {
    if (penaltyAmount <= 0) return 0;
    return transaction(() async {
      await ensureLocalProfile(profileId: profileId, nowEpochMs: nowEpochMs);
      final wallet = await (select(
        insightWallets,
      )..where((t) => t.profileId.equals(profileId))).getSingle();
      if (wallet.balance <= 0) return 0;

      final existingTx =
          await (select(insightTransactions)
                ..where((t) => t.idempotencyKey.equals(idempotencyKey)))
              .getSingleOrNull();
      if (existingTx != null) return 0;

      final actualDebit = wallet.balance < penaltyAmount
          ? wallet.balance
          : penaltyAmount;
      final nextBalance = wallet.balance - actualDebit;

      await into(insightTransactions).insert(
        InsightTransactionsCompanion.insert(
          transactionId: 'tx_$idempotencyKey',
          idempotencyKey: idempotencyKey,
          delta: -actualDebit,
          source: 'wrong_attempt_penalty',
          referenceId: referenceId,
          createdAt: nowEpochMs,
        ),
      );
      await (update(
        insightWallets,
      )..where((t) => t.profileId.equals(profileId))).write(
        InsightWalletsCompanion(
          balance: Value(nextBalance),
          updatedAt: Value(nowEpochMs),
        ),
      );
      return actualDebit;
    });
  }

  /// Records a procedural outcome (Infinitum / Zen / Brain Madness) and enforces
  /// the 30 Insight / UTC day cap atomically via idx_proc_date_reward.
  Future<int> commitProceduralOutcome({
    required String profileId,
    required String signature,
    required String templateId,
    required int tier,
    required bool assisted,
    required String dateUtc,
    required int requestedInsight,
    required String idempotencyKey,
    required int nowEpochMs,
  }) async {
    return transaction(() async {
      await ensureLocalProfile(profileId: profileId, nowEpochMs: nowEpochMs);

      final existingOutcome = await (select(
        proceduralOutcomes,
      )..where((t) => t.signature.equals(signature))).getSingleOrNull();
      if (existingOutcome != null) {
        return 0;
      }

      final todayRows =
          await (select(proceduralOutcomes)..where(
                (t) =>
                    t.dateUtc.equals(dateUtc) &
                    t.rewardGranted.isBiggerThanValue(0),
              ))
              .get();
      final usedToday = todayRows.fold<int>(0, (s, r) => s + r.rewardGranted);
      final remaining = dailyProceduralInsightCap - usedToday;
      final granted = requestedInsight <= 0 || remaining <= 0
          ? 0
          : (requestedInsight > remaining ? remaining : requestedInsight);

      await into(proceduralOutcomes).insert(
        ProceduralOutcomesCompanion.insert(
          signature: signature,
          templateId: templateId,
          tier: tier,
          assisted: Value(assisted),
          dateUtc: dateUtc,
          rewardGranted: granted,
          createdAt: nowEpochMs,
        ),
      );

      if (granted > 0) {
        await applyWalletTransaction(
          profileId: profileId,
          idempotencyKey: idempotencyKey,
          delta: granted,
          source: 'procedural',
          referenceId: signature,
          nowEpochMs: nowEpochMs,
        );
      }
      return granted;
    });
  }

  /// Grants a Knowledge Seal if [codexNum] has >= [requiredSolves] valid solves.
  Future<bool> grantCodexSealIfComplete({
    required int codexNum,
    required String codexId,
    required String sealId,
    required int nowEpochMs,
    int requiredSolves = 50,
  }) async {
    return transaction(() async {
      final existingSeal = await (select(
        knowledgeSeals,
      )..where((t) => t.codexId.equals(codexId))).getSingleOrNull();
      if (existingSeal != null) return false;

      final solvedRows =
          await (select(levelProgresses)..where(
                (t) =>
                    t.codex.equals(codexNum) &
                    t.status.isNotValue('unresolved') &
                    t.revealed.equals(false),
              ))
              .get();
      if (solvedRows.length < requiredSolves) return false;

      await into(knowledgeSeals).insert(
        KnowledgeSealsCompanion.insert(
          codexId: codexId,
          sealId: sealId,
          grantedAt: nowEpochMs,
        ),
      );
      return true;
    });
  }

  /// Grants an Act Seal or Final Enigma Seal idempotently.
  Future<bool> grantSpecialSeal({
    required String codexId,
    required String sealId,
    required int nowEpochMs,
  }) async {
    return transaction(() async {
      final existing = await (select(
        knowledgeSeals,
      )..where((t) => t.sealId.equals(sealId))).getSingleOrNull();
      if (existing != null) return false;
      await into(knowledgeSeals).insert(
        KnowledgeSealsCompanion.insert(
          codexId: codexId,
          sealId: sealId,
          grantedAt: nowEpochMs,
        ),
      );
      return true;
    });
  }

  Future<void> saveIdentitySnapshot({
    required String snapshotId,
    required String typeId,
    required String orientation,
    required String tendencyJson,
    required String performanceJson,
    required String evidenceCountsJson,
    required int checkpoint,
    required int nowEpochMs,
  }) async {
    await into(mindIdentityHistories).insertOnConflictUpdate(
      MindIdentityHistoriesCompanion.insert(
        snapshotId: snapshotId,
        typeId: typeId,
        orientation: orientation,
        tendencyJson: tendencyJson,
        performanceJson: performanceJson,
        evidenceCountsJson: evidenceCountsJson,
        checkpoint: checkpoint,
        createdAt: nowEpochMs,
      ),
    );
  }

  Future<MindIdentityHistory?> getLatestIdentitySnapshot() async {
    final rows =
        await (select(mindIdentityHistories)
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
              ..limit(1))
            .get();
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> recordSelectionEpisode({
    required String episodeId,
    required String puzzleId,
    required String codexId,
    required String category,
    required String mechanic,
    required String templateId,
    required int tier,
    required String outcome,
    required int closedAt,
  }) async {
    await into(selectionHistories).insertOnConflictUpdate(
      SelectionHistoriesCompanion.insert(
        episodeId: episodeId,
        puzzleId: puzzleId,
        codexId: codexId,
        category: category,
        mechanic: mechanic,
        templateId: templateId,
        tier: tier,
        outcome: outcome,
        closedAt: closedAt,
      ),
    );
  }

  Future<List<SelectionHistory>> getRecentSelectionEpisodes({
    int limit = 15,
  }) async {
    return (select(selectionHistories)
          ..orderBy([(t) => OrderingTerm.desc(t.closedAt)])
          ..limit(limit))
        .get();
  }

  /// Returns all story puzzle IDs already validly solved (for Quick Play anti-repeat).
  Future<Set<String>> getSolvedStoryPuzzleIds() async {
    final rows =
        await (select(levelProgresses)..where(
              (t) =>
                  t.status.isNotValue('unresolved') & t.revealed.equals(false),
            ))
            .get();
    return rows.map((r) => r.puzzleId).toSet();
  }

  /// Returns the current 1-based frontier slot (1..50) for [codexId].
  Future<int> getCodexFrontier(String codexId) async {
    final row = await (select(
      codexProgresses,
    )..where((t) => t.codexId.equals(codexId))).getSingleOrNull();
    if (row == null) return 1;
    return row.localFrontier.clamp(1, 50);
  }

  /// Advances [codexId] frontier to [nextSlot] (capped at 50).
  Future<void> advanceCodexFrontier(String codexId, int nextSlot) async {
    final clamped = nextSlot.clamp(1, 50);
    final row = await (select(
      codexProgresses,
    )..where((t) => t.codexId.equals(codexId))).getSingleOrNull();
    if (row == null || clamped > row.localFrontier) {
      await into(codexProgresses).insertOnConflictUpdate(
        CodexProgressesCompanion.insert(
          codexId: codexId,
          localFrontier: Value(clamped),
          unlockEligible: const Value(true),
        ),
      );
    }
  }

  /// Watches all granted Knowledge Seal IDs reactively.
  Stream<Set<String>> watchGrantedSealIds() {
    return select(knowledgeSeals)
        .watch()
        .map((rows) => rows.map((r) => r.sealId).toSet());
  }

  /// Clears local gameplay progress atomically (used by Settings -> Reset Progress).
  Future<void> resetAllProgress() async {
    await transaction(() async {
      await delete(puzzleAttempts).go();
      await delete(levelProgresses).go();
      await delete(codexProgresses).go();
      await delete(insightTransactions).go();
      await delete(insightWallets).go();
      await delete(knowledgeXpLedgers).go();
      await delete(proceduralOutcomes).go();
      await delete(knowledgeSeals).go();
      await delete(mindIdentityHistories).go();
      await delete(selectionHistories).go();
    });
  }
}
