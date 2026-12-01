import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/link_text_button.dart';
import '../../../../core/widgets/page_frame.dart';
import '../../application/test_flow_controller.dart';
import '../widgets/answer_row.dart';
import '../widgets/screen_header.dart';
import '../widgets/seal.dart';

/// Son « entree validee » et vibration : le benevole dit ce qu'il a percu
class FeedbackScreen extends ConsumerWidget {
  const FeedbackScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(testFlowProvider);
    final controller = ref.read(testFlowProvider.notifier);

    return PageFrame(
      content: [
        ScreenHeader(title: 'Son et vibration', onBack: controller.back),
        Column(
          children: [
            const Seal(
              background: AppColors.bordeaux100,
              child: Icon(
                FluentIcons.speaker_2_24_regular,
                size: 44,
                color: AppColors.bordeaux700,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Le téléphone vient de jouer le son « entrée validée » et de '
              'vibrer.',
              textAlign: TextAlign.center,
              style: AppText.secondaire.copyWith(fontSize: 15),
            ),
          ],
        ),
        AnswerRow(
          question: 'Avez-vous entendu le son ?',
          value: state.sound,
          onAnswer: (heard) => controller.answerSound(heard: heard),
        ),
        AnswerRow(
          question: 'Avez-vous senti la vibration ?',
          value: state.vibration,
          onAnswer: (felt) => controller.answerVibration(felt: felt),
        ),
        LinkTextButton(label: 'Rejouer', onPressed: controller.replayFeedback),
      ],
      actions: [
        AppButton(
          label: 'Voir le résultat',
          onPressed: state.feedbackAnswered ? controller.showVerdict : null,
        ),
      ],
    );
  }
}
