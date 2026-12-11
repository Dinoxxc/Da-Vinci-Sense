import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/dvs_assets.dart';
import '../monetization/store_catalog.dart';

enum AppThemeMode {
  renaissance,
  nocturne,
  monochrome,
  blueprint,
  imperium,
  jade,
  sienna,
  florentine,
  slate,
  olive,
  sepia,
  ivory,
  terracotta,
  cobalt,
  amethyst,
  obsidian,
  aureum,
  lapisLazuli,
  crimson,
  celadon,
  midnight,
  copper,
  vellumNoir,
  veronese,
}

extension AppThemeModeMeta on AppThemeMode {
  String get displayName {
    switch (this) {
      case AppThemeMode.lapisLazuli:
        return 'Lapis Lazuli';
      case AppThemeMode.vellumNoir:
        return 'Vellum Noir';
      default:
        return name[0].toUpperCase() + name.substring(1);
    }
  }

  bool get isFree =>
      this == AppThemeMode.renaissance ||
      this == AppThemeMode.nocturne ||
      this == AppThemeMode.monochrome;

  /// 6 Apprentice palettes (indices 3..8) can be unlocked via Insight (450) or IAP.
  bool get isApprentice =>
      index >= AppThemeMode.blueprint.index &&
      index <= AppThemeMode.slate.index;

  /// 15 Premium & Masterwork palettes (indices 9..23) are strictly IAP-exclusive.
  bool get isIapOnly => index >= AppThemeMode.olive.index;

  bool get isMasterwork => index >= AppThemeMode.amethyst.index;

  bool get canUnlockWithInsight => isApprentice;

  int get insightCost => isApprentice ? 450 : 0;

  String shortTagFor({required bool isIndonesian}) {
    if (this == AppThemeMode.renaissance) return 'Default';
    if (isFree) return isIndonesian ? 'Gratis' : 'Free';
    if (isApprentice) return '450 Ins';
    return StoreCatalog.shortPriceOf(
      isMasterwork
          ? StoreCatalog.skuThemeMasterwork
          : StoreCatalog.skuThemeStandard,
      isIndonesian: isIndonesian,
    );
  }

  String fullPriceLabelFor({required bool isIndonesian}) {
    return StoreCatalog.priceOf(
      isMasterwork
          ? StoreCatalog.skuThemeMasterwork
          : StoreCatalog.skuThemeStandard,
      isIndonesian: isIndonesian,
    );
  }

  String get shortTag => shortTagFor(isIndonesian: false);

  String get fullPriceLabel => fullPriceLabelFor(isIndonesian: false);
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
    bgCanvas: Color(0xFFEFE4CA),
    bgSurface: Color(0xFFE5D4B0),
    inkPrimary: Color(0xFF382615),
    inkSecondary: Color(0xFF6A5036),
    accentPrimary: Color(0xFF6B4423),
    accentSecondary: Color(0xFF9A6D29),
    borderHairline: Color(0xFFB89F73),
    stateCorrect: Color(0xFF2E6F56),
    stateWrong: Color(0xFF8E3228),
    brightness: Brightness.light,
  );

  static const nocturne = DvsPalette(
    bgCanvas: Color(0xFF10141D),
    bgSurface: Color(0xFF1B2230),
    inkPrimary: Color(0xFFEDE8DC),
    inkSecondary: Color(0xFF9BA5B8),
    accentPrimary: Color(0xFFD8AF5A),
    accentSecondary: Color(0xFF6BA3D6),
    borderHairline: Color(0xFF313C52),
    stateCorrect: Color(0xFF52B788),
    stateWrong: Color(0xFFE06C75),
    brightness: Brightness.dark,
  );

  static const monochrome = DvsPalette(
    bgCanvas: Color(0xFFFFFFFF),
    bgSurface: Color(0xFFF3F3F3),
    inkPrimary: Color(0xFF000000),
    inkSecondary: Color(0xFF454545),
    accentPrimary: Color(0xFF000000),
    accentSecondary: Color(0xFF595959),
    borderHairline: Color(0xFF1F1F1F),
    stateCorrect: Color(0xFF000000),
    stateWrong: Color(0xFF000000),
    brightness: Brightness.light,
  );

  static const blueprint = DvsPalette(
    bgCanvas: Color(0xFF0B223F),
    bgSurface: Color(0xFF14355E),
    inkPrimary: Color(0xFFEAF4FF),
    inkSecondary: Color(0xFF9AC5F0),
    accentPrimary: Color(0xFF62C8FF),
    accentSecondary: Color(0xFF90D8FF),
    borderHairline: Color(0xFF2D5E96),
    stateCorrect: Color(0xFF64DFDF),
    stateWrong: Color(0xFFFF8585),
    brightness: Brightness.dark,
  );

  static const imperium = DvsPalette(
    bgCanvas: Color(0xFFFBF2E8),
    bgSurface: Color(0xFFF3E2D2),
    inkPrimary: Color(0xFF2E1418),
    inkSecondary: Color(0xFF73484E),
    accentPrimary: Color(0xFF8C1D2C),
    accentSecondary: Color(0xFFC28E36),
    borderHairline: Color(0xFFD7B5A5),
    stateCorrect: Color(0xFF2D6A4F),
    stateWrong: Color(0xFF9B2C2C),
    brightness: Brightness.light,
  );

  static const jade = DvsPalette(
    bgCanvas: Color(0xFFE6F3EC),
    bgSurface: Color(0xFFD4E9DD),
    inkPrimary: Color(0xFF112C22),
    inkSecondary: Color(0xFF3E6857),
    accentPrimary: Color(0xFF146B4F),
    accentSecondary: Color(0xFF2E8B6B),
    borderHairline: Color(0xFF9CC8B3),
    stateCorrect: Color(0xFF146B4F),
    stateWrong: Color(0xFF9B2C2C),
    brightness: Brightness.light,
  );

  static const amethyst = DvsPalette(
    bgCanvas: Color(0xFF181126),
    bgSurface: Color(0xFF281D3E),
    inkPrimary: Color(0xFFF5EEFF),
    inkSecondary: Color(0xFFC0B0DC),
    accentPrimary: Color(0xFFC295FF),
    accentSecondary: Color(0xFFE0B45A),
    borderHairline: Color(0xFF4B396E),
    stateCorrect: Color(0xFF6EE7B7),
    stateWrong: Color(0xFFFCA5A5),
    brightness: Brightness.dark,
  );

  static const obsidian = DvsPalette(
    bgCanvas: Color(0xFF070709),
    bgSurface: Color(0xFF15151B),
    inkPrimary: Color(0xFFF2F2F5),
    inkSecondary: Color(0xFFA0A0AD),
    accentPrimary: Color(0xFFD8D8E2),
    accentSecondary: Color(0xFF9494A6),
    borderHairline: Color(0xFF2F2F3B),
    stateCorrect: Color(0xFF6EE7B7),
    stateWrong: Color(0xFFF87171),
    brightness: Brightness.dark,
  );

  static const aureum = DvsPalette(
    bgCanvas: Color(0xFFF8EBC7),
    bgSurface: Color(0xFFF0D99E),
    inkPrimary: Color(0xFF342006),
    inkSecondary: Color(0xFF754E14),
    accentPrimary: Color(0xFFA86F10),
    accentSecondary: Color(0xFFC68A1E),
    borderHairline: Color(0xFFD2AA52),
    stateCorrect: Color(0xFF2E6F56),
    stateWrong: Color(0xFF8E3228),
    brightness: Brightness.light,
  );

  static const sienna = DvsPalette(
    bgCanvas: Color(0xFFF4D9C6),
    bgSurface: Color(0xFFEBC3A8),
    inkPrimary: Color(0xFF3B190B),
    inkSecondary: Color(0xFF7D3C20),
    accentPrimary: Color(0xFFB3441D),
    accentSecondary: Color(0xFFC85D32),
    borderHairline: Color(0xFFD49674),
    stateCorrect: Color(0xFF2E6F56),
    stateWrong: Color(0xFF8E3228),
    brightness: Brightness.light,
  );

  static const florentine = DvsPalette(
    bgCanvas: Color(0xFFF7E1E4),
    bgSurface: Color(0xFFEECBD0),
    inkPrimary: Color(0xFF3D1720),
    inkSecondary: Color(0xFF7D3D4A),
    accentPrimary: Color(0xFFA6344B),
    accentSecondary: Color(0xFFC05368),
    borderHairline: Color(0xFFD99FA9),
    stateCorrect: Color(0xFF2E6F56),
    stateWrong: Color(0xFF8E3228),
    brightness: Brightness.light,
  );

  static const slate = DvsPalette(
    bgCanvas: Color(0xFF1A2028),
    bgSurface: Color(0xFF27313D),
    inkPrimary: Color(0xFFEBF0F5),
    inkSecondary: Color(0xFFA3B2C2),
    accentPrimary: Color(0xFF84B2D9),
    accentSecondary: Color(0xFFA3C9E8),
    borderHairline: Color(0xFF405064),
    stateCorrect: Color(0xFF6EE7B7),
    stateWrong: Color(0xFFFCA5A5),
    brightness: Brightness.dark,
  );

  static const olive = DvsPalette(
    bgCanvas: Color(0xFFE4E9D2),
    bgSurface: Color(0xFFD4DDBB),
    inkPrimary: Color(0xFF252D14),
    inkSecondary: Color(0xFF536133),
    accentPrimary: Color(0xFF5D7326),
    accentSecondary: Color(0xFF7D913B),
    borderHairline: Color(0xFFAEC08B),
    stateCorrect: Color(0xFF2E6F56),
    stateWrong: Color(0xFF8E3228),
    brightness: Brightness.light,
  );

  static const sepia = DvsPalette(
    bgCanvas: Color(0xFFE2CCA9),
    bgSurface: Color(0xFFD4B78B),
    inkPrimary: Color(0xFF2B1808),
    inkSecondary: Color(0xFF5E3B1C),
    accentPrimary: Color(0xFF7A4414),
    accentSecondary: Color(0xFF9C5D22),
    borderHairline: Color(0xFFB38D5D),
    stateCorrect: Color(0xFF2E6F56),
    stateWrong: Color(0xFF8E3228),
    brightness: Brightness.light,
  );

  static const ivory = DvsPalette(
    bgCanvas: Color(0xFFFCFBF8),
    bgSurface: Color(0xFFF2EFE8),
    inkPrimary: Color(0xFF24221F),
    inkSecondary: Color(0xFF635E56),
    accentPrimary: Color(0xFF7D653C),
    accentSecondary: Color(0xFFA88952),
    borderHairline: Color(0xFFDCD6C9),
    stateCorrect: Color(0xFF2E6F56),
    stateWrong: Color(0xFF8E3228),
    brightness: Brightness.light,
  );

  static const terracotta = DvsPalette(
    bgCanvas: Color(0xFF29140E),
    bgSurface: Color(0xFF3E2017),
    inkPrimary: Color(0xFFFAEAE0),
    inkSecondary: Color(0xFFD9B29E),
    accentPrimary: Color(0xFFE88454),
    accentSecondary: Color(0xFFF2A679),
    borderHairline: Color(0xFF633628),
    stateCorrect: Color(0xFF6EE7B7),
    stateWrong: Color(0xFFFCA5A5),
    brightness: Brightness.dark,
  );

  static const cobalt = DvsPalette(
    bgCanvas: Color(0xFFDCE7F7),
    bgSurface: Color(0xFFC7D8F0),
    inkPrimary: Color(0xFF10203B),
    inkSecondary: Color(0xFF345282),
    accentPrimary: Color(0xFF1B4EA3),
    accentSecondary: Color(0xFF326CC4),
    borderHairline: Color(0xFF93B0DC),
    stateCorrect: Color(0xFF2E6F56),
    stateWrong: Color(0xFF8E3228),
    brightness: Brightness.light,
  );

  static const lapisLazuli = DvsPalette(
    bgCanvas: Color(0xFF0C1A38),
    bgSurface: Color(0xFF172D5C),
    inkPrimary: Color(0xFFF7F1E1),
    inkSecondary: Color(0xFFB3C3E6),
    accentPrimary: Color(0xFFE5BA5B),
    accentSecondary: Color(0xFF6EA0F2),
    borderHairline: Color(0xFF2E4D8A),
    stateCorrect: Color(0xFF6EE7B7),
    stateWrong: Color(0xFFFCA5A5),
    brightness: Brightness.dark,
  );

  static const crimson = DvsPalette(
    bgCanvas: Color(0xFF2A0B10),
    bgSurface: Color(0xFF42141C),
    inkPrimary: Color(0xFFFAECE8),
    inkSecondary: Color(0xFFDAA9AF),
    accentPrimary: Color(0xFFE85D6E),
    accentSecondary: Color(0xFFE5B567),
    borderHairline: Color(0xFF6B2530),
    stateCorrect: Color(0xFF6EE7B7),
    stateWrong: Color(0xFFFCA5A5),
    brightness: Brightness.dark,
  );

  static const celadon = DvsPalette(
    bgCanvas: Color(0xFF0E241F),
    bgSurface: Color(0xFF1A3A33),
    inkPrimary: Color(0xFFEAF7F3),
    inkSecondary: Color(0xFF9AC7BC),
    accentPrimary: Color(0xFF5CC9A7),
    accentSecondary: Color(0xFFD6B26B),
    borderHairline: Color(0xFF2E5C52),
    stateCorrect: Color(0xFF6EE7B7),
    stateWrong: Color(0xFFFCA5A5),
    brightness: Brightness.dark,
  );

  static const midnight = DvsPalette(
    bgCanvas: Color(0xFF0A0E24),
    bgSurface: Color(0xFF161D42),
    inkPrimary: Color(0xFFEBEEFA),
    inkSecondary: Color(0xFFA1AEDB),
    accentPrimary: Color(0xFF8CA8FF),
    accentSecondary: Color(0xFFC2D1FF),
    borderHairline: Color(0xFF2D396E),
    stateCorrect: Color(0xFF6EE7B7),
    stateWrong: Color(0xFFFCA5A5),
    brightness: Brightness.dark,
  );

  static const copper = DvsPalette(
    bgCanvas: Color(0xFF211610),
    bgSurface: Color(0xFF36241B),
    inkPrimary: Color(0xFFF8EBE0),
    inkSecondary: Color(0xFFD1B09B),
    accentPrimary: Color(0xFFE08C55),
    accentSecondary: Color(0xFFF0AD7A),
    borderHairline: Color(0xFF593D2E),
    stateCorrect: Color(0xFF6EE7B7),
    stateWrong: Color(0xFFFCA5A5),
    brightness: Brightness.dark,
  );

  static const vellumNoir = DvsPalette(
    bgCanvas: Color(0xFF171614),
    bgSurface: Color(0xFF262420),
    inkPrimary: Color(0xFFF2ECE0),
    inkSecondary: Color(0xFFB5AA98),
    accentPrimary: Color(0xFFD4AC5B),
    accentSecondary: Color(0xFFE3C47E),
    borderHairline: Color(0xFF423E36),
    stateCorrect: Color(0xFF6EE7B7),
    stateWrong: Color(0xFFFCA5A5),
    brightness: Brightness.dark,
  );

  static const veronese = DvsPalette(
    bgCanvas: Color(0xFFD7EAE2),
    bgSurface: Color(0xFFC2DFD3),
    inkPrimary: Color(0xFF122922),
    inkSecondary: Color(0xFF365E52),
    accentPrimary: Color(0xFF0F6B54),
    accentSecondary: Color(0xFF9C7228),
    borderHairline: Color(0xFF8AB8A6),
    stateCorrect: Color(0xFF0F6B54),
    stateWrong: Color(0xFF8E3228),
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
      case AppThemeMode.blueprint:
        return blueprint;
      case AppThemeMode.imperium:
        return imperium;
      case AppThemeMode.jade:
        return jade;
      case AppThemeMode.sienna:
        return sienna;
      case AppThemeMode.florentine:
        return florentine;
      case AppThemeMode.slate:
        return slate;
      case AppThemeMode.olive:
        return olive;
      case AppThemeMode.sepia:
        return sepia;
      case AppThemeMode.ivory:
        return ivory;
      case AppThemeMode.terracotta:
        return terracotta;
      case AppThemeMode.cobalt:
        return cobalt;
      case AppThemeMode.amethyst:
        return amethyst;
      case AppThemeMode.obsidian:
        return obsidian;
      case AppThemeMode.aureum:
        return aureum;
      case AppThemeMode.lapisLazuli:
        return lapisLazuli;
      case AppThemeMode.crimson:
        return crimson;
      case AppThemeMode.celadon:
        return celadon;
      case AppThemeMode.midnight:
        return midnight;
      case AppThemeMode.copper:
        return copper;
      case AppThemeMode.vellumNoir:
        return vellumNoir;
      case AppThemeMode.veronese:
        return veronese;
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
      fontFamily: 'CormorantGaramond',
      dividerColor: p.borderHairline,
      textTheme: TextTheme(
        displayLarge: TextStyle(
          fontFamily: 'CormorantGaramond',
          fontWeight: FontWeight.w600,
          color: p.inkPrimary,
          fontSize: 36,
          height: 1.08,
          letterSpacing: -0.5,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'CormorantGaramond',
          fontWeight: FontWeight.w600,
          color: p.inkPrimary,
          fontSize: 28,
          height: 1.12,
        ),
        titleLarge: TextStyle(
          fontFamily: 'CormorantGaramond',
          fontWeight: FontWeight.w600,
          color: p.inkPrimary,
          fontSize: 22,
          height: 1.2,
        ),
        titleMedium: TextStyle(
          fontFamily: 'CormorantGaramond',
          fontWeight: FontWeight.w600,
          color: p.inkPrimary,
          fontSize: 17.5,
          letterSpacing: 0.1,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'CormorantGaramond',
          color: p.inkPrimary,
          fontSize: 17,
          height: 1.45,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'CormorantGaramond',
          color: p.inkSecondary,
          fontSize: 15.5,
          height: 1.4,
        ),
        labelSmall: TextStyle(
          fontFamily: 'CormorantGaramond',
          fontWeight: FontWeight.w600,
          color: p.accentSecondary,
          fontSize: 10.5,
          letterSpacing: 2.0,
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
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.inkPrimary,
          backgroundColor: p.bgSurface.withValues(alpha: 0.55),
          side: BorderSide(color: p.borderHairline, width: 1.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.accentPrimary,
          foregroundColor: p.brightness == Brightness.dark
              ? p.bgCanvas
              : Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: p.accentPrimary),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.bgSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.borderHairline, width: 1.1),
        ),
      ),
      iconTheme: IconThemeData(color: p.inkPrimary),
    );
  }
}

/// Aged-vellum parchment backdrop with organic paper patina, Vitruvian drafting hairlines,
/// and slow-drifting golden dust motes wrapped in RepaintBoundary.
class ParchmentBackdrop extends StatelessWidget {
  final AppThemeMode mode;
  final Widget child;
  final bool enableParticles;

  const ParchmentBackdrop({
    super.key,
    required this.mode,
    required this.child,
    this.enableParticles = true,
  });

  @override
  Widget build(BuildContext context) {
    final p = DvsPalette.of(mode);
    final isMono = mode == AppThemeMode.monochrome;
    final isBlueprint = mode == AppThemeMode.blueprint;
    final grainOpacity = isMono
        ? 0.0
        : (p.brightness == Brightness.dark ? 0.07 : 0.11);
    final draftingOpacity = isMono ? 0.03 : (isBlueprint ? 0.14 : 0.065);
    final edgeTint = p.brightness == Brightness.dark
        ? Colors.black.withValues(alpha: 0.42)
        : (Color.lerp(p.bgSurface, p.accentPrimary, 0.24) ?? p.bgSurface)
              .withValues(alpha: isMono ? 0.04 : 0.28);
    final topGlow = p.brightness == Brightness.dark
        ? p.accentPrimary.withValues(alpha: 0.14)
        : p.accentSecondary.withValues(alpha: isMono ? 0.0 : 0.08);

    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 360),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                color: p.bgCanvas,
                gradient: RadialGradient(
                  center: const Alignment(0.0, -0.22),
                  radius: 1.12,
                  colors: [
                    Color.lerp(p.bgCanvas, topGlow, 0.45) ?? p.bgCanvas,
                    p.bgCanvas,
                    Color.lerp(p.bgCanvas, edgeTint, 0.55) ?? p.bgCanvas,
                  ],
                  stops: const [0.0, 0.58, 1.0],
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (grainOpacity > 0)
                    Opacity(
                      opacity: grainOpacity,
                      child: Image.asset(
                        'assets/textures/parchment_grain_256.png',
                        color: p.bgCanvas,
                        colorBlendMode: BlendMode.color,
                        repeat: ImageRepeat.repeat,
                        fit: BoxFit.none,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  CustomPaint(
                    painter: _AgedVellumPatinaPainter(
                      fiberColor: p.inkSecondary.withValues(
                        alpha: isMono ? 0.0 : 0.04,
                      ),
                      speckColor: p.accentSecondary.withValues(
                        alpha: isMono ? 0.0 : 0.08,
                      ),
                      edgeShadowColor: edgeTint,
                    ),
                  ),
                  CustomPaint(
                    painter: _DraftingBackdropPainter(
                      lineColor:
                          (isBlueprint ? p.accentPrimary : p.inkSecondary)
                              .withValues(alpha: draftingOpacity),
                      showBlueprintGrid: isBlueprint,
                    ),
                  ),
                  if (!isMono)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 360,
                      child: Opacity(
                        opacity: 0.085,
                        child: ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.white,
                              Colors.white,
                            ],
                            stops: [0.0, 0.45, 1.0],
                          ).createShader(bounds),
                          blendMode: BlendMode.dstIn,
                          child: SvgPicture.asset(
                            DvsAssets.florentineEngravingBg,
                            fit: BoxFit.cover,
                            colorFilter: ColorFilter.mode(
                              p.inkPrimary,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (enableParticles && !isMono)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: FloatingParticlesOverlay(
                  primaryColor: p.accentSecondary,
                  secondaryColor: p.accentPrimary,
                ),
              ),
            ),
          ),
        child,
      ],
    );
  }
}

class _AgedVellumPatinaPainter extends CustomPainter {
  final Color fiberColor;
  final Color speckColor;
  final Color edgeShadowColor;

  const _AgedVellumPatinaPainter({
    required this.fiberColor,
    required this.speckColor,
    required this.edgeShadowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Subtle aged-edge vignette burn around the perimeter of the sheet.
    final edgeRect = Offset.zero & size;
    final edgePaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.92,
        colors: [Colors.transparent, edgeShadowColor],
        stops: const [0.58, 1.0],
      ).createShader(edgeRect);
    canvas.drawRect(edgeRect, edgePaint);

    if (fiberColor.a == 0 && speckColor.a == 0) return;

    final rng = math.Random(1519); // Deterministic Da Vinci year seed.
    final fiberPaint = Paint()
      ..color = fiberColor
      ..strokeWidth = 0.7
      ..style = PaintingStyle.stroke;

    // Fine organic vellum fibers.
    for (var i = 0; i < 42; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final len = 8.0 + rng.nextDouble() * 18.0;
      final angle = rng.nextDouble() * math.pi;
      final dx = math.cos(angle) * len;
      final dy = math.sin(angle) * len;
      canvas.drawLine(Offset(x, y), Offset(x + dx, y + dy), fiberPaint);
    }

    // Subtle aged foxing specks.
    final speckPaint = Paint()..color = speckColor;
    for (var i = 0; i < 36; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final r = 0.6 + rng.nextDouble() * 1.4;
      canvas.drawCircle(Offset(x, y), r, speckPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _AgedVellumPatinaPainter oldDelegate) {
    return oldDelegate.fiberColor != fiberColor ||
        oldDelegate.speckColor != speckColor ||
        oldDelegate.edgeShadowColor != edgeShadowColor;
  }
}

/// Gentle floating golden dust motes / parchment embers at 60fps.
class FloatingParticlesOverlay extends StatefulWidget {
  final Color primaryColor;
  final Color secondaryColor;

  const FloatingParticlesOverlay({
    super.key,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  State<FloatingParticlesOverlay> createState() =>
      _FloatingParticlesOverlayState();
}

class _FloatingParticlesOverlayState extends State<FloatingParticlesOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_MoteSpec> _motes;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 38),
    )..repeat();
    final rng = math.Random(1452);
    _motes = List.generate(34, (i) {
      final depth = rng.nextDouble(); // 0.0 = far soft dust, 1.0 = near speck
      final thickness = 0.8 + depth * 1.1; // 0.8..1.9 px
      return _MoteSpec(
        xFraction: rng.nextDouble(),
        yOffset: rng.nextDouble(),
        speed: depth < 0.55 ? 1.0 : 2.0,
        thickness: thickness,
        halfLength: 0.25 + rng.nextDouble() * 1.1,
        tilt: rng.nextDouble() * math.pi,
        spin: (rng.nextDouble() - 0.5) * 1.4,
        swayAmp: 0.016 + rng.nextDouble() * 0.032,
        driftX: (rng.nextDouble() - 0.35) * 0.14,
        phase: rng.nextDouble() * math.pi * 2,
        twinkleFreq: (2 + (i % 3)).toDouble(),
        depth: depth,
        useSecondary: i % 5 == 0,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          isComplex: false,
          willChange: true,
          painter: _ParticlesPainter(
            progress: _controller.value,
            motes: _motes,
            primaryColor: widget.primaryColor,
            secondaryColor: widget.secondaryColor,
          ),
        );
      },
    );
  }
}

class _MoteSpec {
  final double xFraction;
  final double yOffset;
  final double speed;
  final double thickness;
  final double halfLength;
  final double tilt;
  final double spin;
  final double swayAmp;
  final double driftX;
  final double phase;
  final double twinkleFreq;
  final double depth;
  final bool useSecondary;

  const _MoteSpec({
    required this.xFraction,
    required this.yOffset,
    required this.speed,
    required this.thickness,
    required this.halfLength,
    required this.tilt,
    required this.spin,
    required this.swayAmp,
    required this.driftX,
    required this.phase,
    required this.twinkleFreq,
    required this.depth,
    required this.useSecondary,
  });
}

class _ParticlesPainter extends CustomPainter {
  final double progress;
  final List<_MoteSpec> motes;
  final Color primaryColor;
  final Color secondaryColor;

  const _ParticlesPainter({
    required this.progress,
    required this.motes,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final dustPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final m in motes) {
      final life = (progress * m.speed + m.yOffset) % 1.0;
      final envelope = math.sin(life * math.pi).clamp(0.0, 1.0);
      if (envelope <= 0.02) continue;

      final twinkle =
          0.52 +
          0.48 *
              math
                  .sin((progress * m.twinkleFreq * math.pi * 2) + m.phase)
                  .abs();
      final opacity = envelope * twinkle * (0.16 + m.depth * 0.24);
      if (opacity <= 0.015) continue;

      final y = (1.0 - life) * size.height;
      final sway =
          math.sin(life * math.pi * 2.0 + m.phase) * m.swayAmp +
          math.cos(life * math.pi + m.phase * 0.7) * (m.swayAmp * 0.4);
      final rawX = (m.xFraction + sway + life * m.driftX) % 1.0;
      final x = (rawX < 0 ? rawX + 1.0 : rawX) * size.width;

      final angle = m.tilt + life * m.spin * math.pi;
      final dx = math.cos(angle) * m.halfLength;
      final dy = math.sin(angle) * m.halfLength;
      final p1 = Offset(x - dx, y - dy);
      final p2 = Offset(x + dx, y + dy);

      final baseColor = m.useSecondary ? secondaryColor : primaryColor;

      // Soft outer wisp without GPU blur pass (butter-smooth 60fps).
      if (m.depth < 0.45) {
        dustPaint
          ..color = baseColor.withValues(alpha: opacity * 0.28)
          ..strokeWidth = m.thickness * 2.4;
        canvas.drawLine(p1, p2, dustPaint);
      }

      // Fine dust grain core.
      dustPaint
        ..color = baseColor.withValues(alpha: opacity)
        ..strokeWidth = m.thickness;
      canvas.drawLine(p1, p2, dustPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlesPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.secondaryColor != secondaryColor;
  }
}

class _DraftingBackdropPainter extends CustomPainter {
  final Color lineColor;
  final bool showBlueprintGrid;

  const _DraftingBackdropPainter({
    required this.lineColor,
    this.showBlueprintGrid = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    if (showBlueprintGrid) {
      final gridPaint = Paint()
        ..color = lineColor.withValues(alpha: lineColor.a * 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.55;
      const step = 28.0;
      for (var x = 0.0; x <= size.width; x += step) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
      }
      for (var y = 0.0; y <= size.height; y += step) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      }
    }

    final cx = size.width * 0.5;
    final cy = size.height * 0.34;
    final r = size.width * 0.42;

    canvas.drawCircle(Offset(cx, cy), r, paint);
    canvas.drawCircle(Offset(cx, cy), r * 0.618, paint);
    canvas.drawLine(Offset(cx, 0), Offset(cx, size.height), paint);
    canvas.drawLine(Offset(0, cy), Offset(size.width, cy), paint);
  }

  @override
  bool shouldRepaint(covariant _DraftingBackdropPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor ||
        oldDelegate.showBlueprintGrid != showBlueprintGrid;
  }
}
