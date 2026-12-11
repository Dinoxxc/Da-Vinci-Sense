import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/assets/dvs_assets.dart';
import '../../core/audio/audio_controller.dart';
import '../../core/router/app_router.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/florentine_widgets.dart';
import '../../data/packs/bundled_pack_repository.dart';
import '../../l10n/app_localizations.dart';
import '../app_state/app_providers.dart';
import '../app_state/session_coordinator.dart';

/// Codex Folio detail screen with 50 Astrolabe degree ticks and Table of Studies archive.
class CodexFolioScreen extends ConsumerStatefulWidget {
  final CodexMetadata codex;
  final int solvedCount;

  const CodexFolioScreen({
    super.key,
    required this.codex,
    required this.solvedCount,
  });

  @override
  ConsumerState<CodexFolioScreen> createState() => _CodexFolioScreenState();
}

class _CodexFolioScreenState extends ConsumerState<CodexFolioScreen> {
  bool _archiveOpen = false;
  int _frontierSlot = 1;

  @override
  void initState() {
    super.initState();
    _loadFrontier();
  }

  Future<void> _loadFrontier() async {
    final frontier = await ref
        .read(databaseProvider)
        .getCodexFrontier(widget.codex.codexId);
    if (mounted) {
      setState(() => _frontierSlot = frontier.clamp(1, 50));
    }
  }

  Future<void> _openSlot(int slotIndex) async {
    final loader = SessionPuzzleLoader(
      engine: ref.read(senseEngineProvider),
      db: ref.read(databaseProvider),
      installSalt: ref.read(appSettingsProvider).installSalt,
    );
    final payload = loader.loadChronicleSlot(
      codexId: widget.codex.codexId,
      slotIndex: slotIndex,
    );
    unawaited(ref.read(audioControllerProvider).playSfx('sfx_page_turn.wav'));
    if (mounted) {
      await context.push(
        '/play',
        extra: {'sessionKind': PlaySessionKind.chronicle, 'payload': payload},
      );
      if (mounted) {
        await _loadFrontier();
      }
    }
  }

  String _toRomanLarge(int num) {
    const vals = [
      (50, 'L'),
      (40, 'XL'),
      (10, 'X'),
      (9, 'IX'),
      (5, 'V'),
      (4, 'IV'),
      (1, 'I'),
    ];
    var n = num;
    final buf = StringBuffer();
    for (final (v, s) in vals) {
      while (n >= v) {
        buf.write(s);
        n -= v;
      }
    }
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final isId = settings.localeCode == 'id';
    final globalIdx = ((widget.codex.act - 1) * 7 + widget.codex.order - 1)
        .clamp(0, 20);
    final sealAsset = DvsAssets.knowledgeSeals[globalIdx];
    final codexSolvesMap = ref.watch(codexSolvesMapProvider).value;
    final solvedDisplay = (codexSolvesMap?[globalIdx + 1] ?? widget.solvedCount)
        .clamp(0, 50);

    return PopScope(
      canPop: !_archiveOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _archiveOpen) {
          setState(() => _archiveOpen = false);
        }
      },
      child: Scaffold(
        body: ParchmentBackdrop(
          mode: settings.themeMode,
          child: SafeArea(
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(26, 20, 26, 26),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TouchLink(
                            onTap: () => context.safePop(),
                            child: Text(
                              '<- ${AppLocalizations.of(context)!.hubChronicle}',
                              style: TextStyle(
                                fontFamily: 'CormorantGaramond',
                                fontStyle: FontStyle.italic,
                                fontSize: 16,
                                color: p.inkSecondary,
                              ),
                            ),
                          ),
                          Text(
                            '$solvedDisplay / 50',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontFamily: 'CormorantGaramond',
                                  fontStyle: FontStyle.italic,
                                ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      SizedBox(
                        width: 208,
                        height: 208,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            CustomPaint(
                              size: const Size(208, 208),
                              painter: _AstrolabeFiftyTicksPainter(
                                solvedCount: solvedDisplay,
                                frontierIndex: _frontierSlot - 1,
                                inkColor: p.inkPrimary,
                              ),
                            ),
                            SvgPicture.asset(
                              sealAsset,
                              width: 96,
                              height: 96,
                              colorFilter: ColorFilter.mode(
                                p.inkPrimary,
                                BlendMode.srcIn,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${toRoman(widget.codex.order)}. ${widget.codex.title.resolve(settings.localeCode)}',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.displayLarge
                            ?.copyWith(fontSize: 31),
                      ),
                      const SizedBox(height: 18),
                      SealTrigger(
                        palette: p,
                        onTap: () => _openSlot(_frontierSlot),
                        child: Text(
                          solvedDisplay > 0
                              ? (isId ? 'Amati' : 'Observe')
                              : (isId ? 'Mulai' : 'Begin'),
                          style: TextStyle(
                            fontFamily: 'CormorantGaramond',
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w600,
                            fontSize: 17,
                            color: p.inkPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Study ${_toRomanLarge(_frontierSlot)} of L',
                        style: TextStyle(
                          fontFamily: 'CormorantGaramond',
                          fontStyle: FontStyle.italic,
                          fontSize: 14,
                          color: p.inkSecondary,
                        ),
                      ),
                      const Spacer(),
                      if (solvedDisplay > 0)
                        TouchLink(
                          onTap: () => setState(() => _archiveOpen = true),
                          child: Text(
                            isId
                                ? 'Arsip Studi ($solvedDisplay)'
                                : 'Revisit Archive ($solvedDisplay)',
                            style: TextStyle(
                              fontFamily: 'CormorantGaramond',
                              fontStyle: FontStyle.italic,
                              fontSize: 15,
                              color: p.inkSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (_archiveOpen)
                  Positioned.fill(
                    child: Container(
                      color: p.bgCanvas.withValues(alpha: 0.96),
                      padding: const EdgeInsets.fromLTRB(26, 20, 26, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              TouchLink(
                                onTap: () =>
                                    setState(() => _archiveOpen = false),
                                child: Text(
                                  '<- Codex',
                                  style: TextStyle(
                                    fontFamily: 'CormorantGaramond',
                                    fontStyle: FontStyle.italic,
                                    fontSize: 16,
                                    color: p.inkSecondary,
                                  ),
                                ),
                              ),
                              Text(
                                'TABLE OF STUDIES',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.codex.title.resolve(settings.localeCode),
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: FadeScrollEdge(
                              child: ListView.builder(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                itemCount: solvedDisplay,
                                itemBuilder: (context, idx) {
                                  final s = idx + 1;
                                  final showFolioHeader = idx % 10 == 0;
                                  final endDecade = math.min(
                                    solvedDisplay,
                                    s + 9,
                                  );
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (showFolioHeader)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 14,
                                            bottom: 6,
                                          ),
                                          child: Text(
                                            'FOLIO ${_toRomanLarge(idx ~/ 10 + 1)} · ${_toRomanLarge(s)}–${_toRomanLarge(endDecade)}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall,
                                          ),
                                        ),
                                      InkWell(
                                        onTap: () {
                                          setState(() => _archiveOpen = false);
                                          _openSlot(s);
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 11,
                                          ),
                                          decoration: BoxDecoration(
                                            border: Border(
                                              bottom: BorderSide(
                                                color: p.borderHairline
                                                    .withValues(alpha: 0.45),
                                                width: 0.6,
                                              ),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                children: [
                                                  SizedBox(
                                                    width: 34,
                                                    child: Text(
                                                      '${_toRomanLarge(s)}.',
                                                      style: TextStyle(
                                                        fontFamily:
                                                            'CormorantGaramond',
                                                        fontStyle:
                                                            FontStyle.italic,
                                                        fontSize: 14,
                                                        color:
                                                            p.accentSecondary,
                                                      ),
                                                    ),
                                                  ),
                                                  Text(
                                                    'Study ${_toRomanLarge(s)}',
                                                    style: TextStyle(
                                                      fontFamily:
                                                          'CormorantGaramond',
                                                      fontSize: 17,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: p.inkPrimary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Text(
                                                '*',
                                                style: TextStyle(
                                                  color: p.inkSecondary
                                                      .withValues(alpha: 0.6),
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
                          ),
                        ],
                      ),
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

class _AstrolabeFiftyTicksPainter extends CustomPainter {
  final int solvedCount;
  final int frontierIndex;
  final Color inkColor;

  const _AstrolabeFiftyTicksPainter({
    required this.solvedCount,
    required this.frontierIndex,
    required this.inkColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(
      center,
      76,
      Paint()
        ..color = inkColor.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7,
    );

    for (var t = 0; t < 50; t++) {
      final angle = (t / 50) * math.pi * 2 - math.pi / 2;
      final isSolved = t < solvedCount;
      final isCurrent = t == frontierIndex;
      final r1 = isCurrent ? 79.0 : 82.0;
      final r2 = isCurrent ? 99.0 : (isSolved ? 95.0 : 90.0);
      final p1 = Offset(
        center.dx + math.cos(angle) * r1,
        center.dy + math.sin(angle) * r1,
      );
      final p2 = Offset(
        center.dx + math.cos(angle) * r2,
        center.dy + math.sin(angle) * r2,
      );
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = inkColor.withValues(
            alpha: isCurrent ? 1.0 : (isSolved ? 0.82 : 0.28),
          )
          ..strokeWidth = isCurrent ? 2.2 : (isSolved ? 1.5 : 0.8)
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AstrolabeFiftyTicksPainter oldDelegate) =>
      oldDelegate.solvedCount != solvedCount ||
      oldDelegate.frontierIndex != frontierIndex ||
      oldDelegate.inkColor != inkColor;
}
