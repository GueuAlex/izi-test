import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

enum AppButtonVariant {
  /// Action principale : fond bordeaux
  primary,

  /// Action secondaire : contour
  outline,

  /// Action d'appoint : fond bordeaux pale
  soft,
}

/// Bouton du design system v2.
/// Desactive quand [onPressed] est nul.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.leading,
    this.variant = AppButtonVariant.primary,
    this.compact = false,
    this.expand = true,
    this.background,
    this.foreground,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Element place devant le libelle quand [icon] ne suffit pas
  /// (icone dessinee, indicateur d'attente)
  final Widget? leading;
  final AppButtonVariant variant;

  /// Petit format, pour une action dans une ligne ou un bandeau
  final bool compact;

  /// Occupe toute la largeur disponible
  final bool expand;

  /// Couleurs imposees, pour un bouton pose sur un ecran d'etat colore
  final Color? background;
  final Color? foreground;

  Color get _background =>
      background ??
      switch (variant) {
        AppButtonVariant.primary => AppColors.bordeaux700,
        AppButtonVariant.outline => Colors.transparent,
        AppButtonVariant.soft => AppColors.bordeaux100,
      };

  Color get _foreground =>
      foreground ??
      switch (variant) {
        AppButtonVariant.primary => Colors.white,
        AppButtonVariant.outline => AppColors.encre,
        AppButtonVariant.soft => AppColors.bordeaux700,
      };

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final fg = _foreground;
    final radius = compact ? AppRadius.sm : AppRadius.md;

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leading != null || icon != null) ...[
          leading ?? Icon(icon, size: compact ? 16 : 22, color: fg),
          SizedBox(width: compact ? 6 : 10),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.bouton.copyWith(
              color: fg,
              fontSize: compact ? 13 : null,
            ),
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.36,
        child: Material(
          color: _background,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
            side: variant == AppButtonVariant.outline
                ? BorderSide(
                    color: foreground?.withValues(alpha: 0.45) ??
                        AppColors.traitFort,
                    width: 1.5,
                  )
                : BorderSide.none,
          ),
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              height: compact ? 38 : 54,
              width: expand ? double.infinity : null,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 20),
                child: Center(widthFactor: expand ? null : 1, child: content),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
