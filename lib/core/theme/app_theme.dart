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
    accentPrimary: Color(0xFF382615),
    accentSecondary: Color(0xFF8E6528),
    borderHairline: Color(0xFFB89F73),
    stateCorrect: Color(0xFF2E6F56),
    stateWrong: Color(0xFF8E3228),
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
    bgCanvas: Color(0xFFF5EBD1),
    bgSurface: Color(0xFFEAD9B0),
    inkPrimary: Color(0xFF33220E),
    inkSecondary: Color(0xFF694B24),
    accentPrimary: Color(0xFF33220E),
    accentSecondary: Color(0xFF9E7022),
    borderHairline: Color(0xFFCFB57A),
    stateCorrect: Color(0xFF2E6F56),
    stateWrong: Color(0xFF8E3228),
    brightness: Brightness.light,
  );

  static const sienna = DvsPalette(
    bgCanvas: Color(0xFFF3E3D3),
    bgSurface: Color(0xFFE8CEB6),
    inkPrimary: Color(0xFF3D2114),
    inkSecondary: Color(0xFF73452E),
    accentPrimary: Color(0xFF3D2114),
    accentSecondary: Color(0xFFA34A28),
    borderHairline: Color(0xFFCFA987),
    stateCorrect: Color(0xFF2E6F56),
    stateWrong: Color(0xFF8E3228),
    brightness: Brightness.light,
  );

  static const florentine = DvsPalette(
    bgCanvas: Color(0xFFF4E8E6),
    bgSurface: Color(0xFFEAD7D3),
    inkPrimary: Color(0xFF3A2024),
    inkSecondary: Color(0xFF70494E),
    accentPrimary: Color(0xFF3A2024),
    accentSecondary: Color(0xFF9E545A),
    borderHairline: Color(0xFFD2B5AF),
    stateCorrect: Color(0xFF2E6F56),
    stateWrong: Color(0xFF8E3228),
    brightness: Brightness.light,
  );

  static const slate = DvsPalette(
    bgCanvas: Color(0xFF23282E),
    bgSurface: Color(0xFF1B2026),
    inkPrimary: Color(0xFFE4E8EC),
    inkSecondary: Color(0xFF9BA5B0),
    accentPrimary: Color(0xFFE4E8EC),
    accentSecondary: Color(0xFF8BA4B8),
    borderHairline: Color(0xFF38414C),
    stateCorrect: Color(0xFF6EE7B7),
    stateWrong: Color(0xFFFCA5A5),
    brightness: Brightness.dark,
  );

  static const olive = DvsPalette(
    bgCanvas: Color(0xFFEBECE0),
    bgSurface: Color(0xFFDFE0CE),
    inkPrimary: Color(0xFF2C301E),
    inkSecondary: Color(0xFF595F42),
    accentPrimary: Color(0xFF2C301E),
    accentSecondary: Color(0xFF707842),
    borderHairline: Color(0xFFC2C4A8),
    stateCorrect: Color(0xFF2E6F56),
    stateWrong: Color(0xFF8E3228),
    brightness: Brightness.light,
  );

  static const sepia = DvsPalette(
    bgCanvas: Color(0xFFEADBC4),
    bgSurface: Color(0xFFDEC9AA),
    inkPrimary: Color(0xFF2E1E10),
    inkSecondary: Color(0xFF61462C),
    accentPrimary: Color(0xFF2E1E10),
    accentSecondary: Color(0xFF855824),
    borderHairline: Color(0xFFC0A37B),
    stateCorrect: Color(0xFF2E6F56),
    stateWrong: Color(0xFF8E3228),
    brightness: Brightness.light,
  );

  static const ivory = DvsPalette(
    bgCanvas: Color(0xFFFAF7F0),
    bgSurface: Color(0xFFF2ECE0),
    inkPrimary: Color(0xFF2F2923),
    inkSecondary: Color(0xFF6B6054),
    accentPrimary: Color(0xFF2F2923),
    accentSecondary: Color(0xFF967438),
    borderHairline: Color(0xFFDFD5C2),
    stateCorrect: Color(0xFF2E6F56),
    stateWrong: Color(0xFF8E3228),
    brightness: Brightness.light,
  );

  static const terracotta = DvsPalette(
    bgCanvas: Color(0xFF301B16),
    bgSurface: Color(0xFF261410),
    inkPrimary: Color(0xFFF4E5DC),
    inkSecondary: Color(0xFFCCAFA0),
    accentPrimary: Color(0xFFF4E5DC),
    accentSecondary: Color(0xFFD98559),
    borderHairline: Color(0xFF4B2D25),
    stateCorrect: Color(0xFF6EE7B7),
    stateWrong: Color(0xFFFCA5A5),
    brightness: Brightness.dark,
  );

  static const cobalt = DvsPalette(
    bgCanvas: Color(0xFFE6ECF5),
    bgSurface: Color(0xFFD6E0EE),
    inkPrimary: Color(0xFF172338),
    inkSecondary: Color(0xFF43587A),
    accentPrimary: Color(0xFF172338),
    accentSecondary: Color(0xFF2C528C),
    borderHairline: Color(0xFFB4C4DB),
    stateCorrect: Color(0xFF2E6F56),
    stateWrong: Color(0xFF8E3228),
    brightness: Brightness.light,
  );

  static const lapisLazuli = DvsPalette(
    bgCanvas: Color(0xFF142038),
    bgSurface: Color(0xFF0F182C),
    inkPrimary: Color(0xFFF0EAD8),
    inkSecondary: Color(0xFFB5B8C9),
    accentPrimary: Color(0xFFF0EAD8),
    accentSecondary: Color(0xFFD9B15F),
    borderHairline: Color(0xFF28395C),
    stateCorrect: Color(0xFF6EE7B7),
    stateWrong: Color(0xFFFCA5A5),
    brightness: Brightness.dark,
  );

  static const crimson = DvsPalette(
    bgCanvas: Color(0xFF331216),
    bgSurface: Color(0xFF260C10),
    inkPrimary: Color(0xFFF5E8E2),
    inkSecondary: Color(0xFFCBA9A4),
    accentPrimary: Color(0xFFF5E8E2),
    accentSecondary: Color(0xFFD9A760),
    borderHairline: Color(0xFF522026),
    stateCorrect: Color(0xFF6EE7B7),
    stateWrong: Color(0xFFFCA5A5),
    brightness: Brightness.dark,
  );

  static const celadon = DvsPalette(
    bgCanvas: Color(0xFF172824),
    bgSurface: Color(0xFF111F1C),
    inkPrimary: Color(0xFFE6F0EC),
    inkSecondary: Color(0xFF9EB8B0),
    accentPrimary: Color(0xFFE6F0EC),
    accentSecondary: Color(0xFFC4A462),
    borderHairline: Color(0xFF28423C),
    stateCorrect: Color(0xFF6EE7B7),
    stateWrong: Color(0xFFFCA5A5),
    brightness: Brightness.dark,
  );

  static const midnight = DvsPalette(
    bgCanvas: Color(0xFF101424),
    bgSurface: Color(0xFF0B0E1A),
    inkPrimary: Color(0xFFE5E8F4),
    inkSecondary: Color(0xFF9BA4C4),
    accentPrimary: Color(0xFFE5E8F4),
    accentSecondary: Color(0xFF9EB6E8),
    borderHairline: Color(0xFF252D4A),
    stateCorrect: Color(0xFF6EE7B7),
    stateWrong: Color(0xFFFCA5A5),
    brightness: Brightness.dark,
  );

  static const copper = DvsPalette(
    bgCanvas: Color(0xFF261C17),
    bgSurface: Color(0xFF1D1511),
    inkPrimary: Color(0xFFF2E5DA),
    inkSecondary: Color(0xFFBFA796),
    accentPrimary: Color(0xFFF2E5DA),
    accentSecondary: Color(0xFFD18B5B),
    borderHairline: Color(0xFF423128),
    stateCorrect: Color(0xFF6EE7B7),
    stateWrong: Color(0xFFFCA5A5),
    brightness: Brightness.dark,
  );

  static const vellumNoir = DvsPalette(
    bgCanvas: Color(0xFF1C1B19),
    bgSurface: Color(0xFF151412),
    inkPrimary: Color(0xFFEBE6DC),
    inkSecondary: Color(0xFFA8A092),
    accentPrimary: Color(0xFFEBE6DC),
    accentSecondary: Color(0xFFC4A05A),
    borderHairline: Color(0xFF33302B),
    stateCorrect: Color(0xFF6EE7B7),
    stateWrong: Color(0xFFFCA5A5),
    brightness: Brightness.dark,
  );

  static const veronese = DvsPalette(
    bgCanvas: Color(0xFFEAE7DC),
    bgSurface: Color(0xFFDCD7C6),
    inkPrimary: Color(0xFF242A24),
    inkSecondary: Color(0xFF535E53),
    accentPrimary: Color(0xFF242A24),
    accentSecondary: Color(0xFF8F6A2C),
    borderHairline: Color(0xFFBEB69D),
    stateCorrect: Color(0xFF2E6F56),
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
    final grainOpacity = isMono
        ? 0.0
        : (p.brightness == Brightness.dark ? 0.16 : 0.28);
    final draftingOpacity = isMono ? 0.03 : 0.06;
    final edgeTint = p.brightness == Brightness.dark
        ? Colors.black.withValues(alpha: 0.32)
        : const Color(0xFF9C7A47).withValues(alpha: isMono ? 0.04 : 0.16);

    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: p.bgCanvas,
                gradient: RadialGradient(
                  center: const Alignment(0.0, -0.18),
                  radius: 1.08,
                  colors: [
                    p.bgCanvas,
                    Color.lerp(p.bgCanvas, p.bgSurface, 0.55) ?? p.bgCanvas,
                    Color.lerp(p.bgSurface, edgeTint, 0.55) ?? p.bgSurface,
                  ],
                  stops: const [0.0, 0.68, 1.0],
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
                        repeat: ImageRepeat.repeat,
                        fit: BoxFit.none,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  CustomPaint(
                    painter: _AgedVellumPatinaPainter(
                      fiberColor: p.inkSecondary.withValues(
                        alpha: isMono ? 0.0 : 0.045,
                      ),
                      speckColor: p.accentSecondary.withValues(
                        alpha: isMono ? 0.0 : 0.085,
                      ),
                      edgeShadowColor: edgeTint,
                    ),
                  ),
                  CustomPaint(
                    painter: _DraftingBackdropPainter(
                      lineColor: p.inkSecondary.withValues(
                        alpha: draftingOpacity,
                      ),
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

  const _DraftingBackdropPainter({required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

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
    return oldDelegate.lineColor != lineColor;
  }
}
