import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/audio_controller.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/florentine_widgets.dart';
import '../../l10n/app_localizations.dart';

class FtueScreen extends ConsumerStatefulWidget {
  const FtueScreen({super.key});

  @override
  ConsumerState<FtueScreen> createState() => _FtueScreenState();
}

class _FtueScreenState extends ConsumerState<FtueScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbitController;
  bool _entering = false;
  bool _miniSolved = false;
  bool _miniWrong = false;

  Future<void> _tapMiniOption(int sides) async {
    if (_miniSolved || _entering) return;
    final audio = ref.read(audioControllerProvider);
    final settings = ref.read(appSettingsProvider);
    if (sides == 6) {
      if (settings.hapticsEnabled) HapticFeedback.mediumImpact();
      unawaited(audio.playSfx('sfx_correct.wav'));
      setState(() {
        _miniSolved = true;
        _miniWrong = false;
      });
      await Future<void>.delayed(const Duration(milliseconds: 680));
      if (mounted) await _enterAtelier();
    } else {
      if (settings.hapticsEnabled) HapticFeedback.lightImpact();
      unawaited(audio.playSfx('sfx_wrong.wav'));
      setState(() => _miniWrong = true);
    }
  }

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 140),
    )..repeat();
  }

  @override
  void dispose() {
    _orbitController.dispose();
    super.dispose();
  }

  Future<void> _enterAtelier() async {
    if (_entering) return;
    _entering = true;
    unawaited(ref.read(audioControllerProvider).playSfx('sfx_page_turn.wav'));
    unawaited(ref.read(audioControllerProvider).playBgm(BgmMood.atelier));
    await ref.read(appSettingsProvider.notifier).completeFtue();
    if (mounted) {
      context.go('/quick-play');
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: ParchmentBackdrop(
        mode: settings.themeMode,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 40).clamp(0.0, 2000.0),
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'NOTEBOOK I · FLORENCE',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          Text(
                            'f. 120',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontFamily: 'CormorantGaramond',
                                  fontStyle: FontStyle.italic,
                                ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      RotationTransition(
                        turns: _orbitController,
                        child: SvgPicture.asset(
                          'assets/branding/hero_sacred_geometry.svg',
                          width: constraints.maxHeight < 620 ? 96 : 128,
                          height: constraints.maxHeight < 620 ? 96 : 128,
                          colorFilter:
                              settings.themeMode == AppThemeMode.renaissance
                              ? null
                              : ColorFilter.mode(p.inkPrimary, BlendMode.srcIn),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.appName,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.displayLarge
                            ?.copyWith(fontSize: 34),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.tagline,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: p.accentSecondary,
                          fontStyle: FontStyle.italic,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Interactive 3-second "Aha!" Mini-Study (3 -> 4 -> 5 -> ?)
                      ManuscriptCard(
                        palette: p,
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                        child: Column(
                          children: [
                            Text(
                              _miniSolved
                                  ? (settings.localeCode == 'id'
                                        ? 'AHA! 3 -> 4 -> 5 -> 6 SISI'
                                        : 'AHA! 3 -> 4 -> 5 -> 6 SIDES')
                                  : (settings.localeCode == 'id'
                                        ? 'STUDI PERTAMA · AMATI POLANYA'
                                        : 'FIRST STUDY · OBSERVE THE LAW'),
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: _miniSolved
                                        ? p.stateCorrect
                                        : p.accentSecondary,
                                    fontSize: 9,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 48,
                              width: double.infinity,
                              child: CustomPaint(
                                size: Size.infinite,
                                painter: _FtueMiniSequencePainter(
                                  palette: p,
                                  solved: _miniSolved,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (final sides in [4, 6, 8]) ...[
                                  if (sides != 4) const SizedBox(width: 10),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(10),
                                    onTap: () => _tapMiniOption(sides),
                                    child: Container(
                                      width: 58,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: p.bgCanvas.withValues(
                                          alpha: 0.85,
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: _miniSolved && sides == 6
                                              ? p.stateCorrect
                                              : p.borderHairline,
                                          width: _miniSolved && sides == 6
                                              ? 1.8
                                              : 1.0,
                                        ),
                                      ),
                                      child: CustomPaint(
                                        painter: _FtueSinglePolyPainter(
                                          sides: sides,
                                          color: _miniSolved && sides == 6
                                              ? p.stateCorrect
                                              : p.inkPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            if (_miniWrong && !_miniSolved) ...[
                              const SizedBox(height: 6),
                              Text(
                                settings.localeCode == 'id'
                                    ? 'Hitung jumlah sisinya: 3, 4, 5, ...'
                                    : 'Count the sides: 3, 4, 5, ...',
                                style: TextStyle(
                                  fontFamily: 'CormorantGaramond',
                                  fontStyle: FontStyle.italic,
                                  fontSize: 13,
                                  color: p.stateWrong,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const Spacer(),
                      SealTrigger(
                        key: const Key('ftue_enter_seal'),
                        palette: p,
                        size: 56,
                        onTap: _enterAtelier,
                        child: SvgPicture.asset(
                          'assets/ui/ui_chronicle.svg',
                          width: 22,
                          height: 22,
                          colorFilter: ColorFilter.mode(
                            p.inkPrimary,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        settings.localeCode == 'id'
                            ? 'ATAU SENTUH SEGEL UNTUK MASUK'
                            : 'OR TOUCH THE SEAL TO ENTER',
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(fontSize: 9.0),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

void _drawFtuePoly(Canvas canvas, Offset c, double r, int sides, Color color) {
  final path = Path();
  final offset = sides == 4 ? math.pi / 4 : 0.0;
  for (var i = 0; i < sides; i++) {
    final a = (2 * math.pi * i) / sides - math.pi / 2 + offset;
    final pt = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
    if (i == 0) {
      path.moveTo(pt.dx, pt.dy);
    } else {
      path.lineTo(pt.dx, pt.dy);
    }
  }
  path.close();
  canvas.drawPath(
    path,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8,
  );
}

class _FtueMiniSequencePainter extends CustomPainter {
  final DvsPalette palette;
  final bool solved;

  const _FtueMiniSequencePainter({required this.palette, required this.solved});

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / 4;
    final cy = size.height / 2;
    const seq = [3, 4, 5];
    for (var i = 0; i < 3; i++) {
      _drawFtuePoly(
        canvas,
        Offset(cellW * (i + 0.5), cy),
        15,
        seq[i],
        palette.inkPrimary,
      );
    }
    final lastCenter = Offset(cellW * 3.5, cy);
    if (solved) {
      _drawFtuePoly(canvas, lastCenter, 15, 6, palette.stateCorrect);
    } else {
      final tp = TextPainter(
        text: TextSpan(
          text: '?',
          style: TextStyle(
            fontFamily: 'CormorantGaramond',
            fontWeight: FontWeight.w700,
            fontSize: 22,
            color: palette.accentPrimary,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, lastCenter - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _FtueMiniSequencePainter oldDelegate) =>
      oldDelegate.solved != solved || oldDelegate.palette != palette;
}

class _FtueSinglePolyPainter extends CustomPainter {
  final int sides;
  final Color color;

  const _FtueSinglePolyPainter({required this.sides, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    _drawFtuePoly(
      canvas,
      Offset(size.width / 2, size.height / 2),
      14,
      sides,
      color,
    );
  }

  @override
  bool shouldRepaint(covariant _FtueSinglePolyPainter oldDelegate) =>
      oldDelegate.sides != sides || oldDelegate.color != color;
}
