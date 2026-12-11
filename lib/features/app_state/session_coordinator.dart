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

  /// True 3-Act Chronicle progression:
  /// - Act I (Codex 1..7, T1..T3): Foundational 1-tap studies introducing each primitive.
  /// - Act II (Codex 8..14, T4..T7): Sequential pairs, double-tap, cross-belt gears & levers.
  /// - Act III (Codex 15..21, T8..T10): 3x3 matrices, 6-gear chains & cross-primitive synthesis.
  static List<String> _templatesForChronicleCodex(int codexNum) {
    return switch (codexNum) {
      // Act I · The Awakening (Foundational 1-Tap per primitive)
      1 => const ['tpl_geo_multi_attr', 'tpl_geo_side_prog'],
      2 => const ['tpl_let_poly_cipher', 'tpl_let_mirror_pair'],
      3 => const ['tpl_num_poly_seq', 'tpl_num_alt_interleave'],
      4 => const ['tpl_col_pattern_rule', 'tpl_col_matrix_mirror'],
      5 => const ['tpl_typ_mirror_y_odd', 'tpl_typ_rot_90_odd'],
      6 => const [
        'tpl_sym_astro_cycle',
        'tpl_sym_orbit_step',
        'tpl_grp_gear_chain',
      ],
      7 => const [
        'tpl_scl_balance_ratio',
        'tpl_rhy_cadence_pair',
        'tpl_rhy_double_accent',
      ],
      // Act II · The Enlightenment (Pairs, Double-Tap & Compound Laws)
      8 => const [
        'tpl_geo_pair_mirror',
        'tpl_geo_dual_step',
        'tpl_col_pair_match',
      ],
      9 => const ['tpl_let_skip_grow', 'tpl_num_fib_shift', 'tpl_num_pair_sum'],
      10 => const [
        'tpl_col_matrix_diag',
        'tpl_col_pattern_rule',
        'tpl_col_pair_match',
      ],
      11 => const [
        'tpl_typ_glyph_law',
        'tpl_typ_double_tap_odd',
        'tpl_sym_pair_twin',
      ],
      12 => const [
        'tpl_grp_gear_chain',
        'tpl_grp_gear_parity',
        'tpl_grp_gear_odd_count',
      ],
      13 => const [
        'tpl_scl_balance_ratio',
        'tpl_scl_double_pan',
        'tpl_scl_pair_sum',
      ],
      14 => const [
        'tpl_rhy_mirror_beat',
        'tpl_rhy_cadence_pair',
        'tpl_sym_constellation_sum',
      ],
      // Act III · The Transcendence (3x3 Matrices & Master Synthesis)
      15 => const [
        'tpl_num_matrix_3x3',
        'tpl_col_pattern_rule',
        'tpl_geo_dual_step',
      ],
      16 => const [
        'tpl_grp_gear_parity',
        'tpl_scl_double_pan',
        'tpl_typ_double_tap_odd',
      ],
      17 => const [
        'tpl_num_matrix_3x3',
        'tpl_num_fib_shift',
        'tpl_let_skip_grow',
      ],
      18 => const [
        'tpl_col_pattern_rule',
        'tpl_col_matrix_diag',
        'tpl_rhy_mirror_beat',
      ],
      19 => const [
        'tpl_typ_glyph_law',
        'tpl_typ_double_tap_odd',
        'tpl_geo_pair_mirror',
      ],
      20 => const [
        'tpl_num_matrix_3x3',
        'tpl_grp_gear_odd_count',
        'tpl_scl_pair_sum',
      ],
      _ => const [
        'tpl_num_matrix_3x3',
        'tpl_col_pattern_rule',
        'tpl_grp_gear_chain',
        'tpl_scl_double_pan',
        'tpl_typ_double_tap_odd',
        'tpl_rhy_mirror_beat',
        'tpl_geo_dual_step',
      ],
    };
  }

  ActiveExperimentPayload loadChronicleSlot({
    required String codexId,
    required int slotIndex,
  }) {
    final codexNum = int.tryParse(codexId.split('_').last) ?? 1;
    final act = ((codexNum - 1) ~/ 7) + 1;
    final templates = _templatesForChronicleCodex(codexNum);
    // Strict tier envelope per Act: Act I (T1..T3), Act II (T4..T7), Act III (T8..T10)
    final tierIdx = switch (act) {
      1 => ((codexNum - 1) ~/ 3 + (slotIndex ~/ 25)).clamp(0, 2),
      2 => (3 + ((codexNum - 8) ~/ 2) + (slotIndex ~/ 25)).clamp(3, 6),
      _ => (7 + ((codexNum - 15) ~/ 3) + (slotIndex ~/ 30)).clamp(7, 9),
    };
    final seed = ProceduralPuzzleGenerator.derivePersonalSeed(
      installSalt: '$installSalt:$codexId',
      mode: 'chronicle_story',
      episodeIndex: slotIndex,
    );
    final templatePicker = SplitMix64(seed ^ 0x517CC1B727220A95);
    final templateId = templates[templatePicker.nextInt(templates.length)];
    final generated = engine.proceduralGenerator.generate(
      seed: seed,
      tier: DifficultyTier.values[tierIdx],
      forcedTemplateId: templateId,
    );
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
    if (mode.startsWith('collector_folio_')) {
      final folioIdx = int.tryParse(mode.split('_').last) ?? 0;
      return loadCollectorFolioStudy(
        folioIndex: folioIdx,
        episodeCounter: episodeCounter,
      );
    }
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

  static const List<String> _collectorFolioTemplates = [
    'tpl_folio_double_mirror', // Folio I · The Mirror Manuscript
    'tpl_folio_magic_square', // Folio II · The Forbidden Numbers
    'tpl_folio_paradox_lever', // Folio III · The Chamber of Paradox
    'tpl_folio_geo_raven_3x3', // Folio IV · The Geometry of Chaos
    'tpl_folio_caesar_wheel', // Folio V · The Silent Alphabet
  ];

  /// Loads an exclusive Collector's Folio study (Folio I..VI) using mechanics
  /// not found in the free Chronicle/Quick Play pool.
  ActiveExperimentPayload loadCollectorFolioStudy({
    required int folioIndex,
    required int episodeCounter,
  }) {
    final clamped = folioIndex.clamp(0, 5);
    final mode = 'collector_folio_$clamped';
    final seed = ProceduralPuzzleGenerator.derivePersonalSeed(
      installSalt: installSalt,
      mode: mode,
      episodeIndex: episodeCounter,
    );
    final String templateId;
    final DifficultyTier tier;
    if (clamped < _collectorFolioTemplates.length) {
      templateId = _collectorFolioTemplates[clamped];
      tier = DifficultyTier.values[(4 + (episodeCounter ~/ 8)).clamp(4, 8)];
    } else {
      // Folio VI · The Infinite Mind: Master Synthesis of all 5 exclusive mechanics (T8..T10)
      final picker = SplitMix64(seed ^ 0x9E3779B97F4A7C15);
      templateId =
          _collectorFolioTemplates[picker.nextInt(
            _collectorFolioTemplates.length,
          )];
      tier = DifficultyTier.values[(7 + (episodeCounter % 3)).clamp(7, 9)];
    }
    final generated = engine.proceduralGenerator.generate(
      seed: seed,
      tier: tier,
      forcedTemplateId: templateId,
    );
    return ActiveExperimentPayload(
      puzzle: generated.puzzle,
      entryPath: 'manual',
      mode: mode,
      canonicalSignature:
          null, // Premium expansion: 0 core reward per AGENTS.md §4.2
      templateId: generated.templateId,
      codexSlot: episodeCounter,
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
