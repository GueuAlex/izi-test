/// Reglages du test : a relire avant chaque diffusion de l'APK
abstract final class TestConfig {
  /// Date de l'evenement, citee dans les textes
  static const event = '13 décembre';

  /// Contenu du QR code de test, le meme que celui de la page web et de
  /// l'affiche des benevoles. Il ne ressemble a aucun vrai billet.
  static const qrContent = 'IZIADMIN-TEST-TELEPHONE-2026';

  /// Numero WhatsApp de coordination, chiffres seuls au format
  /// international. Vide : WhatsApp laisse choisir la discussion.
  static const whatsapp = '2250789062079';

  /// Temps laisse pour lire le QR code de test
  static const qrTimeout = Duration(seconds: 45);

  /// Version minimale d'Android pour IziAdmin (minSdk 26)
  static const androidMin = 8;
}
