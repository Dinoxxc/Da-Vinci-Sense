import 'dart:convert';
import 'dart:io';

import 'package:da_vinci_sense/engine/sense_engine.dart';

void main(List<String> args) {
  final generateStory = args.contains('--generate-story');
  final verifyOnly = args.contains('--verify') || !generateStory;

  if (generateStory) {
    _generateStoryCampaign1050();
  }
  if (verifyOnly || generateStory) {
    _verifyPacksAndRunStressTest();
  }
}

void _generateStoryCampaign1050() {
  const generator = ProceduralPuzzleGenerator();
  final sampleRaw = File('assets/puzzles/samples/sample_pack_01.json')
      .readAsStringSync();
  final samplePack = PuzzlePack.fromJsonString(sampleRaw);
  final sampleByCodex = <String, PuzzleItem>{
    for (final p in samplePack.puzzles) p.codexId: p,
  };

  final puzzlesJson = <Map<String, dynamic>>[];
  final templates = ProceduralPuzzleGenerator.allTemplateIds;

  for (var act = 1; act <= 3; act++) {
    for (var order = 1; order <= 7; order++) {
      final codexNum = (act - 1) * 7 + order;
      final codexId = 'codex_${codexNum.toString().padLeft(2, '0')}';

      for (var slot = 1; slot <= 50; slot++) {
        final storyId =
            'story_a${act}_c${codexNum.toString().padLeft(2, '0')}_${slot.toString().padLeft(3, '0')}';

        if (slot == 1 && sampleByCodex.containsKey(codexId)) {
          final p = sampleByCodex[codexId]!;
          puzzlesJson.add(_puzzleToJson(p, overrideId: storyId));
          continue;
        }

        final templateId =
            templates[(codexNum - 1 + (slot - 1)) % templates.length];
        final tierIdx = (((act - 1) * 3) + (order ~/ 3) + (slot ~/ 15)).clamp(
          0,
          9,
        );
        final seed = ProceduralPuzzleGenerator.derivePersonalSeed(
          installSalt: codexId,
          mode: 'chronicle_story',
          episodeIndex: slot,
        );
        final generated = generator.generate(
          seed: seed,
          tier: DifficultyTier.values[tierIdx],
          forcedTemplateId: templateId,
        );

        puzzlesJson.add(
          _puzzleToJson(
            generated.puzzle,
            overrideId: storyId,
            overrideAct: act,
            overrideCodexId: codexId,
          ),
        );
      }
    }
  }

  final outDir = Directory('assets/puzzles/packs');
  if (!outDir.existsSync()) outDir.createSync(recursive: true);

  final outFile = File('assets/puzzles/packs/story_campaign_1050.json');
  final payload = {
    'schema_version': '1.0.0',
    'pack_id': 'story_campaign_1050',
    'puzzles': puzzlesJson,
  };
  outFile.writeAsStringSync(const JsonEncoder().convert(payload));
  stdout.writeln(
    'Generated ${puzzlesJson.length} Story Experiments -> ${outFile.path}',
  );
}

Map<String, dynamic> _puzzleToJson(
  PuzzleItem p, {
  String? overrideId,
  int? overrideAct,
  String? overrideCodexId,
}) {
  final interactionStr = switch (p.interaction) {
    InteractionType.singleTap => 'single_tap',
    InteractionType.doubleTap => 'double_tap',
    InteractionType.sequentialPair => 'sequential_pair',
  };
  return {
    'id': overrideId ?? p.id,
    'act': overrideAct ?? p.act,
    'codex_id': overrideCodexId ?? p.codexId,
    'tier': p.tier.name.toUpperCase(),
    'primitive': p.primitive.name,
    'interaction': interactionStr,
    'seed': p.seed,
    'prompt': {'en': p.prompt.en, 'id': p.prompt.id},
    'hint': {'en': p.hint.en, 'id': p.hint.id},
    'explanation': {'en': p.explanation.en, 'id': p.explanation.id},
    'canvas_spec': p.canvasSpec,
    'options': [
      for (final o in p.options)
        {
          'option_id': o.optionId,
          'label': {'en': o.label.en, 'id': o.label.id},
          if (o.shapeToken != null) 'shape_token': o.shapeToken,
          if (o.colorToken != null) 'color_token': o.colorToken,
        },
    ],
    'solution': {
      'expected_option_ids': p.solution.expectedOptionIds,
      'order_sensitive': p.solution.orderSensitive,
      'unique_solution_verified': p.solution.uniqueSolutionVerified,
    },
    'accessibility': {
      'non_color_differentiator': p.accessibility.nonColorDifferentiator,
      'min_touch_dp': p.accessibility.minTouchDp,
    },
  };
}

void _verifyPacksAndRunStressTest() {
  const validator = PuzzleValidator();
  const generator = ProceduralPuzzleGenerator();

  final packFiles = [
    'assets/puzzles/samples/sample_pack_01.json',
    if (File('assets/puzzles/packs/story_campaign_1050.json').existsSync())
      'assets/puzzles/packs/story_campaign_1050.json',
  ];

  for (final path in packFiles) {
    final pack = PuzzlePack.fromJsonString(File(path).readAsStringSync());
    final ids = <String>{};
    for (final p in pack.puzzles) {
      if (!ids.add(p.id)) {
        throw StateError('Duplicate puzzle ID ${p.id} in $path');
      }
      if (!validator.verifyStructuralValidity(p)) {
        throw StateError('Invalid puzzle ${p.id} in $path');
      }
    }
    stdout.writeln('Validated $path: ${pack.puzzles.length} puzzles OK');
  }

  // G-06 Seed Stress Test: 10,000 seeds across all 9 templates (1,000/tier)
  var totalChecked = 0;
  for (final tier in DifficultyTier.values) {
    for (var i = 1; i <= 1000; i++) {
      final seed = (tier.index + 1) * 100000 + i * 7919;
      final generated = generator.generate(seed: seed, tier: tier);
      if (generated.uniqueValidOptionCount != 1 ||
          !validator.verifyStructuralValidity(generated.puzzle)) {
        throw StateError('G-06 failure at tier=$tier seed=$seed');
      }
      totalChecked++;
    }
  }
  stdout.writeln(
    'G-06 Stress Test PASSED: $totalChecked seeds (1,000/tier across 10 tiers, 9 primitives)',
  );
}
