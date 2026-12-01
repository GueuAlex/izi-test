import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Familles de polices embarquees, declarees dans pubspec.yaml
abstract final class AppFonts {
  /// Titres et compteurs
  static const titre = 'BricolageGrotesque';

  /// Texte courant et boutons
  static const texte = 'HankenGrotesk';

  /// Codes de billets et identifiants de stickers
  static const code = 'JetBrainsMono';
}

/// Echelle typographique du theme v2
abstract final class AppText {
  /// Grand titre d'ecran
  static const d1 = TextStyle(
    fontFamily: AppFonts.titre,
    fontSize: 34,
    height: 1.02,
    fontWeight: FontWeight.w800,
    letterSpacing: -1,
    color: AppColors.encre,
  );

  /// Titre de section ou d'etat
  static const d2 = TextStyle(
    fontFamily: AppFonts.titre,
    fontSize: 24,
    height: 1.08,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    color: AppColors.encre,
  );

  /// Titre de carte ou de ligne
  static const d3 = TextStyle(
    fontFamily: AppFonts.titre,
    fontSize: 17.5,
    height: 1.18,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: AppColors.encre,
  );

  /// Compteur du poste d'encodage
  static const compteur = TextStyle(
    fontFamily: AppFonts.titre,
    fontSize: 128,
    height: 0.86,
    fontWeight: FontWeight.w800,
    letterSpacing: -7.5,
    color: AppColors.encre,
  );

  /// Texte courant
  static const corps = TextStyle(
    fontFamily: AppFonts.texte,
    fontSize: 14,
    height: 1.38,
    fontWeight: FontWeight.w400,
    color: AppColors.encre,
  );

  /// Texte secondaire
  static const secondaire = TextStyle(
    fontFamily: AppFonts.texte,
    fontSize: 12.5,
    height: 1.38,
    fontWeight: FontWeight.w400,
    color: AppColors.encre2,
  );

  /// Mention discrete
  static const mention = TextStyle(
    fontFamily: AppFonts.texte,
    fontSize: 11,
    height: 1.38,
    fontWeight: FontWeight.w400,
    color: AppColors.encre3,
  );

  /// Etiquette en capitales (a afficher via `AppLabel`)
  static const etiquette = TextStyle(
    fontFamily: AppFonts.texte,
    fontSize: 10.5,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.05,
    color: AppColors.encre3,
  );

  /// Libelle de bouton
  static const bouton = TextStyle(
    fontFamily: AppFonts.texte,
    fontSize: 15.5,
    height: 1.2,
    fontWeight: FontWeight.w700,
    color: AppColors.encre,
  );

  /// Code de billet, identifiant de sticker
  static const code = TextStyle(
    fontFamily: AppFonts.code,
    fontSize: 12.5,
    height: 1.38,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.4,
    color: AppColors.encre,
  );
}
