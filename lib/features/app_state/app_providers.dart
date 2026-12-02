import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/app_database.dart';
import '../../data/packs/bundled_pack_repository.dart';
import '../../engine/sense_engine.dart';

final senseEngineProvider = Provider<SenseEngine>((ref) => const SenseEngine());

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase(driftDatabase(name: 'da_vinci_sense'));
  ref.onDispose(db.close);
  return db;
});

final packRepositoryProvider = FutureProvider<BundledPackRepository>((
  ref,
) async {
  String packJson;
  try {
    packJson = await rootBundle.loadString(
      'assets/puzzles/packs/story_campaign_1050.json',
    );
  } catch (_) {
    packJson = await rootBundle.loadString(
      'assets/puzzles/samples/sample_pack_01.json',
    );
  }
  final codexJson = await rootBundle.loadString(
    'assets/puzzles/registries/codex_registry.json',
  );
  final mindJson = await rootBundle.loadString(
    'assets/puzzles/registries/mind_personalities.json',
  );
  return BundledPackRepository.fromJsonStrings(
    puzzlePackJson: packJson,
    codexRegistryJson: codexJson,
    personalitiesJson: mindJson,
  );
});

final walletBalanceProvider = StreamProvider<int>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.insightWallets)
        ..where((t) => t.profileId.equals('local_default')))
      .watchSingleOrNull()
      .map((w) => w?.balance ?? 0);
});

final actSolvesProvider = StreamProvider.family<int, int>((ref, act) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.levelProgresses)..where(
        (t) =>
            t.act.equals(act) &
            t.status.isNotValue('unresolved') &
            t.revealed.equals(false),
      ))
      .watch()
      .map((rows) => rows.length);
});

final mindIdentityProvider = FutureProvider<MindIdentityViewDto>((ref) async {
  final db = ref.watch(databaseProvider);
  final latest = await db.getLatestIdentitySnapshot();
  if (latest != null) {
    return MindIdentityViewDto(
      personalityId: latest.typeId,
      titleKey: 'identity.${latest.typeId.toLowerCase()}.title',
      philosophyKey: 'identity.${latest.typeId.toLowerCase()}.philosophy',
      orientationKey: latest.orientation,
      readiness: ReadinessState.revealed,
      recommendationIds: const ['codex_01', 'codex_02'],
    );
  }
  final attempts = await db.select(db.puzzleAttempts).get();
  if (attempts.isEmpty) {
    return const MindIdentityViewDto(
      personalityId: 'undetermined',
      titleKey: 'identity.unknown.title',
      philosophyKey: 'identity.unknown.philosophy',
      orientationKey: 'analytical',
      readiness: ReadinessState.unknown,
      recommendationIds: [],
    );
  }
  return const MindIdentityViewDto(
    personalityId: 'awakening',
    titleKey: 'identity.awakening.title',
    philosophyKey: 'identity.awakening.philosophy',
    orientationKey: 'analytical',
    readiness: ReadinessState.awakening,
    recommendationIds: ['codex_01', 'codex_02'],
  );
});
