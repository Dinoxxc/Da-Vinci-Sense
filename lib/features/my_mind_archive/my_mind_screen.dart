import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/assets/dvs_assets.dart';
import '../../core/audio/audio_controller.dart';
import '../../core/monetization/store_catalog.dart';
import '../../core/router/app_router.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/florentine_widgets.dart';
import '../../engine/sense_engine.dart';
import '../../l10n/app_localizations.dart';
import '../app_state/app_providers.dart';
import '../app_state/session_coordinator.dart';

final grantedSealsProvider = StreamProvider<Set<String>>((ref) {
  return ref.watch(databaseProvider).watchGrantedSealIds();
});

enum _MindOverlay { none, archive, folioPreview, keepsake, atelier, portrait }

/// Hub 4 — Geometria Mentis Signature Portrait Sanctuary (v1.2.0).
class MyMindScreen extends ConsumerStatefulWidget {
  final String? initialOverlay;

  const MyMindScreen({super.key, this.initialOverlay});

  @override
  ConsumerState<MyMindScreen> createState() => _MyMindScreenState();
}

class _MyMindScreenState extends ConsumerState<MyMindScreen>
    with SingleTickerProviderStateMixin {
  late _MindOverlay _overlay;
  late final AnimationController _orbitController;
  int _selectedFolioIndex = 0;
  AppThemeMode? _previewTheme;
  String? _atelierNotice;

  @override
  void initState() {
    super.initState();
    _overlay = switch (widget.initialOverlay) {
      'archive' => _MindOverlay.archive,
      'atelier' => _MindOverlay.atelier,
      'keepsake' => _MindOverlay.keepsake,
      _ => _MindOverlay.none,
    };
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 150),
    )..repeat();
  }

  @override
  void dispose() {
    _orbitController.dispose();
    super.dispose();
  }

  String _dimensionTendencyLabel(String key, {required bool isId}) {
    return switch (key) {
      'spatial' => isId ? 'Simetri Ruang' : 'Spatial Symmetry',
      'numerical' => isId ? 'Proporsi Angka' : 'Numerical Proportion',
      'logic' => isId ? 'Deduksi Rantai' : 'Deductive Logic',
      'precision' => isId ? 'Ketelitian Glif' : 'Glyph Precision',
      'perception' => isId ? 'Ketajaman Pola' : 'Pattern Perception',
      'memory' => isId ? 'Ingatan Sandi' : 'Cipher Memory',
      'intuition' => isId ? 'Ritme Intuisi' : 'Intuitive Rhythm',
      'creativity' => isId ? 'Sintesis Kreatif' : 'Creative Synthesis',
      _ => isId ? 'Ketekunan Sunyi' : 'Quiet Persistence',
    };
  }

  String _epigraphForDimension(
    String? dimension,
    String? orientation, {
    required bool isId,
  }) {
    final base = switch (dimension) {
      'spatial' =>
        isId
            ? '“Anda membaca harmoni bentuk dan jarak bahkan sebelum garisnya selesai digambar.”'
            : '“You read the harmony of form and distance before the line is finished.”',
      'numerical' =>
        isId
            ? '“Di balik setiap deret, Anda menangkap rasio sunyi yang mengikat keseluruhan.”'
            : '“Behind every sequence, you sense the quiet ratio that binds the whole.”',
      'logic' =>
        isId
            ? '“Anda menelusuri sebab dan akibat dengan ketenangan seorang pembuat jam Firenze.”'
            : '“You trace cause and consequence with the calm of a Florentine clockmaker.”',
      'precision' =>
        isId
            ? '“Detail terkecil yang luput dari mata lain justru menjadi kunci bagi Anda.”'
            : '“The smallest detail missed by others becomes the very key in your hands.”',
      'perception' =>
        isId
            ? '“Anda menangkap pergeseran warna, bayangan, dan tanda dalam satu tarikan pandang.”'
            : '“You discern shifts of tone, shadow, and sign in a single quiet glance.”',
      'memory' =>
        isId
            ? '“Setiap simbol dan huruf yang pernah lewat tetap menyala di ruang ingatan Anda.”'
            : '“Every cipher and letter that passes before you stays lit within recall.”',
      'intuition' =>
        isId
            ? '“Anda merasakan irama tersembunyi sebelum nalar selesai merumuskannya.”'
            : '“You sense the hidden cadence before reason finishes naming it.”',
      'creativity' =>
        isId
            ? '“Anda merangkai dua gagasan yang berjauhan menjadi satu penemuan yang jernih.”'
            : '“You weave distant ideas together into a single lucid discovery.”',
      _ =>
        isId
            ? '“Anda melihat kerangka sunyi di balik kekacauan yang tampak.”'
            : '“You see the quiet scaffold beneath apparent chaos.”',
    };
    return base;
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final activeMode = _previewTheme ?? settings.themeMode;
    final p = DvsPalette.of(activeMode);
    final mindAsync = ref.watch(mindIdentityProvider);
    final packAsync = ref.watch(packRepositoryProvider);
    final sealsAsync = ref.watch(grantedSealsProvider);
    final grantedSeals = sealsAsync.value ?? const <String>{};
    final l10n = AppLocalizations.of(context)!;
    final isId = settings.localeCode == 'id';

    final dto = mindAsync.value;
    final repo = packAsync.value;
    final meta = dto != null
        ? repo?.getPersonalityById(dto.personalityId)
        : null;
    final identityTitle = meta != null
        ? meta.title.resolve(settings.localeCode)
        : (dto?.readiness == ReadinessState.unknown
              ? l10n.mindUndiscovered
              : l10n.mindAwakening);
    final readinessLabel = dto?.readiness == ReadinessState.revealed
        ? l10n.mindHarmonized.toUpperCase()
        : l10n.mindAwakeningSilence.toUpperCase();
    final dossier = ref.watch(mindDossierProvider).value;
    final epigraph = _epigraphForDimension(
      meta?.dimension,
      meta?.orientation,
      isId: isId,
    );
    final tendencies = dossier != null && dossier.topStrengthKeys.isNotEmpty
        ? dossier.topStrengthKeys
              .take(3)
              .map((k) => _dimensionTendencyLabel(k, isId: isId))
              .join(' · ')
        : (isId
              ? 'Simetri Ruang · Ritme Deduktif · Ketekunan Sunyi'
              : 'Spatial Symmetry · Deductive Rhythm · Quiet Persistence');

    return PopScope(
      canPop: _overlay == _MindOverlay.none,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _overlay != _MindOverlay.none) {
          setState(() {
            if (_overlay == _MindOverlay.folioPreview) {
              _overlay = _MindOverlay.archive;
            } else {
              _previewTheme = null;
              _atelierNotice = null;
              _overlay = _MindOverlay.none;
            }
          });
        }
      },
      child: Scaffold(
        body: ParchmentBackdrop(
          mode: activeMode,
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
                            'GEOMETRIA MENTIS',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                      const Spacer(),
                      mindAsync.when(
                        data: (identityDto) => Column(
                          children: [
                            SizedBox(
                              width: 184,
                              height: 184,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  RotationTransition(
                                    turns: _orbitController,
                                    child: CustomPaint(
                                      size: const Size(184, 184),
                                      painter: _ConstellationOctagonPainter(
                                        inkColor: p.inkPrimary,
                                        goldColor: p.accentSecondary,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 78,
                                    height: 78,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: p.borderHairline.withValues(
                                          alpha: 0.75,
                                        ),
                                        width: 0.85,
                                      ),
                                      gradient: RadialGradient(
                                        colors: [
                                          p.bgCanvas,
                                          p.bgCanvas.withValues(alpha: 0.0),
                                        ],
                                      ),
                                    ),
                                    child: SvgPicture.asset(
                                      DvsAssets.mindPersonalityAsset(
                                        identityDto.personalityId,
                                      ),
                                      width: 46,
                                      height: 46,
                                      colorFilter: ColorFilter.mode(
                                        p.inkPrimary,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              readinessLabel,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(fontSize: 8.5, letterSpacing: 2.3),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              identityTitle,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.displayLarge
                                  ?.copyWith(fontSize: 36, letterSpacing: -0.5),
                            ),
                            const SizedBox(height: 6),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 260),
                              child: Text(
                                epigraph,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'CormorantGaramond',
                                  fontStyle: FontStyle.italic,
                                  fontSize: 15.5,
                                  color: p.inkPrimary,
                                ),
                              ),
                            ),
                            Container(
                              width: 44,
                              height: 0.8,
                              margin: const EdgeInsets.symmetric(vertical: 14),
                              color: p.accentSecondary.withValues(alpha: 0.45),
                            ),
                            Text(
                              tendencies,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'CormorantGaramond',
                                fontStyle: FontStyle.italic,
                                fontSize: 13.5,
                                color: p.inkSecondary,
                              ),
                            ),
                            const SizedBox(height: 20),
                            SealTrigger(
                              palette: p,
                              size: 58,
                              onTap: () => setState(
                                () => _overlay = _MindOverlay.keepsake,
                              ),
                              child: Text(
                                l10n.actionShare,
                                style: TextStyle(
                                  fontFamily: 'CormorantGaramond',
                                  fontStyle: FontStyle.italic,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15.5,
                                  color: p.inkPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            TouchLink(
                              padding: const EdgeInsets.symmetric(
                                vertical: 4,
                                horizontal: 8,
                              ),
                              onTap: () => setState(
                                () => _overlay = _MindOverlay.portrait,
                              ),
                              child: Text(
                                '${l10n.mindPortraitLink} ->',
                                style: TextStyle(
                                  fontFamily: 'CormorantGaramond',
                                  fontStyle: FontStyle.italic,
                                  fontSize: 13.5,
                                  color: p.accentSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        loading: () => const CircularProgressIndicator(),
                        error: (e, _) => Text('Error: $e'),
                      ),
                      const Spacer(),
                      Divider(
                        height: 1,
                        thickness: 0.7,
                        color: p.borderHairline.withValues(alpha: 0.6),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TouchLink(
                            onTap: () =>
                                setState(() => _overlay = _MindOverlay.archive),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.navArchive.toUpperCase(),
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(fontSize: 8.5),
                                ),
                                Text(
                                  l10n.sealsAndFolios,
                                  style: TextStyle(
                                    fontFamily: 'CormorantGaramond',
                                    fontStyle: FontStyle.italic,
                                    fontSize: 15.5,
                                    color: p.inkPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TouchLink(
                            onTap: () => context.push('/compendium'),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  l10n.navCompendium.toUpperCase(),
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(fontSize: 8.5),
                                ),
                                Text(
                                  l10n.mindTwentyFour,
                                  style: TextStyle(
                                    fontFamily: 'CormorantGaramond',
                                    fontStyle: FontStyle.italic,
                                    fontSize: 15.5,
                                    color: p.inkPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TouchLink(
                            onTap: () =>
                                setState(() => _overlay = _MindOverlay.atelier),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  l10n.navStudio.toUpperCase(),
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(fontSize: 8.5),
                                ),
                                Text(
                                  l10n.atelierTwentyFourThemes,
                                  style: TextStyle(
                                    fontFamily: 'CormorantGaramond',
                                    fontStyle: FontStyle.italic,
                                    fontSize: 16,
                                    color: p.inkPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (_overlay == _MindOverlay.archive)
                  _ArchiveOverlay(
                    palette: p,
                    isIndonesian: isId,
                    grantedSeals: grantedSeals,
                    onSelectFolio: (idx) => setState(() {
                      _selectedFolioIndex = idx;
                      _overlay = _MindOverlay.folioPreview;
                    }),
                    onClose: () => setState(() => _overlay = _MindOverlay.none),
                  ),
                if (_overlay == _MindOverlay.folioPreview)
                  _FolioPreviewOverlay(
                    palette: p,
                    isIndonesian: isId,
                    folio: _collectorFolios[_selectedFolioIndex],
                    isOwned: settings.ownsFolio(_selectedFolioIndex),
                    onPreviewStudy: () async {
                      final repo = await ref.read(
                        packRepositoryProvider.future,
                      );
                      final loader = SessionPuzzleLoader(
                        engine: ref.read(senseEngineProvider),
                        db: ref.read(databaseProvider),
                        repo: repo,
                        installSalt: ref.read(appSettingsProvider).installSalt,
                      );
                      final payload = loader.loadCollectorFolioStudy(
                        folioIndex: _selectedFolioIndex,
                        episodeCounter: 1,
                      );
                      unawaited(
                        ref
                            .read(audioControllerProvider)
                            .vibrate(DvsHapticPattern.sealClick),
                      );
                      unawaited(
                        ref
                            .read(audioControllerProvider)
                            .playSfx('sfx_page_turn.wav'),
                      );
                      if (context.mounted) {
                        setState(() => _overlay = _MindOverlay.none);
                        await context.push(
                          '/play',
                          extra: {
                            'sessionKind': PlaySessionKind.infinitum,
                            'payload': payload,
                          },
                        );
                      }
                    },
                    onUnlockFolio: () async {
                      await ref
                          .read(appSettingsProvider.notifier)
                          .unlockFolio(_selectedFolioIndex);
                    },
                    onBackToArchive: () =>
                        setState(() => _overlay = _MindOverlay.archive),
                  ),
                if (_overlay == _MindOverlay.keepsake)
                  _KeepsakeOverlay(
                    palette: p,
                    isIndonesian: isId,
                    personalityId: dto?.personalityId,
                    identityTitle: identityTitle,
                    orientationLabel: (dto?.orientationKey ?? 'analytical')
                        .toUpperCase(),
                    dimensionRadii: dossier?.dimensionRadii,
                    epigraph: epigraph,
                    tendencies: tendencies,
                    waxFrameOwned:
                        settings.waxFramePackOwned || settings.collectorOwned,
                    activeWaxSeal: settings.activeWaxSeal,
                    activeFrame: settings.activeKeepsakeFrame,
                    onSelectWaxSeal: (s) => ref
                        .read(appSettingsProvider.notifier)
                        .setWaxSealStyle(s),
                    onSelectFrame: (f) => ref
                        .read(appSettingsProvider.notifier)
                        .setKeepsakeFrameStyle(f),
                    onUnlockPack: () => ref
                        .read(appSettingsProvider.notifier)
                        .unlockWaxFramePack(),
                    onClose: () => setState(() => _overlay = _MindOverlay.none),
                  ),
                if (_overlay == _MindOverlay.portrait)
                  _MindPortraitOverlay(
                    palette: p,
                    isIndonesian: isId,
                    identityTitle: identityTitle,
                    orientationKey: dto?.orientationKey ?? 'analytical',
                    epigraph: epigraph,
                    tendencies: tendencies,
                    dossier: ref.watch(mindDossierProvider).value,
                    isIdentityRevealed:
                        dto?.readiness == ReadinessState.revealed ||
                        (ref
                                    .watch(mindDossierProvider)
                                    .value
                                    ?.totalStorySolves ??
                                0) >=
                            40,
                    unlocked: settings.portraitOwned || settings.collectorOwned,
                    collectorOwned: settings.collectorOwned,
                    portraitIssuedSolves: settings.portraitIssuedSolves,
                    onUnlock: () => ref
                        .read(appSettingsProvider.notifier)
                        .markPortraitEditionIssued(
                          ref
                                  .read(mindDossierProvider)
                                  .value
                                  ?.totalStorySolves ??
                              0,
                        ),
                    onReissue: () => ref
                        .read(appSettingsProvider.notifier)
                        .markPortraitEditionIssued(
                          ref
                                  .read(mindDossierProvider)
                                  .value
                                  ?.totalStorySolves ??
                              0,
                        ),
                    onClose: () => setState(() => _overlay = _MindOverlay.none),
                  ),
                if (_overlay == _MindOverlay.atelier)
                  _AtelierThemesOverlay(
                    palette: p,
                    isIndonesian: isId,
                    selectedMode: activeMode,
                    ownedThemes: settings.ownedThemes,
                    insightBalance: ref.watch(walletBalanceProvider).value ?? 0,
                    notice: _atelierNotice,
                    onSelectMode: (mode) {
                      unawaited(
                        ref
                            .read(audioControllerProvider)
                            .playSfx('sfx_switch_toggle.wav'),
                      );
                      setState(() => _atelierNotice = null);
                      if (settings.ownedThemes.contains(mode)) {
                        setState(() => _previewTheme = null);
                        ref.read(appSettingsProvider.notifier).setTheme(mode);
                      } else {
                        setState(() => _previewTheme = mode);
                      }
                    },
                    onUnlockWithInsight: (mode) async {
                      if (settings.ownedThemes.contains(mode)) return;
                      final balance =
                          ref.read(walletBalanceProvider).value ?? 0;
                      if (balance < mode.insightCost) {
                        setState(
                          () => _atelierNotice = isId
                              ? 'Butuh ${mode.insightCost} Insight (Saldo: $balance)'
                              : 'Need ${mode.insightCost} Insight (Have $balance)',
                        );
                        return;
                      }
                      final now = DateTime.now().millisecondsSinceEpoch;
                      try {
                        await ref
                            .read(databaseProvider)
                            .applyWalletTransaction(
                              profileId: 'local_default',
                              idempotencyKey: 'theme_unlock_${mode.name}',
                              delta: -mode.insightCost,
                              source: 'atelier_unlock',
                              referenceId: mode.name,
                              nowEpochMs: now,
                            );
                      } on StateError {
                        if (mounted) {
                          setState(
                            () => _atelierNotice = isId
                                ? 'Saldo Insight tidak mencukupi.'
                                : 'Insufficient Insight balance.',
                          );
                        }
                        return;
                      }
                      await ref
                          .read(appSettingsProvider.notifier)
                          .unlockTheme(mode);
                      if (mounted) {
                        setState(() {
                          _previewTheme = null;
                          _atelierNotice = null;
                        });
                      }
                    },
                    onUnlockWithIap: (mode) async {
                      await ref
                          .read(appSettingsProvider.notifier)
                          .unlockTheme(mode);
                      if (mounted) {
                        setState(() {
                          _previewTheme = null;
                          _atelierNotice = null;
                        });
                      }
                    },
                    onClose: () => setState(() {
                      _previewTheme = null;
                      _atelierNotice = null;
                      _overlay = _MindOverlay.none;
                    }),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConstellationOctagonPainter extends CustomPainter {
  final Color inkColor;
  final Color goldColor;

  const _ConstellationOctagonPainter({
    required this.inkColor,
    required this.goldColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final rOuter = size.width * 0.41;
    final rInner = size.width * 0.31;

    final dashPaint = Paint()
      ..color = inkColor.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6;
    final rCircle = size.width * 0.46;
    const segs = 36;
    const sweep = (math.pi * 2) / segs;
    for (var i = 0; i < segs; i += 2) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: rCircle),
        i * sweep,
        sweep * 0.9,
        false,
        dashPaint,
      );
    }

    final octPaint = Paint()
      ..color = inkColor.withValues(alpha: 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    final innerOctPaint = Paint()
      ..color = inkColor.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.45;
    final axisPaint = Paint()
      ..color = inkColor.withValues(alpha: 0.18)
      ..strokeWidth = 0.4;

    final outerPts = <Offset>[];
    final innerPts = <Offset>[];
    for (var i = 0; i < 8; i++) {
      final a = -math.pi / 2 + i * (math.pi / 4);
      outerPts.add(
        Offset(cx + rOuter * math.cos(a), cy + rOuter * math.sin(a)),
      );
      innerPts.add(
        Offset(cx + rInner * math.cos(a), cy + rInner * math.sin(a)),
      );
    }
    canvas.drawPath(Path()..addPolygon(outerPts, true), octPaint);
    canvas.drawPath(Path()..addPolygon(innerPts, true), innerOctPaint);
    for (var i = 0; i < 4; i++) {
      canvas.drawLine(outerPts[i], outerPts[i + 4], axisPaint);
    }

    const factors = [0.89, 0.81, 0.82, 0.63, 0.87, 0.69, 0.74, 0.74];
    final polyPts = <Offset>[];
    for (var i = 0; i < 8; i++) {
      final a = -math.pi / 2 + i * (math.pi / 4);
      final r = rOuter * factors[i];
      polyPts.add(Offset(cx + r * math.cos(a), cy + r * math.sin(a)));
    }
    final polyPath = Path()..addPolygon(polyPts, true);
    canvas.drawPath(
      polyPath,
      Paint()
        ..color = goldColor.withValues(alpha: 0.10)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      polyPath,
      Paint()
        ..color = goldColor.withValues(alpha: 0.90)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.05,
    );

    final dotPaint = Paint()..color = goldColor;
    for (var i = 0; i < 8; i++) {
      final isDominant = i == 0 || i == 1 || i == 2 || i == 4;
      canvas.drawCircle(
        polyPts[i],
        isDominant ? 2.2 : 1.7,
        dotPaint..color = goldColor.withValues(alpha: isDominant ? 1.0 : 0.8),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ConstellationOctagonPainter oldDelegate) =>
      oldDelegate.inkColor != inkColor || oldDelegate.goldColor != goldColor;
}

class _ArchiveSealMeta {
  final String num;
  final String name;
  final String asset;
  final String lore;

  const _ArchiveSealMeta({
    required this.num,
    required this.name,
    required this.asset,
    required this.lore,
  });
}

class _CollectorFolioSpec {
  final String roman;
  final String title;
  final int studies;
  final String price;
  final Color bg;
  final Color fg;
  final Color gold;
  final int variant;

  const _CollectorFolioSpec({
    required this.roman,
    required this.title,
    required this.studies,
    required this.price,
    required this.bg,
    required this.fg,
    required this.gold,
    required this.variant,
  });
}

const List<_CollectorFolioSpec> _collectorFolios = [
  _CollectorFolioSpec(
    roman: 'I',
    title: 'The Mirror Manuscript',
    studies: 75,
    price: 'IDR 29.000',
    bg: Color(0xFF2A2E24),
    fg: Color(0xFFEAE6D8),
    gold: Color(0xFFC9A45C),
    variant: 0,
  ),
  _CollectorFolioSpec(
    roman: 'II',
    title: 'The Forbidden Numbers',
    studies: 100,
    price: 'IDR 29.000',
    bg: Color(0xFF1B2432),
    fg: Color(0xFFE6ECF5),
    gold: Color(0xFFC9A45C),
    variant: 1,
  ),
  _CollectorFolioSpec(
    roman: 'III',
    title: 'The Chamber of Paradox',
    studies: 100,
    price: 'IDR 29.000',
    bg: Color(0xFF2E191B),
    fg: Color(0xFFF2E6DF),
    gold: Color(0xFFD4A857),
    variant: 2,
  ),
  _CollectorFolioSpec(
    roman: 'IV',
    title: 'The Geometry of Chaos',
    studies: 125,
    price: 'IDR 39.000',
    bg: Color(0xFF18181A),
    fg: Color(0xFFEBEAE6),
    gold: Color(0xFFC4A05A),
    variant: 3,
  ),
  _CollectorFolioSpec(
    roman: 'V',
    title: 'The Silent Alphabet',
    studies: 75,
    price: 'IDR 29.000',
    bg: Color(0xFF322316),
    fg: Color(0xFFEFE4CA),
    gold: Color(0xFFD1A45A),
    variant: 4,
  ),
  _CollectorFolioSpec(
    roman: 'VI',
    title: 'The Infinite Mind',
    studies: 150,
    price: 'IDR 39.000',
    bg: Color(0xFF231A2B),
    fg: Color(0xFFEFE7F5),
    gold: Color(0xFFC9A25E),
    variant: 5,
  ),
];

class _ArchiveOverlay extends StatefulWidget {
  final DvsPalette palette;
  final bool isIndonesian;
  final Set<String> grantedSeals;
  final ValueChanged<int> onSelectFolio;
  final VoidCallback onClose;

  const _ArchiveOverlay({
    required this.palette,
    required this.isIndonesian,
    required this.grantedSeals,
    required this.onSelectFolio,
    required this.onClose,
  });

  @override
  State<_ArchiveOverlay> createState() => _ArchiveOverlayState();
}

class _ArchiveOverlayState extends State<_ArchiveOverlay> {
  final ScrollController _shelfController = ScrollController();
  late _ArchiveSealMeta _inspectedSeal = const _ArchiveSealMeta(
    num: 'I',
    name: 'Curiositas',
    asset: 'assets/symbols/knowledge_seals/seal_k01_curiositas.svg',
    lore: 'All knowledge begins in quiet observation; the eye measures before the hand speaks.',
  );

  static const _sealNames = [
    'Curiositas',
    'Observatio',
    'Forma',
    'Numerus',
    'Littera',
    'Chroma',
    'Memoria',
    'Logica',
    'Symmetria',
    'Perspectiva',
    'Proportio',
    'Occultatio',
    'Illusio',
    'Aenigma',
    'Paradoxum',
    'Intuitio',
    'Abstractio',
    'Ingenium',
    'Chaos',
    'Mysterium',
    'Infinitum',
  ];

  static const _romans = [
    'I',
    'II',
    'III',
    'IV',
    'V',
    'VI',
    'VII',
    'VIII',
    'IX',
    'X',
    'XI',
    'XII',
    'XIII',
    'XIV',
    'XV',
    'XVI',
    'XVII',
    'XVIII',
    'XIX',
    'XX',
    'XXI',
  ];

  @override
  void dispose() {
    _shelfController.dispose();
    super.dispose();
  }

  void _slideShelf(double delta) {
    if (!_shelfController.hasClients) return;
    final target = (_shelfController.offset + delta).clamp(
      0.0,
      _shelfController.position.maxScrollExtent,
    );
    _shelfController.animateTo(
      target,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final isId = widget.isIndonesian;
    final earnedKnowledge = widget.grantedSeals
        .where((s) => s.startsWith('symbol_knowledge_'))
        .length;

    return Positioned.fill(
      child: Container(
        color: p.bgCanvas.withValues(alpha: 0.97),
        padding: const EdgeInsets.fromLTRB(26, 20, 26, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isId ? 'Arsip' : 'Archive',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                TouchLink(
                  onTap: widget.onClose,
                  child: Text(
                    isId ? 'Tutup x' : 'Close x',
                    style: TextStyle(
                      fontFamily: 'CormorantGaramond',
                      fontStyle: FontStyle.italic,
                      fontSize: 16,
                      color: p.inkSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: FadeScrollEdge(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isId
                              ? 'Manuskrip Hilang & Segel'
                              : 'The Lost Manuscript & Seals',
                          style: TextStyle(
                            fontFamily: 'CormorantGaramond',
                            fontWeight: FontWeight.w600,
                            fontSize: 19.5,
                            color: p.inkPrimary,
                          ),
                        ),
                        Text(
                          '$earnedKnowledge / 25',
                          style: TextStyle(
                            fontFamily: 'CormorantGaramond',
                            fontStyle: FontStyle.italic,
                            fontSize: 13.5,
                            color: p.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () => context.push('/manuscript'),
                        child: Text(
                          isId
                              ? 'Baca Gulungan The Lost Manuscript (21 Fragmen) ->'
                              : 'Read The Lost Manuscript Scroll (21 Leaves) ->',
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (var act = 0; act < 3; act++) ...[
                      Text(
                        act == 0
                            ? 'ACT I · THE AWAKENING'
                            : (act == 1
                                  ? 'ACT II · THE ENLIGHTENMENT'
                                  : 'ACT III · THE TRANSCENDENCE'),
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(fontSize: 8.5),
                      ),
                      const SizedBox(height: 8),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: 7,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 10,
                            ),
                        itemBuilder: (context, localIdx) {
                          final idx = act * 7 + localIdx;
                          final numStr = (idx + 1).toString().padLeft(2, '0');
                          final earned = widget.grantedSeals.contains(
                            'symbol_knowledge_$numStr',
                          );
                          final meta = _ArchiveSealMeta(
                            num: _romans[idx],
                            name: _sealNames[idx],
                            asset: DvsAssets.knowledgeSeals[idx],
                            lore: earned
                                ? 'All knowledge begins in quiet observation; the eye measures before the hand speaks.'
                                : 'Sealed within Codex ${_romans[idx]}.',
                          );
                          return Center(
                            child: InkWell(
                              onTap: () =>
                                  setState(() => _inspectedSeal = meta),
                              borderRadius: BorderRadius.circular(25),
                              child: Container(
                                width: 50,
                                height: 50,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: earned
                                        ? p.accentSecondary
                                        : p.borderHairline.withValues(
                                            alpha: 0.6,
                                          ),
                                    width: earned ? 1.0 : 0.7,
                                  ),
                                ),
                                child: earned
                                    ? SvgPicture.asset(
                                        meta.asset,
                                        width: 30,
                                        height: 30,
                                        colorFilter: ColorFilter.mode(
                                          p.inkPrimary,
                                          BlendMode.srcIn,
                                        ),
                                      )
                                    : Text(
                                        meta.num,
                                        style: TextStyle(
                                          fontFamily: 'CormorantGaramond',
                                          fontStyle: FontStyle.italic,
                                          fontSize: 13,
                                          color: p.inkSecondary.withValues(
                                            alpha: 0.72,
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                    ],
                    Text(
                      'ACTS & FINAL ENIGMA',
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(fontSize: 8.5),
                    ),
                    const SizedBox(height: 8),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 4,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 10,
                          ),
                      itemBuilder: (context, idx) {
                        const grandIds = [
                          'seal_act_01',
                          'seal_act_02',
                          'seal_act_03',
                          'seal_enigma',
                        ];
                        const grandLabels = [
                          'Act I',
                          'Act II',
                          'Act III',
                          'Omega',
                        ];
                        const grandNames = [
                          'The Awakening',
                          'The Enlightenment',
                          'The Transcendence',
                          'The Final Enigma',
                        ];
                        const grandLores = [
                          'Complete all seven Codices of Act I.',
                          'Complete all seven Codices of Act II.',
                          'Complete all seven Codices of Act III.',
                          'Awaits beyond the twenty-first Codex.',
                        ];
                        final earned = widget.grantedSeals.contains(
                          grandIds[idx],
                        );
                        final asset = idx < 3
                            ? DvsAssets.actSealAsset(idx + 1)
                            : 'assets/symbols/act_and_enigma/seal_enigma_final.svg';
                        final meta = _ArchiveSealMeta(
                          num: grandLabels[idx],
                          name: grandNames[idx],
                          asset: asset,
                          lore: grandLores[idx],
                        );
                        return Center(
                          child: InkWell(
                            onTap: () => setState(() => _inspectedSeal = meta),
                            borderRadius: BorderRadius.circular(25),
                            child: Container(
                              width: 50,
                              height: 50,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: earned
                                      ? p.accentSecondary
                                      : p.borderHairline.withValues(alpha: 0.6),
                                  width: earned ? 1.0 : 0.7,
                                ),
                              ),
                              child: earned
                                  ? SvgPicture.asset(
                                      meta.asset,
                                      width: 30,
                                      height: 30,
                                      colorFilter: ColorFilter.mode(
                                        p.inkPrimary,
                                        BlendMode.srcIn,
                                      ),
                                    )
                                  : Text(
                                      idx == 3 ? 'Ω' : _romans[idx],
                                      style: TextStyle(
                                        fontFamily: 'CormorantGaramond',
                                        fontStyle: FontStyle.italic,
                                        fontSize: 13,
                                        color: p.inkSecondary.withValues(
                                          alpha: 0.72,
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    const SizedBox(height: 4),
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 40,
                              height: 0.6,
                              color: p.accentSecondary.withValues(alpha: 0.5),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: Transform.rotate(
                                angle: math.pi / 4,
                                child: Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: p.accentSecondary,
                                      width: 0.8,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              width: 40,
                              height: 0.6,
                              color: p.accentSecondary.withValues(alpha: 0.5),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${_inspectedSeal.num}. ${_inspectedSeal.name.toUpperCase()}',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(fontSize: 9),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '“${_inspectedSeal.lore}”',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'CormorantGaramond',
                            fontStyle: FontStyle.italic,
                            fontSize: 15,
                            height: 1.45,
                            color: p.inkPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Divider(
                      height: 1,
                      thickness: 0.65,
                      color: p.borderHairline.withValues(alpha: 0.6),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'COLLECTOR\'S FOLIOS',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TouchLink(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              onTap: () => _slideShelf(-134),
                              child: Text(
                                '<-',
                                style: TextStyle(
                                  fontFamily: 'CormorantGaramond',
                                  fontSize: 15,
                                  color: p.inkSecondary,
                                ),
                              ),
                            ),
                            TouchLink(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              onTap: () => _slideShelf(134),
                              child: Text(
                                '->',
                                style: TextStyle(
                                  fontFamily: 'CormorantGaramond',
                                  fontSize: 15,
                                  color: p.inkSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 192,
                      child: ListView.separated(
                        controller: _shelfController,
                        scrollDirection: Axis.horizontal,
                        itemCount: _collectorFolios.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 14),
                        itemBuilder: (context, idx) {
                          final folio = _collectorFolios[idx];
                          return InkWell(
                            onTap: () => widget.onSelectFolio(idx),
                            child: SizedBox(
                              width: 118,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 118,
                                    height: 157,
                                    child: _FolioBookCover(
                                      folio: folio,
                                      isLarge: false,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${folio.studies} Studies · ${StoreCatalog.priceOf(folio.studies >= 125 ? StoreCatalog.skuFolioMaster : StoreCatalog.skuFolioStandard, isIndonesian: isId)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'CormorantGaramond',
                                      fontStyle: FontStyle.italic,
                                      fontSize: 12,
                                      color: p.inkSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FolioBookCover extends StatelessWidget {
  final _CollectorFolioSpec folio;
  final bool isLarge;

  const _FolioBookCover({required this.folio, required this.isLarge});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(2),
          bottomLeft: Radius.circular(2),
          topRight: Radius.circular(4),
          bottomRight: Radius.circular(4),
        ),
        gradient: RadialGradient(
          center: const Alignment(0.2, -0.3),
          radius: 1.0,
          colors: [folio.bg, const Color(0xFF0E0C0A)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(3, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 7,
            top: 0,
            bottom: 0,
            width: 0.8,
            child: ColoredBox(color: Colors.white.withValues(alpha: 0.14)),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: folio.gold.withValues(alpha: 0.45),
                    width: 0.6,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              isLarge ? 18 : 15,
              isLarge ? 14 : 11,
              isLarge ? 12 : 10,
              isLarge ? 14 : 11,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'FOLIO ${folio.roman}',
                  style: TextStyle(
                    fontFamily: 'CormorantGaramond',
                    fontSize: 8.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.8,
                    color: folio.gold,
                  ),
                ),
                CustomPaint(
                  size: Size(isLarge ? 52 : 40, isLarge ? 52 : 40),
                  painter: _FolioSacredGlyphPainter(
                    color: folio.gold,
                    variant: folio.variant,
                  ),
                ),
                Text(
                  folio.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'CormorantGaramond',
                    fontStyle: FontStyle.italic,
                    fontSize: isLarge ? 15.5 : 12.5,
                    height: 1.15,
                    color: folio.fg,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FolioSacredGlyphPainter extends CustomPainter {
  final Color color;
  final int variant;

  const _FolioSacredGlyphPainter({required this.color, required this.variant});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.40;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    canvas.drawCircle(
      Offset(cx, cy),
      r,
      paint..color = color.withValues(alpha: 0.55),
    );
    paint.color = color;

    switch (variant % 6) {
      case 0:
        canvas.drawLine(Offset(cx, cy - r), Offset(cx, cy + r), paint);
        canvas.drawCircle(Offset(cx, cy), r * 0.65, paint);
        canvas.drawCircle(Offset(cx, cy), 2.0, Paint()..color = color);
      case 1:
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(cx, cy),
            width: r * 1.3,
            height: r * 1.3,
          ),
          paint,
        );
        canvas.drawArc(
          Rect.fromCircle(center: Offset(cx, cy), radius: r * 0.65),
          0,
          math.pi * 1.35,
          false,
          paint,
        );
      case 2:
        final p1 = Path()
          ..moveTo(cx, cy - r * 0.85)
          ..lineTo(cx + r * 0.74, cy + r * 0.45)
          ..lineTo(cx - r * 0.74, cy + r * 0.45)
          ..close();
        final p2 = Path()
          ..moveTo(cx, cy + r * 0.85)
          ..lineTo(cx + r * 0.74, cy - r * 0.45)
          ..lineTo(cx - r * 0.74, cy - r * 0.45)
          ..close();
        canvas.drawPath(p1, paint);
        canvas.drawPath(p2, paint);
        canvas.drawCircle(Offset(cx, cy), r * 0.3, paint);
      case 3:
        for (final ang in [0.5, -0.5, 1.57]) {
          canvas.save();
          canvas.translate(cx, cy);
          canvas.rotate(ang);
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: r * 1.85,
              height: r * 0.72,
            ),
            paint,
          );
          canvas.restore();
        }
      case 4:
        canvas.drawCircle(Offset(cx, cy - r * 0.2), r * 0.45, paint);
        canvas.drawLine(
          Offset(cx, cy - r * 0.75),
          Offset(cx, cy + r * 0.85),
          paint,
        );
        canvas.drawLine(
          Offset(cx - r * 0.45, cy + r * 0.45),
          Offset(cx + r * 0.45, cy + r * 0.45),
          paint,
        );
      default:
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(cx, cy),
            width: r * 1.25,
            height: r * 1.25,
          ),
          paint,
        );
        canvas.save();
        canvas.translate(cx, cy);
        canvas.rotate(math.pi / 4);
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: r * 1.25,
            height: r * 1.25,
          ),
          paint,
        );
        canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _FolioSacredGlyphPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.variant != variant;
}

class _FolioPreviewOverlay extends StatelessWidget {
  final DvsPalette palette;
  final bool isIndonesian;
  final _CollectorFolioSpec folio;
  final bool isOwned;
  final VoidCallback onPreviewStudy;
  final VoidCallback onUnlockFolio;
  final VoidCallback onBackToArchive;

  const _FolioPreviewOverlay({
    required this.palette,
    required this.isIndonesian,
    required this.folio,
    required this.isOwned,
    required this.onPreviewStudy,
    required this.onUnlockFolio,
    required this.onBackToArchive,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: palette.bgCanvas.withValues(alpha: 0.97),
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 144,
              height: 192,
              child: _FolioBookCover(folio: folio, isLarge: true),
            ),
            const SizedBox(height: 16),
            Text(
              folio.title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              isOwned
                  ? (isIndonesian
                        ? '${folio.studies} Studi · Dimiliki Penuh'
                        : '${folio.studies} Studies · Full Volume Owned')
                  : '${folio.studies} Studies · 5 Free',
              style: TextStyle(
                fontFamily: 'CormorantGaramond',
                fontStyle: FontStyle.italic,
                fontSize: 15,
                color: palette.inkSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: palette.bgSurface.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: palette.borderHairline.withValues(alpha: 0.75),
                  width: 0.8,
                ),
              ),
              child: Text(
                switch (folio.variant) {
                  0 =>
                    isIndonesian
                        ? 'Mekanik Eksklusif: Refleksi Cermin Dua Sumbu (X + Y)'
                        : 'Exclusive Mechanic: Double-Axis Mirror Reflection (X + Y)',
                  1 =>
                    isIndonesian
                        ? 'Mekanik Eksklusif: Persegi Ajaib 3x3 (Magic Square)'
                        : 'Exclusive Mechanic: Renaissance 3x3 Magic Square',
                  2 =>
                    isIndonesian
                        ? 'Mekanik Eksklusif: Tuas Paradoks Beban Ganda'
                        : 'Exclusive Mechanic: Dual-Block Paradox Lever',
                  3 =>
                    isIndonesian
                        ? 'Mekanik Eksklusif: Matriks Geometri Raven 3x3'
                        : 'Exclusive Mechanic: 3x3 Geometric Raven Matrix',
                  4 =>
                    isIndonesian
                        ? 'Mekanik Eksklusif: Sandi Geser Firenze (Caesar Cipher)'
                        : 'Exclusive Mechanic: Florentine Caesar Cipher Law',
                  _ =>
                    isIndonesian
                        ? 'Mekanik Eksklusif: Sintesis Puncak 5 Hukum Folio (T8-T10)'
                        : 'Exclusive Mechanic: Master Synthesis of All 5 Folio Laws (T8-T10)',
                },
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'CormorantGaramond',
                  fontStyle: FontStyle.italic,
                  fontSize: 13.5,
                  color: palette.inkPrimary,
                ),
              ),
            ),
            const SizedBox(height: 18),
            SealTrigger(
              palette: palette,
              size: 64,
              onTap: onPreviewStudy,
              child: Text(
                isOwned
                    ? (isIndonesian ? 'Kajian' : 'Study')
                    : (isIndonesian ? 'Pratinjau' : 'Preview'),
                style: TextStyle(
                  fontFamily: 'CormorantGaramond',
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w600,
                  fontSize: 15.5,
                  color: palette.inkPrimary,
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (!isOwned)
              TouchLink(
                onTap: onUnlockFolio,
                child: Text(
                  isIndonesian
                      ? 'Buka Folio Penuh · ${StoreCatalog.priceOf(folio.studies >= 125 ? StoreCatalog.skuFolioMaster : StoreCatalog.skuFolioStandard, isIndonesian: true)}'
                      : 'Unlock Full Folio · ${StoreCatalog.priceOf(folio.studies >= 125 ? StoreCatalog.skuFolioMaster : StoreCatalog.skuFolioStandard, isIndonesian: false)}',
                  style: TextStyle(
                    fontFamily: 'CormorantGaramond',
                    fontStyle: FontStyle.italic,
                    fontSize: 15.5,
                    color: palette.accentSecondary,
                  ),
                ),
              ),
            TouchLink(
              onTap: onBackToArchive,
              child: Text(
                isIndonesian ? '<- Kembali ke Arsip' : '<- Back to Archive',
                style: TextStyle(
                  fontFamily: 'CormorantGaramond',
                  fontStyle: FontStyle.italic,
                  fontSize: 14.5,
                  color: palette.inkSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KeepsakeOverlay extends StatefulWidget {
  final DvsPalette palette;
  final bool isIndonesian;
  final String? personalityId;
  final String identityTitle;
  final String orientationLabel;
  final List<double>? dimensionRadii;
  final String epigraph;
  final String tendencies;
  final bool waxFrameOwned;
  final WaxSealStyle activeWaxSeal;
  final KeepsakeFrameStyle activeFrame;
  final ValueChanged<WaxSealStyle> onSelectWaxSeal;
  final ValueChanged<KeepsakeFrameStyle> onSelectFrame;
  final VoidCallback onUnlockPack;
  final VoidCallback onClose;

  const _KeepsakeOverlay({
    required this.palette,
    required this.isIndonesian,
    required this.personalityId,
    required this.identityTitle,
    required this.orientationLabel,
    this.dimensionRadii,
    required this.epigraph,
    required this.tendencies,
    required this.waxFrameOwned,
    required this.activeWaxSeal,
    required this.activeFrame,
    required this.onSelectWaxSeal,
    required this.onSelectFrame,
    required this.onUnlockPack,
    required this.onClose,
  });

  @override
  State<_KeepsakeOverlay> createState() => _KeepsakeOverlayState();
}

class _KeepsakeOverlayState extends State<_KeepsakeOverlay> {
  static const _keepsakeChannel = MethodChannel('com.davincisense/keepsake');
  final GlobalKey _plateKey = GlobalKey();
  String? _statusMessage;
  bool _busy = false;

  Future<void> _exportPlate({required bool forShare}) async {
    if (_busy) return;
    _busy = true;
    try {
      await WidgetsBinding.instance.endOfFrame;
      final boundary =
          _plateKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) {
        debugPrint('[Keepsake] RenderRepaintBoundary is null');
        return;
      }
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) return;
      final bytes = byteData.buffer.asUint8List();
      final ts = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'da_vinci_sense_keepsake_$ts.png';

      if (Platform.isAndroid) {
        if (forShare) {
          await _keepsakeChannel.invokeMethod<bool>('shareImage', {
            'bytes': bytes,
            'fileName': fileName,
            'text': 'Da Vinci Sense — ${widget.identityTitle}',
          });
        } else {
          await _keepsakeChannel.invokeMethod<String>('saveImage', {
            'bytes': bytes,
            'fileName': fileName,
          });
        }
      } else {
        final outPath =
            '${Directory.systemTemp.path}${Platform.pathSeparator}$fileName';
        await File(outPath).writeAsBytes(bytes, flush: true);
      }

      if (!mounted) return;
      setState(() {
        _statusMessage = widget.isIndonesian
            ? (forShare
                  ? 'Membuka menu bagikan...'
                  : 'Tersimpan di Galeri (Pictures/Da Vinci Sense)')
            : (forShare
                  ? 'Opening share sheet...'
                  : 'Saved to Gallery (Pictures/Da Vinci Sense)');
      });
    } catch (e) {
      debugPrint('[Keepsake] export error: $e');
      if (!mounted) return;
      setState(() {
        _statusMessage = widget.isIndonesian
            ? 'Gagal: $e'
            : 'Export failed: $e';
      });
    } finally {
      _busy = false;
    }
  }

  Color _waxColor(WaxSealStyle style) {
    return switch (style) {
      WaxSealStyle.crimson => const Color(0xFF8E2424),
      WaxSealStyle.florentineGold => const Color(0xFFB58934),
      WaxSealStyle.lapisLazuli => const Color(0xFF1F4B7A),
      WaxSealStyle.venetianEmerald => const Color(0xFF1E5C45),
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final isIndonesian = widget.isIndonesian;
    final frameColor = switch (widget.activeFrame) {
      KeepsakeFrameStyle.classicHairline => palette.accentSecondary.withValues(
        alpha: 0.65,
      ),
      KeepsakeFrameStyle.goldLeaf => const Color(0xFFC99B3B),
      KeepsakeFrameStyle.celestialAstrolabe => const Color(0xFF2B5B84),
    };
    final frameWidth = widget.activeFrame == KeepsakeFrameStyle.classicHairline
        ? 1.1
        : 2.2;
    return Positioned.fill(
      child: Container(
        color: palette.bgCanvas.withValues(alpha: 0.97),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'KEEPSAKE PORTRAIT',
                style: Theme.of(context).textTheme.labelSmall,
              ),
              const SizedBox(height: 12),
              RepaintBoundary(
                key: _plateKey,
                child: SizedBox(
                  width: 300,
                  child: AspectRatio(
                    aspectRatio: 4 / 5.35,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        gradient: RadialGradient(
                          center: const Alignment(0, -0.15),
                          radius: 1.05,
                          colors: [
                            Color.lerp(
                                  palette.bgCanvas,
                                  palette.accentSecondary,
                                  0.09,
                                ) ??
                                palette.bgCanvas,
                            palette.bgCanvas,
                            palette.bgSurface,
                          ],
                          stops: const [0.0, 0.56, 1.0],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.28),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          // Centered Vitruvian astrolabe watermark
                          Positioned.fill(
                            child: IgnorePointer(
                              child: Center(
                                child: Opacity(
                                  opacity: 0.065,
                                  child: SvgPicture.asset(
                                    'assets/branding/hero_sacred_geometry.svg',
                                    width: 224,
                                    height: 224,
                                    colorFilter: ColorFilter.mode(
                                      palette.accentSecondary,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Precision mathematically symmetric double frame + 4 corner ornaments
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _KeepsakeFramePainter(
                                outerColor: frameColor,
                                innerColor: palette.borderHairline.withValues(
                                  alpha: 0.72,
                                ),
                                outerWidth: frameWidth,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 22, 24, 18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'GEOMETRIA MENTIS',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        fontSize: 8.5,
                                        letterSpacing: 2.6,
                                      ),
                                ),
                                const SizedBox(height: 5),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: frameColor.withValues(alpha: 0.50),
                                      width: 0.75,
                                    ),
                                  ),
                                  child: Text(
                                    widget.orientationLabel,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          fontSize: 7.5,
                                          letterSpacing: 2.0,
                                          color: palette.inkSecondary,
                                        ),
                                  ),
                                ),
                                const Spacer(flex: 2),
                                SizedBox(
                                  width: 118,
                                  height: 118,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      CustomPaint(
                                        size: const Size(118, 118),
                                        painter: _KeepsakeConstellationPainter(
                                          inkColor: palette.inkPrimary,
                                          goldColor: palette.accentSecondary,
                                          radii: widget.dimensionRadii,
                                        ),
                                      ),
                                      Container(
                                        width: 56,
                                        height: 56,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: palette.bgCanvas.withValues(
                                            alpha: 0.90,
                                          ),
                                          border: Border.all(
                                            color: frameColor.withValues(
                                              alpha: 0.75,
                                            ),
                                            width: 0.95,
                                          ),
                                        ),
                                        child: SvgPicture.asset(
                                          DvsAssets.mindPersonalityAsset(
                                            widget.personalityId,
                                          ),
                                          width: 34,
                                          height: 34,
                                          colorFilter: ColorFilter.mode(
                                            palette.inkPrimary,
                                            BlendMode.srcIn,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Spacer(flex: 2),
                                Text(
                                  widget.identityTitle,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(
                                        fontSize: 25,
                                        letterSpacing: -0.2,
                                      ),
                                ),
                                const SizedBox(height: 6),
                                SvgPicture.asset(
                                  'assets/ui/ornament_editorial_divider.svg',
                                  width: 92,
                                  colorFilter: ColorFilter.mode(
                                    frameColor.withValues(alpha: 0.85),
                                    BlendMode.srcIn,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  child: Text(
                                    widget.epigraph,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'CormorantGaramond',
                                      fontStyle: FontStyle.italic,
                                      fontSize: 12.2,
                                      height: 1.28,
                                      color: palette.inkPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 5,
                                  runSpacing: 4,
                                  alignment: WrapAlignment.center,
                                  children: [
                                    for (final pill
                                        in widget.tendencies
                                            .split('·')
                                            .map((s) => s.trim())
                                            .where((s) => s.isNotEmpty)
                                            .take(3))
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: palette.bgSurface.withValues(
                                            alpha: 0.78,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          border: Border.all(
                                            color: palette.borderHairline
                                                .withValues(alpha: 0.78),
                                            width: 0.65,
                                          ),
                                        ),
                                        child: Text(
                                          pill,
                                          style: TextStyle(
                                            fontFamily: 'CormorantGaramond',
                                            fontStyle: FontStyle.italic,
                                            fontSize: 10,
                                            color: palette.inkPrimary,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const Spacer(flex: 2),
                                // Centered Wax Seal flanking symmetrical hairline rules
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        height: 0.7,
                                        color: palette.borderHairline
                                            .withValues(alpha: 0.70),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Container(
                                      width: 30,
                                      height: 30,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: RadialGradient(
                                          center: const Alignment(-0.3, -0.35),
                                          colors: [
                                            Color.lerp(
                                                  _waxColor(
                                                    widget.activeWaxSeal,
                                                  ),
                                                  Colors.white,
                                                  0.22,
                                                ) ??
                                                _waxColor(widget.activeWaxSeal),
                                            _waxColor(widget.activeWaxSeal),
                                            Color.lerp(
                                                  _waxColor(
                                                    widget.activeWaxSeal,
                                                  ),
                                                  Colors.black,
                                                  0.28,
                                                ) ??
                                                _waxColor(widget.activeWaxSeal),
                                          ],
                                        ),
                                        border: Border.all(
                                          color: Colors.white.withValues(
                                            alpha: 0.38,
                                          ),
                                          width: 1.0,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.24,
                                            ),
                                            blurRadius: 5,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Container(
                                        width: 21,
                                        height: 21,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white.withValues(
                                              alpha: 0.35,
                                            ),
                                            width: 0.65,
                                          ),
                                        ),
                                        child: Text(
                                          'DV',
                                          style: TextStyle(
                                            fontFamily: 'CormorantGaramond',
                                            fontWeight: FontWeight.w700,
                                            fontSize: 8.5,
                                            letterSpacing: 0.4,
                                            color: Colors.white.withValues(
                                              alpha: 0.94,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Container(
                                        height: 0.7,
                                        color: palette.borderHairline
                                            .withValues(alpha: 0.70),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'DA VINCI SENSE · VERSA MORPH',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        fontSize: 7.2,
                                        letterSpacing: 2.0,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  for (final seal in WaxSealStyle.values)
                    GestureDetector(
                      onTap: () {
                        if (seal != WaxSealStyle.crimson &&
                            !widget.waxFrameOwned) {
                          widget.onUnlockPack();
                          return;
                        }
                        widget.onSelectWaxSeal(seal);
                      },
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _waxColor(seal),
                          border: Border.all(
                            color: widget.activeWaxSeal == seal
                                ? palette.inkPrimary
                                : Colors.transparent,
                            width: 2.0,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  for (final frame in KeepsakeFrameStyle.values)
                    GestureDetector(
                      onTap: () {
                        if (frame != KeepsakeFrameStyle.classicHairline &&
                            !widget.waxFrameOwned) {
                          widget.onUnlockPack();
                          return;
                        }
                        widget.onSelectFrame(frame);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: widget.activeFrame == frame
                                ? palette.accentSecondary
                                : palette.borderHairline,
                            width: widget.activeFrame == frame ? 1.4 : 0.8,
                          ),
                        ),
                        child: Text(
                          switch (frame) {
                            KeepsakeFrameStyle.classicHairline => 'Classic',
                            KeepsakeFrameStyle.goldLeaf => 'Gold Leaf',
                            KeepsakeFrameStyle.celestialAstrolabe =>
                              'Astrolabe',
                          },
                          style: TextStyle(
                            fontFamily: 'CormorantGaramond',
                            fontSize: 12,
                            color: palette.inkPrimary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              if (_statusMessage != null) ...[
                const SizedBox(height: 10),
                Text(
                  _statusMessage!,
                  style: TextStyle(
                    fontFamily: 'CormorantGaramond',
                    fontStyle: FontStyle.italic,
                    fontSize: 13.5,
                    color: palette.accentSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TouchLink(
                    onTap: () => _exportPlate(forShare: true),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.share_outlined,
                          size: 16,
                          color: palette.accentSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isIndonesian ? 'Bagikan' : 'Share',
                          style: TextStyle(
                            fontFamily: 'CormorantGaramond',
                            fontStyle: FontStyle.italic,
                            fontSize: 16,
                            color: palette.accentSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  TouchLink(
                    onTap: () => _exportPlate(forShare: false),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.download_outlined,
                          size: 16,
                          color: palette.inkPrimary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isIndonesian ? 'Simpan' : 'Save',
                          style: TextStyle(
                            fontFamily: 'CormorantGaramond',
                            fontStyle: FontStyle.italic,
                            fontSize: 16,
                            color: palette.inkPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  TouchLink(
                    onTap: widget.onClose,
                    child: Text(
                      isIndonesian ? 'Tutup' : 'Close',
                      style: TextStyle(
                        fontFamily: 'CormorantGaramond',
                        fontStyle: FontStyle.italic,
                        fontSize: 15.5,
                        color: palette.inkSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MindPortraitOverlay extends StatefulWidget {
  final DvsPalette palette;
  final bool isIndonesian;
  final String identityTitle;
  final String orientationKey;
  final String epigraph;
  final String tendencies;
  final MindDossierData? dossier;
  final bool isIdentityRevealed;
  final bool unlocked;
  final bool collectorOwned;
  final int portraitIssuedSolves;
  final VoidCallback onUnlock;
  final VoidCallback onReissue;
  final VoidCallback onClose;

  const _MindPortraitOverlay({
    required this.palette,
    required this.isIndonesian,
    required this.identityTitle,
    required this.orientationKey,
    required this.epigraph,
    required this.tendencies,
    required this.dossier,
    required this.isIdentityRevealed,
    required this.unlocked,
    required this.collectorOwned,
    required this.portraitIssuedSolves,
    required this.onUnlock,
    required this.onReissue,
    required this.onClose,
  });

  @override
  State<_MindPortraitOverlay> createState() => _MindPortraitOverlayState();
}

class _MindPortraitOverlayState extends State<_MindPortraitOverlay> {
  static const _keepsakeChannel = MethodChannel('com.davincisense/keepsake');
  String? _pdfStatus;
  bool _exporting = false;

  static const _dimMeta = <String, Map<String, String>>{
    'logic': {
      'roman': 'I',
      'en': 'Logic',
      'id': 'Logika',
      'sub_en': 'Deductive Architecture & Causal Chains',
      'sub_id': 'Arsitektur Deduktif & Rantai Kausal',
      'trial_en': 'Graphs Mastery Trial & Endless Ascent',
      'trial_id': 'Ujian Graf Roda Gigi & Endless Ascent',
    },
    'memory': {
      'roman': 'II',
      'en': 'Memory',
      'id': 'Memori',
      'sub_en': 'Pattern Retention & Symbolic Recall',
      'sub_id': 'Retensi Pola & Daya Ingat Simbolik',
      'trial_en': 'Letters Mastery Trial & Codex Archive Studies',
      'trial_id': 'Ujian Huruf & Studi Arsip Codex',
    },
    'intuition': {
      'roman': 'III',
      'en': 'Intuition',
      'id': 'Intuisi',
      'sub_en': 'Holistic Leap & Rhythmic Insight',
      'sub_id': 'Lompatan Holistik & Kepekaan Irama',
      'trial_en': 'Rhythm Mastery Trial & Zen Mode',
      'trial_id': 'Ujian Irama & Mode Zen',
    },
    'precision': {
      'roman': 'IV',
      'en': 'Precision',
      'id': 'Presisi',
      'sub_en': 'Micro-Detail & Typographic Discipline',
      'sub_id': 'Ketelitian Mikro & Disiplin Tipografi',
      'trial_en': 'Typography Mastery Trial & Brain Madness',
      'trial_id': 'Ujian Tipografi & Brain Madness',
    },
    'creativity': {
      'roman': 'V',
      'en': 'Creativity',
      'id': 'Kreativitas',
      'sub_en': 'Lateral Synthesis & Divergent Framing',
      'sub_id': 'Sintesis Lateral & Sudut Pandang Baru',
      'trial_en': 'Endless Ascent & Offline Challenge Codes',
      'trial_id': 'Endless Ascent & Kode Tantangan Offline',
    },
    'perception': {
      'roman': 'VI',
      'en': 'Perception',
      'id': 'Persepsi',
      'sub_en': 'Visual Acuity, Pigment & Symmetry',
      'sub_id': 'Ketajaman Visual, Pigmen & Simetri',
      'trial_en': 'Color & Symbols Mastery Trials',
      'trial_id': 'Ujian Warna & Simbol Surya',
    },
    'numerical': {
      'roman': 'VII',
      'en': 'Numerical',
      'id': 'Numerik',
      'sub_en': 'Proportional Harmony & Balance',
      'sub_id': 'Harmoni Proporsi & Keseimbangan',
      'trial_en': 'Numbers & Scales Mastery Trials',
      'trial_id': 'Ujian Angka & Timbangan',
    },
    'spatial': {
      'roman': 'VIII',
      'en': 'Spatial',
      'id': 'Spasial',
      'sub_en': 'Geometric Structure & Rotational Clarity',
      'sub_id': 'Struktur Geometri & Orientasi Rotasi',
      'trial_en': 'Geometry Mastery Trial & Codex I–XV',
      'trial_id': 'Ujian Geometri & Codex I–XV',
    },
  };

  Map<String, dynamic> _buildGrandDossierPayload(
    MindDossierData data,
    String fileName,
    bool forShare,
  ) {
    final isId = widget.isIndonesian;
    final lang = isId ? 'id' : 'en';
    final now = DateTime.now();
    final dateLabel =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    final orientationLabel = switch (widget.orientationKey) {
      'exploratory' => isId ? 'Eksploratif' : 'Exploratory',
      'methodical' => isId ? 'Metodis' : 'Methodical',
      _ => isId ? 'Analitis' : 'Analytical',
    };

    final (cadenceTitle, cadenceBody) = switch (data.cadenceKey) {
      'independent' => (
        isId ? 'Pengamat Mandiri & Tajam' : 'Independent & Incisive Observer',
        isId
            ? 'Sebagian besar eksperimen Anda diselesaikan secara mandiri tanpa petunjuk. Anda cenderung membaca struktur menyeluruh sebelum mengetuk jawaban.'
            : 'The vast majority of your studies were solved independently without hints. You tend to inspect the full structural law before committing to an answer.',
      ),
      'exploratory' => (
        isId ? 'Eksplorator Reflektif' : 'Reflective Explorer',
        isId
            ? 'Anda menikmati proses menguji hipotesis dan memanfaatkan petunjuk sebagai jembatan untuk memahami aturan di balik tiap pola.'
            : 'You embrace hypothesis testing and use guided hints constructively to uncover the underlying law behind complex visual systems.',
      ),
      _ => (
        isId ? 'Deduktor Tenang & Seimbang' : 'Calm & Balanced Deductor',
        isId
            ? 'Anda memadukan ketelitian observasi dengan kesabaran ritmis, menjaga keseimbangan antara intuisi visual dan verifikasi langkah demi langkah.'
            : 'You balance quiet visual observation with steady verification, blending intuitive pattern recognition with methodical checks.',
      ),
    };

    final dimKeys = MindDimension.values.map((d) => d.name).toList();
    final dimLabels = [for (final k in dimKeys) _dimMeta[k]![lang]!];

    final strengths = <Map<String, String>>[];
    for (final k in data.topStrengthKeys) {
      final m = _dimMeta[k]!;
      strengths.add({
        'name': m[lang]!,
        'summary': isId
            ? 'Dimensi ${m['id']} muncul sebagai salah satu pilar paling dominan sepanjang 21 Codex Anda (${m['sub_id']}). Anda cepat menangkap keteraturan tersembunyi tanpa memerlukan petunjuk verbal.'
            : 'Your ${m['en']} dimension stands out as one of your dominant pillars across all 21 Codices (${m['sub_en']}). You discern hidden structure cleanly without verbal cues.',
        'reflection': isId
            ? 'Keunggulan ini memberi landasan kuat saat menghadapi pola berlapis di tingkat T7–T10.'
            : 'This natural pillar anchors your composure when navigating multi-layered T7–T10 studies.',
      });
    }

    final horizons = <Map<String, String>>[];
    for (final k in data.growthHorizonKeys) {
      final m = _dimMeta[k]!;
      horizons.add({
        'name': m[lang]!,
        'guidance': isId
            ? 'Dimensi ${m['id']} (${m['sub_id']}) merupakan ruang eksplorasi paling terbuka bagi Anda. Melatihnya secara berkala akan memperkaya kelenturan deduksi lintas primitif.'
            : 'Your ${m['en']} dimension (${m['sub_en']}) offers your widest horizon for further inquiry. Periodic practice here expands cross-primitive flexibility.',
        'trial': isId ? m['trial_id']! : m['trial_en']!,
      });
    }

    final dimensions = <Map<String, String>>[];
    for (var i = 0; i < dimKeys.length; i++) {
      final k = dimKeys[i];
      final m = _dimMeta[k]!;
      final res = data.resonanceLevels[i];
      final resLabel = switch (res) {
        'dominant' => isId ? 'Resonansi: Dominan' : 'Resonance: Dominant',
        'emerging' => isId ? 'Resonansi: Bertumbuh' : 'Resonance: Emerging',
        _ => isId ? 'Resonansi: Selaras' : 'Resonance: Harmonized',
      };
      final analysis = switch (res) {
        'dominant' =>
          isId
              ? 'Pada dimensi ${m['id']}, pikiran Anda menunjukkan kejernihan tinggi dan konsistensi penyelesaian mandiri. Pola yang berkaitan dengan ${m['sub_id'].toString().toLowerCase()} terasa alami bagi Anda.'
              : 'Within ${m['en']}, your mind demonstrates high clarity and independent consistency. Studies rooted in ${m['sub_en'].toString().toLowerCase()} align naturally with your deductive rhythm.',
        'emerging' =>
          isId
              ? 'Pada dimensi ${m['id']}, Anda menunjukkan pendekatan yang lebih hati-hati dan reflektif. Memberi jeda sejenak untuk mengurai ${m['sub_id'].toString().toLowerCase()} akan membuka sudut pandang baru.'
              : 'Within ${m['en']}, you adopt a more deliberate, reflective pace. Pausing to isolate ${m['sub_en'].toString().toLowerCase()} unlocks fresh deductive insight.',
        _ =>
          isId
              ? 'Dimensi ${m['id']} berada dalam keseimbangan yang stabil dan selaras dengan profil keseluruhan Anda, mendukung transisi mulus antar sembilan primitif visual.'
              : 'Your ${m['en']} dimension rests in steady harmony with your overall profile, supporting smooth transitions across all nine visual primitives.',
      };
      dimensions.add({
        'roman': m['roman']!,
        'name': m[lang]!,
        'subtitle': isId ? m['sub_id']! : m['sub_en']!,
        'resonance': resLabel,
        'analysis': analysis,
        'reflection': isId
            ? 'Dalam eksperimen Chronicle, dimensi ini melatih kesabaran dalam membaca relasi visual yang halus sebelum mengambil kesimpulan.'
            : 'Across Chronicle studies, this dimension cultivates patience in reading subtle visual relationships before drawing conclusions.',
        'practice': isId
            ? 'Rekomendasi pendalaman: ${m['trial_id']}.'
            : 'Recommended mastery path: ${m['trial_en']}.',
      });
    }

    return {
      'title': widget.identityTitle,
      'orientation': orientationLabel,
      'epigraph': widget.epigraph,
      'cadenceTitle': cadenceTitle,
      'cadenceBody': cadenceBody,
      'isIndonesian': isId,
      'dateLabel': dateLabel,
      'totalSolves': data.totalStorySolves,
      'completedCodices': data.completedCodices,
      'totalSeals': data.totalSeals,
      'radii': data.dimensionRadii,
      'dimensionLabels': dimLabels,
      'strengths': strengths,
      'horizons': horizons,
      'dimensions': dimensions,
      'fileName': fileName,
      'forShare': forShare,
    };
  }

  Future<void> _exportPdf({required bool forShare}) async {
    final data = widget.dossier;
    if (_exporting || data == null || !widget.isIdentityRevealed) return;
    _exporting = true;
    try {
      final ts = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'da_vinci_sense_grand_dossier_$ts.pdf';
      final payload = _buildGrandDossierPayload(data, fileName, forShare);

      if (Platform.isAndroid) {
        await _keepsakeChannel.invokeMethod<String>('exportPdf', payload);
      }
      if (!mounted) return;
      setState(() {
        _pdfStatus = widget.isIndonesian
            ? (forShare
                  ? 'Membuka menu bagikan Grand Dossier (13 Hal)...'
                  : 'Grand Dossier (13 Hal) tersimpan di Downloads/Da Vinci Sense')
            : (forShare
                  ? 'Opening Grand Dossier (13 Pages) share sheet...'
                  : 'Grand Dossier (13 Pages) saved to Downloads/Da Vinci Sense');
      });
    } catch (e) {
      debugPrint('[MindPortrait] exportPdf error: $e');
      if (!mounted) return;
      setState(() {
        _pdfStatus = widget.isIndonesian
            ? 'Gagal membuat PDF: $e'
            : 'PDF export failed: $e';
      });
    } finally {
      _exporting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final isIndonesian = widget.isIndonesian;
    final identityTitle = widget.identityTitle;
    final epigraph = widget.epigraph;
    final tendencies = widget.tendencies;
    final unlocked = widget.unlocked;
    return Positioned.fill(
      child: Container(
        color: palette.bgCanvas.withValues(alpha: 0.97),
        padding: const EdgeInsets.fromLTRB(26, 20, 26, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isIndonesian
                      ? 'Potret Pikiran Personal'
                      : 'Personal Mind Portrait',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontSize: 24),
                ),
                TouchLink(
                  onTap: widget.onClose,
                  child: Text(
                    isIndonesian ? 'Tutup x' : 'Close x',
                    style: TextStyle(
                      fontFamily: 'CormorantGaramond',
                      fontStyle: FontStyle.italic,
                      fontSize: 16,
                      color: palette.inkSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: FadeScrollEdge(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    Text(
                      'GEOMETRIA MENTIS · DOSSIER',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      identityTitle,
                      style: Theme.of(context).textTheme.displayLarge
                          ?.copyWith(fontSize: 30),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      epigraph,
                      style: TextStyle(
                        fontFamily: 'CormorantGaramond',
                        fontStyle: FontStyle.italic,
                        fontSize: 15.5,
                        color: palette.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isIndonesian
                          ? 'KECENDERUNGAN ALAMI'
                          : 'NATURAL TENDENCIES',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      tendencies,
                      style: TextStyle(
                        fontFamily: 'CormorantGaramond',
                        fontStyle: FontStyle.italic,
                        fontSize: 15,
                        color: palette.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      isIndonesian
                          ? 'GRAND DOSSIER · 13 HALAMAN A4'
                          : 'GRAND DOSSIER · 13 A4 PAGES',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isIndonesian
                          ? '• Hal. 1–2: Sampul Magister Completus & Peta Konstelasi 8-Dimensi\n• Hal. 3–4: Analisis Top 3 Kekuatan Alami & 2 Ruang Eksplorasi\n• Hal. 5–12: Bedah Mendalam 8 Dimensi Pikiran (1 Halaman per Dimensi)\n• Hal. 13: Rekam 3 Babak Chronicle & Kolofon Resmi Versa Morph'
                          : '• Pages 1–2: Magister Completus Cover & 8-Dimension Constellation Map\n• Pages 3–4: Top 3 Natural Strengths & 2 Horizons of Growth\n• Pages 5–12: Deep Chapters Across All 8 Mind Dimensions\n• Page 13: 3-Act Chronicle Ledger & Official Versa Morph Colophon',
                      style: TextStyle(
                        fontFamily: 'CormorantGaramond',
                        fontSize: 15.5,
                        height: 1.5,
                        color: palette.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ManuscriptCard(
                      palette: palette,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isIndonesian
                                ? 'SYARAT PENERBITAN DOSSIER'
                                : 'DOSSIER ISSUANCE REQUIREMENT',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            widget.isIdentityRevealed
                                ? (isIndonesian
                                      ? 'Geometria Mentis Terungkap · Progres: ${widget.dossier?.totalStorySolves ?? 0} / 1.050 (${widget.dossier?.completedCodices ?? 0} / 21 Codex). Edisi I IDR 35.000; pembaruan edisi berikutnya IDR 15.000 (Gratis bagi pemilik Collector\'s Edition).'
                                      : 'Geometria Mentis Revealed · Progress: ${widget.dossier?.totalStorySolves ?? 0} / 1,050 (${widget.dossier?.completedCodices ?? 0} / 21 Codices). Edition I IDR 35,000; future re-issues IDR 15,000 (Free for Collector\'s Edition owners).')
                                : (isIndonesian
                                      ? 'Progres Pengungkapan: ${widget.dossier?.totalStorySolves ?? 0} / 40 eksperimen valid. Selesaikan minimal 40 eksperimen hingga Geometria Mentis terungkap untuk menerbitkan PDF 13-halaman.'
                                      : 'Revelation Progress: ${widget.dossier?.totalStorySolves ?? 0} / 40 valid studies. Complete at least 40 studies until Geometria Mentis reveals to issue your 13-page PDF.'),
                            style: TextStyle(
                              fontFamily: 'CormorantGaramond',
                              fontStyle: FontStyle.italic,
                              fontSize: 14.5,
                              height: 1.4,
                              color: palette.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_pdfStatus != null) ...[
              const SizedBox(height: 6),
              Text(
                _pdfStatus!,
                style: TextStyle(
                  fontFamily: 'CormorantGaramond',
                  fontStyle: FontStyle.italic,
                  fontSize: 13.5,
                  color: palette.accentSecondary,
                ),
              ),
            ],
            const SizedBox(height: 10),
            if (!widget.isIdentityRevealed)
              Center(
                child: Text(
                  isIndonesian
                      ? 'Terkunci · Ungkap Geometria Mentis (40 Eksperimen) untuk Menerbitkan PDF'
                      : 'Locked · Reveal Geometria Mentis (40 Studies) to Issue PDF',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'CormorantGaramond',
                    fontStyle: FontStyle.italic,
                    fontSize: 15,
                    color: palette.inkSecondary,
                  ),
                ),
              )
            else if (!unlocked)
              SizedBox(
                width: double.infinity,
                child: TouchLink(
                  onTap: widget.onUnlock,
                  child: Text(
                    isIndonesian
                        ? 'Terbitkan Edisi I (13 Hal) · ${StoreCatalog.priceOf(StoreCatalog.skuMindPortrait, isIndonesian: true)} ->'
                        : 'Issue Edition I (13p) · ${StoreCatalog.priceOf(StoreCatalog.skuMindPortrait, isIndonesian: false)} ->',
                    style: TextStyle(
                      fontFamily: 'CormorantGaramond',
                      fontStyle: FontStyle.italic,
                      fontSize: 16.5,
                      color: palette.accentSecondary,
                    ),
                  ),
                ),
              )
            else ...[
              if (!widget.collectorOwned &&
                  (widget.dossier?.totalStorySolves ?? 0) >
                      widget.portraitIssuedSolves)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Center(
                    child: TouchLink(
                      onTap: widget.onReissue,
                      child: Text(
                        isIndonesian
                            ? 'Perbarui ke Edisi Terbaru · ${StoreCatalog.priceOf(StoreCatalog.skuMindPortraitReissue, isIndonesian: true)} ->'
                            : 'Re-Issue Updated Edition · ${StoreCatalog.priceOf(StoreCatalog.skuMindPortraitReissue, isIndonesian: false)} ->',
                        style: TextStyle(
                          fontFamily: 'CormorantGaramond',
                          fontStyle: FontStyle.italic,
                          fontSize: 15,
                          color: palette.accentSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TouchLink(
                    onTap: () => _exportPdf(forShare: true),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.share_outlined,
                          size: 16,
                          color: palette.accentSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isIndonesian
                              ? 'Bagikan PDF (13 Hal)'
                              : 'Share PDF (13p)',
                          style: TextStyle(
                            fontFamily: 'CormorantGaramond',
                            fontStyle: FontStyle.italic,
                            fontSize: 16,
                            color: palette.accentSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 22),
                  TouchLink(
                    onTap: () => _exportPdf(forShare: false),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.picture_as_pdf_outlined,
                          size: 16,
                          color: palette.inkPrimary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isIndonesian
                              ? 'Simpan PDF (13 Hal)'
                              : 'Save PDF (13p)',
                          style: TextStyle(
                            fontFamily: 'CormorantGaramond',
                            fontStyle: FontStyle.italic,
                            fontSize: 16,
                            color: palette.inkPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AtelierThemesOverlay extends StatelessWidget {
  final DvsPalette palette;
  final bool isIndonesian;
  final AppThemeMode selectedMode;
  final Set<AppThemeMode> ownedThemes;
  final int insightBalance;
  final String? notice;
  final ValueChanged<AppThemeMode> onSelectMode;
  final ValueChanged<AppThemeMode> onUnlockWithInsight;
  final ValueChanged<AppThemeMode> onUnlockWithIap;
  final VoidCallback onClose;

  const _AtelierThemesOverlay({
    required this.palette,
    required this.isIndonesian,
    required this.selectedMode,
    required this.ownedThemes,
    required this.insightBalance,
    required this.notice,
    required this.onSelectMode,
    required this.onUnlockWithInsight,
    required this.onUnlockWithIap,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final isOwned = ownedThemes.contains(selectedMode);
    return Positioned.fill(
      child: Container(
        color: palette.bgCanvas.withValues(alpha: 0.97),
        padding: const EdgeInsets.fromLTRB(26, 20, 26, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'The Atelier',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                TouchLink(
                  onTap: onClose,
                  child: Text(
                    isIndonesian ? 'Tutup x' : 'Close x',
                    style: TextStyle(
                      fontFamily: 'CormorantGaramond',
                      fontStyle: FontStyle.italic,
                      fontSize: 16,
                      color: palette.inkSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '24 PAPER & INK PALETTES',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                Text(
                  '$insightBalance Insight',
                  style: TextStyle(
                    fontFamily: 'CormorantGaramond',
                    fontStyle: FontStyle.italic,
                    fontSize: 14,
                    color: palette.inkSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: FadeScrollEdge(
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: AppThemeMode.values.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.08,
                  ),
                  itemBuilder: (context, idx) {
                    final mode = AppThemeMode.values[idx];
                    return AtelierSwatchCard(
                      mode: mode,
                      activePalette: palette,
                      selected: selectedMode == mode,
                      owned: ownedThemes.contains(mode),
                      isIndonesian: isIndonesian,
                      onTap: () => onSelectMode(mode),
                    );
                  },
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.only(top: 10),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: palette.borderHairline.withValues(alpha: 0.65),
                    width: 0.65,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        selectedMode.displayName,
                        style: TextStyle(
                          fontFamily: 'CormorantGaramond',
                          fontWeight: FontWeight.w600,
                          fontSize: 17.5,
                          color: palette.inkPrimary,
                        ),
                      ),
                      Text(
                        notice ??
                            (isOwned
                                ? (isIndonesian
                                      ? 'Palet Aktif'
                                      : 'Active Palette')
                                : (isIndonesian
                                      ? 'Pratinjau · Terkunci'
                                      : 'Previewing · Locked')),
                        style: TextStyle(
                          fontFamily: 'CormorantGaramond',
                          fontStyle: FontStyle.italic,
                          fontSize: 13.5,
                          color: notice != null
                              ? palette.stateWrong
                              : palette.accentSecondary,
                        ),
                      ),
                    ],
                  ),
                  if (!isOwned)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (selectedMode.canUnlockWithInsight)
                          TouchLink(
                            onTap: () => onUnlockWithInsight(selectedMode),
                            child: Text(
                              'Unlock · ${selectedMode.insightCost} Insight',
                              style: TextStyle(
                                fontFamily: 'CormorantGaramond',
                                fontStyle: FontStyle.italic,
                                fontSize: 14.5,
                                color: palette.inkPrimary,
                              ),
                            ),
                          )
                        else
                          Text(
                            isIndonesian
                                ? 'Eksklusif Patronage (IAP)'
                                : 'Patronage Exclusive (IAP)',
                            style: TextStyle(
                              fontFamily: 'CormorantGaramond',
                              fontStyle: FontStyle.italic,
                              fontSize: 13.5,
                              color: palette.inkSecondary,
                            ),
                          ),
                        TouchLink(
                          onTap: () => onUnlockWithIap(selectedMode),
                          child: Text(
                            'Buy · ${selectedMode.fullPriceLabelFor(isIndonesian: isIndonesian)}',
                            style: TextStyle(
                              fontFamily: 'CormorantGaramond',
                              fontStyle: FontStyle.italic,
                              fontSize: 14.5,
                              color: palette.accentSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Renders a rich qualitative 8-dimension star constellation polygon for the Keepsake share card
/// (purely artistic/visual silhouette — zero numeric scores per AGENTS.md §3.3).
class _KeepsakeConstellationPainter extends CustomPainter {
  final Color inkColor;
  final Color goldColor;
  final List<double>? radii;

  const _KeepsakeConstellationPainter({
    required this.inkColor,
    required this.goldColor,
    this.radii,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final maxR = size.width * 0.46;

    final ringPaint = Paint()
      ..color = inkColor.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    canvas.drawCircle(c, maxR, ringPaint);
    canvas.drawCircle(c, maxR * 0.68, ringPaint);

    final spokePaint = Paint()
      ..color = inkColor.withValues(alpha: 0.12)
      ..strokeWidth = 0.6;
    final normRadii = (radii != null && radii!.length == 8)
        ? radii!
        : const [0.76, 0.64, 0.82, 0.70, 0.68, 0.80, 0.66, 0.78];

    final poly = Path();
    final points = <Offset>[];
    for (var i = 0; i < 8; i++) {
      final a = (2 * math.pi * i / 8) - (math.pi / 2);
      canvas.drawLine(
        c,
        Offset(c.dx + maxR * math.cos(a), c.dy + maxR * math.sin(a)),
        spokePaint,
      );
      final r = maxR * normRadii[i].clamp(0.45, 0.96);
      final pt = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
      points.add(pt);
      if (i == 0) {
        poly.moveTo(pt.dx, pt.dy);
      } else {
        poly.lineTo(pt.dx, pt.dy);
      }
    }
    poly.close();

    canvas.drawPath(
      poly,
      Paint()
        ..color = goldColor.withValues(alpha: 0.18)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      poly,
      Paint()
        ..color = goldColor.withValues(alpha: 0.82)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.25,
    );

    final starPaint = Paint()..color = goldColor;
    for (final pt in points) {
      canvas.drawCircle(pt, 2.3, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _KeepsakeConstellationPainter oldDelegate) {
    return oldDelegate.inkColor != inkColor ||
        oldDelegate.goldColor != goldColor ||
        oldDelegate.radii != radii;
  }
}

/// Draws a mathematically symmetric Florentine Ex-Libris double frame
/// with notched corner brackets and corner diamonds on all 4 corners.
class _KeepsakeFramePainter extends CustomPainter {
  final Color outerColor;
  final Color innerColor;
  final double outerWidth;

  const _KeepsakeFramePainter({
    required this.outerColor,
    required this.innerColor,
    required this.outerWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final outerPaint = Paint()
      ..color = outerColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = outerWidth;
    final innerPaint = Paint()
      ..color = innerColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75;
    final accentFill = Paint()
      ..color = outerColor
      ..style = PaintingStyle.fill;

    // Outer & inner concentric frames
    final outerRect = Rect.fromLTWH(8, 8, size.width - 16, size.height - 16);
    final innerRect = Rect.fromLTWH(13, 13, size.width - 26, size.height - 26);
    canvas.drawRRect(
      RRect.fromRectAndRadius(outerRect, const Radius.circular(3)),
      outerPaint,
    );
    canvas.drawRect(innerRect, innerPaint);

    // Symmetric L-brackets & micro-diamonds on all 4 corners
    const arm = 12.0;
    const inset = 17.0;
    const d = 2.6;
    final corners = [
      (Offset(inset, inset), 1.0, 1.0),
      (Offset(size.width - inset, inset), -1.0, 1.0),
      (Offset(size.width - inset, size.height - inset), -1.0, -1.0),
      (Offset(inset, size.height - inset), 1.0, -1.0),
    ];
    for (final (origin, sx, sy) in corners) {
      canvas.drawLine(origin, origin + Offset(arm * sx, 0), outerPaint);
      canvas.drawLine(origin, origin + Offset(0, arm * sy), outerPaint);
      // Small diamond jewel at corner
      final diamond = Path()
        ..moveTo(origin.dx, origin.dy - d)
        ..lineTo(origin.dx + d, origin.dy)
        ..lineTo(origin.dx, origin.dy + d)
        ..lineTo(origin.dx - d, origin.dy)
        ..close();
      canvas.drawPath(diamond, accentFill);
    }
  }

  @override
  bool shouldRepaint(covariant _KeepsakeFramePainter oldDelegate) {
    return oldDelegate.outerColor != outerColor ||
        oldDelegate.innerColor != innerColor ||
        oldDelegate.outerWidth != outerWidth;
  }
}
