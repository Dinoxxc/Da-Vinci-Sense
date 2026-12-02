import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/settings/app_settings.dart';
import '../../data/packs/bundled_pack_repository.dart';
import '../../features/app_state/session_coordinator.dart';
import '../../features/chronicle/chronicle_screen.dart';
import '../../features/chronicle/codex_folio_screen.dart';
import '../../features/experiment_player/experiment_player_screen.dart';
import '../../features/ftue/ftue_screen.dart';
import '../../features/home_quick_play/quick_play_screen.dart';
import '../../features/infinitum_trials/infinitum_screen.dart';
import '../../features/my_mind_archive/my_mind_screen.dart';

/// Hub-and-Spoke router without persistent bottom navigation bar (v1.2.0).
final routerProvider = Provider<GoRouter>((ref) {
  final ftueDone = ref.read(appSettingsProvider).ftueCompleted;
  return GoRouter(
    initialLocation: ftueDone ? '/quick-play' : '/ftue',
    routes: [
      GoRoute(
        path: '/ftue',
        pageBuilder: (_, state) =>
            _florentineTransition(state, const FtueScreen()),
      ),
      GoRoute(
        path: '/quick-play',
        pageBuilder: (_, state) =>
            _florentineTransition(state, const QuickPlayScreen()),
      ),
      GoRoute(
        path: '/chronicle',
        pageBuilder: (_, state) =>
            _florentineTransition(state, const ChronicleScreen()),
      ),
      GoRoute(
        path: '/codex',
        pageBuilder: (_, state) {
          final extra = state.extra as Map<String, dynamic>;
          return _florentineTransition(
            state,
            CodexFolioScreen(
              codex: extra['codex'] as CodexMetadata,
              solvedCount: extra['solvedCount'] as int? ?? 0,
            ),
          );
        },
      ),
      GoRoute(
        path: '/infinitum',
        pageBuilder: (_, state) =>
            _florentineTransition(state, const InfinitumScreen()),
      ),
      GoRoute(
        path: '/my-mind',
        pageBuilder: (_, state) =>
            _florentineTransition(state, const MyMindScreen()),
      ),
      GoRoute(
        path: '/play',
        pageBuilder: (_, state) {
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
    ],
  );
});

CustomTransitionPage<void> _florentineTransition(
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 220),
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
            begin: const Offset(0, 0.025),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
