import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_banner.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/page_frame.dart';
import '../../application/test_flow_controller.dart';
import '../widgets/brand_halo.dart';

/// Accueil : nom du benevole, puis « Lancer les tests ».
/// Le [StatefulWidget] ne possede que le controleur du champ.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  late final _name = TextEditingController(
    text: ref.read(testFlowProvider).name,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _start() {
    FocusScope.of(context).unfocus();
    ref.read(testFlowProvider.notifier).start(_name.text);
  }

  @override
  Widget build(BuildContext context) {
    final nameError = ref.watch(testFlowProvider.select((s) => s.nameError));

    return PageFrame(
      content: [
        const BrandHalo(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Votre téléphone peut-il contrôler les entrées ?',
              style: AppText.d2,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Deux minutes. Rien n’est envoyé sans vous : le résultat part '
              'seulement quand vous le décidez.',
              style: AppText.corps.copyWith(color: AppText.secondaire.color),
            ),
          ],
        ),
        AppTextField(
          controller: _name,
          label: 'Votre prénom et votre nom',
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.name],
          onSubmitted: (_) => _start(),
        ),
        if (nameError)
          const AppBanner(
            tone: BannerTone.error,
            message:
                'Indiquez votre nom : il permet de reconnaître votre résultat.',
          ),
        const AppBanner(
          icon: FluentIcons.qr_code_24_regular,
          message: 'Gardez le QR code de test à portée : sur l’affiche des '
              'bénévoles, ou ouvert sur un autre écran.',
        ),
      ],
      actions: [
        AppButton(
          label: 'Lancer les tests',
          icon: FluentIcons.checkmark_24_regular,
          onPressed: _start,
        ),
      ],
    );
  }
}
