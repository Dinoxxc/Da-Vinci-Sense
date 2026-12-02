export 'economy/economy_rules.dart';
export 'identity/geometria_mentis.dart';
export 'prng/split_mix_64.dart';
export 'progression/dynamic_selector.dart';
export 'progression/progression_rules.dart';
export 'puzzle/procedural_generator.dart';
export 'puzzle/puzzle_models.dart';

import 'economy/economy_rules.dart';
import 'identity/geometria_mentis.dart';
import 'progression/dynamic_selector.dart';
import 'progression/progression_rules.dart';
import 'puzzle/procedural_generator.dart';
import 'puzzle/puzzle_models.dart';

/// Unified Pure Dart Domain facade for Da Vinci Sense.
class SenseEngine {
  final PuzzleValidator puzzleValidator;
  final ProceduralPuzzleGenerator proceduralGenerator;
  final ProgressionRules progressionRules;
  final DynamicSelector dynamicSelector;
  final GeometriaMentisClassifier identityClassifier;
  final AdGatekeeper adGatekeeper;

  const SenseEngine({
    this.puzzleValidator = const PuzzleValidator(),
    this.proceduralGenerator = const ProceduralPuzzleGenerator(),
    this.progressionRules = const ProgressionRules(),
    this.dynamicSelector = const DynamicSelector(),
    this.identityClassifier = const GeometriaMentisClassifier(),
    this.adGatekeeper = const AdGatekeeper(),
  });
}
