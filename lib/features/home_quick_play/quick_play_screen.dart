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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: FlorentineSectionHeader(
                        palette: p,
                        title: l10n.hubQuickPlay,
                        subtitle: l10n.tagline,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: p.bgSurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: p.accentSecondary,
                          width: 1.1,
                        ),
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
                  data: (repo) => ManuscriptCard(
                    palette: p,
                    showFlourish: true,
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          settings.localeCode == 'id'
                              ? 'Sesi Penemuan Berkelanjutan'
                              : 'Continuous Discovery Session',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          settings.localeCode == 'id'
                              ? 'Pemilihan dinamis lintas 9 primitif visual dengan anti-ulang 15 episode.'
                              : 'Dynamic selection across 9 visual primitives with 15-episode anti-repeat.',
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
                              unawaited(
                                ref
                                    .read(audioControllerProvider)
                                    .playSfx('sfx_page_turn.wav'),
                              );
                              final loader = SessionPuzzleLoader(
                                engine: ref.read(senseEngineProvider),
                                db: ref.read(databaseProvider),
                                repo: repo,
                              );
                              final payload = await loader.loadNextQuickPlay(
                                episodeCounter: 1,
                              );
                              if (context.mounted) {
                                context.push(
                                  '/play',
                                  extra: {
                                    'sessionKind': PlaySessionKind.quickPlay,
                                    'payload': payload,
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
                      ? '9 Primitif Visual (v1.1.0)'
                      : '9 Visual Primitives (v1.1.0)',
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
                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        unawaited(
                          ref
                              .read(audioControllerProvider)
                              .playSfx('sfx_tap.wav'),
                        );
                        context.push(
                          '/play',
                          extra: {
                            'sessionKind': PlaySessionKind.quickPlay,
                            'payload': ActiveExperimentPayload(
                              puzzle: puzzle,
                              entryPath: 'manual',
                              mode: 'chronicle',
                            ),
                          },
                        );
                      },
                      child: ManuscriptCard(
                        palette: p,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${puzzle.primitive.name.toUpperCase()} · ${puzzle.tier.name.toUpperCase()}',
                                    style: TextStyle(
                                      fontFamily: 'JetBrainsMono',
                                      fontSize: 11.5,
                                      color: p.accentSecondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    puzzle.prompt.resolve(settings.localeCode),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyLarge,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(Icons.chevron_right, color: p.inkSecondary),
                          ],
                        ),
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
