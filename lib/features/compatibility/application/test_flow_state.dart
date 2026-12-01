import 'package:flutter/foundation.dart';

import '../../../core/config/test_config.dart';
import 'test_results.dart';

/// Ecran affiche
enum TestScreen {
  /// Nom du benevole
  welcome,

  /// Liste des tests et prochaine action
  steps,

  /// Camera refusee, absente ou en erreur
  cameraProblem,

  /// Camera ouverte, a la recherche du QR code de test
  qrScan,

  /// Delai de lecture depasse
  qrNotRead,

  /// Questions sur le son et la vibration
  feedback,

  /// Resultat en couleur et envoi
  verdict,
}

/// Prochaine action attendue du benevole
enum NextStep { camera, qr, feedback, done }

/// Lecture du QR code en cours
@immutable
class ScanState {
  const ScanState({
    this.remaining = TestConfig.qrTimeout,
    this.otherCode = false,
    this.torchOn = false,
  });

  final Duration remaining;

  /// Un QR code a ete lu, mais ce n'est pas celui du test
  final bool otherCode;
  final bool torchOn;

  ScanState copyWith({Duration? remaining, bool? otherCode, bool? torchOn}) =>
      ScanState(
        remaining: remaining ?? this.remaining,
        otherCode: otherCode ?? this.otherCode,
        torchOn: torchOn ?? this.torchOn,
      );
}

@immutable
class TestFlowState {
  const TestFlowState({
    required this.reference,
    this.screen = TestScreen.welcome,
    this.name = '',
    this.nameError = false,
    this.system,
    this.stickers = StickerReader.pending,
    this.camera = const CameraResult(),
    this.cameraDone = false,
    this.qr = const QrResult(),
    this.qrDone = false,
    this.sound,
    this.vibration,
    this.feedbackDone = false,
    this.scan = const ScanState(),
  });

  final TestScreen screen;
  final String name;

  /// Le nom saisi est trop court
  final bool nameError;

  /// Reference du message, tiree au lancement
  final String reference;

  /// Nul tant que le telephone n'a pas repondu
  final DeviceSystem? system;
  final StickerReader stickers;
  final CameraResult camera;
  final bool cameraDone;
  final QrResult qr;
  final bool qrDone;
  final bool? sound;
  final bool? vibration;
  final bool feedbackDone;
  final ScanState scan;

  NextStep get next {
    if (!cameraDone) return NextStep.camera;
    if (!qrDone) return NextStep.qr;
    if (!feedbackDone) return NextStep.feedback;
    return NextStep.done;
  }

  /// Le son a recu une reponse, et la vibration aussi
  bool get feedbackAnswered => sound != null && vibration != null;

  /// Resultats pour le verdict ; [system] doit etre connu
  TestResults get results => TestResults(
        system: system!,
        camera: camera,
        qr: qr,
        stickers: stickers,
        sound: sound,
        vibration: vibration,
      );

  TestFlowState copyWith({
    TestScreen? screen,
    String? name,
    bool? nameError,
    DeviceSystem? system,
    StickerReader? stickers,
    CameraResult? camera,
    bool? cameraDone,
    QrResult? qr,
    bool? qrDone,
    bool? sound,
    bool? vibration,
    bool? feedbackDone,
    ScanState? scan,
  }) =>
      TestFlowState(
        reference: reference,
        screen: screen ?? this.screen,
        name: name ?? this.name,
        nameError: nameError ?? this.nameError,
        system: system ?? this.system,
        stickers: stickers ?? this.stickers,
        camera: camera ?? this.camera,
        cameraDone: cameraDone ?? this.cameraDone,
        qr: qr ?? this.qr,
        qrDone: qrDone ?? this.qrDone,
        sound: sound ?? this.sound,
        vibration: vibration ?? this.vibration,
        feedbackDone: feedbackDone ?? this.feedbackDone,
        scan: scan ?? this.scan,
      );
}
