import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_banner.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/link_text_button.dart';
import '../../../../core/widgets/page_frame.dart';
import '../../../../core/widgets/progress_track.dart';
import '../../application/test_flow_controller.dart';
import '../../application/test_flow_state.dart';
import '../../application/test_results.dart';
import '../../application/test_steps.dart';
import '../widgets/step_row.dart';

/// « Tests en cours » : les cinq tests et la prochaine action
class StepsScreen extends ConsumerWidget {
  const StepsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(testFlowProvider);
    final controller = ref.read(testFlowProvider.notifier);
    final lines = stepLines(state);
    final (:done, :total) = progress(state);

    return PageFrame(
      content: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Tests en cours',
                style: AppText.d2.copyWith(fontSize: 21),
              ),
            ),
            Text(
              '$done / $total',
              style: AppText.corps.copyWith(
                color: AppColors.encre2,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        ProgressTrack(value: done / total, color: AppColors.bordeaux700),
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.carte,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xs,
            ),
            child: Column(
              children: [
                for (var i = 0; i < lines.length; i++)
                  StepRow(line: lines[i], divider: i < lines.length - 1),
              ],
            ),
          ),
        ),
      ],
      actions: [
        if (state.stickers == StickerReader.off)
          const AppBanner(
            message: 'Votre téléphone sait lire les billets stickers. La '
                'fonction est coupée : nous l’activerons avec vous le jour de '
                'l’événement, rien à faire maintenant.',
          ),
        ...switch (state.next) {
          NextStep.camera => [
              const AppBanner(
                message: 'Le téléphone va demander l’accès à la caméra : '
                    'touchez « Autoriser ». Elle sert seulement au test et '
                    's’éteint juste après.',
              ),
              AppButton(
                label: 'Tester la caméra',
                icon: FluentIcons.camera_24_regular,
                onPressed: controller.openCamera,
              ),
            ],
          NextStep.qr => [
              AppButton(
                label: 'Lire le QR code de test',
                icon: FluentIcons.qr_code_24_regular,
                onPressed: controller.openCamera,
              ),
              LinkTextButton(
                label: 'Je n’ai pas d’autre écran',
                onPressed: controller.skipQr,
              ),
            ],
          NextStep.feedback => [
              const AppBanner(
                icon: FluentIcons.speaker_2_24_regular,
                message: 'Montez le volume : le téléphone va jouer le son '
                    '« entrée validée » et vibrer, comme au poste de '
                    'contrôle.',
              ),
              AppButton(
                label: 'Tester le son et la vibration',
                icon: FluentIcons.speaker_2_24_regular,
                onPressed: controller.testFeedback,
              ),
            ],
          NextStep.done => [
              AppButton(
                label: 'Voir le résultat',
                onPressed: controller.showVerdict,
              ),
            ],
        },
      ],
    );
  }
}
