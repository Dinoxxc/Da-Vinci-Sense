import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';
import '../../features/app_state/session_coordinator.dart';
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
      GoRoute(
        path: '/ftue',
        pageBuilder: (context, state) =>
            _florentineTransition(state, const FtueScreen()),
      ),
      GoRoute(
        path: '/play',
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return _florentineTransition(
            state,
            ExperimentPlayerScreen(
              sessionKind:
                  extra['sessionKind'] as PlaySessionKind? ??
                  PlaySessionKind.quickPlay,
              initialPayload: extra['payload'] as ActiveExperimentPayload,
            ),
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

/// Custom Florentine Minimalism bottom navigation bar.
class _FourHubShell extends ConsumerWidget {
  final StatefulNavigationShell shell;

  const _FourHubShell({required this.shell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final l10n = AppLocalizations.of(context)!;

    final items = [
      ('assets/ui/ui_home.svg', l10n.hubQuickPlay),
      ('assets/ui/ui_chronicle.svg', l10n.hubChronicle),
      ('assets/ui/ui_infinitum.svg', 'Infinitum'),
      ('assets/ui/ui_my_mind.svg', 'My Mind'),
    ];

    return Scaffold(
      body: shell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: p.bgSurface,
          border: Border(
            top: BorderSide(
              color: p.accentSecondary.withValues(alpha: 0.7),
              width: 1.0,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: p.inkPrimary.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: InkWell(
                      onTap: () => shell.goBranch(i),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: shell.currentIndex == i ? 28 : 0,
                            height: 2.5,
                            margin: const EdgeInsets.only(bottom: 6),
                            decoration: BoxDecoration(
                              color: shell.currentIndex == i
                                  ? p.accentSecondary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          SvgPicture.asset(
                            items[i].$1,
                            width: 21,
                            height: 21,
                            colorFilter: ColorFilter.mode(
                              shell.currentIndex == i
                                  ? p.accentPrimary
                                  : p.inkSecondary,
                              BlendMode.srcIn,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            items[i].$2,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 11,
                              letterSpacing: 0.2,
                              fontWeight: shell.currentIndex == i
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: shell.currentIndex == i
                                  ? p.inkPrimary
                                  : p.inkSecondary,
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

CustomTransitionPage<void> _florentineTransition(
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 240),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
