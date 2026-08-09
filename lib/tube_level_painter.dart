import 'package:flutter/material.dart';

import 'bubble_level_painter.dart';

/// Fiole d'un niveau à bulle classique, utilisée quand le téléphone est sur la
/// tranche. Se dessine horizontalement (contrôle du niveau) ou verticalement
/// (contrôle de l'aplomb) selon [vertical].
///
/// [bubblePos] est la position normalisée de la bulle le long de la fiole,
/// dans [-1, 1]. [proximity] (0..1) fait virer la couleur de l'ambre au vert.
class TubeLevelPainter extends CustomPainter {
  TubeLevelPainter({
    required this.bubblePos,
    required this.proximity,
    required this.isLevel,
    required this.vertical,
  });

  final double bubblePos;
  final double proximity;
  final bool isLevel;
  final bool vertical;

  @override
  void paint(Canvas canvas, Size size) {
    final bool v = vertical;
    final double length = v ? size.height : size.width;
    final double cross = v ? size.width : size.height;
    final double th = cross * 0.62; // épaisseur de la fiole
    final double r = th / 2;
    final double cc = cross / 2; // centre transversal

    // Convertit des coordonnées (le long de la fiole, transversal) en pixels.
    Offset pt(double along, double across) =>
        v ? Offset(across, along) : Offset(along, across);

    // --- Corps de la fiole (dégradé + contour) ---
    final Rect rect = v
        ? Rect.fromLTRB(cc - r, 2, cc + r, length - 2)
        : Rect.fromLTRB(2, cc - r, length - 2, cc + r);
    final RRect capsule = RRect.fromRectAndRadius(rect, Radius.circular(r));
    canvas.drawRRect(
      capsule,
      Paint()
        ..shader = LinearGradient(
          begin: v ? Alignment.centerLeft : Alignment.topCenter,
          end: v ? Alignment.centerRight : Alignment.bottomCenter,
          colors: const [kDialFace1, kDialFace2],
        ).createShader(rect),
    );
    canvas.drawRRect(
      capsule,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.06),
    );

    // --- Graduations le long de la fiole ---
    final Paint tick = Paint()
      ..color = kDialTick.withValues(alpha: 0.9)
      ..strokeWidth = 1.4;
    for (int i = -5; i <= 5; i++) {
      if (i == 0) continue;
      final double a = length / 2 + i * (length * 0.5 - r) / 6;
      final double len = i.abs() == 5 ? r * 0.55 : r * 0.35;
      canvas.drawLine(pt(a, cc - len), pt(a, cc - r * 0.15), tick);
      canvas.drawLine(pt(a, cc + r * 0.15), pt(a, cc + len), tick);
    }

    // --- Zone cible centrale (deux traits qui verdissent) ---
    final Color targetColor = Color.lerp(kDialRing, kLevelGreen, proximity)!;
    final double bubbleR = r * 0.74;
    final double gap = bubbleR * 1.25;
    final Paint target = Paint()
      ..color = targetColor.withValues(alpha: 0.9)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (final double d in [-gap, gap]) {
      canvas.drawLine(
        pt(length / 2 + d, cc - r * 0.72),
        pt(length / 2 + d, cc + r * 0.72),
        target,
      );
    }
    if (proximity > 0) {
      final Paint glow = Paint()
        ..color = kLevelGreen.withValues(alpha: 0.5 * proximity)
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      for (final double d in [-gap, gap]) {
        canvas.drawLine(
          pt(length / 2 + d, cc - r * 0.72),
          pt(length / 2 + d, cc + r * 0.72),
          glow,
        );
      }
    }

    // --- La bulle ---
    final double maxTravel = length / 2 - r - bubbleR - 2;
    final double a =
        length / 2 + bubblePos.clamp(-1.0, 1.0) * (maxTravel > 0 ? maxTravel : 0);
    paintGlossyBubble(canvas, pt(a, cc), bubbleR, proximity);
  }

  @override
  bool shouldRepaint(covariant TubeLevelPainter old) =>
      old.bubblePos != bubblePos ||
      old.proximity != proximity ||
      old.isLevel != isLevel ||
      old.vertical != vertical;
}
