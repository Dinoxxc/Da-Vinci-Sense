import 'dart:io';

import 'package:da_vinci_sense/engine/sense_engine.dart';
import 'package:test/test.dart';

void main() {
  group('DynamicSelector (F-01..F-06)', () {
    late PuzzlePack pack;
    const selector = DynamicSelector();

    setUpAll(() {
      final raw = File('assets/puzzles/samples/sample_pack_01.json')
          .readAsStringSync();
      pack = PuzzlePack.fromJsonString(raw);
    });

    test('avoids puzzles in last 15 episodes and rotates primitives', () {
      final history = [
        const SelectionEpisode(
          puzzleId: 'story_a1_c01_001',
          codexId: 'codex_01',
          primitive: VisualPrimitive.geometry,
          tier: DifficultyTier.t1,
        ),
        const SelectionEpisode(
          puzzleId: 'story_a1_c02_001',
          codexId: 'codex_02',
          primitive: VisualPrimitive.letters,
          tier: DifficultyTier.t2,
        ),
      ];

      final picked = selector.selectNext(
        candidates: pack.puzzles,
        recentHistory: history,
        preferredTier: DifficultyTier.t2,
        prng: SplitMix64(42),
      );

      expect(picked, isNotNull);
      expect(history.map((h) => h.puzzleId).contains(picked!.id), isFalse);
      expect(picked.primitive, equals(VisualPrimitive.numbers));
    });

    test('is deterministic for identical PRNG seed and history', () {
      final a = selector.selectNext(
        candidates: pack.puzzles,
        recentHistory: const [],
        preferredTier: DifficultyTier.t2,
        prng: SplitMix64(1452),
      );
      final b = selector.selectNext(
        candidates: pack.puzzles,
        recentHistory: const [],
        preferredTier: DifficultyTier.t2,
        prng: SplitMix64(1452),
      );
      expect(a?.id, equals(b?.id));
    });
  });
}
