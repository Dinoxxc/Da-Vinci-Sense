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
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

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
}
