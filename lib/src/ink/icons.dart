/// Ink icon style: 24-unit grid, 2-unit stroke, round caps and joins, whole
/// pixel coordinates, `currentColor`, no fills. Drawn here as paths so there
/// are no icon fonts or image assets.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

enum InkGlyph {
  check,
  close,
  prev,
  next,
  pen,
  gear,
  undo,
  stats,
  up,
  down,
  plus,
  minus,
  grip,
}

Path _path(InkGlyph g) {
  final p = Path();
  switch (g) {
    case InkGlyph.check:
      p
        ..moveTo(4, 12)
        ..lineTo(9, 17)
        ..lineTo(20, 6);
    case InkGlyph.close:
      p
        ..moveTo(6, 6)
        ..lineTo(18, 18)
        ..moveTo(18, 6)
        ..lineTo(6, 18);
    case InkGlyph.prev:
      p
        ..moveTo(15, 5)
        ..lineTo(8, 12)
        ..lineTo(15, 19);
    case InkGlyph.next:
      p
        ..moveTo(9, 5)
        ..lineTo(16, 12)
        ..lineTo(9, 19);
    case InkGlyph.pen:
      p
        ..moveTo(4, 20)
        ..lineTo(5, 15)
        ..lineTo(16, 4)
        ..lineTo(20, 8)
        ..lineTo(9, 19)
        ..close();
    case InkGlyph.gear:
      p
        ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 2.5))
        ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 6));
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        p
          ..moveTo(12 + 6 * math.cos(a), 12 + 6 * math.sin(a))
          ..lineTo(12 + 9.5 * math.cos(a), 12 + 9.5 * math.sin(a));
      }
    case InkGlyph.undo:
      p
        ..moveTo(8, 4)
        ..lineTo(4, 9)
        ..lineTo(8, 14)
        ..moveTo(4, 9)
        ..lineTo(14, 9)
        ..cubicTo(18, 9, 20, 11, 20, 14)
        ..cubicTo(20, 17, 18, 19, 14, 19)
        ..lineTo(9, 19);
    case InkGlyph.stats:
      p
        ..moveTo(5, 20)
        ..lineTo(5, 12)
        ..moveTo(12, 20)
        ..lineTo(12, 5)
        ..moveTo(19, 20)
        ..lineTo(19, 14);
    case InkGlyph.up:
      p
        ..moveTo(5, 15)
        ..lineTo(12, 8)
        ..lineTo(19, 15);
    case InkGlyph.down:
      p
        ..moveTo(5, 9)
        ..lineTo(12, 16)
        ..lineTo(19, 9);
    case InkGlyph.plus:
      p
        ..moveTo(12, 5)
        ..lineTo(12, 19)
        ..moveTo(5, 12)
        ..lineTo(19, 12);
    case InkGlyph.minus:
      p
        ..moveTo(5, 12)
        ..lineTo(19, 12);
    case InkGlyph.grip:
      // Three bars: the usual "drag me" handle.
      p
        ..moveTo(5, 7)
        ..lineTo(19, 7)
        ..moveTo(5, 12)
        ..lineTo(19, 12)
        ..moveTo(5, 17)
        ..lineTo(19, 17);
  }
  return p;
}

class InkIcon extends StatelessWidget {
  const InkIcon(this.glyph, {super.key, required this.color, this.size = 24});
  final InkGlyph glyph;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _GlyphPainter(glyph, color),
    ),
  );
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.glyph, this.color);
  final InkGlyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    canvas.drawPath(
      _path(glyph)
          .transform((Matrix4.identity()..scaleByDouble(s, s, 1, 1)).storage),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * s
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph || old.color != color;
}
