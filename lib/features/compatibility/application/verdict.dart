import 'package:flutter/foundation.dart';

import '../../../core/config/test_config.dart';
import 'test_results.dart';

enum VerdictLevel { green, amber, red }

/// Verdict du test : couleur, titre, phrase, resume du message et conseils
@immutable
class Verdict {
  const Verdict({
    required this.level,
    required this.title,
    required this.sentence,
    required this.summary,
    this.advice = const [],
  });

  final VerdictLevel level;
  final String title;
  final String sentence;

  /// Deuxieme ligne du message WhatsApp
  final String summary;
  final List<String> advice;
}

/// Regles du verdict, les memes que celles de la page web de test.
///
/// Rouge : systeme trop ancien, camera inutilisable ou QR code non lu.
/// Ambre : pas de lecteur de stickers (« QR seulement »), ou un test a
/// faire sur place. Vert sinon.
Verdict computeVerdict(TestResults results) {
  final blocking = _blockingReason(results);
  if (blocking != null) {
    return Verdict(
      level: VerdictLevel.red,
      title: 'Non compatible',
      sentence: blocking.sentence,
      summary: 'Non compatible : ${blocking.short}',
      advice: const [
        'Pas d’inquiétude : envoyez votre résultat, un téléphone vous sera '
            'prêté le jour de l’événement.',
      ],
    );
  }

  final advice = _adviceFor(results);
  if (results.stickers == StickerReader.absent) {
    return Verdict(
      level: VerdictLevel.amber,
      title: 'QR seulement',
      sentence: 'Ce téléphone ne lit pas les stickers : il pourra contrôler '
          'les billets QR, pas les billets stickers.',
      summary: 'QR seulement : ne lit pas les stickers',
      advice: advice,
    );
  }

  final checkStickers = results.stickers == StickerReader.unknown ||
      results.stickers == StickerReader.pending;
  final checkQr = results.qr.outcome == QrOutcome.notTested;
  if (checkStickers || checkQr) {
    final (sentence, short) = switch ((checkStickers, checkQr)) {
      (true, true) => (
          'La caméra fonctionne. La lecture des QR codes et des stickers '
              'sera vérifiée avec vous sur place.',
          'QR et stickers',
        ),
      (true, false) => (
          'Les billets QR, c’est bon. La lecture des stickers sera vérifiée '
              'avec vous sur place.',
          'stickers',
        ),
      _ => (
          'La caméra et les stickers, c’est bon. La lecture d’un QR code '
              'sera vérifiée avec vous sur place.',
          'QR',
        ),
    };
    return Verdict(
      level: VerdictLevel.amber,
      title: 'À vérifier sur place',
      sentence: sentence,
      summary: 'À vérifier sur place : $short',
      advice: advice,
    );
  }

  return Verdict(
    level: VerdictLevel.green,
    title: 'Compatible',
    sentence: 'Ce téléphone pourra contrôler les billets QR et les billets '
        'stickers le ${TestConfig.event}.',
    summary: 'Compatible : QR et stickers',
    advice: advice,
  );
}

({String sentence, String short})? _blockingReason(TestResults results) {
  final system = results.system;
  if (!system.compatible) {
    return (
      sentence: 'IziAdmin demande Android ${TestConfig.androidMin} ou plus '
          'récent ; ce téléphone est sous Android ${system.version}.',
      short: system.label,
    );
  }
  switch (results.camera.outcome) {
    case CameraOutcome.ok:
      break;
    case CameraOutcome.missing:
      return (
        sentence: 'Ce téléphone n’a pas de caméra arrière utilisable pour '
            'lire les QR codes.',
        short: 'pas de caméra arrière',
      );
    case CameraOutcome.notTested ||
          CameraOutcome.denied ||
          CameraOutcome.failed:
      return (
        sentence: 'La caméra n’a pas pu être utilisée : sans elle, le '
            'téléphone ne lit pas les QR codes.',
        short: 'caméra inutilisable',
      );
  }
  if (results.qr.outcome == QrOutcome.failed) {
    return (
      sentence: 'Le QR code de test n’a pas été lu en '
          '${TestConfig.qrTimeout.inSeconds} secondes.',
      short: 'QR code non lu',
    );
  }
  return null;
}

List<String> _adviceFor(TestResults results) => [
      if (results.stickers == StickerReader.off)
        'La lecture des stickers est coupée sur ce téléphone : nous '
            'l’activerons avec vous sur place.',
      if (results.sound == false)
        'Son faible ou coupé : montez le volume au maximum le jour de '
            'l’événement.',
      if (results.vibration == false)
        'Pas de vibration : gardez le son bien audible.',
    ];
