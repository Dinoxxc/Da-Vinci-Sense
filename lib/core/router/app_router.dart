import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/packs/bundled_pack_repository.dart';
import '../../features/app_state/session_coordinator.dart';
import '../../features/almanac/solar_almanac_screen.dart';
import '../../features/challenge_code/challenge_code_screen.dart';
import '../../features/chronicle/chronicle_screen.dart';
import '../../features/chronicle/codex_folio_screen.dart';
import '../../features/compendium/compendium_screen.dart';
import '../../features/duel/pass_and_play_duel_screen.dart';
import '../../features/experiment_player/experiment_player_screen.dart';
import '../../features/ftue/ftue_screen.dart';
import '../../features/home_quick_play/quick_play_screen.dart';
import '../../features/infinitum_trials/infinitum_screen.dart';
import '../../features/legal/legal_document_screen.dart';
import '../../features/my_mind_archive/lost_manuscript_screen.dart';
import '../../features/my_mind_archive/my_mind_screen.dart';
import '../../features/splash/splash_screen.dart';

/// Safe back navigation helper that falls back to Atelier when stack is empty.
extension SafePopExtension on BuildContext {
  void safePop({String fallback = '/quick-play'}) {
    if (canPop()) {
      pop();
    } else {
      go(fallback);
    }
  }
}

/// Hub-and-Spoke router without persistent bottom navigation bar (v1.3.0).
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (_, state) =>
            _florentineTransition(state, const SplashScreen()),
      ),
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
          final extra = state.extra as Map<String, dynamic>?;
          final codex = extra?['codex'] as CodexMetadata?;
          if (codex == null) {
            return _florentineTransition(state, const ChronicleScreen());
          }
          return _florentineTransition(
            state,
            CodexFolioScreen(
              codex: codex,
              solvedCount: extra?['solvedCount'] as int? ?? 0,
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
        pageBuilder: (_, state) => _florentineTransition(
          state,
          MyMindScreen(initialOverlay: state.extra as String?),
        ),
      ),
      GoRoute(
        path: '/manuscript',
        pageBuilder: (_, state) =>
            _florentineTransition(state, const LostManuscriptScreen()),
      ),
      GoRoute(
        path: '/compendium',
        pageBuilder: (_, state) =>
            _florentineTransition(state, const CompendiumScreen()),
      ),
      GoRoute(
        path: '/challenge-code',
        pageBuilder: (_, state) =>
            _florentineTransition(state, const ChallengeCodeScreen()),
      ),
      GoRoute(
        path: '/almanac',
        pageBuilder: (_, state) =>
            _florentineTransition(state, const SolarAlmanacScreen()),
      ),
      GoRoute(
        path: '/duel',
        pageBuilder: (_, state) =>
            _florentineTransition(state, const PassAndPlayDuelScreen()),
      ),
      GoRoute(
        path: '/legal',
        pageBuilder: (_, state) => _florentineTransition(
          state,
          LegalDocumentScreen(
            docType: state.extra as LegalDocType? ?? LegalDocType.privacyPolicy,
          ),
        ),
      ),
      GoRoute(
        path: '/play',
        pageBuilder: (_, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final payload = extra?['payload'] as ActiveExperimentPayload?;
          if (payload == null) {
            return _florentineTransition(state, const QuickPlayScreen());
          }
          return _florentineTransition(
            state,
            ExperimentPlayerScreen(
              sessionKind:
                  extra?['sessionKind'] as PlaySessionKind? ??
                  PlaySessionKind.quickPlay,
              initialPayload: payload,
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
