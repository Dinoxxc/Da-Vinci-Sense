import 'package:flutter/material.dart';

enum AppThemeMode {
  renaissance,
  nocturne,
  monochrome,
  blueprint,
  imperium,
  jade,
  amethyst,
  obsidian,
  aureum,
}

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

  static const blueprint = DvsPalette(
    bgCanvas: Color(0xFF0F2744),
    bgSurface: Color(0xFF163459),
    inkPrimary: Color(0xFFE6F1FF),
    inkSecondary: Color(0xFF9EC0E6),
    accentPrimary: Color(0xFFE6F1FF),
    accentSecondary: Color(0xFF7CC6FE),
    borderHairline: Color(0xFF2B4F7A),
    stateCorrect: Color(0xFF64DFDF),
    stateWrong: Color(0xFFFF8585),
    brightness: Brightness.dark,
  );

  static const imperium = DvsPalette(
    bgCanvas: Color(0xFFFAF5EB),
    bgSurface: Color(0xFFF2E8D5),
    inkPrimary: Color(0xFF2B1B17),
    inkSecondary: Color(0xFF6B534B),
    accentPrimary: Color(0xFF7A1C24),
    accentSecondary: Color(0xFFB68938),
    borderHairline: Color(0xFFDCC9AE),
    stateCorrect: Color(0xFF2D6A4F),
    stateWrong: Color(0xFF9B2C2C),
    brightness: Brightness.light,
  );

  static const jade = DvsPalette(
    bgCanvas: Color(0xFFF2F7F4),
    bgSurface: Color(0xFFE4EFE8),
    inkPrimary: Color(0xFF172A22),
    inkSecondary: Color(0xFF4B665A),
    accentPrimary: Color(0xFF1E5641),
    accentSecondary: Color(0xFF9E7B3B),
    borderHairline: Color(0xFFC2D8CB),
    stateCorrect: Color(0xFF1E5641),
    stateWrong: Color(0xFF9B2C2C),
    brightness: Brightness.light,
  );

  static const amethyst = DvsPalette(
    bgCanvas: Color(0xFF1B1626),
    bgSurface: Color(0xFF261F36),
    inkPrimary: Color(0xFFF2EBFA),
    inkSecondary: Color(0xFFB5A8CC),
    accentPrimary: Color(0xFFB892FF),
    accentSecondary: Color(0xFFD4A853),
    borderHairline: Color(0xFF3E3354),
    stateCorrect: Color(0xFF6EE7B7),
    stateWrong: Color(0xFFFCA5A5),
    brightness: Brightness.dark,
  );

  static const obsidian = DvsPalette(
    bgCanvas: Color(0xFF0B0B0D),
    bgSurface: Color(0xFF16161A),
    inkPrimary: Color(0xFFE5E5E5),
    inkSecondary: Color(0xFF9A9AA3),
    accentPrimary: Color(0xFFE5E5E5),
    accentSecondary: Color(0xFFA0A0AB),
    borderHairline: Color(0xFF2E2E36),
    stateCorrect: Color(0xFF6EE7B7),
    stateWrong: Color(0xFFF87171),
    brightness: Brightness.dark,
  );

  static const aureum = DvsPalette(
    bgCanvas: Color(0xFF18140E),
    bgSurface: Color(0xFF241E15),
    inkPrimary: Color(0xFFF5ECD8),
    inkSecondary: Color(0xFFBBA985),
    accentPrimary: Color(0xFFE6B84D),
    accentSecondary: Color(0xFFC49234),
    borderHairline: Color(0xFF3D3222),
    stateCorrect: Color(0xFF6EE7B7),
    stateWrong: Color(0xFFE06C75),
    brightness: Brightness.dark,
  );

  static DvsPalette of(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.renaissance:
        return renaissance;
      case AppThemeMode.nocturne:
        return nocturne;
      case AppThemeMode.monochrome:
        return monochrome;
      case AppThemeMode.blueprint:
        return blueprint;
      case AppThemeMode.imperium:
        return imperium;
      case AppThemeMode.jade:
        return jade;
      case AppThemeMode.amethyst:
        return amethyst;
      case AppThemeMode.obsidian:
        return obsidian;
      case AppThemeMode.aureum:
        return aureum;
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
    final grainOpacity = mode == AppThemeMode.monochrome ? 0.0 : 0.22;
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
