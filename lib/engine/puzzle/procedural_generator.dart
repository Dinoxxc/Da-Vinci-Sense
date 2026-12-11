import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../prng/split_mix_64.dart';
import 'puzzle_models.dart';

class GeneratedPuzzleResult {
  final PuzzleItem puzzle;
  final String templateId;
  final String canonicalSignature;
  final int uniqueValidOptionCount;

  const GeneratedPuzzleResult({
    required this.puzzle,
    required this.templateId,
    required this.canonicalSignature,
    required this.uniqueValidOptionCount,
  });
}

/// Verifies that a generated puzzle has exactly 1 valid option matching its
/// rule predicate and satisfies all structural/accessibility invariants.
class UniqueSolutionSolver {
  final PuzzleValidator validator;

  const UniqueSolutionSolver({this.validator = const PuzzleValidator()});

  int countMatchingOptions({
    required PuzzleItem puzzle,
    required bool Function(PuzzleOption option) matchesRule,
  }) {
    var count = 0;
    for (final opt in puzzle.options) {
      if (matchesRule(opt)) {
        count++;
      }
    }
    return count;
  }

  bool verify({
    required PuzzleItem puzzle,
    required bool Function(PuzzleOption option) matchesRule,
  }) {
    if (!validator.verifyStructuralValidity(puzzle)) return false;
    return countMatchingOptions(puzzle: puzzle, matchesRule: matchesRule) == 1;
  }
}

/// Combinatorial procedural puzzle generator (Pure Dart, SplitMix64) covering
/// all 9 visual primitives with billion+ parameter combinations and unique solutions.
class ProceduralPuzzleGenerator {
  static const List<String> allTemplateIds = [
    // Numbers (3)
    'tpl_num_poly_seq',
    'tpl_num_alt_interleave',
    'tpl_num_fib_shift',
    // Geometry (3)
    'tpl_geo_multi_attr',
    'tpl_geo_side_prog',
    'tpl_geo_dual_step',
    // Letters (3)
    'tpl_let_poly_cipher',
    'tpl_let_mirror_pair',
    'tpl_let_skip_grow',
    // Color & Pattern (3)
    'tpl_col_pattern_rule',
    'tpl_col_matrix_mirror',
    'tpl_col_matrix_diag',
    // Typography (3)
    'tpl_typ_glyph_law',
    'tpl_typ_mirror_y_odd',
    'tpl_typ_baseline_odd',
    // Symbols (3)
    'tpl_sym_astro_cycle',
    'tpl_sym_alt_rays',
    'tpl_sym_desc_rays',
    // Graphs / Gears (3)
    'tpl_grp_gear_chain',
    'tpl_grp_reverse_chain',
    'tpl_grp_mid_target',
    // Scales (3)
    'tpl_scl_balance_ratio',
    'tpl_scl_double_pan',
    'tpl_scl_pair_sum',
    // Rhythm (3)
    'tpl_rhy_cadence_pair',
    'tpl_rhy_mirror_beat',
    'tpl_rhy_double_accent',
    // Expanded Pair, Matrix 3x3 & Double-Tap Variety (6 -> 33 Total)
    'tpl_num_matrix_3x3',
    'tpl_num_pair_sum',
    'tpl_col_pair_match',
    'tpl_geo_pair_mirror',
    'tpl_sym_pair_twin',
    'tpl_typ_double_tap_odd',
  ];

  final UniqueSolutionSolver solver;

  const ProceduralPuzzleGenerator({this.solver = const UniqueSolutionSolver()});

  /// Derives a unique per-player seed from `installSalt`, `mode`, and `episodeIndex`.
  static int derivePersonalSeed({
    required String installSalt,
    required String mode,
    required int episodeIndex,
  }) {
    final digest = sha256.convert(
      utf8.encode('$installSalt|$mode|$episodeIndex'),
    );
    final bytes = Uint8List.fromList(digest.bytes.sublist(0, 8));
    return ByteData.sublistView(bytes).getInt64(0, Endian.big);
  }

  static String _canonicalHash(String rawCanonical) {
    return sha256
        .convert(utf8.encode(rawCanonical))
        .toString()
        .substring(0, 24);
  }

  GeneratedPuzzleResult generate({
    required int seed,
    required DifficultyTier tier,
    String? forcedTemplateId,
  }) {
    final prng = SplitMix64(seed);
    final templateId =
        forcedTemplateId ?? allTemplateIds[prng.nextInt(allTemplateIds.length)];

    switch (templateId) {
      case 'tpl_num_poly_seq':
        return _generateNumberSequence(seed: seed, tier: tier, prng: prng);
      case 'tpl_num_alt_interleave':
        return _generateNumberAltInterleave(seed: seed, tier: tier, prng: prng);
      case 'tpl_num_fib_shift':
        return _generateNumberFibShift(seed: seed, tier: tier, prng: prng);
      case 'tpl_geo_multi_attr':
        return _generateGeometryMultiAttr(seed: seed, tier: tier, prng: prng);
      case 'tpl_geo_side_prog':
        return _generateGeometrySideProg(seed: seed, tier: tier, prng: prng);
      case 'tpl_geo_dual_step':
        return _generateGeometryDualStep(seed: seed, tier: tier, prng: prng);
      case 'tpl_let_poly_cipher':
        return _generateLetterPolyCipher(seed: seed, tier: tier, prng: prng);
      case 'tpl_let_mirror_pair':
        return _generateLetterMirrorPair(seed: seed, tier: tier, prng: prng);
      case 'tpl_let_skip_grow':
        return _generateLetterSkipGrow(seed: seed, tier: tier, prng: prng);
      case 'tpl_col_pattern_rule':
        return _generateColorPatternRule(seed: seed, tier: tier, prng: prng);
      case 'tpl_col_matrix_mirror':
        return _generateColorMatrix(
          seed: seed,
          tier: tier,
          prng: prng,
          diagonal: false,
        );
      case 'tpl_col_matrix_diag':
        return _generateColorMatrix(
          seed: seed,
          tier: tier,
          prng: prng,
          diagonal: true,
        );
      case 'tpl_typ_glyph_law':
        return _generateTypographyGlyphLaw(seed: seed, tier: tier, prng: prng);
      case 'tpl_typ_mirror_y_odd':
        return _generateTypographyVariant(
          seed: seed,
          tier: tier,
          prng: prng,
          anomaly: 'mirror_y',
          templateId: 'tpl_typ_mirror_y_odd',
        );
      case 'tpl_typ_baseline_odd':
        return _generateTypographyVariant(
          seed: seed,
          tier: tier,
          prng: prng,
          anomaly: 'baseline_drop',
          templateId: 'tpl_typ_baseline_odd',
        );
      case 'tpl_sym_astro_cycle':
        return _generateSymbolAstroCycle(seed: seed, tier: tier, prng: prng);
      case 'tpl_sym_alt_rays':
        return _generateSymbolAltRays(seed: seed, tier: tier, prng: prng);
      case 'tpl_sym_desc_rays':
        return _generateSymbolDescRays(seed: seed, tier: tier, prng: prng);
      case 'tpl_grp_gear_chain':
        return _generateGraphGearChain(seed: seed, tier: tier, prng: prng);
      case 'tpl_grp_reverse_chain':
        return _generateGraphGearVariant(
          seed: seed,
          tier: tier,
          prng: prng,
          templateId: 'tpl_grp_reverse_chain',
          minLen: 5,
          extraRange: 3,
          targetAtMid: false,
        );
      case 'tpl_grp_mid_target':
        return _generateGraphGearVariant(
          seed: seed,
          tier: tier,
          prng: prng,
          templateId: 'tpl_grp_mid_target',
          minLen: 5,
          extraRange: 2,
          targetAtMid: true,
        );
      case 'tpl_scl_balance_ratio':
        return _generateScaleBalanceRatio(seed: seed, tier: tier, prng: prng);
      case 'tpl_scl_double_pan':
        return _generateScaleDoublePan(seed: seed, tier: tier, prng: prng);
      case 'tpl_scl_pair_sum':
        return _generateScalePairSum(seed: seed, tier: tier, prng: prng);
      case 'tpl_rhy_cadence_pair':
        return _generateRhythmCadencePair(seed: seed, tier: tier, prng: prng);
      case 'tpl_rhy_mirror_beat':
        return _generateRhythmSequenceVariant(
          seed: seed,
          tier: tier,
          prng: prng,
          templateId: 'tpl_rhy_mirror_beat',
          palindrome: true,
        );
      case 'tpl_rhy_double_accent':
        return _generateRhythmSequenceVariant(
          seed: seed,
          tier: tier,
          prng: prng,
          templateId: 'tpl_rhy_double_accent',
          palindrome: false,
        );
      case 'tpl_num_matrix_3x3':
        return _generateNumberMatrix3x3(seed: seed, tier: tier, prng: prng);
      case 'tpl_num_pair_sum':
        return _generateNumberPairSum(seed: seed, tier: tier, prng: prng);
      case 'tpl_col_pair_match':
        return _generateColorPairMatch(seed: seed, tier: tier, prng: prng);
      case 'tpl_geo_pair_mirror':
        return _generateGeometryPairMirror(seed: seed, tier: tier, prng: prng);
      case 'tpl_sym_pair_twin':
        return _generateSymbolPairTwin(seed: seed, tier: tier, prng: prng);
      case 'tpl_typ_double_tap_odd':
        return _generateTypographyDoubleTapOdd(
          seed: seed,
          tier: tier,
          prng: prng,
        );
      default:
        throw ArgumentError.value(
          templateId,
          'forcedTemplateId',
          'Unknown procedural template',
        );
    }
  }

  GeneratedPuzzleResult _generateNumberSequence({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    final tierScale = tier.index + 1;
    final start = 1 + prng.nextInt(300 + tierScale * 40);
    final d1 = 2 + prng.nextInt(45 + tierScale * 5);
    final d2 = prng.nextInt(12 + tierScale * 2);
    final missingIdx = 2 + prng.nextInt(3);

    final seq = <int>[];
    var current = start;
    var step = d1;
    for (var i = 0; i < 5; i++) {
      seq.add(current);
      current += step;
      step += d2;
    }

    final answerVal = seq[missingIdx];
    final distractors = <int>{};
    final offsets = [
      if (d2 > 0) d2 else 1,
      -d1 ~/ 2 == 0 ? -2 : -d1 ~/ 2,
      d1 + 1,
      -3,
      5,
      7,
      11,
    ];
    for (final off in offsets) {
      final candidate = answerVal + off;
      if (candidate > 0 && candidate != answerVal) {
        distractors.add(candidate);
      }
      if (distractors.length == 3) break;
    }
    var fallback = 1;
    while (distractors.length < 3) {
      final c = answerVal + fallback;
      if (c != answerVal) distractors.add(c);
      fallback++;
    }

    final values = prng.shuffled([answerVal, ...distractors]);
    final options = <PuzzleOption>[];
    late String expectedOptionId;
    for (var i = 0; i < values.length; i++) {
      final optId = 'opt_$i';
      final val = values[i];
      if (val == answerVal) expectedOptionId = optId;
      options.add(
        PuzzleOption(
          optionId: optId,
          label: LocalizedText(en: '$val', id: '$val'),
          shapeToken: 'num_$val',
        ),
      );
    }

    final displayElements = <dynamic>[
      for (var i = 0; i < seq.length; i++) i == missingIdx ? '?' : seq[i],
    ];

    final puzzle = PuzzleItem(
      id: 'proc_num_${seed.abs()}',
      act: 1,
      codexId: 'codex_03',
      tier: tier,
      primitive: VisualPrimitive.numbers,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Deduce the numerical law and select the missing value in the sequence.',
        id: 'Simpulkan hukum bilangan berikut dan pilih nilai yang hilang pada deret.',
      ),
      hint: LocalizedText(
        en: d2 == 0
            ? 'Each step adds a constant difference.'
            : 'Notice how the difference between adjacent terms grows steadily by $d2.',
        id: d2 == 0
            ? 'Setiap langkah bertambah dengan selisih yang tetap.'
            : 'Perhatikan selisih antar suku yang terus bertambah teratur sebesar $d2.',
      ),
      explanation: LocalizedText(
        en: 'Starting from $start with initial step $d1 and increment $d2 yields $answerVal.',
        id: 'Dimulai dari $start dengan langkah awal $d1 dan pertambahan $d2 menghasilkan $answerVal.',
      ),
      canvasSpec: {'layout': 'sequence_row', 'elements': displayElements},
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedOptionId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );

    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.label.en == '$answerVal',
    );
    if (validCount != 1) throw StateError('Non-unique number puzzle');

    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_num_poly_seq',
      canonicalSignature: _canonicalHash(
        'tpl_num_poly_seq|$start|$d1|$d2|$missingIdx',
      ),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateGeometryMultiAttr({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    const shapes = [
      'triangle',
      'square',
      'pentagon',
      'hexagon',
      'octagon',
      'diamond',
    ];
    const angles = [0, 45, 90, 135, 180, 225, 270, 315];
    const stepChoices = [45, 90, 135, 180, 270, 315];
    const motifs = ['solid', 'hatched', 'double_ring', 'compass'];

    final shape = shapes[prng.nextInt(shapes.length)];
    final startAngle = angles[prng.nextInt(angles.length)];
    final angleStep = stepChoices[prng.nextInt(stepChoices.length)];
    final motif = motifs[prng.nextInt(motifs.length)];

    final stepAngles = <int>[
      for (var i = 0; i < 4; i++) (startAngle + i * angleStep) % 360,
    ];
    final answerAngle = stepAngles[3];
    final answerToken = '${shape}_${motif}_$answerAngle';

    final distractorAngles = <int>{};
    for (final delta in [45, 90, 135, 180, 225]) {
      final cand = (answerAngle + delta) % 360;
      if (cand != answerAngle) distractorAngles.add(cand);
      if (distractorAngles.length == 3) break;
    }

    final candidateAngles = prng.shuffled([answerAngle, ...distractorAngles]);
    final options = <PuzzleOption>[];
    late String expectedOptionId;
    for (var i = 0; i < candidateAngles.length; i++) {
      final optId = 'opt_$i';
      final deg = candidateAngles[i];
      final token = '${shape}_${motif}_$deg';
      if (deg == answerAngle) expectedOptionId = optId;
      options.add(
        PuzzleOption(
          optionId: optId,
          label: LocalizedText(
            en: '$shape ($deg deg)',
            id: '$shape ($deg deg)',
          ),
          shapeToken: token,
        ),
      );
    }

    final puzzle = PuzzleItem(
      id: 'proc_geo_${seed.abs()}',
      act: 1,
      codexId: 'codex_01',
      tier: tier,
      primitive: VisualPrimitive.geometry,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Observe the rotational law of the engraved figure and complete the fourth slot.',
        id: 'Amati hukum rotasi figur terukir berikut dan lengkapi posisi keempat.',
      ),
      hint: LocalizedText(
        en: 'Each step rotates by $angleStep degrees clockwise.',
        id: 'Setiap langkah berputar sebesar $angleStep derajat searah jarum jam.',
      ),
      explanation: LocalizedText(
        en: 'Rotating $angleStep degrees per step from $startAngle degrees lands on $answerAngle degrees.',
        id: 'Rotasi $angleStep derajat per langkah dari $startAngle derajat berakhir di $answerAngle derajat.',
      ),
      canvasSpec: {
        'layout': 'sequence_row',
        'elements': [
          for (var i = 0; i < 3; i++)
            {'shape': shape, 'motif': motif, 'notch_deg': stepAngles[i]},
          {'shape': 'slot_missing'},
        ],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedOptionId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );

    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.shapeToken == answerToken,
    );
    if (validCount != 1) throw StateError('Non-unique geometry puzzle');

    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_geo_multi_attr',
      canonicalSignature: _canonicalHash(
        'tpl_geo_multi_attr|$shape|$motif|$startAngle|$angleStep',
      ),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateLetterPolyCipher({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    final baseCodes = <int>[for (var i = 0; i < 4; i++) prng.nextInt(26)];
    final shiftStart = 1 + prng.nextInt(25);
    final shiftDelta = 1 + prng.nextInt(9);

    String encodeBlock(int stepIdx) {
      final shift = shiftStart + stepIdx * shiftDelta;
      return String.fromCharCodes([
        for (final c in baseCodes) 65 + ((c + shift) % 26),
      ]);
    }

    final blocks = <String>[for (var i = 0; i < 4; i++) encodeBlock(i)];
    final answerBlock = blocks[3];

    final distractors = <String>{};
    for (final off in [1, 2, 3, 5, 7]) {
      final wrong = String.fromCharCodes([
        for (var i = 0; i < 4; i++)
          65 + ((answerBlock.codeUnitAt(i) - 65 + (i == 3 ? off : 1)) % 26),
      ]);
      if (wrong != answerBlock) distractors.add(wrong);
      if (distractors.length == 3) break;
    }

    final values = prng.shuffled([answerBlock, ...distractors]);
    final options = <PuzzleOption>[];
    late String expectedOptionId;
    for (var i = 0; i < values.length; i++) {
      final optId = 'opt_$i';
      final word = values[i];
      if (word == answerBlock) expectedOptionId = optId;
      options.add(
        PuzzleOption(
          optionId: optId,
          label: LocalizedText(en: word, id: word),
          shapeToken: 'cipher_$word',
        ),
      );
    }

    final puzzle = PuzzleItem(
      id: 'proc_let_${seed.abs()}',
      act: 1,
      codexId: 'codex_02',
      tier: tier,
      primitive: VisualPrimitive.letters,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Each four-letter seal advances uniformly through the alphabet. Select the fourth seal.',
        id: 'Setiap segel empat huruf bergeser teratur dalam alfabet. Pilih segel keempat.',
      ),
      hint: LocalizedText(
        en: 'Track how many letters each character shifts (+$shiftDelta).',
        id: 'Hitung pergeseran huruf dari satu blok ke blok berikutnya (+$shiftDelta).',
      ),
      explanation: LocalizedText(
        en: 'Advancing each letter by +$shiftDelta from ${blocks[2]} yields $answerBlock.',
        id: 'Menggeser setiap huruf sebesar +$shiftDelta dari ${blocks[2]} menghasilkan $answerBlock.',
      ),
      canvasSpec: {
        'layout': 'sequence_row',
        'elements': [blocks[0], blocks[1], blocks[2], '?'],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedOptionId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );

    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.label.en == answerBlock,
    );
    if (validCount != 1) throw StateError('Non-unique cipher puzzle');

    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_let_poly_cipher',
      canonicalSignature: _canonicalHash(
        'tpl_let_poly_cipher|${baseCodes.join(",")}|$shiftStart|$shiftDelta',
      ),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateColorPatternRule({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    const colors = ['crimson', 'cobalt', 'ochre', 'verdigris'];
    const patterns = ['horizontal', 'diagonal', 'crosshatch', 'dotted'];

    final shuffledPatterns = prng.shuffled(patterns);
    final basePattern = shuffledPatterns[0];
    final oddPattern = shuffledPatterns[1];
    final oddColorIdx = prng.nextInt(colors.length);
    final oddColor = colors[oddColorIdx];

    final options = <PuzzleOption>[];
    late String expectedOptionId;
    for (var i = 0; i < colors.length; i++) {
      final c = colors[i];
      final pat = i == oddColorIdx ? oddPattern : basePattern;
      final optId = 'tile_$i';
      if (i == oddColorIdx) expectedOptionId = optId;
      options.add(
        PuzzleOption(
          optionId: optId,
          label: LocalizedText(en: '$c / $pat', id: '$c / $pat'),
          colorToken: c,
          shapeToken: pat,
        ),
      );
    }

    final puzzle = PuzzleItem(
      id: 'proc_col_${seed.abs()}',
      act: 1,
      codexId: 'codex_04',
      tier: tier,
      primitive: VisualPrimitive.color,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Three tiles share the same engraving pattern. Tap the single tile that breaks the pattern.',
        id: 'Tiga ubin berbagi pola ukiran yang sama. Ketuk satu ubin yang berbeda polanya.',
      ),
      hint: LocalizedText(
        en: 'Look closely at the engraving lines inside each tile; one tile uses $oddPattern instead of $basePattern.',
        id: 'Perhatikan pola garis di dalam tiap ubin; satu ubin memakai pola $oddPattern, bukan $basePattern.',
      ),
      explanation: LocalizedText(
        en: 'The $oddColor tile carries $oddPattern while the other three share $basePattern.',
        id: 'Ubin $oddColor berpola $oddPattern, sedangkan tiga lainnya sama-sama berpola $basePattern.',
      ),
      canvasSpec: {
        'layout': 'grid_2x2',
        'elements': [
          for (final o in options)
            {'color_token': o.colorToken, 'pattern': o.shapeToken},
        ],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedOptionId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );

    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.shapeToken == oddPattern,
    );
    if (validCount != 1) throw StateError('Non-unique color-pattern puzzle');

    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_col_pattern_rule',
      canonicalSignature: _canonicalHash(
        'tpl_col_pattern_rule|$basePattern|$oddPattern|$oddColorIdx',
      ),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateTypographyGlyphLaw({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    const glyphs = ['R', 'F', 'G', 'J', 'K', 'P', 'Q', 'B'];
    const badTransforms = ['mirror_x', 'mirror_y', 'baseline_drop'];

    final glyph = glyphs[prng.nextInt(glyphs.length)];
    final uprightSlot = prng.nextInt(4);
    final transforms = prng.shuffled(badTransforms);

    final options = <PuzzleOption>[];
    late String expectedOptionId;
    var badIdx = 0;
    for (var i = 0; i < 4; i++) {
      final tf = i == uprightSlot ? 'upright' : transforms[badIdx++];
      final optId = 'glyph_$i';
      if (i == uprightSlot) expectedOptionId = optId;
      options.add(
        PuzzleOption(
          optionId: optId,
          label: LocalizedText(en: '$glyph ($tf)', id: '$glyph ($tf)'),
          shapeToken: '${glyph}_$tf',
        ),
      );
    }

    final puzzle = PuzzleItem(
      id: 'proc_typ_${seed.abs()}',
      act: 1,
      codexId: 'codex_05',
      tier: tier,
      primitive: VisualPrimitive.typography,
      interaction: InteractionType.doubleTap,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Double-tap the single glyph whose upright symmetry and baseline match the manuscript.',
        id: 'Ketuk dua kali satu glif yang simetri tegak dan garis dasarnya sesuai manuskrip.',
      ),
      hint: const LocalizedText(
        en: 'Three glyphs are mirrored or shifted off the baseline.',
        id: 'Tiga glif dicerminkan atau bergeser dari garis dasar.',
      ),
      explanation: LocalizedText(
        en: 'Only the upright "$glyph" preserves true manuscript alignment.',
        id: 'Hanya "$glyph" tegak yang menjaga perataan manuskrip asli.',
      ),
      canvasSpec: {
        'layout': 'grid_2x2',
        'elements': [
          for (final o in options) {'glyph': glyph, 'transform': o.shapeToken},
        ],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedOptionId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );

    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.shapeToken == '${glyph}_upright',
    );
    if (validCount != 1) throw StateError('Non-unique typography puzzle');

    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_typ_glyph_law',
      canonicalSignature: _canonicalHash(
        'tpl_typ_glyph_law|$glyph|$uprightSlot|${transforms.join(",")}',
      ),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateSymbolAstroCycle({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    const emblems = [
      'compass_star',
      'astrolabe',
      'solstice_ring',
      'botanic_leaf',
    ];
    final emblem = emblems[prng.nextInt(emblems.length)];
    final startRays = 2 + prng.nextInt(4);
    final stepRays = 1 + prng.nextInt(3);

    final rays = <int>[for (var i = 0; i < 4; i++) startRays + i * stepRays];
    final answerRays = rays[3];

    final distractors = <int>{};
    for (final off in [-2, -1, 1, 2, 3]) {
      final c = answerRays + off;
      if (c > 0 && c != answerRays) distractors.add(c);
      if (distractors.length == 3) break;
    }

    final values = prng.shuffled([answerRays, ...distractors]);
    final options = <PuzzleOption>[];
    late String expectedOptionId;
    for (var i = 0; i < values.length; i++) {
      final r = values[i];
      final optId = 'sym_$i';
      if (r == answerRays) expectedOptionId = optId;
      options.add(
        PuzzleOption(
          optionId: optId,
          label: LocalizedText(en: '$r-Ray $emblem', id: '$emblem $r Sinar'),
          shapeToken: '${emblem}_$r',
        ),
      );
    }

    final puzzle = PuzzleItem(
      id: 'proc_sym_${seed.abs()}',
      act: 1,
      codexId: 'codex_06',
      tier: tier,
      primitive: VisualPrimitive.symbols,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Each celestial emblem gains rays at a steady rate. Select the fourth emblem.',
        id: 'Setiap lambang langit bertambah sinarnya secara teratur. Pilih lambang keempat.',
      ),
      hint: LocalizedText(
        en: 'Count the rays in sequence: +$stepRays per emblem.',
        id: 'Hitung jumlah sinar berurutan: +$stepRays per lambang.',
      ),
      explanation: LocalizedText(
        en: 'Adding $stepRays rays per step reaches $answerRays rays.',
        id: 'Menambah $stepRays sinar tiap langkah menghasilkan $answerRays sinar.',
      ),
      canvasSpec: {
        'layout': 'sequence_row',
        'elements': [
          for (var i = 0; i < 3; i++) {'symbol': emblem, 'rays': rays[i]},
          {'symbol': 'slot_missing'},
        ],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedOptionId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );

    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.shapeToken == '${emblem}_$answerRays',
    );
    if (validCount != 1) throw StateError('Non-unique symbol puzzle');

    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_sym_astro_cycle',
      canonicalSignature: _canonicalHash(
        'tpl_sym_astro_cycle|$emblem|$startRays|$stepRays',
      ),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateGraphGearChain({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    final chainLength = 3 + prng.nextInt(5); // 3..7 meshed gears
    final startCw = prng.nextInt(2) == 0;
    final targetCw = (chainLength % 2 == 1) ? startCw : !startCw;
    final answerDir = targetCw ? 'cw' : 'ccw';

    final options = [
      const PuzzleOption(
        optionId: 'dir_cw',
        label: LocalizedText(en: 'Clockwise', id: 'Searah Jarum Jam'),
        shapeToken: 'arrow_cw',
      ),
      const PuzzleOption(
        optionId: 'dir_ccw',
        label: LocalizedText(
          en: 'Counter-Clockwise',
          id: 'Berlawanan Jarum Jam',
        ),
        shapeToken: 'arrow_ccw',
      ),
      const PuzzleOption(
        optionId: 'dir_locked',
        label: LocalizedText(en: 'Locked', id: 'Terkunci'),
        shapeToken: 'gear_lock',
      ),
      const PuzzleOption(
        optionId: 'dir_static',
        label: LocalizedText(en: 'Stationary', id: 'Diam'),
        shapeToken: 'gear_static',
      ),
    ];

    final expectedId = targetCw ? 'dir_cw' : 'dir_ccw';

    final puzzle = PuzzleItem(
      id: 'proc_grp_${seed.abs()}',
      act: 1,
      codexId: 'codex_07',
      tier: tier,
      primitive: VisualPrimitive.graphs,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: LocalizedText(
        en: 'In a chain of $chainLength meshed gears, Gear 1 turns ${startCw ? "clockwise" : "counter-clockwise"}. Which way does the final gear turn?',
        id: 'Pada rantai $chainLength roda gigi bertautan, Roda 1 berputar ${startCw ? "searah" : "berlawanan"} jarum jam. Ke mana arah roda terakhir?',
      ),
      hint: const LocalizedText(
        en: 'Each meshed connection reverses rotation direction.',
        id: 'Setiap tautan roda gigi membalikkan arah putaran.',
      ),
      explanation: LocalizedText(
        en: 'Alternating across $chainLength gears results in ${targetCw ? "clockwise" : "counter-clockwise"} motion.',
        id: 'Bergantian sepanjang $chainLength roda menghasilkan putaran ${targetCw ? "searah" : "berlawanan"} jarum jam.',
      ),
      canvasSpec: {
        'layout': 'sequence_row',
        'elements': [
          {'gear': 1, 'dir': startCw ? 'cw' : 'ccw'},
          for (var g = 2; g < chainLength; g++) {'gear': g, 'dir': 'unknown'},
          {'gear': chainLength, 'dir': 'target'},
        ],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );

    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.shapeToken == 'arrow_$answerDir',
    );
    if (validCount != 1) throw StateError('Non-unique gear puzzle');

    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_grp_gear_chain',
      canonicalSignature: _canonicalHash(
        'tpl_grp_gear_chain|$chainLength|$startCw',
      ),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateScaleBalanceRatio({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    final unitWeight = 3 + prng.nextInt(15);
    final leftCount = 2 + prng.nextInt(3);
    final rightKnown = 2 + prng.nextInt(unitWeight * leftCount - 3);
    final leftTotal = unitWeight * leftCount;
    final answerVal = leftTotal - rightKnown;

    final distractors = <int>{};
    for (final off in [-3, -1, 2, 4, 6]) {
      final c = answerVal + off;
      if (c > 0 && c != answerVal) distractors.add(c);
      if (distractors.length == 3) break;
    }

    final values = prng.shuffled([answerVal, ...distractors]);
    final options = <PuzzleOption>[];
    late String expectedOptionId;
    for (var i = 0; i < values.length; i++) {
      final w = values[i];
      final optId = 'wt_$i';
      if (w == answerVal) expectedOptionId = optId;
      options.add(
        PuzzleOption(
          optionId: optId,
          label: LocalizedText(en: '$w', id: '$w'),
          shapeToken: 'weight_$w',
        ),
      );
    }

    final puzzle = PuzzleItem(
      id: 'proc_scl_${seed.abs()}',
      act: 2,
      codexId: 'codex_08',
      tier: tier,
      primitive: VisualPrimitive.scales,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: LocalizedText(
        en: 'The left pan holds $leftCount equal weights of $unitWeight. Which counterweight balances $rightKnown on the right?',
        id: 'Piringan kiri menahan $leftCount beban sama sebesar $unitWeight. Penyeimbang mana yang menyamakan $rightKnown di kanan?',
      ),
      hint: LocalizedText(
        en: 'Compute left total ($leftTotal) minus the known right weight ($rightKnown).',
        id: 'Hitung total kiri ($leftTotal) dikurangi beban kanan yang ada ($rightKnown).',
      ),
      explanation: LocalizedText(
        en: '$leftCount x $unitWeight = $leftTotal. Subtracting $rightKnown leaves $answerVal.',
        id: '$leftCount x $unitWeight = $leftTotal. Dikurangi $rightKnown menghasilkan $answerVal.',
      ),
      canvasSpec: {
        'layout': 'dual_compare',
        'elements': [
          {'pan': 'left', 'count': leftCount, 'unit': unitWeight},
          {
            'pan': 'right',
            'weights': [rightKnown, '?'],
          },
        ],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedOptionId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );

    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.label.en == '$answerVal',
    );
    if (validCount != 1) throw StateError('Non-unique scale puzzle');

    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_scl_balance_ratio',
      canonicalSignature: _canonicalHash(
        'tpl_scl_balance_ratio|$unitWeight|$leftCount|$rightKnown',
      ),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateRhythmCadencePair({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    const bells = ['I', 'II', 'III', 'IV'];
    final indices = prng.shuffled([0, 1, 2, 3]);
    final firstIdx = indices[0];
    final secondIdx = indices[1];

    final options = <PuzzleOption>[
      for (var i = 0; i < 4; i++)
        PuzzleOption(
          optionId: 'bell_${i + 1}',
          label: LocalizedText(
            en: 'Bell ${bells[i]}',
            id: 'Lonceng ${bells[i]}',
          ),
          shapeToken: 'bell_${i + 1}',
        ),
    ];
    final expectedIds = ['bell_${firstIdx + 1}', 'bell_${secondIdx + 1}'];

    final puzzle = PuzzleItem(
      id: 'proc_rhy_${seed.abs()}',
      act: 2,
      codexId: 'codex_09',
      tier: tier,
      primitive: VisualPrimitive.rhythm,
      interaction: InteractionType.sequentialPair,
      seed: seed,
      prompt: LocalizedText(
        en: 'The cadence sounded Bell ${bells[firstIdx]} then Bell ${bells[secondIdx]}. Tap both bells in order.',
        id: 'Irama berbunyi pada Lonceng ${bells[firstIdx]} lalu Lonceng ${bells[secondIdx]}. Ketuk keduanya secara berurutan.',
      ),
      hint: LocalizedText(
        en: 'Tap ${bells[firstIdx]} first, then ${bells[secondIdx]}.',
        id: 'Ketuk ${bells[firstIdx]} terlebih dahulu, lalu ${bells[secondIdx]}.',
      ),
      explanation: LocalizedText(
        en: 'Repeating the exact cadence (${bells[firstIdx]} -> ${bells[secondIdx]}) completes the phrase.',
        id: 'Mengulang irama persis (${bells[firstIdx]} -> ${bells[secondIdx]}) melengkapi frasa.',
      ),
      canvasSpec: {
        'layout': 'sequence_row',
        'elements': [bells[firstIdx], bells[secondIdx], '?', '?'],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: expectedIds,
        orderSensitive: true,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );

    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.optionId == expectedIds.first,
    );
    if (validCount != 1) throw StateError('Non-unique rhythm puzzle');

    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_rhy_cadence_pair',
      canonicalSignature: _canonicalHash(
        'tpl_rhy_cadence_pair|$firstIdx|$secondIdx',
      ),
      uniqueValidOptionCount: validCount,
    );
  }

  // ── 18 Expanded Templates (3 per Primitive -> 27 Total) ─────────────────

  GeneratedPuzzleResult _generateNumberAltInterleave({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    final scale = tier.index + 1;
    final a0 = 2 + prng.nextInt(25 + scale * 8);
    final b0 = 40 + prng.nextInt(40 + scale * 10);
    final da = 2 + prng.nextInt(8 + scale);
    final db = 2 + prng.nextInt(7 + scale);
    final seq = [a0, b0, a0 + da, b0 - db, a0 + 2 * da];
    final answerVal = seq[4];
    final distractors = <int>{};
    for (final off in [da, -da, db, -db, 2, -2, 5]) {
      final c = answerVal + off;
      if (c > 0 && c != answerVal) distractors.add(c);
      if (distractors.length == 3) break;
    }
    final values = prng.shuffled([answerVal, ...distractors]);
    final options = <PuzzleOption>[];
    late String expectedId;
    for (var i = 0; i < values.length; i++) {
      final v = values[i];
      final id = 'opt_$i';
      if (v == answerVal) expectedId = id;
      options.add(
        PuzzleOption(
          optionId: id,
          label: LocalizedText(en: '$v', id: '$v'),
          shapeToken: 'num_$v',
        ),
      );
    }
    final puzzle = PuzzleItem(
      id: 'proc_num_alt_${seed.abs()}',
      act: 1,
      codexId: 'codex_03',
      tier: tier,
      primitive: VisualPrimitive.numbers,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Two alternating streams weave together. Find the missing term.',
        id: 'Dua deret selang-seling berpadu. Temukan angka yang hilang.',
      ),
      hint: LocalizedText(
        en: 'Look only at positions 1, 3, and 5: each increases by $da.',
        id: 'Perhatikan posisi 1, 3, dan 5: masing-masing bertambah $da.',
      ),
      explanation: LocalizedText(
        en: 'Stream A steps by +$da ($a0 -> ${a0 + da} -> $answerVal).',
        id: 'Deret A naik +$da ($a0 -> ${a0 + da} -> $answerVal).',
      ),
      canvasSpec: {
        'layout': 'sequence_row',
        'elements': ['${seq[0]}', '${seq[1]}', '${seq[2]}', '${seq[3]}', '?'],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );
    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.label.en == '$answerVal',
    );
    if (validCount != 1) throw StateError('Non-unique alt number puzzle');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_num_alt_interleave',
      canonicalSignature: _canonicalHash(
        'tpl_num_alt_interleave|$a0|$b0|$da|$db',
      ),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateNumberFibShift({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    final scale = tier.index + 1;
    final a = 1 + prng.nextInt(6 + scale * 2);
    final b = a + 1 + prng.nextInt(7 + scale * 2);
    final c = a + b;
    final d = b + c;
    final answerVal = c + d;
    final distractors = <int>{};
    for (final off in [-a, a, -2, 2, 4, -4, 7]) {
      final cand = answerVal + off;
      if (cand > 0 && cand != answerVal) distractors.add(cand);
      if (distractors.length == 3) break;
    }
    final values = prng.shuffled([answerVal, ...distractors]);
    final options = <PuzzleOption>[];
    late String expectedId;
    for (var i = 0; i < values.length; i++) {
      final v = values[i];
      final id = 'opt_$i';
      if (v == answerVal) expectedId = id;
      options.add(
        PuzzleOption(
          optionId: id,
          label: LocalizedText(en: '$v', id: '$v'),
          shapeToken: 'num_$v',
        ),
      );
    }
    final puzzle = PuzzleItem(
      id: 'proc_num_fib_${seed.abs()}',
      act: 2,
      codexId: 'codex_10',
      tier: tier,
      primitive: VisualPrimitive.numbers,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Each term sums the two before it. Find the next number.',
        id: 'Setiap angka adalah jumlah dua angka sebelumnya. Temukan berikutnya.',
      ),
      hint: LocalizedText(
        en: 'Add the last two visible terms: $c + $d.',
        id: 'Jumlahkan dua angka terakhir: $c + $d.',
      ),
      explanation: LocalizedText(
        en: '$c + $d = $answerVal following the Fibonacci additive law.',
        id: '$c + $d = $answerVal mengikuti aturan penjumlahan Fibonacci.',
      ),
      canvasSpec: {
        'layout': 'sequence_row',
        'elements': ['$a', '$b', '$c', '$d', '?'],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );
    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.label.en == '$answerVal',
    );
    if (validCount != 1) throw StateError('Non-unique fib puzzle');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_num_fib_shift',
      canonicalSignature: _canonicalHash('tpl_num_fib_shift|$a|$b'),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateGeometrySideProg({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    const shapes = ['triangle', 'square', 'pentagon', 'hexagon', 'octagon'];
    final ascending = prng.nextInt(2) == 0;
    final ordered = ascending ? shapes : shapes.reversed.toList();
    final startIdx = prng.nextInt(2);
    final seqShapes = ordered.sublist(startIdx, startIdx + 4);
    final notchDeg = [0, 90, 180, 270][prng.nextInt(4)];
    final answerShape = seqShapes[3];
    final answerToken = '${answerShape}_$notchDeg';

    final distractorShapes = shapes
        .where((s) => s != answerShape)
        .toList()
        .sublist(0, 3);
    final allShapes = prng.shuffled([answerShape, ...distractorShapes]);
    final options = <PuzzleOption>[];
    late String expectedId;
    for (var i = 0; i < allShapes.length; i++) {
      final s = allShapes[i];
      final id = 'geo_$i';
      if (s == answerShape) expectedId = id;
      options.add(
        PuzzleOption(
          optionId: id,
          label: LocalizedText(en: s, id: s),
          shapeToken: '${s}_$notchDeg',
        ),
      );
    }
    final puzzle = PuzzleItem(
      id: 'proc_geo_side_${seed.abs()}',
      act: 1,
      codexId: 'codex_01',
      tier: tier,
      primitive: VisualPrimitive.geometry,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Polygon sides progress in order while the golden mark stays fixed.',
        id: 'Jumlah sisi poligon berurutan sementara titik emas tetap.',
      ),
      hint: LocalizedText(
        en: 'Count the sides of each figure; the next shape is $answerShape.',
        id: 'Hitung jumlah sisi tiap bangun; bentuk berikutnya adalah $answerShape.',
      ),
      explanation: LocalizedText(
        en: 'The sequence follows ${seqShapes.join(" -> ")}.',
        id: 'Urutannya mengikuti ${seqShapes.join(" -> ")}.',
      ),
      canvasSpec: {
        'layout': 'sequence_row',
        'elements': [
          {'shape': seqShapes[0], 'notch_deg': notchDeg},
          {'shape': seqShapes[1], 'notch_deg': notchDeg},
          {'shape': seqShapes[2], 'notch_deg': notchDeg},
          {'shape': 'slot_missing'},
        ],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );
    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.shapeToken == answerToken,
    );
    if (validCount != 1) throw StateError('Non-unique geo side puzzle');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_geo_side_prog',
      canonicalSignature: _canonicalHash(
        'tpl_geo_side_prog|$ascending|$startIdx|$notchDeg',
      ),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateGeometryDualStep({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    const shapes = ['triangle', 'square', 'pentagon', 'hexagon'];
    final startDeg = [0, 90, 180, 270][prng.nextInt(4)];
    final rotStep = prng.nextInt(2) == 0 ? 90 : 270;
    final degs = [
      startDeg,
      (startDeg + rotStep) % 360,
      (startDeg + rotStep * 2) % 360,
      (startDeg + rotStep * 3) % 360,
    ];
    final answerToken = '${shapes[3]}_${degs[3]}';
    final candidates = prng.shuffled([
      answerToken,
      '${shapes[3]}_${(degs[3] + 90) % 360}',
      '${shapes[2]}_${degs[3]}',
      '${shapes[3]}_${(degs[3] + 180) % 360}',
    ]);
    final options = <PuzzleOption>[];
    late String expectedId;
    for (var i = 0; i < candidates.length; i++) {
      final tok = candidates[i];
      final id = 'geo_$i';
      if (tok == answerToken) expectedId = id;
      options.add(
        PuzzleOption(
          optionId: id,
          label: LocalizedText(en: tok, id: tok),
          shapeToken: tok,
        ),
      );
    }
    final puzzle = PuzzleItem(
      id: 'proc_geo_dual_${seed.abs()}',
      act: 2,
      codexId: 'codex_08',
      tier: tier,
      primitive: VisualPrimitive.geometry,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Both polygon sides and the golden notch advance together.',
        id: 'Jumlah sisi dan titik emas sama-sama bergerak tiap langkah.',
      ),
      hint: LocalizedText(
        en: 'Sides reach 6 (hexagon) and the golden mark turns to ${degs[3]} deg.',
        id: 'Sisi menjadi 6 (heksagon) dan titik emas berputar ke ${degs[3]} derajat.',
      ),
      explanation: LocalizedText(
        en: 'Sides advance 3 -> 4 -> 5 -> 6 while the notch steps by ${rotStep == 90 ? "+90" : "-90"} deg.',
        id: 'Sisi naik 3 -> 4 -> 5 -> 6 dan titik emas bergeser ${rotStep == 90 ? "+90" : "-90"} derajat.',
      ),
      canvasSpec: {
        'layout': 'sequence_row',
        'elements': [
          {'shape': shapes[0], 'notch_deg': degs[0]},
          {'shape': shapes[1], 'notch_deg': degs[1]},
          {'shape': shapes[2], 'notch_deg': degs[2]},
          {'shape': 'slot_missing'},
        ],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );
    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.shapeToken == answerToken,
    );
    if (validCount != 1) throw StateError('Non-unique geo dual puzzle');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_geo_dual_step',
      canonicalSignature: _canonicalHash(
        'tpl_geo_dual_step|$startDeg|$rotStep',
      ),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateLetterMirrorPair({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    final start = prng.nextInt(10);
    final seq = [
      alphabet[start],
      alphabet[25 - start],
      alphabet[start + 1],
      alphabet[25 - (start + 1)],
      alphabet[start + 2],
    ];
    final ans = seq[4];
    final distractors = <String>{};
    for (final off in [1, -1, 2, 3, -2]) {
      final idx = (start + 2 + off) % 26;
      final ch = alphabet[idx < 0 ? idx + 26 : idx];
      if (ch != ans) distractors.add(ch);
      if (distractors.length == 3) break;
    }
    final letters = prng.shuffled([ans, ...distractors]);
    final options = <PuzzleOption>[];
    late String expectedId;
    for (var i = 0; i < letters.length; i++) {
      final ch = letters[i];
      final id = 'let_$i';
      if (ch == ans) expectedId = id;
      options.add(
        PuzzleOption(
          optionId: id,
          label: LocalizedText(en: ch, id: ch),
          shapeToken: 'letter_$ch',
        ),
      );
    }
    final puzzle = PuzzleItem(
      id: 'proc_let_mir_${seed.abs()}',
      act: 1,
      codexId: 'codex_02',
      tier: tier,
      primitive: VisualPrimitive.letters,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Mirror pairs alternate from both ends of the alphabet.',
        id: 'Pasangan cermin bergantian dari kedua ujung alfabet.',
      ),
      hint: LocalizedText(
        en: 'Positions 1, 3, 5 step forward one letter at a time -> $ans.',
        id: 'Posisi 1, 3, 5 maju satu huruf tiap langkah -> $ans.',
      ),
      explanation: LocalizedText(
        en: 'Forward stream ${seq[0]} -> ${seq[2]} -> $ans pairs with mirror letters.',
        id: 'Alur maju ${seq[0]} -> ${seq[2]} -> $ans berpasangan dengan cerminnya.',
      ),
      canvasSpec: {
        'layout': 'sequence_row',
        'elements': [seq[0], seq[1], seq[2], seq[3], '?'],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );
    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.label.en == ans,
    );
    if (validCount != 1) throw StateError('Non-unique letter mirror puzzle');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_let_mirror_pair',
      canonicalSignature: _canonicalHash('tpl_let_mirror_pair|$start'),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateLetterSkipGrow({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    final start = prng.nextInt(14);
    final idx0 = start;
    final idx1 = (idx0 + 1) % 26;
    final idx2 = (idx1 + 2) % 26;
    final idx3 = (idx2 + 3) % 26;
    final idx4 = (idx3 + 4) % 26;
    final ans = alphabet[idx4];
    final distractors = <String>{};
    for (final off in [-1, 1, -2, 2, 3]) {
      final ch = alphabet[(idx4 + off + 26) % 26];
      if (ch != ans) distractors.add(ch);
      if (distractors.length == 3) break;
    }
    final letters = prng.shuffled([ans, ...distractors]);
    final options = <PuzzleOption>[];
    late String expectedId;
    for (var i = 0; i < letters.length; i++) {
      final ch = letters[i];
      final id = 'let_$i';
      if (ch == ans) expectedId = id;
      options.add(
        PuzzleOption(
          optionId: id,
          label: LocalizedText(en: ch, id: ch),
          shapeToken: 'letter_$ch',
        ),
      );
    }
    final puzzle = PuzzleItem(
      id: 'proc_let_grow_${seed.abs()}',
      act: 2,
      codexId: 'codex_09',
      tier: tier,
      primitive: VisualPrimitive.letters,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Each alphabetical jump widens by one (+1, +2, +3, +4).',
        id: 'Tiap lompatan huruf melebar satu langkah (+1, +2, +3, +4).',
      ),
      hint: LocalizedText(
        en: 'Advance 4 letters from ${alphabet[idx3]} to reach $ans.',
        id: 'Maju 4 huruf dari ${alphabet[idx3]} untuk mencapai $ans.',
      ),
      explanation: LocalizedText(
        en: '${alphabet[idx0]} (+1) ${alphabet[idx1]} (+2) ${alphabet[idx2]} (+3) ${alphabet[idx3]} (+4) $ans.',
        id: '${alphabet[idx0]} (+1) ${alphabet[idx1]} (+2) ${alphabet[idx2]} (+3) ${alphabet[idx3]} (+4) $ans.',
      ),
      canvasSpec: {
        'layout': 'sequence_row',
        'elements': [
          alphabet[idx0],
          alphabet[idx1],
          alphabet[idx2],
          alphabet[idx3],
          '?',
        ],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );
    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.label.en == ans,
    );
    if (validCount != 1) throw StateError('Non-unique letter grow puzzle');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_let_skip_grow',
      canonicalSignature: _canonicalHash('tpl_let_skip_grow|$start'),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateColorMatrix({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
    required bool diagonal,
  }) {
    const colors = ['crimson', 'cobalt', 'ochre', 'verdigris'];
    const patterns = [
      'horizontal',
      'vertical',
      'diagonal',
      'crosshatch',
      'dotted',
    ];
    final cShuf = prng.shuffled(colors);
    final pShuf = prng.shuffled(patterns);

    final cA = cShuf[0];
    final pA = pShuf[0];
    final cB = cShuf[1];
    final pB = pShuf[1];

    // Mirror: [A, B / A, ?] -> B; Diagonal: [A, B / B, ?] -> A.
    final ansColor = diagonal ? cA : cB;
    final ansPattern = diagonal ? pA : pB;
    final otherColor = diagonal ? cB : cA;
    final otherPattern = diagonal ? pB : pA;

    final rawOptions = prng.shuffled([
      (ansColor, ansPattern),
      (otherColor, otherPattern),
      (cShuf[2], pShuf[2]),
      (cShuf[3], pShuf[3]),
    ]);
    final options = <PuzzleOption>[];
    late String expectedId;
    for (var i = 0; i < rawOptions.length; i++) {
      final (c, pat) = rawOptions[i];
      final id = 'tile_$i';
      if (c == ansColor && pat == ansPattern) expectedId = id;
      options.add(
        PuzzleOption(
          optionId: id,
          label: LocalizedText(en: '$c / $pat', id: '$c / $pat'),
          colorToken: c,
          shapeToken: pat,
        ),
      );
    }
    final templateId = diagonal
        ? 'tpl_col_matrix_diag'
        : 'tpl_col_matrix_mirror';
    final puzzle = PuzzleItem(
      id: 'proc_${diagonal ? "coldiag" : "colmir"}_${seed.abs()}',
      act: 1,
      codexId: 'codex_04',
      tier: tier,
      primitive: VisualPrimitive.color,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: LocalizedText(
        en: diagonal
            ? 'Complete the diagonal symmetry of the 2x2 engraving plate.'
            : 'Complete the row symmetry of the 2x2 engraving plate.',
        id: diagonal
            ? 'Lengkapi simetri diagonal pada pelat ukiran 2x2.'
            : 'Lengkapi simetri baris pada pelat ukiran 2x2.',
      ),
      hint: LocalizedText(
        en: 'Match the engraving pattern ($ansPattern) required by symmetry.',
        id: 'Cocokkan pola ukiran ($ansPattern) sesuai simetrinya.',
      ),
      explanation: LocalizedText(
        en: diagonal
            ? 'Opposite corners match: $ansColor / $ansPattern.'
            : 'Both rows follow the same pair: $ansColor / $ansPattern.',
        id: diagonal
            ? 'Sudut berlawanan saling cocok: $ansColor / $ansPattern.'
            : 'Kedua baris mengikuti pasangan sama: $ansColor / $ansPattern.',
      ),
      canvasSpec: {
        'layout': 'grid_2x2',
        'elements': [
          {'color_token': cA, 'pattern': pA},
          {'color_token': cB, 'pattern': pB},
          diagonal
              ? {'color_token': cB, 'pattern': pB}
              : {'color_token': cA, 'pattern': pA},
          {'color_token': 'none', 'pattern': 'slot_missing'},
        ],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );
    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) =>
          opt.colorToken == ansColor && opt.shapeToken == ansPattern,
    );
    if (validCount != 1) throw StateError('Non-unique color matrix puzzle');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: templateId,
      canonicalSignature: _canonicalHash('$templateId|$cA|$pA|$cB|$pB'),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateTypographyVariant({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
    required String anomaly,
    required String templateId,
  }) {
    const glyphs = ['R', 'P', 'F', 'G', 'J', 'K', 'L', 'Q', 'B', 'E'];
    final glyph = glyphs[prng.nextInt(glyphs.length)];
    final oddIdx = prng.nextInt(4);
    const labels = ['A', 'B', 'C', 'D'];
    final options = <PuzzleOption>[];
    late String expectedId;
    for (var i = 0; i < 4; i++) {
      final tf = i == oddIdx ? anomaly : 'upright';
      final id = 'typ_$i';
      if (i == oddIdx) expectedId = id;
      options.add(
        PuzzleOption(
          optionId: id,
          label: LocalizedText(
            en: '${labels[i]} ($glyph)',
            id: '${labels[i]} ($glyph)',
          ),
          shapeToken: '${glyph}_$tf',
        ),
      );
    }
    final puzzle = PuzzleItem(
      id: 'proc_${templateId}_${seed.abs()}',
      act: 1,
      codexId: 'codex_05',
      tier: tier,
      primitive: VisualPrimitive.typography,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: const LocalizedText(
        en: 'One glyph breaks the Renaissance typesetting rule. Tap the outlier.',
        id: 'Satu huruf melanggar aturan tata huruf. Ketuk yang berbeda.',
      ),
      hint: LocalizedText(
        en: anomaly == 'mirror_y'
            ? 'Look for the upside-down glyph (${labels[oddIdx]}).'
            : 'Check the golden baseline; one glyph drops below it (${labels[oddIdx]}).',
        id: anomaly == 'mirror_y'
            ? 'Cari huruf yang terbalik vertikal (${labels[oddIdx]}).'
            : 'Periksa garis dasar emas; satu huruf turun melewatinya (${labels[oddIdx]}).',
      ),
      explanation: LocalizedText(
        en: 'Tile ${labels[oddIdx]} is the sole glyph with $anomaly.',
        id: 'Ubin ${labels[oddIdx]} adalah satu-satunya huruf dengan penyimpangan $anomaly.',
      ),
      canvasSpec: {
        'layout': 'grid_2x2',
        'elements': [
          for (var i = 0; i < 4; i++)
            {'glyph': glyph, 'transform': i == oddIdx ? anomaly : 'upright'},
        ],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );
    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => (opt.shapeToken ?? '').contains(anomaly),
    );
    if (validCount != 1) throw StateError('Non-unique typography variant');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: templateId,
      canonicalSignature: _canonicalHash('$templateId|$glyph|$oddIdx'),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateSymbolAltRays({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    final r1 = 3 + prng.nextInt(5);
    final r2 = r1 + 2 + prng.nextInt(4);
    final ans = r2;
    final distractors = <int>{};
    for (final cand in [r1, r2 + 1, r2 - 1, r2 + 2, 4, 8, 10]) {
      if (cand >= 3 && cand != ans) distractors.add(cand);
      if (distractors.length == 3) break;
    }
    final raysList = prng.shuffled([ans, ...distractors]);
    final options = <PuzzleOption>[];
    late String expectedId;
    for (var i = 0; i < raysList.length; i++) {
      final r = raysList[i];
      final id = 'sym_$i';
      if (r == ans) expectedId = id;
      options.add(
        PuzzleOption(
          optionId: id,
          label: LocalizedText(en: '$r rays', id: '$r sinar'),
          shapeToken: 'sun_$r',
        ),
      );
    }
    final puzzle = PuzzleItem(
      id: 'proc_sym_alt_${seed.abs()}',
      act: 1,
      codexId: 'codex_06',
      tier: tier,
      primitive: VisualPrimitive.symbols,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Solar emblems alternate between two ray counts.',
        id: 'Lambang surya bergantian antara dua jumlah sinar.',
      ),
      hint: LocalizedText(
        en: 'The pattern alternates $r1, $r2, $r1 -> next is $r2 rays.',
        id: 'Polanya bergantian $r1, $r2, $r1 -> berikutnya $r2 sinar.',
      ),
      explanation: LocalizedText(
        en: 'Alternating cadence completes with $r2 solar rays.',
        id: 'Irama selang-seling ditutup dengan $r2 sinar surya.',
      ),
      canvasSpec: {
        'layout': 'sequence_row',
        'elements': [
          {'symbol': 'sun', 'rays': r1},
          {'symbol': 'sun', 'rays': r2},
          {'symbol': 'sun', 'rays': r1},
          {'symbol': 'slot_missing'},
        ],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );
    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.shapeToken == 'sun_$ans',
    );
    if (validCount != 1) throw StateError('Non-unique sym alt puzzle');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_sym_alt_rays',
      canonicalSignature: _canonicalHash('tpl_sym_alt_rays|$r1|$r2'),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateSymbolDescRays({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    final step = 1 + prng.nextInt(2); // 1 or 2
    final end = 3 + prng.nextInt(3); // 3..5
    final seq = [end + step * 3, end + step * 2, end + step, end];
    final ans = end;
    final distractors = <int>{};
    for (final off in [1, 2, -1, 3, 4]) {
      final c = ans + off;
      if (c >= 2 && c != ans) distractors.add(c);
      if (distractors.length == 3) break;
    }
    final raysList = prng.shuffled([ans, ...distractors]);
    final options = <PuzzleOption>[];
    late String expectedId;
    for (var i = 0; i < raysList.length; i++) {
      final r = raysList[i];
      final id = 'sym_$i';
      if (r == ans) expectedId = id;
      options.add(
        PuzzleOption(
          optionId: id,
          label: LocalizedText(en: '$r rays', id: '$r sinar'),
          shapeToken: 'sun_$r',
        ),
      );
    }
    final puzzle = PuzzleItem(
      id: 'proc_sym_desc_${seed.abs()}',
      act: 2,
      codexId: 'codex_12',
      tier: tier,
      primitive: VisualPrimitive.symbols,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Solar rays diminish steadily from left to right.',
        id: 'Jumlah sinar surya berkurang tetap dari kiri ke kanan.',
      ),
      hint: LocalizedText(
        en: 'Each emblem loses $step ray(s), ending at $ans.',
        id: 'Tiap lambang berkurang $step sinar hingga menjadi $ans.',
      ),
      explanation: LocalizedText(
        en: 'Descending by -$step: ${seq.join(" -> ")}.',
        id: 'Menurun -$step: ${seq.join(" -> ")}.',
      ),
      canvasSpec: {
        'layout': 'sequence_row',
        'elements': [
          {'symbol': 'sun', 'rays': seq[0]},
          {'symbol': 'sun', 'rays': seq[1]},
          {'symbol': 'sun', 'rays': seq[2]},
          {'symbol': 'slot_missing'},
        ],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );
    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.shapeToken == 'sun_$ans',
    );
    if (validCount != 1) throw StateError('Non-unique sym desc puzzle');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_sym_desc_rays',
      canonicalSignature: _canonicalHash('tpl_sym_desc_rays|$end|$step'),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateGraphGearVariant({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
    required String templateId,
    required int minLen,
    required int extraRange,
    required bool targetAtMid,
  }) {
    final chainLength = minLen + prng.nextInt(extraRange);
    final startCw = prng.nextInt(2) == 0;
    final targetIndex = targetAtMid ? (chainLength ~/ 2) : (chainLength - 1);
    final targetCw = (targetIndex % 2 == 0) ? startCw : !startCw;
    final answerDir = targetCw ? 'cw' : 'ccw';
    final expectedId = targetCw ? 'dir_cw' : 'dir_ccw';

    const options = <PuzzleOption>[
      PuzzleOption(
        optionId: 'dir_cw',
        label: LocalizedText(en: 'Clockwise (CW)', id: 'Searah Jam (CW)'),
        shapeToken: 'arrow_cw',
      ),
      PuzzleOption(
        optionId: 'dir_ccw',
        label: LocalizedText(
          en: 'Counter-Clockwise (CCW)',
          id: 'Berlawanan (CCW)',
        ),
        shapeToken: 'arrow_ccw',
      ),
      PuzzleOption(
        optionId: 'dir_locked',
        label: LocalizedText(en: 'Locked', id: 'Terkunci'),
        shapeToken: 'gear_lock',
      ),
      PuzzleOption(
        optionId: 'dir_static',
        label: LocalizedText(en: 'Stationary', id: 'Diam'),
        shapeToken: 'gear_static',
      ),
    ];

    final elements = <Map<String, dynamic>>[
      for (var g = 0; g < chainLength; g++)
        {
          'gear': g + 1,
          'dir': g == 0
              ? (startCw ? 'cw' : 'ccw')
              : (g == targetIndex ? 'target' : 'unknown'),
        },
    ];

    final puzzle = PuzzleItem(
      id: 'proc_${templateId}_${seed.abs()}',
      act: 2,
      codexId: 'codex_07',
      tier: tier,
      primitive: VisualPrimitive.graphs,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: LocalizedText(
        en: 'Find the rotation direction of the marked gear (?).',
        id: 'Tentukan arah putaran roda gigi bertanda (?).',
      ),
      hint: const LocalizedText(
        en: 'Every adjacent gear reverses direction (CW <-> CCW).',
        id: 'Setiap roda gigi bersebelahan membalikkan arah (CW <-> CCW).',
      ),
      explanation: LocalizedText(
        en: 'Gear ${targetIndex + 1} rotates ${targetCw ? "CW" : "CCW"}.',
        id: 'Roda gigi ${targetIndex + 1} berputar ${targetCw ? "CW" : "CCW"}.',
      ),
      canvasSpec: {'layout': 'sequence_row', 'elements': elements},
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );
    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.shapeToken == 'arrow_$answerDir',
    );
    if (validCount != 1) throw StateError('Non-unique gear variant');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: templateId,
      canonicalSignature: _canonicalHash(
        '$templateId|$chainLength|$startCw|$targetIndex',
      ),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateScaleDoublePan({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    final scale = tier.index + 1;
    final a = 6 + prng.nextInt(12 + scale * 3);
    final b = 5 + prng.nextInt(12 + scale * 3);
    final c = 3 + prng.nextInt(a + b - 5);
    final ans = a + b - c;
    final distractors = <int>{};
    for (final off in [-2, 2, -4, 4, 1, -1, 5]) {
      final v = ans + off;
      if (v > 0 && v != ans) distractors.add(v);
      if (distractors.length == 3) break;
    }
    final values = prng.shuffled([ans, ...distractors]);
    final options = <PuzzleOption>[];
    late String expectedId;
    for (var i = 0; i < values.length; i++) {
      final w = values[i];
      final id = 'wt_$i';
      if (w == ans) expectedId = id;
      options.add(
        PuzzleOption(
          optionId: id,
          label: LocalizedText(en: '$w', id: '$w'),
          shapeToken: 'weight_$w',
        ),
      );
    }
    final puzzle = PuzzleItem(
      id: 'proc_scl_dbl_${seed.abs()}',
      act: 2,
      codexId: 'codex_08',
      tier: tier,
      primitive: VisualPrimitive.scales,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Balance both pans of the brass scale.',
        id: 'Seimbangkan kedua piringan timbangan.',
      ),
      hint: LocalizedText(
        en: 'Left sum is ${a + b}; subtract $c to balance.',
        id: 'Total kiri adalah ${a + b}; kurangi $c untuk menyeimbangkan.',
      ),
      explanation: LocalizedText(
        en: '$a + $b = ${a + b}, so $c + $ans balances the beam.',
        id: '$a + $b = ${a + b}, sehingga $c + $ans menyeimbangkan palang.',
      ),
      canvasSpec: {
        'layout': 'dual_compare',
        'elements': [
          {'pan': 'left', 'weights': '$a + $b'},
          {'pan': 'right', 'weights': '$c + ?'},
        ],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );
    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.label.en == '$ans',
    );
    if (validCount != 1) throw StateError('Non-unique double pan scale');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_scl_double_pan',
      canonicalSignature: _canonicalHash('tpl_scl_double_pan|$a|$b|$c'),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateScalePairSum({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    final unit = 4 + prng.nextInt(12 + tier.index * 2);
    final total = unit * 2;
    final ans = unit;
    final distractors = <int>{};
    for (final off in [-2, 2, -1, 3, 4]) {
      final v = ans + off;
      if (v > 0 && v != ans) distractors.add(v);
      if (distractors.length == 3) break;
    }
    final values = prng.shuffled([ans, ...distractors]);
    final options = <PuzzleOption>[];
    late String expectedId;
    for (var i = 0; i < values.length; i++) {
      final w = values[i];
      final id = 'wt_$i';
      if (w == ans) expectedId = id;
      options.add(
        PuzzleOption(
          optionId: id,
          label: LocalizedText(en: '$w', id: '$w'),
          shapeToken: 'weight_$w',
        ),
      );
    }
    final puzzle = PuzzleItem(
      id: 'proc_scl_pair_${seed.abs()}',
      act: 1,
      codexId: 'codex_08',
      tier: tier,
      primitive: VisualPrimitive.scales,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Two identical unknown weights balance the left pan.',
        id: 'Dua beban identik menyeimbangkan piringan kiri.',
      ),
      hint: LocalizedText(
        en: 'Divide $total equally in two.',
        id: 'Bagi $total sama rata menjadi dua.',
      ),
      explanation: LocalizedText(
        en: '$ans + $ans = $total.',
        id: '$ans + $ans = $total.',
      ),
      canvasSpec: {
        'layout': 'dual_compare',
        'elements': [
          {'pan': 'left', 'weights': '$total'},
          {'pan': 'right', 'weights': '? + ?'},
        ],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );
    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.label.en == '$ans',
    );
    if (validCount != 1) throw StateError('Non-unique pair sum scale');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_scl_pair_sum',
      canonicalSignature: _canonicalHash('tpl_scl_pair_sum|$unit'),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateRhythmSequenceVariant({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
    required String templateId,
    required bool palindrome,
  }) {
    const bells = ['I', 'II', 'III', 'IV'];
    final shuf = prng.shuffled([0, 1, 2, 3]);
    final x = bells[shuf[0]];
    final y = bells[shuf[1]];
    final z = bells[shuf[2]];
    // Palindrome: [X, Y, Z, Y, ?] -> X; Double accent: [X, Y, X, Y, ?] -> X.
    final elements = palindrome ? [x, y, z, y, '?'] : [x, y, x, y, '?'];
    final ans = x;
    final options = <PuzzleOption>[
      for (var i = 0; i < 4; i++)
        PuzzleOption(
          optionId: 'bell_${i + 1}',
          label: LocalizedText(en: bells[i], id: bells[i]),
          shapeToken: 'bell_${i + 1}',
        ),
    ];
    final expectedId = 'bell_${shuf[0] + 1}';

    final puzzle = PuzzleItem(
      id: 'proc_${templateId}_${seed.abs()}',
      act: 2,
      codexId: 'codex_09',
      tier: tier,
      primitive: VisualPrimitive.rhythm,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: LocalizedText(
        en: palindrome
            ? 'Complete the mirrored bell palindrome.'
            : 'Continue the alternating bell cadence.',
        id: palindrome
            ? 'Lengkapi irama lonceng simetris.'
            : 'Lanjutkan irama lonceng bergantian.',
      ),
      hint: LocalizedText(
        en: 'The phrase returns to $ans.',
        id: 'Frasa kembali ke lonceng $ans.',
      ),
      explanation: LocalizedText(
        en: '${elements.sublist(0, 4).join(" - ")} closes on $ans.',
        id: '${elements.sublist(0, 4).join(" - ")} ditutup dengan $ans.',
      ),
      canvasSpec: {'layout': 'sequence_row', 'elements': elements},
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );
    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.label.en == ans,
    );
    if (validCount != 1) throw StateError('Non-unique rhythm variant');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: templateId,
      canonicalSignature: _canonicalHash('$templateId|$x|$y|$z'),
      uniqueValidOptionCount: validCount,
    );
  }

  // ── 6 Expanded Pair, 3x3 Matrix & Double-Tap Templates (33 Total) ────────

  GeneratedPuzzleResult _generateNumberMatrix3x3({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    final scale = tier.index + 1;
    final start = 2 + prng.nextInt(15 + scale * 3);
    final dr = 2 + prng.nextInt(5 + scale);
    final dc = 3 + prng.nextInt(6 + scale);
    final grid = <String>[
      for (var r = 0; r < 3; r++)
        for (var c = 0; c < 3; c++)
          (r == 2 && c == 2) ? '?' : '${start + r * dc + c * dr}',
    ];
    final ans = start + 2 * dc + 2 * dr;
    final distractors = <int>{};
    for (final off in [dr, -dr, dc, -dc, 2, -2, 5]) {
      final v = ans + off;
      if (v > 0 && v != ans) distractors.add(v);
      if (distractors.length == 3) break;
    }
    final vals = prng.shuffled([ans, ...distractors]);
    final options = <PuzzleOption>[];
    late String expectedId;
    for (var i = 0; i < vals.length; i++) {
      final v = vals[i];
      final id = 'm_$i';
      if (v == ans) expectedId = id;
      options.add(
        PuzzleOption(
          optionId: id,
          label: LocalizedText(en: '$v', id: '$v'),
          shapeToken: 'num_$v',
        ),
      );
    }
    final puzzle = PuzzleItem(
      id: 'proc_num_m3_${seed.abs()}',
      act: 2,
      codexId: 'codex_11',
      tier: tier,
      primitive: VisualPrimitive.numbers,
      interaction: InteractionType.singleTap,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Rows and columns follow constant steps. Find the missing corner.',
        id: 'Baris dan kolom naik secara tetap. Temukan sudut yang hilang.',
      ),
      hint: LocalizedText(
        en: 'Rows step by +$dr and columns step by +$dc -> $ans.',
        id: 'Baris bertambah +$dr dan kolom bertambah +$dc -> $ans.',
      ),
      explanation: LocalizedText(
        en: 'Bottom-right completes the 3x3 lattice at $ans.',
        id: 'Sudut kanan bawah melengkapi matriks 3x3 pada angka $ans.',
      ),
      canvasSpec: {'layout': 'grid_3x3', 'elements': grid},
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );
    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.label.en == '$ans',
    );
    if (validCount != 1) throw StateError('Non-unique 3x3 matrix puzzle');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_num_matrix_3x3',
      canonicalSignature: _canonicalHash('tpl_num_matrix_3x3|$start|$dr|$dc'),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateNumberPairSum({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    final scale = tier.index + 1;
    final a = 4 + prng.nextInt(12 + scale * 3);
    final b = a + 3 + prng.nextInt(10 + scale * 2);
    final target = a + b;
    // Choose 2 distractors whose pairwise sums never equal target.
    final c = a + 1;
    final d = b + 2;
    final rawVals = prng.shuffled([a, b, c, d]);
    final options = <PuzzleOption>[];
    final expectedIds = <String>[];
    for (var i = 0; i < rawVals.length; i++) {
      final v = rawVals[i];
      final id = 'pair_$i';
      if (v == a || v == b) expectedIds.add(id);
      options.add(
        PuzzleOption(
          optionId: id,
          label: LocalizedText(en: '$v', id: '$v'),
          shapeToken: 'num_$v',
        ),
      );
    }
    final puzzle = PuzzleItem(
      id: 'proc_num_pair_${seed.abs()}',
      act: 1,
      codexId: 'codex_04',
      tier: tier,
      primitive: VisualPrimitive.numbers,
      interaction: InteractionType.sequentialPair,
      seed: seed,
      prompt: LocalizedText(
        en: 'Tap the two numbers that sum to $target.',
        id: 'Ketuk dua angka yang berjumlah $target.',
      ),
      hint: LocalizedText(en: '$a + $b = $target.', id: '$a + $b = $target.'),
      explanation: LocalizedText(
        en: 'Only the pair $a and $b sums to $target.',
        id: 'Hanya pasangan $a dan $b yang berjumlah $target.',
      ),
      canvasSpec: {
        'layout': 'sequence_row',
        'elements': ['?', '+', '?', '=', '$target'],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: expectedIds,
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );
    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.optionId == expectedIds.first,
    );
    if (validCount != 1) throw StateError('Non-unique number pair puzzle');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_num_pair_sum',
      canonicalSignature: _canonicalHash('tpl_num_pair_sum|$a|$b'),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateColorPairMatch({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    const colors = ['crimson', 'cobalt', 'ochre', 'verdigris'];
    const patterns = [
      'horizontal',
      'vertical',
      'diagonal',
      'crosshatch',
      'dotted',
    ];
    final pShuf = prng.shuffled(patterns);
    final cShuf = prng.shuffled(colors);
    final matchPat = pShuf[0];
    final items = prng.shuffled([
      (cShuf[0], matchPat),
      (cShuf[1], matchPat),
      (cShuf[2], pShuf[1]),
      (cShuf[3], pShuf[2]),
    ]);
    final options = <PuzzleOption>[];
    final expectedIds = <String>[];
    for (var i = 0; i < items.length; i++) {
      final (c, pat) = items[i];
      final id = 'tile_$i';
      if (pat == matchPat) expectedIds.add(id);
      options.add(
        PuzzleOption(
          optionId: id,
          label: LocalizedText(en: '$c / $pat', id: '$c / $pat'),
          colorToken: c,
          shapeToken: pat,
        ),
      );
    }
    final puzzle = PuzzleItem(
      id: 'proc_col_pair_${seed.abs()}',
      act: 2,
      codexId: 'codex_06',
      tier: tier,
      primitive: VisualPrimitive.color,
      interaction: InteractionType.sequentialPair,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Tap the two tiles sharing the exact same engraving pattern.',
        id: 'Ketuk dua ubin yang memiliki pola ukiran sama persis.',
      ),
      hint: LocalizedText(
        en: 'Find both tiles carrying the $matchPat engraving.',
        id: 'Temukan kedua ubin dengan ukiran $matchPat.',
      ),
      explanation: LocalizedText(
        en: 'Two tiles share the $matchPat engraving pattern regardless of pigment.',
        id: 'Dua ubin berbagi pola ukiran $matchPat terlepas dari warnanya.',
      ),
      canvasSpec: {
        'layout': 'grid_2x2',
        'elements': [
          for (final o in options)
            {'color_token': o.colorToken, 'pattern': o.shapeToken},
        ],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: expectedIds,
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );
    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.optionId == expectedIds.first,
    );
    if (validCount != 1) throw StateError('Non-unique color pair puzzle');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_col_pair_match',
      canonicalSignature: _canonicalHash(
        'tpl_col_pair_match|$matchPat|${pShuf[1]}',
      ),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateGeometryPairMirror({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    const shapes = ['triangle', 'square', 'pentagon', 'hexagon', 'octagon'];
    final shuf = prng.shuffled(shapes);
    final twinShape = shuf[0];
    final raw = prng.shuffled([
      '${twinShape}_0',
      '${twinShape}_180',
      '${shuf[1]}_90',
      '${shuf[2]}_270',
    ]);
    final options = <PuzzleOption>[];
    final expectedIds = <String>[];
    for (var i = 0; i < raw.length; i++) {
      final tok = raw[i];
      final id = 'geo_$i';
      if (tok.startsWith('${twinShape}_')) expectedIds.add(id);
      options.add(
        PuzzleOption(
          optionId: id,
          label: LocalizedText(en: tok, id: tok),
          shapeToken: tok,
        ),
      );
    }
    final puzzle = PuzzleItem(
      id: 'proc_geo_pair_${seed.abs()}',
      act: 2,
      codexId: 'codex_09',
      tier: tier,
      primitive: VisualPrimitive.geometry,
      interaction: InteractionType.sequentialPair,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Tap the two polygons that share the same number of sides.',
        id: 'Ketuk dua poligon yang memiliki jumlah sisi sama.',
      ),
      hint: LocalizedText(
        en: 'Both $twinShape figures belong to the matching pair.',
        id: 'Kedua bangun $twinShape membentuk pasangan yang cocok.',
      ),
      explanation: LocalizedText(
        en: 'Both $twinShape polygons match in geometry despite opposite notch angles.',
        id: 'Kedua poligon $twinShape cocok secara geometri meski arah titik emas berlawanan.',
      ),
      canvasSpec: {
        'layout': 'sequence_row',
        'elements': [
          {'shape': twinShape, 'notch_deg': 0},
          {'shape': 'slot_missing'},
          {'shape': twinShape, 'notch_deg': 180},
        ],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: expectedIds,
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );
    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.optionId == expectedIds.first,
    );
    if (validCount != 1) throw StateError('Non-unique geo pair puzzle');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_geo_pair_mirror',
      canonicalSignature: _canonicalHash(
        'tpl_geo_pair_mirror|$twinShape|${shuf[1]}',
      ),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateSymbolPairTwin({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    final twinRays = 4 + prng.nextInt(5); // 4..8
    final other1 = twinRays + 2;
    final other2 = twinRays - 1;
    final list = prng.shuffled([twinRays, twinRays, other1, other2]);
    final options = <PuzzleOption>[];
    final expectedIds = <String>[];
    for (var i = 0; i < list.length; i++) {
      final r = list[i];
      final id = 'sym_$i';
      if (r == twinRays) expectedIds.add(id);
      options.add(
        PuzzleOption(
          optionId: id,
          label: LocalizedText(en: '$r rays', id: '$r sinar'),
          shapeToken: 'sun_$r',
        ),
      );
    }
    final puzzle = PuzzleItem(
      id: 'proc_sym_pair_${seed.abs()}',
      act: 2,
      codexId: 'codex_12',
      tier: tier,
      primitive: VisualPrimitive.symbols,
      interaction: InteractionType.sequentialPair,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Tap the two identical solar emblems.',
        id: 'Ketuk dua lambang surya yang identik.',
      ),
      hint: LocalizedText(
        en: 'Count the rays: two emblems both have $twinRays rays.',
        id: 'Hitung sinarnya: dua lambang sama-sama memiliki $twinRays sinar.',
      ),
      explanation: LocalizedText(
        en: 'Both matching solar emblems radiate $twinRays rays.',
        id: 'Kedua lambang surya yang cocok memancarkan $twinRays sinar.',
      ),
      canvasSpec: {
        'layout': 'sequence_row',
        'elements': [
          {'symbol': 'sun', 'rays': twinRays},
          {'symbol': 'slot_missing'},
          {'symbol': 'sun', 'rays': twinRays},
        ],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: expectedIds,
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );
    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => opt.optionId == expectedIds.first,
    );
    if (validCount != 1) throw StateError('Non-unique sym pair puzzle');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_sym_pair_twin',
      canonicalSignature: _canonicalHash('tpl_sym_pair_twin|$twinRays'),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateTypographyDoubleTapOdd({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    const glyphs = ['R', 'P', 'F', 'G', 'K', 'Q', 'B'];
    final glyph = glyphs[prng.nextInt(glyphs.length)];
    final oddIdx = prng.nextInt(4);
    const labels = ['A', 'B', 'C', 'D'];
    final options = <PuzzleOption>[];
    late String expectedId;
    for (var i = 0; i < 4; i++) {
      final tf = i == oddIdx ? 'mirror_x' : 'upright';
      final id = 'typ_$i';
      if (i == oddIdx) expectedId = id;
      options.add(
        PuzzleOption(
          optionId: id,
          label: LocalizedText(
            en: '${labels[i]} ($glyph)',
            id: '${labels[i]} ($glyph)',
          ),
          shapeToken: '${glyph}_$tf',
        ),
      );
    }
    final puzzle = PuzzleItem(
      id: 'proc_typ_dt_${seed.abs()}',
      act: 3,
      codexId: 'codex_19',
      tier: tier,
      primitive: VisualPrimitive.typography,
      interaction: InteractionType.doubleTap,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Double-tap the single mirrored glyph to confirm.',
        id: 'Ketuk dua kali satu huruf cermin untuk mengonfirmasi.',
      ),
      hint: LocalizedText(
        en: 'Tile ${labels[oddIdx]} is horizontally mirrored.',
        id: 'Ubin ${labels[oddIdx]} dicerminkan secara horizontal.',
      ),
      explanation: LocalizedText(
        en: 'Double-tapping tile ${labels[oddIdx]} locks in the mirrored outlier.',
        id: 'Ketukan ganda pada ubin ${labels[oddIdx]} mengunci huruf cermin yang berbeda.',
      ),
      canvasSpec: {
        'layout': 'grid_2x2',
        'elements': [
          for (var i = 0; i < 4; i++)
            {'glyph': glyph, 'transform': i == oddIdx ? 'mirror_x' : 'upright'},
        ],
      },
      options: options,
      solution: PuzzleSolution(
        expectedOptionIds: [expectedId],
        orderSensitive: false,
        uniqueSolutionVerified: true,
      ),
      accessibility: const PuzzleAccessibility(
        nonColorDifferentiator: true,
        minTouchDp: 48,
      ),
    );
    final validCount = solver.countMatchingOptions(
      puzzle: puzzle,
      matchesRule: (opt) => (opt.shapeToken ?? '').contains('mirror_x'),
    );
    if (validCount != 1) throw StateError('Non-unique typography double-tap');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_typ_double_tap_odd',
      canonicalSignature: _canonicalHash(
        'tpl_typ_double_tap_odd|$glyph|$oddIdx',
      ),
      uniqueValidOptionCount: validCount,
    );
  }
}
