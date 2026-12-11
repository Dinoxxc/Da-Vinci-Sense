import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../engine/sense_engine.dart';

/// Canonical shared visual dimensions so glyphs in the question canvas
/// and in the 2x2 answer tiles always render at the exact same scale.
const double _kCanonicalShapeRadius = 26.0;
const double _kCanonicalTileWidth = 92.0;
const double _kCanonicalTileHeight = 48.0;
const double _kCanonicalGlyphSize = 26.0;
const double _kCanonicalBaselineHalfW = 22.0;
const double _kCanonicalBaselineY = 14.0;
const double _kCanonicalBaselineDrop = 9.0;

/// Shared clipped high-clarity engraving pattern renderer for both question
/// canvas tiles and option cards.
void _drawClippedEngravingPattern(
  Canvas canvas,
  Rect rect,
  String pattern,
  Color color,
) {
  final clipRRect = RRect.fromRectAndRadius(
    rect.deflate(1.5),
    const Radius.circular(7),
  );
  canvas.save();
  canvas.clipRRect(clipRRect);

  final strokePaint = Paint()
    ..color = color.withValues(alpha: 0.84)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0
    ..strokeCap = StrokeCap.round;

  final dotPaint = Paint()
    ..color = color.withValues(alpha: 0.86)
    ..style = PaintingStyle.fill;

  switch (pattern) {
    case 'horizontal':
      for (var y = rect.top + 8.0; y < rect.bottom - 3.0; y += 9.0) {
        canvas.drawLine(
          Offset(rect.left + 2, y),
          Offset(rect.right - 2, y),
          strokePaint,
        );
      }
      break;
    case 'vertical':
      for (var x = rect.left + 9.0; x < rect.right - 3.0; x += 9.0) {
        canvas.drawLine(
          Offset(x, rect.top + 2),
          Offset(x, rect.bottom - 2),
          strokePaint,
        );
      }
      break;
    case 'diagonal':
      final h = rect.height;
      for (var x = rect.left; x < rect.right + h; x += 10.5) {
        canvas.drawLine(
          Offset(x, rect.top),
          Offset(x - h, rect.bottom),
          strokePaint,
        );
      }
      break;
    case 'diagonal_rev':
      final h = rect.height;
      for (var x = rect.left - h; x < rect.right; x += 10.5) {
        canvas.drawLine(
          Offset(x, rect.top),
          Offset(x + h, rect.bottom),
          strokePaint,
        );
      }
      break;
    case 'crosshatch':
      final h = rect.height;
      for (var x = rect.left; x < rect.right + h; x += 12.0) {
        canvas.drawLine(
          Offset(x, rect.top),
          Offset(x - h, rect.bottom),
          strokePaint,
        );
      }
      for (var x = rect.left - h; x < rect.right; x += 12.0) {
        canvas.drawLine(
          Offset(x, rect.top),
          Offset(x + h, rect.bottom),
          strokePaint,
        );
      }
      break;
    case 'dotted':
      var rowIndex = 0;
      for (var y = rect.top + 9.0; y < rect.bottom - 4.0; y += 11.0) {
        final offsetX = (rowIndex % 2 == 0) ? 0.0 : 6.0;
        for (
          var x = rect.left + 9.0 + offsetX;
          x < rect.right - 4.0;
          x += 12.0
        ) {
          canvas.drawCircle(Offset(x, y), 2.5, dotPaint);
        }
        rowIndex++;
      }
      break;
    case 'chevron':
      for (var y = rect.top + 10.0; y < rect.bottom + 4.0; y += 11.0) {
        final path = Path()..moveTo(rect.left, y);
        var up = true;
        for (var x = rect.left + 9.0; x <= rect.right + 9.0; x += 9.0) {
          path.lineTo(x, up ? y - 6.0 : y);
          up = !up;
        }
        canvas.drawPath(path, strokePaint);
      }
      break;
    case 'concentric':
      for (
        var inset = 5.0;
        inset < math.min(rect.width, rect.height) / 2 - 2.0;
        inset += 7.5
      ) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            rect.deflate(inset),
            const Radius.circular(4),
          ),
          strokePaint,
        );
      }
      break;
    default:
      for (var y = rect.top + 8.0; y < rect.bottom - 3.0; y += 9.0) {
        canvas.drawLine(
          Offset(rect.left + 2, y),
          Offset(rect.right - 2, y),
          strokePaint,
        );
      }
      break;
  }

  canvas.restore();
}

Color _sharedPigmentColor(String token, DvsPalette palette) {
  if (palette.accentPrimary == const Color(0xFF000000)) {
    return const Color(0xFF888888);
  }
  switch (token) {
    case 'crimson':
      return const Color(0xFF9B2C2C);
    case 'cobalt':
      return const Color(0xFF244C7A);
    case 'ochre':
      return const Color(0xFFB68938);
    case 'verdigris':
      return const Color(0xFF2D6A4F);
    case 'plum':
      return const Color(0xFF6B3B6E);
    case 'umber':
      return const Color(0xFF6E4B2F);
    case 'teal':
      return const Color(0xFF1F6F78);
    case 'terracotta':
      return const Color(0xFFB85233);
    default:
      return palette.accentPrimary;
  }
}

/// Draws all 12 Renaissance geometric forms (polygons, circle, compass stars,
/// crescent, Roman arch, Greek cross, Vesica Piscis) cleanly at radius [r].
void _drawGeometricForm(
  Canvas canvas,
  Offset center,
  double r,
  String shapeName,
  Paint paint,
) {
  switch (shapeName) {
    case 'circle':
      canvas.drawCircle(center, r * 0.94, paint);
      canvas.drawCircle(
        center,
        r * 0.62,
        Paint()
          ..color = paint.color.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
      return;
    case 'star4':
    case 'star5':
      final points = shapeName == 'star4' ? 4 : 5;
      final path = Path();
      for (var i = 0; i < points * 2; i++) {
        final rad = i.isEven ? r : r * 0.44;
        final a = (math.pi * i) / points - math.pi / 2;
        final pt = Offset(
          center.dx + rad * math.cos(a),
          center.dy + rad * math.sin(a),
        );
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
      return;
    case 'crescent':
      final outer = Path()
        ..addArc(
          Rect.fromCircle(center: center, radius: r * 0.92),
          -math.pi * 0.68,
          math.pi * 1.36,
        );
      final inner = Path()
        ..addArc(
          Rect.fromCircle(
            center: center + Offset(r * 0.34, 0),
            radius: r * 0.72,
          ),
          math.pi * 0.56,
          -math.pi * 1.12,
        );
      canvas.drawPath(outer, paint);
      canvas.drawPath(inner, paint);
      return;
    case 'arch':
      final halfW = r * 0.74;
      final baseY = center.dy + r * 0.85;
      final springY = center.dy - r * 0.08;
      final path = Path()
        ..moveTo(center.dx - halfW, baseY)
        ..lineTo(center.dx - halfW, springY)
        ..arcTo(
          Rect.fromCircle(center: Offset(center.dx, springY), radius: halfW),
          math.pi,
          math.pi,
          false,
        )
        ..lineTo(center.dx + halfW, baseY)
        ..close();
      canvas.drawPath(path, paint);
      return;
    case 'cross':
      final arm = r * 0.34;
      final len = r * 0.94;
      final path = Path()
        ..moveTo(center.dx - arm, center.dy - len)
        ..lineTo(center.dx + arm, center.dy - len)
        ..lineTo(center.dx + arm, center.dy - arm)
        ..lineTo(center.dx + len, center.dy - arm)
        ..lineTo(center.dx + len, center.dy + arm)
        ..lineTo(center.dx + arm, center.dy + arm)
        ..lineTo(center.dx + arm, center.dy + len)
        ..lineTo(center.dx - arm, center.dy + len)
        ..lineTo(center.dx - arm, center.dy + arm)
        ..lineTo(center.dx - len, center.dy + arm)
        ..lineTo(center.dx - len, center.dy - arm)
        ..lineTo(center.dx - arm, center.dy - arm)
        ..close();
      canvas.drawPath(path, paint);
      return;
    case 'vesica':
      final path = Path()
        ..moveTo(center.dx, center.dy - r * 0.94)
        ..quadraticBezierTo(
          center.dx + r * 0.86,
          center.dy,
          center.dx,
          center.dy + r * 0.94,
        )
        ..quadraticBezierTo(
          center.dx - r * 0.86,
          center.dy,
          center.dx,
          center.dy - r * 0.94,
        )
        ..close();
      canvas.drawPath(path, paint);
      return;
    default:
      final sides = shapeName == 'triangle'
          ? 3
          : (shapeName == 'square' || shapeName == 'diamond'
                ? 4
                : (shapeName == 'pentagon'
                      ? 5
                      : (shapeName == 'octagon' ? 8 : 6)));
      final offsetAngle = shapeName == 'square' ? math.pi / 4 : 0.0;
      final path = Path();
      for (var i = 0; i < sides; i++) {
        final a = (2 * math.pi * i) / sides - math.pi / 2 + offsetAngle;
        final pt = Offset(
          center.dx + r * math.cos(a),
          center.dy + r * math.sin(a),
        );
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
  }
}

/// Draws a curved clockwise or counter-clockwise vector arrow (zero text).
void _drawCurvedRotationArrow(
  Canvas canvas,
  Offset center,
  double radius,
  bool clockwise,
  Color color, {
  double strokeWidth = 2.0,
}) {
  final paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = strokeWidth
    ..strokeCap = StrokeCap.round;

  final rect = Rect.fromCircle(center: center, radius: radius);
  final startAngle = clockwise ? -math.pi * 0.78 : -math.pi * 0.22;
  final sweepAngle = clockwise ? math.pi * 1.42 : -math.pi * 1.42;
  canvas.drawArc(rect, startAngle, sweepAngle, false, paint);

  final endAngle = startAngle + sweepAngle;
  final tip = Offset(
    center.dx + radius * math.cos(endAngle),
    center.dy + radius * math.sin(endAngle),
  );
  // Tangent vector at endAngle
  final tangent = clockwise
      ? Offset(-math.sin(endAngle), math.cos(endAngle))
      : Offset(math.sin(endAngle), -math.cos(endAngle));
  final normal = Offset(-tangent.dy, tangent.dx);
  final headLen = math.max(5.0, radius * 0.42);
  final headW = headLen * 0.65;
  final wing1 = tip - tangent * headLen + normal * headW;
  final wing2 = tip - tangent * headLen - normal * headW;
  canvas.drawLine(tip, wing1, paint);
  canvas.drawLine(tip, wing2, paint);
}

/// Draws a gear mechanism icon for answer tiles (CW, CCW, Lock, Static).
void _drawGearOptionGlyph(
  Canvas canvas,
  Offset center,
  double sizeRef,
  String token,
  DvsPalette palette,
) {
  final r = math.min(20.0, sizeRef * 0.34);
  if (token == 'arrow_cw') {
    _drawCurvedRotationArrow(
      canvas,
      center,
      r,
      true,
      palette.inkPrimary,
      strokeWidth: 2.4,
    );
    canvas.drawCircle(center, 2.6, Paint()..color = palette.accentSecondary);
  } else if (token == 'arrow_ccw') {
    _drawCurvedRotationArrow(
      canvas,
      center,
      r,
      false,
      palette.inkPrimary,
      strokeWidth: 2.4,
    );
    canvas.drawCircle(center, 2.6, Paint()..color = palette.accentSecondary);
  } else if (token == 'gear_lock') {
    final p = Paint()
      ..color = palette.inkPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.1
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, r * 0.85, p);
    final d = r * 0.56;
    canvas.drawLine(center + Offset(-d, -d), center + Offset(d, d), p);
    canvas.drawLine(center + Offset(d, -d), center + Offset(-d, d), p);
  } else {
    // gear_static: horizontal anchor / pause bars inside gear ring
    final p = Paint()
      ..color = palette.inkPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.1
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, r * 0.85, p);
    canvas.drawLine(
      center + Offset(-r * 0.28, -r * 0.40),
      center + Offset(-r * 0.28, r * 0.40),
      p,
    );
    canvas.drawLine(
      center + Offset(r * 0.28, -r * 0.40),
      center + Offset(r * 0.28, r * 0.40),
      p,
    );
  }
}

/// Draws visual rhythm glyphs (staff beat, wheel cluster, or organ pitch bar)
/// identically on both the question canvas and 2x2 option cards.
void _drawRhythmGlyph(
  Canvas canvas,
  Offset center,
  double maxW,
  double maxH,
  String token,
  DvsPalette palette,
) {
  final inkFill = Paint()
    ..color = palette.inkPrimary
    ..style = PaintingStyle.fill;
  final inkStroke = Paint()
    ..color = palette.inkPrimary
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.8;
  final goldFill = Paint()
    ..color = palette.accentSecondary
    ..style = PaintingStyle.fill;
  final staffPaint = Paint()
    ..color = palette.accentSecondary.withValues(alpha: 0.55)
    ..strokeWidth = 1.2;

  final level = int.tryParse(token.split('_').last) ?? 1;

  if (token.startsWith('rhy_bar_')) {
    final baseY = center.dy + maxH * 0.34;
    final maxBarH = math.min(maxH * 0.64, 46.0);
    final isDouble = level > 4;
    final tierLevel = ((level - 1) % 4) + 1;
    final barW = math.min(
      maxW * (isDouble ? 0.22 : 0.34),
      isDouble ? 11.0 : 18.0,
    );
    final barH = maxBarH * (0.28 + 0.24 * (tierLevel - 1));
    canvas.drawLine(
      Offset(center.dx - 18, baseY),
      Offset(center.dx + 18, baseY),
      staffPaint,
    );
    void drawPipe(double px) {
      final rect = Rect.fromLTWH(px - barW / 2, baseY - barH, barW, barH);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        Paint()..color = palette.accentSecondary.withValues(alpha: 0.25),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        inkStroke,
      );
      canvas.drawCircle(Offset(px, baseY - barH - 4.0), 2.3, goldFill);
    }

    if (isDouble) {
      drawPipe(center.dx - barW * 0.68);
      drawPipe(center.dx + barW * 0.68);
    } else {
      drawPipe(center.dx);
    }
    return;
  }

  if (token.startsWith('rhy_wheel_')) {
    final r = math.min(math.min(maxW, maxH) * 0.32, 16.0);
    canvas.drawCircle(center, r, inkStroke);
    final isCrowned = level > 4;
    if (isCrowned) {
      canvas.drawCircle(
        center,
        r * 0.72,
        Paint()
          ..color = palette.accentSecondary.withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
    final count = ((level - 1) % 4) + 1;
    if (count == 1) {
      canvas.drawCircle(center, 4.0, goldFill);
    } else {
      for (var i = 0; i < count; i++) {
        final a = (2 * math.pi * i) / count - math.pi / 2;
        canvas.drawCircle(
          Offset(
            center.dx + r * 0.44 * math.cos(a),
            center.dy + r * 0.44 * math.sin(a),
          ),
          2.8,
          i == 0 ? goldFill : inkFill,
        );
      }
    }
    return;
  }

  // Default: rhy_staff_1..8 (8 distinct musical beat cadences on staff line)
  final halfW = math.min(maxW * 0.38, 28.0);
  canvas.drawLine(
    Offset(center.dx - halfW, center.dy),
    Offset(center.dx + halfW, center.dy),
    staffPaint,
  );
  switch (level.clamp(1, 8)) {
    case 1:
      canvas.drawCircle(center, 6.2, inkFill);
      break;
    case 2:
      canvas.drawCircle(center + Offset(-halfW * 0.42, 0), 5.2, inkFill);
      canvas.drawCircle(center + Offset(halfW * 0.42, 0), 5.2, inkFill);
      break;
    case 3:
      canvas.drawCircle(center + Offset(-halfW * 0.62, 0), 4.8, inkFill);
      canvas.drawCircle(center, 4.2, Paint()..color = palette.bgCanvas);
      canvas.drawCircle(center, 4.2, inkStroke);
      canvas.drawCircle(center + Offset(halfW * 0.62, 0), 4.8, inkFill);
      break;
    case 4:
      canvas.drawCircle(center + Offset(-halfW * 0.56, 0), 5.0, goldFill);
      canvas.drawLine(
        center + Offset(-6, 0),
        center + Offset(6, 0),
        inkStroke..strokeWidth = 2.4,
      );
      canvas.drawCircle(center + Offset(halfW * 0.56, 0), 5.0, goldFill);
      break;
    case 5:
      canvas.drawCircle(
        center + Offset(-halfW * 0.62, 0),
        4.2,
        Paint()..color = palette.bgCanvas,
      );
      canvas.drawCircle(center + Offset(-halfW * 0.62, 0), 4.2, inkStroke);
      canvas.drawCircle(center, 5.4, goldFill);
      canvas.drawCircle(
        center + Offset(halfW * 0.62, 0),
        4.2,
        Paint()..color = palette.bgCanvas,
      );
      canvas.drawCircle(center + Offset(halfW * 0.62, 0), 4.2, inkStroke);
      break;
    case 6:
      canvas.drawCircle(center + Offset(-halfW * 0.62, 0), 4.5, inkFill);
      canvas.drawCircle(center, 4.5, inkFill);
      canvas.drawCircle(center + Offset(halfW * 0.62, 0), 4.5, inkFill);
      break;
    case 7:
      canvas.drawCircle(
        center + Offset(-halfW * 0.42, 0),
        4.8,
        Paint()..color = palette.bgCanvas,
      );
      canvas.drawCircle(center + Offset(-halfW * 0.42, 0), 4.8, inkStroke);
      canvas.drawCircle(
        center + Offset(halfW * 0.42, 0),
        4.8,
        Paint()..color = palette.bgCanvas,
      );
      canvas.drawCircle(center + Offset(halfW * 0.42, 0), 4.8, inkStroke);
      break;
    default:
      canvas.drawLine(
        center + Offset(-halfW * 0.62, -6),
        center + Offset(-halfW * 0.62, 6),
        inkStroke..strokeWidth = 2.0,
      );
      canvas.drawCircle(center, 5.4, goldFill);
      canvas.drawLine(
        center + Offset(halfW * 0.62, -6),
        center + Offset(halfW * 0.62, 6),
        inkStroke..strokeWidth = 2.0,
      );
      break;
  }
}

/// Draws a transformed typographic glyph (supports upright, mirror_x, mirror_y,
/// rot_90, rot_180, baseline_drop) identically on canvas and options.
void _drawTransformedGlyph(
  Canvas canvas,
  Offset center,
  String glyph,
  String tf,
  DvsPalette palette, {
  double fontSize = _kCanonicalGlyphSize,
  bool showBaseline = true,
}) {
  if (showBaseline) {
    canvas.drawLine(
      Offset(
        center.dx - _kCanonicalBaselineHalfW,
        center.dy + _kCanonicalBaselineY,
      ),
      Offset(
        center.dx + _kCanonicalBaselineHalfW,
        center.dy + _kCanonicalBaselineY,
      ),
      Paint()
        ..color = palette.accentSecondary.withValues(alpha: 0.65)
        ..strokeWidth = 1.2,
    );
  }
  canvas.save();
  canvas.translate(center.dx, center.dy);
  if (tf.contains('mirror_x')) {
    canvas.scale(-1, 1);
  } else if (tf.contains('mirror_y')) {
    canvas.scale(1, -1);
  } else if (tf.contains('rot_180')) {
    canvas.rotate(math.pi);
  } else if (tf.contains('rot_90')) {
    canvas.rotate(math.pi / 2);
  } else if (tf.contains('baseline_drop')) {
    canvas.translate(0, _kCanonicalBaselineDrop);
  }
  final tp = TextPainter(
    text: TextSpan(
      text: glyph,
      style: TextStyle(
        color: palette.inkPrimary,
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        fontFamily: 'CormorantGaramond',
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
  canvas.restore();
}

/// Pure vector CustomPainter rendering all 9 Visual Primitives with
/// non-color-only hatching/shapes, live sequential-pair / double-tap preview,
/// and zero heavy assets.
class PrimitiveCanvasPainter extends CustomPainter {
  final PuzzleItem puzzle;
  final DvsPalette palette;
  final List<String> selectedOptionIds;
  final String? pendingDoubleTapId;
  final double ahaProgress;

  const PrimitiveCanvasPainter({
    required this.puzzle,
    required this.palette,
    this.selectedOptionIds = const [],
    this.pendingDoubleTapId,
    this.ahaProgress = 0.0,
  });

  PuzzleOption? _optionById(String? id) {
    if (id == null) return null;
    for (final o in puzzle.options) {
      if (o.optionId == id) return o;
    }
    return null;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final borderPaint = Paint()
      ..color = palette.borderHairline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)),
      borderPaint,
    );
    if (ahaProgress > 0.0 && ahaProgress < 1.0) {
      final glowAlpha = math.sin(ahaProgress * math.pi) * 0.65;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(1.5),
          const Radius.circular(11),
        ),
        Paint()
          ..color = palette.accentSecondary.withValues(alpha: glowAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6,
      );
    }

    final elements = (puzzle.canvasSpec['elements'] as List?) ?? const [];
    if (elements.isEmpty) return;

    final layout = '${puzzle.canvasSpec['layout'] ?? ''}';
    if (layout == 'pair_match_slots') {
      _paintPairMatchSlots(canvas, size);
      return;
    }

    switch (puzzle.primitive) {
      case VisualPrimitive.geometry:
        _paintGeometryRow(canvas, size, elements);
        break;
      case VisualPrimitive.letters:
      case VisualPrimitive.numbers:
        _paintSequenceTiles(canvas, size, elements);
        break;
      case VisualPrimitive.rhythm:
        _paintRhythm(canvas, size, elements, layout);
        break;
      case VisualPrimitive.color:
        _paintColorPatternGrid(canvas, size, elements, layout);
        break;
      case VisualPrimitive.typography:
        _paintTypographyGrid(canvas, size, elements, layout);
        break;
      case VisualPrimitive.symbols:
        _paintSymbolRow(canvas, size, elements);
        break;
      case VisualPrimitive.graphs:
        _paintGearGraph(canvas, size, elements);
        break;
      case VisualPrimitive.scales:
        _paintBalanceScale(canvas, size, elements);
        break;
    }
  }

  /// Renders two clean live-filling `[ ? ]  =  [ ? ]` slots for sequentialPair
  /// matching puzzles (Color, Geometry, Symbols).
  void _paintPairMatchSlots(Canvas canvas, Size size) {
    final cy = size.height / 2;
    final leftCenter = Offset(size.width * 0.28, cy);
    final rightCenter = Offset(size.width * 0.72, cy);
    final slotW = math.min(_kCanonicalTileWidth, size.width * 0.32);
    final slotH = math.min(_kCanonicalTileHeight + 12, size.height * 0.56);

    final firstOpt = selectedOptionIds.isNotEmpty
        ? _optionById(selectedOptionIds.first)
        : null;
    final secondOpt = selectedOptionIds.length > 1
        ? _optionById(selectedOptionIds[1])
        : null;

    void drawSlot(Offset c, PuzzleOption? opt) {
      final rect = Rect.fromCenter(center: c, width: slotW, height: slotH);
      final isFilled = opt != null;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(9)),
        Paint()
          ..color = isFilled
              ? palette.accentSecondary.withValues(alpha: 0.14)
              : palette.bgCanvas.withValues(alpha: 0.6)
          ..style = PaintingStyle.fill,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(9)),
        Paint()
          ..color = isFilled
              ? palette.accentSecondary
              : palette.accentPrimary.withValues(alpha: 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isFilled ? 1.8 : 1.4,
      );
      if (opt == null) {
        _drawCenteredText(canvas, '?', c, 24, palette.accentPrimary);
      } else {
        _paintMiniOptionPreview(canvas, rect, opt);
      }
    }

    drawSlot(leftCenter, firstOpt);
    if (puzzle.primitive == VisualPrimitive.color) {
      // Subtle 3-line engraving motif above '=' to cue pattern matching
      final motifPaint = Paint()
        ..color = palette.accentSecondary.withValues(alpha: 0.7)
        ..strokeWidth = 1.3
        ..strokeCap = StrokeCap.round;
      for (var dy = -22.0; dy <= -14.0; dy += 4.0) {
        canvas.drawLine(
          Offset(size.width * 0.50 - 9, cy + dy),
          Offset(size.width * 0.50 + 9, cy + dy),
          motifPaint,
        );
      }
    }
    _drawCenteredText(
      canvas,
      '=',
      Offset(size.width * 0.50, cy),
      24,
      palette.accentSecondary,
    );
    drawSlot(rightCenter, secondOpt);
  }

  void _paintMiniOptionPreview(Canvas canvas, Rect rect, PuzzleOption opt) {
    final c = rect.center;
    final token = opt.shapeToken ?? '';
    if (puzzle.primitive == VisualPrimitive.color) {
      final inner = rect.deflate(6);
      canvas.drawRRect(
        RRect.fromRectAndRadius(inner, const Radius.circular(6)),
        Paint()
          ..color = _sharedPigmentColor(
            opt.colorToken ?? '',
            palette,
          ).withValues(alpha: 0.36),
      );
      _drawClippedEngravingPattern(canvas, inner, token, palette.inkPrimary);
    } else if (puzzle.primitive == VisualPrimitive.geometry) {
      final parts = token.split('_');
      final shapeName = parts.isNotEmpty ? parts.first : 'hexagon';
      final deg = double.tryParse(parts.isNotEmpty ? parts.last : '0') ?? 0.0;
      final r = math.min(20.0, rect.shortestSide * 0.36);
      _drawGeometricForm(
        canvas,
        c,
        r,
        shapeName,
        Paint()
          ..color = palette.inkPrimary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.9,
      );
      final rad = (deg - 90) * math.pi / 180.0;
      canvas.drawCircle(
        Offset(
          c.dx + r * 0.70 * math.cos(rad),
          c.dy + r * 0.70 * math.sin(rad),
        ),
        4.0,
        Paint()..color = palette.accentSecondary,
      );
    } else if (puzzle.primitive == VisualPrimitive.symbols) {
      final rays = int.tryParse(token.split('_').last) ?? 4;
      final r = math.min(20.0, rect.shortestSide * 0.36);
      canvas.drawCircle(
        c,
        r * 0.36,
        Paint()
          ..color = palette.inkPrimary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      final rayPaint = Paint()
        ..color = palette.accentSecondary
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < rays; i++) {
        final a = (2 * math.pi * i) / rays - math.pi / 2;
        canvas.drawLine(
          Offset(c.dx + r * 0.45 * math.cos(a), c.dy + r * 0.45 * math.sin(a)),
          Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a)),
          rayPaint,
        );
      }
    } else {
      _drawCenteredText(
        canvas,
        opt.label.en,
        c,
        18,
        palette.inkPrimary,
        mono: true,
      );
    }
  }

  void _paintGeometryRow(Canvas canvas, Size size, List elements) {
    final layout = '${puzzle.canvasSpec['layout'] ?? ''}';
    final stroke = Paint()
      ..color = palette.inkPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    final gold = Paint()
      ..color = palette.accentSecondary
      ..style = PaintingStyle.fill;

    if (layout == 'grid_3x3' && elements.length >= 9) {
      final cellW = size.width / 3;
      final cellH = size.height / 3;
      final r = math.min(cellW * 0.30, cellH * 0.36);
      final thinStroke = Paint()
        ..color = palette.inkPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.65;
      for (var i = 0; i < 9; i++) {
        final col = i % 3;
        final row = i ~/ 3;
        final cx = cellW * (col + 0.5);
        final cy = cellH * (row + 0.5);
        final el = elements[i];
        if (el is Map && el['shape'] == 'slot_missing') {
          _drawCenteredText(
            canvas,
            '?',
            Offset(cx, cy),
            20,
            palette.accentPrimary,
          );
          continue;
        }
        final shapeName = el is Map ? '${el['shape'] ?? 'hexagon'}' : 'hexagon';
        final deg =
            (el is Map
                ? ((el['angle_deg'] ?? el['notch_deg']) as num?)?.toDouble()
                : 0.0) ??
            0.0;
        _drawGeometricForm(canvas, Offset(cx, cy), r, shapeName, thinStroke);
        final rad = (deg - 90) * math.pi / 180.0;
        canvas.drawCircle(
          Offset(cx + r * 0.68 * math.cos(rad), cy + r * 0.68 * math.sin(rad)),
          3.6,
          gold,
        );
      }
      return;
    }

    final count = elements.length;
    final cellW = size.width / count;
    final cy = size.height / 2;
    final radius = math.min(
      _kCanonicalShapeRadius,
      math.min(cellW * 0.34, size.height * 0.34),
    );

    for (var i = 0; i < count; i++) {
      final cx = cellW * (i + 0.5);
      final el = elements[i];
      if (el is Map && el['shape'] == 'slot_missing') {
        _drawCenteredText(
          canvas,
          '?',
          Offset(cx, cy),
          24,
          palette.accentPrimary,
        );
        continue;
      }
      final shapeName = el is Map ? '${el['shape'] ?? 'hexagon'}' : 'hexagon';
      final deg =
          (el is Map ? (el['notch_deg'] as num?)?.toDouble() : 0.0) ?? 0.0;
      _drawGeometricForm(canvas, Offset(cx, cy), radius, shapeName, stroke);
      final rad = (deg - 90) * math.pi / 180.0;
      final notch = Offset(
        cx + radius * 0.70 * math.cos(rad),
        cy + radius * 0.70 * math.sin(rad),
      );
      canvas.drawCircle(notch, 5.0, gold);
    }
  }

  void _paintSequenceTiles(Canvas canvas, Size size, List elements) {
    final layout = '${puzzle.canvasSpec['layout'] ?? 'sequence_row'}';
    final boxPaint = Paint()
      ..color = palette.bgCanvas
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = palette.accentSecondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    if (layout == 'grid_3x3' && elements.length >= 9) {
      final cellW = size.width / 3;
      final cellH = size.height / 3;
      final tileW = math.min(cellW * 0.72, 74.0);
      final tileH = math.min(cellH * 0.78, 36.0);
      for (var i = 0; i < 9; i++) {
        final col = i % 3;
        final row = i ~/ 3;
        final center = Offset(cellW * (col + 0.5), cellH * (row + 0.5));
        final rect = Rect.fromCenter(
          center: center,
          width: tileW,
          height: tileH,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(6)),
          boxPaint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(6)),
          borderPaint,
        );
        final label = '${elements[i]}';
        _drawCenteredText(
          canvas,
          label,
          center,
          label.length > 2 ? 14 : 17,
          label == '?' ? palette.accentPrimary : palette.inkPrimary,
          mono: true,
        );
      }
      return;
    }

    final count = elements.length;
    final cellW = size.width / count;
    final cy = size.height / 2;
    final boxSize = math.min(cellW * 0.76, size.height * 0.62);
    var filledSlotCursor = 0;

    for (var i = 0; i < count; i++) {
      final cx = cellW * (i + 0.5);
      final rawLabel = '${elements[i]}';
      final isOperator = rawLabel == '+' || rawLabel == '=';
      if (isOperator) {
        _drawCenteredText(
          canvas,
          rawLabel,
          Offset(cx, cy),
          22,
          palette.accentSecondary,
          mono: true,
        );
        continue;
      }

      var displayLabel = rawLabel;
      var isLivePreview = false;
      if (rawLabel == '?' && filledSlotCursor < selectedOptionIds.length) {
        final opt = _optionById(selectedOptionIds[filledSlotCursor]);
        if (opt != null) {
          displayLabel = opt.label.en;
          isLivePreview = true;
        }
        filledSlotCursor++;
      } else if (rawLabel == '?' && pendingDoubleTapId != null) {
        final opt = _optionById(pendingDoubleTapId);
        if (opt != null) {
          displayLabel = opt.label.en;
          isLivePreview = true;
        }
      }

      final rect = Rect.fromCenter(
        center: Offset(cx, cy),
        width: boxSize,
        height: boxSize * 0.78,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        isLivePreview
            ? (Paint()..color = palette.accentSecondary.withValues(alpha: 0.16))
            : boxPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        isLivePreview
            ? (Paint()
                ..color = palette.accentSecondary
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.9)
            : borderPaint,
      );
      _drawCenteredText(
        canvas,
        displayLabel,
        Offset(cx, cy),
        displayLabel.length > 2 ? 15 : 20,
        displayLabel == '?'
            ? palette.accentPrimary
            : (isLivePreview ? palette.accentSecondary : palette.inkPrimary),
        mono: true,
      );
    }
  }

  /// Renders all 3 visual Rhythm modes: Musical Staff, Astrolabe Wheel, and Organ Pitch Bars.
  void _paintRhythm(Canvas canvas, Size size, List elements, String layout) {
    if (layout == 'rhythm_wheel' && elements.length >= 6) {
      final center = Offset(size.width / 2, size.height / 2);
      final wheelR = math.min(size.width, size.height) * 0.36;
      canvas.drawCircle(
        center,
        wheelR,
        Paint()
          ..color = palette.accentSecondary.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
      // Vertical mirror axis
      canvas.drawLine(
        Offset(center.dx, center.dy - wheelR - 10),
        Offset(center.dx, center.dy + wheelR + 10),
        Paint()
          ..color = palette.accentSecondary.withValues(alpha: 0.30)
          ..strokeWidth = 1.0,
      );
      for (var i = 0; i < 6; i++) {
        // Symmetric 6-node wheel: top-left, mid-left, bot-left, bot-right, mid-right, top-right
        final angles = [
          -math.pi * 0.67,
          math.pi,
          math.pi * 0.67,
          math.pi * 0.33,
          0.0,
          -math.pi * 0.33,
        ];
        final a = angles[i];
        final node = Offset(
          center.dx + wheelR * math.cos(a),
          center.dy + wheelR * math.sin(a),
        );
        canvas.drawCircle(node, 16, Paint()..color = palette.bgCanvas);
        final tok = '${elements[i]}';
        if (tok == '?') {
          canvas.drawCircle(
            node,
            16,
            Paint()
              ..color = palette.accentPrimary
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.8,
          );
          _drawCenteredText(canvas, '?', node, 18, palette.accentPrimary);
        } else {
          _drawRhythmGlyph(canvas, node, 32, 32, tok, palette);
        }
      }
      return;
    }

    if (layout == 'rhythm_bars') {
      final count = elements.length;
      final cellW = size.width / count;
      final cy = size.height * 0.54;
      for (var i = 0; i < count; i++) {
        final cx = cellW * (i + 0.5);
        final tok = '${elements[i]}';
        if (tok == '?') {
          final rect = Rect.fromCenter(
            center: Offset(cx, cy - 6),
            width: 26,
            height: 44,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(5)),
            Paint()
              ..color = palette.accentPrimary.withValues(alpha: 0.75)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5,
          );
          _drawCenteredText(
            canvas,
            '?',
            Offset(cx, cy - 6),
            20,
            palette.accentPrimary,
          );
        } else {
          _drawRhythmGlyph(
            canvas,
            Offset(cx, cy),
            cellW * 0.7,
            size.height * 0.78,
            tok,
            palette,
          );
        }
      }
      return;
    }

    // Default: rhythm_staff (with live fill for sequentialPair)
    final count = elements.length;
    final cellW = size.width / count;
    final cy = size.height / 2;
    canvas.drawLine(
      Offset(18, cy),
      Offset(size.width - 18, cy),
      Paint()
        ..color = palette.accentSecondary.withValues(alpha: 0.40)
        ..strokeWidth = 1.2,
    );
    // Measure barline in the middle
    canvas.drawLine(
      Offset(size.width / 2, cy - 26),
      Offset(size.width / 2, cy + 26),
      Paint()
        ..color = palette.accentSecondary.withValues(alpha: 0.65)
        ..strokeWidth = 1.6,
    );
    var slotCursor = 0;
    for (var i = 0; i < count; i++) {
      final cx = cellW * (i + 0.5);
      final tok = '${elements[i]}';
      if (tok == '?') {
        final selectedOpt = slotCursor < selectedOptionIds.length
            ? _optionById(selectedOptionIds[slotCursor])
            : null;
        slotCursor++;
        final rect = Rect.fromCenter(
          center: Offset(cx, cy),
          width: math.min(cellW * 0.78, 66.0),
          height: 44,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(8)),
          Paint()
            ..color = selectedOpt != null
                ? palette.accentSecondary.withValues(alpha: 0.16)
                : palette.bgCanvas,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(8)),
          Paint()
            ..color = selectedOpt != null
                ? palette.accentSecondary
                : palette.accentPrimary.withValues(alpha: 0.7)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
        if (selectedOpt != null &&
            (selectedOpt.shapeToken ?? '').startsWith('rhy_')) {
          _drawRhythmGlyph(
            canvas,
            Offset(cx, cy),
            56,
            36,
            selectedOpt.shapeToken!,
            palette,
          );
        } else {
          _drawCenteredText(
            canvas,
            '?',
            Offset(cx, cy),
            20,
            palette.accentPrimary,
          );
        }
      } else if (tok.startsWith('rhy_')) {
        _drawRhythmGlyph(
          canvas,
          Offset(cx, cy),
          cellW * 0.76,
          44,
          tok,
          palette,
        );
      } else {
        _drawCenteredText(
          canvas,
          tok,
          Offset(cx, cy),
          18,
          palette.inkPrimary,
          mono: true,
        );
      }
    }
  }

  void _paintColorPatternGrid(
    Canvas canvas,
    Size size,
    List elements,
    String layout,
  ) {
    if (layout == 'color_synthesis' && elements.length >= 6) {
      final rowYs = [size.height * 0.28, size.height * 0.72];
      final colXs = [size.width * 0.17, size.width * 0.50, size.width * 0.83];
      final tileW = math.min(size.width * 0.22, 68.0);
      final tileH = math.min(size.height * 0.34, 42.0);

      for (var r = 0; r < 2; r++) {
        final y = rowYs[r];
        _drawCenteredText(
          canvas,
          '+',
          Offset(size.width * 0.335, y),
          18,
          palette.accentSecondary,
        );
        _drawCenteredText(
          canvas,
          '=',
          Offset(size.width * 0.665, y),
          18,
          palette.accentSecondary,
        );
        for (var c = 0; c < 3; c++) {
          final el = elements[r * 3 + c] as Map;
          final rect = Rect.fromCenter(
            center: Offset(colXs[c], y),
            width: tileW,
            height: tileH,
          );
          final pat = '${el['pattern'] ?? 'horizontal'}';
          if (pat == 'slot_missing') {
            canvas.drawRRect(
              RRect.fromRectAndRadius(rect, const Radius.circular(7)),
              Paint()
                ..color = palette.accentPrimary.withValues(alpha: 0.75)
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.6,
            );
            _drawCenteredText(
              canvas,
              '?',
              rect.center,
              20,
              palette.accentPrimary,
            );
            continue;
          }
          final colorTok = '${el['color_token'] ?? 'cobalt'}';
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(7)),
            Paint()
              ..color = _sharedPigmentColor(
                colorTok,
                palette,
              ).withValues(alpha: 0.36),
          );
          _drawClippedEngravingPattern(canvas, rect, pat, palette.inkPrimary);
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(7)),
            Paint()
              ..color = palette.inkPrimary
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.4,
          );
        }
      }
      return;
    }

    if (layout == 'mirror_row' && elements.length >= 4) {
      final cy = size.height / 2;
      final tileW = math.min(58.0, size.width * 0.19);
      final tileH = math.min(54.0, size.height * 0.56);
      final xs = [
        size.width * 0.14,
        size.width * 0.36,
        size.width * 0.64,
        size.width * 0.86,
      ];
      // Vertical gold dashed mirror axis in the exact center
      final axisPaint = Paint()
        ..color = palette.accentSecondary.withValues(alpha: 0.88)
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;
      for (var y = size.height * 0.14; y <= size.height * 0.82; y += 9.0) {
        canvas.drawLine(
          Offset(size.width * 0.50, y),
          Offset(size.width * 0.50, y + 5.0),
          axisPaint,
        );
      }
      for (var i = 0; i < 4; i++) {
        final el = elements[i] as Map;
        final rect = Rect.fromCenter(
          center: Offset(xs[i], cy),
          width: tileW,
          height: tileH,
        );
        final pat = '${el['pattern'] ?? 'horizontal'}';
        if (pat == 'slot_missing') {
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(8)),
            Paint()
              ..color = palette.accentPrimary.withValues(alpha: 0.78)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6,
          );
          _drawCenteredText(
            canvas,
            '?',
            rect.center,
            22,
            palette.accentPrimary,
          );
          continue;
        }
        final colorTok = '${el['color_token'] ?? 'cobalt'}';
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(8)),
          Paint()
            ..color = _sharedPigmentColor(
              colorTok,
              palette,
            ).withValues(alpha: 0.36),
        );
        _drawClippedEngravingPattern(canvas, rect, pat, palette.inkPrimary);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(8)),
          Paint()
            ..color = palette.inkPrimary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
      }
      return;
    }

    final is3x3 = layout == 'grid_3x3' && elements.length >= 9;
    final cols = is3x3 ? 3 : 2;
    final rows = is3x3 ? 3 : 2;
    final cellW = size.width / cols;
    final cellH = size.height / rows;
    final tileW = is3x3
        ? math.min(68.0, cellW * 0.78)
        : math.min(_kCanonicalTileWidth, cellW * 0.76);
    final tileH = is3x3
        ? math.min(36.0, cellH * 0.76)
        : math.min(_kCanonicalTileHeight, cellH * 0.74);

    for (var i = 0; i < math.min(cols * rows, elements.length); i++) {
      final col = i % cols;
      final row = i ~/ cols;
      final center = Offset(cellW * (col + 0.5), cellH * (row + 0.5));
      final rect = Rect.fromCenter(center: center, width: tileW, height: tileH);
      final el = elements[i] as Map;
      final pattern = '${el['pattern'] ?? 'horizontal'}';
      if (pattern == 'slot_missing') {
        final slotBorder = Paint()
          ..color = palette.accentPrimary.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6;
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(8)),
          slotBorder,
        );
        _drawCenteredText(
          canvas,
          '?',
          center,
          is3x3 ? 18 : 24,
          palette.accentPrimary,
        );
        continue;
      }
      final colorToken = '${el['color_token'] ?? 'cobalt'}';

      final fill = Paint()
        ..color = _sharedPigmentColor(
          colorToken,
          palette,
        ).withValues(alpha: 0.34)
        ..style = PaintingStyle.fill;
      final border = Paint()
        ..color = palette.inkPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        fill,
      );
      _drawClippedEngravingPattern(canvas, rect, pattern, palette.inkPrimary);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        border,
      );
    }
  }

  void _paintTypographyGrid(
    Canvas canvas,
    Size size,
    List elements,
    String layout,
  ) {
    if (layout == 'mirror_law' && elements.length >= 4) {
      final law = '${puzzle.canvasSpec['law'] ?? 'mirror_x'}';
      final rowYs = [size.height * 0.28, size.height * 0.73];
      final leftX = size.width * 0.27;
      final midX = size.width * 0.50;
      final rightX = size.width * 0.73;

      final axisPaint = Paint()
        ..color = palette.accentSecondary.withValues(alpha: 0.85)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;

      for (var r = 0; r < 2; r++) {
        final y = rowYs[r];
        final leftEl = elements[r * 2] as Map;
        final rightEl = elements[r * 2 + 1] as Map;
        _drawTransformedGlyph(
          canvas,
          Offset(leftX, y),
          '${leftEl['glyph'] ?? 'R'}',
          '${leftEl['transform'] ?? 'upright'}',
          palette,
          showBaseline: false,
        );

        // Draw transformation operator between left and right
        if (law == 'mirror_x') {
          for (var dy = -16.0; dy <= 12.0; dy += 8.0) {
            canvas.drawLine(
              Offset(midX, y + dy),
              Offset(midX, y + dy + 4.5),
              axisPaint,
            );
          }
        } else if (law == 'mirror_y') {
          for (var dx = -14.0; dx <= 10.0; dx += 7.0) {
            canvas.drawLine(
              Offset(midX + dx, y),
              Offset(midX + dx + 4.0, y),
              axisPaint,
            );
          }
        } else if (law == 'double_mirror') {
          // Crossed X + Y dashed mirror axes for Folio I Double-Axis Reflection
          for (var dy = -15.0; dy <= 11.0; dy += 8.0) {
            canvas.drawLine(
              Offset(midX, y + dy),
              Offset(midX, y + dy + 4.5),
              axisPaint,
            );
          }
          for (var dx = -14.0; dx <= 10.0; dx += 8.0) {
            canvas.drawLine(
              Offset(midX + dx, y),
              Offset(midX + dx + 4.5, y),
              axisPaint,
            );
          }
        } else {
          _drawCurvedRotationArrow(
            canvas,
            Offset(midX, y),
            11.0,
            true,
            palette.accentSecondary,
            strokeWidth: 1.6,
          );
        }

        final rightTf = '${rightEl['transform'] ?? 'slot_missing'}';
        if (rightTf == 'slot_missing') {
          final previewOpt = _optionById(pendingDoubleTapId);
          final slotRect = Rect.fromCenter(
            center: Offset(rightX, y),
            width: 48,
            height: 44,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(slotRect, const Radius.circular(8)),
            Paint()
              ..color = previewOpt != null
                  ? palette.accentSecondary.withValues(alpha: 0.16)
                  : palette.bgCanvas.withValues(alpha: 0.4),
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(slotRect, const Radius.circular(8)),
            Paint()
              ..color = previewOpt != null
                  ? palette.accentSecondary
                  : palette.accentPrimary.withValues(alpha: 0.75)
              ..style = PaintingStyle.stroke
              ..strokeWidth = previewOpt != null ? 1.8 : 1.4,
          );
          if (previewOpt != null) {
            final tok = previewOpt.shapeToken ?? '';
            final g = tok.isNotEmpty
                ? tok.split('_').first
                : '${rightEl['glyph'] ?? 'R'}';
            _drawTransformedGlyph(
              canvas,
              Offset(rightX, y),
              g,
              tok,
              palette,
              showBaseline: false,
            );
          } else {
            _drawCenteredText(
              canvas,
              '?',
              Offset(rightX, y),
              22,
              palette.accentPrimary,
            );
          }
        } else {
          _drawTransformedGlyph(
            canvas,
            Offset(rightX, y),
            '${rightEl['glyph'] ?? 'R'}',
            rightTf,
            palette,
            showBaseline: false,
          );
        }
      }
      return;
    }

    // Legacy 2x2 fallback for curated story puzzles
    final cellW = size.width / 2;
    final cellH = size.height / 2;
    final labels = ['A', 'B', 'C', 'D'];
    for (var i = 0; i < math.min(4, elements.length); i++) {
      final col = i % 2;
      final row = i ~/ 2;
      final center = Offset(cellW * (col + 0.5), cellH * (row + 0.5));
      final el = elements[i] as Map;
      _drawTransformedGlyph(
        canvas,
        center,
        '${el['glyph'] ?? 'R'}',
        '${el['transform'] ?? 'upright'}',
        palette,
      );
      _drawCenteredText(
        canvas,
        labels[i],
        Offset(center.dx - 30, center.dy - 18),
        11,
        palette.inkSecondary,
        mono: true,
      );
    }
  }

  void _paintSymbolRow(Canvas canvas, Size size, List elements) {
    final count = elements.length;
    final cellW = size.width / count;
    final cy = size.height / 2;
    final radius = math.min(
      _kCanonicalShapeRadius,
      math.min(cellW * 0.34, size.height * 0.34),
    );

    final rayPaint = Paint()
      ..color = palette.accentSecondary
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    final corePaint = Paint()
      ..color = palette.inkPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;

    for (var i = 0; i < count; i++) {
      final cx = cellW * (i + 0.5);
      final el = elements[i] as Map;
      if (el['symbol'] == 'slot_missing') {
        _drawCenteredText(
          canvas,
          '?',
          Offset(cx, cy),
          24,
          palette.accentPrimary,
        );
        continue;
      }
      final rays = (el['rays'] as num?)?.toInt() ?? 4;
      canvas.drawCircle(Offset(cx, cy), radius * 0.36, corePaint);
      for (var r = 0; r < rays; r++) {
        final a = (2 * math.pi * r) / rays - math.pi / 2;
        canvas.drawLine(
          Offset(
            cx + radius * 0.45 * math.cos(a),
            cy + radius * 0.45 * math.sin(a),
          ),
          Offset(cx + radius * math.cos(a), cy + radius * math.sin(a)),
          rayPaint,
        );
      }
    }
  }

  /// Renders truly meshed gears AND open/crossed pulley belts with vector arrows.
  void _paintGearGraph(Canvas canvas, Size size, List elements) {
    final count = elements.length;
    if (count == 0) return;
    final rawLinks = (puzzle.canvasSpec['links'] as List?) ?? const [];
    final links = List<String>.generate(
      math.max(0, count - 1),
      (i) => i < rawLinks.length ? '${rawLinks[i]}' : 'mesh',
    );

    final beltCount = links.where((l) => l != 'mesh').length;
    final meshCount = links.length - beltCount;
    const toothLen = 4.5;
    final beltGap = 24.0;
    final maxAllowedW = size.width - 32.0;
    // Total width = 2*r*count + meshCount*(toothLen*1.2) + beltCount*beltGap + 2*toothLen
    final rFromW =
        (maxAllowedW -
            meshCount * (toothLen * 1.2) -
            beltCount * beltGap -
            toothLen * 2) /
        (2 * count);
    final r = math.min(
      24.0,
      math.max(13.0, math.min(rFromW, size.height * 0.28)),
    );

    final centers = <double>[0.0];
    for (var i = 0; i < links.length; i++) {
      final step = links[i] == 'mesh'
          ? (2 * r + toothLen * 1.15)
          : (2 * r + beltGap);
      centers.add(centers.last + step);
    }
    final totalSpan = centers.last;
    final startX = (size.width - totalSpan) / 2;
    final cy = size.height / 2;

    final gearPaint = Paint()
      ..color = palette.inkPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9;
    final beltPaint = Paint()
      ..color = palette.accentSecondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    // 1. Draw pulley belts behind gears
    for (var i = 0; i < links.length; i++) {
      final link = links[i];
      if (link == 'mesh') continue;
      final x1 = startX + centers[i];
      final x2 = startX + centers[i + 1];
      final beltR = r * 0.92;
      if (link == 'belt_open') {
        canvas.drawLine(
          Offset(x1, cy - beltR),
          Offset(x2, cy - beltR),
          beltPaint,
        );
        canvas.drawLine(
          Offset(x1, cy + beltR),
          Offset(x2, cy + beltR),
          beltPaint,
        );
      } else {
        // Crossed figure-8 belt
        canvas.drawLine(
          Offset(x1, cy - beltR),
          Offset(x2, cy + beltR),
          beltPaint,
        );
        canvas.drawLine(
          Offset(x1, cy + beltR),
          Offset(x2, cy - beltR),
          beltPaint,
        );
      }
    }

    // 2. Compute true mechanical rotation sign per gear for tactile Aha! spin
    var driverIdx = 0;
    var driverCw = true;
    for (var i = 0; i < count; i++) {
      final d = '${(elements[i] as Map)['dir'] ?? ''}';
      if (d == 'cw' || d == 'ccw') {
        driverIdx = i;
        driverCw = d == 'cw';
        break;
      }
    }
    final gearCw = List<bool>.filled(count, driverCw);
    for (var i = driverIdx + 1; i < count; i++) {
      gearCw[i] = links[i - 1] == 'belt_open' ? gearCw[i - 1] : !gearCw[i - 1];
    }
    for (var i = driverIdx - 1; i >= 0; i--) {
      gearCw[i] = links[i] == 'belt_open' ? gearCw[i + 1] : !gearCw[i + 1];
    }

    // 3. Draw gears (rotating smoothly in their true mechanical direction on Aha!)
    for (var i = 0; i < count; i++) {
      final cx = startX + centers[i];
      final c = Offset(cx, cy);
      final el = elements[i] as Map;
      final dir = '${el['dir'] ?? 'unknown'}';
      final isTarget = dir == 'target';

      canvas.drawCircle(c, r, Paint()..color = palette.bgCanvas);
      canvas.drawCircle(
        c,
        r,
        isTarget
            ? (Paint()
                ..color = palette.accentPrimary
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2.2)
            : gearPaint,
      );

      final spinAngle = (gearCw[i] ? 1.0 : -1.0) * ahaProgress * math.pi * 0.85;
      final phase = ((i % 2 == 1) ? math.pi / 8 : 0.0) + spinAngle;
      for (var t = 0; t < 8; t++) {
        final a = t * math.pi / 4 + phase;
        canvas.drawLine(
          Offset(cx + r * math.cos(a), cy + r * math.sin(a)),
          Offset(
            cx + (r + toothLen) * math.cos(a),
            cy + (r + toothLen) * math.sin(a),
          ),
          isTarget
              ? (Paint()
                  ..color = palette.accentPrimary
                  ..strokeWidth = 2.0)
              : gearPaint,
        );
      }

      if (dir == 'cw' || dir == 'ccw') {
        _drawCurvedRotationArrow(
          canvas,
          c,
          r * 0.56,
          dir == 'cw',
          palette.accentPrimary,
          strokeWidth: 2.0,
        );
      } else if (isTarget) {
        _drawCenteredText(
          canvas,
          '?',
          c,
          16,
          palette.accentPrimary,
          mono: true,
        );
      } else {
        canvas.drawCircle(
          c,
          3.0,
          Paint()..color = palette.inkSecondary.withValues(alpha: 0.6),
        );
      }
    }
  }

  /// Renders an Archimedean graduated lever scale with fulcrum triangle,
  /// numbered arm ticks (1..4), V-suspension ropes, and individual weight blocks.
  void _paintBalanceScale(Canvas canvas, Size size, List elements) {
    final cx = size.width / 2;
    final beamY = size.height * 0.28;
    final maxHalfBeam = math.min(size.width * 0.42, 132.0);
    final tickStep = maxHalfBeam / 4.0;

    final beamPaint = Paint()
      ..color = palette.inkPrimary
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final tickPaint = Paint()
      ..color = palette.inkSecondary.withValues(alpha: 0.75)
      ..strokeWidth = 1.2;
    final ropePaint = Paint()
      ..color = palette.accentSecondary.withValues(alpha: 0.85)
      ..strokeWidth = 1.3;
    final panPaint = Paint()
      ..color = palette.accentSecondary
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    // 1. Fulcrum triangle under center pivot
    final fulcrum = Path()
      ..moveTo(cx, beamY + 1)
      ..lineTo(cx - 12, beamY + 26)
      ..lineTo(cx + 12, beamY + 26)
      ..close();
    canvas.drawPath(
      fulcrum,
      Paint()..color = palette.accentSecondary.withValues(alpha: 0.22),
    );
    canvas.drawPath(
      fulcrum,
      Paint()
        ..color = palette.inkPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.drawLine(
      Offset(cx - 22, beamY + 26),
      Offset(cx + 22, beamY + 26),
      beamPaint,
    );

    // 2. Horizontal beam + graduated ticks 1..4 (rocks & settles level on Aha!)
    final tiltRad = ahaProgress > 0.0
        ? math.sin(ahaProgress * math.pi * 2.5) * (1.0 - ahaProgress) * 0.08
        : 0.0;
    canvas.save();
    canvas.translate(cx, beamY);
    canvas.rotate(tiltRad);
    canvas.translate(-cx, -beamY);
    canvas.drawLine(
      Offset(cx - maxHalfBeam - 6, beamY),
      Offset(cx + maxHalfBeam + 6, beamY),
      beamPaint,
    );
    for (var t = 1; t <= 4; t++) {
      for (final dir in [-1, 1]) {
        final tx = cx + dir * t * tickStep;
        canvas.drawLine(
          Offset(tx, beamY - 4.5),
          Offset(tx, beamY + 4.5),
          tickPaint,
        );
        _drawCenteredText(
          canvas,
          '$t',
          Offset(tx, beamY - 12),
          10.5,
          palette.inkSecondary,
          mono: true,
        );
      }
    }

    // 3. Extract arms and weight blocks
    List<String> parseBlocks(Map? el) {
      if (el == null) return ['?'];
      if (el['blocks'] is List) {
        return (el['blocks'] as List).map((e) => '$e').toList();
      }
      if (el['count'] != null && el['unit'] != null) {
        final cnt = (el['count'] as num).toInt().clamp(1, 4);
        return List.filled(cnt, '${el['unit']}');
      }
      final w = el['weights'];
      if (w is List) return w.map((e) => '$e').toList();
      if (w is String) {
        return w
            .split('+')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();
      }
      return ['?'];
    }

    final leftEl = elements.isNotEmpty && elements[0] is Map
        ? elements[0] as Map
        : null;
    final rightEl = elements.length > 1 && elements[1] is Map
        ? elements[1] as Map
        : null;
    final leftArm = ((leftEl?['arm'] as num?)?.toInt() ?? 3).clamp(1, 4);
    final rightArm = ((rightEl?['arm'] as num?)?.toInt() ?? 3).clamp(1, 4);
    final leftBlocks = parseBlocks(leftEl);
    final rightBlocks = parseBlocks(rightEl);

    void drawSuspendedPan(double anchorX, List<String> blocks) {
      final panY = size.height * 0.78;
      final panW = math.max(46.0, blocks.length * 26.0 + 12.0);
      // Pivot ring on beam
      canvas.drawCircle(
        Offset(anchorX, beamY),
        3.2,
        Paint()..color = palette.accentSecondary,
      );
      // V suspension ropes
      canvas.drawLine(
        Offset(anchorX, beamY + 3),
        Offset(anchorX - panW * 0.42, panY),
        ropePaint,
      );
      canvas.drawLine(
        Offset(anchorX, beamY + 3),
        Offset(anchorX + panW * 0.42, panY),
        ropePaint,
      );
      // Curved brass pan
      canvas.drawArc(
        Rect.fromCenter(center: Offset(anchorX, panY), width: panW, height: 18),
        0,
        math.pi,
        false,
        panPaint,
      );
      // Individual weight blocks sitting cleanly on pan
      final blockW = 24.0;
      final blockH = 22.0;
      final gap = 4.0;
      final totalW = blocks.length * blockW + (blocks.length - 1) * gap;
      final startX = anchorX - totalW / 2;
      for (var i = 0; i < blocks.length; i++) {
        final label = blocks[i];
        final isUnknown = label == '?';
        final rect = Rect.fromLTWH(
          startX + i * (blockW + gap),
          panY - blockH - 1,
          blockW,
          blockH,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(4)),
          Paint()
            ..color = isUnknown
                ? palette.accentPrimary.withValues(alpha: 0.14)
                : palette.bgCanvas,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(4)),
          Paint()
            ..color = isUnknown ? palette.accentPrimary : palette.inkPrimary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
        _drawCenteredText(
          canvas,
          label,
          rect.center,
          label.length > 2 ? 10.5 : 12.5,
          isUnknown ? palette.accentPrimary : palette.inkPrimary,
          mono: true,
        );
      }
    }

    drawSuspendedPan(cx - leftArm * tickStep, leftBlocks);
    drawSuspendedPan(cx + rightArm * tickStep, rightBlocks);
    canvas.restore();
  }

  void _drawCenteredText(
    Canvas canvas,
    String text,
    Offset center,
    double fontSize,
    Color color, {
    bool mono = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: mono ? FontWeight.w700 : FontWeight.w600,
          fontFamily: 'CormorantGaramond',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant PrimitiveCanvasPainter oldDelegate) {
    return oldDelegate.puzzle.id != puzzle.id ||
        oldDelegate.palette != palette ||
        oldDelegate.ahaProgress != ahaProgress ||
        oldDelegate.pendingDoubleTapId != pendingDoubleTapId ||
        oldDelegate.selectedOptionIds.length != selectedOptionIds.length ||
        (selectedOptionIds.isNotEmpty &&
            oldDelegate.selectedOptionIds.isNotEmpty &&
            oldDelegate.selectedOptionIds.first != selectedOptionIds.first);
  }
}

/// Renders an option tile's visual glyph directly inside a 2x2 card
/// so answers are deduced visually rather than spoiled by descriptive text.
class OptionTilePainter extends CustomPainter {
  final PuzzleItem puzzle;
  final PuzzleOption option;
  final DvsPalette palette;
  final String localeCode;

  const OptionTilePainter({
    required this.puzzle,
    required this.option,
    required this.palette,
    required this.localeCode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final token = option.shapeToken ?? '';

    switch (puzzle.primitive) {
      case VisualPrimitive.geometry:
        final parts = token.split('_');
        final deg = double.tryParse(parts.isNotEmpty ? parts.last : '0') ?? 0.0;
        final shapeName = parts.isNotEmpty ? parts.first : 'hexagon';
        final r = math.min(
          _kCanonicalShapeRadius,
          math.min(size.width, size.height) * 0.34,
        );
        _drawGeometricForm(
          canvas,
          Offset(cx, cy),
          r,
          shapeName,
          Paint()
            ..color = palette.inkPrimary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
        final rad = (deg - 90) * math.pi / 180.0;
        canvas.drawCircle(
          Offset(cx + r * 0.70 * math.cos(rad), cy + r * 0.70 * math.sin(rad)),
          5.0,
          Paint()..color = palette.accentSecondary,
        );
        break;

      case VisualPrimitive.color:
        final tileW = math.min(_kCanonicalTileWidth, size.width * 0.80);
        final tileH = math.min(_kCanonicalTileHeight, size.height * 0.72);
        final rect = Rect.fromCenter(
          center: Offset(cx, cy),
          width: tileW,
          height: tileH,
        );
        final color = _sharedPigmentColor(option.colorToken ?? '', palette);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(8)),
          Paint()..color = color.withValues(alpha: 0.34),
        );
        _drawClippedEngravingPattern(canvas, rect, token, palette.inkPrimary);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(8)),
          Paint()
            ..color = palette.inkPrimary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
        break;

      case VisualPrimitive.typography:
        final glyph = token.isNotEmpty ? token.split('_').first : 'R';
        final isMirrorLaw =
            '${puzzle.canvasSpec['layout'] ?? ''}' == 'mirror_law';
        _drawTransformedGlyph(
          canvas,
          Offset(cx, cy),
          glyph,
          token,
          palette,
          showBaseline: !isMirrorLaw,
        );
        break;

      case VisualPrimitive.symbols:
        final rays = int.tryParse(token.split('_').last) ?? 4;
        final r = math.min(
          _kCanonicalShapeRadius,
          math.min(size.width, size.height) * 0.34,
        );
        canvas.drawCircle(
          Offset(cx, cy),
          r * 0.36,
          Paint()
            ..color = palette.inkPrimary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8,
        );
        final rayPaint = Paint()
          ..color = palette.accentSecondary
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < rays; i++) {
          final a = (2 * math.pi * i) / rays - math.pi / 2;
          canvas.drawLine(
            Offset(cx + r * 0.45 * math.cos(a), cy + r * 0.45 * math.sin(a)),
            Offset(cx + r * math.cos(a), cy + r * math.sin(a)),
            rayPaint,
          );
        }
        break;

      case VisualPrimitive.graphs:
        _drawGearOptionGlyph(
          canvas,
          Offset(cx, cy),
          math.min(size.width, size.height),
          token,
          palette,
        );
        break;

      case VisualPrimitive.rhythm:
        if (token.startsWith('rhy_')) {
          _drawRhythmGlyph(
            canvas,
            Offset(cx, cy),
            size.width * 0.78,
            size.height * 0.78,
            token,
            palette,
          );
        } else {
          _paintText(
            canvas,
            option.label.resolve(localeCode),
            Offset(cx, cy),
            16,
            palette.inkPrimary,
            false,
          );
        }
        break;

      case VisualPrimitive.scales:
        // Draw crisp Renaissance weight block inside the option tile
        final rect = Rect.fromCenter(
          center: Offset(cx, cy),
          width: 48,
          height: 40,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(6)),
          Paint()..color = palette.accentSecondary.withValues(alpha: 0.14),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(6)),
          Paint()
            ..color = palette.inkPrimary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
        _paintText(
          canvas,
          option.label.resolve(localeCode),
          Offset(cx, cy),
          17,
          palette.inkPrimary,
          true,
        );
        break;

      case VisualPrimitive.letters:
      case VisualPrimitive.numbers:
        _paintText(
          canvas,
          option.label.resolve(localeCode),
          Offset(cx, cy),
          18,
          palette.inkPrimary,
          true,
        );
        break;
    }
  }

  void _paintText(
    Canvas canvas,
    String text,
    Offset center,
    double size,
    Color color,
    bool mono,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: mono ? FontWeight.w700 : FontWeight.w600,
          fontFamily: 'CormorantGaramond',
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 140);
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant OptionTilePainter oldDelegate) {
    return oldDelegate.option.optionId != option.optionId ||
        oldDelegate.puzzle.id != puzzle.id ||
        oldDelegate.palette != palette;
  }
}
