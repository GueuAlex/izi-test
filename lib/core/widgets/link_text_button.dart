import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Action discrete sous les boutons : « Rejouer », « Continuer sans… »
class LinkTextButton extends StatelessWidget {
  const LinkTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppColors.bordeaux700,
  });

  final String label;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: color,
          minimumSize: const Size(48, 44),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: AppText.bouton.copyWith(fontSize: 14.5, color: color),
        ),
      ),
    );
  }
}
