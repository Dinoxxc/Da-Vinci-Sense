import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/audio_controller.dart';
import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/florentine_widgets.dart';
import '../../engine/sense_engine.dart';
import '../../l10n/app_localizations.dart';
import '../app_state/app_providers.dart';
import '../app_state/session_coordinator.dart';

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
              FlorentineSectionHeader(
                palette: p,
                eyebrow: 'CHRONICLE · 3 ACTS · 21 CODICES',
                title: l10n.hubChronicle,
                subtitle: settings.localeCode == 'id'
                    ? '3 Babak · 21 Kodeks (50 Eksperimen/Kodeks)'
                    : '3 Acts · 21 Codices (50 Experiments/Codex)',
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
                  onTapCodex: (codex) async {
                    final db = ref.read(databaseProvider);
                    final frontier = await db.getCodexFrontier(
                      codex.codexId as String,
                    );
                    final loader = SessionPuzzleLoader(
                      engine: engine,
                      db: db,
                      repo: repo,
                    );
                    final payload = loader.loadChronicleSlot(
                      codexId: codex.codexId as String,
                      slotIndex: frontier,
                    );
                    unawaited(
                      ref
                          .read(audioControllerProvider)
                          .playSfx('sfx_page_turn.wav'),
                    );
                    if (context.mounted) {
                      context.push(
                        '/play',
                        extra: {
                          'sessionKind': PlaySessionKind.chronicle,
                          'payload': payload,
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
  final Future<void> Function(dynamic codex) onTapCodex;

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
        Row(
          children: [
            Expanded(
              child: Text(
                actTitles[act] ?? 'Act $act',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Text(
              'ACT ${toRoman(act)} · $solvesCount SOLVES',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final codex in codices)
          Builder(
            builder: (context) {
              final state = engine.progressionRules.resolveCodexState(
                codexOrderInAct: codex.order as int,
                uniqueValidSolves: solvesCount,
                isContentPackReleased: true,
                solvedInCodex: 0,
              );

              final isLocked = state == CodexAvailabilityState.locked;

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Opacity(
                  opacity: isLocked ? 0.65 : 1.0,
                  child: ManuscriptCard(
                    palette: palette,
                    showFlourish: !isLocked,
                    onTap: isLocked ? null : () => onTapCodex(codex),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        RomanBadge(
                          palette: palette,
                          numeral: toRoman(codex.order as int),
                          active: !isLocked,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                codex.title.resolve(localeCode),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isLocked
                                    ? (localeCode == 'id'
                                          ? 'Terkunci — Selesaikan Kodeks sebelumnya'
                                          : 'Locked — Advance milestone unlocks')
                                    : (localeCode == 'id'
                                          ? '50 Eksperimen Deduksi'
                                          : '50 Deduction Experiments'),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        SvgPicture.asset(
                          isLocked
                              ? 'assets/ui/ui_lock.svg'
                              : 'assets/ui/ui_chronicle.svg',
                          width: 20,
                          height: 20,
                          colorFilter: ColorFilter.mode(
                            isLocked
                                ? palette.inkSecondary
                                : palette.accentSecondary,
                            BlendMode.srcIn,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
