import 'dart:convert';

import '../../engine/sense_engine.dart';

class CodexMetadata {
  final String codexId;
  final int act;
  final int order;
  final int experiments;
  final String sealId;
  final String fragmentId;
  final LocalizedText title;

  const CodexMetadata({
    required this.codexId,
    required this.act,
    required this.order,
    required this.experiments,
    required this.sealId,
    required this.fragmentId,
    required this.title,
  });

  factory CodexMetadata.fromJson(Map<String, dynamic> json) {
    return CodexMetadata(
      codexId: json['codex_id'] as String,
      act: json['act'] as int,
      order: json['order'] as int,
      experiments: json['experiments'] as int,
      sealId: json['seal_id'] as String,
      fragmentId: json['fragment_id'] as String,
      title: LocalizedText.fromJson(json['title'] as Map<String, dynamic>),
    );
  }
}

class MindPersonalityMetadata {
  final String id;
  final String dimension;
  final String orientation;
  final LocalizedText title;

  const MindPersonalityMetadata({
    required this.id,
    required this.dimension,
    required this.orientation,
    required this.title,
  });

  factory MindPersonalityMetadata.fromJson(Map<String, dynamic> json) {
    return MindPersonalityMetadata(
      id: json['id'] as String,
      dimension: json['dimension'] as String,
      orientation: json['orientation'] as String,
      title: LocalizedText.fromJson(json['title'] as Map<String, dynamic>),
    );
  }
}

/// Parses and validates bundled puzzle packs and registries without UI dependencies.
class BundledPackRepository {
  final PuzzlePack puzzlePack;
  final List<CodexMetadata> codices;
  final List<MindPersonalityMetadata> personalities;

  BundledPackRepository({
    required this.puzzlePack,
    required this.codices,
    required this.personalities,
  });

  factory BundledPackRepository.fromJsonStrings({
    required String puzzlePackJson,
    required String codexRegistryJson,
    required String personalitiesJson,
    PuzzleValidator validator = const PuzzleValidator(),
  }) {
    final pack = PuzzlePack.fromJsonString(puzzlePackJson);
    for (final p in pack.puzzles) {
      if (!validator.verifyStructuralValidity(p)) {
        throw FormatException('Invalid puzzle structure: ${p.id}');
      }
    }

    final codexMap = jsonDecode(codexRegistryJson) as Map<String, dynamic>;
    final codices = (codexMap['codices'] as List)
        .map((e) => CodexMetadata.fromJson(e as Map<String, dynamic>))
        .toList();

    final mindMap = jsonDecode(personalitiesJson) as Map<String, dynamic>;
    final personalities = (mindMap['personalities'] as List)
        .map((e) => MindPersonalityMetadata.fromJson(e as Map<String, dynamic>))
        .toList();

    return BundledPackRepository(
      puzzlePack: pack,
      codices: codices,
      personalities: personalities,
    );
  }

  PuzzleItem? getPuzzleById(String id) {
    for (final p in puzzlePack.puzzles) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<CodexMetadata> getCodicesForAct(int act) {
    return codices.where((c) => c.act == act).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }

  MindPersonalityMetadata? getPersonalityById(String id) {
    for (final p in personalities) {
      if (p.id == id) return p;
    }
    return null;
  }
}
