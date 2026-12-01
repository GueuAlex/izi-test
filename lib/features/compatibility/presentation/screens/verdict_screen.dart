import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/system_bars.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/link_text_button.dart';
import '../../../../core/widgets/page_frame.dart';
import '../../../../core/widgets/tone_palette.dart';
import '../../application/test_flow_controller.dart';
import '../../application/test_results.dart';
import '../../application/verdict.dart';
import '../../application/verdict_details.dart';
import '../widgets/seal.dart';

/// Resultat en couleur pleine, detail, conseils et envoi par WhatsApp
class VerdictScreen extends ConsumerWidget {
  const VerdictScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(testFlowProvider);
    final controller = ref.read(testFlowProvider.notifier);
    final verdict = controller.verdict;
    final results = state.results;
    final palette = TonePalette.of(switch (verdict.level) {
      VerdictLevel.green => ScreenTone.success,
      VerdictLevel.amber => ScreenTone.warning,
      VerdictLevel.red => ScreenTone.error,
    });
    final icon = switch (verdict.level) {
      VerdictLevel.green => FluentIcons.checkmark_24_regular,
      VerdictLevel.red => FluentIcons.dismiss_24_regular,
      VerdictLevel.amber => results.stickers == StickerReader.absent
          ? FluentIcons.qr_code_24_regular
          : FluentIcons.warning_24_regular,
    };
    // Bouton d'envoi : blanc sur vert et rouge, fonce sur ambre
    final amber = verdict.level == VerdictLevel.amber;
    final device = [
      results.system.model,
      results.system.label,
      'réf. ${state.reference}',
    ].where((part) => part.isNotEmpty).join(' · ');

    Future<void> send() async {
      final opened = await controller.sendResult();
      if (opened || !context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'WhatsApp ne s’est pas ouvert : le message est copié, '
            'collez-le dans WhatsApp.',
          ),
        ),
      );
    }

    return SystemBarsStyle(
      onDarkBackground: !amber,
      child: PageFrame(
        background: palette.background,
        content: [
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: Seal(
              background: palette.surface,
              border: palette.line,
              child: Icon(icon, size: 48, color: palette.foreground),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  verdict.title,
                  style: AppText.d1.copyWith(
                    fontSize: 40,
                    color: palette.foreground,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                verdict.sentence,
                style: AppText.corps.copyWith(
                  fontSize: 15.5,
                  color: palette.secondary,
                ),
              ),
            ],
          ),
          if (verdict.level != VerdictLevel.red)
            _DetailCard(details: verdictDetails(results), palette: palette),
          for (final advice in verdict.advice)
            _Advice(text: advice, palette: palette),
        ],
        actions: [
          AppButton(
            label: 'Envoyer mon résultat',
            icon: FluentIcons.send_24_regular,
            background: amber ? palette.foreground : AppColors.carte,
            foreground: amber ? AppColors.carte : palette.background,
            onPressed: send,
          ),
          Text(
            device,
            textAlign: TextAlign.center,
            style: AppText.mention.copyWith(color: palette.tertiary),
          ),
          LinkTextButton(
            label: 'Refaire le test',
            color: palette.foreground,
            onPressed: controller.restart,
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.details, required this.palette});

  final List<VerdictDetail> details;
  final TonePalette palette;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          children: [
            for (var i = 0; i < details.length; i++)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  border: i == 0
                      ? null
                      : Border(top: BorderSide(color: palette.line)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        details[i].label,
                        style: AppText.corps.copyWith(
                          fontWeight: FontWeight.w700,
                          color: palette.foreground,
                        ),
                      ),
                    ),
                    Text(
                      details[i].value,
                      style: AppText.secondaire.copyWith(
                        color: palette.secondary,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Advice extends StatelessWidget {
  const _Advice({required this.text, required this.palette});

  final String text;
  final TonePalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(FluentIcons.info_24_regular, size: 22, color: palette.foreground),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppText.secondaire.copyWith(color: palette.foreground),
            ),
          ),
        ],
      ),
    );
  }
}
