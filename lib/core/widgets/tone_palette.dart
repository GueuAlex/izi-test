import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Ton d'un ecran d'etat plein ecran : l'ecran entier en prend la couleur
enum ScreenTone { neutral, success, warning, error }

/// Couleurs d'un ecran d'etat pour un ton donne
@immutable
class TonePalette {
  const TonePalette({
    required this.background,
    required this.foreground,
    required this.secondary,
    required this.tertiary,
    required this.surface,
    required this.line,
    required this.progress,
  });

  factory TonePalette.of(ScreenTone tone) => switch (tone) {
        ScreenTone.neutral => const TonePalette(
            background: AppColors.craie,
            foreground: AppColors.encre,
            secondary: AppColors.encre2,
            tertiary: AppColors.encre3,
            surface: AppColors.carte,
            line: AppColors.traitFort,
            progress: AppColors.bordeaux700,
          ),
        ScreenTone.success => const TonePalette(
            background: AppColors.succes,
            foreground: Colors.white,
            secondary: Color(0xD6FFFFFF),
            tertiary: Color(0xA8FFFFFF),
            surface: Color(0x26FFFFFF),
            line: Color(0x6BFFFFFF),
            progress: Colors.white,
          ),
        ScreenTone.warning => const TonePalette(
            background: AppColors.alerte,
            foreground: Color(0xFF2A1702),
            secondary: Color(0xCC2A1702),
            tertiary: Color(0x9E2A1702),
            surface: Color(0x4DFFFFFF),
            line: Color(0x612A1702),
            progress: Color(0xFF2A1702),
          ),
        ScreenTone.error => const TonePalette(
            background: AppColors.erreur,
            foreground: Colors.white,
            secondary: Color(0xDBFFFFFF),
            tertiary: Color(0xADFFFFFF),
            surface: Color(0x26FFFFFF),
            line: Color(0x73FFFFFF),
            progress: Colors.white,
          ),
      };

  final Color background;
  final Color foreground;
  final Color secondary;
  final Color tertiary;
  final Color surface;
  final Color line;
  final Color progress;
}
