import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:izi_test/features/compatibility/application/result_message.dart';
import 'package:izi_test/features/compatibility/application/test_results.dart';
import 'package:izi_test/features/compatibility/application/verdict.dart';

const _android = DeviceSystem(version: '14', major: 14, model: 'Samsung SM-A165F');

TestResults _results({
  DeviceSystem system = _android,
  CameraResult camera = const CameraResult(
    outcome: CameraOutcome.ok,
    resolution: '1920 × 1080',
    torch: true,
  ),
  QrResult qr = const QrResult(
    outcome: QrOutcome.read,
    elapsed: Duration(milliseconds: 1240),
  ),
  StickerReader stickers = StickerReader.ok,
  bool? sound = true,
  bool? vibration = true,
}) =>
    TestResults(
      system: system,
      camera: camera,
      qr: qr,
      stickers: stickers,
      sound: sound,
      vibration: vibration,
    );

void main() {
  group('verdict', () {
    test('tout va bien : vert, sans conseil', () {
      final v = computeVerdict(_results());
      expect(v.level, VerdictLevel.green);
      expect(v.title, 'Compatible');
      expect(v.advice, isEmpty);
    });

    test('lecteur coupe : reste vert, avec conseil', () {
      final v = computeVerdict(_results(stickers: StickerReader.off));
      expect(v.level, VerdictLevel.green);
      expect(v.advice.single, contains('activerons avec vous'));
    });

    test('son et vibration absents : ne bloquent pas', () {
      final v = computeVerdict(_results(sound: false, vibration: false));
      expect(v.level, VerdictLevel.green);
      expect(v.advice, hasLength(2));
    });

    test('pas de lecteur de stickers : QR seulement', () {
      final v = computeVerdict(_results(stickers: StickerReader.absent));
      expect(v.level, VerdictLevel.amber);
      expect(v.title, 'QR seulement');
    });

    test('lecteur sans reponse : a verifier sur place', () {
      final v = computeVerdict(_results(stickers: StickerReader.unknown));
      expect(v.level, VerdictLevel.amber);
      expect(v.summary, 'À vérifier sur place : stickers');
    });

    test('QR non teste faute d’autre ecran : a verifier sur place', () {
      const none = QrResult();
      expect(
        computeVerdict(_results(qr: none)).summary,
        'À vérifier sur place : QR',
      );
      expect(
        computeVerdict(_results(qr: none, stickers: StickerReader.unknown))
            .summary,
        'À vérifier sur place : QR et stickers',
      );
    });

    test('rouge : systeme trop ancien, camera, QR non lu', () {
      final old = computeVerdict(
        _results(
          system: const DeviceSystem(version: '7.1', major: 7, model: 'X'),
        ),
      );
      expect(old.level, VerdictLevel.red);
      expect(old.sentence, contains('Android 8 ou plus récent'));
      expect(old.summary, 'Non compatible : Android 7.1');

      expect(
        computeVerdict(
          _results(camera: const CameraResult(outcome: CameraOutcome.missing)),
        ).summary,
        'Non compatible : pas de caméra arrière',
      );
      expect(
        computeVerdict(
          _results(camera: const CameraResult(outcome: CameraOutcome.denied)),
        ).level,
        VerdictLevel.red,
      );
      expect(
        computeVerdict(_results(qr: const QrResult(outcome: QrOutcome.failed)))
            .summary,
        'Non compatible : QR code non lu',
      );
    });

    test('version inconnue : on laisse passer', () {
      final v = computeVerdict(
        _results(system: const DeviceSystem(version: '', major: null, model: 'X')),
      );
      expect(v.level, VerdictLevel.green);
    });

    test('le rouge prime sur l’absence de lecteur', () {
      final v = computeVerdict(
        _results(
          stickers: StickerReader.absent,
          qr: const QrResult(outcome: QrOutcome.failed),
        ),
      );
      expect(v.level, VerdictLevel.red);
    });
  });

  group('message', () {
    test('complet', () {
      final results = _results();
      final text = composeMessage(
        name: 'Aminata Koné',
        reference: '7F3K',
        verdict: computeVerdict(results),
        results: results,
      );
      expect(
        text,
        [
          '*Test IziAdmin · Aminata Koné*',
          '✅ Compatible : QR et stickers',
          'Samsung SM-A165F · Android 14 · appli',
          'Caméra ✓ · QR lu en 1,2 s · lampe ✓',
          'Stickers ✓ · son ✓ · vibration ✓',
          'réf. 7F3K',
        ].join('\n'),
      );
    });

    test('systeme trop ancien : camera non testee', () {
      final results = _results(
        system: const DeviceSystem(version: '7', major: 7, model: 'X'),
        camera: const CameraResult(),
        qr: const QrResult(),
        sound: null,
        vibration: null,
      );
      final text = composeMessage(
        name: 'K',
        reference: 'ABCD',
        verdict: computeVerdict(results),
        results: results,
      );
      expect(text, contains('❌ Non compatible : Android 7'));
      expect(text, contains('Caméra non testée · QR non testé'));
      expect(text, contains('son non testé · vibration non testé'));
    });

    test('ne nomme jamais la technologie des stickers', () {
      for (final reader in StickerReader.values) {
        final results = _results(stickers: reader);
        final v = computeVerdict(results);
        final text = composeMessage(
          name: 'X',
          reference: 'ABCD',
          verdict: v,
          results: results,
        );
        final all = [text, v.title, v.sentence, ...v.advice].join(' ');
        expect(all, isNot(matches(RegExp('nfc|ndef|ntag', caseSensitive: false))));
      }
    });

    test('lien WhatsApp : numero nettoye, ou choix de la discussion', () {
      expect(
        whatsappLink('a b', number: '+225 07 00').toString(),
        'https://wa.me/2250700?text=a%20b',
      );
      expect(
        whatsappLink('é', number: '').toString(),
        'https://wa.me/?text=%C3%A9',
      );
    });

    test('reference : 4 caracteres sans ambiguite', () {
      expect(createReference(Random(1)), matches(RegExp(r'^[A-HJKMNP-Z2-9]{4}$')));
      expect(createReference(), hasLength(4));
    });

    test('duree au format francais', () {
      expect(formatDuration(const Duration(milliseconds: 1240)), '1,2 s');
    });
  });
}
