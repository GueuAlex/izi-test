import 'result_message.dart';
import 'test_results.dart';

/// Une ligne du detail sous le verdict : « Lecture des stickers · OK »
typedef VerdictDetail = ({String label, String value});

/// Detail du verdict, comme sur la page web de test
List<VerdictDetail> verdictDetails(TestResults results) => [
      (label: 'Caméra et QR code', value: _qr(results.qr)),
      (label: 'Lecture des stickers', value: _stickers(results.stickers)),
      (label: 'Son et vibration', value: _feedback(results)),
    ];

String _qr(QrResult qr) => switch (qr.outcome) {
      QrOutcome.read => 'lu en ${formatDuration(qr.elapsed!)}',
      QrOutcome.failed => 'non lu',
      QrOutcome.notTested => 'à vérifier sur place',
    };

String _stickers(StickerReader reader) => switch (reader) {
      StickerReader.ok => 'OK',
      StickerReader.off => 'à activer sur place',
      StickerReader.absent => 'impossible',
      StickerReader.pending || StickerReader.unknown => 'à vérifier sur place',
    };

String _feedback(TestResults results) {
  if (results.sound == false) return 'son à monter';
  if (results.vibration == false) return 'pas de vibration';
  return 'OK';
}
