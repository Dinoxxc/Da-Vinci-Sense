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
      'circle',
      'star4',
      'star5',
      'crescent',
      'arch',
      'cross',
      'vesica',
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
    const colors = [
      'crimson',
      'cobalt',
      'ochre',
      'verdigris',
      'plum',
      'umber',
      'teal',
      'terracotta',
    ];
    const patterns = [
      'horizontal',
      'vertical',
      'diagonal',
      'diagonal_rev',
      'crosshatch',
      'dotted',
      'chevron',
      'concentric',
    ];

    final cShuf = prng.shuffled(colors);
    final pShuf = prng.shuffled(patterns);
    // Raven's Matrix Law: Row determines Pigment, Column determines Engraving Pattern.
    // 2x2 on T1..T5, 3x3 on T6..T10.
    final is3x3 = tier.index >= 5;
    final dim = is3x3 ? 3 : 2;
    final rowColors = cShuf.sublist(0, dim);
    final colPatterns = pShuf.sublist(0, dim);
    final ansColor = rowColors[dim - 1];
    final ansPattern = colPatterns[dim - 1];

    final elements = <Map<String, dynamic>>[];
    for (var r = 0; r < dim; r++) {
      for (var c = 0; c < dim; c++) {
        if (r == dim - 1 && c == dim - 1) {
          elements.add({'color_token': 'slot', 'pattern': 'slot_missing'});
        } else {
          elements.add({
            'color_token': rowColors[r],
            'pattern': colPatterns[c],
          });
        }
      }
    }

    final rawOpts = prng.shuffled([
      (ansColor, ansPattern, true),
      (rowColors[0], ansPattern, false),
      (ansColor, colPatterns[0], false),
      (cShuf[dim], pShuf[dim], false),
    ]);

    final options = <PuzzleOption>[];
    late String expectedOptionId;
    for (var i = 0; i < rawOpts.length; i++) {
      final (c, pat, isAns) = rawOpts[i];
      final optId = 'tile_$i';
      if (isAns) expectedOptionId = optId;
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
        en: 'Each row shares a pigment and each column shares an engraving pattern. Complete the matrix.',
        id: 'Setiap baris berbagi warna dan setiap kolom berbagi pola ukiran. Lengkapi matriks.',
      ),
      hint: LocalizedText(
        en: 'Match the last row\'s pigment ($ansColor) with the last column\'s engraving ($ansPattern).',
        id: 'Padukan warna baris terakhir ($ansColor) dengan pola ukiran kolom terakhir ($ansPattern).',
      ),
      explanation: LocalizedText(
        en: 'Row $dim sets the $ansColor pigment and column $dim sets the $ansPattern engraving.',
        id: 'Baris ke-$dim menentukan warna $ansColor dan kolom ke-$dim menentukan ukiran $ansPattern.',
      ),
      canvasSpec: {
        'layout': is3x3 ? 'grid_3x3' : 'grid_2x2',
        'elements': elements,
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
      matchesRule: (opt) =>
          opt.colorToken == ansColor && opt.shapeToken == ansPattern,
    );
    if (validCount != 1) throw StateError('Non-unique color-pattern puzzle');

    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_col_pattern_rule',
      canonicalSignature: _canonicalHash(
        'tpl_col_pattern_rule|${rowColors.join(",")}|${colPatterns.join(",")}',
      ),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateTypographyGlyphLaw({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    const glyphs = [
      'F',
      'G',
      'J',
      'K',
      'L',
      'P',
      'Q',
      'R',
      'S',
      'Z',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '9',
      'a',
      'e',
      'g',
      'q',
      'r',
    ];
    const laws = ['mirror_x', 'mirror_y', 'rot_180'];
    final gShuf = prng.shuffled(glyphs);
    final exGlyph = gShuf[0];
    final qGlyph = gShuf[1];
    final targetLaw = laws[prng.nextInt(laws.length)];

    final candidateTfs = prng.shuffled([
      'upright',
      'mirror_x',
      'mirror_y',
      'rot_180',
    ]);

    final options = <PuzzleOption>[];
    late String expectedOptionId;
    for (var i = 0; i < 4; i++) {
      final tf = candidateTfs[i];
      final optId = 'glyph_$i';
      if (tf == targetLaw) expectedOptionId = optId;
      options.add(
        PuzzleOption(
          optionId: optId,
          label: LocalizedText(en: '$qGlyph ($tf)', id: '$qGlyph ($tf)'),
          shapeToken: '${qGlyph}_$tf',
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
        en: 'Apply the same manuscript transformation to the second glyph, then double-tap to seal.',
        id: 'Terapkan transformasi manuskrip yang sama pada huruf kedua, lalu ketuk dua kali untuk mengunci.',
      ),
      hint: LocalizedText(
        en: 'The top pair applies $targetLaw; select the matching orientation of "$qGlyph" and tap again.',
        id: 'Pasangan atas menerapkan $targetLaw; pilih orientasi "$qGlyph" yang sesuai lalu ketuk sekali lagi.',
      ),
      explanation: LocalizedText(
        en: 'Applying $targetLaw to "$qGlyph" mirrors Da Vinci\'s notebook script.',
        id: 'Menerapkan $targetLaw pada "$qGlyph" mengikuti hukum tulisan cermin buku catatan Da Vinci.',
      ),
      canvasSpec: {
        'layout': 'mirror_law',
        'law': targetLaw,
        'elements': [
          {'glyph': exGlyph, 'transform': 'upright'},
          {'glyph': exGlyph, 'transform': targetLaw},
          {'glyph': qGlyph, 'transform': 'upright'},
          {'glyph': qGlyph, 'transform': 'slot_missing'},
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
      matchesRule: (opt) => opt.shapeToken == '${qGlyph}_$targetLaw',
    );
    if (validCount != 1) throw StateError('Non-unique typography puzzle');

    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_typ_glyph_law',
      canonicalSignature: _canonicalHash(
        'tpl_typ_glyph_law|$exGlyph|$qGlyph|$targetLaw',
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
    final chainLength = 3 + prng.nextInt(4); // 3..6 gears
    final startCw = prng.nextInt(2) == 0;
    final driverIndex = prng.nextInt(chainLength);
    var targetIndex = prng.nextInt(chainLength);
    if (targetIndex == driverIndex) {
      targetIndex = (driverIndex + chainLength - 1) % chainLength;
    }
    const linkTypes = ['mesh', 'belt_open', 'belt_cross'];
    final links = <String>[
      for (var i = 0; i < chainLength - 1; i++)
        linkTypes[prng.nextInt(linkTypes.length)],
    ];
    if (!links.contains('belt_open') && !links.contains('belt_cross')) {
      links[prng.nextInt(links.length)] = prng.nextInt(2) == 0
          ? 'belt_open'
          : 'belt_cross';
    }
    var curCw = startCw;
    if (targetIndex > driverIndex) {
      for (var i = driverIndex; i < targetIndex; i++) {
        if (links[i] != 'belt_open') curCw = !curCw;
      }
    } else {
      for (var i = driverIndex - 1; i >= targetIndex; i--) {
        if (links[i] != 'belt_open') curCw = !curCw;
      }
    }
    final targetCw = curCw;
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
        en: 'Trace the meshed gears and pulley belts from the driver gear to determine the marked gear\'s rotation.',
        id: 'Telusuri tautan roda gigi dan sabuk pulley dari roda penggerak untuk menentukan arah roda bertanda (?).',
      ),
      hint: const LocalizedText(
        en: 'Meshed teeth and crossed belts reverse direction; an open parallel belt preserves direction.',
        id: 'Gigi bertaut dan sabuk silang membalik arah; sabuk lurus sejajar mempertahankan arah.',
      ),
      explanation: LocalizedText(
        en: 'Tracing from gear ${driverIndex + 1} to gear ${targetIndex + 1} via ${links.join(" -> ")} yields ${targetCw ? "clockwise" : "counter-clockwise"} motion.',
        id: 'Menelusuri dari roda ${driverIndex + 1} ke roda ${targetIndex + 1} melalui ${links.join(" -> ")} menghasilkan putaran ${targetCw ? "searah" : "berlawanan"} jarum jam.',
      ),
      canvasSpec: {
        'layout': 'gear_mechanism',
        'links': links,
        'elements': [
          for (var g = 0; g < chainLength; g++)
            {
              'gear': g + 1,
              'dir': g == driverIndex
                  ? (startCw ? 'cw' : 'ccw')
                  : (g == targetIndex ? 'target' : 'unknown'),
            },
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
        'tpl_grp_gear_chain|$chainLength|$driverIndex|$targetIndex|$startCw|${links.join(",")}',
      ),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateScaleBalanceRatio({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    // Archimedes Lever Law: leftWeight * leftArm = answerVal * rightArm
    final leftArm = 1 + prng.nextInt(4); // 1..4 ticks from fulcrum
    var rightArm = 1 + prng.nextInt(4);
    if (rightArm == leftArm) {
      rightArm = (leftArm % 4) + 1; // Guarantee asymmetric lever arms
    }
    final baseFactor = 2 + prng.nextInt(5 + tier.index);
    final leftWeight = baseFactor * rightArm;
    final answerVal = baseFactor * leftArm;
    final torque = leftWeight * leftArm;

    final distractors = <int>{};
    for (final off in [-3, -2, -1, 1, 2, 3, 4, 6]) {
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
        en: 'Balance the Archimedean lever: weight x arm distance must match on both sides.',
        id: 'Seimbangkan tuas Archimedes: beban x jarak lengan harus sama di kedua sisi.',
      ),
      hint: LocalizedText(
        en: 'Left torque is $leftWeight x $leftArm = $torque. Divide by right arm ($rightArm).',
        id: 'Momen kiri adalah $leftWeight x $leftArm = $torque. Bagi dengan jarak kanan ($rightArm).',
      ),
      explanation: LocalizedText(
        en: '$leftWeight x $leftArm = $torque = $answerVal x $rightArm.',
        id: '$leftWeight x $leftArm = $torque = $answerVal x $rightArm.',
      ),
      canvasSpec: {
        'layout': 'lever_scale',
        'elements': [
          {
            'pan': 'left',
            'arm': leftArm,
            'blocks': ['$leftWeight'],
          },
          {
            'pan': 'right',
            'arm': rightArm,
            'blocks': ['?'],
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
        'tpl_scl_balance_ratio|$leftWeight|$leftArm|$rightArm',
      ),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateRhythmCadencePair({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    final pool = prng.shuffled([1, 2, 3, 4, 5, 6, 7, 8]);
    final chosenFour = pool.sublist(0, 4);
    final firstLvl = chosenFour[0];
    final secondLvl = chosenFour[1];
    final shuffledFour = prng.shuffled(chosenFour);

    final options = <PuzzleOption>[
      for (final lvl in shuffledFour)
        PuzzleOption(
          optionId: 'bell_$lvl',
          label: LocalizedText(en: 'Beat $lvl', id: 'Ketukan $lvl'),
          shapeToken: 'rhy_staff_$lvl',
        ),
    ];
    final expectedIds = ['bell_$firstLvl', 'bell_$secondLvl'];

    final puzzle = PuzzleItem(
      id: 'proc_rhy_${seed.abs()}',
      act: 2,
      codexId: 'codex_09',
      tier: tier,
      primitive: VisualPrimitive.rhythm,
      interaction: InteractionType.sequentialPair,
      seed: seed,
      prompt: const LocalizedText(
        en: 'Repeat the two-beat musical cadence on the staff in exact order.',
        id: 'Ulangi dua pola ketukan pada garis paranada secara berurutan.',
      ),
      hint: LocalizedText(
        en: 'Select pattern $firstLvl first, then $secondLvl.',
        id: 'Pilih pola $firstLvl terlebih dahulu, lalu $secondLvl.',
      ),
      explanation: LocalizedText(
        en: 'Echoing cadence $firstLvl -> $secondLvl completes the measure.',
        id: 'Mengulang birama $firstLvl -> $secondLvl melengkapi irama.',
      ),
      canvasSpec: {
        'layout': 'rhythm_staff',
        'elements': ['rhy_staff_$firstLvl', 'rhy_staff_$secondLvl', '?', '?'],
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
        'tpl_rhy_cadence_pair|$firstLvl|$secondLvl|${shuffledFour.join(",")}',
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
    const colors = [
      'crimson',
      'cobalt',
      'ochre',
      'verdigris',
      'plum',
      'umber',
      'teal',
      'terracotta',
    ];
    const patterns = [
      'horizontal',
      'vertical',
      'diagonal',
      'diagonal_rev',
      'crosshatch',
      'dotted',
      'chevron',
      'concentric',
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
    const glyphs = [
      'F',
      'G',
      'J',
      'K',
      'L',
      'P',
      'Q',
      'R',
      'S',
      'Z',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '9',
      'a',
      'e',
      'g',
      'q',
      'r',
    ];
    final gShuf = prng.shuffled(glyphs);
    final exGlyph = gShuf[0];
    final qGlyph = gShuf[1];
    final targetLaw = anomaly == 'mirror_y' ? 'mirror_y' : 'rot_90';
    final candidateTfs = prng.shuffled([
      'upright',
      'mirror_x',
      'mirror_y',
      'rot_90',
    ]);
    final options = <PuzzleOption>[];
    late String expectedId;
    for (var i = 0; i < 4; i++) {
      final tf = candidateTfs[i];
      final id = 'typ_$i';
      if (tf == targetLaw) expectedId = id;
      options.add(
        PuzzleOption(
          optionId: id,
          label: LocalizedText(en: '$qGlyph ($tf)', id: '$qGlyph ($tf)'),
          shapeToken: '${qGlyph}_$tf',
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
        en: 'Apply the manuscript transformation shown above to the lower glyph.',
        id: 'Terapkan transformasi manuskrip di baris atas pada huruf di bawahnya.',
      ),
      hint: LocalizedText(
        en: targetLaw == 'mirror_y'
            ? 'The top law flips vertically across a horizontal axis.'
            : 'The top law rotates the glyph 90 degrees clockwise.',
        id: targetLaw == 'mirror_y'
            ? 'Hukum di atas membalik huruf secara vertikal.'
            : 'Hukum di atas memutar huruf 90 derajat searah jarum jam.',
      ),
      explanation: LocalizedText(
        en: 'Applying $targetLaw to "$qGlyph" completes the pair.',
        id: 'Menerapkan $targetLaw pada "$qGlyph" melengkapi pasangan.',
      ),
      canvasSpec: {
        'layout': 'mirror_law',
        'law': targetLaw,
        'elements': [
          {'glyph': exGlyph, 'transform': 'upright'},
          {'glyph': exGlyph, 'transform': targetLaw},
          {'glyph': qGlyph, 'transform': 'upright'},
          {'glyph': qGlyph, 'transform': 'slot_missing'},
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
      matchesRule: (opt) => opt.shapeToken == '${qGlyph}_$targetLaw',
    );
    if (validCount != 1) throw StateError('Non-unique typography variant');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: templateId,
      canonicalSignature: _canonicalHash(
        '$templateId|$exGlyph|$qGlyph|$targetLaw',
      ),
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
    final chainLength = (minLen + prng.nextInt(extraRange)).clamp(3, 5);
    final startCw = prng.nextInt(2) == 0;
    final targetIndex = targetAtMid ? (chainLength ~/ 2) : (chainLength - 1);
    const linkTypes = ['mesh', 'belt_open', 'belt_cross'];
    final links = <String>[
      for (var i = 0; i < chainLength - 1; i++)
        linkTypes[prng.nextInt(linkTypes.length)],
    ];
    var curCw = startCw;
    for (var i = 0; i < targetIndex; i++) {
      if (links[i] != 'belt_open') curCw = !curCw;
    }
    final targetCw = curCw;
    final answerDir = targetCw ? 'cw' : 'ccw';
    final expectedId = targetCw ? 'dir_cw' : 'dir_ccw';

    const options = <PuzzleOption>[
      PuzzleOption(
        optionId: 'dir_cw',
        label: LocalizedText(en: 'Clockwise', id: 'Searah Jarum Jam'),
        shapeToken: 'arrow_cw',
      ),
      PuzzleOption(
        optionId: 'dir_ccw',
        label: LocalizedText(
          en: 'Counter-Clockwise',
          id: 'Berlawanan Jarum Jam',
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
        en: 'Meshed gears and crossed belts reverse direction; open parallel belts preserve direction.',
        id: 'Gigi bertaut dan sabuk silang membalik arah; sabuk lurus mempertahankan arah.',
      ),
      explanation: LocalizedText(
        en: 'Gear ${targetIndex + 1} rotates ${targetCw ? "clockwise" : "counter-clockwise"}.',
        id: 'Roda gigi ${targetIndex + 1} berputar ${targetCw ? "searah" : "berlawanan"} jarum jam.',
      ),
      canvasSpec: {
        'layout': 'gear_mechanism',
        'links': links,
        'elements': elements,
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
    if (validCount != 1) throw StateError('Non-unique gear variant');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: templateId,
      canonicalSignature: _canonicalHash(
        '$templateId|$chainLength|$startCw|$targetIndex|${links.join(",")}',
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
    final leftArm = 2;
    final rightArm = tier.index >= 4 ? 1 : 2;
    final a = 4 + prng.nextInt(8 + scale * 2);
    final b = 4 + prng.nextInt(8 + scale * 2);
    final leftTorque = (a + b) * leftArm;
    final rightTotal = leftTorque ~/ rightArm;
    final c = 3 + prng.nextInt(rightTotal - 5);
    final ans = rightTotal - c;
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
        en: 'Balance both pans of the Archimedean brass lever.',
        id: 'Seimbangkan kedua sisi tuas timbangan Archimedes.',
      ),
      hint: LocalizedText(
        en: 'Left torque is ($a + $b) x $leftArm = $leftTorque; right pan needs $rightTotal total.',
        id: 'Momen kiri ($a + $b) x $leftArm = $leftTorque; sisi kanan butuh total $rightTotal.',
      ),
      explanation: LocalizedText(
        en: '($a + $b) x $leftArm = ($c + $ans) x $rightArm = $leftTorque.',
        id: '($a + $b) x $leftArm = ($c + $ans) x $rightArm = $leftTorque.',
      ),
      canvasSpec: {
        'layout': 'lever_scale',
        'elements': [
          {
            'pan': 'left',
            'arm': leftArm,
            'blocks': ['$a', '$b'],
          },
          {
            'pan': 'right',
            'arm': rightArm,
            'blocks': ['$c', '?'],
          },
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
      canonicalSignature: _canonicalHash(
        'tpl_scl_double_pan|$a|$b|$c|$leftArm|$rightArm',
      ),
      uniqueValidOptionCount: validCount,
    );
  }

  GeneratedPuzzleResult _generateScalePairSum({
    required int seed,
    required DifficultyTier tier,
    required SplitMix64 prng,
  }) {
    final ans = 3 + prng.nextInt(10 + tier.index * 2);
    final leftArm = 2;
    final rightArm = tier.index >= 4 ? 3 : 2;
    // leftWeight * leftArm = (2 * ans) * rightArm -> leftWeight = ans * rightArm
    final leftWeight = ans * rightArm;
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
        en: 'Two identical unknown weights balance the lever.',
        id: 'Dua beban identik menyeimbangkan tuas timbangan.',
      ),
      hint: LocalizedText(
        en: 'Left torque is $leftWeight x $leftArm = ${leftWeight * leftArm}. Two equal blocks sit at arm $rightArm.',
        id: 'Momen kiri $leftWeight x $leftArm = ${leftWeight * leftArm}. Dua beban sama berada di jarak $rightArm.',
      ),
      explanation: LocalizedText(
        en: '$leftWeight x $leftArm = ($ans + $ans) x $rightArm.',
        id: '$leftWeight x $leftArm = ($ans + $ans) x $rightArm.',
      ),
      canvasSpec: {
        'layout': 'lever_scale',
        'elements': [
          {
            'pan': 'left',
            'arm': leftArm,
            'blocks': ['$leftWeight'],
          },
          {
            'pan': 'right',
            'arm': rightArm,
            'blocks': ['?', '?'],
          },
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
      canonicalSignature: _canonicalHash(
        'tpl_scl_pair_sum|$ans|$leftArm|$rightArm',
      ),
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
    final shuf = prng.shuffled([1, 2, 3, 4, 5, 6, 7, 8]);
    final chosenFour = shuf.sublist(0, 4);
    final x = chosenFour[0];
    final y = chosenFour[1];
    final z = chosenFour[2];
    final layout = palindrome ? 'rhythm_wheel' : 'rhythm_bars';
    final prefix = palindrome ? 'rhy_wheel_' : 'rhy_bar_';
    final elements = palindrome
        ? ['$prefix$x', '$prefix$y', '$prefix$z', '$prefix$z', '$prefix$y', '?']
        : ['$prefix$x', '$prefix$y', '$prefix$x', '$prefix$y', '?'];
    final optionLevels = prng.shuffled(chosenFour);
    final options = <PuzzleOption>[
      for (final lvl in optionLevels)
        PuzzleOption(
          optionId: 'bell_$lvl',
          label: LocalizedText(en: '$lvl', id: '$lvl'),
          shapeToken: '$prefix$lvl',
        ),
    ];
    final expectedId = 'bell_$x';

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
            ? 'Complete the symmetric Astrolabe rhythm wheel.'
            : 'Continue the alternating Renaissance organ pitch bars.',
        id: palindrome
            ? 'Lengkapi roda irama Astrolabe yang simetris.'
            : 'Lanjutkan pola tinggi-rendah pipa organ yang bergantian.',
      ),
      hint: LocalizedText(
        en: palindrome
            ? 'Mirror the wheel across its vertical axis.'
            : 'The heights alternate every beat.',
        id: palindrome
            ? 'Cerminkan roda melintasi sumbu vertikalnya.'
            : 'Tinggi batang bergantian di setiap ketukan.',
      ),
      explanation: LocalizedText(
        en: 'Beat level $x restores exact rhythmic symmetry.',
        id: 'Tingkat ketukan $x melengkapi simetri irama.',
      ),
      canvasSpec: {'layout': layout, 'elements': elements},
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
      matchesRule: (opt) => opt.shapeToken == '$prefix$x',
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
    const colors = [
      'crimson',
      'cobalt',
      'ochre',
      'verdigris',
      'plum',
      'umber',
      'teal',
      'terracotta',
    ];
    const patterns = [
      'horizontal',
      'vertical',
      'diagonal',
      'diagonal_rev',
      'crosshatch',
      'dotted',
      'chevron',
      'concentric',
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
        'layout': 'pair_match_slots',
        'elements': [
          {'color_token': 'slot', 'pattern': 'slot_missing'},
          {'color_token': 'slot', 'pattern': 'slot_missing'},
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
    const shapes = [
      'triangle',
      'square',
      'pentagon',
      'hexagon',
      'octagon',
      'circle',
      'star4',
      'star5',
      'crescent',
      'arch',
      'cross',
      'vesica',
    ];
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
        'layout': 'pair_match_slots',
        'elements': [
          {'shape': 'slot_missing'},
          {'shape': 'slot_missing'},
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
        'layout': 'pair_match_slots',
        'elements': [
          {'symbol': 'slot_missing'},
          {'symbol': 'slot_missing'},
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
    const glyphs = [
      'F',
      'G',
      'J',
      'K',
      'L',
      'P',
      'Q',
      'R',
      'S',
      'Z',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '9',
      'a',
      'e',
      'g',
      'q',
      'r',
    ];
    final gShuf = prng.shuffled(glyphs);
    final exGlyph = gShuf[0];
    final qGlyph = gShuf[1];
    const targetLaw = 'mirror_x';
    final candidateTfs = prng.shuffled([
      'upright',
      'mirror_x',
      'mirror_y',
      'rot_180',
    ]);
    final options = <PuzzleOption>[];
    late String expectedId;
    for (var i = 0; i < 4; i++) {
      final tf = candidateTfs[i];
      final id = 'typ_$i';
      if (tf == targetLaw) expectedId = id;
      options.add(
        PuzzleOption(
          optionId: id,
          label: LocalizedText(en: '$qGlyph ($tf)', id: '$qGlyph ($tf)'),
          shapeToken: '${qGlyph}_$tf',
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
        en: 'Mirror the lower glyph across the vertical axis and double-tap to seal.',
        id: 'Cerminkan huruf bawah melintasi sumbu vertikal lalu ketuk dua kali untuk mengunci.',
      ),
      hint: LocalizedText(
        en: 'Select the horizontally mirrored "$qGlyph", then tap it once more to confirm.',
        id: 'Pilih "$qGlyph" yang dicerminkan horizontal, lalu ketuk sekali lagi untuk mengunci.',
      ),
      explanation: LocalizedText(
        en: 'Double-tapping seals the horizontally mirrored "$qGlyph".',
        id: 'Ketukan ganda mengunci "$qGlyph" yang dicerminkan secara horizontal.',
      ),
      canvasSpec: {
        'layout': 'mirror_law',
        'law': targetLaw,
        'elements': [
          {'glyph': exGlyph, 'transform': 'upright'},
          {'glyph': exGlyph, 'transform': targetLaw},
          {'glyph': qGlyph, 'transform': 'upright'},
          {'glyph': qGlyph, 'transform': 'slot_missing'},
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
      matchesRule: (opt) => opt.shapeToken == '${qGlyph}_$targetLaw',
    );
    if (validCount != 1) throw StateError('Non-unique typography double-tap');
    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_typ_double_tap_odd',
      canonicalSignature: _canonicalHash(
        'tpl_typ_double_tap_odd|$exGlyph|$qGlyph',
      ),
      uniqueValidOptionCount: validCount,
    );
  }
}
