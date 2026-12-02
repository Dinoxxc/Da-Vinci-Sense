import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/audio_controller.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/florentine_widgets.dart';
import '../../engine/sense_engine.dart';
import '../../l10n/app_localizations.dart';
import '../app_state/app_providers.dart';
import '../app_state/session_coordinator.dart';

class InfinitumScreen extends ConsumerStatefulWidget {
  const InfinitumScreen({super.key});

  @override
  ConsumerState<InfinitumScreen> createState() => _InfinitumScreenState();
}

class _InfinitumScreenState extends ConsumerState<InfinitumScreen> {
  int _episodeCounter = 1;

  Future<void> _launchPayload(
    ActiveExperimentPayload payload,
    BgmMood mood,
  ) async {
    unawaited(ref.read(audioControllerProvider).playBgm(mood));
    unawaited(ref.read(audioControllerProvider).playSfx('sfx_page_turn.wav'));

    if (mounted) {
      context.push(
        '/play',
        extra: {'sessionKind': PlaySessionKind.infinitum, 'payload': payload},
      );
    }
  }

  Future<SessionPuzzleLoader> _loader() async {
    final repo = await ref.read(packRepositoryProvider.future);
    return SessionPuzzleLoader(
      engine: ref.read(senseEngineProvider),
      db: ref.read(databaseProvider),
      repo: repo,
    );
  }

  Future<void> _launchProcedural({
    required String mode,
    required BgmMood mood,
    required DifficultyTier tier,
  }) async {
    final loader = await _loader();
    final payload = loader.loadNextInfinitum(
      mode: mode,
      episodeCounter: _episodeCounter++,
      tier: tier,
    );
    await _launchPayload(payload, mood);
  }

  Future<void> _launchDailyOrWeekly({required bool isWeekly}) async {
    final loader = await _loader();
    final payload = loader.loadDailyOrWeekly(isWeekly: isWeekly);
    await _launchPayload(payload, BgmMood.goldenRatio);
  }

  Future<void> _launchFinalEnigma(int stage) async {
    final loader = await _loader();
    final payload = loader.loadFinalEnigmaStage(stage);
    await _launchPayload(payload, BgmMood.enigma);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final l10n = AppLocalizations.of(context)!;

    return ParchmentBackdrop(
      mode: settings.themeMode,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            FlorentineSectionHeader(
              palette: p,
              eyebrow: 'PROCEDURAL ENGINE · 9 PRIMITIVES',
              title: l10n.hubInfinitum,
              subtitle: settings.localeCode == 'id'
                  ? 'Generator prosedural 9 primitif visual bersambung.'
                  : 'Continuous procedural generator across all 9 visual primitives.',
            ),
            const SizedBox(height: 16),
            _ModeCard(
              palette: p,
              iconAsset: 'assets/ui/ui_infinitum.svg',
              title: 'Infinite Mixed (9 Primitives)',
              subtitle: settings.localeCode == 'id'
                  ? 'Campuran acak personal lintas seluruh 9 primitif visual.'
                  : 'Personal procedural mix across all 9 visual primitives.',
              onTap: () => _launchProcedural(
                mode: 'infinite_mixed',
                mood: BgmMood.goldenRatio,
                tier: DifficultyTier.t4,
              ),
            ),
            const SizedBox(height: 12),
            _ModeCard(
              palette: p,
              iconAsset: 'assets/ui/ui_daily_sun.svg',
              title: 'Zen Mode',
              subtitle: settings.localeCode == 'id'
                  ? 'Kontemplasi tenang bebas tekanan dan bebas iklan paksa.'
                  : 'Untimed quiet contemplation with zero forced ads.',
              onTap: () => _launchProcedural(
                mode: 'zen',
                mood: BgmMood.zen,
                tier: DifficultyTier.t2,
              ),
            ),
            const SizedBox(height: 12),
            _ModeCard(
              palette: p,
              iconAsset: 'assets/ui/ui_trial_laurel.svg',
              title: 'Brain Madness',
              subtitle: settings.localeCode == 'id'
                  ? 'Tantangan fokus berirama cepat untuk deduksi tingkat lanjut.'
                  : 'Brisk high-focus deduction cadence.',
              onTap: () => _launchProcedural(
                mode: 'brain_madness',
                mood: BgmMood.madness,
                tier: DifficultyTier.t7,
              ),
            ),
            const SizedBox(height: 12),
            _ModeCard(
              palette: p,
              iconAsset: 'assets/ui/ui_daily_sun.svg',
              title: 'Daily Mystery',
              subtitle: settings.localeCode == 'id'
                  ? 'Seed deterministik harian UTC (1x hadiah per hari).'
                  : 'Deterministic UTC daily seed (1x reward per day).',
              onTap: () => _launchDailyOrWeekly(isWeekly: false),
            ),
            const SizedBox(height: 12),
            _ModeCard(
              palette: p,
              iconAsset: 'assets/ui/ui_compass.svg',
              title: 'Weekly Enigma',
              subtitle: settings.localeCode == 'id'
                  ? 'Tantangan mingguan UTC dengan kompleksitas lebih tinggi.'
                  : 'Weekly UTC challenge at elevated synthesis tier.',
              onTap: () => _launchDailyOrWeekly(isWeekly: true),
            ),
            const SizedBox(height: 20),
            FlorentineSectionHeader(
              palette: p,
              eyebrow: 'THE GRAND TRIAD · AD-FREE',
              title: 'Final Enigma',
              subtitle: settings.localeCode == 'id'
                  ? 'Tiga tahap penutup agung, 100% bebas iklan.'
                  : 'Three-stage grand finale, 100% ad-free.',
            ),
            const SizedBox(height: 12),
            ManuscriptCard(
              palette: p,
              highlighted: true,
              showFlourish: true,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  for (final stage in [1, 2, 3]) ...[
                    if (stage > 1) const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _launchFinalEnigma(stage),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: p.bgCanvas.withValues(alpha: 0.72),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: p.accentSecondary.withValues(alpha: 0.65),
                              width: 1.0,
                            ),
                          ),
                          child: Column(
                            children: [
                              RomanBadge(palette: p, numeral: toRoman(stage)),
                              const SizedBox(height: 8),
                              Text(
                                'Stage $stage',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontSize: 13.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final DvsPalette palette;
  final String iconAsset;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ModeCard({
    required this.palette,
    required this.iconAsset,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ManuscriptCard(
      palette: palette,
      showFlourish: true,
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: palette.accentPrimary.withValues(alpha: 0.10),
              border: Border.all(
                color: palette.accentSecondary.withValues(alpha: 0.55),
                width: 1.0,
              ),
            ),
            child: SvgPicture.asset(
              iconAsset,
              width: 22,
              height: 22,
              colorFilter: ColorFilter.mode(
                palette.accentPrimary,
                BlendMode.srcIn,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 3),
                Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios,
            size: 14,
            color: palette.accentSecondary,
          ),
        ],
      ),
    );
  }
}
