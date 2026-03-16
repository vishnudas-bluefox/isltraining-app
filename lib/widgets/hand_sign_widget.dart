import 'dart:math';
import 'package:flutter/material.dart';

/// Resolves the asset path for a given sign (A-Z, 0-9).
String? handSignAssetPath(String sign) {
  final key = sign.toUpperCase();
  if (RegExp(r'^[A-Z0-9]$').hasMatch(key)) {
    return 'lib/data/${key}_250.jpg';
  }
  return null;
}

/// Displays an ISL hand sign image for letters (A-Z) and numbers (0-9).
/// Uses real photos from lib/data/ with a painted fallback.
class HandSignWidget extends StatelessWidget {
  final String sign;
  final double size;
  final Color? backgroundColor;

  const HandSignWidget({
    super.key,
    required this.sign,
    this.size = 120,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final assetPath = handSignAssetPath(sign);
    final radius = BorderRadius.circular(size * 0.16);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white.withOpacity(0.15),
        borderRadius: radius,
      ),
      clipBehavior: Clip.antiAlias,
      child: assetPath != null
          ? Image.asset(
              assetPath,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _PaintedFallback(sign: sign, size: size),
            )
          : _PaintedFallback(sign: sign, size: size),
    );
  }
}

/// A larger card showing the photo prominently, for detail views.
class HandSignImageCard extends StatelessWidget {
  final String sign;
  final double size;
  final List<Color>? gradientColors;

  const HandSignImageCard({
    super.key,
    required this.sign,
    this.size = 160,
    this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    final assetPath = handSignAssetPath(sign);
    final colors = gradientColors ?? [const Color(0xFF6366F1), const Color(0xFF8B5CF6)];

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        borderRadius: BorderRadius.circular(size * 0.15),
        boxShadow: [
          BoxShadow(
            color: colors.first.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.12),
        child: assetPath != null
            ? Image.asset(
                assetPath,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _PaintedFallback(sign: sign, size: size - 12),
              )
            : _PaintedFallback(sign: sign, size: size - 12),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Painted fallback (used when image is missing)
// ---------------------------------------------------------------------------

class _PaintedFallback extends StatelessWidget {
  final String sign;
  final double size;

  const _PaintedFallback({required this.sign, required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _HandSignPainter(sign: sign.toUpperCase()),
    );
  }
}

class _HandSignPainter extends CustomPainter {
  final String sign;

  _HandSignPainter({required this.sign});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final config = _signConfigs[sign];
    if (config == null) {
      _drawTextFallback(canvas, s);
      return;
    }
    _drawHand(canvas, s, config);
  }

  void _drawHand(Canvas canvas, double s, _HandConfig config) {
    final skinColor = const Color(0xFFFDBCA0);
    final outlineColor = const Color(0xFFB87A56);
    final foldedColor = const Color(0xFFE8A07A);

    final skinPaint = Paint()
      ..color = skinColor
      ..style = PaintingStyle.fill;
    final outlinePaint = Paint()
      ..color = outlineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.015
      ..strokeCap = StrokeCap.round;
    final foldedPaint = Paint()
      ..color = foldedColor
      ..style = PaintingStyle.fill;

    final cx = s * 0.5;
    final palmCy = s * 0.62;
    final palmW = s * 0.38;
    final palmH = s * 0.28;

    final wristRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, s * 0.84), width: palmW * 0.6, height: s * 0.18),
      Radius.circular(s * 0.04),
    );
    canvas.drawRRect(wristRect, skinPaint);
    canvas.drawRRect(wristRect, outlinePaint);

    final palmRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, palmCy), width: palmW, height: palmH),
      Radius.circular(s * 0.06),
    );
    canvas.drawRRect(palmRect, skinPaint);
    canvas.drawRRect(palmRect, outlinePaint);

    final palmTop = palmCy - palmH / 2;
    final fingerWidth = s * 0.075;
    final fullLength = s * 0.28;

    final fingerBaseXs = [
      cx - palmW * 0.33,
      cx - palmW * 0.11,
      cx + palmW * 0.11,
      cx + palmW * 0.33,
    ];

    final fingerStates = [config.index, config.middle, config.ring, config.pinky];
    final spreadAngles = config.spread
        ? [-0.18, -0.06, 0.06, 0.18]
        : [-0.06, -0.02, 0.02, 0.06];

    for (int i = 0; i < 4; i++) {
      final state = fingerStates[i];
      final bx = fingerBaseXs[i];
      final by = palmTop;
      final angle = spreadAngles[i];

      if (state == _F.up || state == _F.spread) {
        _drawFinger(canvas, bx, by, angle, fullLength, fingerWidth, skinPaint, outlinePaint);
      } else if (state == _F.half) {
        _drawFinger(canvas, bx, by, angle, fullLength * 0.55, fingerWidth, skinPaint, outlinePaint);
      } else if (state == _F.bent) {
        _drawBentFinger(canvas, bx, by, fullLength * 0.7, fingerWidth, skinPaint, outlinePaint);
      } else if (state == _F.down) {
        _drawFoldedBump(canvas, bx, by, fingerWidth, foldedPaint, outlinePaint);
      } else if (state == _F.curled) {
        _drawFoldedBump(canvas, bx, by - s * 0.02, fingerWidth * 1.1, foldedPaint, outlinePaint);
      }
    }

    if (config.crossed) {
      final bx1 = fingerBaseXs[0];
      final bx2 = fingerBaseXs[1];
      final by = palmTop;
      _drawFinger(canvas, bx1, by, 0.08, fullLength, fingerWidth, skinPaint, outlinePaint);
      _drawFinger(canvas, bx2, by, -0.12, fullLength, fingerWidth, skinPaint, outlinePaint);
    }

    final thumbBx = cx - palmW / 2 - s * 0.01;
    final thumbBy = palmCy - palmH * 0.15;
    final thumbWidth = fingerWidth * 1.15;
    final thumbLength = fullLength * 0.7;

    switch (config.thumb) {
      case _T.side:
        _drawFinger(canvas, thumbBx, thumbBy, -pi / 4, thumbLength, thumbWidth, skinPaint, outlinePaint);
      case _T.up:
        _drawFinger(canvas, thumbBx, thumbBy - s * 0.06, -0.3, thumbLength, thumbWidth, skinPaint, outlinePaint);
      case _T.across:
        _drawFinger(canvas, cx - palmW * 0.15, palmCy + palmH * 0.15, pi / 2 - 0.15, thumbLength * 0.6, thumbWidth, skinPaint, outlinePaint);
      case _T.tucked:
        break;
      case _T.out:
        _drawFinger(canvas, thumbBx - s * 0.02, thumbBy, -pi / 3, thumbLength * 0.9, thumbWidth, skinPaint, outlinePaint);
      case _T.down:
        _drawFinger(canvas, thumbBx, thumbBy + s * 0.04, pi / 6, thumbLength * 0.5, thumbWidth * 0.9, foldedPaint, outlinePaint);
      case _T.front:
        final tx = cx - palmW * 0.2;
        final ty = palmCy;
        canvas.drawOval(Rect.fromCenter(center: Offset(tx, ty), width: thumbWidth * 1.3, height: thumbWidth), skinPaint);
        canvas.drawOval(Rect.fromCenter(center: Offset(tx, ty), width: thumbWidth * 1.3, height: thumbWidth), outlinePaint);
      case _T.between:
        final tx = cx - palmW * 0.22;
        final ty = palmTop + s * 0.03;
        canvas.drawOval(Rect.fromCenter(center: Offset(tx, ty), width: thumbWidth * 1.2, height: thumbWidth), skinPaint);
        canvas.drawOval(Rect.fromCenter(center: Offset(tx, ty), width: thumbWidth * 1.2, height: thumbWidth), outlinePaint);
    }

    if (config.zTrace) {
      final arrowPaint = Paint()
        ..color = const Color(0xFF6366F1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.025
        ..strokeCap = StrokeCap.round;
      final path = Path()
        ..moveTo(cx + s * 0.08, palmTop - fullLength - s * 0.02)
        ..lineTo(cx + s * 0.2, palmTop - fullLength - s * 0.02)
        ..lineTo(cx + s * 0.08, palmTop - fullLength + s * 0.08)
        ..lineTo(cx + s * 0.2, palmTop - fullLength + s * 0.08);
      canvas.drawPath(path, arrowPaint);
    }

    if (config.jCurve) {
      final arrowPaint = Paint()
        ..color = const Color(0xFF6366F1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.025
        ..strokeCap = StrokeCap.round;
      final path = Path()
        ..moveTo(cx + s * 0.2, palmTop - fullLength + s * 0.04)
        ..quadraticBezierTo(
          cx + s * 0.2, palmTop - fullLength + s * 0.14,
          cx + s * 0.1, palmTop - fullLength + s * 0.14,
        );
      canvas.drawPath(path, arrowPaint);
    }

    if (config.oShape) {
      final oPaint = Paint()
        ..color = outlineColor.withOpacity(0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.02;
      canvas.drawOval(Rect.fromCenter(center: Offset(cx, palmTop - s * 0.06), width: s * 0.22, height: s * 0.24), oPaint);
    }

    if (config.cShape) {
      final cPaint = Paint()
        ..color = outlineColor.withOpacity(0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.02;
      final rect = Rect.fromCenter(center: Offset(cx + s * 0.02, palmTop - s * 0.04), width: s * 0.24, height: s * 0.26);
      canvas.drawArc(rect, -pi * 0.35, pi * 0.7, false, cPaint);
    }
  }

  void _drawFinger(Canvas canvas, double bx, double by, double angle, double length, double width, Paint fill, Paint outline) {
    canvas.save();
    canvas.translate(bx, by);
    canvas.rotate(angle);
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(-width / 2, -length, width, length),
      Radius.circular(width / 2),
    );
    canvas.drawRRect(rect, fill);
    canvas.drawRRect(rect, outline);
    canvas.restore();
  }

  void _drawBentFinger(Canvas canvas, double bx, double by, double length, double width, Paint fill, Paint outline) {
    canvas.save();
    canvas.translate(bx, by);
    final straight = length * 0.6;
    final bentPart = length * 0.35;
    final rect1 = RRect.fromRectAndRadius(
      Rect.fromLTWH(-width / 2, -straight, width, straight),
      Radius.circular(width / 2),
    );
    canvas.drawRRect(rect1, fill);
    canvas.drawRRect(rect1, outline);
    canvas.translate(0, -straight);
    canvas.rotate(0.8);
    final rect2 = RRect.fromRectAndRadius(
      Rect.fromLTWH(-width / 2, -bentPart, width, bentPart),
      Radius.circular(width / 2),
    );
    canvas.drawRRect(rect2, fill);
    canvas.drawRRect(rect2, outline);
    canvas.restore();
  }

  void _drawFoldedBump(Canvas canvas, double bx, double by, double width, Paint fill, Paint outline) {
    final rect = Rect.fromCenter(center: Offset(bx, by - width * 0.3), width: width, height: width * 0.7);
    canvas.drawOval(rect, fill);
    canvas.drawOval(rect, outline);
  }

  void _drawTextFallback(Canvas canvas, double s) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: sign,
        style: TextStyle(fontSize: s * 0.4, fontWeight: FontWeight.bold, color: Colors.white),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset((s - textPainter.width) / 2, (s - textPainter.height) / 2));
  }

  @override
  bool shouldRepaint(covariant _HandSignPainter old) => old.sign != sign;
}

enum _F { up, down, half, bent, curled, spread }
enum _T { side, up, across, tucked, out, down, front, between }

class _HandConfig {
  final _T thumb;
  final _F index;
  final _F middle;
  final _F ring;
  final _F pinky;
  final bool spread;
  final bool crossed;
  final bool zTrace;
  final bool jCurve;
  final bool oShape;
  final bool cShape;

  const _HandConfig({
    required this.thumb,
    required this.index,
    required this.middle,
    required this.ring,
    required this.pinky,
    this.spread = false,
    this.crossed = false,
    this.zTrace = false,
    this.jCurve = false,
    this.oShape = false,
    this.cShape = false,
  });
}

const _signConfigs = <String, _HandConfig>{
  'A': _HandConfig(thumb: _T.side, index: _F.down, middle: _F.down, ring: _F.down, pinky: _F.down),
  'B': _HandConfig(thumb: _T.across, index: _F.up, middle: _F.up, ring: _F.up, pinky: _F.up),
  'C': _HandConfig(thumb: _T.out, index: _F.half, middle: _F.half, ring: _F.half, pinky: _F.half, cShape: true),
  'D': _HandConfig(thumb: _T.down, index: _F.up, middle: _F.down, ring: _F.down, pinky: _F.down, oShape: true),
  'E': _HandConfig(thumb: _T.across, index: _F.curled, middle: _F.curled, ring: _F.curled, pinky: _F.curled),
  'F': _HandConfig(thumb: _T.front, index: _F.down, middle: _F.up, ring: _F.up, pinky: _F.up),
  'G': _HandConfig(thumb: _T.out, index: _F.half, middle: _F.down, ring: _F.down, pinky: _F.down),
  'H': _HandConfig(thumb: _T.down, index: _F.half, middle: _F.half, ring: _F.down, pinky: _F.down),
  'I': _HandConfig(thumb: _T.across, index: _F.down, middle: _F.down, ring: _F.down, pinky: _F.up),
  'J': _HandConfig(thumb: _T.across, index: _F.down, middle: _F.down, ring: _F.down, pinky: _F.up, jCurve: true),
  'K': _HandConfig(thumb: _T.between, index: _F.up, middle: _F.up, ring: _F.down, pinky: _F.down, spread: true),
  'L': _HandConfig(thumb: _T.out, index: _F.up, middle: _F.down, ring: _F.down, pinky: _F.down),
  'M': _HandConfig(thumb: _T.tucked, index: _F.down, middle: _F.down, ring: _F.down, pinky: _F.down),
  'N': _HandConfig(thumb: _T.tucked, index: _F.down, middle: _F.down, ring: _F.down, pinky: _F.down),
  'O': _HandConfig(thumb: _T.front, index: _F.half, middle: _F.half, ring: _F.half, pinky: _F.half, oShape: true),
  'P': _HandConfig(thumb: _T.between, index: _F.half, middle: _F.half, ring: _F.down, pinky: _F.down, spread: true),
  'Q': _HandConfig(thumb: _T.out, index: _F.half, middle: _F.down, ring: _F.down, pinky: _F.down),
  'R': _HandConfig(thumb: _T.down, index: _F.down, middle: _F.down, ring: _F.down, pinky: _F.down, crossed: true),
  'S': _HandConfig(thumb: _T.front, index: _F.down, middle: _F.down, ring: _F.down, pinky: _F.down),
  'T': _HandConfig(thumb: _T.between, index: _F.down, middle: _F.down, ring: _F.down, pinky: _F.down),
  'U': _HandConfig(thumb: _T.down, index: _F.up, middle: _F.up, ring: _F.down, pinky: _F.down),
  'V': _HandConfig(thumb: _T.down, index: _F.up, middle: _F.up, ring: _F.down, pinky: _F.down, spread: true),
  'W': _HandConfig(thumb: _T.down, index: _F.up, middle: _F.up, ring: _F.up, pinky: _F.down, spread: true),
  'X': _HandConfig(thumb: _T.down, index: _F.bent, middle: _F.down, ring: _F.down, pinky: _F.down),
  'Y': _HandConfig(thumb: _T.out, index: _F.down, middle: _F.down, ring: _F.down, pinky: _F.up, spread: true),
  'Z': _HandConfig(thumb: _T.down, index: _F.up, middle: _F.down, ring: _F.down, pinky: _F.down, zTrace: true),
  '0': _HandConfig(thumb: _T.front, index: _F.half, middle: _F.half, ring: _F.half, pinky: _F.half, oShape: true),
  '1': _HandConfig(thumb: _T.down, index: _F.up, middle: _F.down, ring: _F.down, pinky: _F.down),
  '2': _HandConfig(thumb: _T.down, index: _F.up, middle: _F.up, ring: _F.down, pinky: _F.down, spread: true),
  '3': _HandConfig(thumb: _T.out, index: _F.up, middle: _F.up, ring: _F.down, pinky: _F.down, spread: true),
  '4': _HandConfig(thumb: _T.across, index: _F.up, middle: _F.up, ring: _F.up, pinky: _F.up, spread: true),
  '5': _HandConfig(thumb: _T.out, index: _F.up, middle: _F.up, ring: _F.up, pinky: _F.up, spread: true),
  '6': _HandConfig(thumb: _T.front, index: _F.down, middle: _F.down, ring: _F.down, pinky: _F.curled),
  '7': _HandConfig(thumb: _T.front, index: _F.down, middle: _F.down, ring: _F.curled, pinky: _F.down),
  '8': _HandConfig(thumb: _T.front, index: _F.down, middle: _F.curled, ring: _F.down, pinky: _F.down),
  '9': _HandConfig(thumb: _T.front, index: _F.curled, middle: _F.down, ring: _F.down, pinky: _F.down),
};
