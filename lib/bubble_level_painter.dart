import 'dart:math' as math;
import 'package:flutter/material.dart';

// Palette partagée par les deux niveaux (œil-de-bœuf et fiole).
const Color kBubbleAmber = Color(0xFFFFC94D);
const Color kLevelGreen = Color(0xFF24E070);
const Color kDialFace1 = Color(0xFF141B22);
const Color kDialFace2 = Color(0xFF090C10);
const Color kDialRing = Color(0xFF2A333D);
const Color kDialTick = Color(0xFF3A4650);

/// Dessine une bulle vitrée (halo, dégradé, contour, reflet) à [pos].
/// [proximity] (0..1) fait virer la couleur de l'ambre au vert.
void paintGlossyBubble(
  Canvas canvas,
  Offset pos,
  double radius,
  double proximity,
) {
  final Color accent = Color.lerp(kBubbleAmber, kLevelGreen, proximity)!;

  // Halo lumineux
  canvas.drawCircle(
    pos,
    radius * 1.6,
    Paint()
      ..color = accent.withValues(alpha: 0.22 + 0.35 * proximity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20),
  );
  // Corps (dégradé, lumière en haut à gauche)
  canvas.drawCircle(
    pos,
    radius,
    Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.4),
        colors: [
          Color.lerp(Colors.white, accent, 0.35)!,
          accent,
          accent.withValues(alpha: 0.85),
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(Rect.fromCircle(center: pos, radius: radius)),
  );
  // Contour
  canvas.drawCircle(
    pos,
    radius,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Colors.white.withValues(alpha: 0.28),
  );
  // Reflet
  canvas.drawCircle(
    pos + Offset(-radius * 0.32, -radius * 0.36),
    radius * 0.22,
    Paint()..color = Colors.white.withValues(alpha: 0.55),
  );
}

/// Cadran « œil-de-bœuf » d'un niveau à bulle : biseau, anneaux de repère,
/// graduations, réticule, zone cible et la bulle.
///
/// [bubble] est la position normalisée de la bulle dans [-1, 1] (repère écran,
/// y vers le bas). [proximity] vaut 1 quand la surface est de niveau et 0
/// au-delà d'un seuil ; il pilote le passage progressif de l'ambre au vert.
class BubbleLevelPainter extends CustomPainter {
  BubbleLevelPainter({
    required this.bubble,
    required this.proximity,
    required this.isLevel,
  });

  final Offset bubble;
  final double proximity;
  final bool isLevel;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = Offset(size.width / 2, size.height / 2);
    final double r = size.width / 2;
    final double face = r - 6;
    final double bubbleR = face * 0.16;

    // --- Fond du cadran (dégradé radial) ---
    final Paint facePaint = Paint()
      ..shader = const RadialGradient(
        colors: [kDialFace1, kDialFace2],
      ).createShader(Rect.fromCircle(center: c, radius: face));
    canvas.drawCircle(c, face, facePaint);

    // --- Biseau extérieur ---
    final Paint bezel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..shader = const SweepGradient(
        colors: [Color(0xFF1B2129), Color(0xFF33414D), Color(0xFF1B2129)],
        stops: [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: c, radius: face));
    canvas.drawCircle(c, face, bezel);

    // --- Anneaux de repère concentriques ---
    final Paint guide = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = kDialRing.withValues(alpha: 0.5);
    for (final double f in const [0.35, 0.68]) {
      canvas.drawCircle(c, face * f, guide);
    }

    // --- Graduations (tous les 5°, majeures aux 4 points cardinaux) ---
    final Paint minorTick = Paint()
      ..color = kDialTick
      ..strokeWidth = 1.2;
    final Paint majorTick = Paint()
      ..color = kDialTick.withValues(alpha: 0.95)
      ..strokeWidth = 2;
    final double tickOuter = face - 14;
    for (int i = 0; i < 72; i++) {
      final double a = i * (math.pi / 36);
      final bool major = i % 18 == 0;
      final double len = major ? 12 : 6;
      final Offset dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(
        c + dir * tickOuter,
        c + dir * (tickOuter - len),
        major ? majorTick : minorTick,
      );
    }

    // --- Réticule (avec un vide central) ---
    final Paint cross = Paint()
      ..color = kDialRing.withValues(alpha: 0.65)
      ..strokeWidth = 1.2;
    final double gap = face * 0.14;
    canvas.drawLine(Offset(c.dx - face, c.dy), Offset(c.dx - gap, c.dy), cross);
    canvas.drawLine(Offset(c.dx + gap, c.dy), Offset(c.dx + face, c.dy), cross);
    canvas.drawLine(Offset(c.dx, c.dy - face), Offset(c.dx, c.dy - gap), cross);
    canvas.drawLine(Offset(c.dx, c.dy + gap), Offset(c.dx, c.dy + face), cross);

    // --- Zone cible centrale (verdit quand on approche du niveau) ---
    final Color targetColor = Color.lerp(kDialRing, kLevelGreen, proximity)!;
    canvas.drawCircle(
      c,
      bubbleR * 1.4,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = targetColor.withValues(alpha: 0.85),
    );
    if (proximity > 0) {
      canvas.drawCircle(
        c,
        bubbleR * 1.4,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = kLevelGreen.withValues(alpha: 0.5 * proximity)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }

    // --- La bulle ---
    final double maxTravel = face - bubbleR - 6;
    paintGlossyBubble(canvas, c + bubble * maxTravel, bubbleR, proximity);
  }

  @override
  bool shouldRepaint(covariant BubbleLevelPainter old) =>
      old.bubble != bubble ||
      old.proximity != proximity ||
      old.isLevel != isLevel;
}
