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

/// Visual theme swatch card for The Atelier (9 themes).
class AtelierSwatchCard extends StatelessWidget {
  final AppThemeMode mode;
  final DvsPalette activePalette;
  final bool selected;
  final VoidCallback onTap;

  const AtelierSwatchCard({
    super.key,
    required this.mode,
    required this.activePalette,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final swatch = DvsPalette.of(mode);
    final label = mode.name[0].toUpperCase() + mode.name.substring(1);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: activePalette.bgCanvas,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? activePalette.accentSecondary
                : activePalette.borderHairline,
            width: selected ? 1.8 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 22,
                    decoration: BoxDecoration(
                      color: swatch.bgCanvas,
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(6),
                      ),
                      border: Border.all(
                        color: swatch.borderHairline,
                        width: 0.7,
                      ),
                    ),
                  ),
                ),
                Container(width: 14, height: 22, color: swatch.accentPrimary),
                Container(
                  width: 14,
                  height: 22,
                  decoration: BoxDecoration(
                    color: swatch.accentSecondary,
                    borderRadius: const BorderRadius.horizontal(
                      right: Radius.circular(6),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: activePalette.inkPrimary,
                    ),
                  ),
                ),
                if (selected)
                  Icon(
                    Icons.check_circle,
                    size: 14,
                    color: activePalette.accentSecondary,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
