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

class ChronicleScreen extends ConsumerWidget {
  const ChronicleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final l10n = AppLocalizations.of(context)!;
    final packAsync = ref.watch(packRepositoryProvider);
    final engine = ref.watch(senseEngineProvider);

    return ParchmentBackdrop(
      mode: settings.themeMode,
      child: SafeArea(
        child: packAsync.when(
          data: (repo) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                l10n.hubChronicle,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                settings.localeCode == 'id'
                    ? '3 Babak · 21 Kodeks · Buka +1 per 25 penyelesaian unik (F-07)'
                    : '3 Acts · 21 Codices · +1 unlock per 25 unique solves (F-07)',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              for (final act in [1, 2, 3]) ...[
                _ActSection(
                  act: act,
                  codices: repo.getCodicesForAct(act),
                  solvesCount: ref.watch(actSolvesProvider(act)).value ?? 0,
                  engine: engine,
                  palette: p,
                  localeCode: settings.localeCode,
                  comingSoonLabel: l10n.comingSoon,
                  onTapCodex: (codex) {
                    final match = repo.puzzlePack.puzzles
                        .where((pz) => pz.codexId == codex.codexId)
                        .toList();
                    if (match.isNotEmpty) {
                      ref
                          .read(audioControllerProvider)
                          .playSfx('sfx_page_turn.wav');
                      context.push(
                        '/play',
                        extra: {
                          'puzzle': match.first,
                          'entryPath': 'manual',
                          'mode': 'chronicle',
                        },
                      );
                    }
                  },
                ),
                const SizedBox(height: 16),
              ],
            ],
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
        ),
      ),
    );
  }
}

class _ActSection extends StatelessWidget {
  final int act;
  final List<dynamic> codices;
  final int solvesCount;
  final SenseEngine engine;
  final DvsPalette palette;
  final String localeCode;
  final String comingSoonLabel;
  final void Function(dynamic codex) onTapCodex;

  const _ActSection({
    required this.act,
    required this.codices,
    required this.solvesCount,
    required this.engine,
    required this.palette,
    required this.localeCode,
    required this.comingSoonLabel,
    required this.onTapCodex,
  });

  @override
  Widget build(BuildContext context) {
    final actTitles = {
      1: localeCode == 'id' ? 'Babak I: Kebangkitan' : 'Act I: The Awakening',
      2: localeCode == 'id'
          ? 'Babak II: Pencerahan'
          : 'Act II: The Enlightenment',
      3: localeCode == 'id'
          ? 'Babak III: Transendensi'
          : 'Act III: The Transcendence',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          actTitles[act] ?? 'Act $act',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        for (final codex in codices)
          Builder(
            builder: (context) {
              // Sample pack currently releases codex_01..codex_09
              final codexNum = int.parse(codex.codexId.split('_').last);
              final isReleased = codexNum <= 9;
              final state = engine.progressionRules.resolveCodexState(
                codexOrderInAct: codex.order as int,
                uniqueValidSolves: solvesCount,
                isContentPackReleased: isReleased,
                solvedInCodex: 0,
              );

              final isLocked = state == CodexAvailabilityState.locked;
              final isComingSoon = state == CodexAvailabilityState.comingSoon;
              final iconAsset = isLocked
                  ? 'assets/ui/ui_lock.svg'
                  : (isComingSoon
                        ? 'assets/ui/ui_coming_soon.svg'
                        : 'assets/ui/ui_chronicle.svg');

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    minTileHeight: 56,
                    leading: SvgPicture.asset(
                      iconAsset,
                      width: 24,
                      height: 24,
                      colorFilter: ColorFilter.mode(
                        isLocked ? palette.inkSecondary : palette.accentPrimary,
                        BlendMode.srcIn,
                      ),
                    ),
                    title: Text(
                      codex.title.resolve(localeCode),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      isLocked
                          ? (localeCode == 'id' ? 'Terkunci' : 'Locked')
                          : (isComingSoon ? comingSoonLabel : '50 Experiments'),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    trailing: (!isLocked && !isComingSoon)
                        ? Icon(
                            Icons.play_arrow_rounded,
                            color: palette.accentPrimary,
                          )
                        : null,
                    onTap: (!isLocked && !isComingSoon)
                        ? () => onTapCodex(codex)
                        : null,
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
