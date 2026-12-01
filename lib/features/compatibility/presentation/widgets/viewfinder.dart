import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Cadre de visee : quatre coins blancs et une ligne qui balaie le centre.
/// Pendant la lecture d'un billet, un indicateur remplace la ligne.
class Viewfinder extends StatefulWidget {
  const Viewfinder({super.key, this.busy = false, this.size = 228});

  final bool busy;
  final double size;

  @override
  State<Viewfinder> createState() => _ViewfinderState();
}

class _ViewfinderState extends State<Viewfinder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _sweep
        ..stop()
        ..value = 0.5;
    } else if (!_sweep.isAnimating) {
      _sweep.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _CornersPainter())),
          if (widget.busy)
            const Center(
              child: SizedBox.square(
                dimension: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: Colors.white,
                ),
              ),
            )
          else
            AnimatedBuilder(
              animation: _sweep,
              builder: (context, child) => Positioned(
                left: 18,
                right: 18,
                top: size * (0.3 + 0.32 * _sweep.value),
                child: child!,
              ),
              child: Container(
                height: 2,
                decoration: BoxDecoration(
                  color: AppColors.bordeaux300,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.bordeaux300.withValues(alpha: 0.8),
                      blurRadius: 14,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CornersPainter extends CustomPainter {
  const _CornersPainter();

  static const _arm = 46.0;
  static const _radius = 22.0;
  static const _stroke = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke
      ..strokeCap = StrokeCap.round;
    const h = _stroke / 2;
    final w = size.width - h;
    final b = size.height - h;

    Path corner(double x, double y, double dx, double dy) => Path()
      ..moveTo(x, y + dy * _arm)
      ..lineTo(x, y + dy * _radius)
      ..arcToPoint(
        Offset(x + dx * _radius, y),
        radius: const Radius.circular(_radius),
        clockwise: dx * dy > 0,
      )
      ..lineTo(x + dx * _arm, y);

    canvas
      ..drawPath(corner(h, h, 1, 1), paint)
      ..drawPath(corner(w, h, -1, 1), paint)
      ..drawPath(corner(h, b, 1, -1), paint)
      ..drawPath(corner(w, b, -1, -1), paint);
  }

  @override
  bool shouldRepaint(_CornersPainter oldDelegate) => false;
}
