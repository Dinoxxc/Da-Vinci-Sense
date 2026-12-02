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

class FtueScreen extends ConsumerStatefulWidget {
  const FtueScreen({super.key});

  @override
  ConsumerState<FtueScreen> createState() => _FtueScreenState();
}

class _FtueScreenState extends ConsumerState<FtueScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbitController;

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
    ref.listen<bool>(appSettingsProvider.select((s) => s.ftueCompleted), (
      _,
      done,
    ) {
      if (done && context.mounted) {
        context.go('/quick-play');
      }
    });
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
                          width: constraints.maxHeight < 620 ? 140 : 196,
                          height: constraints.maxHeight < 620 ? 140 : 196,
                          colorFilter:
                              settings.themeMode == AppThemeMode.renaissance
                              ? null
                              : ColorFilter.mode(p.inkPrimary, BlendMode.srcIn),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.appName,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.displayLarge
                            ?.copyWith(fontSize: 38),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.tagline,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: p.accentSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 250),
                        child: Text(
                          settings.localeCode == 'id'
                              ? 'Studi deduksi visual yang tenang tanpa batas waktu. Amati hukumnya dalam 1–2 ketukan.'
                              : 'Silent studies in geometry, number, and form — unhurried by any clock.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                fontFamily: 'CormorantGaramond',
                                fontStyle: FontStyle.italic,
                                fontSize: 15.5,
                              ),
                        ),
                      ),
                      const Spacer(),
                      SealTrigger(
                        key: const Key('ftue_enter_seal'),
                        palette: p,
                        onTap: _enterAtelier,
                        child: SvgPicture.asset(
                          'assets/ui/ui_chronicle.svg',
                          width: 24,
                          height: 24,
                          colorFilter: ColorFilter.mode(
                            p.inkPrimary,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        settings.localeCode == 'id'
                            ? 'SENTUH SEGEL UNTUK MASUK'
                            : 'TOUCH THE SEAL TO BEGIN',
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(fontSize: 9.5),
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
