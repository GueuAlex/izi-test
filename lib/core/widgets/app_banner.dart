import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

enum BannerTone { info, warning, error }

/// Bandeau d'information : dit ce qui se passe et, si besoin, quoi faire.
class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = BannerTone.info,
    this.icon,
    this.action,
  });

  final String message;
  final String? title;
  final BannerTone tone;

  /// Remplace l'icone par defaut du ton
  final IconData? icon;

  /// Action proposee sous le message, en general un `AppButton` compact
  final Widget? action;

  ({Color background, Color foreground, IconData icon}) get _style =>
      switch (tone) {
        BannerTone.info => (
            background: AppColors.bordeaux100,
            foreground: AppColors.bordeaux800,
            icon: FluentIcons.info_24_regular,
          ),
        BannerTone.warning => (
            background: AppColors.alerteFond,
            foreground: AppColors.alerteTexte,
            icon: FluentIcons.warning_24_regular,
          ),
        BannerTone.error => (
            background: AppColors.erreurFond,
            foreground: AppColors.erreurTexte,
            icon: FluentIcons.error_circle_24_regular,
          ),
      };

  @override
  Widget build(BuildContext context) {
    final style = _style;
    final text = AppText.secondaire.copyWith(color: style.foreground);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? style.icon, size: 22, color: style.foreground),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(
                    title!,
                    style: text.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                Text(message, style: text),
                if (action != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  action!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
