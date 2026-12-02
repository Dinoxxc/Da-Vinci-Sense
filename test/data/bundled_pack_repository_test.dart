import 'dart:io';

import 'package:da_vinci_sense/data/packs/bundled_pack_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'BundledPackRepository loads sample pack, 21 codices, and 24 personalities',
    () {
      final packJson = File('assets/puzzles/samples/sample_pack_01.json')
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

      expect(repo.puzzlePack.puzzles.length, equals(9));
      expect(repo.codices.length, equals(21));
      expect(repo.getCodicesForAct(1).length, equals(7));
      expect(repo.getCodicesForAct(2).length, equals(7));
      expect(repo.getCodicesForAct(3).length, equals(7));
      expect(repo.personalities.length, equals(24));
      expect(repo.getPersonalityById('D22')?.title.en, equals('The Architect'));
      expect(repo.getPuzzleById('story_a1_c01_001'), isNotNull);
    },
  );
}
