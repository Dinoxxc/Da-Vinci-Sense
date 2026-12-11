import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/assets/dvs_assets.dart';
import '../../core/audio/audio_controller.dart';
import '../../core/router/app_router.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/florentine_widgets.dart';
import '../../engine/sense_engine.dart';
import '../../l10n/app_localizations.dart';
import '../app_state/app_providers.dart';
import '../app_state/session_coordinator.dart';

/// Hub 3 — Rotatable 4-Mode Astrolabe Dial & 9-Star Mastery Trials Constellation (v1.2.0).
class InfinitumScreen extends ConsumerStatefulWidget {
  const InfinitumScreen({super.key});

  @override
  ConsumerState<InfinitumScreen> createState() => _InfinitumScreenState();
}

class _InfinitumScreenState extends ConsumerState<InfinitumScreen>
    with SingleTickerProviderStateMixin {
  int _episodeCounter = 1;
  int _modeIndex = 0; // 0: Zen, 1: Endless, 2: Madness, 3: Trials
  int _zenDepthIndex = 0; // 0: Novice, 1: Scholar, 2: Master
  double _dialAngleDeg = 0;
  double _dragStartPointerDeg = 0;
  double _dragStartDialDeg = 0;
  bool _trialsOverlayOpen = false;

  late final AnimationController _snapController;
  late Animation<double> _snapAnim;

  @override
  void initState() {
    super.initState();
    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _snapAnim = AlwaysStoppedAnimation<double>(_dialAngleDeg);
    _snapController.addListener(() {
      setState(() => _dialAngleDeg = _snapAnim.value);
    });
  }

  @override
  void dispose() {
    _snapController.dispose();
    super.dispose();
  }

  Future<SessionPuzzleLoader> _loader() async {
    return SessionPuzzleLoader(
      engine: ref.read(senseEngineProvider),
      db: ref.read(databaseProvider),
      installSalt: ref.read(appSettingsProvider).installSalt,
    );
  }

  Future<void> _launchPayload(
    ActiveExperimentPayload payload,
    BgmMood mood,
  ) async {
    unawaited(ref.read(audioControllerProvider).playBgm(mood));
    unawaited(
      ref.read(audioControllerProvider).vibrate(DvsHapticPattern.sealClick),
    );
    unawaited(ref.read(audioControllerProvider).playSfx('sfx_page_turn.wav'));
    if (mounted) {
      context.push(
        '/play',
        extra: {'sessionKind': PlaySessionKind.infinitum, 'payload': payload},
      );
    }
  }

  Future<void> _launchSelectedMode() async {
    if (_modeIndex == 3) {
      setState(() => _trialsOverlayOpen = true);
      return;
    }
    final loader = await _loader();
    final (modeKey, mood, tier) = switch (_modeIndex) {
      0 => (
        'zen',
        BgmMood.zen,
        switch (_zenDepthIndex) {
          0 => DifficultyTier.t2,
          1 => DifficultyTier.t5,
          _ => DifficultyTier.t8,
        },
      ),
      1 => ('infinite_mixed', BgmMood.goldenRatio, DifficultyTier.t2),
      _ => ('brain_madness', BgmMood.madness, DifficultyTier.t7),
    };
    final payload = loader.loadNextInfinitum(
      mode: modeKey,
      episodeCounter: _episodeCounter++,
      tier: tier,
    );
    await _launchPayload(payload, mood);
  }

  Future<void> _launchFinalEnigma(int stage) async {
    final loader = await _loader();
    final payload = loader.loadFinalEnigmaStage(stage);
    await _launchPayload(payload, BgmMood.enigma);
  }

  Future<void> _launchTrialPrimitive(int primitiveIndex) async {
    setState(() => _trialsOverlayOpen = false);
    final loader = await _loader();
    final payload = loader.loadNextInfinitum(
      mode: 'mastery_trial_$primitiveIndex',
      episodeCounter: _episodeCounter++,
      tier: DifficultyTier.t4,
    );
    await _launchPayload(payload, BgmMood.canon);
  }

  void _animateDialTo(double targetDeg, int targetModeIdx) {
    final normalized = ((targetModeIdx % 4) + 4) % 4;
    if (normalized != _modeIndex) {
      unawaited(HapticFeedback.selectionClick());
    }
    _modeIndex = normalized;
    _snapAnim = Tween<double>(begin: _dialAngleDeg, end: targetDeg).animate(
      CurvedAnimation(parent: _snapController, curve: Curves.easeOutCubic),
    );
    _snapController.forward(from: 0);
  }

  void _selectModeTap(int idx) {
    unawaited(
      ref.read(audioControllerProvider).vibrate(DvsHapticPattern.detent),
    );
    final targetMod = -idx * 90.0;
    final diff = ((((targetMod - _dialAngleDeg) % 360) + 540) % 360) - 180;
    _animateDialTo(_dialAngleDeg + diff, idx);
  }

  double _pointerAngleDeg(Offset localPos, double size) {
    final dx = localPos.dx - size / 2;
    final dy = localPos.dy - size / 2;
    return math.atan2(dy, dx) * (180 / math.pi);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final l10n = AppLocalizations.of(context)!;
    final isId = settings.localeCode == 'id';

    final modes = [
      (
        'Zen',
        isId ? 'Kontemplasi Zen' : 'Zen Contemplation',
        isId
            ? 'Tanpa jam, tanpa penalti, nol gangguan.'
            : 'No clock, no penalties, zero interruptions.',
        DvsAssets.infinitumModes['zen']!,
        isId ? 'Mulai' : 'Begin',
      ),
      (
        'Endless',
        isId ? 'Pendakian Tanpa Batas' : 'Endless Ascent',
        isId
            ? 'Kesulitan naik alami mengikuti ketajamanmu.'
            : 'Difficulty rises naturally as you solve.',
        DvsAssets.infinitumModes['endless']!,
        isId ? 'Mulai' : 'Begin',
      ),
      (
        'Madness',
        'Brain Madness',
        isId
            ? 'Tiga kesalahan mengakhiri sesi. Kejar rekor tertinggi.'
            : 'Three mistakes end the run. Pure focus for the highest streak.',
        DvsAssets.infinitumModes['madness']!,
        isId ? 'Uji' : 'Challenge',
      ),
      (
        'Trials',
        'Mastery Trials',
        isId ? 'Sembilan ujian hukum visual (50 soal/Trial).' : 'Nine primitive gauntlets (50 studies each) for the Mastery Laurels.',
        DvsAssets.infinitumModes['trials']!,
        isId ? 'Masuk' : 'Enter',
      ),
    ];

    final activeMode = modes[_modeIndex];

    return PopScope(
      canPop: !_trialsOverlayOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _trialsOverlayOpen) {
          setState(() => _trialsOverlayOpen = false);
        }
      },
      child: Scaffold(
        body: ParchmentBackdrop(
          mode: settings.themeMode,
          child: SafeArea(
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(26, 20, 26, 24),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TouchLink(
                            onTap: () => context.safePop(),
                            child: Text(
                              '<- ${l10n.navAtelier}',
                              style: TextStyle(
                                fontFamily: 'CormorantGaramond',
                                fontStyle: FontStyle.italic,
                                fontSize: 16,
                                color: p.inkSecondary,
                              ),
                            ),
                          ),
                          Text(
                            'GAME MODES',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                      Text(
                        l10n.hubInfinitum,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (var i = 0; i < modes.length; i++)
                            GestureDetector(
                              onTap: () => _selectModeTap(i),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                  horizontal: 4,
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border(
                                      bottom: BorderSide(
                                        color: _modeIndex == i
                                            ? p.inkPrimary
                                            : Colors.transparent,
                                        width: 1.0,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    modes[i].$1,
                                    style: TextStyle(
                                      fontFamily: 'CormorantGaramond',
                                      fontStyle: _modeIndex == i
                                          ? FontStyle.normal
                                          : FontStyle.italic,
                                      fontWeight: _modeIndex == i
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      fontSize: 16.5,
                                      color: _modeIndex == i
                                          ? p.inkPrimary
                                          : p.inkSecondary.withValues(
                                              alpha: 0.6,
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Interactive Rotatable Astrolabe Dial (224x224)
                      GestureDetector(
                        onPanStart: (details) {
                          _snapController.stop();
                          _dragStartPointerDeg = _pointerAngleDeg(
                            details.localPosition,
                            224,
                          );
                          _dragStartDialDeg = _dialAngleDeg;
                        },
                        onPanUpdate: (details) {
                          final cur = _pointerAngleDeg(
                            details.localPosition,
                            224,
                          );
                          var delta = cur - _dragStartPointerDeg;
                          if (delta > 180) delta -= 360;
                          if (delta < -180) delta += 360;
                          final nextAngle = _dragStartDialDeg + delta;
                          final nearest =
                              ((-nextAngle / 90).round() % 4 + 4) % 4;
                          if (nearest != _modeIndex) {
                            unawaited(HapticFeedback.selectionClick());
                          }
                          setState(() {
                            _dialAngleDeg = nextAngle;
                            _modeIndex = nearest;
                          });
                        },
                        onPanEnd: (_) {
                          final snappedStep = (_dialAngleDeg / 90).round();
                          _animateDialTo(snappedStep * 90.0, -snappedStep);
                        },
                        child: SizedBox(
                          width: 224,
                          height: 224,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CustomPaint(
                                size: const Size(224, 224),
                                painter: _AstrolabePointerPainter(
                                  inkColor: p.inkPrimary,
                                ),
                              ),
                              Transform.rotate(
                                angle: _dialAngleDeg * (math.pi / 180),
                                child: CustomPaint(
                                  size: const Size(224, 224),
                                  painter: _AstrolabeDialRingPainter(
                                    inkColor: p.inkPrimary,
                                    fillColor: p.bgCanvas,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: _launchSelectedMode,
                                child: Container(
                                  width: 108,
                                  height: 108,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: p.inkPrimary.withValues(
                                        alpha: 0.52,
                                      ),
                                      width: 1.0,
                                    ),
                                    gradient: RadialGradient(
                                      colors: [
                                        p.bgCanvas.withValues(alpha: 0.55),
                                        p.bgSurface.withValues(alpha: 0.25),
                                      ],
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SvgPicture.asset(
                                        activeMode.$4,
                                        width: 36,
                                        height: 36,
                                        colorFilter: ColorFilter.mode(
                                          p.inkPrimary,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        activeMode.$5,
                                        style: TextStyle(
                                          fontFamily: 'CormorantGaramond',
                                          fontStyle: FontStyle.italic,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16,
                                          color: p.inkPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        activeMode.$2,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontSize: 24),
                      ),
                      const SizedBox(height: 4),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 250),
                        child: Text(
                          activeMode.$3,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontFamily: 'CormorantGaramond',
                                fontStyle: FontStyle.italic,
                                fontSize: 14.5,
                              ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (_modeIndex == 0)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (final (idx, label) in [
                              (0, 'Novice'),
                              (1, 'Scholar'),
                              (2, 'Master'),
                            ])
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _zenDepthIndex = idx),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      border: Border(
                                        bottom: BorderSide(
                                          color: _zenDepthIndex == idx
                                              ? p.inkPrimary
                                              : Colors.transparent,
                                          width: 1.0,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      label,
                                      style: TextStyle(
                                        fontFamily: 'CormorantGaramond',
                                        fontStyle: _zenDepthIndex == idx
                                            ? FontStyle.normal
                                            : FontStyle.italic,
                                        fontWeight: _zenDepthIndex == idx
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                        fontSize: 15,
                                        color: _zenDepthIndex == idx
                                            ? p.inkPrimary
                                            : p.inkSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        )
                      else if (_modeIndex == 3)
                        TouchLink(
                          onTap: () =>
                              setState(() => _trialsOverlayOpen = true),
                          child: Text(
                            isId
                                ? '0 / 9 Laurels Diraih ->'
                                : '0 / 9 Laurels Claimed ->',
                            style: TextStyle(
                              fontFamily: 'CormorantGaramond',
                              fontStyle: FontStyle.italic,
                              fontSize: 14.5,
                              color: p.accentSecondary,
                            ),
                          ),
                        )
                      else
                        Text(
                          _modeIndex == 1
                              ? (isId
                                    ? 'Mulai dari Tier I · Adaptif naik'
                                    : 'Starts at Tier I · Adapts upward')
                              : (isId
                                    ? '3 Kesalahan · Rekor Streak'
                                    : '3 Mistakes · Personal Best Streak'),
                          style: TextStyle(
                            fontFamily: 'CormorantGaramond',
                            fontStyle: FontStyle.italic,
                            fontSize: 14,
                            color: p.accentSecondary,
                          ),
                        ),
                      const Spacer(),
                      Divider(
                        height: 1,
                        thickness: 0.7,
                        color: p.borderHairline.withValues(alpha: 0.6),
                      ),
                      const SizedBox(height: 10),
                      SvgPicture.asset(
                        'assets/symbols/act_and_enigma/seal_enigma_final.svg',
                        width: 26,
                        height: 26,
                        colorFilter: ColorFilter.mode(
                          p.inkPrimary,
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Final Enigma',
                        style: TextStyle(
                          fontFamily: 'CormorantGaramond',
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                          color: p.inkPrimary,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (final stage in [1, 2, 3])
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              child: TouchLink(
                                onTap: () => _launchFinalEnigma(stage),
                                child: Text(
                                  'Gate ${toRoman(stage)}',
                                  style: TextStyle(
                                    fontFamily: 'CormorantGaramond',
                                    fontStyle: FontStyle.italic,
                                    fontSize: 15.5,
                                    color: p.inkPrimary,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TouchLink(
                            onTap: () => context.push('/challenge-code'),
                            child: Text(
                              l10n.infinitumChallengeCode,
                              style: TextStyle(
                                fontFamily: 'CormorantGaramond',
                                fontStyle: FontStyle.italic,
                                fontSize: 14.5,
                                color: p.accentSecondary,
                              ),
                            ),
                          ),
                          Text(
                            '  ·  ',
                            style: TextStyle(color: p.inkSecondary),
                          ),
                          TouchLink(
                            onTap: () => context.push('/duel'),
                            child: Text(
                              '${l10n.infinitumDuel} ->',
                              style: TextStyle(
                                fontFamily: 'CormorantGaramond',
                                fontStyle: FontStyle.italic,
                                fontSize: 14.5,
                                color: p.accentSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (_trialsOverlayOpen)
                  _TrialsConstellationOverlay(
                    palette: p,
                    isIndonesian: isId,
                    onClose: () => setState(() => _trialsOverlayOpen = false),
                    onSelectTrial: _launchTrialPrimitive,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TrialsConstellationOverlay extends StatelessWidget {
  final DvsPalette palette;
  final bool isIndonesian;
  final VoidCallback onClose;
  final void Function(int primitiveIndex) onSelectTrial;

  const _TrialsConstellationOverlay({
    required this.palette,
    required this.isIndonesian,
    required this.onClose,
    required this.onSelectTrial,
  });

  static const _trialNames = [
    'Geometry',
    'Letters',
    'Numbers',
    'Color',
    'Typography',
    'Symbols',
    'Graphs',
    'Scales',
    'Rhythm',
  ];

  static const _coords = [
    (0.18, 0.06),
    (0.68, 0.12),
    (0.34, 0.25),
    (0.75, 0.33),
    (0.14, 0.44),
    (0.56, 0.54),
    (0.76, 0.68),
    (0.20, 0.72),
    (0.48, 0.85),
  ];

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: palette.bgCanvas.withValues(alpha: 0.96),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TouchLink(
                  onTap: onClose,
                  child: Text(
                    '<- Infinitum',
                    style: TextStyle(
                      fontFamily: 'CormorantGaramond',
                      fontStyle: FontStyle.italic,
                      fontSize: 16,
                      color: palette.inkSecondary,
                    ),
                  ),
                ),
                Text(
                  '0 / 9 LAURELS',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
            Text(
              'Mastery Trials',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(
              isIndonesian
                  ? 'Sembilan rasi hukum visual (50 studi per Trial)'
                  : 'Nine constellations of visual law (50 studies each)',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontFamily: 'CormorantGaramond',
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final h = constraints.maxHeight;
                  final pts = _coords
                      .map((c) => Offset(w * c.$1 + 26, h * c.$2 + 26))
                      .toList();
                  return Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _ConstellationLinesPainter(
                            points: pts,
                            inkColor: palette.inkPrimary,
                          ),
                        ),
                      ),
                      for (var i = 0; i < 9; i++)
                        Positioned(
                          left: (w * _coords[i].$1).clamp(0.0, w - 82),
                          top: (h * _coords[i].$2).clamp(0.0, h - 82),
                          child: GestureDetector(
                            onTap: () => onSelectTrial(i),
                            child: Column(
                              children: [
                                SvgPicture.asset(
                                  DvsAssets.masteryTrials[i],
                                  width: 52,
                                  height: 52,
                                  colorFilter: ColorFilter.mode(
                                    palette.inkPrimary,
                                    BlendMode.srcIn,
                                  ),
                                ),
                                Text(
                                  '${toRoman(i + 1)}. ${_trialNames[i]}',
                                  style: TextStyle(
                                    fontFamily: 'CormorantGaramond',
                                    fontStyle: FontStyle.italic,
                                    fontSize: 13.5,
                                    color: palette.inkPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConstellationLinesPainter extends CustomPainter {
  final List<Offset> points;
  final Color inkColor;

  const _ConstellationLinesPainter({
    required this.points,
    required this.inkColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final dashPaint = Paint()
      ..color = inkColor.withValues(alpha: 0.24)
      ..strokeWidth = 0.85
      ..style = PaintingStyle.stroke;

    for (var i = 1; i < points.length; i++) {
      final path = Path()
        ..moveTo(points[i - 1].dx, points[i - 1].dy)
        ..lineTo(points[i].dx, points[i].dy);
      for (final metric in path.computeMetrics()) {
        var d = 0.0;
        while (d < metric.length) {
          canvas.drawPath(
            metric.extractPath(d, (d + 3.5).clamp(0.0, metric.length)),
            dashPaint,
          );
          d += 7.5;
        }
      }
    }

    canvas.drawCircle(
      Offset(size.width / 2, size.height * 0.48),
      size.width * 0.38,
      Paint()
        ..color = inkColor.withValues(alpha: 0.10)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7,
    );
  }

  @override
  bool shouldRepaint(covariant _ConstellationLinesPainter oldDelegate) =>
      oldDelegate.inkColor != inkColor;
}

class _AstrolabePointerPainter extends CustomPainter {
  final Color inkColor;

  const _AstrolabePointerPainter({required this.inkColor});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final path = Path()
      ..moveTo(cx, 2)
      ..lineTo(cx - 5, 11)
      ..lineTo(cx + 5, 11)
      ..close();
    canvas.drawPath(path, Paint()..color = inkColor.withValues(alpha: 0.85));
  }

  @override
  bool shouldRepaint(covariant _AstrolabePointerPainter oldDelegate) =>
      oldDelegate.inkColor != inkColor;
}

class _AstrolabeDialRingPainter extends CustomPainter {
  final Color inkColor;
  final Color fillColor;

  const _AstrolabeDialRingPainter({
    required this.inkColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(
      c,
      98,
      Paint()
        ..color = inkColor.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
    canvas.drawCircle(
      c,
      84,
      Paint()
        ..color = inkColor.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7,
    );

    final angles = [-math.pi / 2, 0.0, math.pi / 2, math.pi];
    for (var i = 0; i < angles.length; i++) {
      final a = angles[i];
      final outer = Offset(c.dx + math.cos(a) * 98, c.dy + math.sin(a) * 98);
      final inner = Offset(c.dx + math.cos(a) * 84, c.dy + math.sin(a) * 84);
      canvas.drawLine(
        outer,
        inner,
        Paint()
          ..color = inkColor.withValues(alpha: i == 0 ? 0.9 : 0.45)
          ..strokeWidth = 1.0,
      );
      canvas.drawCircle(
        outer,
        i == 0 ? 4.5 : 3.5,
        Paint()..color = i == 0 ? inkColor : fillColor,
      );
      if (i != 0) {
        canvas.drawCircle(
          outer,
          3.5,
          Paint()
            ..color = inkColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AstrolabeDialRingPainter oldDelegate) =>
      oldDelegate.inkColor != inkColor || oldDelegate.fillColor != fillColor;
}
