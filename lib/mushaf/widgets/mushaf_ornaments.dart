import 'dart:math' as math;

import 'package:flutter/material.dart';

class MushafPalette {
  final Color background;
  final Color paper;
  final Color text;
  final Color frame;
  final Color gold;
  final Color tint;
  final Color highlight;
  final Color label;

  const MushafPalette({
    required this.background,
    required this.paper,
    required this.text,
    required this.frame,
    required this.gold,
    required this.tint,
    required this.highlight,
    required this.label,
  });

  static const light = MushafPalette(
    background: Color(0xFFF3EEE2),
    paper: Color(0xFFFDF9EF),
    text: Color(0xFF000000),
    frame: Color(0xFF1F4F4A),
    gold: Color(0xFFB89B5E),
    tint: Color(0x0F1F4F4A),
    highlight: Color(0x339CD6A0),
    label: Color(0xFF1F4F4A),
  );

  static const dark = MushafPalette(
    background: Color(0xFF101213),
    paper: Color(0xFF1A1C1D),
    text: Color(0xFFECE6D6),
    frame: Color(0xFF5E8F87),
    gold: Color(0xFF9C844F),
    tint: Color(0x145E8F87),
    highlight: Color(0x405E8F87),
    label: Color(0xFFB9CFC8),
  );

  static MushafPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

String toArabicDigits(int value) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.toString().split('').map((d) => digits[int.parse(d)]).join();
}

Path _star(Offset c, double r) {
  final path = Path();
  for (var i = 0; i < 16; i++) {
    final radius = i.isEven ? r : r * 0.55;
    final a = -math.pi / 2 + i * math.pi / 8;
    final p = c + Offset(math.cos(a) * radius, math.sin(a) * radius);
    i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
  }
  return path..close();
}

/// The thin double border around the 15 lines, with small corner stars.
class PageFramePainter extends CustomPainter {
  final MushafPalette palette;

  const PageFramePainter(this.palette);

  @override
  void paint(Canvas canvas, Size size) {
    final outer = Offset.zero & size;
    final frame = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = palette.frame;
    final gold = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = palette.gold;

    canvas.drawRRect(RRect.fromRectAndRadius(outer.deflate(0.8), const Radius.circular(6)), frame);
    canvas.drawRRect(RRect.fromRectAndRadius(outer.deflate(4.5), const Radius.circular(4)), gold);

    final fill = Paint()..color = palette.gold;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = palette.frame;
    for (final c in [
      outer.topLeft + const Offset(4.5, 4.5),
      outer.topRight + const Offset(-4.5, 4.5),
      outer.bottomLeft + const Offset(4.5, -4.5),
      outer.bottomRight + const Offset(-4.5, -4.5),
    ]) {
      canvas.drawCircle(c, 5.5, Paint()..color = palette.paper);
      canvas.drawPath(_star(c, 5), fill);
      canvas.drawCircle(c, 5.5, ring);
    }
  }

  @override
  bool shouldRepaint(PageFramePainter old) => old.palette != palette;
}

/// Ornamental frame around the centred text of pages 1 and 2.
class OpeningFramePainter extends CustomPainter {
  final MushafPalette palette;

  const OpeningFramePainter(this.palette);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final frame = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = palette.frame;
    final gold = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = palette.gold;
    final r = Radius.circular(size.width * 0.12);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, r), Paint()..color = palette.tint);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, r), frame);
    canvas.drawRRect(RRect.fromRectAndRadius(rect.deflate(5), r), gold);
    final fill = Paint()..color = palette.gold;
    for (final c in [rect.topCenter, rect.bottomCenter, rect.centerLeft, rect.centerRight]) {
      canvas.drawCircle(c, 7, Paint()..color = palette.paper);
      canvas.drawPath(_star(c, 6.5), fill);
    }
  }

  @override
  bool shouldRepaint(OpeningFramePainter old) => old.palette != palette;
}

/// Cartouche with pointed ends that holds a surah title.
class SurahTitlePainter extends CustomPainter {
  final MushafPalette palette;

  const SurahTitlePainter(this.palette);

  Path _cartouche(Rect r) {
    final tip = r.height / 2;
    return Path()
      ..moveTo(r.left, r.center.dy)
      ..lineTo(r.left + tip, r.top)
      ..lineTo(r.right - tip, r.top)
      ..lineTo(r.right, r.center.dy)
      ..lineTo(r.right - tip, r.bottom)
      ..lineTo(r.left + tip, r.bottom)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(1);
    final outer = _cartouche(rect);
    canvas.drawPath(outer, Paint()..color = palette.tint);
    canvas.drawPath(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = palette.frame,
    );
    canvas.drawPath(
      _cartouche(rect.deflate(3.5)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..color = palette.gold,
    );

    final medallion = rect.height * 0.3;
    final fill = Paint()..color = palette.gold;
    for (final dx in [rect.left + rect.height * 1.1, rect.right - rect.height * 1.1]) {
      canvas.drawPath(_star(Offset(dx, rect.center.dy), medallion), fill);
    }
  }

  @override
  bool shouldRepaint(SurahTitlePainter old) => old.palette != palette;
}

/// Small medallion under the frame that carries the page number.
class PageNumberPainter extends CustomPainter {
  final MushafPalette palette;

  const PageNumberPainter(this.palette);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.height / 2 - 1;
    final path = Path()
      ..moveTo(c.dx - size.width / 2 + 1, c.dy)
      ..lineTo(c.dx - size.width / 2 + r, c.dy - r)
      ..lineTo(c.dx + size.width / 2 - r, c.dy - r)
      ..lineTo(c.dx + size.width / 2 - 1, c.dy)
      ..lineTo(c.dx + size.width / 2 - r, c.dy + r)
      ..lineTo(c.dx - size.width / 2 + r, c.dy + r)
      ..close();
    canvas.drawPath(path, Paint()..color = palette.paper);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = palette.gold,
    );
  }

  @override
  bool shouldRepaint(PageNumberPainter old) => old.palette != palette;
}
