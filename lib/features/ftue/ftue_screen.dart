import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/audio_controller.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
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
                    SvgPicture.asset(
                      'assets/branding/logo_sigil.svg',
                      width: 112,
                      height: 112,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      l10n.appName,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontSize: 34, letterSpacing: 0.6),
                    ),
                    const SizedBox(height: 10),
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
                      width: 180,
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
                  height: 52,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: p.accentPrimary,
                      foregroundColor: p.brightness == Brightness.dark
                          ? const Color(0xFF12151C)
                          : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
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
                    child: Text(
                      settings.localeCode == 'id'
                          ? 'Masuk ke Atelier'
                          : 'Enter the Atelier',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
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
