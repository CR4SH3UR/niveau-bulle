import 'dart:math' as math;
import 'package:flutter/material.dart';

import 'bubble_level_painter.dart';

/// Vue « ligne d'horizon » (clinomètre) pour le mode Niveau sur la tranche.
///
/// La zone se remplit d'un liquide coloré jusqu'à une ligne qui reste
/// horizontale par rapport au monde : elle pivote donc à l'écran quand le
/// téléphone tourne. Des repères fixes gauche/droite marquent le centre ;
/// quand la ligne s'aligne dessus, c'est de niveau.
///
/// [angleDeg] est l'inclinaison du téléphone (0 = de niveau). [proximity]
/// (0..1) fait virer le liquide au vert à l'approche du niveau.
class HorizonLevelPainter extends CustomPainter {
  HorizonLevelPainter({
    required this.angleDeg,
    required this.proximity,
    required this.isLevel,
  });

  final double angleDeg;
  final double proximity;
  final bool isLevel;

  static const Color _bg = Color(0xFF0E141B);
  static const Color _liquid = Color(0xFF2E6BE6);

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = Offset(size.width / 2, size.height / 2);
    final RRect rr = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(28),
    );

    canvas.save();
    canvas.clipRRect(rr);

    // Fond
    canvas.drawRect(Offset.zero & size, Paint()..color = _bg);

    // Liquide : moitié basse d'un repère tourné pour rester à l'horizontale
    // du monde.
    final Color liquid = Color.lerp(_liquid, kLevelGreen, proximity)!;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angleDeg * math.pi / 180);
    final double big = size.longestSide * 1.5;
    canvas.drawRect(
      Rect.fromLTRB(-big, 0, big, big),
      Paint()..color = liquid.withValues(alpha: 0.92),
    );
    // Ligne d'horizon
    canvas.drawRect(
      Rect.fromLTRB(-big, -1.5, big, 1.5),
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
    canvas.restore();

    // Repères fixes gauche/droite au centre (verdissent au niveau).
    final Color mark =
        Color.lerp(Colors.white.withValues(alpha: 0.55), kLevelGreen, proximity)!;
    final Paint mp = Paint()
      ..color = mark
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(14, c.dy), Offset(42, c.dy), mp);
    canvas.drawLine(Offset(size.width - 42, c.dy), Offset(size.width - 14, c.dy), mp);
    // Petit point central
    canvas.drawCircle(
      c,
      3,
      Paint()..color = Colors.white.withValues(alpha: 0.7),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant HorizonLevelPainter old) =>
      old.angleDeg != angleDeg ||
      old.proximity != proximity ||
      old.isLevel != isLevel;
}
