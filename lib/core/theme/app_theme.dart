import 'package:flutter/material.dart';

enum AppThemeMode { renaissance, nocturne, monochrome }

class DvsPalette {
  final Color bgCanvas;
  final Color bgSurface;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color accentPrimary;
  final Color accentSecondary;
  final Color borderHairline;
  final Color stateCorrect;
  final Color stateWrong;
  final Brightness brightness;

  const DvsPalette({
    required this.bgCanvas,
    required this.bgSurface,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.accentPrimary,
    required this.accentSecondary,
    required this.borderHairline,
    required this.stateCorrect,
    required this.stateWrong,
    required this.brightness,
  });

  static const renaissance = DvsPalette(
    bgCanvas: Color(0xFFF7F4EC),
    bgSurface: Color(0xFFEFE9DA),
    inkPrimary: Color(0xFF1F242D),
    inkSecondary: Color(0xFF5A564C),
    accentPrimary: Color(0xFF244C7A),
    accentSecondary: Color(0xFF9E7B3B),
    borderHairline: Color(0xFFD8D0BE),
    stateCorrect: Color(0xFF2D6A4F),
    stateWrong: Color(0xFF9B2C2C),
    brightness: Brightness.light,
  );

  static const nocturne = DvsPalette(
    bgCanvas: Color(0xFF12151C),
    bgSurface: Color(0xFF1C212C),
    inkPrimary: Color(0xFFEDE8DC),
    inkSecondary: Color(0xFF9BA3B4),
    accentPrimary: Color(0xFFD4A853),
    accentSecondary: Color(0xFF5B8FB9),
    borderHairline: Color(0xFF2E3545),
    stateCorrect: Color(0xFF52B788),
    stateWrong: Color(0xFFE06C75),
    brightness: Brightness.dark,
  );

  static const monochrome = DvsPalette(
    bgCanvas: Color(0xFFFFFFFF),
    bgSurface: Color(0xFFF2F2F2),
    inkPrimary: Color(0xFF000000),
    inkSecondary: Color(0xFF404040),
    accentPrimary: Color(0xFF000000),
    accentSecondary: Color(0xFF666666),
    borderHairline: Color(0xFF000000),
    stateCorrect: Color(0xFF000000),
    stateWrong: Color(0xFF000000),
    brightness: Brightness.light,
  );

  static DvsPalette of(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.renaissance:
        return renaissance;
      case AppThemeMode.nocturne:
        return nocturne;
      case AppThemeMode.monochrome:
        return monochrome;
    }
  }
}

class AppTheme {
  static ThemeData buildTheme(AppThemeMode mode) {
    final p = DvsPalette.of(mode);
    final scheme = ColorScheme(
      brightness: p.brightness,
      primary: p.accentPrimary,
      onPrimary: p.brightness == Brightness.dark
          ? const Color(0xFF12151C)
          : Colors.white,
      secondary: p.accentSecondary,
      onSecondary: Colors.white,
      error: p.stateWrong,
      onError: Colors.white,
      surface: p.bgSurface,
      onSurface: p.inkPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.bgCanvas,
      fontFamily: 'Inter',
      dividerColor: p.borderHairline,
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          fontFamily: 'CormorantGaramond',
          fontWeight: FontWeight.w700,
          color: p.inkPrimary,
          fontSize: 28,
        ),
        titleLarge: TextStyle(
          fontFamily: 'CormorantGaramond',
          fontWeight: FontWeight.w600,
          color: p.inkPrimary,
          fontSize: 22,
        ),
        titleMedium: TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          color: p.inkPrimary,
          fontSize: 16,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Inter',
          color: p.inkPrimary,
          fontSize: 15,
          height: 1.4,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Inter',
          color: p.inkSecondary,
          fontSize: 13.5,
          height: 1.35,
        ),
      ),
      cardTheme: CardThemeData(
        color: p.bgSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: p.borderHairline, width: 1.1),
        ),
      ),
    );
  }
}

/// Subtle tiled parchment texture wrapped in a RepaintBoundary for 60 fps.
class ParchmentBackdrop extends StatelessWidget {
  final AppThemeMode mode;
  final Widget child;

  const ParchmentBackdrop({super.key, required this.mode, required this.child});

  @override
  Widget build(BuildContext context) {
    final p = DvsPalette.of(mode);
    final grainOpacity = mode == AppThemeMode.monochrome ? 0.0 : 0.25;
    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: ColoredBox(
              color: p.bgCanvas,
              child: grainOpacity > 0
                  ? Opacity(
                      opacity: grainOpacity,
                      child: Image.asset(
                        'assets/textures/parchment_grain_256.png',
                        repeat: ImageRepeat.repeat,
                        fit: BoxFit.none,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
