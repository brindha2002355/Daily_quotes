
import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class StarsPainter extends CustomPainter {
  final List<Offset> stars;
  StarsPainter(this.stars);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.3);
    for (final star in stars) {
      canvas.drawCircle(
        Offset(star.dx * size.width, star.dy * size.height),
        1.2,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

List<Offset> generateStars(int count) {
  final rand = math.Random(42);
  return List.generate(count, (_) => Offset(rand.nextDouble(), rand.nextDouble()));
}
