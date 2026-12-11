import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/audio_controller.dart';
import '../../core/monetization/store_catalog.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/florentine_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../app_state/app_providers.dart';
import '../app_state/session_coordinator.dart';
import '../legal/legal_document_screen.dart';

enum _QuickPlayOverlay { none, settings, patron }

/// Hub 1 — Asymmetric Vitruvian Atelier (Hub-and-Spoke without bottom navbar).
class QuickPlayScreen extends ConsumerStatefulWidget {
  const QuickPlayScreen({super.key});

  @override
  ConsumerState<QuickPlayScreen> createState() => _QuickPlayScreenState();
}

class _QuickPlayScreenState extends ConsumerState<QuickPlayScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbitController;
  _QuickPlayOverlay _overlay = _QuickPlayOverlay.none;

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 130),
    )..repeat();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final audio = ref.read(audioControllerProvider);
        unawaited(audio.playBgm(BgmMood.atelier));
        final scape = ref.read(appSettingsProvider).activeSoundscape;
        if (scape != AmbientSoundscape.none) {
          unawaited(audio.playAmbient(scape));
        }
      }
    });
  }

  @override
  void dispose() {
    _orbitController.dispose();
    super.dispose();
  }

  Future<void> _startMixedDiscovery() async {
    final repo = await ref.read(packRepositoryProvider.future);
    unawaited(
      ref.read(audioControllerProvider).vibrate(DvsHapticPattern.sealClick),
    );
    unawaited(ref.read(audioControllerProvider).playSfx('sfx_page_turn.wav'));
    final loader = SessionPuzzleLoader(
      engine: ref.read(senseEngineProvider),
      db: ref.read(databaseProvider),
      repo: repo,
      installSalt: ref.read(appSettingsProvider).installSalt,
    );
    final payload = await loader.loadNextQuickPlay(episodeCounter: 1);
    if (mounted) {
      context.push(
        '/play',
        extra: {'sessionKind': PlaySessionKind.quickPlay, 'payload': payload},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final l10n = AppLocalizations.of(context)!;
    final balanceAsync = ref.watch(walletBalanceProvider);
    final isId = settings.localeCode == 'id';

    return PopScope(
      canPop: _overlay == _QuickPlayOverlay.none,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _overlay != _QuickPlayOverlay.none) {
          setState(() => _overlay = _QuickPlayOverlay.none);
        }
      },
      child: Scaffold(
        body: ParchmentBackdrop(
          mode: settings.themeMode,
          child: SafeArea(
            child: Stack(
              children: [
                // Monumental Astrolabe bleeding gently from upper-right
                Positioned(
                  right: -76,
                  top: 32,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: 0.86,
                      child: RotationTransition(
                        turns: _orbitController,
                        child: SvgPicture.asset(
                          'assets/branding/hero_sacred_geometry.svg',
                          width: 280,
                          height: 280,
                          colorFilter:
                              settings.themeMode == AppThemeMode.renaissance
                              ? null
                              : ColorFilter.mode(p.inkPrimary, BlendMode.srcIn),
                        ),
                      ),
                    ),
                  ),
                ),
                LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(26, 20, 26, 22),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - 42).clamp(
                          0.0,
                          2000.0,
                        ),
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'ATELIER · f. 120',
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    TouchLink(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                        horizontal: 4,
                                      ),
                                      onTap: () => setState(
                                        () =>
                                            _overlay = _QuickPlayOverlay.patron,
                                      ),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          border: Border(
                                            bottom: BorderSide(
                                              color: p.borderHairline,
                                              width: 0.7,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          '${balanceAsync.value ?? 0} ${l10n.currencyInsight}',
                                          style: TextStyle(
                                            fontFamily: 'CormorantGaramond',
                                            fontStyle: FontStyle.italic,
                                            fontSize: 15,
                                            color: p.inkPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                      ),
                                      child: Text(
                                        '|',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: p.inkSecondary.withValues(
                                            alpha: 0.4,
                                          ),
                                        ),
                                      ),
                                    ),
                                    TouchLink(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                        horizontal: 4,
                                      ),
                                      onTap: () => setState(
                                        () => _overlay =
                                            _QuickPlayOverlay.settings,
                                      ),
                                      child: Text(
                                        l10n.settingsTitle,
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
                              ],
                            ),
                            SizedBox(
                              height: constraints.maxHeight < 650 ? 20 : 108,
                            ),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 235),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.todaysStudy,
                                    style: TextStyle(
                                      fontFamily: 'CormorantGaramond',
                                      fontStyle: FontStyle.italic,
                                      fontSize: 16,
                                      color: p.accentSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.mixedDiscovery,
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayLarge
                                        ?.copyWith(fontSize: 38, height: 1.04),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    l10n.nineVisualLaws,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          fontFamily: 'CormorantGaramond',
                                          fontStyle: FontStyle.italic,
                                          fontSize: 15.5,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            Row(
                              children: [
                                SealTrigger(
                                  palette: p,
                                  onTap: _startMixedDiscovery,
                                  child: Text(
                                    l10n.actionBegin,
                                    style: TextStyle(
                                      fontFamily: 'CormorantGaramond',
                                      fontStyle: FontStyle.italic,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 17,
                                      color: p.inkPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 18),
                                Text(
                                  l10n.tapToEnterStudy,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        fontFamily: 'CormorantGaramond',
                                        fontStyle: FontStyle.italic,
                                        fontSize: 14.5,
                                      ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            if (!settings.starterOwned &&
                                ((ref.watch(actSolvesProvider(1)).value ?? 0) +
                                        (ref
                                                .watch(actSolvesProvider(2))
                                                .value ??
                                            0) +
                                        (ref
                                                .watch(actSolvesProvider(3))
                                                .value ??
                                            0)) >=
                                    5)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () => setState(
                                    () => _overlay = _QuickPlayOverlay.patron,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: p.bgSurface.withValues(
                                        alpha: 0.72,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: p.accentSecondary.withValues(
                                          alpha: 0.55,
                                        ),
                                        width: 0.85,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            isId
                                                ? 'Apprentice\'s Satchel · +150 Insight & Tema Cobalt'
                                                : 'Apprentice\'s Satchel · +150 Insight & Cobalt Theme',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontFamily: 'CormorantGaramond',
                                              fontStyle: FontStyle.italic,
                                              fontSize: 13.5,
                                              color: p.inkPrimary,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${StoreCatalog.shortPriceOf(StoreCatalog.skuStarterSatchel, isIndonesian: isId)} ->',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(
                                                color: p.accentSecondary,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            Divider(
                              height: 1,
                              thickness: 0.7,
                              color: p.borderHairline.withValues(alpha: 0.65),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TouchLink(
                                  onTap: () => context.push('/chronicle'),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'CHRONICLE',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(fontSize: 8.5),
                                      ),
                                      Text(
                                        'I. Chronicle',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: 'CormorantGaramond',
                                          fontSize: 17,
                                          fontWeight: FontWeight.w600,
                                          color: p.inkPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                TouchLink(
                                  onTap: () => context.push('/almanac'),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        settings.currentDailyStreak > 0
                                            ? 'ALMANAC · ${settings.currentDailyStreak}D'
                                            : 'SOLAR ALMANAC',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(fontSize: 8.5),
                                      ),
                                      Text(
                                        isId
                                            ? 'Almanak Surya ->'
                                            : 'Daily & Weekly ->',
                                        style: TextStyle(
                                          fontFamily: 'CormorantGaramond',
                                          fontStyle: FontStyle.italic,
                                          fontSize: 16.5,
                                          color: p.inkPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: TouchLink(
                                    onTap: () => context.push('/infinitum'),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'ENDLESS',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(fontSize: 8.5),
                                        ),
                                        Text(
                                          'II. Infinitum',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontFamily: 'CormorantGaramond',
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: p.inkPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: TouchLink(
                                    onTap: () => context.push(
                                      '/my-mind',
                                      extra: 'archive',
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Text(
                                          l10n.navArchive.toUpperCase(),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(fontSize: 8.5),
                                        ),
                                        Text(
                                          l10n.sealsAndFolios,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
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
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: TouchLink(
                                    onTap: () => context.push('/my-mind'),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          l10n.navSanctuary.toUpperCase(),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(fontSize: 8.5),
                                        ),
                                        Text(
                                          'III. ${l10n.hubMyMind.split('&').first.trim()}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontFamily: 'CormorantGaramond',
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: p.inkPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (_overlay == _QuickPlayOverlay.settings)
                  _SettingsOverlay(
                    palette: p,
                    settings: settings,
                    ref: ref,
                    onOpenPatronage: () =>
                        setState(() => _overlay = _QuickPlayOverlay.patron),
                    onClose: () =>
                        setState(() => _overlay = _QuickPlayOverlay.none),
                  ),
                if (_overlay == _QuickPlayOverlay.patron)
                  _PatronageOverlay(
                    palette: p,
                    isIndonesian: isId,
                    insightBalance: balanceAsync.value ?? 0,
                    rewardedRemaining: settings.rewardedRemainingToday,
                    starterOwned: settings.starterOwned,
                    collectorOwned: settings.collectorOwned,
                    silenceOwned: settings.silenceOwned,
                    portraitOwned: settings.portraitOwned,
                    acousticOwned: settings.hasAllSoundscapes,
                    allThemesOwned:
                        settings.collectorOwned ||
                        settings.ownedThemes.length >=
                            AppThemeMode.values.length,
                    ownsSoundscape: settings.ownsSoundscape,
                    waxFrameOwned: settings.waxFramePackOwned,
                    onBuyAllThemes: () => ref
                        .read(appSettingsProvider.notifier)
                        .unlockAllThemes(),
                    onPreviewSoundscape: (scape) => unawaited(
                      ref
                          .read(audioControllerProvider)
                          .previewAmbientSample(scape),
                    ),
                    onBuySoundscape: (scape) async {
                      await ref
                          .read(appSettingsProvider.notifier)
                          .unlockSoundscape(scape);
                      await ref
                          .read(appSettingsProvider.notifier)
                          .setAmbientSoundscape(scape);
                      unawaited(
                        ref.read(audioControllerProvider).playAmbient(scape),
                      );
                    },
                    onBuyAcoustic: () async {
                      await ref
                          .read(appSettingsProvider.notifier)
                          .unlockAcousticChamber();
                      await ref
                          .read(appSettingsProvider.notifier)
                          .setAmbientSoundscape(AmbientSoundscape.firenzeRain);
                      unawaited(
                        ref
                            .read(audioControllerProvider)
                            .playAmbient(AmbientSoundscape.firenzeRain),
                      );
                    },
                    onBuyWaxFrame: () => ref
                        .read(appSettingsProvider.notifier)
                        .unlockWaxFramePack(),
                    onBuyInsightPouch: (amount) async {
                      final now = DateTime.now().millisecondsSinceEpoch;
                      await ref
                          .read(databaseProvider)
                          .applyWalletTransaction(
                            profileId: 'local_default',
                            idempotencyKey: 'insight_pouch_${amount}_$now',
                            delta: amount,
                            source: 'iap_insight_pouch',
                            referenceId: 'pouch_$amount',
                            nowEpochMs: now,
                          );
                    },
                    onBuyStreakShieldPack: () => ref
                        .read(appSettingsProvider.notifier)
                        .addStreakShieldCharges(3),
                    onBuyHintLedgerPack: () =>
                        ref.read(appSettingsProvider.notifier).addHintTokens(5),
                    hintTokens: settings.hintTokens,
                    streakShieldCharges: settings.streakShieldCharges,
                    onBuyStarter: () async {
                      if (settings.starterOwned) return;
                      final now = DateTime.now().millisecondsSinceEpoch;
                      await ref
                          .read(databaseProvider)
                          .applyWalletTransaction(
                            profileId: 'local_default',
                            idempotencyKey: 'starter_satchel_19k',
                            delta: 150,
                            source: 'iap_starter_pack',
                            referenceId: 'apprentice_satchel',
                            nowEpochMs: now,
                          );
                      await ref
                          .read(appSettingsProvider.notifier)
                          .grantStarterPack();
                    },
                    onBuyCollector: () => ref
                        .read(appSettingsProvider.notifier)
                        .grantPatronageEntitlement(
                          collector: true,
                          silence: true,
                          portrait: true,
                        ),
                    onBuySilence: () => ref
                        .read(appSettingsProvider.notifier)
                        .grantPatronageEntitlement(silence: true),
                    onBuyPortrait: () => ref
                        .read(appSettingsProvider.notifier)
                        .grantPatronageEntitlement(portrait: true),
                    onBrowseFolios: () {
                      setState(() => _overlay = _QuickPlayOverlay.none);
                      context.push('/my-mind', extra: 'archive');
                    },
                    onOpenAtelier: () {
                      setState(() => _overlay = _QuickPlayOverlay.none);
                      context.push('/my-mind', extra: 'atelier');
                    },
                    onClaimRewarded: () async {
                      if (settings.rewardedRemainingToday <= 0) return;
                      final slot = await ref
                          .read(appSettingsProvider.notifier)
                          .consumeDailyRewardedSlot();
                      if (slot <= 0) return;
                      final now = DateTime.now().millisecondsSinceEpoch;
                      final dateUtc = AppSettingsState.todayUtcDate();
                      await ref
                          .read(databaseProvider)
                          .applyWalletTransaction(
                            profileId: 'local_default',
                            idempotencyKey: 'rewarded_${dateUtc}_$slot',
                            delta: 25,
                            source: 'rewarded_ad',
                            referenceId: 'observe_insight',
                            nowEpochMs: now,
                          );
                    },
                    onClose: () =>
                        setState(() => _overlay = _QuickPlayOverlay.none),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsOverlay extends StatelessWidget {
  final DvsPalette palette;
  final AppSettingsState settings;
  final WidgetRef ref;
  final VoidCallback onOpenPatronage;
  final VoidCallback onClose;

  const _SettingsOverlay({
    required this.palette,
    required this.settings,
    required this.ref,
    required this.onOpenPatronage,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isId = settings.localeCode == 'id';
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
                  l10n.settingsTitle,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                TouchLink(
                  onTap: onClose,
                  child: Text(
                    isId ? 'Tutup x' : 'Close x',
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
                      isId ? 'PREFERENSI' : 'PREFERENCES',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 6),
                    _EditorialSettingRow(
                      palette: palette,
                      label:
                          AppLocalizations.of(context)?.languageLabel ??
                          'Language',
                      value:
                          AppSettingsState.supportedLanguages[settings
                              .localeCode] ??
                          'English',
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: palette.bgSurface,
                          title: Text(
                            AppLocalizations.of(context)?.languageLabel ??
                                'Language',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          content: SizedBox(
                            width: double.maxFinite,
                            height: 360,
                            child: ListView(
                              children: [
                                for (final entry
                                    in AppSettingsState
                                        .supportedLanguages
                                        .entries)
                                  ListTile(
                                    dense: true,
                                    title: Text(
                                      entry.value,
                                      style: TextStyle(
                                        fontFamily: 'CormorantGaramond',
                                        fontSize: 17.5,
                                        fontWeight:
                                            settings.localeCode == entry.key
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: settings.localeCode == entry.key
                                            ? palette.accentSecondary
                                            : palette.inkPrimary,
                                      ),
                                    ),
                                    trailing: settings.localeCode == entry.key
                                        ? Icon(
                                            Icons.check_rounded,
                                            size: 18,
                                            color: palette.accentSecondary,
                                          )
                                        : null,
                                    onTap: () {
                                      unawaited(
                                        ref
                                            .read(audioControllerProvider)
                                            .playSfx('sfx_switch_toggle.wav'),
                                      );
                                      ref
                                          .read(appSettingsProvider.notifier)
                                          .setLocale(entry.key);
                                      Navigator.of(ctx).pop();
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    _EditorialSettingRow(
                      palette: palette,
                      label: l10n.musicLabel,
                      value: settings.bgmEnabled
                          ? '${(settings.bgmVolume * 100).round()}%'
                          : l10n.labelOff,
                      onTap: () async {
                        final next = !settings.bgmEnabled;
                        if (next && settings.bgmVolume <= 0.01) {
                          await ref
                              .read(appSettingsProvider.notifier)
                              .setBgmVolume(0.55);
                        } else {
                          await ref
                              .read(appSettingsProvider.notifier)
                              .toggleBgm(next);
                        }
                        await ref
                            .read(audioControllerProvider)
                            .syncBgmPreference(next);
                      },
                    ),
                    _EditorialVolumeSlider(
                      palette: palette,
                      value: settings.bgmEnabled ? settings.bgmVolume : 0.0,
                      onChanged: (v) {
                        unawaited(
                          ref
                              .read(appSettingsProvider.notifier)
                              .setBgmVolume(v),
                        );
                        unawaited(
                          ref.read(audioControllerProvider).setBgmVolumeLive(v),
                        );
                      },
                    ),
                    _EditorialSettingRow(
                      palette: palette,
                      label: l10n.sfxLabel,
                      value: settings.sfxEnabled
                          ? '${(settings.sfxVolume * 100).round()}%'
                          : l10n.labelOff,
                      onTap: () async {
                        final next = !settings.sfxEnabled;
                        if (next && settings.sfxVolume <= 0.01) {
                          await ref
                              .read(appSettingsProvider.notifier)
                              .setSfxVolume(0.85);
                        } else {
                          await ref
                              .read(appSettingsProvider.notifier)
                              .toggleSfx(next);
                        }
                      },
                    ),
                    _EditorialVolumeSlider(
                      palette: palette,
                      value: settings.sfxEnabled ? settings.sfxVolume : 0.0,
                      onChanged: (v) => unawaited(
                        ref.read(appSettingsProvider.notifier).setSfxVolume(v),
                      ),
                      onChangeEnd: (v) {
                        if (v > 0.01) {
                          unawaited(
                            ref
                                .read(audioControllerProvider)
                                .playSfx('sfx_switch_toggle.wav'),
                          );
                        }
                      },
                    ),
                    _EditorialSettingRow(
                      palette: palette,
                      label: l10n.hapticsLabel,
                      value: switch (settings.hapticsLevel) {
                        0 => l10n.labelOff,
                        1 => isId ? 'Ringan' : 'Light',
                        2 => isId ? 'Sedang' : 'Medium',
                        _ => isId ? 'Kuat' : 'Strong',
                      },
                      onTap: () {
                        final next = (settings.hapticsLevel + 1) % 4;
                        unawaited(
                          ref
                              .read(appSettingsProvider.notifier)
                              .setHapticsLevel(next),
                        );
                        ref.read(audioControllerProvider).triggerHaptic(next);
                      },
                    ),
                    _EditorialVolumeSlider(
                      palette: palette,
                      value: settings.hapticsLevel / 3.0,
                      divisions: 3,
                      onChanged: (v) {
                        final lvl = (v * 3).round().clamp(0, 3);
                        if (lvl != settings.hapticsLevel) {
                          unawaited(
                            ref
                                .read(appSettingsProvider.notifier)
                                .setHapticsLevel(lvl),
                          );
                          ref.read(audioControllerProvider).triggerHaptic(lvl);
                        }
                      },
                    ),
                    _EditorialSettingRow(
                      palette: palette,
                      label: l10n.settingsAmbient,
                      value: !settings.hasAnyOwnedSoundscape
                          ? '${l10n.chronicleLocked} ->'
                          : (settings.activeSoundscape == AmbientSoundscape.none
                                ? l10n.labelOff
                                : settings.activeSoundscape.title(
                                    isIndonesian: isId,
                                  )),
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: palette.bgSurface,
                          title: Text(
                            l10n.settingsAmbient,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          content: SizedBox(
                            width: double.maxFinite,
                            child: ListView(
                              shrinkWrap: true,
                              children: [
                                ListTile(
                                  dense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  title: Text(
                                    l10n.labelOff,
                                    style: TextStyle(
                                      fontFamily: 'CormorantGaramond',
                                      fontSize: 17,
                                      fontWeight:
                                          settings.activeSoundscape ==
                                              AmbientSoundscape.none
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color:
                                          settings.activeSoundscape ==
                                              AmbientSoundscape.none
                                          ? palette.accentSecondary
                                          : palette.inkPrimary,
                                    ),
                                  ),
                                  trailing:
                                      settings.activeSoundscape ==
                                          AmbientSoundscape.none
                                      ? Icon(
                                          Icons.check_rounded,
                                          size: 18,
                                          color: palette.accentSecondary,
                                        )
                                      : null,
                                  onTap: () {
                                    ref
                                        .read(appSettingsProvider.notifier)
                                        .setAmbientSoundscape(
                                          AmbientSoundscape.none,
                                        );
                                    unawaited(
                                      ref
                                          .read(audioControllerProvider)
                                          .playAmbient(AmbientSoundscape.none),
                                    );
                                    Navigator.of(ctx).pop();
                                  },
                                ),
                                for (final scape
                                    in AmbientSoundscapeMeta.playable)
                                  ListTile(
                                    dense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    title: Text(
                                      scape.title(isIndonesian: isId),
                                      style: TextStyle(
                                        fontFamily: 'CormorantGaramond',
                                        fontSize: 17,
                                        fontWeight:
                                            settings.activeSoundscape == scape
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color:
                                            settings.activeSoundscape == scape
                                            ? palette.accentSecondary
                                            : (settings.ownsSoundscape(scape)
                                                  ? palette.inkPrimary
                                                  : palette.inkSecondary),
                                      ),
                                    ),
                                    trailing: settings.activeSoundscape == scape
                                        ? Icon(
                                            Icons.check_rounded,
                                            size: 18,
                                            color: palette.accentSecondary,
                                          )
                                        : (!settings.ownsSoundscape(scape)
                                              ? Text(
                                                  StoreCatalog.shortPriceOf(
                                                    scape.sku,
                                                    isIndonesian: isId,
                                                  ),
                                                  style: TextStyle(
                                                    fontFamily:
                                                        'CormorantGaramond',
                                                    fontStyle: FontStyle.italic,
                                                    fontSize: 13.5,
                                                    color:
                                                        palette.accentSecondary,
                                                  ),
                                                )
                                              : null),
                                    onTap: () {
                                      Navigator.of(ctx).pop();
                                      if (!settings.ownsSoundscape(scape)) {
                                        onOpenPatronage();
                                        return;
                                      }
                                      ref
                                          .read(appSettingsProvider.notifier)
                                          .setAmbientSoundscape(scape);
                                      unawaited(
                                        ref
                                            .read(audioControllerProvider)
                                            .playAmbient(scape),
                                      );
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (settings.hasAnyOwnedSoundscape)
                      _EditorialVolumeSlider(
                        palette: palette,
                        value: settings.ambientVolume,
                        onChanged: (v) {
                          unawaited(
                            ref
                                .read(appSettingsProvider.notifier)
                                .setAmbientVolume(v),
                          );
                          unawaited(
                            ref
                                .read(audioControllerProvider)
                                .setAmbientVolumeLive(v),
                          );
                        },
                      ),
                    const SizedBox(height: 22),
                    Text(
                      isId ? 'PRIVASI & EDISI' : 'PRIVACY & EDITION',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 6),
                    _EditorialSettingRow(
                      palette: palette,
                      label: l10n.settingsConsent,
                      value: '${l10n.actionOpen} ->',
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: palette.bgSurface,
                          title: Text(
                            isId
                                ? 'Preferensi Iklan & Privasi'
                                : 'Ad & Privacy Consent',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          content: Text(
                            isId
                                ? 'Da Vinci Sense mematuhi GDPR (EEA/UK), CCPA (AS), dan UU PDP. Permainan inti 100% offline tanpa pelacakan pribadi. Formulir persetujuan UMP/ATT akan aktif otomatis saat layanan iklan rilis publik dinyalakan.'
                                : 'Da Vinci Sense complies with GDPR (EEA/UK), CCPA (US), and global privacy laws. Core play is 100% offline with zero personal tracking. Regional UMP/ATT consent forms activate automatically when public ad services are enabled.',
                            style: TextStyle(
                              fontFamily: 'CormorantGaramond',
                              fontSize: 16,
                              color: palette.inkPrimary,
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(),
                              child: Text(
                                isId ? 'Tutup' : 'Close',
                                style: TextStyle(
                                  color: palette.accentSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    _EditorialSettingRow(
                      palette: palette,
                      label: l10n.settingsPrivacy,
                      value: '${l10n.actionRead} ->',
                      onTap: () => context.push(
                        '/legal',
                        extra: LegalDocType.privacyPolicy,
                      ),
                    ),
                    _EditorialSettingRow(
                      palette: palette,
                      label: l10n.settingsTerms,
                      value: '${l10n.actionRead} ->',
                      onTap: () => context.push(
                        '/legal',
                        extra: LegalDocType.termsOfService,
                      ),
                    ),
                    _EditorialSettingRow(
                      palette: palette,
                      label: l10n.settingsSupport,
                      value: '${l10n.actionOpen} ->',
                      onTap: () => context.push(
                        '/legal',
                        extra: LegalDocType.supportFaq,
                      ),
                    ),
                    _EditorialSettingRow(
                      palette: palette,
                      label: l10n.settingsAbout,
                      value: 'v1.3.0 ->',
                      onTap: () => context.push(
                        '/legal',
                        extra: LegalDocType.aboutCredits,
                      ),
                    ),
                    _EditorialSettingRow(
                      palette: palette,
                      label: l10n.settingsResetProgress,
                      value: '${l10n.actionReset} ->',
                      onTap: () => _confirmResetProgress(context, isId),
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

  void _confirmResetProgress(BuildContext context, bool isId) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: palette.bgSurface,
        title: Text(
          isId ? 'Atur Ulang Semua Progres?' : 'Reset All Progress?',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        content: Text(
          isId
              ? 'Progres Chronicle, saldo Insight, segel, dan riwayat Geometria Mentis di perangkat ini akan dihapus. Pembelian tema/patronage Anda tetap aman.'
              : 'Chronicle progress, Insight balance, seals, and Geometria Mentis history on this device will be cleared. Your owned themes and patronage entitlements remain intact.',
          style: TextStyle(
            fontFamily: 'CormorantGaramond',
            fontSize: 16,
            color: palette.inkPrimary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              isId ? 'Batal' : 'Cancel',
              style: TextStyle(color: palette.inkSecondary),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await ref.read(databaseProvider).resetAllProgress();
              await ref
                  .read(appSettingsProvider.notifier)
                  .resetGameplayProgress();
              ref.invalidate(mindIdentityProvider);
              ref.invalidate(mindDossierProvider);
              if (context.mounted) {
                onClose();
                context.go('/ftue');
              }
            },
            child: Text(
              isId ? 'Hapus Progres' : 'Reset Progress',
              style: TextStyle(color: palette.stateWrong),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditorialVolumeSlider extends StatelessWidget {
  final DvsPalette palette;
  final double value;
  final int? divisions;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;

  const _EditorialVolumeSlider({
    required this.palette,
    required this.value,
    this.divisions,
    required this.onChanged,
    this.onChangeEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: SliderTheme(
        data: SliderTheme.of(context).copyWith(
          trackHeight: 2.2,
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6.5),
          overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
          activeTrackColor: palette.accentPrimary,
          inactiveTrackColor: palette.borderHairline.withValues(alpha: 0.55),
          thumbColor: palette.accentSecondary,
          overlayColor: palette.accentSecondary.withValues(alpha: 0.16),
          tickMarkShape: SliderTickMarkShape.noTickMark,
        ),
        child: Slider(
          value: value.clamp(0.0, 1.0),
          divisions: divisions,
          onChanged: onChanged,
          onChangeEnd: onChangeEnd,
        ),
      ),
    );
  }
}

class _EditorialSettingRow extends StatelessWidget {
  final DvsPalette palette;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _EditorialSettingRow({
    required this.palette,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final row = Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: palette.borderHairline.withValues(alpha: 0.55),
            width: 0.65,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'CormorantGaramond',
              fontSize: 18,
              color: palette.inkPrimary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'CormorantGaramond',
              fontStyle: FontStyle.italic,
              fontSize: 15.5,
              color: palette.inkSecondary,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return row;
    return InkWell(onTap: onTap, child: row);
  }
}

class _PatronageOverlay extends StatelessWidget {
  final DvsPalette palette;
  final bool isIndonesian;
  final int insightBalance;
  final int rewardedRemaining;
  final bool starterOwned;
  final bool collectorOwned;
  final bool silenceOwned;
  final bool portraitOwned;
  final bool acousticOwned;
  final bool allThemesOwned;
  final bool Function(AmbientSoundscape) ownsSoundscape;
  final bool waxFrameOwned;
  final VoidCallback onBuyStarter;
  final VoidCallback onBuyCollector;
  final VoidCallback onBuySilence;
  final VoidCallback onBuyPortrait;
  final VoidCallback onBuyAllThemes;
  final ValueChanged<AmbientSoundscape> onPreviewSoundscape;
  final ValueChanged<AmbientSoundscape> onBuySoundscape;
  final VoidCallback onBuyAcoustic;
  final VoidCallback onBuyWaxFrame;
  final ValueChanged<int> onBuyInsightPouch;
  final VoidCallback onBuyStreakShieldPack;
  final VoidCallback onBuyHintLedgerPack;
  final int hintTokens;
  final int streakShieldCharges;
  final VoidCallback onBrowseFolios;
  final VoidCallback onOpenAtelier;
  final VoidCallback onClaimRewarded;
  final VoidCallback onClose;

  const _PatronageOverlay({
    required this.palette,
    required this.isIndonesian,
    required this.insightBalance,
    required this.rewardedRemaining,
    required this.starterOwned,
    required this.collectorOwned,
    required this.silenceOwned,
    required this.portraitOwned,
    required this.acousticOwned,
    required this.allThemesOwned,
    required this.ownsSoundscape,
    required this.waxFrameOwned,
    required this.onBuyStarter,
    required this.onBuyCollector,
    required this.onBuySilence,
    required this.onBuyPortrait,
    required this.onBuyAllThemes,
    required this.onPreviewSoundscape,
    required this.onBuySoundscape,
    required this.onBuyAcoustic,
    required this.onBuyWaxFrame,
    required this.onBuyInsightPouch,
    required this.onBuyStreakShieldPack,
    required this.onBuyHintLedgerPack,
    required this.hintTokens,
    required this.streakShieldCharges,
    required this.onBrowseFolios,
    required this.onOpenAtelier,
    required this.onClaimRewarded,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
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
                TouchLink(
                  onTap: onClose,
                  child: Text(
                    isIndonesian ? '<- Tutup' : '<- Close',
                    style: TextStyle(
                      fontFamily: 'CormorantGaramond',
                      fontStyle: FontStyle.italic,
                      fontSize: 16,
                      color: palette.inkSecondary,
                    ),
                  ),
                ),
                Text(
                  '$insightBalance INSIGHT',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Expanded(
              child: FadeScrollEdge(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    Text(
                      'The Patronage',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isIndonesian
                          ? 'Seluruh kisah inti tetap gratis selamanya. Dukung studio sesuai ritme Anda.'
                          : 'All core stories remain free forever. Support the studio at your own pace.',
                      style: TextStyle(
                        fontFamily: 'CormorantGaramond',
                        fontStyle: FontStyle.italic,
                        fontSize: 14.5,
                        color: palette.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (!starterOwned) ...[
                      InkWell(
                        onTap: onBuyStarter,
                        child: Container(
                          padding: const EdgeInsets.only(
                            left: 14,
                            top: 4,
                            bottom: 8,
                          ),
                          decoration: BoxDecoration(
                            border: Border(
                              left: BorderSide(
                                color: palette.accentPrimary,
                                width: 2.0,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'ONE-TIME STARTER OFFER',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: palette.accentPrimary,
                                        ),
                                  ),
                                  Text(
                                    StoreCatalog.priceOf(
                                      StoreCatalog.skuStarterSatchel,
                                      isIndonesian: isIndonesian,
                                    ),
                                    style: TextStyle(
                                      fontFamily: 'CormorantGaramond',
                                      fontStyle: FontStyle.italic,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                      color: palette.inkPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'The Apprentice\'s Satchel',
                                style: TextStyle(
                                  fontFamily: 'CormorantGaramond',
                                  fontWeight: FontWeight.w600,
                                  fontSize: 20,
                                  color: palette.inkPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isIndonesian
                                    ? '+150 Insight · Palet Eksklusif Cobalt · 72 Jam Bebas Iklan Interstitial'
                                    : '+150 Insight · Exclusive Cobalt Palette · 72h Interstitial-Free',
                                style: TextStyle(
                                  fontFamily: 'CormorantGaramond',
                                  fontStyle: FontStyle.italic,
                                  fontSize: 14,
                                  color: palette.inkSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    InkWell(
                      onTap: onBuyCollector,
                      child: Container(
                        padding: const EdgeInsets.only(
                          left: 14,
                          top: 4,
                          bottom: 8,
                        ),
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(
                              color: collectorOwned
                                  ? palette.stateCorrect
                                  : palette.accentSecondary,
                              width: 2.0,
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
                                  'CURATOR\'S BUNDLE',
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                                Text(
                                  collectorOwned
                                      ? (isIndonesian ? 'Dimiliki' : 'Owned')
                                      : StoreCatalog.priceOf(
                                          StoreCatalog.skuCollectorEdition,
                                          isIndonesian: isIndonesian,
                                        ),
                                  style: TextStyle(
                                    fontFamily: 'CormorantGaramond',
                                    fontStyle: FontStyle.italic,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                    color: collectorOwned
                                        ? palette.stateCorrect
                                        : palette.inkPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'The Collector\'s Edition · ALL-IN PASS',
                              style: TextStyle(
                                fontFamily: 'CormorantGaramond',
                                fontWeight: FontWeight.w600,
                                fontSize: 21,
                                color: palette.inkPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isIndonesian
                                  ? 'Hemat >70% · Bebas Iklan · 24 Tema · 6 Collector\'s Folios (625 Studi Eksklusif) · 10 Suara Ambient · Mind Portrait PDF · Wax Seal Pack'
                                  : 'Save >70% · Ad-Free · 24 Themes · 6 Collector\'s Folios (625 Exclusive Studies) · 10 Ambient Chambers · Mind Portrait PDF · Wax Seal Pack',
                              style: TextStyle(
                                fontFamily: 'CormorantGaramond',
                                fontStyle: FontStyle.italic,
                                fontSize: 13.5,
                                color: palette.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'PATRONAGE & EXPANSIONS',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 4),
                    _PatronageItemRow(
                      palette: palette,
                      title: 'Uninterrupted Silence',
                      subtitle: isIndonesian
                          ? 'Hapus iklan otomatis selamanya'
                          : 'Remove automatic ads permanently',
                      trailing: silenceOwned
                          ? (isIndonesian ? 'Dimiliki' : 'Owned')
                          : StoreCatalog.priceOf(
                              StoreCatalog.skuSilenceAtelier,
                              isIndonesian: isIndonesian,
                            ),
                      highlightTrailing: silenceOwned,
                      onTap: onBuySilence,
                    ),
                    _PatronageItemRow(
                      palette: palette,
                      title: 'The Lost Experiments',
                      subtitle: isIndonesian
                          ? '6 Collector\'s Folios · 625 studi baru'
                          : '6 Collector\'s Folios · 625 new studies',
                      trailing: isIndonesian ? 'Lihat ->' : 'Browse ->',
                      highlightTrailing: true,
                      onTap: onBrowseFolios,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'ATELIER & KEEPSAKES',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 4),
                    _PatronageItemRow(
                      palette: palette,
                      title: 'Atelier Paper & Ink',
                      subtitle: isIndonesian
                          ? '24 palet kertas & tinta'
                          : '24 paper & ink palettes',
                      trailing: isIndonesian ? '24 Tema ->' : '24 Themes ->',
                      highlightTrailing: true,
                      onTap: onOpenAtelier,
                    ),
                    _PatronageItemRow(
                      palette: palette,
                      title: isIndonesian
                          ? 'Koleksi Master Atelier (Semua 24 Tema)'
                          : 'Atelier Master Collection (All 24 Themes)',
                      subtitle: isIndonesian
                          ? 'Hemat >75% — buka seluruh 15 tema Premium & Masterwork sekaligus'
                          : 'Save >75% — unlock all 15 Premium & Masterwork palettes together',
                      trailing: allThemesOwned
                          ? (isIndonesian ? 'Dimiliki' : 'Owned')
                          : StoreCatalog.priceOf(
                              StoreCatalog.skuAtelierMasterCollection,
                              isIndonesian: isIndonesian,
                            ),
                      highlightTrailing: allThemesOwned,
                      onTap: onBuyAllThemes,
                    ),
                    _PatronageItemRow(
                      palette: palette,
                      title: 'Personal Mind Portrait',
                      subtitle: isIndonesian
                          ? 'Dossier kenang-kenangan & PDF cetak'
                          : 'Detailed keepsake dossier & printable PDF',
                      trailing: portraitOwned
                          ? (isIndonesian ? 'Terbuka' : 'Unlocked')
                          : StoreCatalog.priceOf(
                              StoreCatalog.skuMindPortrait,
                              isIndonesian: isIndonesian,
                            ),
                      highlightTrailing: portraitOwned,
                      onTap: onBuyPortrait,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'INSIGHT POUCHES · NO ADS NEEDED',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 4),
                    _PatronageItemRow(
                      palette: palette,
                      title: isIndonesian
                          ? 'Scholar\'s Pouch (+150 Insight)'
                          : 'Scholar\'s Pouch (+150 Insight)',
                      subtitle: isIndonesian
                          ? 'Top-up cepat untuk Hint, Skip, Streak Shield & Madness Continue'
                          : 'Instant top-up for Hints, Skips, Streak Shield & Madness Continue',
                      trailing: StoreCatalog.priceOf(
                        StoreCatalog.skuInsightPouchSmall,
                        isIndonesian: isIndonesian,
                      ),
                      highlightTrailing: false,
                      onTap: () => onBuyInsightPouch(150),
                    ),
                    _PatronageItemRow(
                      palette: palette,
                      title: isIndonesian
                          ? 'Master\'s Satchel (+500 Insight)'
                          : 'Master\'s Satchel (+500 Insight)',
                      subtitle: isIndonesian
                          ? 'Hemat 22% — cukup untuk puluhan studi & 1 tema Apprentice'
                          : 'Save 22% — ample reserve for studies & an Apprentice theme',
                      trailing: StoreCatalog.priceOf(
                        StoreCatalog.skuInsightPouchLarge,
                        isIndonesian: isIndonesian,
                      ),
                      highlightTrailing: false,
                      onTap: () => onBuyInsightPouch(500),
                    ),
                    _PatronageItemRow(
                      palette: palette,
                      title: isIndonesian
                          ? 'Archivist\'s Chest (+1.200 Insight)'
                          : 'Archivist\'s Chest (+1,200 Insight)',
                      subtitle: isIndonesian
                          ? 'Hemat 33% — cadangan Insight jangka panjang tanpa iklan'
                          : 'Save 33% — long-term Insight reserve with zero ads',
                      trailing: StoreCatalog.priceOf(
                        StoreCatalog.skuInsightChestLarge,
                        isIndonesian: isIndonesian,
                      ),
                      highlightTrailing: false,
                      onTap: () => onBuyInsightPouch(1200),
                    ),
                    _PatronageItemRow(
                      palette: palette,
                      title: isIndonesian
                          ? 'Solar Streak Shield Pack (3x)${streakShieldCharges > 0 ? " · Stok: $streakShieldCharges" : ""}'
                          : 'Solar Streak Shield Pack (3x)${streakShieldCharges > 0 ? " · Stock: $streakShieldCharges" : ""}',
                      subtitle: isIndonesian
                          ? '3 perisai siap pakai untuk melindungi Daily Sun Streak di Almanak'
                          : '3 stored shields to safeguard your Daily Sun streak anytime',
                      trailing: StoreCatalog.priceOf(
                        StoreCatalog.skuStreakShieldPack,
                        isIndonesian: isIndonesian,
                      ),
                      highlightTrailing: false,
                      onTap: onBuyStreakShieldPack,
                    ),
                    _PatronageItemRow(
                      palette: palette,
                      title: isIndonesian
                          ? 'Scholar\'s Hint Ledger (5x Token)${hintTokens > 0 ? " · Stok: $hintTokens" : ""}'
                          : 'Scholar\'s Hint Ledger (5x Tokens)${hintTokens > 0 ? " · Stock: $hintTokens" : ""}',
                      subtitle: isIndonesian
                          ? '5 token petunjuk instan tanpa memotong saldo Insight'
                          : '5 instant Hint tokens usable anytime without spending Insight',
                      trailing: StoreCatalog.priceOf(
                        StoreCatalog.skuHintLedgerPack,
                        isIndonesian: isIndonesian,
                      ),
                      highlightTrailing: false,
                      onTap: onBuyHintLedgerPack,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'ACOUSTIC CHAMBERS · 10 AMBIENT SOUNDSCAPES',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 4),
                    for (final scape in AmbientSoundscapeMeta.playable)
                      _PatronageItemRow(
                        palette: palette,
                        title: scape.title(isIndonesian: isIndonesian),
                        subtitle: scape.subtitle(isIndonesian: isIndonesian),
                        secondaryActionLabel: ownsSoundscape(scape)
                            ? null
                            : (isIndonesian ? 'Dengar 10d' : 'Sample 10s'),
                        onSecondaryAction: ownsSoundscape(scape)
                            ? null
                            : () => onPreviewSoundscape(scape),
                        trailing: ownsSoundscape(scape)
                            ? (isIndonesian ? 'Dimiliki' : 'Owned')
                            : StoreCatalog.priceOf(
                                scape.sku,
                                isIndonesian: isIndonesian,
                              ),
                        highlightTrailing: ownsSoundscape(scape),
                        onTap: () => onBuySoundscape(scape),
                      ),
                    _PatronageItemRow(
                      palette: palette,
                      title: isIndonesian
                          ? 'Paket Lengkap 10 Ruang Akustik'
                          : 'Complete 10 Acoustic Chambers',
                      subtitle: isIndonesian
                          ? 'Hemat 49% — buka seluruh 10 suara ambient sekaligus'
                          : 'Save 49% — unlock all 10 ambient chambers together',
                      trailing: acousticOwned || collectorOwned
                          ? (isIndonesian ? 'Dimiliki' : 'Owned')
                          : StoreCatalog.priceOf(
                              StoreCatalog.skuAcousticChamber,
                              isIndonesian: isIndonesian,
                            ),
                      highlightTrailing: acousticOwned || collectorOwned,
                      onTap: onBuyAcoustic,
                    ),
                    _PatronageItemRow(
                      palette: palette,
                      title: isIndonesian
                          ? 'Stempel Lilin & Bingkai Emas'
                          : 'Wax Seals & Gold Frames',
                      subtitle: isIndonesian
                          ? '4 stempel lilin & 3 bingkai kartu Keepsake + sampul PDF'
                          : '4 wax seals & 3 bespoke Keepsake card + PDF frames',
                      trailing: waxFrameOwned || collectorOwned
                          ? (isIndonesian ? 'Dimiliki' : 'Owned')
                          : StoreCatalog.priceOf(
                              StoreCatalog.skuWaxFramePack,
                              isIndonesian: isIndonesian,
                            ),
                      highlightTrailing: waxFrameOwned || collectorOwned,
                      onTap: onBuyWaxFrame,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'EXTRA INSIGHT',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 4),
                    _PatronageItemRow(
                      palette: palette,
                      title: 'Observe for Insight (+25)',
                      subtitle: isIndonesian
                          ? 'Tonton tayangan singkat · Sisa $rewardedRemaining hari ini'
                          : 'Watch a short film · $rewardedRemaining remaining today',
                      trailing: isIndonesian ? 'Tonton ->' : 'Watch ->',
                      highlightTrailing: true,
                      onTap: onClaimRewarded,
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: TouchLink(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isIndonesian
                                    ? 'Status pembelian & kepemilikan telah disinkronkan.'
                                    : 'Purchases and entitlements synchronized.',
                              ),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        },
                        child: Text(
                          isIndonesian
                              ? 'Pulihkan Pembelian Sebelumnya'
                              : 'Restore Previous Purchases',
                          style: TextStyle(
                            fontFamily: 'CormorantGaramond',
                            fontStyle: FontStyle.italic,
                            fontSize: 14,
                            color: palette.inkSecondary,
                          ),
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
    );
  }
}

class _PatronageItemRow extends StatelessWidget {
  final DvsPalette palette;
  final String title;
  final String subtitle;
  final String trailing;
  final bool highlightTrailing;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;
  final VoidCallback onTap;

  const _PatronageItemRow({
    required this.palette,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.highlightTrailing,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: palette.borderHairline.withValues(alpha: 0.55),
              width: 0.6,
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'CormorantGaramond',
                      fontWeight: FontWeight.w600,
                      fontSize: 17.5,
                      color: palette.inkPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: 'CormorantGaramond',
                      fontStyle: FontStyle.italic,
                      fontSize: 13,
                      color: palette.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (secondaryActionLabel != null && onSecondaryAction != null) ...[
              const SizedBox(width: 8),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: onSecondaryAction,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: palette.accentSecondary.withValues(alpha: 0.65),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    secondaryActionLabel!,
                    style: TextStyle(
                      fontFamily: 'CormorantGaramond',
                      fontStyle: FontStyle.italic,
                      fontSize: 12.5,
                      color: palette.accentSecondary,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(width: 10),
            Text(
              trailing,
              style: TextStyle(
                fontFamily: 'CormorantGaramond',
                fontStyle: FontStyle.italic,
                fontSize: 14.5,
                color: highlightTrailing
                    ? palette.accentSecondary
                    : palette.inkPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
