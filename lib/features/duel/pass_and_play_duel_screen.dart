import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/audio_controller.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/florentine_widgets.dart';
import '../../engine/sense_engine.dart';
import '../app_state/app_providers.dart';
import '../experiment_player/primitive_painter.dart';

enum _DuelPhase { readyP1, playingP1, handoffP2, playingP2, results }

/// Offline 2-Player Pass & Play Duel (5 identical studies per match, zero server).
class PassAndPlayDuelScreen extends ConsumerStatefulWidget {
  const PassAndPlayDuelScreen({super.key});

  @override
  ConsumerState<PassAndPlayDuelScreen> createState() =>
      _PassAndPlayDuelScreenState();
}

class _PassAndPlayDuelScreenState extends ConsumerState<PassAndPlayDuelScreen> {
  static const int _roundCount = 5;
  static const List<String> _duelTemplates = [
    'tpl_num_poly_seq',
    'tpl_geo_multi_attr',
    'tpl_col_pattern_rule',
    'tpl_sym_astro_cycle',
    'tpl_num_matrix_3x3',
    'tpl_geo_side_prog',
    'tpl_let_mirror_pair',
    'tpl_scl_double_pan',
    'tpl_col_matrix_diag',
  ];

  late List<PuzzleItem> _puzzles;
  _DuelPhase _phase = _DuelPhase.readyP1;
  int _roundIdx = 0;
  int _p1Score = 0;
  int _p2Score = 0;
  int _p1Ms = 0;
  int _p2Ms = 0;
  DateTime _turnStart = DateTime.now();

  @override
  void initState() {
    super.initState();
    _generateMatch();
  }

  void _generateMatch() {
    final engine = ref.read(senseEngineProvider);
    final rng = math.Random();
    final baseSeed = rng.nextInt(900000) + 100000;
    _puzzles = List.generate(_roundCount, (i) {
      final tpl = _duelTemplates[(baseSeed + i) % _duelTemplates.length];
      final tier = DifficultyTier.values[(i + 1).clamp(1, 5)];
      return engine.proceduralGenerator
          .generate(
            seed: baseSeed + i * 7919,
            tier: tier,
            forcedTemplateId: tpl,
          )
          .puzzle;
    });
    _phase = _DuelPhase.readyP1;
    _roundIdx = 0;
    _p1Score = 0;
    _p2Score = 0;
    _p1Ms = 0;
    _p2Ms = 0;
  }

  void _startPlayerTurn(_DuelPhase playPhase) {
    unawaited(ref.read(audioControllerProvider).playSfx('sfx_page_turn.wav'));
    setState(() {
      _phase = playPhase;
      _roundIdx = 0;
      _turnStart = DateTime.now();
    });
  }

  void _handleOptionTap(String optionId) {
    final engine = ref.read(senseEngineProvider);
    final settings = ref.read(appSettingsProvider);
    final audio = ref.read(audioControllerProvider);
    final puzzle = _puzzles[_roundIdx];
    final res = engine.puzzleValidator.validateAnswer(
      puzzle: puzzle,
      selectedOptionIds: [optionId],
    );

    if (res.isCorrect) {
      if (settings.hapticsEnabled) HapticFeedback.lightImpact();
      unawaited(audio.playSfx('sfx_correct.wav'));
      if (_phase == _DuelPhase.playingP1) {
        _p1Score++;
      } else {
        _p2Score++;
      }
    } else {
      if (settings.hapticsEnabled) HapticFeedback.mediumImpact();
      unawaited(audio.playSfx('sfx_wrong.wav'));
    }

    if (_roundIdx + 1 < _roundCount) {
      setState(() => _roundIdx++);
    } else {
      final elapsed = DateTime.now().difference(_turnStart).inMilliseconds;
      setState(() {
        if (_phase == _DuelPhase.playingP1) {
          _p1Ms = elapsed;
          _phase = _DuelPhase.handoffP2;
        } else {
          _p2Ms = elapsed;
          _phase = _DuelPhase.results;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final isId = settings.localeCode == 'id';

    return Scaffold(
      body: ParchmentBackdrop(
        mode: settings.themeMode,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TouchLink(
                      onTap: () => context.pop(),
                      child: Text(
                        isId ? '<- Keluar' : '<- Leave',
                        style: TextStyle(
                          fontFamily: 'CormorantGaramond',
                          fontStyle: FontStyle.italic,
                          fontSize: 16,
                          color: p.inkSecondary,
                        ),
                      ),
                    ),
                    Text(
                      'PASS & PLAY DUEL',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(child: _buildPhaseBody(context, p, isId)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhaseBody(BuildContext context, DvsPalette p, bool isId) {
    switch (_phase) {
      case _DuelPhase.readyP1:
        return _buildInterstitial(
          context,
          p,
          eyebrow: 'DUEL · 5 STUDIES',
          title: isId ? 'Giliran Pemain I' : 'Player I Ready',
          subtitle: isId
              ? 'Selesaikan 5 eksperimen identik seakurat dan secepat mungkin. Setelah selesai, serahkan perangkat ke Pemain II.'
              : 'Solve 5 identical studies as accurately and swiftly as you can. Then pass the device to Player II.',
          cta: isId ? 'Mulai Pemain I ->' : 'Begin Player I ->',
          onTap: () => _startPlayerTurn(_DuelPhase.playingP1),
        );

      case _DuelPhase.handoffP2:
        return _buildInterstitial(
          context,
          p,
          eyebrow: isId ? 'PEMAIN I SELESAI' : 'PLAYER I COMPLETE',
          title: isId ? 'Serahkan ke Pemain II' : 'Pass to Player II',
          subtitle: isId
              ? 'Skor Pemain I telah dikunci secara rahasia. Pemain II akan menghadapi 5 eksperimen yang sama persis.'
              : 'Player I\'s record is sealed. Player II will now face the exact same 5 studies.',
          cta: isId ? 'Mulai Pemain II ->' : 'Begin Player II ->',
          onTap: () => _startPlayerTurn(_DuelPhase.playingP2),
        );

      case _DuelPhase.playingP1:
      case _DuelPhase.playingP2:
        final puzzle = _puzzles[_roundIdx];
        final activePlayer = _phase == _DuelPhase.playingP1
            ? (isId ? 'PEMAIN I' : 'PLAYER I')
            : (isId ? 'PEMAIN II' : 'PLAYER II');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  activePlayer,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: p.accentSecondary),
                ),
                Text(
                  '${_roundIdx + 1} / $_roundCount',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Directionality(
              textDirection: TextDirection.ltr,
              child: SizedBox(
                height: 152,
                child: CustomPaint(
                  size: Size.infinite,
                  painter: PrimitiveCanvasPainter(puzzle: puzzle, palette: p),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Column(
                children: [
                  for (var row = 0; row < 2; row++) ...[
                    if (row > 0) const SizedBox(height: 12),
                    Expanded(
                      child: Row(
                        children: [
                          for (var col = 0; col < 2; col++) ...[
                            if (col > 0) const SizedBox(width: 12),
                            Expanded(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => _handleOptionTap(
                                  puzzle.options[row * 2 + col].optionId,
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: p.bgSurface.withValues(alpha: 0.78),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: p.borderHairline,
                                      width: 1.0,
                                    ),
                                  ),
                                  child: CustomPaint(
                                    size: Size.infinite,
                                    painter: OptionTilePainter(
                                      puzzle: puzzle,
                                      option: puzzle.options[row * 2 + col],
                                      palette: p,
                                      localeCode: isId ? 'id' : 'en',
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );

      case _DuelPhase.results:
        final p1Sec = (_p1Ms / 1000).toStringAsFixed(1);
        final p2Sec = (_p2Ms / 1000).toStringAsFixed(1);
        final String verdict;
        if (_p1Score > _p2Score || (_p1Score == _p2Score && _p1Ms < _p2Ms)) {
          verdict = isId ? 'Pemain I Unggul' : 'Player I Prevails';
        } else if (_p2Score > _p1Score ||
            (_p1Score == _p2Score && _p2Ms < _p1Ms)) {
          verdict = isId ? 'Pemain II Unggul' : 'Player II Prevails';
        } else {
          verdict = isId ? 'Seimbang Sempurna' : 'Equal Minds · Draw';
        }

        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'DUEL VERDICT',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: p.accentSecondary),
              ),
              const SizedBox(height: 10),
              Text(
                verdict,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displayLarge
                    ?.copyWith(fontSize: 32),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ManuscriptCard(
                      palette: p,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            isId ? 'PEMAIN I' : 'PLAYER I',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$_p1Score / $_roundCount',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          Text(
                            '${p1Sec}s',
                            style: TextStyle(
                              fontFamily: 'CormorantGaramond',
                              fontStyle: FontStyle.italic,
                              fontSize: 15,
                              color: p.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ManuscriptCard(
                      palette: p,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            isId ? 'PEMAIN II' : 'PLAYER II',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$_p2Score / $_roundCount',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          Text(
                            '${p2Sec}s',
                            style: TextStyle(
                              fontFamily: 'CormorantGaramond',
                              fontStyle: FontStyle.italic,
                              fontSize: 15,
                              color: p.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: FlorentineButton(
                  palette: p,
                  label: isId
                      ? 'Duel Baru (5 Soal) ->'
                      : 'New Duel (5 Studies) ->',
                  onPressed: () => setState(_generateMatch),
                ),
              ),
            ],
          ),
        );
    }
  }

  Widget _buildInterstitial(
    BuildContext context,
    DvsPalette p, {
    required String eyebrow,
    required String title,
    required String subtitle,
    required String cta,
    required VoidCallback onTap,
  }) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            eyebrow,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: p.accentSecondary),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displayLarge
                ?.copyWith(fontSize: 32),
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'CormorantGaramond',
              fontStyle: FontStyle.italic,
              fontSize: 16,
              height: 1.45,
              color: p.inkSecondary,
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: 240,
            child: FlorentineButton(palette: p, label: cta, onPressed: onTap),
          ),
        ],
      ),
    );
  }
}
