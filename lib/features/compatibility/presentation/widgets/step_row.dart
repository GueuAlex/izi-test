import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/sticker_waves_icon.dart';
import '../../application/test_steps.dart';

/// Ligne de la liste des tests : bulle d'icone, titre, detail, pastille
class StepRow extends StatelessWidget {
  const StepRow({super.key, required this.line, this.divider = true});

  final StepLine line;

  /// Trait sous la ligne
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (line.status) {
      StepStatus.ok => (AppColors.succesFond, AppColors.succes),
      StepStatus.warning => (AppColors.alerteFond, AppColors.alerteTexte),
      StepStatus.error => (AppColors.erreurFond, AppColors.erreur),
      _ => (AppColors.bordeaux100, AppColors.bordeaux700),
    };
    final chipTone = switch (line.status) {
      StepStatus.ok => StatusTone.success,
      StepStatus.warning => StatusTone.warning,
      StepStatus.error => StatusTone.error,
      _ => StatusTone.brand,
    };

    return Opacity(
      opacity: line.status == StepStatus.waiting ? 0.5 : 1,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          border: divider
              ? const Border(bottom: BorderSide(color: AppColors.trait))
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Center(child: StepIcon(line.kind, color: foreground)),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(line.title, style: AppText.d3.copyWith(fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(
                    line.detail,
                    style: AppText.secondaire.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            if (line.chip.isNotEmpty) ...[
              const SizedBox(width: AppSpacing.sm),
              StatusChip(
                label: line.chip,
                tone: chipTone,
                icon: line.status == StepStatus.ok
                    ? FluentIcons.checkmark_16_regular
                    : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Icone d'un test
class StepIcon extends StatelessWidget {
  const StepIcon(this.kind, {super.key, this.color, this.size = 22});

  final StepKind kind;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (kind == StepKind.stickers) {
      return StickerWavesIcon(size: size, color: color);
    }
    return Icon(
      switch (kind) {
        StepKind.system => FluentIcons.phone_24_regular,
        StepKind.camera => FluentIcons.camera_24_regular,
        StepKind.qr => FluentIcons.qr_code_24_regular,
        StepKind.feedback => FluentIcons.speaker_2_24_regular,
        StepKind.stickers => FluentIcons.phone_24_regular,
      },
      size: size,
      color: color,
    );
  }
}
