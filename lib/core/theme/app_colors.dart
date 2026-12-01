import 'package:flutter/material.dart';

/// Couleurs du theme v2.
/// Source : theme v2 d'IziAdmin (docs/maquettes/refonte-v2.html du depot
/// iziadmin)
abstract final class AppColors {
  // Marque
  static const bordeaux950 = Color(0xFF2B0B0D);

  /// Fond du poste camera, sous l'image : presque noir, teinte bordeaux
  static const nuit = Color(0xFF120A0B);
  static const bordeaux800 = Color(0xFF4B1416);
  static const bordeaux700 = Color(0xFF631B1C);
  static const bordeaux600 = Color(0xFF7E2527);
  static const bordeaux300 = Color(0xFFD8A8A4);
  static const bordeaux100 = Color(0xFFF3E2DF);
  static const bordeaux50 = Color(0xFFFAF1EF);

  // Neutres, legerement teintes bordeaux
  static const craie = Color(0xFFF2EFEE);
  static const carte = Color(0xFFFFFFFF);
  static const trait = Color(0xFFE4DEDC);
  static const traitFort = Color(0xFFCFC6C4);
  static const encre = Color(0xFF1B1315);
  static const encre2 = Color(0xFF5E5356);
  static const encre3 = Color(0xFF93888B);

  /// Voile pose sous une feuille
  static const voile = Color(0x8C1B1315);

  // Etats
  static const succes = Color(0xFF14734A);
  static const succesFond = Color(0xFFDCF1E5);
  static const alerte = Color(0xFFE9A23B);
  static const alerteTexte = Color(0xFF6B3C06);
  static const alerteFond = Color(0xFFFCEBD0);
  static const erreur = Color(0xFFB3271E);
  static const erreurTexte = Color(0xFF7A1810);
  static const erreurFond = Color(0xFFFBE0DC);
}
