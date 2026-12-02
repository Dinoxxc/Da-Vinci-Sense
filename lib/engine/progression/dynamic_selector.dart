import '../prng/split_mix_64.dart';
import '../puzzle/puzzle_models.dart';

class SelectionEpisode {
  final String puzzleId;
  final String codexId;
  final VisualPrimitive primitive;
  final DifficultyTier tier;

  const SelectionEpisode({
    required this.puzzleId,
    required this.codexId,
    required this.primitive,
    required this.tier,
  });
}

class ScoredCandidate {
  final PuzzleItem puzzle;
  final double score;

  const ScoredCandidate({required this.puzzle, required this.score});
}

/// Dynamic puzzle selector (F-01..F-06) with full double precision,
/// >= 15-episode anti-repeat window, primitive rotation, and deterministic PRNG.
class DynamicSelector {
  static const int antiRepeatWindow = 15;

  const DynamicSelector();

  PuzzleItem? selectNext({
    required List<PuzzleItem> candidates,
    required List<SelectionEpisode> recentHistory,
    required DifficultyTier preferredTier,
    required SplitMix64 prng,
  }) {
    if (candidates.isEmpty) return null;

    final window = recentHistory.length > antiRepeatWindow
        ? recentHistory.sublist(recentHistory.length - antiRepeatWindow)
        : recentHistory;
    final recentIds = window.map((e) => e.puzzleId).toSet();
    final lastPrimitive = window.isNotEmpty ? window.last.primitive : null;
    final recentPrimitives = window.length >= 3
        ? window.sublist(window.length - 3).map((e) => e.primitive).toSet()
        : window.map((e) => e.primitive).toSet();

    final scored = <ScoredCandidate>[];
    for (final p in candidates) {
      var score = 0.0;

      // Hard anti-repeat penalty for last 15 episodes
      if (recentIds.contains(p.id)) {
        score -= 1000.0;
      }

      // Primitive diversity rotation
      if (lastPrimitive != null && p.primitive == lastPrimitive) {
        score -= 15.0;
      } else if (recentPrimitives.contains(p.primitive)) {
        score -= 5.0;
      } else {
        score += 10.0;
      }

      // Tier proximity (F-01 continuous double precision)
      final tierDiff = (p.tier.index - preferredTier.index).abs();
      score += 20.0 - (4.0 * tierDiff);

      // Deterministic SplitMix64 tie-breaking jitter
      score += prng.nextDouble() * 0.5;

      scored.add(ScoredCandidate(puzzle: p, score: score));
    }

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.first.puzzle;
  }
}
