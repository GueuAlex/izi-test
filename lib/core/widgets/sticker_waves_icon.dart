import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Icone « sans contact » : quatre ondes. Le jeu d'icones Fluent n'en a pas.
class StickerWavesIcon extends StatelessWidget {
  const StickerWavesIcon({super.key, this.size = 24, this.color});

  final double size;

  /// Par defaut, la couleur d'icone du contexte
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _WavesPainter(color ?? IconTheme.of(context).color!),
    );
  }
}

class _WavesPainter extends CustomPainter {
  const _WavesPainter(this.color);

  final Color color;

  // Geometrie sur une grille de 24 : arcs concentriques ouverts de 58 degres
  static const _radii = [8.0, 12.0, 16.0, 20.0];
  static const _halfAngle = 29 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 24;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.9 * unit;
    final center = Offset(-1 * unit, size.height / 2);

    for (final radius in _radii) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius * unit),
        -_halfAngle,
        2 * _halfAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_WavesPainter oldDelegate) => oldDelegate.color != color;
}
