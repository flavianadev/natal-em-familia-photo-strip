import 'package:material_ui/material_ui.dart';

import '../domain/strip_layout.dart';
import '../domain/strip_style.dart';

/// Small monochrome motifs sized in millimetres for thermal paper.
class StripSideMotifs extends CustomPainter {
  const StripSideMotifs(
    this.style, {
    this.layout = const StripLayout(header: 13, footer: 9),
  });

  final StripStyle style;
  final StripLayout layout;

  static const _sets = {
    StripStyle.holly: ['leaf', 'star', 'bell'],
    StripStyle.forest: ['tree', 'snow', 'tree'],
    StripStyle.sky: ['star', 'moon', 'snow'],
  };

  void paintOn(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / layout.paperWidth, size.height / layout.length);
    final motifs = _sets[style]!;
    for (var i = 0; i < 3; i++) {
      final y =
          layout.end +
          layout.header +
          layout.photoSize / 2 +
          i * (layout.photoSize + layout.gap);
      for (var side = 0; side < 2; side++) {
        final x = side == 0
            ? layout.side / 2
            : layout.paperWidth - layout.side / 2;
        canvas.save();
        canvas.translate(x - 1.65, y - 1.65);
        canvas.scale(3.3 / 20);
        _draw(canvas, motifs[(i + side) % motifs.length]);
        canvas.restore();
      }
    }
    canvas.restore();
  }

  void _draw(Canvas canvas, String motif) {
    final ink = Paint()
      ..color = const Color(0xff171717)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void line(List<Offset> points, {bool close = false}) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      if (close) path.close();
      canvas.drawPath(path, ink);
    }

    const p = Offset.new;
    switch (motif) {
      case 'star':
        line([
          p(10, 1),
          p(12, 7),
          p(19, 10),
          p(12, 12),
          p(10, 19),
          p(8, 12),
          p(1, 10),
          p(8, 7),
        ], close: true);
      case 'tree':
        line([
          p(10, 1),
          p(4, 8),
          p(7, 8),
          p(2, 15),
          p(18, 15),
          p(13, 8),
          p(16, 8),
        ], close: true);
        line([p(10, 15), p(10, 19)]);
      case 'snow':
        line([p(10, 1), p(10, 19)]);
        line([p(2, 5), p(18, 15)]);
        line([p(2, 15), p(18, 5)]);
        line([p(7, 3), p(10, 6), p(13, 3)]);
        line([p(7, 17), p(10, 14), p(13, 17)]);
      case 'bell':
        final path = Path()
          ..moveTo(3, 15)
          ..quadraticBezierTo(6, 12, 6, 8)
          ..quadraticBezierTo(6, 3, 10, 3)
          ..quadraticBezierTo(14, 3, 14, 8)
          ..quadraticBezierTo(14, 12, 17, 15)
          ..close();
        canvas.drawPath(path, ink);
        line([p(8, 18), p(12, 18)]);
      case 'leaf':
        line([
          p(3, 17),
          p(5, 9),
          p(9, 10),
          p(10, 4),
          p(14, 6),
          p(18, 2),
          p(16, 10),
          p(18, 12),
          p(10, 15),
          p(3, 17),
        ], close: true);
        line([p(3, 17), p(13, 9)]);
      case 'moon':
        final path = Path()
          ..moveTo(12, 2)
          ..cubicTo(1, 4, 0, 17, 12, 18)
          ..quadraticBezierTo(16, 18, 18, 14)
          ..cubicTo(8, 17, 5, 7, 12, 2)
          ..close();
        canvas.drawPath(path, ink);
    }
  }

  @override
  void paint(Canvas canvas, Size size) => paintOn(canvas, size);

  @override
  bool shouldRepaint(covariant StripSideMotifs oldDelegate) =>
      oldDelegate.style != style || oldDelegate.layout != layout;
}
