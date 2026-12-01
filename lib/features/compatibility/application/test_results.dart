import 'package:flutter/foundation.dart';

import '../../../core/config/test_config.dart';

/// Systeme du telephone teste
@immutable
class DeviceSystem {
  const DeviceSystem({
    required this.version,
    required this.major,
    required this.model,
  });

  /// Version d'Android telle que le telephone l'affiche : « 14 », « 8.1 »
  final String version;

  /// Version majeure, nulle si le telephone ne l'a pas donnee
  final int? major;

  /// Marque et modele : « Samsung SM-A165F »
  final String model;

  /// Version inconnue : on laisse passer, le jour J tranchera
  bool get compatible => major == null || major! >= TestConfig.androidMin;

  /// « Android 14 »
  String get label => version.isEmpty ? 'Android' : 'Android $version';
}

/// Resultat de l'ouverture de la camera arriere
enum CameraOutcome {
  notTested,
  ok,

  /// Le benevole a refuse l'autorisation
  denied,

  /// Pas de camera arriere utilisable
  missing,

  /// La camera n'a pas pu s'ouvrir
  failed,
}

@immutable
class CameraResult {
  const CameraResult({
    this.outcome = CameraOutcome.notTested,
    this.resolution = '',
    this.torch = false,
  });

  final CameraOutcome outcome;

  /// « 1920 × 1080 », vide si inconnue
  final String resolution;

  /// La camera a une lampe
  final bool torch;
}

enum QrOutcome { notTested, read, failed }

@immutable
class QrResult {
  const QrResult({this.outcome = QrOutcome.notTested, this.elapsed});

  final QrOutcome outcome;

  /// Temps de lecture, quand le QR code a ete lu
  final Duration? elapsed;
}

/// Lecteur de stickers, verifie sans rien afficher
enum StickerReader {
  /// Verification en cours
  pending,

  /// Present et active
  ok,

  /// Present, mais coupe dans les reglages du telephone
  off,

  /// Le telephone n'en a pas
  absent,

  /// Le telephone n'a pas repondu
  unknown,
}

/// Tous les resultats, pour le verdict et le message
@immutable
class TestResults {
  const TestResults({
    required this.system,
    this.camera = const CameraResult(),
    this.qr = const QrResult(),
    this.stickers = StickerReader.pending,
    this.sound,
    this.vibration,
  });

  final DeviceSystem system;
  final CameraResult camera;
  final QrResult qr;
  final StickerReader stickers;

  /// Son entendu ; nul si non teste
  final bool? sound;

  /// Vibration sentie ; nulle si non testee
  final bool? vibration;
}
