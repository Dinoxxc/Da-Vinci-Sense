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
    'tpl_num_poly_seq',
    'tpl_geo_multi_attr',
    'tpl_let_poly_cipher',
    'tpl_col_pattern_rule',
    'tpl_typ_glyph_law',
    'tpl_sym_astro_cycle',
    'tpl_grp_gear_chain',
    'tpl_scl_balance_ratio',
    'tpl_rhy_cadence_pair',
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
      case 'tpl_geo_multi_attr':
        return _generateGeometryMultiAttr(seed: seed, tier: tier, prng: prng);
      case 'tpl_let_poly_cipher':
        return _generateLetterPolyCipher(seed: seed, tier: tier, prng: prng);
      case 'tpl_col_pattern_rule':
        return _generateColorPatternRule(seed: seed, tier: tier, prng: prng);
      case 'tpl_typ_glyph_law':
        return _generateTypographyGlyphLaw(seed: seed, tier: tier, prng: prng);
      case 'tpl_sym_astro_cycle':
        return _generateSymbolAstroCycle(seed: seed, tier: tier, prng: prng);
      case 'tpl_grp_gear_chain':
        return _generateGraphGearChain(seed: seed, tier: tier, prng: prng);
      case 'tpl_scl_balance_ratio':
        return _generateScaleBalanceRatio(seed: seed, tier: tier, prng: prng);
      case 'tpl_rhy_cadence_pair':
        return _generateRhythmCadencePair(seed: seed, tier: tier, prng: prng);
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
    final ruleMap = {
      for (var i = 0; i < colors.length; i++) colors[i]: shuffledPatterns[i],
    };
    final oddColorIdx = prng.nextInt(colors.length);
    final oddColor = colors[oddColorIdx];
    final wrongPattern = shuffledPatterns[(oddColorIdx + 1) % colors.length];

    final options = <PuzzleOption>[];
    late String expectedOptionId;
    for (var i = 0; i < colors.length; i++) {
      final c = colors[i];
      final pat = i == oddColorIdx ? wrongPattern : ruleMap[c]!;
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
        en: 'Each pigment pairs with a fixed engraving pattern. Tap the single tile that breaks the pairing.',
        id: 'Setiap pigmen berpasangan dengan pola ukiran tetap. Ketuk ubin yang melanggar pasangan.',
      ),
      hint: LocalizedText(
        en: 'Check the $oddColor tile: its engraving should be ${ruleMap[oddColor]}.',
        id: 'Periksa ubin $oddColor: ukirannya seharusnya ${ruleMap[oddColor]}.',
      ),
      explanation: LocalizedText(
        en: '$oddColor must carry ${ruleMap[oddColor]}, not $wrongPattern.',
        id: '$oddColor seharusnya berpola ${ruleMap[oddColor]}, bukan $wrongPattern.',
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
      matchesRule: (opt) => ruleMap[opt.colorToken] != opt.shapeToken,
    );
    if (validCount != 1) throw StateError('Non-unique color-pattern puzzle');

    return GeneratedPuzzleResult(
      puzzle: puzzle,
      templateId: 'tpl_col_pattern_rule',
      canonicalSignature: _canonicalHash(
        'tpl_col_pattern_rule|${shuffledPatterns.join(",")}|$oddColorIdx',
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
      canvasSpec: {'layout': 'sequence_row', 'elements': bells},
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
}
