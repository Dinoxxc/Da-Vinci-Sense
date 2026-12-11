import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/assets/dvs_assets.dart';
import '../../core/router/app_router.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/florentine_widgets.dart';
import '../../data/packs/bundled_pack_repository.dart';
import '../../l10n/app_localizations.dart';
import '../app_state/app_providers.dart';

final _compendiumPersonalitiesProvider =
    FutureProvider<List<MindPersonalityMetadata>>((ref) async {
      final raw = await rootBundle.loadString(
        'assets/puzzles/registries/mind_personalities.json',
      );
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return (map['personalities'] as List)
          .map(
            (e) => MindPersonalityMetadata.fromJson(e as Map<String, dynamic>),
          )
          .toList();
    });

/// Compendium — Encyclopedia of all 24 equal Geometria Mentis personalities
/// (zero scores, zero rarity/rankings per AGENTS.md §3.3).
class CompendiumScreen extends ConsumerStatefulWidget {
  const CompendiumScreen({super.key});

  @override
  ConsumerState<CompendiumScreen> createState() => _CompendiumScreenState();
}

class _CompendiumScreenState extends ConsumerState<CompendiumScreen> {
  MindPersonalityMetadata? _selected;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final isId = settings.localeCode == 'id';
    final listAsync = ref.watch(_compendiumPersonalitiesProvider);
    final activeIdentity = ref.watch(mindIdentityProvider).value?.personalityId;

    return PopScope(
      canPop: _selected == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _selected != null) {
          setState(() => _selected = null);
        }
      },
      child: Scaffold(
        body: ParchmentBackdrop(
          mode: settings.themeMode,
          enableParticles: false,
          child: SafeArea(
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TouchLink(
                            onTap: () => context.safePop(),
                            child: Text(
                              '<- ${AppLocalizations.of(context)!.actionBack}',
                              style: TextStyle(
                                fontFamily: 'CormorantGaramond',
                                fontStyle: FontStyle.italic,
                                fontSize: 16,
                                color: p.inkSecondary,
                              ),
                            ),
                          ),
                          Text(
                            AppLocalizations.of(context)!.mindTwentyFour
                                .toUpperCase(),
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppLocalizations.of(context)!.navCompendium,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isId
                            ? 'Dua puluh empat arketipe Geometria Mentis yang setara — tanpa skor, tanpa peringkat.'
                            : 'Twenty-four equal Geometria Mentis archetypes — no scores, no hierarchy.',
                        style: TextStyle(
                          fontFamily: 'CormorantGaramond',
                          fontStyle: FontStyle.italic,
                          fontSize: 14.5,
                          color: p.inkSecondary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: listAsync.when(
                          data: (items) => GridView.builder(
                            padding: const EdgeInsets.only(bottom: 24),
                            itemCount: items.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  mainAxisSpacing: 12,
                                  crossAxisSpacing: 10,
                                  childAspectRatio: 0.86,
                                ),
                            itemBuilder: (ctx, i) {
                              final item = items[i];
                              final isCurrent = item.id == activeIdentity;
                              return InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => setState(() => _selected = item),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: p.bgSurface.withValues(alpha: 0.72),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isCurrent
                                          ? p.accentSecondary
                                          : p.borderHairline.withValues(
                                              alpha: 0.65,
                                            ),
                                      width: isCurrent ? 1.5 : 0.8,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SvgPicture.asset(
                                        DvsAssets.mindPersonalityAsset(item.id),
                                        width: 36,
                                        height: 36,
                                        colorFilter: ColorFilter.mode(
                                          isCurrent
                                              ? p.accentSecondary
                                              : p.inkPrimary,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        item.title.resolve(settings.localeCode),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: 'CormorantGaramond',
                                          fontWeight: isCurrent
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                          fontSize: 13.5,
                                          height: 1.15,
                                          color: p.inkPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (e, _) => Center(child: Text('Error: $e')),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_selected != null)
                  Positioned.fill(
                    child: Container(
                      color: p.bgCanvas.withValues(alpha: 0.96),
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${_selected!.dimension.toUpperCase()} · ${_selected!.orientation.toUpperCase()}',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  letterSpacing: 1.8,
                                  color: p.accentSecondary,
                                ),
                          ),
                          const SizedBox(height: 18),
                          SvgPicture.asset(
                            DvsAssets.mindPersonalityAsset(_selected!.id),
                            width: 78,
                            height: 78,
                            colorFilter: ColorFilter.mode(
                              p.inkPrimary,
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            _selected!.title.resolve(settings.localeCode),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.displayLarge
                                ?.copyWith(fontSize: 30),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            isId
                                ? 'Arketipe ini memadukan dimensi ${_selected!.dimension} dengan orientasi ${_selected!.orientation}. Seluruh 24 kepribadian Geometria Mentis berdiri setara sebagai cerminan cara berpikir unik.'
                                : 'This archetype unites the ${_selected!.dimension} dimension with a ${_selected!.orientation} orientation. All 24 Geometria Mentis personalities stand as equals.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'CormorantGaramond',
                              fontStyle: FontStyle.italic,
                              fontSize: 16.5,
                              height: 1.45,
                              color: p.inkSecondary,
                            ),
                          ),
                          const SizedBox(height: 28),
                          TouchLink(
                            onTap: () => setState(() => _selected = null),
                            child: Text(
                              isId ? 'Tutup' : 'Close',
                              style: TextStyle(
                                fontFamily: 'CormorantGaramond',
                                fontStyle: FontStyle.italic,
                                fontSize: 16,
                                color: p.accentSecondary,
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
        ),
      ),
    );
  }
}
