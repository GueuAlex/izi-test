import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';

/// Question fermee : « Avez-vous entendu le son ? » Oui / Non
class AnswerRow extends StatelessWidget {
  const AnswerRow({
    super.key,
    required this.question,
    required this.value,
    required this.onAnswer,
  });

  final String question;

  /// Reponse donnee, nulle tant qu'il n'y en a pas
  final bool? value;
  final ValueChanged<bool> onAnswer;

  @override
  Widget build(BuildContext context) {
    Widget choice(String label, bool answer) {
      final selected = value == answer;
      return Expanded(
        child: Semantics(
          selected: selected,
          child: AppButton(
            label: label,
            variant: AppButtonVariant.outline,
            background: selected ? AppColors.encre : null,
            foreground: selected ? AppColors.craie : null,
            onPressed: () => onAnswer(answer),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question, style: AppText.d3),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            choice('Oui', true),
            const SizedBox(width: AppSpacing.sm),
            choice('Non', false),
          ],
        ),
      ],
    );
  }
}
