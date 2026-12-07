import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Shared colors for the Hand-drawn Sketchbook identity.
class SketchPalette {
  SketchPalette._();

  static const Color paper = Color(0xFFF3EBD8);
  static const Color paperLight = Color(0xFFFFFBF1);
  static const Color paperShade = Color(0xFFEADFC8);
  static const Color ink = Color(0xFF2F2C26);
  static const Color inkSoft = Color(0xFF6A6355);
  static const Color line = Color(0xFF8E8372);
  static const Color sage = Color(0xFF6F7F5E);
  static const Color sageLight = Color(0xFFDCE4CC);
  static const Color terracotta = Color(0xFFC0704F);
  static const Color mustard = Color(0xFFD2A84F);
  static const Color stickyYellow = Color(0xFFFFEFA8);
  static const Color pencilBlue = Color(0xFF7E98B4);
  static const Color marginRed = Color(0xFFD6705F);
  static const Color tapeYellow = Color(0xFFF2D77A);
  static const Color tapePink = Color(0xFFEBA7A0);
  static const Color tapeGreen = Color(0xFFA8CBA0);
  static const Color tapeBlue = Color(0xFF9EC2DA);

  static const List<Color> tapes = [tapeYellow, tapePink, tapeGreen, tapeBlue];
}

// ---------------------------------------------------------------------------
// Rough (hand-drawn) path generation
// ---------------------------------------------------------------------------

/// Generates wobbly, pen-like paths. Results are deterministic per
/// (size, seed) so widgets never "shake" between repaints.
class Rough {
  Rough._();

  static final Map<String, Path> _cache = <String, Path>{};

  static Path _remember(String key, Path Function() build) {
    final hit = _cache[key];
    if (hit != null) return hit;
    if (_cache.length > 400) _cache.clear();
    return _cache[key] = build();
  }

  static Offset _mid(Offset a, Offset b) => Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);

  static List<Offset> _perimeter(
    Size size,
    double radius,
    math.Random rnd,
    double jitter, {
    double step = 22,
    double startFrac = 0,
    double extra = 0,
  }) {
    final r = math.min(radius, math.min(size.width, size.height) / 2);
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(r),
    );
    final metric = (Path()..addRRect(rrect)).computeMetrics().first;
    final len = metric.length;
    final base = math.max(10, (len / step).round());
    final n = (base * (1 + extra)).round();
    final pts = <Offset>[];
    for (var i = 0; i <= n; i++) {
      final d = (startFrac * len + len * (1 + extra) * i / n) % len;
      final t = metric.getTangentForOffset(d);
      if (t == null) continue;
      final normal = Offset(t.vector.dy, -t.vector.dx);
      final j = (rnd.nextDouble() * 2 - 1) * jitter;
      pts.add(t.position + normal * j);
    }
    return pts;
  }

  static Path _smoothClosed(List<Offset> p) {
    final path = Path();
    final n = p.length;
    if (n < 3) return path;
    final start = _mid(p[n - 1], p[0]);
    path.moveTo(start.dx, start.dy);
    for (var i = 0; i < n; i++) {
      final next = p[(i + 1) % n];
      final m = _mid(p[i], next);
      path.quadraticBezierTo(p[i].dx, p[i].dy, m.dx, m.dy);
    }
    path.close();
    return path;
  }

  static Path _smoothOpen(List<Offset> p) {
    final path = Path();
    final n = p.length;
    if (n < 3) return path;
    path.moveTo(p[0].dx, p[0].dy);
    for (var i = 1; i < n - 1; i++) {
      final m = _mid(p[i], p[i + 1]);
      path.quadraticBezierTo(p[i].dx, p[i].dy, m.dx, m.dy);
    }
    path.lineTo(p[n - 1].dx, p[n - 1].dy);
    return path;
  }

  static double _jitterFor(Size s, double jitter) =>
      math.min(jitter, math.min(s.width, s.height) / 10);

  /// Closed, slightly irregular outline used for fills / clipping.
  static Path blob(Rect rect, {int seed = 1, double radius = 10, double jitter = 1.3}) {
    final size = rect.size;
    if (size.width < 6 || size.height < 6) return Path()..addRect(rect);
    final key = 'b|${size.width.round()}|${size.height.round()}|$seed|$radius|$jitter';
    final base = _remember(key, () {
      final rnd = math.Random(seed);
      return _smoothClosed(_perimeter(size, radius, rnd, _jitterFor(size, jitter)));
    });
    return base.shift(rect.topLeft);
  }

  /// Open "pen stroke" outline: starts/ends at different points and overshoots
  /// a little, like a real hand-drawn rectangle.
  static Path pen(
    Rect rect, {
    int seed = 1,
    double radius = 10,
    double jitter = 1.5,
    double extra = 0.035,
  }) {
    final size = rect.size;
    if (size.width < 6 || size.height < 6) return Path()..addRect(rect);
    final key = 'p|${size.width.round()}|${size.height.round()}|$seed|$radius|$jitter|$extra';
    final base = _remember(key, () {
      final rnd = math.Random(seed * 31 + 7);
      final start = rnd.nextDouble();
      return _smoothOpen(
        _perimeter(
          size,
          radius,
          rnd,
          _jitterFor(size, jitter),
          startFrac: start,
          extra: extra,
        ),
      );
    });
    return base.shift(rect.topLeft);
  }

  /// A wobbly line from [a] to [b].
  static Path line(Offset a, Offset b, {int seed = 1, double wobble = 1.2, double segment = 16}) {
    final rnd = math.Random(seed);
    final dist = (b - a).distance;
    final n = math.max(2, (dist / segment).round());
    final dir = dist == 0 ? const Offset(1, 0) : (b - a) / dist;
    final normal = Offset(-dir.dy, dir.dx);
    final pts = <Offset>[];
    for (var i = 0; i <= n; i++) {
      final p = Offset.lerp(a, b, i / n)!;
      final j = i == 0 || i == n ? 0.0 : (rnd.nextDouble() * 2 - 1) * wobble;
      pts.add(p + normal * j);
    }
    return _smoothOpen(pts);
  }

  /// A loose, looping oval (marker circle).
  static Path scribbleOval(Rect rect, {int seed = 1}) {
    final rnd = math.Random(seed);
    final c = rect.center;
    final rx = rect.width / 2;
    final ry = rect.height / 2;
    final pts = <Offset>[];
    const n = 22;
    final start = rnd.nextDouble() * math.pi * 2;
    for (var i = 0; i <= n; i++) {
      final a = start + (math.pi * 2 * 1.08) * i / n;
      final k = 1 + (rnd.nextDouble() - 0.5) * 0.07 + i / n * 0.04;
      pts.add(Offset(c.dx + math.cos(a) * rx * k, c.dy + math.sin(a) * ry * k));
    }
    return _smoothOpen(pts);
  }

  /// Hatched ink shadow on the right/bottom of [outer].
  static void paintShadow(
    Canvas canvas,
    Path outer,
    Rect rect, {
    Offset offset = const Offset(3.2, 3.8),
    Color color = SketchPalette.ink,
    bool hatch = true,
  }) {
    final region = Path.combine(
      PathOperation.difference,
      outer.shift(offset),
      outer,
    );
    canvas.drawPath(
      region,
      Paint()..color = color.withValues(alpha: hatch ? 0.10 : 0.55),
    );
    if (!hatch) return;
    canvas.save();
    canvas.clipPath(region);
    final pen = Paint()
      ..color = color.withValues(alpha: 0.62)
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round;
    final b = rect.shift(offset).inflate(4);
    for (var x = b.left - b.height; x < b.right; x += 3.6) {
      canvas.drawLine(Offset(x, b.bottom), Offset(x + b.height, b.top), pen);
    }
    canvas.restore();
  }
}

int _autoSeed(Rect r) => (r.width * 7 + r.height * 13).round() & 0xFFFF;

// ---------------------------------------------------------------------------
// Borders
// ---------------------------------------------------------------------------

/// Hand-inked outline used by Material cards, dialogs, buttons and chips.
class SketchOutlineBorder extends OutlinedBorder {
  final double radius;
  final int? seed;
  final bool shadow;
  final bool hatch;
  final Color shadowColor;

  const SketchOutlineBorder({
    super.side = const BorderSide(color: SketchPalette.ink, width: 1.5),
    this.radius = 10,
    this.seed,
    this.shadow = false,
    this.hatch = true,
    this.shadowColor = SketchPalette.ink,
  });

  double _r(Rect rect) => math.min(radius, math.min(rect.width, rect.height) / 2);

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Rough.blob(rect.deflate(side.width), seed: seed ?? _autoSeed(rect), radius: _r(rect));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Rough.blob(rect, seed: seed ?? _autoSeed(rect), radius: _r(rect));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    final s = seed ?? _autoSeed(rect);
    final r = _r(rect);

    if (shadow) {
      Rough.paintShadow(
        canvas,
        Rough.blob(rect, seed: s, radius: r),
        rect,
        color: shadowColor,
        hatch: hatch,
        offset: hatch ? const Offset(3.4, 4) : const Offset(2.2, 2.8),
      );
    }

    final inset = rect.deflate(side.width / 2 + 0.4);
    final main = Paint()
      ..color = side.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = side.width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(Rough.pen(inset, seed: s, radius: r), main);

    final echo = Paint()
      ..color = side.color.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.7, side.width * 0.5)
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Rough.pen(
        inset.deflate(0.9).shift(const Offset(0.7, 0.5)),
        seed: s + 101,
        radius: r,
        jitter: 1.7,
        extra: 0.05,
      ),
      echo,
    );
  }

  @override
  SketchOutlineBorder copyWith({BorderSide? side}) => SketchOutlineBorder(
        side: side ?? this.side,
        radius: radius,
        seed: seed,
        shadow: shadow,
        hatch: hatch,
        shadowColor: shadowColor,
      );

  @override
  SketchOutlineBorder scale(double t) => SketchOutlineBorder(
        side: side.scale(t),
        radius: radius * t,
        seed: seed,
        shadow: shadow,
        hatch: hatch,
        shadowColor: shadowColor,
      );

  @override
  bool operator ==(Object other) =>
      other is SketchOutlineBorder &&
      other.side == side &&
      other.radius == radius &&
      other.seed == seed &&
      other.shadow == shadow &&
      other.hatch == hatch &&
      other.shadowColor == shadowColor;

  @override
  int get hashCode => Object.hash(side, radius, seed, shadow, hatch, shadowColor);
}

/// Hand-drawn outline for text fields.
class SketchInputBorder extends InputBorder {
  final double radius;
  final int seed;

  const SketchInputBorder({
    super.borderSide = const BorderSide(color: SketchPalette.ink, width: 1.4),
    this.radius = 11,
    this.seed = 5,
  });

  @override
  bool get isOutline => true;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(borderSide.width);

  @override
  SketchInputBorder copyWith({BorderSide? borderSide}) => SketchInputBorder(
        borderSide: borderSide ?? this.borderSide,
        radius: radius,
        seed: seed,
      );

  @override
  SketchInputBorder scale(double t) => SketchInputBorder(
        borderSide: borderSide.scale(t),
        radius: radius * t,
        seed: seed,
      );

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Rough.blob(rect.deflate(borderSide.width), seed: seed, radius: radius);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Rough.blob(rect, seed: seed, radius: radius);

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    if (borderSide.style == BorderStyle.none) return;
    canvas.save();
    if (gapStart != null && gapExtent > 0 && gapPercentage > 0) {
      final gap = Rect.fromLTWH(
        rect.left + gapStart - 4,
        rect.top - 10,
        gapExtent * gapPercentage + 8,
        20,
      );
      canvas.clipPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect(rect.inflate(12)),
          Path()..addRect(gap),
        ),
      );
    }
    final inset = rect.deflate(borderSide.width / 2 + 0.4);
    canvas.drawPath(
      Rough.pen(inset, seed: seed, radius: radius, jitter: 1.4),
      Paint()
        ..color = borderSide.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = borderSide.width
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      Rough.pen(
        inset.deflate(0.9).shift(const Offset(0.6, 0.5)),
        seed: seed + 50,
        radius: radius,
        jitter: 1.6,
        extra: 0.05,
      ),
      Paint()
        ..color = borderSide.color.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool operator ==(Object other) =>
      other is SketchInputBorder &&
      other.borderSide == borderSide &&
      other.radius == radius &&
      other.seed == seed;

  @override
  int get hashCode => Object.hash(borderSide, radius, seed);
}

/// Wavy pencil underline at the bottom edge (used by AppBar).
class SketchBottomLineBorder extends ShapeBorder {
  final Color color;

  const SketchBottomLineBorder({this.color = SketchPalette.ink});

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => Path()..addRect(rect);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => Path()..addRect(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final y = rect.bottom - 3;
    final a = Offset(rect.left + 10, y);
    final b = Offset(rect.right - 10, y + 0.6);
    canvas.drawPath(
      Rough.line(a, b, seed: 4, wobble: 1.4, segment: 30),
      Paint()
        ..color = color.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      Rough.line(a + const Offset(14, 3), b + const Offset(-26, 3.2), seed: 9, wobble: 1.2, segment: 26),
      Paint()
        ..color = color.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  ShapeBorder scale(double t) => this;
}

// ---------------------------------------------------------------------------
// Surfaces
// ---------------------------------------------------------------------------

/// A hand-cut paper note: rough fill, double pen outline, hatched shadow and
/// optional washi tape / tilt. Basis for cards, bubbles, stickers and the nav.
class SketchBox extends StatelessWidget {
  final Widget? child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final double strokeWidth;
  final double radius;
  final int? seed;
  final bool shadow;
  final bool hatch;
  final double rotation;
  final Color? tape;

  const SketchBox({
    super.key,
    this.child,
    this.padding = const EdgeInsets.all(12),
    this.color = SketchPalette.paperLight,
    this.borderColor = SketchPalette.ink,
    this.strokeWidth = 1.5,
    this.radius = 10,
    this.seed,
    this.shadow = true,
    this.hatch = true,
    this.rotation = 0,
    this.tape,
  });

  @override
  Widget build(BuildContext context) {
    Widget box = DecoratedBox(
      decoration: ShapeDecoration(
        color: color,
        shape: SketchOutlineBorder(
          side: BorderSide(color: borderColor, width: strokeWidth),
          radius: radius,
          seed: seed,
          shadow: shadow,
          hatch: hatch,
        ),
      ),
      child: Padding(padding: padding, child: child),
    );
    if (tape != null) {
      box = CustomPaint(
        foregroundPainter: _TapePainter(color: tape!, seed: seed ?? 3),
        child: box,
      );
    }
    if (rotation != 0) {
      box = Transform.rotate(angle: rotation, child: box);
    }
    return box;
  }
}

/// Backwards compatible name for [SketchBox].
class SketchPaperCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;
  final double radius;

  const SketchPaperCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.color = SketchPalette.paperLight,
    this.borderColor = SketchPalette.ink,
    this.radius = 10,
  });

  @override
  Widget build(BuildContext context) => SketchBox(
        padding: padding,
        color: color,
        borderColor: borderColor,
        radius: radius,
        child: child,
      );
}

class _TapePainter extends CustomPainter {
  final Color color;
  final int seed;

  const _TapePainter({required this.color, required this.seed});

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed);
    const w = 48.0;
    const h = 15.0;
    final angle = (rnd.nextDouble() - 0.5) * 0.22;
    final dx = size.width / 2 + (rnd.nextDouble() - 0.5) * size.width * 0.25;

    canvas.save();
    canvas.translate(dx, 0);
    canvas.rotate(angle);

    final path = Path()..moveTo(-w / 2, -h / 2)..lineTo(w / 2, -h / 2);
    for (var i = 0; i < 4; i++) {
      path.lineTo(w / 2 + (i.isOdd ? 0 : 2.4), -h / 2 + h * (i + 1) / 4);
    }
    path.lineTo(-w / 2, h / 2);
    for (var i = 0; i < 4; i++) {
      path.lineTo(-w / 2 + (i.isOdd ? 0 : -2.4), h / 2 - h * (i + 1) / 4);
    }
    path.close();

    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.82));
    canvas.drawPath(
      path,
      Paint()
        ..color = SketchPalette.ink.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
    final stripe = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 1.2;
    for (var x = -w / 2 + 8; x < w / 2 - 4; x += 9) {
      canvas.drawLine(Offset(x, -h / 2 + 2), Offset(x - 3, h / 2 - 2), stripe);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TapePainter old) => old.color != color || old.seed != seed;
}

// ---------------------------------------------------------------------------
// Background: ruled notebook page
// ---------------------------------------------------------------------------

/// Paints a notebook page (ruled lines, red margin, punched holes, grain and a
/// coffee ring) behind every route in the app.
class SketchbookBackground extends StatelessWidget {
  final Widget child;

  const SketchbookBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(painter: _PaperTexturePainter()),
          ),
        ),
        child,
      ],
    );
  }
}

class _PaperTexturePainter extends CustomPainter {
  const _PaperTexturePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = SketchPalette.paper);

    // Aged edges.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment.center,
          radius: 1.0,
          colors: [Color(0x00B59C6A), Color(0x2EB59C6A)],
          stops: [0.62, 1.0],
        ).createShader(rect),
    );

    final rnd = math.Random(19);

    // Paper fibres / grain.
    final fibre = Paint()
      ..color = const Color(0xFF8E806B).withValues(alpha: 0.14)
      ..strokeWidth = 0.7
      ..strokeCap = StrokeCap.round;
    final count = math.min(520, (size.width * size.height / 1800).round());
    for (var i = 0; i < count; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = rnd.nextDouble() * size.height;
      final len = 1.5 + rnd.nextDouble() * 5;
      final drift = (rnd.nextDouble() - 0.5) * 3;
      canvas.drawLine(Offset(x, y), Offset(x + len, y + drift), fibre);
    }

    // Coffee ring stain.
    final ringCenter = Offset(size.width * 0.82, size.height * 0.64);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFF9A6B3E).withValues(alpha: 0.10)
      ..strokeWidth = 3.4;
    canvas.drawPath(
      Rough.scribbleOval(Rect.fromCircle(center: ringCenter, radius: 52), seed: 4),
      ring,
    );
    canvas.drawCircle(
      ringCenter,
      48,
      Paint()..color = const Color(0xFF9A6B3E).withValues(alpha: 0.025),
    );

    // Ruled lines (pencil blue, slightly wobbly).
    final ruled = Paint()
      ..color = SketchPalette.pencilBlue.withValues(alpha: 0.36)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;
    var idx = 0;
    for (var y = 38.0; y < size.height; y += 30) {
      canvas.drawPath(
        Rough.line(
          Offset(0, y),
          Offset(size.width, y + (rnd.nextDouble() - 0.5) * 1.4),
          seed: 100 + idx,
          wobble: 0.5,
          segment: 70,
        ),
        ruled,
      );
      idx++;
    }

    // Red margin (double line).
    final margin = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Rough.line(Offset(34, 0), Offset(34.6, size.height), seed: 3, wobble: 0.8, segment: 90),
      margin
        ..color = SketchPalette.marginRed.withValues(alpha: 0.45)
        ..strokeWidth = 1.2,
    );
    canvas.drawPath(
      Rough.line(Offset(38, 0), Offset(38.4, size.height), seed: 8, wobble: 0.8, segment: 90),
      margin
        ..color = SketchPalette.marginRed.withValues(alpha: 0.22)
        ..strokeWidth = 0.8,
    );

    // Punched holes along the left edge.
    for (var y = 70.0; y < size.height; y += 118) {
      final c = Offset(9, y);
      canvas.drawCircle(c.translate(0.6, 0.8), 5.6, Paint()..color = const Color(0x22000000));
      canvas.drawCircle(c, 5.2, Paint()..color = const Color(0xFFD9CDB4));
      canvas.drawPath(
        Rough.scribbleOval(Rect.fromCircle(center: c, radius: 5.2), seed: y.round()),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = SketchPalette.ink.withValues(alpha: 0.5)
          ..strokeWidth = 1.0,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PaperTexturePainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Small hand-drawn pieces
// ---------------------------------------------------------------------------

/// Wavy pencil divider.
class SketchDivider extends StatelessWidget {
  final double height;
  final Color? color;
  final double indent;
  final double endIndent;

  const SketchDivider({
    super.key,
    this.height = 16,
    this.color,
    this.indent = 0,
    this.endIndent = 0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(
        painter: _WavyLinePainter(
          color: color ?? SketchPalette.line,
          indent: indent,
          endIndent: endIndent,
        ),
      ),
    );
  }
}

class _WavyLinePainter extends CustomPainter {
  final Color color;
  final double indent;
  final double endIndent;
  final double strokeWidth;
  final double amplitude;

  const _WavyLinePainter({
    required this.color,
    this.indent = 0,
    this.endIndent = 0,
    this.strokeWidth = 1.5,
    this.amplitude = 1.6,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final path = Path()..moveTo(indent, y);
    var x = indent;
    var up = true;
    final end = size.width - endIndent;
    while (x < end) {
      final nx = math.min(x + 14, end);
      path.quadraticBezierTo((x + nx) / 2, y + (up ? -amplitude : amplitude), nx, y);
      up = !up;
      x = nx;
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _WavyLinePainter old) =>
      old.color != color || old.indent != indent || old.endIndent != endIndent;
}

/// Heading with a marker-style wavy underline.
class SketchHeading extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final Color color;

  const SketchHeading(this.text, {super.key, this.style, this.color = SketchPalette.mustard});

  @override
  Widget build(BuildContext context) {
    return IntrinsicWidth(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(text, style: style ?? Theme.of(context).textTheme.titleLarge),
          SizedBox(
            height: 8,
            child: CustomPaint(
              painter: _WavyLinePainter(
                color: color,
                strokeWidth: 3.2,
                amplitude: 1.8,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small tilted sticker (status badges, tags).
class SketchSticker extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;
  final double rotation;

  const SketchSticker({
    super.key,
    required this.label,
    this.color = SketchPalette.stickyYellow,
    this.textColor = SketchPalette.ink,
    this.rotation = -0.035,
  });

  @override
  Widget build(BuildContext context) {
    return SketchBox(
      color: color,
      radius: 6,
      strokeWidth: 1.2,
      shadow: true,
      hatch: false,
      rotation: rotation,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

/// Selected-tab indicator drawn like a highlighter stroke.
class SketchTabIndicator extends Decoration {
  final Color color;

  const SketchTabIndicator({this.color = SketchPalette.sage});

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _SketchTabPainter(color);
}

class _SketchTabPainter extends BoxPainter {
  final Color color;

  _SketchTabPainter(this.color);

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size;
    if (size == null) return;
    final rect = offset & size;
    final box = rect.deflate(4).translate(0, -1);
    canvas.drawPath(
      Rough.blob(box, seed: 12, radius: 8),
      Paint()..color = color.withValues(alpha: 0.16),
    );
    final y = rect.bottom - 4;
    canvas.drawPath(
      Rough.line(
        Offset(rect.left + 8, y),
        Offset(rect.right - 8, y + 0.8),
        seed: 6,
        wobble: 1.4,
        segment: 20,
      ),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );
  }
}

// ---------------------------------------------------------------------------
// Hand-drawn icons (navigation)
// ---------------------------------------------------------------------------

enum SketchIconKind { home, add, chat, person }

class SketchIcon extends StatelessWidget {
  final SketchIconKind kind;
  final Color color;
  final double size;
  final bool filled;

  const SketchIcon(
    this.kind, {
    super.key,
    this.color = SketchPalette.ink,
    this.size = 28,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SketchIconPainter(kind, color, filled)),
    );
  }
}

class _SketchIconPainter extends CustomPainter {
  final SketchIconKind kind;
  final Color color;
  final bool filled;

  const _SketchIconPainter(this.kind, this.color, this.filled);

  Path _outline() {
    switch (kind) {
      case SketchIconKind.home:
        return Path()
          ..moveTo(3.0, 11.6)
          ..lineTo(12.1, 3.5)
          ..lineTo(21.0, 11.4)
          ..moveTo(5.4, 10.1)
          ..lineTo(5.2, 20.5)
          ..lineTo(18.9, 20.7)
          ..lineTo(18.6, 9.9)
          ..moveTo(10.0, 20.6)
          ..lineTo(10.2, 14.3)
          ..lineTo(14.0, 14.1)
          ..lineTo(13.9, 20.6)
          ..moveTo(16.4, 7.3)
          ..lineTo(16.5, 4.4)
          ..lineTo(18.7, 4.6)
          ..lineTo(18.6, 9.0);
      case SketchIconKind.add:
        return Path()
          ..moveTo(5.5, 3.8)
          ..quadraticBezierTo(12, 3.2, 18.6, 3.9)
          ..quadraticBezierTo(20.6, 4.1, 20.4, 6)
          ..quadraticBezierTo(20.9, 12.2, 20.2, 18.4)
          ..quadraticBezierTo(20.1, 20.4, 18.2, 20.3)
          ..quadraticBezierTo(12, 20.8, 5.8, 20.2)
          ..quadraticBezierTo(3.7, 20.2, 3.8, 18.2)
          ..quadraticBezierTo(3.3, 12, 3.9, 5.9)
          ..quadraticBezierTo(4.0, 3.9, 5.5, 3.8)
          ..moveTo(12.1, 7.6)
          ..lineTo(12.3, 16.6)
          ..moveTo(7.7, 12.1)
          ..lineTo(16.6, 11.9);
      case SketchIconKind.chat:
        return Path()
          ..moveTo(4.6, 6.2)
          ..quadraticBezierTo(4.2, 4.5, 6.1, 4.4)
          ..lineTo(18.0, 4.2)
          ..quadraticBezierTo(20.2, 4.4, 20.1, 6.5)
          ..lineTo(20.0, 13.2)
          ..quadraticBezierTo(20.0, 15.2, 18.0, 15.1)
          ..lineTo(11.2, 15.3)
          ..lineTo(7.3, 19.8)
          ..lineTo(7.3, 15.3)
          ..lineTo(6.3, 15.2)
          ..quadraticBezierTo(4.2, 15.1, 4.4, 13.0)
          ..close();
      case SketchIconKind.person:
        return Path()
          ..addOval(Rect.fromCircle(center: const Offset(12, 8), radius: 3.9))
          ..moveTo(4.6, 20.5)
          ..quadraticBezierTo(4.8, 13.6, 12.1, 13.5)
          ..quadraticBezierTo(19.3, 13.7, 19.5, 20.5)
          ..lineTo(4.6, 20.5);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    canvas.save();
    canvas.scale(s);
    final outline = _outline();

    if (filled) {
      canvas.drawPath(
        outline,
        Paint()
          ..color = color.withValues(alpha: 0.22)
          ..style = PaintingStyle.fill,
      );
    }
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = filled ? 2.0 : 1.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(outline, stroke);
    canvas.drawPath(
      outline.shift(const Offset(0.45, 0.35)),
      stroke
        ..color = color.withValues(alpha: 0.45)
        ..strokeWidth = 0.8,
    );

    if (kind == SketchIconKind.chat) {
      final dot = Paint()..color = color;
      for (final x in const [8.6, 12.0, 15.5]) {
        canvas.drawCircle(Offset(x, 9.8), 1.0, dot);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SketchIconPainter old) =>
      old.kind != kind || old.color != color || old.filled != filled;
}

/// Kept for backwards compatibility (old straight-ish nav edge).
class SketchNavEdgePainter extends CustomPainter {
  final Color color;

  const SketchNavEdgePainter({this.color = SketchPalette.ink});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Rough.line(Offset(0, 2), Offset(size.width, 2), seed: 2, wobble: 1.6, segment: 24),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant SketchNavEdgePainter oldDelegate) =>
      oldDelegate.color != color;
}
