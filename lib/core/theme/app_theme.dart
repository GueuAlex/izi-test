import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Theme Material construit a partir des tokens v2
abstract final class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.bordeaux700,
    ).copyWith(
      primary: AppColors.bordeaux700,
      onPrimary: Colors.white,
      primaryContainer: AppColors.bordeaux100,
      onPrimaryContainer: AppColors.bordeaux800,
      secondary: AppColors.bordeaux800,
      onSecondary: Colors.white,
      surface: AppColors.carte,
      onSurface: AppColors.encre,
      onSurfaceVariant: AppColors.encre2,
      outline: AppColors.traitFort,
      outlineVariant: AppColors.trait,
      error: AppColors.erreur,
      onError: Colors.white,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: AppFonts.texte,
    );

    return base.copyWith(
      primaryColor: AppColors.bordeaux700,
      scaffoldBackgroundColor: AppColors.craie,
      dividerColor: AppColors.trait,
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.encre,
        displayColor: AppColors.encre,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.craie,
        foregroundColor: AppColors.encre,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.bordeaux700,
      ),
      // Message bref en bas d'ecran, sur fond d'encre
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.encre,
        contentTextStyle: AppText.corps.copyWith(
          fontSize: 13.5,
          color: Colors.white,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
    );
  }
}
