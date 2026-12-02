import 'package:drift/drift.dart';

class PlayerProfiles extends Table {
  @override
  String get tableName => 'player_profile';

  TextColumn get localId => text().named('local_id')();
  TextColumn get locale => text().withDefault(const Constant('en'))();
  TextColumn get contentVersion =>
      text().named('content_version').withDefault(const Constant('1.0.0'))();
  TextColumn get scoringVersion =>
      text().named('scoring_version').withDefault(const Constant('1.0.0'))();
  IntColumn get ftueStep =>
      integer().named('ftue_step').withDefault(const Constant(0))();
  BoolColumn get ftueCompleted =>
      boolean().named('ftue_completed').withDefault(const Constant(false))();
  IntColumn get createdAt => integer().named('created_at')();

  @override
  Set<Column> get primaryKey => {localId};
}

@TableIndex(name: 'idx_lp_act_status', columns: {#act, #status})
@TableIndex(name: 'idx_lp_codex_status', columns: {#codex, #status})
class LevelProgresses extends Table {
  @override
  String get tableName => 'level_progress';

  TextColumn get puzzleId => text().named('puzzle_id')();
  IntColumn get act => integer()();
  IntColumn get codex => integer()();
  TextColumn get status => text().withDefault(const Constant('unresolved'))();
  BoolColumn get firstAttemptClean => boolean()
      .named('first_attempt_clean')
      .withDefault(const Constant(false))();
  IntColumn get wrongCount =>
      integer().named('wrong_count').withDefault(const Constant(0))();
  IntColumn get hintsUsed =>
      integer().named('hints_used').withDefault(const Constant(0))();
  BoolColumn get revealed => boolean().withDefault(const Constant(false))();
  TextColumn get contentVersion =>
      text().named('content_version').withDefault(const Constant('1.0.0'))();
  IntColumn get solvedAt => integer().named('solved_at').nullable()();

  @override
  Set<Column> get primaryKey => {puzzleId};

  @override
  List<String> get customConstraints => [
    'CHECK (act BETWEEN 1 AND 3)',
    'CHECK (codex BETWEEN 1 AND 21)',
  ];
}

class PuzzleAttempts extends Table {
  @override
  String get tableName => 'puzzle_attempts';

  TextColumn get attemptId => text().named('attempt_id')();
  TextColumn get puzzleId => text().named('puzzle_id')();
  TextColumn get entryPath => text().named('entry_path')();
  TextColumn get mode => text()();
  TextColumn get result => text()();
  IntColumn get activeDurationMs => integer().named('active_duration_ms')();
  BoolColumn get assessmentEligible => boolean()
      .named('assessment_eligible')
      .withDefault(const Constant(true))();
  TextColumn get scoringVersion =>
      text().named('scoring_version').withDefault(const Constant('1.0.0'))();
  IntColumn get createdAt => integer().named('created_at')();

  @override
  Set<Column> get primaryKey => {attemptId};
}

class CodexProgresses extends Table {
  @override
  String get tableName => 'codex_progress';

  TextColumn get codexId => text().named('codex_id')();
  IntColumn get localFrontier =>
      integer().named('local_frontier').withDefault(const Constant(0))();
  TextColumn get pendingAttemptId =>
      text().named('pending_attempt_id').nullable()();
  BoolColumn get unlockEligible =>
      boolean().named('unlock_eligible').withDefault(const Constant(false))();
  IntColumn get highestMastery =>
      integer().named('highest_mastery').withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {codexId};
}

class InsightWallets extends Table {
  @override
  String get tableName => 'insight_wallet';

  TextColumn get profileId => text().named('profile_id')();
  IntColumn get balance => integer().withDefault(const Constant(0))();
  IntColumn get updatedAt => integer().named('updated_at')();

  @override
  Set<Column> get primaryKey => {profileId};

  @override
  List<String> get customConstraints => ['CHECK (balance >= 0)'];
}

@TableIndex(name: 'idx_itx_created', columns: {#createdAt})
class InsightTransactions extends Table {
  @override
  String get tableName => 'insight_transactions';

  TextColumn get transactionId => text().named('transaction_id')();
  TextColumn get idempotencyKey => text().named('idempotency_key').unique()();
  IntColumn get delta => integer()();
  TextColumn get source => text()();
  TextColumn get referenceId => text().named('reference_id')();
  IntColumn get createdAt => integer().named('created_at')();

  @override
  Set<Column> get primaryKey => {transactionId};
}

class KnowledgeXpLedgers extends Table {
  @override
  String get tableName => 'knowledge_xp_ledger';

  TextColumn get eventId => text().named('event_id')();
  IntColumn get delta => integer()();
  TextColumn get signature => text()();
  TextColumn get origin => text()();
  TextColumn get scoringVersion =>
      text().named('scoring_version').withDefault(const Constant('1.0.0'))();
  IntColumn get createdAt => integer().named('created_at')();

  @override
  Set<Column> get primaryKey => {eventId};

  @override
  List<String> get customConstraints => ['CHECK (delta >= 0)'];
}

@TableIndex(name: 'idx_proc_date_reward', columns: {#dateUtc, #rewardGranted})
class ProceduralOutcomes extends Table {
  @override
  String get tableName => 'procedural_outcomes';

  TextColumn get signature => text()();
  TextColumn get templateId => text().named('template_id')();
  IntColumn get tier => integer()();
  BoolColumn get assisted => boolean().withDefault(const Constant(false))();
  TextColumn get dateUtc => text().named('date_utc')();
  IntColumn get rewardGranted => integer().named('reward_granted')();
  IntColumn get createdAt => integer().named('created_at')();

  @override
  Set<Column> get primaryKey => {signature};
}

class KnowledgeSeals extends Table {
  @override
  String get tableName => 'knowledge_seals';

  TextColumn get codexId => text().named('codex_id')();
  TextColumn get sealId => text().named('seal_id').unique()();
  IntColumn get grantedAt => integer().named('granted_at')();
  TextColumn get contentVersion =>
      text().named('content_version').withDefault(const Constant('1.0.0'))();

  @override
  Set<Column> get primaryKey => {codexId};
}

class MindIdentityHistories extends Table {
  @override
  String get tableName => 'mind_identity_history';

  TextColumn get snapshotId => text().named('snapshot_id')();
  TextColumn get typeId => text().named('type_id')();
  TextColumn get orientation => text()();
  TextColumn get tendencyJson => text().named('tendency_json')();
  TextColumn get performanceJson => text().named('performance_json')();
  TextColumn get evidenceCountsJson => text().named('evidence_counts_json')();
  IntColumn get checkpoint => integer()();
  TextColumn get scoringVersion =>
      text().named('scoring_version').withDefault(const Constant('1.0.0'))();
  IntColumn get createdAt => integer().named('created_at')();

  @override
  Set<Column> get primaryKey => {snapshotId};
}

class AdLedgers extends Table {
  @override
  String get tableName => 'ad_ledger';

  TextColumn get actionId => text().named('action_id')();
  TextColumn get placement => text()();
  TextColumn get utcDate => text().named('utc_date')();
  IntColumn get sessionImpressions => integer().named('session_impressions')();
  IntColumn get dayImpressions => integer().named('day_impressions')();
  IntColumn get rewardedDayCount => integer().named('rewarded_day_count')();
  IntColumn get activeElapsedMs => integer().named('active_elapsed_ms')();

  @override
  Set<Column> get primaryKey => {actionId};
}

@TableIndex(name: 'idx_sh_closed_at', columns: {#closedAt})
class SelectionHistories extends Table {
  @override
  String get tableName => 'selection_history';

  TextColumn get episodeId => text().named('episode_id')();
  TextColumn get puzzleId => text().named('puzzle_id')();
  TextColumn get codexId => text().named('codex_id')();
  TextColumn get category => text()();
  TextColumn get mechanic => text()();
  TextColumn get templateId => text().named('template_id')();
  IntColumn get tier => integer()();
  TextColumn get outcome => text()();
  IntColumn get closedAt => integer().named('closed_at')();

  @override
  Set<Column> get primaryKey => {episodeId};
}
