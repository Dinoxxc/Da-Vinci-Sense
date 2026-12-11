import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_theme.dart';

/// Renaissance Minimalism folio card with double-hairline inset frame and corner flourishes.
class ManuscriptCard extends StatefulWidget {
  final DvsPalette palette;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool showFlourish;
  final bool highlighted;
  final VoidCallback? onTap;

  const ManuscriptCard({
    super.key,
    required this.palette,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.showFlourish = false,
    this.highlighted = false,
    this.onTap,
  });

  @override
  State<ManuscriptCard> createState() => _ManuscriptCardState();
}

class _ManuscriptCardState extends State<ManuscriptCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final outerColor = widget.highlighted
        ? p.accentSecondary
        : p.borderHairline;
    final innerColor = widget.highlighted
        ? p.accentSecondary.withValues(alpha: 0.45)
        : p.borderHairline.withValues(alpha: 0.42);
    final shadowColor = p.brightness == Brightness.dark
        ? Colors.black.withValues(alpha: 0.28)
        : p.inkPrimary.withValues(alpha: 0.06);

    final baseFill = widget.highlighted
        ? Color.lerp(p.bgSurface, p.accentSecondary, 0.11) ?? p.bgSurface
        : p.bgSurface;
    final sheenFill =
        Color.lerp(
          baseFill,
          p.bgCanvas,
          p.brightness == Brightness.dark ? 0.18 : 0.42,
        ) ??
        baseFill;

    final card = AnimatedScale(
      scale: _pressed ? 0.985 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [sheenFill, baseFill],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: outerColor,
            width: widget.highlighted ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
            BoxShadow(
              color: shadowColor.withValues(alpha: shadowColor.a * 0.6),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: innerColor, width: 0.7),
                    ),
                  ),
                ),
              ),
            ),
            if (widget.showFlourish) ...[
              Positioned(
                top: 8,
                right: 8,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.55,
                    child: SvgPicture.asset(
                      'assets/ui/ornament_corner_flourish.svg',
                      width: 20,
                      height: 20,
                      colorFilter: ColorFilter.mode(
                        p.accentSecondary,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 8,
                left: 8,
                child: IgnorePointer(
                  child: Transform.rotate(
                    angle: math.pi,
                    child: Opacity(
                      opacity: 0.40,
                      child: SvgPicture.asset(
                        'assets/ui/ornament_corner_flourish.svg',
                        width: 20,
                        height: 20,
                        colorFilter: ColorFilter.mode(
                          p.accentSecondary,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
            Padding(padding: widget.padding, child: widget.child),
          ],
        ),
      ),
    );

    if (widget.onTap == null) return card;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: card,
    );
  }
}

class FlorentineSectionHeader extends StatelessWidget {
  final DvsPalette palette;
  final String title;
  final String? subtitle;
  final String? eyebrow;

  const FlorentineSectionHeader({
    super.key,
    required this.palette,
    required this.title,
    this.subtitle,
    this.eyebrow,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          Text(
            eyebrow!.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 3),
        ],
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        if (subtitle != null) ...[
          const SizedBox(height: 3),
          Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
        ],
        const SizedBox(height: 10),
        SvgPicture.asset(
          'assets/ui/ornament_editorial_divider.svg',
          width: 136,
          colorFilter: ColorFilter.mode(
            palette.accentSecondary.withValues(alpha: 0.8),
            BlendMode.srcIn,
          ),
        ),
      ],
    );
  }
}

/// Editorial Florentine action button (>= 48dp touch target).
class FlorentineButton extends StatelessWidget {
  final DvsPalette palette;
  final String label;
  final VoidCallback? onPressed;
  final bool filled;
  final IconData? icon;

  const FlorentineButton({
    super.key,
    required this.palette,
    required this.label,
    required this.onPressed,
    this.filled = true,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final bg = filled ? palette.accentPrimary : Colors.transparent;
    final fg = filled
        ? (palette.brightness == Brightness.dark
              ? const Color(0xFF12151C)
              : Colors.white)
        : palette.inkPrimary;
    final border = filled ? palette.accentPrimary : palette.accentSecondary;

    return SizedBox(
      height: 48,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: border, width: 1.2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: fg),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      fontSize: 14.5,
                      letterSpacing: 0.2,
                      color: fg,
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

class InsightPill extends StatelessWidget {
  final DvsPalette palette;
  final int balance;
  final String currencyLabel;

  const InsightPill({
    super.key,
    required this.palette,
    required this.balance,
    required this.currencyLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: palette.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: palette.accentSecondary.withValues(alpha: 0.85),
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            'assets/ui/ui_hint.svg',
            width: 16,
            height: 16,
            colorFilter: ColorFilter.mode(
              palette.accentSecondary,
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$balance $currencyLabel',
            style: TextStyle(
              fontFamily: 'JetBrainsMono',
              fontWeight: FontWeight.w500,
              color: palette.inkPrimary,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

class RomanBadge extends StatelessWidget {
  final DvsPalette palette;
  final String numeral;
  final bool active;

  const RomanBadge({
    super.key,
    required this.palette,
    required this.numeral,
    this.active = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active
            ? palette.accentPrimary.withValues(alpha: 0.12)
            : palette.bgCanvas,
        border: Border.all(
          color: active ? palette.accentSecondary : palette.borderHairline,
          width: 1.0,
        ),
      ),
      child: Text(
        numeral,
        style: TextStyle(
          fontFamily: 'CormorantGaramond',
          fontWeight: FontWeight.w700,
          fontSize: 15,
          color: active ? palette.inkPrimary : palette.inkSecondary,
        ),
      ),
    );
  }
}

String toRoman(int number) {
  const map = {
    1: 'I',
    2: 'II',
    3: 'III',
    4: 'IV',
    5: 'V',
    6: 'VI',
    7: 'VII',
    8: 'VIII',
    9: 'IX',
    10: 'X',
  };
  return map[number] ?? '$number';
}

/// Visual theme swatch card for The Atelier (24 curated paper & ink palettes).
class AtelierSwatchCard extends StatelessWidget {
  final AppThemeMode mode;
  final DvsPalette activePalette;
  final bool selected;
  final bool owned;
  final bool isIndonesian;
  final VoidCallback onTap;

  const AtelierSwatchCard({
    super.key,
    required this.mode,
    required this.activePalette,
    required this.selected,
    this.owned = true,
    this.isIndonesian = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final swatch = DvsPalette.of(mode);
    final tag = owned
        ? (mode == AppThemeMode.renaissance
              ? 'DEFAULT'
              : (isIndonesian ? 'DIMILIKI' : 'OWNED'))
        : mode.shortTagFor(isIndonesian: isIndonesian).toUpperCase();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: selected
                ? activePalette.inkPrimary
                : activePalette.borderHairline.withValues(alpha: 0.7),
            width: selected ? 1.5 : 0.75,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  border: Border.all(
                    color: activePalette.borderHairline.withValues(alpha: 0.35),
                    width: 0.5,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              colors: [swatch.bgCanvas, swatch.bgSurface],
                            ),
                          ),
                          child: Text(
                            'Aa',
                            style: TextStyle(
                              fontFamily: 'CormorantGaramond',
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: swatch.inkPrimary,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 6,
                        child: Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Container(color: swatch.inkPrimary),
                            ),
                            Expanded(
                              flex: 1,
                              child: Container(color: swatch.accentSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              mode.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'CormorantGaramond',
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: activePalette.inkPrimary,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              tag,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'CormorantGaramond',
                fontSize: 8.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.2,
                color: activePalette.accentSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Circular double-hairline medallion CTA with slow-rotating dashed outer orbit.
class SealTrigger extends StatefulWidget {
  final DvsPalette palette;
  final Widget child;
  final VoidCallback? onTap;
  final double size;

  const SealTrigger({
    super.key,
    required this.palette,
    required this.child,
    required this.onTap,
    this.size = 82,
  });

  @override
  State<SealTrigger> createState() => _SealTriggerState();
}

class _SealTriggerState extends State<SealTrigger>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbitController;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 45),
    )..repeat();
  }

  @override
  void dispose() {
    _orbitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 130),
        child: SizedBox(
          width: widget.size + 14,
          height: widget.size + 14,
          child: Stack(
            alignment: Alignment.center,
            children: [
              RotationTransition(
                turns: _orbitController,
                child: CustomPaint(
                  size: Size(widget.size + 12, widget.size + 12),
                  painter: _DashedOrbitPainter(
                    color: p.inkPrimary.withValues(alpha: 0.42),
                  ),
                ),
              ),
              Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: p.inkPrimary.withValues(alpha: 0.55),
                    width: 1.0,
                  ),
                  gradient: RadialGradient(
                    colors: [
                      p.bgCanvas.withValues(alpha: 0.45),
                      Colors.transparent,
                    ],
                  ),
                ),
                alignment: Alignment.center,
                child: widget.child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedOrbitPainter extends CustomPainter {
  final Color color;

  const _DashedOrbitPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const segments = 36;
    const sweep = (math.pi * 2) / segments;
    for (var i = 0; i < segments; i += 2) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * sweep,
        sweep * 0.9,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DashedOrbitPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Soft top & bottom edge fade for scrollable manuscript areas (hides hard cutoffs).
class FadeScrollEdge extends StatelessWidget {
  final Widget child;
  final double topStop;
  final double bottomStop;

  const FadeScrollEdge({
    super.key,
    required this.child,
    this.topStop = 0.05,
    this.bottomStop = 0.93,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [
          Colors.transparent,
          Colors.white,
          Colors.white,
          Colors.transparent,
        ],
        stops: [0.0, topStop, bottomStop, 1.0],
      ).createShader(bounds),
      blendMode: BlendMode.dstIn,
      child: child,
    );
  }
}

/// Poised sepia-ink interactive link with >= 48dp accessible hit area.
class TouchLink extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  const TouchLink({
    super.key,
    required this.child,
    required this.onTap,
    this.padding = const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: padding,
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: 1.0,
            child: child,
          ),
        ),
      ),
    );
  }
}
