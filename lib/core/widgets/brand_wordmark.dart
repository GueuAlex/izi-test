import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Nom de l'application : « izi » en encre, « admin » en bordeaux.
/// Sur fond sombre, « izi » passe en blanc et « admin » en bordeaux pale.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.size = 21, this.onDark = false});

  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: 'izi',
        children: [
          TextSpan(
            text: 'admin',
            style: TextStyle(
              color: onDark ? AppColors.bordeaux300 : AppColors.bordeaux700,
            ),
          ),
        ],
      ),
      style: TextStyle(
        fontFamily: AppFonts.titre,
        fontSize: size,
        height: 1.1,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.04 * size,
        color: onDark ? Colors.white : AppColors.encre,
      ),
      semanticsLabel: 'IziAdmin',
    );
  }
}
