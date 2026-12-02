import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../engine/sense_engine.dart';

/// Pure vector CustomPainter rendering all 9 Visual Primitives with
/// non-color-only hatching/shapes and zero heavy assets.
class PrimitiveCanvasPainter extends CustomPainter {
  final PuzzleItem puzzle;
  final DvsPalette palette;

  const PrimitiveCanvasPainter({required this.puzzle, required this.palette});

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

    final elements = (puzzle.canvasSpec['elements'] as List?) ?? const [];
    if (elements.isEmpty) return;

    switch (puzzle.primitive) {
      case VisualPrimitive.geometry:
        _paintGeometryRow(canvas, size, elements);
        break;
      case VisualPrimitive.letters:
      case VisualPrimitive.numbers:
      case VisualPrimitive.rhythm:
        _paintSequenceTiles(canvas, size, elements);
        break;
      case VisualPrimitive.color:
        _paintColorPatternGrid(canvas, size, elements);
        break;
      case VisualPrimitive.typography:
        _paintTypographyGrid(canvas, size, elements);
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

  void _paintGeometryRow(Canvas canvas, Size size, List elements) {
    final count = elements.length;
    final cellW = size.width / count;
    final cy = size.height / 2;
    final radius = math.min(cellW * 0.32, size.height * 0.34);

    final stroke = Paint()
      ..color = palette.inkPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    final gold = Paint()
      ..color = palette.accentSecondary
      ..style = PaintingStyle.fill;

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
      final sides = _sidesFromShape(el is Map ? '${el['shape']}' : 'hexagon');
      final deg =
          (el is Map ? (el['notch_deg'] as num?)?.toDouble() : 0.0) ?? 0.0;
      _drawPolygon(canvas, Offset(cx, cy), radius, sides, stroke);
      final rad = (deg - 90) * math.pi / 180.0;
      final notch = Offset(
        cx + radius * 0.72 * math.cos(rad),
        cy + radius * 0.72 * math.sin(rad),
      );
      canvas.drawCircle(notch, 5.5, gold);
    }
  }

  void _paintSequenceTiles(Canvas canvas, Size size, List elements) {
    final count = elements.length;
    final cellW = size.width / count;
    final cy = size.height / 2;
    final boxSize = math.min(cellW * 0.76, size.height * 0.62);

    final boxPaint = Paint()
      ..color = palette.bgCanvas
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = palette.accentSecondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    for (var i = 0; i < count; i++) {
      final cx = cellW * (i + 0.5);
      final rect = Rect.fromCenter(
        center: Offset(cx, cy),
        width: boxSize,
        height: boxSize * 0.78,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        boxPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        borderPaint,
      );
      final label = '${elements[i]}';
      _drawCenteredText(
        canvas,
        label,
        Offset(cx, cy),
        label.length > 2 ? 15 : 20,
        label == '?' ? palette.accentPrimary : palette.inkPrimary,
        mono: true,
      );
    }
  }

  void _paintColorPatternGrid(Canvas canvas, Size size, List elements) {
    final cols = 2;
    final cellW = size.width / cols;
    final cellH = size.height / 2;
    final tileW = cellW * 0.65;
    final tileH = cellH * 0.68;

    for (var i = 0; i < math.min(4, elements.length); i++) {
      final col = i % 2;
      final row = i ~/ 2;
      final center = Offset(cellW * (col + 0.5), cellH * (row + 0.5));
      final rect = Rect.fromCenter(center: center, width: tileW, height: tileH);
      final el = elements[i] as Map;
      final colorToken = '${el['color_token'] ?? 'cobalt'}';
      final pattern = '${el['pattern'] ?? 'horizontal'}';

      final fill = Paint()
        ..color = _pigmentColor(colorToken).withValues(alpha: 0.28)
        ..style = PaintingStyle.fill;
      final border = Paint()
        ..color = palette.inkPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        fill,
      );
      _drawHatching(canvas, rect, pattern, palette.inkPrimary);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        border,
      );
    }
  }

  void _paintTypographyGrid(Canvas canvas, Size size, List elements) {
    final cellW = size.width / 2;
    final cellH = size.height / 2;
    final labels = ['A', 'B', 'C', 'D'];

    for (var i = 0; i < math.min(4, elements.length); i++) {
      final col = i % 2;
      final row = i ~/ 2;
      final center = Offset(cellW * (col + 0.5), cellH * (row + 0.5));
      final el = elements[i] as Map;
      final glyph = '${el['glyph'] ?? 'R'}';
      final tf = '${el['transform'] ?? 'upright'}';

      // Baseline guide
      canvas.drawLine(
        Offset(center.dx - 26, center.dy + 14),
        Offset(center.dx + 26, center.dy + 14),
        Paint()
          ..color = palette.accentSecondary.withValues(alpha: 0.6)
          ..strokeWidth = 1.1,
      );

      canvas.save();
      canvas.translate(center.dx, center.dy);
      if (tf.contains('mirror_x')) {
        canvas.scale(-1, 1);
      } else if (tf.contains('mirror_y')) {
        canvas.scale(1, -1);
      } else if (tf.contains('baseline_drop')) {
        canvas.translate(0, 9);
      }
      _drawCenteredText(canvas, glyph, Offset.zero, 28, palette.inkPrimary);
      canvas.restore();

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
    final radius = math.min(cellW * 0.30, size.height * 0.32);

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

  void _paintGearGraph(Canvas canvas, Size size, List elements) {
    final count = elements.length;
    final cellW = size.width / count;
    final cy = size.height / 2;
    final r = math.min(cellW * 0.34, size.height * 0.30);

    final gearPaint = Paint()
      ..color = palette.inkPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    for (var i = 0; i < count; i++) {
      final cx = cellW * (i + 0.5);
      canvas.drawCircle(Offset(cx, cy), r, gearPaint);
      for (var t = 0; t < 8; t++) {
        final a = t * math.pi / 4;
        canvas.drawLine(
          Offset(cx + r * math.cos(a), cy + r * math.sin(a)),
          Offset(cx + (r + 5) * math.cos(a), cy + (r + 5) * math.sin(a)),
          gearPaint,
        );
      }
      final el = elements[i] as Map;
      final label = el['dir'] == 'cw'
          ? 'CW'
          : (el['dir'] == 'ccw'
                ? 'CCW'
                : (el['dir'] == 'target' ? '?' : '${i + 1}'));
      _drawCenteredText(
        canvas,
        label,
        Offset(cx, cy),
        12,
        palette.accentPrimary,
        mono: true,
      );
    }
  }

  void _paintBalanceScale(Canvas canvas, Size size, List elements) {
    final cx = size.width / 2;
    final cy = size.height * 0.46;
    final beamPaint = Paint()
      ..color = palette.inkPrimary
      ..strokeWidth = 2.2;
    final goldPaint = Paint()
      ..color = palette.accentSecondary
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    // Fulcrum & beam
    canvas.drawLine(Offset(cx, cy - 24), Offset(cx, cy + 36), beamPaint);
    canvas.drawLine(
      Offset(cx - 95, cy - 16),
      Offset(cx + 95, cy - 16),
      beamPaint,
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx - 85, cy + 8), width: 64, height: 28),
      0,
      math.pi,
      false,
      goldPaint,
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx + 85, cy + 8), width: 64, height: 28),
      0,
      math.pi,
      false,
      goldPaint,
    );

    final leftText = elements.isNotEmpty && elements[0] is Map
        ? '${(elements[0] as Map)['weights'] ?? '${(elements[0] as Map)['count']}x${(elements[0] as Map)['unit']}'}'
        : 'L';
    final rightText = elements.length > 1 && elements[1] is Map
        ? '${(elements[1] as Map)['weights'] ?? '?'}'
        : 'R';
    _drawCenteredText(
      canvas,
      leftText,
      Offset(cx - 85, cy - 4),
      12,
      palette.inkPrimary,
      mono: true,
    );
    _drawCenteredText(
      canvas,
      rightText,
      Offset(cx + 85, cy - 4),
      12,
      palette.accentPrimary,
      mono: true,
    );
  }

  Color _pigmentColor(String token) {
    if (palette.brightness == Brightness.light &&
        palette.accentPrimary == const Color(0xFF000000)) {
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
      default:
        return palette.accentPrimary;
    }
  }

  void _drawHatching(Canvas canvas, Rect rect, String pattern, Color color) {
    final p = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..strokeWidth = 1.2;
    if (pattern == 'horizontal' || pattern == 'crosshatch') {
      for (var y = rect.top + 8; y < rect.bottom - 4; y += 8) {
        canvas.drawLine(Offset(rect.left + 6, y), Offset(rect.right - 6, y), p);
      }
    }
    if (pattern == 'diagonal' || pattern == 'crosshatch') {
      for (var x = rect.left + 8; x < rect.right - 4; x += 10) {
        canvas.drawLine(
          Offset(x, rect.top + 6),
          Offset(x - 12, rect.bottom - 6),
          p,
        );
      }
    }
    if (pattern == 'dotted') {
      for (var x = rect.left + 10; x < rect.right - 6; x += 10) {
        for (var y = rect.top + 10; y < rect.bottom - 6; y += 10) {
          canvas.drawCircle(Offset(x, y), 1.4, p);
        }
      }
    }
  }

  void _drawPolygon(
    Canvas canvas,
    Offset center,
    double r,
    int sides,
    Paint paint,
  ) {
    final path = Path();
    for (var i = 0; i < sides; i++) {
      final a = (2 * math.pi * i) / sides - math.pi / 2;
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

  int _sidesFromShape(String shape) {
    switch (shape) {
      case 'triangle':
        return 3;
      case 'square':
      case 'diamond':
        return 4;
      case 'pentagon':
        return 5;
      case 'octagon':
        return 8;
      default:
        return 6;
    }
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
          fontWeight: FontWeight.w600,
          fontFamily: mono ? 'JetBrainsMono' : 'CormorantGaramond',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant PrimitiveCanvasPainter oldDelegate) {
    return oldDelegate.puzzle.id != puzzle.id || oldDelegate.palette != palette;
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
        final sides = shapeName == 'triangle'
            ? 3
            : (shapeName == 'square' || shapeName == 'diamond'
                  ? 4
                  : (shapeName == 'pentagon'
                        ? 5
                        : (shapeName == 'octagon' ? 8 : 6)));
        final r = math.min(size.width, size.height) * 0.34;
        final path = Path();
        for (var i = 0; i < sides; i++) {
          final a = (2 * math.pi * i) / sides - math.pi / 2;
          final pt = Offset(cx + r * math.cos(a), cy + r * math.sin(a));
          if (i == 0) {
            path.moveTo(pt.dx, pt.dy);
          } else {
            path.lineTo(pt.dx, pt.dy);
          }
        }
        path.close();
        canvas.drawPath(
          path,
          Paint()
            ..color = palette.inkPrimary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
        final rad = (deg - 90) * math.pi / 180.0;
        canvas.drawCircle(
          Offset(cx + r * 0.68 * math.cos(rad), cy + r * 0.68 * math.sin(rad)),
          5.0,
          Paint()..color = palette.accentSecondary,
        );
        break;

      case VisualPrimitive.color:
        final rect = Rect.fromCenter(
          center: Offset(cx, cy),
          width: size.width * 0.68,
          height: size.height * 0.66,
        );
        final color = _colorFromToken(option.colorToken ?? '');
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(8)),
          Paint()..color = color.withValues(alpha: 0.30),
        );
        _drawPattern(canvas, rect, token, palette.inkPrimary);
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
        canvas.drawLine(
          Offset(cx - 24, cy + 12),
          Offset(cx + 24, cy + 12),
          Paint()
            ..color = palette.accentSecondary.withValues(alpha: 0.6)
            ..strokeWidth = 1.1,
        );
        canvas.save();
        canvas.translate(cx, cy);
        if (token.contains('mirror_x')) {
          canvas.scale(-1, 1);
        } else if (token.contains('mirror_y')) {
          canvas.scale(1, -1);
        } else if (token.contains('baseline_drop')) {
          canvas.translate(0, 8);
        }
        _paintText(canvas, glyph, Offset.zero, 26, palette.inkPrimary, false);
        canvas.restore();
        break;

      case VisualPrimitive.symbols:
        final rays = int.tryParse(token.split('_').last) ?? 4;
        final r = math.min(size.width, size.height) * 0.34;
        canvas.drawCircle(
          Offset(cx, cy),
          r * 0.35,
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
            Offset(cx + r * 0.44 * math.cos(a), cy + r * 0.44 * math.sin(a)),
            Offset(cx + r * math.cos(a), cy + r * math.sin(a)),
            rayPaint,
          );
        }
        break;

      case VisualPrimitive.graphs:
      case VisualPrimitive.scales:
      case VisualPrimitive.letters:
      case VisualPrimitive.numbers:
      case VisualPrimitive.rhythm:
        _paintText(
          canvas,
          option.label.resolve(localeCode),
          Offset(cx, cy),
          16,
          palette.inkPrimary,
          puzzle.primitive == VisualPrimitive.numbers ||
              puzzle.primitive == VisualPrimitive.letters,
        );
        break;
    }
  }

  Color _colorFromToken(String token) {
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
      default:
        return palette.accentPrimary;
    }
  }

  void _drawPattern(Canvas canvas, Rect rect, String pattern, Color color) {
    final p = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..strokeWidth = 1.2;
    if (pattern == 'horizontal' || pattern == 'crosshatch') {
      for (var y = rect.top + 8; y < rect.bottom - 4; y += 8) {
        canvas.drawLine(Offset(rect.left + 6, y), Offset(rect.right - 6, y), p);
      }
    }
    if (pattern == 'diagonal' || pattern == 'crosshatch') {
      for (var x = rect.left + 8; x < rect.right - 4; x += 10) {
        canvas.drawLine(
          Offset(x, rect.top + 6),
          Offset(x - 10, rect.bottom - 6),
          p,
        );
      }
    }
    if (pattern == 'dotted') {
      for (var x = rect.left + 10; x < rect.right - 6; x += 10) {
        for (var y = rect.top + 10; y < rect.bottom - 6; y += 10) {
          canvas.drawCircle(Offset(x, y), 1.4, p);
        }
      }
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
          fontWeight: FontWeight.w600,
          fontFamily: mono ? 'JetBrainsMono' : 'CormorantGaramond',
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
