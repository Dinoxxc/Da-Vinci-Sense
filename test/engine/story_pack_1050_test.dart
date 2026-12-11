import 'dart:io';

import 'package:da_vinci_sense/core/theme/app_theme.dart';
import 'package:da_vinci_sense/data/packs/bundled_pack_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('story_campaign_1050.json loads 1050 unique valid puzzles across 21 codices and 9 primitives', () {
    final packJson = File('assets/puzzles/packs/story_campaign_1050.json')
        .readAsStringSync();
    final codexJson = File('assets/puzzles/registries/codex_registry.json')
        .readAsStringSync();
    final mindJson = File('assets/puzzles/registries/mind_personalities.json')
        .readAsStringSync();

    final repo = BundledPackRepository.fromJsonStrings(
      puzzlePackJson: packJson,
      codexRegistryJson: codexJson,
      personalitiesJson: mindJson,
    );

    final puzzles = repo.puzzlePack.puzzles;
    expect(puzzles.length, 1050);

    final ids = puzzles.map((p) => p.id).toSet();
    expect(ids.length, 1050);

    final codexIds = puzzles.map((p) => p.codexId).toSet();
    expect(codexIds.length, 21);

    for (final codexId in codexIds) {
      expect(puzzles.where((p) => p.codexId == codexId).length, 50);
    }

    final primitives = puzzles.map((p) => p.primitive).toSet();
    expect(primitives.length, 9);
  });

  test('The Atelier supports all 24 visual themes', () {
    expect(AppThemeMode.values.length, 24);
    for (final mode in AppThemeMode.values) {
      final palette = DvsPalette.of(mode);
      expect(palette.bgCanvas.a, 1.0);
    }
  });
}
