import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/audio/audio_controller.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/florentine_widgets.dart';
import '../../engine/sense_engine.dart';
import '../../l10n/app_localizations.dart';
import '../app_state/app_providers.dart';

final grantedSealsProvider = StreamProvider<Set<String>>((ref) {
  return ref.watch(databaseProvider).watchGrantedSealIds();
});

class MyMindScreen extends ConsumerWidget {
  const MyMindScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final l10n = AppLocalizations.of(context)!;
    final mindAsync = ref.watch(mindIdentityProvider);
    final packAsync = ref.watch(packRepositoryProvider);
    final sealsAsync = ref.watch(grantedSealsProvider);
    final grantedSeals = sealsAsync.value ?? const <String>{};

    return ParchmentBackdrop(
      mode: settings.themeMode,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            FlorentineSectionHeader(
              palette: p,
              eyebrow: 'GEOMETRIA MENTIS · ARCHIVE',
              title: l10n.hubMyMind,
              subtitle: l10n.geometriaMentis,
            ),
            const SizedBox(height: 14),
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

                return ManuscriptCard(
                  palette: p,
                  highlighted: true,
                  showFlourish: true,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: p.bgCanvas.withValues(alpha: 0.7),
                              border: Border.all(
                                color: p.accentSecondary,
                                width: 1.2,
                              ),
                            ),
                            child: SvgPicture.asset(
                              'assets/ui/ui_my_mind.svg',
                              width: 30,
                              height: 30,
                              colorFilter: ColorFilter.mode(
                                p.accentSecondary,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.geometriaMentis.toUpperCase(),
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  title,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        settings.localeCode == 'id'
                            ? '24 kepribadian setara tanpa skor numerik atau peringkat.'
                            : '24 equal qualitative identities with zero numerical scores.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 14),
                      FlorentineButton(
                        palette: p,
                        filled: false,
                        icon: Icons.ios_share,
                        label: settings.localeCode == 'id'
                            ? 'Pratinjau Kartu Bagikan'
                            : 'Share Card Preview',
                        onPressed: () => _showShareCardDialog(
                          context,
                          p: p,
                          identityTitle: title,
                          isIndonesian: settings.localeCode == 'id',
                        ),
                      ),
                    ],
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
            ),
            const SizedBox(height: 20),
            Text(
              settings.localeCode == 'id'
                  ? 'Koleksi 21 Segel Pengetahuan'
                  : '21 Knowledge Seals Collection',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            ManuscriptCard(
              palette: p,
              padding: const EdgeInsets.all(14),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 21,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemBuilder: (context, idx) {
                  final numStr = (idx + 1).toString().padLeft(2, '0');
                  final sealId = 'symbol_knowledge_$numStr';
                  final earned = grantedSeals.contains(sealId);
                  return Tooltip(
                    message: 'Codex ${idx + 1}',
                    child: SvgPicture.asset(
                      earned
                          ? 'assets/symbols/$sealId.svg'
                          : 'assets/ui/ui_seal_socket_empty.svg',
                      colorFilter: earned
                          ? null
                          : ColorFilter.mode(
                              p.inkSecondary.withValues(alpha: 0.45),
                              BlendMode.srcIn,
                            ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            ManuscriptCard(
              palette: p,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  SvgPicture.asset(
                    'assets/ui/ui_archive_scroll.svg',
                    width: 26,
                    height: 26,
                    colorFilter: ColorFilter.mode(
                      p.accentPrimary,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                settings.localeCode == 'id'
                                    ? 'Manuskrip Hilang'
                                    : 'The Lost Manuscript',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            Text(
                              '${grantedSeals.where((s) => s.startsWith('symbol_knowledge_')).length} / 21',
                              style: TextStyle(
                                fontFamily: 'JetBrainsMono',
                                fontSize: 12.5,
                                color: p.accentSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value:
                                grantedSeals
                                    .where(
                                      (s) => s.startsWith('symbol_knowledge_'),
                                    )
                                    .length /
                                21.0,
                            minHeight: 5,
                            backgroundColor: p.borderHairline.withValues(
                              alpha: 0.4,
                            ),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              p.accentSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              settings.localeCode == 'id'
                  ? 'The Atelier (9 Tema) & Pengaturan'
                  : 'The Atelier (9 Themes) & Preferences',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            ManuscriptCard(
              palette: p,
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
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: AppThemeMode.values.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 1.45,
                        ),
                    itemBuilder: (context, idx) {
                      final mode = AppThemeMode.values[idx];
                      return AtelierSwatchCard(
                        mode: mode,
                        activePalette: p,
                        selected: settings.themeMode == mode,
                        onTap: () {
                          unawaited(
                            ref
                                .read(audioControllerProvider)
                                .playSfx('sfx_switch_toggle.wav'),
                          );
                          ref.read(appSettingsProvider.notifier).setTheme(mode);
                        },
                      );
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
                      ButtonSegment(value: 'id', label: Text('Indonesia (ID)')),
                    ],
                    selected: {settings.localeCode},
                    onSelectionChanged: (sel) {
                      unawaited(
                        ref
                            .read(audioControllerProvider)
                            .playSfx('sfx_switch_toggle.wav'),
                      );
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
                      await ref.read(appSettingsProvider.notifier).toggleBgm(v);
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
                    onChanged: (v) =>
                        ref.read(appSettingsProvider.notifier).toggleHaptics(v),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showShareCardDialog(
    BuildContext context, {
    required DvsPalette p,
    required String identityTitle,
    required bool isIndonesian,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.bgCanvas,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.accentSecondary, width: 1.2),
        ),
        title: Text(
          isIndonesian
              ? 'Kartu Identitas (Bebas Spoiler)'
              : 'Spoiler-Free Share Card',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        content: AspectRatio(
          aspectRatio: 4 / 5,
          child: ManuscriptCard(
            palette: p,
            highlighted: true,
            showFlourish: true,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  'assets/branding/logo_sigil.svg',
                  width: 64,
                  height: 64,
                ),
                const SizedBox(height: 16),
                Text(
                  'GEOMETRIA MENTIS',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  identityTitle,
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                SvgPicture.asset(
                  'assets/ui/ornament_editorial_divider.svg',
                  width: 120,
                  colorFilter: ColorFilter.mode(
                    p.accentSecondary,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Observe. Think. Discover.',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontStyle: FontStyle.italic),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(isIndonesian ? 'Tutup' : 'Close'),
          ),
        ],
      ),
    );
  }
}
