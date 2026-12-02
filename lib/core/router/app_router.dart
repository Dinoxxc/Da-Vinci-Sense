import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../engine/sense_engine.dart';
import '../../features/chronicle/chronicle_screen.dart';
import '../../features/experiment_player/experiment_player_screen.dart';
import '../../features/ftue/ftue_screen.dart';
import '../../features/home_quick_play/quick_play_screen.dart';
import '../../features/infinitum_trials/infinitum_screen.dart';
import '../../features/my_mind_archive/my_mind_screen.dart';
import '../../l10n/app_localizations.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final ftueDone = ref.read(appSettingsProvider).ftueCompleted;
  return GoRouter(
    initialLocation: ftueDone ? '/quick-play' : '/ftue',
    routes: [
      GoRoute(path: '/ftue', builder: (_, _) => const FtueScreen()),
      GoRoute(
        path: '/play',
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>;
          return ExperimentPlayerScreen(
            puzzle: extra['puzzle'] as PuzzleItem,
            entryPath: extra['entryPath'] as String? ?? 'manual',
            mode: extra['mode'] as String? ?? 'chronicle',
            canonicalSignature: extra['canonicalSignature'] as String?,
            templateId: extra['templateId'] as String?,
          );
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _FourHubShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/quick-play',
                builder: (_, _) => const QuickPlayScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/chronicle',
                builder: (_, _) => const ChronicleScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/infinitum',
                builder: (_, _) => const InfinitumScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/my-mind',
                builder: (_, _) => const MyMindScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

class _FourHubShell extends ConsumerWidget {
  final StatefulNavigationShell shell;

  const _FourHubShell({required this.shell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final l10n = AppLocalizations.of(context)!;

    Widget navIcon(String asset, bool active) => SvgPicture.asset(
      asset,
      width: 22,
      height: 22,
      colorFilter: ColorFilter.mode(
        active ? p.accentPrimary : p.inkSecondary,
        BlendMode.srcIn,
      ),
    );

    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        backgroundColor: p.bgSurface,
        indicatorColor: p.accentPrimary.withValues(alpha: 0.14),
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (idx) => shell.goBranch(idx),
        destinations: [
          NavigationDestination(
            icon: navIcon('assets/ui/ui_home.svg', false),
            selectedIcon: navIcon('assets/ui/ui_home.svg', true),
            label: l10n.hubQuickPlay,
          ),
          NavigationDestination(
            icon: navIcon('assets/ui/ui_chronicle.svg', false),
            selectedIcon: navIcon('assets/ui/ui_chronicle.svg', true),
            label: l10n.hubChronicle,
          ),
          NavigationDestination(
            icon: navIcon('assets/ui/ui_infinitum.svg', false),
            selectedIcon: navIcon('assets/ui/ui_infinitum.svg', true),
            label: 'Infinitum',
          ),
          NavigationDestination(
            icon: navIcon('assets/ui/ui_my_mind.svg', false),
            selectedIcon: navIcon('assets/ui/ui_my_mind.svg', true),
            label: 'My Mind',
          ),
        ],
      ),
    );
  }
}
