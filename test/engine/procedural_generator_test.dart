import 'package:da_vinci_sense/engine/sense_engine.dart';
import 'package:test/test.dart';

void main() {
  group(
    'ProceduralPuzzleGenerator & UniqueSolutionSolver (All 9 Primitives)',
    () {
      const generator = ProceduralPuzzleGenerator();
      const validator = PuzzleValidator();

      test('produces distinct personal puzzles per player salt and deterministic per seed', () {
        final seedA = ProceduralPuzzleGenerator.derivePersonalSeed(
          installSalt: 'player_alpha',
          mode: 'infinitum',
          episodeIndex: 1,
        );
        final seedB = ProceduralPuzzleGenerator.derivePersonalSeed(
          installSalt: 'player_beta',
          mode: 'infinitum',
          episodeIndex: 1,
        );
        expect(seedA, isNot(equals(seedB)));

        final p1 = generator.generate(
          seed: seedA,
          tier: DifficultyTier.t3,
          forcedTemplateId: 'tpl_let_poly_cipher',
        );
        final p2 = generator.generate(
          seed: seedA,
          tier: DifficultyTier.t3,
          forcedTemplateId: 'tpl_let_poly_cipher',
        );
        expect(p1.canonicalSignature, equals(p2.canonicalSignature));
        expect(
          p1.puzzle.options.first.label.en,
          equals(p2.puzzle.options.first.label.en),
        );
      });

      test(
        'generates valid unique-solution puzzles across all 9 primitives',
        () {
          final generatedPrimitives = <VisualPrimitive>{};
          for (final templateId in ProceduralPuzzleGenerator.allTemplateIds) {
            final generated = generator.generate(
              seed: 918273,
              tier: DifficultyTier.t4,
              forcedTemplateId: templateId,
            );
            expect(generated.uniqueValidOptionCount, equals(1));
            expect(
              validator.verifyStructuralValidity(generated.puzzle),
              isTrue,
            );
            generatedPrimitives.add(generated.puzzle.primitive);

            final res = validator.validateAnswer(
              puzzle: generated.puzzle,
              selectedOptionIds: generated.puzzle.solution.expectedOptionIds,
              isDoubleTapConfirmed:
                  generated.puzzle.interaction == InteractionType.doubleTap,
            );
            expect(
              res.isCorrect,
              isTrue,
              reason: 'Failed template $templateId',
            );
          }
          expect(generatedPrimitives, equals(VisualPrimitive.values.toSet()));
        },
      );

      test('stress-tests 1,000 seeds across all 9 templates with 100% unique solutions', () {
        final signatures = <String>{};
        for (var seed = 1; seed <= 1000; seed++) {
          final tier =
              DifficultyTier.values[seed % DifficultyTier.values.length];
          final generated = generator.generate(seed: seed * 7919, tier: tier);

          expect(generated.uniqueValidOptionCount, equals(1));
          expect(validator.verifyStructuralValidity(generated.puzzle), isTrue);

          final res = validator.validateAnswer(
            puzzle: generated.puzzle,
            selectedOptionIds: generated.puzzle.solution.expectedOptionIds,
            isDoubleTapConfirmed:
                generated.puzzle.interaction == InteractionType.doubleTap,
          );
          expect(res.isCorrect, isTrue);
          signatures.add(generated.canonicalSignature);
        }
        expect(signatures.length, greaterThan(600));
      });
    },
  );
}
