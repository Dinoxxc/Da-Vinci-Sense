import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/florentine_widgets.dart';

/// Full-bleed Renaissance Revelation & Celebration modal shown when a player
/// completes a Codex (50/50), completes the Final Enigma, or reveals a Mind Identity.
Future<void> showRevelationModal(
  BuildContext context, {
  required DvsPalette palette,
  required String eyebrow,
  required String title,
  required String subtitle,
  required String svgAsset,
  required String actionLabel,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'Revelation',
    barrierColor: palette.bgCanvas.withValues(alpha: 0.96),
    transitionDuration: const Duration(milliseconds: 340),
    pageBuilder: (ctx, _, _) {
      return Material(
        color: Colors.transparent,
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    eyebrow.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: Theme.of(ctx).textTheme.labelSmall?.copyWith(
                      letterSpacing: 2.2,
                      color: palette.accentSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: 128,
                    height: 128,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette.bgSurface,
                      border: Border.all(
                        color: palette.accentSecondary.withValues(alpha: 0.78),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: palette.accentSecondary.withValues(
                            alpha: 0.22,
                          ),
                          blurRadius: 28,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(24),
                    child: SvgPicture.asset(
                      svgAsset,
                      colorFilter: ColorFilter.mode(
                        palette.inkPrimary,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: Theme.of(ctx).textTheme.displayLarge
                        ?.copyWith(fontSize: 30),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'CormorantGaramond',
                      fontStyle: FontStyle.italic,
                      fontSize: 16.5,
                      height: 1.45,
                      color: palette.inkSecondary,
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: 220,
                    child: FlorentineButton(
                      palette: palette,
                      label: actionLabel,
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (_, anim, _, child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
        child: child,
      );
    },
  );
}
