import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/audio_controller.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../engine/sense_engine.dart';
import '../../l10n/app_localizations.dart';
import '../app_state/app_providers.dart';

class QuickPlayScreen extends ConsumerWidget {
  const QuickPlayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final l10n = AppLocalizations.of(context)!;
    final packAsync = ref.watch(packRepositoryProvider);
    final balanceAsync = ref.watch(walletBalanceProvider);

    return ParchmentBackdrop(
      mode: settings.themeMode,
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.hubQuickPlay,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        Text(
                          l10n.tagline,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: p.bgSurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: p.borderHairline),
                      ),
                      child: Row(
                        children: [
                          SvgPicture.asset(
                            'assets/ui/ui_hint.svg',
                            width: 18,
                            height: 18,
                            colorFilter: ColorFilter.mode(
                              p.accentSecondary,
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${balanceAsync.value ?? 0} ${l10n.currencyInsight}',
                            style: TextStyle(
                              fontFamily: 'JetBrainsMono',
                              fontWeight: FontWeight.w500,
                              color: p.inkPrimary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                child: packAsync.when(
                  data: (repo) => Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            settings.localeCode == 'id'
                                ? 'Eksperimen Pilihan Dinamis'
                                : 'Dynamic Discovery Session',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            settings.localeCode == 'id'
                                ? 'Pemilihan otomatis lintas 9 primitif visual dengan anti-ulang 15 episode.'
                                : 'Auto-selected across 9 visual primitives with 15-episode anti-repeat.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: p.accentPrimary,
                                foregroundColor: p.brightness == Brightness.dark
                                    ? const Color(0xFF12151C)
                                    : Colors.white,
                              ),
                              onPressed: () async {
                                await ref
                                    .read(audioControllerProvider)
                                    .playSfx('sfx_page_turn.wav');
                                final db = ref.read(databaseProvider);
                                final engine = ref.read(senseEngineProvider);
                                final recentRows = await db
                                    .getRecentSelectionEpisodes();
                                final recent = recentRows
                                    .map(
                                      (r) => SelectionEpisode(
                                        puzzleId: r.puzzleId,
                                        codexId: r.codexId,
                                        primitive: VisualPrimitive.values
                                            .firstWhere(
                                              (v) => v.name == r.category,
                                              orElse: () =>
                                                  VisualPrimitive.geometry,
                                            ),
                                        tier: DifficultyTier
                                            .values[(r.tier - 1).clamp(0, 9)],
                                      ),
                                    )
                                    .toList();
                                final next = engine.dynamicSelector.selectNext(
                                  candidates: repo.puzzlePack.puzzles,
                                  recentHistory: recent,
                                  preferredTier: DifficultyTier.t2,
                                  prng: SplitMix64(
                                    DateTime.now().millisecondsSinceEpoch,
                                  ),
                                );
                                if (next != null && context.mounted) {
                                  context.push(
                                    '/play',
                                    extra: {
                                      'puzzle': next,
                                      'entryPath': 'quick',
                                      'mode': 'quick_play',
                                    },
                                  );
                                }
                              },
                              child: Text(
                                settings.localeCode == 'id'
                                    ? 'Mulai Eksperimen'
                                    : 'Begin Experiment',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (err, _) => Text('Error: $err'),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(
                  settings.localeCode == 'id'
                      ? 'Sampel 9 Primitif Visual (v1.1.0)'
                      : '9 Visual Primitives Showcase (v1.1.0)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            packAsync.when(
              data: (repo) => SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverList.separated(
                  itemCount: repo.puzzlePack.puzzles.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final puzzle = repo.puzzlePack.puzzles[idx];
                    return Card(
                      child: ListTile(
                        minTileHeight: 56,
                        title: Text(
                          '${puzzle.primitive.name.toUpperCase()} · ${puzzle.tier.name.toUpperCase()}',
                          style: TextStyle(
                            fontFamily: 'JetBrainsMono',
                            fontSize: 12,
                            color: p.accentSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(
                          puzzle.prompt.resolve(settings.localeCode),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        trailing: Icon(
                          Icons.chevron_right,
                          color: p.inkSecondary,
                        ),
                        onTap: () {
                          ref
                              .read(audioControllerProvider)
                              .playSfx('sfx_tap.wav');
                          context.push(
                            '/play',
                            extra: {
                              'puzzle': puzzle,
                              'entryPath': 'manual',
                              'mode': 'chronicle',
                            },
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
              loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
              error: (_, _) =>
                  const SliverToBoxAdapter(child: SizedBox.shrink()),
            ),
          ],
        ),
      ),
    );
  }
}
