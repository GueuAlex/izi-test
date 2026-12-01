import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/device/app_settings.dart';
import '../../../../core/widgets/app_banner.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/link_text_button.dart';
import '../../../../core/widgets/page_frame.dart';
import '../../application/test_flow_controller.dart';
import '../../application/test_results.dart';
import '../widgets/numbered_steps.dart';
import '../widgets/screen_header.dart';

/// Camera refusee, absente ou en erreur : comment reessayer
class CameraProblemScreen extends ConsumerWidget {
  const CameraProblemScreen({super.key});

  static const _deniedSteps = [
    (
      title: 'Touchez « Ouvrir les réglages »',
      detail: 'Les réglages de l’application s’ouvrent',
    ),
    (title: 'Autorisations › Caméra', detail: 'Choisissez « Autoriser »'),
    (title: 'Revenez ici', detail: 'Puis touchez « Réessayer »'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outcome = ref.watch(testFlowProvider.select((s) => s.camera.outcome));
    final controller = ref.read(testFlowProvider.notifier);
    final denied = outcome == CameraOutcome.denied;

    return PageFrame(
      content: [
        ScreenHeader(title: 'Caméra', onBack: controller.back),
        AppBanner(
          tone: BannerTone.error,
          icon: FluentIcons.camera_24_regular,
          title: switch (outcome) {
            CameraOutcome.denied => 'Caméra refusée.',
            CameraOutcome.missing => 'Aucune caméra arrière trouvée.',
            _ => 'La caméra ne s’est pas ouverte.',
          },
          message: switch (outcome) {
            CameraOutcome.denied => 'Sans caméra, le téléphone ne peut pas '
                'lire les QR codes au poste.',
            CameraOutcome.missing => 'Le contrôle des entrées a besoin de la '
                'caméra arrière pour lire les QR codes.',
            _ => 'Fermez les autres applications qui utilisent la caméra, '
                'puis réessayez.',
          },
        ),
        if (denied) const NumberedSteps(steps: _deniedSteps),
      ],
      actions: [
        if (denied)
          AppButton(
            label: 'Ouvrir les réglages',
            icon: FluentIcons.settings_24_regular,
            variant: AppButtonVariant.outline,
            onPressed: ref.read(openAppSettingsProvider),
          ),
        AppButton(
          label: 'Réessayer',
          icon: FluentIcons.arrow_counterclockwise_24_regular,
          onPressed: controller.openCamera,
        ),
        LinkTextButton(
          label: 'Continuer sans caméra',
          onPressed: controller.skipCamera,
        ),
      ],
    );
  }
}
