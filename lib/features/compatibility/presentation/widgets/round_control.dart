import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Bouton rond, repris du poste de controle d'IziAdmin
class RoundControl extends StatelessWidget {
  const RoundControl({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.selected = false,
    this.onDark = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  /// Allume (lampe) : fond blanc, icone sombre
  final bool selected;

  /// Sur la camera (mode QR) ; sinon sur le fond craie (mode sticker)
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final Color background;
    final Color foreground;
    if (!onDark) {
      background = AppColors.carte;
      foreground = AppColors.encre;
    } else if (selected) {
      background = Colors.white;
      foreground = AppColors.nuit;
    } else {
      background = Colors.white.withValues(alpha: 0.14);
      foreground = Colors.white;
    }
    final line = onDark ? Colors.white.withValues(alpha: 0.2) : AppColors.trait;

    return Semantics(
      button: true,
      selected: selected,
      enabled: onPressed != null,
      label: label,
      // Attenue quand il n'y a rien a declencher
      child: Opacity(
        opacity: onPressed == null ? 0.45 : 1,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: background,
              shape: CircleBorder(
                side: BorderSide(color: line),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                child: SizedBox.square(
                  dimension: 54,
                  child: Icon(icon, color: foreground),
                ),
              ),
            ),
            const SizedBox(height: 6),
            ExcludeSemantics(
              child: Text(
                label,
                style: AppText.corps.copyWith(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: onDark
                      ? Colors.white.withValues(alpha: 0.62)
                      : AppColors.encre3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
