import 'dart:io';

import 'package:da_vinci_sense/engine/sense_engine.dart';
import 'package:test/test.dart';

void main() {
  group('PuzzlePack & PuzzleValidator', () {
    late PuzzlePack pack;
    const validator = PuzzleValidator();

    setUpAll(() {
      final raw = File('assets/puzzles/samples/sample_pack_01.json')
          .readAsStringSync();
      pack = PuzzlePack.fromJsonString(raw);
    });

    test(
      'loads all 9 canonical primitives with structural & a11y validity',
      () {
        expect(pack.schemaVersion, equals('1.0.0'));
        expect(pack.puzzles.length, equals(9));
        expect(
          pack.puzzles.map((p) => p.primitive).toSet(),
          equals(VisualPrimitive.values.toSet()),
        );

        for (final puzzle in pack.puzzles) {
          expect(
            validator.verifyStructuralValidity(puzzle),
            isTrue,
            reason: 'Invalid puzzle structure for ${puzzle.id}',
          );
          expect(puzzle.prompt.resolve('en'), isNotEmpty);
          expect(puzzle.prompt.resolve('id'), isNotEmpty);
        }
      },
    );

    test(
      'validates singleTap, doubleTap, and order-sensitive sequentialPair',
      () {
        final geo = pack.puzzles.firstWhere(
          (p) => p.primitive == VisualPrimitive.geometry,
        );
        expect(
          validator
              .validateAnswer(puzzle: geo, selectedOptionIds: ['opt_a'])
              .isCorrect,
          isTrue,
        );
        expect(
          validator
              .validateAnswer(puzzle: geo, selectedOptionIds: ['opt_b'])
              .isCorrect,
          isFalse,
        );

        final typo = pack.puzzles.firstWhere(
          (p) => p.primitive == VisualPrimitive.typography,
        );
        final singleOnly = validator.validateAnswer(
          puzzle: typo,
          selectedOptionIds: ['glyph_b'],
          isDoubleTapConfirmed: false,
        );
        expect(singleOnly.isCompleteInput, isFalse);

        final doubleConfirmed = validator.validateAnswer(
          puzzle: typo,
          selectedOptionIds: ['glyph_b'],
          isDoubleTapConfirmed: true,
        );
        expect(doubleConfirmed.isCorrect, isTrue);

        final nums = pack.puzzles.firstWhere(
          (p) => p.primitive == VisualPrimitive.numbers,
        );
        expect(
          validator
              .validateAnswer(puzzle: nums, selectedOptionIds: ['w_8', 'w_13'])
              .isCorrect,
          isTrue,
        );
        expect(
          validator
              .validateAnswer(puzzle: nums, selectedOptionIds: ['w_13', 'w_8'])
              .isCorrect,
          isFalse,
        );
      },
    );
  });
}
