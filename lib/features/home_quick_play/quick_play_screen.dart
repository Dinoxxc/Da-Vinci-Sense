import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/audio_controller.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/florentine_widgets.dart';
import '../../l10n/app_localizations.dart';
import '../app_state/app_providers.dart';
import '../app_state/session_coordinator.dart';

/// Hub 1 — Asymmetric Vitruvian Atelier (Hub-and-Spoke without bottom navbar).
class QuickPlayScreen extends ConsumerStatefulWidget {
  const QuickPlayScreen({super.key});

  @override
  ConsumerState<QuickPlayScreen> createState() => _QuickPlayScreenState();
}

class _QuickPlayScreenState extends ConsumerState<QuickPlayScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbitController;

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 130),
    )..repeat();
  }

  @override
  void dispose() {
    _orbitController.dispose();
    super.dispose();
  }

  Future<void> _startMixedDiscovery() async {
    final repo = await ref.read(packRepositoryProvider.future);
    unawaited(ref.read(audioControllerProvider).playSfx('sfx_page_turn.wav'));
    final loader = SessionPuzzleLoader(
      engine: ref.read(senseEngineProvider),
      db: ref.read(databaseProvider),
      repo: repo,
    );
    final payload = await loader.loadNextQuickPlay(episodeCounter: 1);
    if (mounted) {
      context.push(
        '/play',
        extra: {'sessionKind': PlaySessionKind.quickPlay, 'payload': payload},
      );
    }
  }

  Future<void> _startDailySun() async {
    final repo = await ref.read(packRepositoryProvider.future);
    unawaited(ref.read(audioControllerProvider).playSfx('sfx_page_turn.wav'));
    final loader = SessionPuzzleLoader(
      engine: ref.read(senseEngineProvider),
      db: ref.read(databaseProvider),
      repo: repo,
    );
    final payload = loader.loadDailyOrWeekly(isWeekly: false);
    if (mounted) {
      context.push(
        '/play',
        extra: {'sessionKind': PlaySessionKind.infinitum, 'payload': payload},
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

    return Scaffold(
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
                              Text(
                                '${balanceAsync.value ?? 0} ${l10n.currencyInsight}',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      fontFamily: 'CormorantGaramond',
                                      fontStyle: FontStyle.italic,
                                      fontSize: 15,
                                      color: p.inkPrimary,
                                    ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: constraints.maxHeight < 650 ? 48 : 118,
                          ),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 235),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isId ? 'Studi Hari Ini' : 'Today\'s Study',
                                  style: TextStyle(
                                    fontFamily: 'CormorantGaramond',
                                    fontStyle: FontStyle.italic,
                                    fontSize: 16,
                                    color: p.accentSecondary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isId
                                      ? 'Penemuan\nCampuran'
                                      : 'Mixed\nDiscovery',
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge
                                      ?.copyWith(fontSize: 38, height: 1.04),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  isId
                                      ? 'Sembilan hukum visual, menanti dalam urutan tenang.'
                                      : 'Nine visual laws, waiting in quiet sequence.',
                                  style: Theme.of(context).textTheme.bodyMedium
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
                                  isId ? 'Mulai' : 'Begin',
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
                                isId
                                    ? 'Ketuk untuk masuk\nke ruang studi'
                                    : 'Tap to enter\nthe study',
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                onTap: _startDailySun,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'DAILY SUN',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(fontSize: 8.5),
                                    ),
                                    Text(
                                      isId
                                          ? 'Benih Harian ->'
                                          : 'The Sun Seed ->',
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
                              TouchLink(
                                onTap: () => context.push('/infinitum'),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'ENDLESS & TRIALS',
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
                                        fontSize: 17,
                                        fontWeight: FontWeight.w600,
                                        color: p.inkPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              TouchLink(
                                onTap: () => context.push('/my-mind'),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'SANCTUARY',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(fontSize: 8.5),
                                    ),
                                    Text(
                                      'III. My Mind',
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
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
