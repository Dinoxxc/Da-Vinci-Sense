import 'dart:convert';
import 'dart:isolate';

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

/// Fast lightweight provider (4.9 KB JSON) so Chronicle renders instantaneously.
final codexRegistryProvider = FutureProvider<List<CodexMetadata>>((ref) async {
  final codexJson = await rootBundle.loadString(
    'assets/puzzles/registries/codex_registry.json',
  );
  final codexMap = jsonDecode(codexJson) as Map<String, dynamic>;
  return (codexMap['codices'] as List)
      .map((e) => CodexMetadata.fromJson(e as Map<String, dynamic>))
      .toList();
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
  return Isolate.run(
    () => BundledPackRepository.fromJsonStrings(
      puzzlePackJson: packJson,
      codexRegistryJson: codexJson,
      personalitiesJson: mindJson,
    ),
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

/// Real-time count of unique valid solves per global Codex number (1..21).
final codexSolvesMapProvider = StreamProvider<Map<int, int>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.levelProgresses)..where(
        (t) => t.status.isNotValue('unresolved') & t.revealed.equals(false),
      ))
      .watch()
      .map((rows) {
        final counts = <int, int>{};
        for (final row in rows) {
          counts[row.codex] = (counts[row.codex] ?? 0) + 1;
        }
        return counts;
      });
});

/// Maps a puzzle's ID / Codex / procedural prefix to its true MindDimension
/// rather than an arbitrary hash so Geometria Mentis reflects real strengths.
MindDimension resolveDimensionForPuzzleId(String puzzleId) {
  final id = puzzleId.toLowerCase();
  if (id.contains('geo') ||
      id.contains('_c01_') ||
      id.contains('_c09_') ||
      id.contains('_c15_')) {
    return MindDimension.spatial;
  }
  if (id.contains('num') ||
      id.contains('scl') ||
      id.contains('_c04_') ||
      id.contains('_c10_') ||
      id.contains('_c11_')) {
    return MindDimension.numerical;
  }
  if (id.contains('grp') || id.contains('_c08_') || id.contains('_c14_')) {
    return MindDimension.logic;
  }
  if (id.contains('typ') || id.contains('_c02_') || id.contains('_c19_')) {
    return MindDimension.precision;
  }
  if (id.contains('col') ||
      id.contains('sym') ||
      id.contains('_c06_') ||
      id.contains('_c12_') ||
      id.contains('_c13_')) {
    return MindDimension.perception;
  }
  if (id.contains('let') || id.contains('_c05_') || id.contains('_c07_')) {
    return MindDimension.memory;
  }
  if (id.contains('rhy') || id.contains('_c16_') || id.contains('_c17_')) {
    return MindDimension.intuition;
  }
  if (id.contains('_c03_') ||
      id.contains('_c18_') ||
      id.contains('_c20_') ||
      id.contains('_c21_')) {
    return MindDimension.creativity;
  }
  return MindDimension.values[id.hashCode.abs() % MindDimension.values.length];
}

/// Complete qualitative dossier payload for the 13-page Grand Monograph PDF
/// (zero raw numeric scores or IQ claims per AGENTS.md §3.3).
class MindDossierData {
  final List<double> dimensionRadii; // 8 normalized [0.35..0.95] visual radii
  final List<String> topStrengthKeys; // Top 3 MindDimension names
  final List<String> growthHorizonKeys; // Bottom 2 MindDimension names
  final List<String>
  resonanceLevels; // 8 levels: dominant / harmonized / emerging
  final String cadenceKey; // independent / reflective / exploratory
  final int totalStorySolves;
  final int completedCodices;
  final int totalSeals;

  const MindDossierData({
    required this.dimensionRadii,
    required this.topStrengthKeys,
    required this.growthHorizonKeys,
    required this.resonanceLevels,
    required this.cadenceKey,
    required this.totalStorySolves,
    required this.completedCodices,
    required this.totalSeals,
  });

  bool get isChronicleComplete => totalStorySolves >= 1050;
}

final mindDossierProvider = FutureProvider<MindDossierData>((ref) async {
  final db = ref.watch(databaseProvider);
  final engine = ref.watch(senseEngineProvider);
  final attempts = await db.select(db.puzzleAttempts).get();
  final progresses =
      await (db.select(db.levelProgresses)..where(
            (t) => t.status.isNotValue('unresolved') & t.revealed.equals(false),
          ))
          .get();
  final seals = await db.select(db.knowledgeSeals).get();

  final codexCounts = <int, int>{};
  for (final row in progresses) {
    codexCounts[row.codex] = (codexCounts[row.codex] ?? 0) + 1;
  }
  final completedCodices = codexCounts.values.where((c) => c >= 50).length;

  final records = <IdentityOutcomeRecord>[];
  var independentCount = 0;
  var assistedCount = 0;
  for (final a in attempts) {
    if (!a.assessmentEligible || a.result == 'unresolved') continue;
    final isIndep = a.result == 'independent';
    if (isIndep) {
      independentCount++;
    } else {
      assistedCount++;
    }
    records.add(
      IdentityOutcomeRecord(
        dimension: resolveDimensionForPuzzleId(a.puzzleId),
        performanceSignal: isIndep ? 92.0 : 68.0,
        isQuickPlayAutoSelected: a.entryPath == 'quick',
      ),
    );
  }

  final evidence = engine.identityClassifier.aggregateEvidence(records);
  final means = <MindDimension, double>{};
  for (final e in evidence) {
    means[e.dimension] = e.performanceMean ?? 58.0;
  }

  final sortedDims = List<MindDimension>.from(MindDimension.values)
    ..sort((a, b) => (means[b] ?? 58.0).compareTo(means[a] ?? 58.0));
  final top3 = sortedDims.take(3).map((d) => d.name).toList();
  final bottom2 = sortedDims.reversed.take(2).map((d) => d.name).toList();

  final minVal = means.values.reduce((a, b) => a < b ? a : b);
  final maxVal = means.values.reduce((a, b) => a > b ? a : b);
  final span = (maxVal - minVal).abs() < 1.0 ? 1.0 : (maxVal - minVal);

  final radii = <double>[];
  final levels = <String>[];
  for (final dim in MindDimension.values) {
    final norm = ((means[dim] ?? 58.0) - minVal) / span;
    radii.add(0.42 + norm * 0.50);
    if (top3.contains(dim.name)) {
      levels.add('dominant');
    } else if (bottom2.contains(dim.name)) {
      levels.add('emerging');
    } else {
      levels.add('harmonized');
    }
  }

  final totalSolvedAttempts = independentCount + assistedCount;
  final cadenceKey = totalSolvedAttempts == 0
      ? 'reflective'
      : (independentCount / totalSolvedAttempts >= 0.78
            ? 'independent'
            : (independentCount / totalSolvedAttempts >= 0.48
                  ? 'reflective'
                  : 'exploratory'));

  return MindDossierData(
    dimensionRadii: radii,
    topStrengthKeys: top3,
    growthHorizonKeys: bottom2,
    resonanceLevels: levels,
    cadenceKey: cadenceKey,
    totalStorySolves: progresses.length,
    completedCodices: completedCodices,
    totalSeals: seals.length,
  );
});

final mindIdentityProvider = FutureProvider<MindIdentityViewDto>((ref) async {
  final db = ref.watch(databaseProvider);
  final engine = ref.watch(senseEngineProvider);
  final latest = await db.getLatestIdentitySnapshot();
  final attempts = await db.select(db.puzzleAttempts).get();

  if (attempts.isEmpty) {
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
    return const MindIdentityViewDto(
      personalityId: 'undetermined',
      titleKey: 'identity.unknown.title',
      philosophyKey: 'identity.unknown.philosophy',
      orientationKey: 'analytical',
      readiness: ReadinessState.unknown,
      recommendationIds: [],
    );
  }

  // Map qualified attempts into deterministic Geometria Mentis outcome records
  // using true primitive/codex -> MindDimension mapping.
  final records = <IdentityOutcomeRecord>[];
  for (final a in attempts) {
    if (!a.assessmentEligible || a.result == 'unresolved') continue;
    final signal = a.result == 'independent' ? 92.0 : 68.0;
    records.add(
      IdentityOutcomeRecord(
        dimension: resolveDimensionForPuzzleId(a.puzzleId),
        performanceSignal: signal,
        isQuickPlayAutoSelected: a.entryPath == 'quick',
      ),
    );
  }

  final eval = engine.identityClassifier.evaluateCheckpoint(
    records: records,
    currentPersonalityId: latest?.typeId,
    currentDimension: null,
    pendingDimension: null,
    priorConsecutiveCheckpoints: 2,
  );

  if (eval.viewDto.readiness == ReadinessState.revealed &&
      eval.viewDto.personalityId != latest?.typeId) {
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.saveIdentitySnapshot(
      snapshotId: 'snap_${eval.viewDto.personalityId}_$now',
      typeId: eval.viewDto.personalityId,
      orientation: eval.viewDto.orientationKey,
      tendencyJson: '{}',
      performanceJson: '{}',
      evidenceCountsJson: '{"total":${records.length}}',
      checkpoint: (latest?.checkpoint ?? 0) + 1,
      nowEpochMs: now,
    );
  }

  return eval.viewDto;
});
