import 'package:da_vinci_sense/data/db/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('AppDatabase atomic persistence', () {
    test(
      'commits story resolution, wallet, XP, and prevents duplicate grants',
      () async {
        final first = await db.commitStoryResolution(
          profileId: 'local_default',
          attemptId: 'att_001',
          puzzleId: 'story_a1_c01_001',
          act: 1,
          codex: 1,
          entryPath: 'manual',
          mode: 'chronicle',
          result: 'independent',
          isSolved: true,
          wrongCount: 0,
          hintsUsed: 0,
          revealed: false,
          activeDurationMs: 14500,
          idempotencyKey: 'solve_story_a1_c01_001',
          insightDelta: 15,
          xpEventId: 'xp_story_a1_c01_001',
          xpDelta: 25,
          nowEpochMs: 1700000000000,
        );

        expect(first.walletBalance, equals(15));
        expect(first.insightApplied, isTrue);
        expect(first.xpApplied, isTrue);
        expect(first.uniqueActSolves, equals(1));
        expect(first.eligibleCodicesInAct, equals(3));

        // Replay same puzzle -> zero duplicate Insight/XP/solve credit
        final replay = await db.commitStoryResolution(
          profileId: 'local_default',
          attemptId: 'att_002',
          puzzleId: 'story_a1_c01_001',
          act: 1,
          codex: 1,
          entryPath: 'quick',
          mode: 'quick_play',
          result: 'independent',
          isSolved: true,
          wrongCount: 0,
          hintsUsed: 0,
          revealed: false,
          activeDurationMs: 9000,
          idempotencyKey: 'solve_story_a1_c01_001_replay',
          insightDelta: 15,
          xpEventId: 'xp_story_a1_c01_001_replay',
          xpDelta: 25,
          nowEpochMs: 1700000010000,
        );

        expect(replay.walletBalance, equals(15));
        expect(replay.insightApplied, isFalse);
        expect(replay.xpApplied, isFalse);
        expect(replay.uniqueActSolves, equals(1));
      },
    );

    test(
      'blocks solve credit when revealed and rolls back on negative debit',
      () async {
        final revealed = await db.commitStoryResolution(
          profileId: 'local_default',
          attemptId: 'att_rev',
          puzzleId: 'story_a1_c01_002',
          act: 1,
          codex: 1,
          entryPath: 'manual',
          mode: 'chronicle',
          result: 'assisted',
          isSolved: true,
          wrongCount: 5,
          hintsUsed: 1,
          revealed: true,
          activeDurationMs: 32000,
          idempotencyKey: 'rev_002',
          insightDelta: 10,
          xpEventId: 'xp_rev_002',
          xpDelta: 20,
          nowEpochMs: 1700000020000,
        );

        expect(revealed.walletBalance, equals(0));
        expect(revealed.insightApplied, isFalse);
        expect(revealed.uniqueActSolves, equals(0));

        // Attempt debit exceeding balance -> StateError & full rollback
        await expectLater(
          () => db.commitStoryResolution(
            profileId: 'local_default',
            attemptId: 'att_bad_debit',
            puzzleId: 'story_a1_c01_003',
            act: 1,
            codex: 1,
            entryPath: 'manual',
            mode: 'chronicle',
            result: 'unresolved',
            isSolved: false,
            wrongCount: 1,
            hintsUsed: 1,
            revealed: false,
            activeDurationMs: 5000,
            idempotencyKey: 'debit_fail',
            insightDelta: -20,
            xpEventId: 'xp_none',
            xpDelta: 0,
            nowEpochMs: 1700000030000,
          ),
          throwsStateError,
        );

        final rolledBackAttempt = await (db.select(
          db.puzzleAttempts,
        )..where((t) => t.attemptId.equals('att_bad_debit'))).getSingleOrNull();
        expect(rolledBackAttempt, isNull);
      },
    );
  });
}
