import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Barre de titre d'un ecran du parcours, avec retour
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onBack,
          tooltip: 'Retour',
          style: IconButton.styleFrom(
            backgroundColor: AppColors.carte,
            foregroundColor: AppColors.encre,
          ),
          icon: const Icon(FluentIcons.arrow_left_24_regular),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(title, style: AppText.d2.copyWith(fontSize: 21)),
        ),
      ],
    );
  }
}
