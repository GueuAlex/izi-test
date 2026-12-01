import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/config/test_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/brand_wordmark.dart';

/// En-tete de l'accueil : marque IziAdmin sur un halo bordeaux
class BrandHalo extends StatelessWidget {
  const BrandHalo({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        height: 168,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, 1.4),
            radius: 1.1,
            colors: [AppColors.bordeaux600, AppColors.bordeaux950],
          ),
        ),
        child: Stack(
          children: [
            // Carre arrondi en filigrane, comme sur la page web
            Positioned(
              right: -30,
              top: -26,
              child: Transform.rotate(
                angle: 14 * math.pi / 180,
                child: Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.07),
                      width: 14,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const BrandWordmark(size: 34, onDark: true),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Test de compatibilité · ${TestConfig.event}',
                    style: AppText.corps.copyWith(
                      fontSize: 13.5,
                      color: Colors.white.withValues(alpha: 0.78),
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
