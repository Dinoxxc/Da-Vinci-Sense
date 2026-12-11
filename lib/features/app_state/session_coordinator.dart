import '../../data/db/app_database.dart';
import '../../data/packs/bundled_pack_repository.dart';
import '../../engine/sense_engine.dart';

enum PlaySessionKind { chronicle, quickPlay, infinitum }

class ActiveExperimentPayload {
  final PuzzleItem puzzle;
  final String entryPath;
  final String mode;
  final String? canonicalSignature;
  final String? templateId;
  final int? codexSlot; // 1..50 in Chronicle
  final String? codexId;

  const ActiveExperimentPayload({
    required this.puzzle,
    required this.entryPath,
    required this.mode,
    this.canonicalSignature,
    this.templateId,
    this.codexSlot,
    this.codexId,
  });
}

/// Loads the next experiment seamlessly for Chronicle (50/Codex), Quick Play,
/// or Infinitum without forcing the player back to the Hub.
class SessionPuzzleLoader {
  final SenseEngine engine;
  final AppDatabase db;
  final BundledPackRepository? repo;
  final String installSalt;

  const SessionPuzzleLoader({
    required this.engine,
    required this.db,
    this.repo,
    this.installSalt = 'local_default_salt',
  });

  ActiveExperimentPayload loadChronicleSlot({
    required String codexId,
    required int slotIndex,
  }) {
    final codexNum = int.tryParse(codexId.split('_').last) ?? 1;
    final templates = ProceduralPuzzleGenerator.allTemplateIds;
    final saltOffset = installSalt.codeUnits.fold<int>(0, (a, b) => a + b);
    final templateId =
        templates[(codexNum - 1 + (slotIndex - 1) + saltOffset) %
            templates.length];
    final tierIdx = ((codexNum - 1) ~/ 3 + (slotIndex ~/ 12)).clamp(0, 9);
    final seed = ProceduralPuzzleGenerator.derivePersonalSeed(
      installSalt: '$installSalt:$codexId',
      mode: 'chronicle_story',
      episodeIndex: slotIndex,
    );
    final generated = engine.proceduralGenerator.generate(
      seed: seed,
      tier: DifficultyTier.values[tierIdx],
      forcedTemplateId: templateId,
    );
    final act = ((codexNum - 1) ~/ 7) + 1;
    final storyPuzzle = PuzzleItem(
      id: 'story_a${act}_c${codexNum.toString().padLeft(2, '0')}_${slotIndex.toString().padLeft(3, '0')}',
      act: act,
      codexId: codexId,
      tier: generated.puzzle.tier,
      primitive: generated.puzzle.primitive,
      interaction: generated.puzzle.interaction,
      seed: seed,
      prompt: generated.puzzle.prompt,
      hint: generated.puzzle.hint,
      explanation: generated.puzzle.explanation,
      canvasSpec: generated.puzzle.canvasSpec,
      options: generated.puzzle.options,
      solution: generated.puzzle.solution,
      accessibility: generated.puzzle.accessibility,
    );

    return ActiveExperimentPayload(
      puzzle: storyPuzzle,
      entryPath: 'manual',
      mode: 'chronicle',
      templateId: generated.templateId,
      codexId: codexId,
      codexSlot: slotIndex,
    );
  }

  Future<ActiveExperimentPayload> loadNextQuickPlay({
    required int episodeCounter,
  }) async {
    final recentRows = await db.getRecentSelectionEpisodes();
    final recentIds = recentRows.map((r) => r.puzzleId).toSet();
    final solvedIds = await db.getSolvedStoryPuzzleIds();
    final excludedIds = {...recentIds, ...solvedIds};
    final unplayedCurated = (repo?.puzzlePack.puzzles ?? const <PuzzleItem>[])
        .where((p) => !excludedIds.contains(p.id))
        .toList();

    if (unplayedCurated.isNotEmpty) {
      final recent = recentRows
          .map(
            (r) => SelectionEpisode(
              puzzleId: r.puzzleId,
              codexId: r.codexId,
              primitive: VisualPrimitive.values.firstWhere(
                (v) => v.name == r.category,
                orElse: () => VisualPrimitive.geometry,
              ),
              tier: DifficultyTier.values[(r.tier - 1).clamp(0, 9)],
            ),
          )
          .toList();
      final picked = engine.dynamicSelector.selectNext(
        candidates: unplayedCurated,
        recentHistory: recent,
        preferredTier: DifficultyTier.t2,
        prng: SplitMix64(
          DateTime.now().millisecondsSinceEpoch + episodeCounter,
        ),
      );
      if (picked != null) {
        return ActiveExperimentPayload(
          puzzle: picked,
          entryPath: 'quick',
          mode: 'quick_play',
        );
      }
    }

    return loadNextInfinitum(
      mode: 'quick_play',
      episodeCounter: episodeCounter,
      tier: DifficultyTier.t3,
      entryPath: 'quick',
    );
  }

  /// Maps each of the 9 Mastery Trials (in _TrialsConstellationOverlay order:
  /// Geometry, Letters, Numbers, Color, Typography, Symbols, Graphs, Scales, Rhythm)
  /// to every procedural template belonging to that exact visual primitive.
  static const List<List<String>> _masteryTrialTemplates = [
    // 0: Geometry
    [
      'tpl_geo_multi_attr',
      'tpl_geo_side_prog',
      'tpl_geo_dual_step',
      'tpl_geo_pair_mirror',
    ],
    // 1: Letters
    ['tpl_let_poly_cipher', 'tpl_let_mirror_pair', 'tpl_let_skip_grow'],
    // 2: Numbers
    [
      'tpl_num_poly_seq',
      'tpl_num_alt_interleave',
      'tpl_num_fib_shift',
      'tpl_num_matrix_3x3',
      'tpl_num_pair_sum',
    ],
    // 3: Color & Pattern
    [
      'tpl_col_pattern_rule',
      'tpl_col_matrix_mirror',
      'tpl_col_matrix_diag',
      'tpl_col_pair_match',
    ],
    // 4: Typography
    [
      'tpl_typ_glyph_law',
      'tpl_typ_mirror_y_odd',
      'tpl_typ_baseline_odd',
      'tpl_typ_double_tap_odd',
    ],
    // 5: Symbols
    [
      'tpl_sym_astro_cycle',
      'tpl_sym_alt_rays',
      'tpl_sym_desc_rays',
      'tpl_sym_pair_twin',
    ],
    // 6: Graphs / Gears
    ['tpl_grp_gear_chain', 'tpl_grp_reverse_chain', 'tpl_grp_mid_target'],
    // 7: Scales
    ['tpl_scl_balance_ratio', 'tpl_scl_double_pan', 'tpl_scl_pair_sum'],
    // 8: Rhythm
    ['tpl_rhy_cadence_pair', 'tpl_rhy_mirror_beat', 'tpl_rhy_double_accent'],
  ];

  ActiveExperimentPayload loadNextInfinitum({
    required String mode,
    required int episodeCounter,
    required DifficultyTier tier,
    String entryPath = 'manual',
    String? forcedTemplateId,
  }) {
    String? resolvedTemplateId = forcedTemplateId;
    int? trialSlot;
    if (mode.startsWith('mastery_trial_')) {
      final idx =
          (int.tryParse(mode.split('_').last) ?? 0) %
          _masteryTrialTemplates.length;
      final pool = _masteryTrialTemplates[idx];
      resolvedTemplateId ??= pool[(episodeCounter - 1).abs() % pool.length];
      trialSlot = episodeCounter.clamp(1, 50);
    }

    final seed = ProceduralPuzzleGenerator.derivePersonalSeed(
      installSalt: '$installSalt:${DateTime.now().day}',
      mode: mode,
      episodeIndex: episodeCounter,
    );
    final generated = engine.proceduralGenerator.generate(
      seed: seed,
      tier: tier,
      forcedTemplateId: resolvedTemplateId,
    );
    return ActiveExperimentPayload(
      puzzle: generated.puzzle,
      entryPath: entryPath,
      mode: mode,
      canonicalSignature: generated.canonicalSignature,
      templateId: generated.templateId,
      codexSlot: trialSlot,
    );
  }

  /// Deterministic global Daily Mystery or Weekly Enigma challenge via sha256.
  ActiveExperimentPayload loadDailyOrWeekly({required bool isWeekly}) {
    final now = DateTime.now().toUtc();
    final utcPeriod = isWeekly
        ? '${now.year}-W${((now.difference(DateTime.utc(now.year, 1, 1)).inDays) ~/ 7 + 1).toString().padLeft(2, '0')}'
        : now.toIso8601String().substring(0, 10);
    final mode = isWeekly ? 'weekly_enigma' : 'daily_mystery';
    final seed = SplitMix64.derivePeriodSeed(
      utcPeriod: utcPeriod,
      packVersion: '1.0.0',
      mode: mode,
    );
    final generated = engine.proceduralGenerator.generate(
      seed: seed,
      tier: isWeekly ? DifficultyTier.t7 : DifficultyTier.t5,
    );
    return ActiveExperimentPayload(
      puzzle: generated.puzzle,
      entryPath: 'manual',
      mode: mode,
      canonicalSignature: generated.canonicalSignature,
      templateId: generated.templateId,
    );
  }

  /// Final Enigma (3 high-tier stages, 100% ad-free).
  ActiveExperimentPayload loadFinalEnigmaStage(int stage) {
    final clampedStage = stage.clamp(1, 3);
    final seed = SplitMix64.derivePeriodSeed(
      utcPeriod: 'final_enigma_stage_$clampedStage',
      packVersion: '1.0.0',
      mode: 'final_enigma',
    );
    final tier = DifficultyTier.values[7 + (clampedStage - 1)]; // T8..T10
    final generated = engine.proceduralGenerator.generate(
      seed: seed,
      tier: tier,
    );
    return ActiveExperimentPayload(
      puzzle: generated.puzzle,
      entryPath: 'manual',
      mode: 'final_enigma',
      canonicalSignature: generated.canonicalSignature,
      templateId: generated.templateId,
      codexSlot: clampedStage,
    );
  }
}
