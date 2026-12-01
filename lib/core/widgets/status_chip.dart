import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

enum StatusTone { neutral, success, warning, error, brand, solid }

/// Pastille d'etat : « Vendu », « Lecture active », « 42 / 100 »…
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    this.tone = StatusTone.neutral,
    this.icon,
    this.showDot = false,
  });

  final String label;
  final StatusTone tone;
  final IconData? icon;

  /// Affiche un point de couleur devant le libelle
  final bool showDot;

  ({Color background, Color foreground}) get _colors => switch (tone) {
        StatusTone.neutral => (
            background: AppColors.carte,
            foreground: AppColors.encre2,
          ),
        StatusTone.success => (
            background: AppColors.succesFond,
            foreground: AppColors.succes,
          ),
        StatusTone.warning => (
            background: AppColors.alerteFond,
            foreground: AppColors.alerteTexte,
          ),
        StatusTone.error => (
            background: AppColors.erreurFond,
            foreground: AppColors.erreur,
          ),
        StatusTone.brand => (
            background: AppColors.bordeaux100,
            foreground: AppColors.bordeaux700,
          ),
        StatusTone.solid => (
            background: AppColors.encre,
            foreground: AppColors.craie,
          ),
      };

  @override
  Widget build(BuildContext context) {
    final colors = _colors;
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: tone == StatusTone.neutral
            ? Border.all(color: AppColors.trait)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: colors.foreground,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          if (icon != null) ...[
            Icon(icon, size: 16, color: colors.foreground),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            maxLines: 1,
            style: AppText.corps.copyWith(
              fontSize: 11.5,
              height: 1.1,
              fontWeight: FontWeight.w700,
              color: colors.foreground,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
