import 'package:flutter/foundation.dart';

import '../../../core/config/test_config.dart';
import 'result_message.dart';
import 'test_flow_state.dart';
import 'test_results.dart';

/// Test d'une ligne, pour choisir son icone
enum StepKind { system, camera, qr, stickers, feedback }

enum StepStatus { ok, warning, error, current, waiting }

/// Ligne de la liste des tests
@immutable
class StepLine {
  const StepLine({
    required this.kind,
    required this.title,
    required this.detail,
    required this.status,
    this.chip = '',
  });

  final StepKind kind;
  final String title;
  final String detail;
  final StepStatus status;

  /// Pastille a droite : « OK », « Sur place »…
  final String chip;
}

/// Les cinq lignes de l'ecran « Tests en cours »
List<StepLine> stepLines(TestFlowState state) => [
      _system(state.system),
      _camera(state),
      _qr(state),
      _stickers(state.stickers),
      _feedback(state),
    ];

/// Tests termines, sur le total
({int done, int total}) progress(TestFlowState state) {
  final lines = stepLines(state);
  final done = lines
      .where(
        (l) => l.status != StepStatus.waiting && l.status != StepStatus.current,
      )
      .length;
  return (done: done, total: lines.length);
}

StepLine _line(
  StepKind kind,
  String title,
  String detail,
  StepStatus status, [
  String? chip,
]) =>
    StepLine(
      kind: kind,
      title: title,
      detail: detail,
      status: status,
      chip: chip ??
          switch (status) {
            StepStatus.ok => 'OK',
            StepStatus.current => 'En cours',
            _ => '',
          },
    );

StepLine _system(DeviceSystem? system) {
  const title = 'Système';
  if (system == null) {
    return _line(StepKind.system, title, 'Lecture…', StepStatus.current, '');
  }
  final detail =
      [system.label, system.model].where((p) => p.isNotEmpty).join(' · ');
  return system.compatible
      ? _line(StepKind.system, title, detail, StepStatus.ok)
      : _line(StepKind.system, title, detail, StepStatus.error, 'Trop ancien');
}

StepLine _camera(TestFlowState state) {
  const title = 'Caméra arrière';
  if (!state.cameraDone || state.camera.outcome == CameraOutcome.notTested) {
    return state.next == NextStep.camera
        ? _line(
            StepKind.camera,
            title,
            'En attente de votre accord',
            StepStatus.current,
          )
        : _line(
            StepKind.camera,
            title,
            state.cameraDone ? 'Non testée' : 'Pour lire les QR codes',
            StepStatus.waiting,
          );
  }
  final camera = state.camera;
  return switch (camera.outcome) {
    CameraOutcome.ok => _line(
        StepKind.camera,
        title,
        [camera.resolution, if (camera.torch) 'lampe']
                .where((p) => p.isNotEmpty)
                .join(' · ')
                .ifEmpty('Disponible'),
        StepStatus.ok,
      ),
    CameraOutcome.missing => _line(
        StepKind.camera,
        title,
        'Aucune caméra arrière',
        StepStatus.error,
        'Non',
      ),
    CameraOutcome.denied => _line(
        StepKind.camera,
        title,
        'Accès refusé',
        StepStatus.error,
        'Non',
      ),
    _ => _line(
        StepKind.camera,
        title,
        'Caméra inutilisable',
        StepStatus.error,
        'Non',
      ),
  };
}

StepLine _qr(TestFlowState state) {
  const title = 'Lecture d’un QR code';
  if (!state.qrDone) {
    return state.next == NextStep.qr
        ? _line(
            StepKind.qr,
            title,
            'Visez le QR code de test',
            StepStatus.current,
          )
        : _line(
            StepKind.qr,
            title,
            'Avec le QR code de test',
            StepStatus.waiting,
          );
  }
  final qr = state.qr;
  return switch (qr.outcome) {
    QrOutcome.read => _line(
        StepKind.qr,
        title,
        'Lu en ${formatDuration(qr.elapsed!)}',
        StepStatus.ok,
      ),
    QrOutcome.failed => _line(
        StepKind.qr,
        title,
        'Non lu en ${TestConfig.qrTimeout.inSeconds} s',
        StepStatus.error,
        'Non',
      ),
    QrOutcome.notTested => _line(
        StepKind.qr,
        title,
        'Non testée, faute d’autre écran',
        StepStatus.warning,
        'Sur place',
      ),
  };
}

StepLine _stickers(StickerReader reader) {
  const title = 'Lecture des stickers';
  return switch (reader) {
    StickerReader.pending => _line(
        StepKind.stickers,
        title,
        'Vérification…',
        StepStatus.current,
        '',
      ),
    StickerReader.ok => _line(
        StepKind.stickers,
        title,
        'Fonctionne sur ce téléphone',
        StepStatus.ok,
      ),
    StickerReader.off => _line(
        StepKind.stickers,
        title,
        'Possible, mais coupée sur ce téléphone',
        StepStatus.warning,
        'Sur place',
      ),
    StickerReader.absent => _line(
        StepKind.stickers,
        title,
        'Ce téléphone ne lit pas les stickers',
        StepStatus.warning,
        'Non',
      ),
    StickerReader.unknown => _line(
        StepKind.stickers,
        title,
        'Le téléphone n’a pas répondu',
        StepStatus.warning,
        'Sur place',
      ),
  };
}

StepLine _feedback(TestFlowState state) {
  const title = 'Son et vibration';
  if (!state.feedbackDone) {
    return state.next == NextStep.feedback
        ? _line(
            StepKind.feedback,
            title,
            'Retours du poste de contrôle',
            StepStatus.current,
          )
        : _line(
            StepKind.feedback,
            title,
            'Retours du poste de contrôle',
            StepStatus.waiting,
          );
  }
  final sound = state.sound ?? false;
  final vibration = state.vibration ?? false;
  final detail =
      'Son ${sound ? '✓' : 'à monter'} · vibration ${vibration ? '✓' : '✗'}';
  return sound && vibration
      ? _line(StepKind.feedback, title, detail, StepStatus.ok)
      : _line(StepKind.feedback, title, detail, StepStatus.warning, 'À noter');
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}
