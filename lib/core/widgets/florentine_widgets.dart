import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_theme.dart';

/// Renaissance Minimalism card with double hairline border and corner flourish.
class ManuscriptCard extends StatelessWidget {
  final DvsPalette palette;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool showFlourish;
  final bool highlighted;

  const ManuscriptCard({
    super.key,
    required this.palette,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.showFlourish = false,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = highlighted
        ? palette.accentSecondary
        : palette.borderHairline;
    return Container(
      decoration: BoxDecoration(
        color: highlighted
            ? palette.accentSecondary.withValues(alpha: 0.14)
            : palette.bgSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: highlighted ? 1.8 : 1.1),
      ),
      child: Stack(
        children: [
          if (showFlourish)
            Positioned(
              top: 6,
              right: 6,
              child: Opacity(
                opacity: 0.55,
                child: SvgPicture.asset(
                  'assets/ui/ornament_corner_flourish.svg',
                  width: 24,
                  height: 24,
                  colorFilter: ColorFilter.mode(
                    palette.accentSecondary,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}

class FlorentineSectionHeader extends StatelessWidget {
  final DvsPalette palette;
  final String title;
  final String? subtitle;

  const FlorentineSectionHeader({
    super.key,
    required this.palette,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
        ],
        const SizedBox(height: 8),
        SvgPicture.asset(
          'assets/ui/ornament_editorial_divider.svg',
          width: 140,
          colorFilter: ColorFilter.mode(
            palette.accentSecondary.withValues(alpha: 0.75),
            BlendMode.srcIn,
          ),
        ),
      ],
    );
  }
}
