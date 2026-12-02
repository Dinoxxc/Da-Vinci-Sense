import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/audio/audio_controller.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../engine/sense_engine.dart';
import '../../l10n/app_localizations.dart';
import '../app_state/app_providers.dart';

class MyMindScreen extends ConsumerWidget {
  const MyMindScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final l10n = AppLocalizations.of(context)!;
    final mindAsync = ref.watch(mindIdentityProvider);
    final packAsync = ref.watch(packRepositoryProvider);

    return ParchmentBackdrop(
      mode: settings.themeMode,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              l10n.hubMyMind,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            mindAsync.when(
              data: (dto) {
                final repo = packAsync.value;
                final meta = repo?.getPersonalityById(dto.personalityId);
                final title = meta != null
                    ? meta.title.resolve(settings.localeCode)
                    : (dto.readiness == ReadinessState.unknown
                          ? (settings.localeCode == 'id'
                                ? 'Pikiran Belum Terungkap'
                                : 'Undiscovered Mind')
                          : (settings.localeCode == 'id'
                                ? 'Dalam Kebangkitan'
                                : 'Awakening Mind'));

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          'assets/ui/ui_my_mind.svg',
                          width: 48,
                          height: 48,
                          colorFilter: ColorFilter.mode(
                            p.accentSecondary,
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.geometriaMentis,
                                style: TextStyle(
                                  fontFamily: 'JetBrainsMono',
                                  fontSize: 11,
                                  color: p.accentSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                title,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                settings.localeCode == 'id'
                                    ? '24 kepribadian setara tanpa skor numerik atau peringkat.'
                                    : '24 equal qualitative identities with zero numerical scores.',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
            ),
            const SizedBox(height: 20),
            Text(
              settings.localeCode == 'id'
                  ? 'Tema & Pengaturan'
                  : 'Theme & Preferences',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      settings.localeCode == 'id'
                          ? 'Tema Visual'
                          : 'Visual Theme',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    SegmentedButton<AppThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: AppThemeMode.renaissance,
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Renaissance'),
                          ),
                        ),
                        ButtonSegment(
                          value: AppThemeMode.nocturne,
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Nocturne'),
                          ),
                        ),
                        ButtonSegment(
                          value: AppThemeMode.monochrome,
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Mono'),
                          ),
                        ),
                      ],
                      selected: {settings.themeMode},
                      onSelectionChanged: (sel) {
                        ref
                            .read(audioControllerProvider)
                            .playSfx('sfx_switch_toggle.wav');
                        ref
                            .read(appSettingsProvider.notifier)
                            .setTheme(sel.first);
                      },
                    ),
                    const SizedBox(height: 16),
                    Text(
                      settings.localeCode == 'id' ? 'Bahasa' : 'Language',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'en', label: Text('English (EN)')),
                        ButtonSegment(
                          value: 'id',
                          label: Text('Indonesia (ID)'),
                        ),
                      ],
                      selected: {settings.localeCode},
                      onSelectionChanged: (sel) {
                        ref
                            .read(audioControllerProvider)
                            .playSfx('sfx_switch_toggle.wav');
                        ref
                            .read(appSettingsProvider.notifier)
                            .setLocale(sel.first);
                      },
                    ),
                    const Divider(height: 28),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('BGM (Chamber & Lute)'),
                      value: settings.bgmEnabled,
                      onChanged: (v) async {
                        await ref
                            .read(appSettingsProvider.notifier)
                            .toggleBgm(v);
                        await ref
                            .read(audioControllerProvider)
                            .syncBgmPreference(v);
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('SFX'),
                      value: settings.sfxEnabled,
                      onChanged: (v) =>
                          ref.read(appSettingsProvider.notifier).toggleSfx(v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        settings.localeCode == 'id'
                            ? 'Getar Taktil (Haptics)'
                            : 'Haptic Feedback',
                      ),
                      value: settings.hapticsEnabled,
                      onChanged: (v) => ref
                          .read(appSettingsProvider.notifier)
                          .toggleHaptics(v),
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
