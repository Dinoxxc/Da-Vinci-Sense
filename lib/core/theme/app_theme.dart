import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/dvs_assets.dart';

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
        displayLarge: TextStyle(
          fontFamily: 'CormorantGaramond',
          fontWeight: FontWeight.w700,
          color: p.inkPrimary,
          fontSize: 34,
          height: 1.12,
          letterSpacing: -0.3,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'CormorantGaramond',
          fontWeight: FontWeight.w700,
          color: p.inkPrimary,
          fontSize: 28,
          height: 1.15,
        ),
        titleLarge: TextStyle(
          fontFamily: 'CormorantGaramond',
          fontWeight: FontWeight.w600,
          color: p.inkPrimary,
          fontSize: 22,
          height: 1.2,
        ),
        titleMedium: TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          color: p.inkPrimary,
          fontSize: 15.5,
          letterSpacing: 0.1,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'Inter',
          color: p.inkPrimary,
          fontSize: 15,
          height: 1.45,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'Inter',
          color: p.inkSecondary,
          fontSize: 13.5,
          height: 1.4,
        ),
        labelSmall: TextStyle(
          fontFamily: 'JetBrainsMono',
          fontWeight: FontWeight.w500,
          color: p.accentSecondary,
          fontSize: 10.5,
          letterSpacing: 1.6,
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
      duration: const Duration(seconds: 22),
    )..repeat();
    final rng = math.Random(1452);
    _motes = List.generate(22, (i) {
      return _MoteSpec(
        xFraction: rng.nextDouble(),
        yOffset: rng.nextDouble(),
        speed: 0.45 + rng.nextDouble() * 0.85,
        radius: 1.1 + rng.nextDouble() * 2.1,
        swayAmp: 0.015 + rng.nextDouble() * 0.03,
        phase: rng.nextDouble() * math.pi * 2,
        useSecondary: i % 4 == 0,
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
  final double radius;
  final double swayAmp;
  final double phase;
  final bool useSecondary;

  const _MoteSpec({
    required this.xFraction,
    required this.yOffset,
    required this.speed,
    required this.radius,
    required this.swayAmp,
    required this.phase,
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
    for (final m in motes) {
      final life = (progress * m.speed + m.yOffset) % 1.0;
      final alpha = math.sin(life * math.pi).clamp(0.0, 1.0);
      if (alpha <= 0.02) continue;

      final y = (1.0 - life) * size.height;
      final sway = math.sin(life * math.pi * 3 + m.phase) * m.swayAmp;
      final x = ((m.xFraction + sway) * size.width).clamp(0.0, size.width);
      final baseColor = m.useSecondary ? secondaryColor : primaryColor;

      final haloPaint = Paint()
        ..color = baseColor.withValues(alpha: alpha * 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawCircle(Offset(x, y), m.radius * 2.1, haloPaint);

      final corePaint = Paint()
        ..color = baseColor.withValues(alpha: alpha * 0.52);
      canvas.drawCircle(Offset(x, y), m.radius, corePaint);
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
