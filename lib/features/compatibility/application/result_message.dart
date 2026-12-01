import 'dart:math';

import '../../../core/config/test_config.dart';
import 'test_results.dart';
import 'verdict.dart';

/// Message WhatsApp envoye a la coordination : meme format que celui de la
/// page web, pour que tous les resultats se lisent pareil.
String composeMessage({
  required String name,
  required String reference,
  required Verdict verdict,
  required TestResults results,
}) {
  final emoji = switch (verdict.level) {
    VerdictLevel.green => '✅',
    VerdictLevel.amber => '🟠',
    VerdictLevel.red => '❌',
  };
  final system = results.system;
  final camera = results.camera;

  final cameraLine = [
    camera.outcome == CameraOutcome.notTested
        ? 'Caméra non testée'
        : 'Caméra ${camera.outcome == CameraOutcome.ok ? '✓' : '✗'}',
    _qrText(results.qr),
    if (camera.outcome == CameraOutcome.ok && camera.torch) 'lampe ✓',
  ];
  final feedbackLine = [
    'Stickers ${_stickersText(results.stickers)}',
    'son ${_yesNo(results.sound)}',
    'vibration ${_yesNo(results.vibration)}',
  ];

  return [
    '*Test IziAdmin · $name*',
    '$emoji ${verdict.summary}',
    [system.model, system.label, 'appli']
        .where((part) => part.isNotEmpty)
        .join(' · '),
    cameraLine.join(' · '),
    feedbackLine.join(' · '),
    'réf. $reference',
  ].join('\n');
}

String _qrText(QrResult qr) => switch (qr.outcome) {
      QrOutcome.read => 'QR lu en ${formatDuration(qr.elapsed!)}',
      QrOutcome.failed => 'QR non lu',
      QrOutcome.notTested => 'QR non testé',
    };

String _stickersText(StickerReader reader) => switch (reader) {
      StickerReader.ok => '✓',
      StickerReader.off => 'à activer',
      StickerReader.absent => '✗',
      StickerReader.pending || StickerReader.unknown => 'à vérifier',
    };

String _yesNo(bool? value) => switch (value) {
      true => '✓',
      false => '✗',
      null => 'non testé',
    };

/// « 1,2 s »
String formatDuration(Duration duration) =>
    '${(duration.inMilliseconds / 1000).toStringAsFixed(1).replaceAll('.', ',')} s';

/// Lien wa.me vers le numero de coordination ; sans numero, WhatsApp
/// laisse choisir la discussion
Uri whatsappLink(String text, {String number = TestConfig.whatsapp}) {
  final digits = number.replaceAll(RegExp(r'\D'), '');
  return Uri.parse(
    'https://wa.me/$digits?text=${Uri.encodeComponent(text)}',
  );
}

// Sans caracteres ambigus (0/O, 1/I/L)
const _alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

/// Reference courte, pour distinguer deux benevoles du meme nom
String createReference([Random? random]) {
  final source = random ?? Random.secure();
  return List.generate(
    4,
    (_) => _alphabet[source.nextInt(_alphabet.length)],
  ).join();
}
