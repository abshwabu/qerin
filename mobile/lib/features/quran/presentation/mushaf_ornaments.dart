import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

/// Converts western digits in [value] to Arabic-Indic numerals (٠١٢٣٤٥٦٧٨٩).
String toArabicIndicDigits(int value) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value
      .toString()
      .split('')
      .map((c) => digits[int.parse(c)])
      .join();
}

/// Classical Madani Mushaf surah header cartouche with olive-green and gold
/// arabesque side medallions.
class MushafSurahBanner extends StatelessWidget {
  const MushafSurahBanner({
    super.key,
    required this.surahArabicName,
    this.height = 42,
  });

  final String surahArabicName;
  final double height;

  @override
  Widget build(BuildContext context) {
    final fontSize = (height * 0.44).clamp(16.0, 23.0);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SurahBannerPainter(),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 52),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'سُورَةُ $surahArabicName',
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                maxLines: 1,
                style: AppTheme.quranTextStyle(
                  fontSize: fontSize,
                  height: 1.25,
                  color: const Color(0xFF1A1A1A),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SurahBannerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const olive = Color(0xFF567349);
    const oliveDark = Color(0xFF3E5634);
    const gold = Color(0xFFA67C52);
    const cream = Color(0xFFFAF5EA);
    const tint = Color(0xFFE7DFC8);

    final w = size.width;
    final h = size.height;
    final outerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(2, 4, w - 4, h - 8),
      const Radius.circular(8),
    );

    // Outer fill and border
    canvas.drawRRect(outerRect, Paint()..color = tint);
    canvas.drawRRect(
      outerRect,
      Paint()
        ..color = oliveDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Inner inset border
    final innerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(5, 7, w - 10, h - 14),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      innerRect,
      Paint()
        ..color = gold.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Ornate side rosettes scaled cleanly to banner height
    final rosetteR = (h * 0.29).clamp(10.0, 17.0);
    final insetX = rosetteR + 10.0;
    for (final cx in [insetX, w - insetX]) {
      final cy = h / 2;
      canvas.drawCircle(
        Offset(cx, cy),
        rosetteR,
        Paint()..color = olive.withValues(alpha: 0.22),
      );
      canvas.drawCircle(
        Offset(cx, cy),
        rosetteR * 0.82,
        Paint()
          ..color = oliveDark
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
      _drawStar(canvas, Offset(cx, cy), rosetteR * 0.65, 8, gold);
      canvas.drawCircle(Offset(cx, cy), rosetteR * 0.30, Paint()..color = cream);
    }

    // Center cream cartouche
    final cartoucheWidth = (w - (insetX * 2 + rosetteR * 2 + 8)).clamp(120.0, w);
    final cartoucheLeft = (w - cartoucheWidth) / 2;
    final cartoucheRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(cartoucheLeft, 6, cartoucheWidth, h - 12),
      const Radius.circular(18),
    );
    canvas.drawRRect(cartoucheRect, Paint()..color = cream);
    canvas.drawRRect(
      cartoucheRect,
      Paint()
        ..color = oliveDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  void _drawStar(
    Canvas canvas,
    Offset center,
    double radius,
    int points,
    Color color,
  ) {
    final path = Path();
    final innerRadius = radius * 0.58;
    for (var i = 0; i < points * 2; i++) {
      final r = i.isEven ? radius : innerRadius;
      final angle = (i * math.pi) / points - math.pi / 2;
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Ornate circular olive-green & gold Mushaf ayah-end rosette marker.
class MushafAyahMarker extends StatelessWidget {
  const MushafAyahMarker({
    super.key,
    required this.ayahNumber,
    required this.size,
    this.highlighted = false,
  });

  final int ayahNumber;
  final double size;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final digits = toArabicIndicDigits(ayahNumber);
    return Container(
      width: size,
      height: size,
      margin: const EdgeInsets.symmetric(horizontal: 3),
      child: CustomPaint(
        painter: _AyahRosettePainter(highlighted: highlighted),
        child: Center(
          child: Text(
            digits,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: digits.length >= 3 ? size * 0.34 : size * 0.41,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E2D1E),
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}

class _AyahRosettePainter extends CustomPainter {
  const _AyahRosettePainter({required this.highlighted});

  final bool highlighted;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const oliveRing = Color(0xFF5D7B50);
    const goldAccent = Color(0xFF9E774E);
    final innerFill =
        highlighted ? AppColors.warmSandLight : const Color(0xFFEBE4D1);

    // Outer scalloped 8-point rosette
    final path = Path();
    const points = 8;
    for (var i = 0; i < points * 2; i++) {
      final r = i.isEven ? radius : radius * 0.84;
      final angle = (i * math.pi) / points;
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(path, Paint()..color = oliveRing);
    canvas.drawCircle(center, radius * 0.72, Paint()..color = innerFill);
    canvas.drawCircle(
      center,
      radius * 0.72,
      Paint()
        ..color = goldAccent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );
  }

  @override
  bool shouldRepaint(covariant _AyahRosettePainter oldDelegate) =>
      oldDelegate.highlighted != highlighted;
}

/// Ornate Medina Mushaf double-bordered illumination frame used for the
/// opening pages (Page 1: Al-Fatiha, Page 2: Start of Al-Baqarah).
class MushafOpeningPageFrame extends StatelessWidget {
  const MushafOpeningPageFrame({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFFEBE3CE),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF3E5634),
          width: 2.0,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF5EA),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: const Color(0xFFA67C52),
            width: 1.2,
          ),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: const Color(0xFF567349).withValues(alpha: 0.45),
              width: 1.0,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
