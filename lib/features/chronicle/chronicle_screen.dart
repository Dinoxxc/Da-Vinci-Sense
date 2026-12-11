import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/assets/dvs_assets.dart';
import '../../core/audio/audio_controller.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/florentine_widgets.dart';
import '../../data/packs/bundled_pack_repository.dart';
import '../../engine/sense_engine.dart';
import '../../l10n/app_localizations.dart';
import '../app_state/app_providers.dart';

/// Hub 2 — Continuous Bottom-to-Top 21-Codex Winding Cartographic Path (v1.2.0).
class ChronicleScreen extends ConsumerStatefulWidget {
  const ChronicleScreen({super.key});

  @override
  ConsumerState<ChronicleScreen> createState() => _ChronicleScreenState();
}

class _ChronicleScreenState extends ConsumerState<ChronicleScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _scrolledInitial = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottomOnce() {
    if (_scrolledInitial) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _scrolledInitial) return;
      if (_scrollController.hasClients &&
          _scrollController.position.maxScrollExtent > 0) {
        _scrolledInitial = true;
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final l10n = AppLocalizations.of(context)!;
    final codicesAsync = ref.watch(codexRegistryProvider);
    final engine = ref.watch(senseEngineProvider);
    final isId = settings.localeCode == 'id';

    return Scaffold(
      body: ParchmentBackdrop(
        mode: settings.themeMode,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TouchLink(
                      onTap: () => context.pop(),
                      child: Text(
                        '<- Atelier',
                        style: TextStyle(
                          fontFamily: 'CormorantGaramond',
                          fontStyle: FontStyle.italic,
                          fontSize: 16,
                          color: p.inkSecondary,
                        ),
                      ),
                    ),
                    Text(
                      '${(ref.watch(actSolvesProvider(1)).value ?? 0) + (ref.watch(actSolvesProvider(2)).value ?? 0) + (ref.watch(actSolvesProvider(3)).value ?? 0)} / 1,050',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontFamily: 'CormorantGaramond',
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      l10n.hubChronicle,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    Text(
                      isId ? 'Daki I -> XXI' : 'Ascend I -> XXI',
                      style: TextStyle(
                        fontFamily: 'CormorantGaramond',
                        fontStyle: FontStyle.italic,
                        fontSize: 14.5,
                        color: p.accentSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: codicesAsync.when(
                    data: (allCodices) {
                      final sorted = [...allCodices]
                        ..sort((a, b) {
                          final actCmp = a.act.compareTo(b.act);
                          return actCmp != 0
                              ? actCmp
                              : a.order.compareTo(b.order);
                        });
                      _scrollToBottomOnce();
                      return LayoutBuilder(
                        builder: (context, constraints) {
                          return SingleChildScrollView(
                            controller: _scrollController,
                            padding: const EdgeInsets.symmetric(vertical: 22),
                            child: _CartographicAscensionMap(
                              width: constraints.maxWidth,
                              codices: sorted,
                              palette: p,
                              engine: engine,
                              localeCode: settings.localeCode,
                              totalValidSolves:
                                  (ref.watch(actSolvesProvider(1)).value ?? 0) +
                                  (ref.watch(actSolvesProvider(2)).value ?? 0) +
                                  (ref.watch(actSolvesProvider(3)).value ?? 0),
                              codexSolves:
                                  ref.watch(codexSolvesMapProvider).value ??
                                  const {},
                              onTapCodex: (codex, solvedInCodex) {
                                unawaited(
                                  ref
                                      .read(audioControllerProvider)
                                      .playSfx('sfx_page_turn.wav'),
                                );
                                context.push(
                                  '/codex',
                                  extra: {
                                    'codex': codex,
                                    'solvedCount': solvedInCodex,
                                  },
                                );
                              },
                            ),
                          );
                        },
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text('Error: $e')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CartographicAscensionMap extends StatelessWidget {
  final double width;
  final List<CodexMetadata> codices;
  final DvsPalette palette;
  final SenseEngine engine;
  final String localeCode;
  final int totalValidSolves;
  final Map<int, int> codexSolves;
  final void Function(CodexMetadata codex, int solvedInCodex) onTapCodex;

  const _CartographicAscensionMap({
    required this.width,
    required this.codices,
    required this.palette,
    required this.engine,
    required this.localeCode,
    required this.totalValidSolves,
    required this.codexSolves,
    required this.onTapCodex,
  });

  static const _xFractions = [
    0.15,
    0.79,
    0.39,
    0.85,
    0.14,
    0.65,
    0.83,
    0.22,
    0.81,
    0.32,
    0.85,
    0.15,
    0.73,
    0.48,
    0.85,
    0.18,
    0.69,
    0.24,
    0.83,
    0.36,
    0.50,
  ];

  @override
  Widget build(BuildContext context) {
    const stepY = 124.0;
    final totalHeight = codices.length * stepY + 120.0;
    final points = <Offset>[];
    final nodes = <Widget>[];

    for (var i = 0; i < codices.length; i++) {
      final codex = codices[i];
      final y = totalHeight - 88.0 - i * stepY;
      final frac = _xFractions[i % _xFractions.length];
      final cx = width * frac;
      points.add(Offset(cx, y + 31));

      if (i == 6 || i == 13 || i == 20) {
        final act = i == 6 ? 1 : (i == 13 ? 2 : 3);
        final actLabel = switch (act) {
          1 =>
            localeCode == 'id'
                ? 'Babak I · Kebangkitan'
                : 'Act I · The Awakening',
          2 =>
            localeCode == 'id'
                ? 'Babak II · Pencerahan'
                : 'Act II · The Enlightenment',
          _ =>
            localeCode == 'id'
                ? 'Babak III · Transendensi'
                : 'Act III · The Transcendence',
        };
        nodes.add(
          Positioned(
            left: 0,
            right: 0,
            top: y - 50,
            child: Container(
              padding: const EdgeInsets.only(bottom: 6),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: palette.borderHairline.withValues(alpha: 0.55),
                    width: 0.7,
                  ),
                ),
              ),
              child: Row(
                children: [
                  SvgPicture.asset(
                    DvsAssets.actSealAsset(act),
                    width: 22,
                    height: 22,
                    colorFilter: ColorFilter.mode(
                      palette.inkPrimary,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    actLabel,
                    style: TextStyle(
                      fontFamily: 'CormorantGaramond',
                      fontStyle: FontStyle.italic,
                      fontSize: 14.5,
                      color: palette.accentSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      final globalOrder = i + 1;
      final solvedInCodex = codexSolves[globalOrder] ?? 0;
      final state = engine.progressionRules.resolveSequentialCodexState(
        globalCodexOrder: globalOrder,
        totalUniqueValidSolves: totalValidSolves,
        isContentPackReleased: true,
        solvedInCodex: solvedInCodex,
      );
      final isLocked = state == CodexAvailabilityState.locked;
      final isCompleted = state == CodexAvailabilityState.completed;
      final isRight = frac > 0.5;
      final sealAsset = DvsAssets.knowledgeSeals[i.clamp(0, 20)];
      final titleText = '$globalOrder. ${codex.title.resolve(localeCode)}';
      final statusText = isLocked
          ? (localeCode == 'id' ? 'Terkunci' : 'Locked')
          : isCompleted
          ? (localeCode == 'id' ? 'Selesai' : 'Completed')
          : solvedInCodex > 0
          ? '$solvedInCodex / 50'
          : (localeCode == 'id' ? 'Siap' : 'Ready');

      final nodeRow = Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: isRight ? TextDirection.rtl : TextDirection.ltr,
        children: [
          _CodexMedallion(
            palette: palette,
            sealAsset: sealAsset,
            progress: isLocked ? 0.0 : (solvedInCodex / 50.0).clamp(0.0, 1.0),
            isLocked: isLocked,
          ),
          const SizedBox(width: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 118),
            child: Column(
              crossAxisAlignment: isRight
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Text(
                  titleText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: isRight ? TextAlign.right : TextAlign.left,
                  style: TextStyle(
                    fontFamily: 'CormorantGaramond',
                    fontSize: 16.5,
                    fontWeight: isLocked ? FontWeight.w400 : FontWeight.w600,
                    color: palette.inkPrimary,
                  ),
                ),
                Text(
                  statusText,
                  style: TextStyle(
                    fontFamily: 'CormorantGaramond',
                    fontStyle: FontStyle.italic,
                    fontSize: 12.5,
                    color: palette.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      );

      final leftPos = isRight
          ? (cx - 156).clamp(0.0, width - 190)
          : (cx - 31).clamp(0.0, width - 190);

      nodes.add(
        Positioned(
          left: leftPos,
          top: y,
          child: Opacity(
            opacity: isLocked ? 0.42 : 1.0,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: isLocked ? null : () => onTapCodex(codex, solvedInCodex),
              child: nodeRow,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: totalHeight,
      width: width,
      child: Stack(
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _WindingPathPainter(
                  points: points,
                  lineColor: palette.inkPrimary.withValues(alpha: 0.34),
                ),
              ),
            ),
          ),
          ...nodes,
        ],
      ),
    );
  }
}

class _CodexMedallion extends StatelessWidget {
  final DvsPalette palette;
  final String sealAsset;
  final double progress;
  final bool isLocked;

  const _CodexMedallion({
    required this.palette,
    required this.sealAsset,
    required this.progress,
    required this.isLocked,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 62,
      height: 62,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(62, 62),
            painter: _MedallionRingPainter(
              trackColor: palette.inkPrimary.withValues(alpha: 0.24),
              progressColor: palette.inkPrimary,
              progress: progress,
              dashed: isLocked,
              fillColor: palette.bgCanvas,
            ),
          ),
          SvgPicture.asset(
            sealAsset,
            width: 36,
            height: 36,
            colorFilter: ColorFilter.mode(palette.inkPrimary, BlendMode.srcIn),
          ),
        ],
      ),
    );
  }
}

class _MedallionRingPainter extends CustomPainter {
  final Color trackColor;
  final Color progressColor;
  final double progress;
  final bool dashed;
  final Color fillColor;

  const _MedallionRingPainter({
    required this.trackColor,
    required this.progressColor,
    required this.progress,
    required this.dashed,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 2;
    canvas.drawCircle(center, radius, Paint()..color = fillColor);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    if (dashed) {
      const segs = 20;
      const step = (3.14159265 * 2) / segs;
      for (var i = 0; i < segs; i += 2) {
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          i * step,
          step * 0.85,
          false,
          trackPaint,
        );
      }
    } else {
      canvas.drawCircle(center, radius, trackPaint);
    }

    if (progress > 0) {
      final progPaint = Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -3.14159265 / 2,
        progress * 3.14159265 * 2,
        false,
        progPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MedallionRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.dashed != dashed ||
      oldDelegate.fillColor != fillColor;
}

class _WindingPathPainter extends CustomPainter {
  final List<Offset> points;
  final Color lineColor;

  const _WindingPathPainter({required this.points, required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final path = Path()..moveTo(points[0].dx, points[0].dy);
    for (var i = 1; i < points.length; i++) {
      final p0 = points[i - 1];
      final p1 = points[i];
      final dy = p0.dy - p1.dy;
      final skew = (i % 3 == 0 ? 30.0 : -24.0);
      final cp1x = (p0.dx + skew).clamp(18.0, size.width - 18.0);
      final cp1y = p0.dy - dy * 0.62;
      final cp2x = (p1.dx - skew * 0.7).clamp(18.0, size.width - 18.0);
      final cp2y = p1.dy + dy * 0.58;
      path.cubicTo(cp1x, cp1y, cp2x, cp2y, p1.dx, p1.dy);
    }

    final paint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (final metric in path.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        final next = (dist + 4.5).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(dist, next), paint);
        dist += 9.0;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WindingPathPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor ||
      oldDelegate.points.length != points.length;
}
