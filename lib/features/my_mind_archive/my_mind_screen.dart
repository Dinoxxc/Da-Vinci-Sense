import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/assets/dvs_assets.dart';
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

enum _MindOverlay { none, archive, keepsake, atelier }

/// Hub 4 — Geometria Mentis Portrait Sanctuary with 3 edge-faded overlays (v1.2.0).
class MyMindScreen extends ConsumerStatefulWidget {
  const MyMindScreen({super.key});

  @override
  ConsumerState<MyMindScreen> createState() => _MyMindScreenState();
}

class _MyMindScreenState extends ConsumerState<MyMindScreen> {
  _MindOverlay _overlay = _MindOverlay.none;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final l10n = AppLocalizations.of(context)!;
    final mindAsync = ref.watch(mindIdentityProvider);
    final packAsync = ref.watch(packRepositoryProvider);
    final sealsAsync = ref.watch(grantedSealsProvider);
    final grantedSeals = sealsAsync.value ?? const <String>{};
    final isId = settings.localeCode == 'id';

    return Scaffold(
      body: ParchmentBackdrop(
        mode: settings.themeMode,
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(26, 20, 26, 26),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TouchLink(
                          onTap: () => context.pop(),
                          child: Text(
                            '<- Atelier',
                            style: TextStyle(
                              fontFamily: 'CormorantGaramond',
                              fontStyle: FontStyle.italic,
                              fontSize: 16,
                              color: p.inkSecondary,
                            ),
                          ),
                        ),
                        Text(
                          l10n.geometriaMentis.toUpperCase(),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                    const Spacer(),
                    mindAsync.when(
                      data: (dto) {
                        final repo = packAsync.value;
                        final meta = repo?.getPersonalityById(
                          dto.personalityId,
                        );
                        final title = meta != null
                            ? meta.title.resolve(settings.localeCode)
                            : (dto.readiness == ReadinessState.unknown
                                  ? (isId
                                        ? 'Pikiran Belum Terungkap'
                                        : 'Undiscovered Mind')
                                  : (isId
                                        ? 'Dalam Kebangkitan'
                                        : 'Awakening Mind'));

                        return Column(
                          children: [
                            Container(
                              width: 112,
                              height: 112,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: p.inkPrimary.withValues(alpha: 0.45),
                                  width: 0.9,
                                ),
                              ),
                              child: SvgPicture.asset(
                                DvsAssets.mindPersonalityAsset(
                                  dto.personalityId,
                                ),
                                width: 64,
                                height: 64,
                                colorFilter: ColorFilter.mode(
                                  p.inkPrimary,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.displayLarge
                                  ?.copyWith(fontSize: 33),
                            ),
                            const SizedBox(height: 8),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 245),
                              child: Text(
                                isId
                                    ? 'Satu dari 24 kepribadian setara — tanpa skor numerik atau peringkat.'
                                    : 'One of twenty-four equal temperaments — never measured, never ranked.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      fontFamily: 'CormorantGaramond',
                                      fontStyle: FontStyle.italic,
                                      fontSize: 15.5,
                                    ),
                              ),
                            ),
                          ],
                        );
                      },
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
                          child: Text(
                            isId ? '21 Segel & Folio' : '21 Seals & Folio',
                            style: TextStyle(
                              fontFamily: 'CormorantGaramond',
                              fontStyle: FontStyle.italic,
                              fontSize: 15.5,
                              color: p.inkPrimary,
                            ),
                          ),
                        ),
                        TouchLink(
                          onTap: () =>
                              setState(() => _overlay = _MindOverlay.keepsake),
                          child: Text(
                            isId ? 'Kartu 4:5' : 'Keepsake Card',
                            style: TextStyle(
                              fontFamily: 'CormorantGaramond',
                              fontStyle: FontStyle.italic,
                              fontSize: 15.5,
                              color: p.inkPrimary,
                            ),
                          ),
                        ),
                        TouchLink(
                          onTap: () =>
                              setState(() => _overlay = _MindOverlay.atelier),
                          child: Text(
                            isId ? '9 Tema' : '9 Themes',
                            style: TextStyle(
                              fontFamily: 'CormorantGaramond',
                              fontStyle: FontStyle.italic,
                              fontSize: 15.5,
                              color: p.inkPrimary,
                            ),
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
                  onClose: () => setState(() => _overlay = _MindOverlay.none),
                ),
              if (_overlay == _MindOverlay.keepsake)
                _KeepsakeOverlay(
                  palette: p,
                  isIndonesian: isId,
                  personalityId: mindAsync.value?.personalityId,
                  identityTitle:
                      packAsync.value
                          ?.getPersonalityById(
                            mindAsync.value?.personalityId ?? '',
                          )
                          ?.title
                          .resolve(settings.localeCode) ??
                      (isId ? 'Dalam Kebangkitan' : 'Awakening Mind'),
                  onClose: () => setState(() => _overlay = _MindOverlay.none),
                ),
              if (_overlay == _MindOverlay.atelier)
                _AtelierSettingsOverlay(
                  palette: p,
                  settings: settings,
                  ref: ref,
                  onClose: () => setState(() => _overlay = _MindOverlay.none),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArchiveOverlay extends StatelessWidget {
  final DvsPalette palette;
  final bool isIndonesian;
  final Set<String> grantedSeals;
  final VoidCallback onClose;

  const _ArchiveOverlay({
    required this.palette,
    required this.isIndonesian,
    required this.grantedSeals,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final manuscriptCount = grantedSeals
        .where((s) => s.startsWith('symbol_knowledge_'))
        .length;
    return Positioned.fill(
      child: Container(
        color: palette.bgCanvas.withValues(alpha: 0.96),
        padding: const EdgeInsets.fromLTRB(26, 20, 26, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isIndonesian ? 'Arsip & Segel' : 'Archive',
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
            const SizedBox(height: 8),
            Expanded(
              child: FadeScrollEdge(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  children: [
                    Text(
                      '21 KNOWLEDGE SEALS',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 10),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 21,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                          ),
                      itemBuilder: (context, idx) {
                        final numStr = (idx + 1).toString().padLeft(2, '0');
                        final earned = grantedSeals.contains(
                          'symbol_knowledge_$numStr',
                        );
                        return SvgPicture.asset(
                          earned
                              ? DvsAssets.knowledgeSeals[idx]
                              : 'assets/ui/ui_seal_socket_empty.svg',
                          colorFilter: ColorFilter.mode(
                            earned
                                ? palette.inkPrimary
                                : palette.inkSecondary.withValues(alpha: 0.35),
                            BlendMode.srcIn,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        SvgPicture.asset(
                          'assets/cards/manuscript_scroll_open.svg',
                          width: 44,
                          height: 36,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isIndonesian
                                    ? 'Manuskrip Hilang · $manuscriptCount / 21'
                                    : 'The Lost Manuscript · $manuscriptCount / 21',
                                style: TextStyle(
                                  fontFamily: 'CormorantGaramond',
                                  fontSize: 17.5,
                                  fontWeight: FontWeight.w600,
                                  color: palette.inkPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              LinearProgressIndicator(
                                value: manuscriptCount / 21.0,
                                minHeight: 2,
                                backgroundColor: palette.borderHairline,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  palette.accentSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'COLLECTOR\'S FOLIO',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 10),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: DvsAssets.folioCovers.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 0.75,
                          ),
                      itemBuilder: (context, idx) => ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: SvgPicture.asset(
                          DvsAssets.folioCovers[idx],
                          fit: BoxFit.cover,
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

class _KeepsakeOverlay extends StatelessWidget {
  final DvsPalette palette;
  final bool isIndonesian;
  final String? personalityId;
  final String identityTitle;
  final VoidCallback onClose;

  const _KeepsakeOverlay({
    required this.palette,
    required this.isIndonesian,
    required this.personalityId,
    required this.identityTitle,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: palette.bgCanvas.withValues(alpha: 0.96),
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'KEEPSAKE PORTRAIT · 4:5',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 240,
              child: AspectRatio(
                aspectRatio: 4 / 5,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      SvgPicture.asset(
                        'assets/cards/share_card_mind_4x5.svg',
                        fit: BoxFit.cover,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              DvsAssets.mindPersonalityAsset(personalityId),
                              width: 56,
                              height: 56,
                              colorFilter: ColorFilter.mode(
                                palette.inkPrimary,
                                BlendMode.srcIn,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'GEOMETRIA MENTIS',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              identityTitle,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Observe. Think. Discover.',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    fontFamily: 'CormorantGaramond',
                                    fontStyle: FontStyle.italic,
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
            const SizedBox(height: 20),
            TouchLink(
              onTap: onClose,
              child: Text(
                isIndonesian ? 'Tutup' : 'Close',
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
      ),
    );
  }
}

class _AtelierSettingsOverlay extends StatelessWidget {
  final DvsPalette palette;
  final AppSettingsState settings;
  final WidgetRef ref;
  final VoidCallback onClose;

  const _AtelierSettingsOverlay({
    required this.palette,
    required this.settings,
    required this.ref,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final isId = settings.localeCode == 'id';
    return Positioned.fill(
      child: Container(
        color: palette.bgCanvas.withValues(alpha: 0.96),
        padding: const EdgeInsets.fromLTRB(26, 20, 26, 24),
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
            const SizedBox(height: 8),
            Expanded(
              child: FadeScrollEdge(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  children: [
                    Text(
                      '9 PAPER & INK PALETTES',
                      style: Theme.of(context).textTheme.labelSmall,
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
                            childAspectRatio: 1.4,
                          ),
                      itemBuilder: (context, idx) {
                        final mode = AppThemeMode.values[idx];
                        return AtelierSwatchCard(
                          mode: mode,
                          activePalette: palette,
                          selected: settings.themeMode == mode,
                          onTap: () {
                            unawaited(
                              ref
                                  .read(audioControllerProvider)
                                  .playSfx('sfx_switch_toggle.wav'),
                            );
                            ref
                                .read(appSettingsProvider.notifier)
                                .setTheme(mode);
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    Text(
                      isId ? 'BAHASA' : 'LANGUAGE',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 8),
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
                    const SizedBox(height: 14),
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
                        isId ? 'Getar Taktil (Haptics)' : 'Haptic Feedback',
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
