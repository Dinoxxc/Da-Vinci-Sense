import 'dart:convert';

enum VisualPrimitive {
  geometry,
  letters,
  numbers,
  color,
  typography,
  symbols,
  graphs,
  scales,
  rhythm,
}

enum InteractionType { singleTap, doubleTap, sequentialPair }

enum DifficultyTier { t1, t2, t3, t4, t5, t6, t7, t8, t9, t10 }

class LocalizedText {
  final String en;
  final String id;

  const LocalizedText({required this.en, required this.id});

  factory LocalizedText.fromJson(Map<String, dynamic> json) {
    return LocalizedText(en: json['en'] as String, id: json['id'] as String);
  }

  String resolve(String localeCode) => localeCode == 'id' ? id : en;
}

class PuzzleOption {
  final String optionId;
  final LocalizedText label;
  final String? shapeToken;
  final String? colorToken;

  const PuzzleOption({
    required this.optionId,
    required this.label,
    this.shapeToken,
    this.colorToken,
  });

  factory PuzzleOption.fromJson(Map<String, dynamic> json) {
    return PuzzleOption(
      optionId: json['option_id'] as String,
      label: LocalizedText.fromJson(json['label'] as Map<String, dynamic>),
      shapeToken: json['shape_token'] as String?,
      colorToken: json['color_token'] as String?,
    );
  }
}

class PuzzleSolution {
  final List<String> expectedOptionIds;
  final bool orderSensitive;
  final bool uniqueSolutionVerified;

  const PuzzleSolution({
    required this.expectedOptionIds,
    required this.orderSensitive,
    required this.uniqueSolutionVerified,
  });

  factory PuzzleSolution.fromJson(Map<String, dynamic> json) {
    return PuzzleSolution(
      expectedOptionIds: List<String>.from(json['expected_option_ids'] as List),
      orderSensitive: json['order_sensitive'] as bool? ?? false,
      uniqueSolutionVerified: json['unique_solution_verified'] as bool,
    );
  }
}

class PuzzleAccessibility {
  final bool nonColorDifferentiator;
  final int minTouchDp;

  const PuzzleAccessibility({
    required this.nonColorDifferentiator,
    required this.minTouchDp,
  });

  factory PuzzleAccessibility.fromJson(Map<String, dynamic> json) {
    return PuzzleAccessibility(
      nonColorDifferentiator: json['non_color_differentiator'] as bool,
      minTouchDp: json['min_touch_dp'] as int,
    );
  }
}

class PuzzleItem {
  final String id;
  final int act;
  final String codexId;
  final DifficultyTier tier;
  final VisualPrimitive primitive;
  final InteractionType interaction;
  final int seed;
  final LocalizedText prompt;
  final LocalizedText hint;
  final LocalizedText explanation;
  final Map<String, dynamic> canvasSpec;
  final List<PuzzleOption> options;
  final PuzzleSolution solution;
  final PuzzleAccessibility accessibility;

  const PuzzleItem({
    required this.id,
    required this.act,
    required this.codexId,
    required this.tier,
    required this.primitive,
    required this.interaction,
    required this.seed,
    required this.prompt,
    required this.hint,
    required this.explanation,
    required this.canvasSpec,
    required this.options,
    required this.solution,
    required this.accessibility,
  });

  factory PuzzleItem.fromJson(Map<String, dynamic> json) {
    return PuzzleItem(
      id: json['id'] as String,
      act: json['act'] as int,
      codexId: json['codex_id'] as String,
      tier: _parseTier(json['tier'] as String),
      primitive: _parsePrimitive(json['primitive'] as String),
      interaction: _parseInteraction(json['interaction'] as String),
      seed: json['seed'] as int,
      prompt: LocalizedText.fromJson(json['prompt'] as Map<String, dynamic>),
      hint: LocalizedText.fromJson(json['hint'] as Map<String, dynamic>),
      explanation: LocalizedText.fromJson(
        json['explanation'] as Map<String, dynamic>,
      ),
      canvasSpec: Map<String, dynamic>.from(json['canvas_spec'] as Map),
      options: (json['options'] as List)
          .map((e) => PuzzleOption.fromJson(e as Map<String, dynamic>))
          .toList(),
      solution: PuzzleSolution.fromJson(
        json['solution'] as Map<String, dynamic>,
      ),
      accessibility: PuzzleAccessibility.fromJson(
        json['accessibility'] as Map<String, dynamic>,
      ),
    );
  }

  static DifficultyTier _parseTier(String raw) {
    return DifficultyTier.values.firstWhere(
      (t) => t.name.toUpperCase() == raw.toUpperCase(),
    );
  }

  static VisualPrimitive _parsePrimitive(String raw) {
    return VisualPrimitive.values.firstWhere((p) => p.name == raw);
  }

  static InteractionType _parseInteraction(String raw) {
    switch (raw) {
      case 'single_tap':
        return InteractionType.singleTap;
      case 'double_tap':
        return InteractionType.doubleTap;
      case 'sequential_pair':
        return InteractionType.sequentialPair;
      default:
        throw FormatException('Unsupported interaction type: $raw');
    }
  }
}

class PuzzlePack {
  final String schemaVersion;
  final String packId;
  final List<PuzzleItem> puzzles;

  const PuzzlePack({
    required this.schemaVersion,
    required this.packId,
    required this.puzzles,
  });

  factory PuzzlePack.fromJsonString(String rawJson) {
    final map = jsonDecode(rawJson) as Map<String, dynamic>;
    return PuzzlePack(
      schemaVersion: map['schema_version'] as String,
      packId: map['pack_id'] as String,
      puzzles: (map['puzzles'] as List)
          .map((e) => PuzzleItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class PuzzleValidationResult {
  final bool isCorrect;
  final bool isCompleteInput;
  final String reason;

  const PuzzleValidationResult({
    required this.isCorrect,
    required this.isCompleteInput,
    required this.reason,
  });
}

/// Validates player 1-2 tap selections and structural puzzle invariants.
class PuzzleValidator {
  const PuzzleValidator();

  PuzzleValidationResult validateAnswer({
    required PuzzleItem puzzle,
    required List<String> selectedOptionIds,
    bool isDoubleTapConfirmed = false,
  }) {
    switch (puzzle.interaction) {
      case InteractionType.singleTap:
        if (selectedOptionIds.isEmpty) {
          return const PuzzleValidationResult(
            isCorrect: false,
            isCompleteInput: false,
            reason: 'no_selection',
          );
        }
        final match =
            selectedOptionIds.length == 1 &&
            puzzle.solution.expectedOptionIds.length == 1 &&
            selectedOptionIds.first == puzzle.solution.expectedOptionIds.first;
        return PuzzleValidationResult(
          isCorrect: match,
          isCompleteInput: true,
          reason: match ? 'solved' : 'wrong_option',
        );

      case InteractionType.doubleTap:
        if (selectedOptionIds.isEmpty || !isDoubleTapConfirmed) {
          return const PuzzleValidationResult(
            isCorrect: false,
            isCompleteInput: false,
            reason: 'awaiting_double_tap',
          );
        }
        final match =
            selectedOptionIds.length == 1 &&
            puzzle.solution.expectedOptionIds.length == 1 &&
            selectedOptionIds.first == puzzle.solution.expectedOptionIds.first;
        return PuzzleValidationResult(
          isCorrect: match,
          isCompleteInput: true,
          reason: match ? 'solved' : 'wrong_option',
        );

      case InteractionType.sequentialPair:
        if (selectedOptionIds.length < 2) {
          return const PuzzleValidationResult(
            isCorrect: false,
            isCompleteInput: false,
            reason: 'awaiting_second_tap',
          );
        }
        final expected = puzzle.solution.expectedOptionIds;
        if (selectedOptionIds.length != expected.length) {
          return const PuzzleValidationResult(
            isCorrect: false,
            isCompleteInput: true,
            reason: 'arity_mismatch',
          );
        }
        bool match;
        if (puzzle.solution.orderSensitive) {
          match = true;
          for (var i = 0; i < expected.length; i++) {
            if (selectedOptionIds[i] != expected[i]) {
              match = false;
              break;
            }
          }
        } else {
          match =
              selectedOptionIds.toSet().containsAll(expected) &&
              expected.toSet().containsAll(selectedOptionIds);
        }
        return PuzzleValidationResult(
          isCorrect: match,
          isCompleteInput: true,
          reason: match ? 'solved' : 'wrong_pair',
        );
    }
  }

  /// Verifies structural integrity, accessibility compliance, and option mapping.
  bool verifyStructuralValidity(PuzzleItem puzzle) {
    if (!puzzle.accessibility.nonColorDifferentiator) return false;
    if (puzzle.accessibility.minTouchDp < 48) return false;
    if (!puzzle.solution.uniqueSolutionVerified) return false;
    if (puzzle.prompt.en.trim().isEmpty || puzzle.prompt.id.trim().isEmpty) {
      return false;
    }
    if (puzzle.hint.en.trim().isEmpty || puzzle.hint.id.trim().isEmpty) {
      return false;
    }
    if (puzzle.explanation.en.trim().isEmpty ||
        puzzle.explanation.id.trim().isEmpty) {
      return false;
    }
    final expectedArity = puzzle.interaction == InteractionType.sequentialPair
        ? 2
        : 1;
    if (puzzle.solution.expectedOptionIds.length != expectedArity) {
      return false;
    }
    final optionIds = puzzle.options.map((o) => o.optionId).toSet();
    if (optionIds.length != puzzle.options.length) return false;
    for (final expected in puzzle.solution.expectedOptionIds) {
      if (!optionIds.contains(expected)) return false;
    }
    return true;
  }
}
