import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/test_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/link_text_button.dart';
import '../../../../core/widgets/page_frame.dart';
import '../../application/test_flow_controller.dart';
import '../widgets/seal.dart';

/// Delai de lecture du QR code depasse
class QrNotReadScreen extends ConsumerWidget {
  const QrNotReadScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(testFlowProvider.notifier);

    return PageFrame(
      content: [
        const SizedBox(height: AppSpacing.sm),
        const Align(
          alignment: Alignment.centerLeft,
          child: Seal(
            background: AppColors.alerteFond,
            child: Icon(
              FluentIcons.qr_code_24_regular,
              size: 44,
              color: AppColors.alerteTexte,
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('QR code non lu', style: AppText.d2),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Le QR code de test n’a pas été lu en '
              '${TestConfig.qrTimeout.inSeconds} secondes. Vérifiez qu’il '
              'est bien éclairé et net à l’écran, tenez le téléphone à 20 cm '
              'environ, puis réessayez.',
              style: AppText.secondaire.copyWith(fontSize: 15),
            ),
          ],
        ),
      ],
      actions: [
        AppButton(
          label: 'Réessayer',
          icon: FluentIcons.arrow_counterclockwise_24_regular,
          onPressed: controller.openCamera,
        ),
        LinkTextButton(
          label: 'Continuer sans réussir',
          onPressed: controller.giveUpQr,
        ),
      ],
    );
  }
}
