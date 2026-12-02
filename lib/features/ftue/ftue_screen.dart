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

class FtueScreen extends ConsumerWidget {
  const FtueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(height: 12),
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: p.bgSurface.withValues(alpha: 0.7),
                        border: Border.all(
                          color: p.accentSecondary.withValues(alpha: 0.65),
                          width: 1.2,
                        ),
                      ),
                      child: SvgPicture.asset(
                        'assets/branding/logo_sigil.svg',
                        width: 92,
                        height: 92,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'CODEX PRIMA · ATELIER',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.appName,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displayLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.tagline,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: p.accentSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SvgPicture.asset(
                      'assets/ui/ornament_editorial_divider.svg',
                      width: 170,
                      colorFilter: ColorFilter.mode(
                        p.accentSecondary.withValues(alpha: 0.8),
                        BlendMode.srcIn,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      settings.localeCode == 'id'
                          ? 'Eksperimen deduksi visual tanpa pengatur waktu wajib. Amati polanya, ketuk 1-2 kali untuk menjawab.'
                          : 'Visual deduction experiments without mandatory timers. Observe the law and answer in 1-2 taps.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
                SizedBox(
                  width: double.infinity,
                  child: FlorentineButton(
                    palette: p,
                    label: settings.localeCode == 'id'
                        ? 'Masuk ke Atelier'
                        : 'Enter the Atelier',
                    icon: Icons.auto_awesome_outlined,
                    onPressed: () async {
                      unawaited(
                        ref
                            .read(audioControllerProvider)
                            .playSfx('sfx_page_turn.wav'),
                      );
                      unawaited(
                        ref
                            .read(audioControllerProvider)
                            .playBgm(BgmMood.atelier),
                      );
                      await ref
                          .read(appSettingsProvider.notifier)
                          .completeFtue();
                      if (context.mounted) {
                        context.go('/quick-play');
                      }
                    },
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
