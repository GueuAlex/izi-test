/// Echelle d'espacements du theme v2
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  /// Marge laterale des ecrans
  static const double page = xl;
}

/// Rayons d'angle du theme v2
abstract final class AppRadius {
  /// Petits elements : bouton icone, bandeau, bouton compact
  static const double sm = 12;

  /// Boutons, cartes, tuiles
  static const double md = 18;

  /// Feuilles et grandes zones
  static const double lg = 28;

  /// Pastilles
  static const double pill = 999;
}
