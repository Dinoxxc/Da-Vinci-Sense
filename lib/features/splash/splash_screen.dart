import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/settings/app_settings.dart';
import '../../core/theme/app_theme.dart';

/// Branded Vitruvian Parchment Splash Screen shown on every app launch.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeCtrl;
  late final Animation<double> _opacity;
  Timer? _timer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 780),
    )..forward();
    _opacity = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOutCubic);
    _timer = Timer(const Duration(milliseconds: 1450), _proceed);
  }

  Future<void> _proceed() async {
    if (_navigated || !mounted) return;
    _navigated = true;
    var ftueDone = ref.read(appSettingsProvider).ftueCompleted;
    try {
      final prefs = await SharedPreferences.getInstance();
      ftueDone = prefs.getBool('dvs_ftue') ?? ftueDone;
    } catch (_) {}
    if (!mounted) return;
    context.go(ftueDone ? '/quick-play' : '/ftue');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final p = DvsPalette.of(settings.themeMode);
    final isId = settings.localeCode == 'id';

    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _proceed,
        child: ParchmentBackdrop(
          mode: settings.themeMode,
          child: SafeArea(
            child: Center(
              child: FadeTransition(
                opacity: _opacity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(
                      'assets/branding/app_icon.svg',
                      width: 96,
                      height: 96,
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Da Vinci Sense',
                      style: Theme.of(context).textTheme.displayLarge
                          ?.copyWith(fontSize: 34),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isId
                          ? 'Amati. Pikirkan. Temukan.'
                          : 'Observe. Think. Discover.',
                      style: TextStyle(
                        fontFamily: 'CormorantGaramond',
                        fontStyle: FontStyle.italic,
                        fontSize: 16.5,
                        letterSpacing: 0.6,
                        color: p.accentSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
