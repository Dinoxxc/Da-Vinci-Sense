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

  Future<void> _launchProcedural({
    required String mode,
    required BgmMood mood,
    required DifficultyTier tier,
  }) async {
    final repo = await ref.read(packRepositoryProvider.future);
    final loader = SessionPuzzleLoader(
      engine: ref.read(senseEngineProvider),
      db: ref.read(databaseProvider),
      repo: repo,
    );
    final payload = loader.loadNextInfinitum(
      mode: mode,
      episodeCounter: _episodeCounter++,
      tier: tier,
    );
    unawaited(ref.read(audioControllerProvider).playBgm(mood));
    unawaited(ref.read(audioControllerProvider).playSfx('sfx_page_turn.wav'));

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

    return ParchmentBackdrop(
      mode: settings.themeMode,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            FlorentineSectionHeader(
              palette: p,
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
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: ManuscriptCard(
        palette: palette,
        showFlourish: true,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SvgPicture.asset(
              iconAsset,
              width: 28,
              height: 28,
              colorFilter: ColorFilter.mode(
                palette.accentPrimary,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: palette.inkSecondary),
          ],
        ),
      ),
    );
  }
}
