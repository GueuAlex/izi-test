import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:izi_test/app/app.dart';
import 'package:izi_test/core/config/test_config.dart';
import 'package:izi_test/core/device/device_probe.dart';
import 'package:izi_test/features/compatibility/application/test_results.dart';

import '../../support/fakes.dart';

Future<void> _launch(WidgetTester tester, TestWorld world) async {
  await tester.pumpWidget(
    ProviderScope(overrides: world.overrides, child: const IziTestApp()),
  );
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, String label) async {
  final finder = find.text(label);
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pump();
  await tester.pump();
}

Future<void> _enterName(WidgetTester tester, [String name = 'Awa Koné']) async {
  await tester.enterText(find.byType(TextField), name);
  await _tap(tester, 'Lancer les tests');
}

void main() {
  testWidgets('sans nom, le test ne demarre pas', (tester) async {
    await _launch(tester, TestWorld());

    await _enterName(tester, ' ');

    expect(
      find.text('Indiquez votre nom : il permet de reconnaître votre '
          'résultat.'),
      findsOneWidget,
    );
    expect(find.text('Tests en cours'), findsNothing);
  });

  testWidgets('parcours complet : vert, puis envoi par WhatsApp',
      (tester) async {
    final world = TestWorld();
    await _launch(tester, world);
    await _enterName(tester);

    expect(find.text('Tests en cours'), findsOneWidget);
    expect(find.text('Android 14 · Samsung SM-A165F'), findsOneWidget);

    await _tap(tester, 'Tester la caméra');
    expect(find.text('Visez le QR code de test'), findsOneWidget);
    expect(find.text('0:45'), findsOneWidget);

    world.camera.start();
    await tester.pump();
    expect(find.text('Lampe'), findsOneWidget);

    // Un autre QR code ne compte pas
    world.clock.advance(const Duration(seconds: 2));
    world.camera.onCode!('https://exemple.ci/billet/42');
    await tester.pump();
    expect(find.text('Ce QR code n’est pas celui du test.'), findsOneWidget);

    world.camera.onCode!(TestConfig.qrContent);
    await tester.pump();
    expect(find.text('Tests en cours'), findsOneWidget);
    expect(find.text('Lu en 2,0 s'), findsOneWidget);
    expect(world.feedback.vibrated, 1);

    await _tap(tester, 'Tester le son et la vibration');
    expect(world.feedback.played, 1);
    expect(find.text('Son et vibration'), findsOneWidget);

    await tester.tap(find.text('Oui').first);
    await tester.pump();
    await tester.tap(find.text('Oui').last);
    await tester.pump();
    await _tap(tester, 'Voir le résultat');

    expect(find.text('Compatible'), findsOneWidget);
    expect(find.text('lu en 2,0 s'), findsOneWidget);

    await _tap(tester, 'Envoyer mon résultat');
    expect(world.sender.sent, hasLength(1));
    expect(world.sender.sent.single, contains('Awa Koné'));
    expect(world.sender.sent.single, contains('Compatible'));
  });

  testWidgets('WhatsApp absent : le message est copie, et on le dit',
      (tester) async {
    final world = TestWorld(whatsappOpens: false);
    await _launch(tester, world);
    await _enterName(tester);
    await _tap(tester, 'Tester la caméra');
    world.camera.start();
    world.camera.onCode!(TestConfig.qrContent);
    await tester.pump();
    await _tap(tester, 'Tester le son et la vibration');
    await tester.tap(find.text('Oui').first);
    await tester.tap(find.text('Non').last);
    await tester.pump();
    await _tap(tester, 'Voir le résultat');

    expect(find.text('Pas de vibration : gardez le son bien audible.'),
        findsOneWidget);
    await _tap(tester, 'Envoyer mon résultat');
    expect(
      find.text('WhatsApp ne s’est pas ouvert : le message est copié, '
          'collez-le dans WhatsApp.'),
      findsOneWidget,
    );
  });

  testWidgets('camera refusee : reglages, puis continuer sans camera',
      (tester) async {
    final world = TestWorld();
    await _launch(tester, world);
    await _enterName(tester);
    await _tap(tester, 'Tester la caméra');

    world.camera.onFailed!(CameraOutcome.denied);
    await tester.pump();
    expect(find.text('Caméra refusée.'), findsOneWidget);

    await _tap(tester, 'Ouvrir les réglages');
    expect(world.settingsOpened, 1);

    await _tap(tester, 'Continuer sans caméra');
    expect(find.text('Non compatible'), findsOneWidget);
  });

  testWidgets('QR code non lu au bout du delai', (tester) async {
    final world = TestWorld();
    await _launch(tester, world);
    await _enterName(tester);
    await _tap(tester, 'Tester la caméra');
    world.camera.start();
    await tester.pump();

    world.clock.advance(TestConfig.qrTimeout);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('QR code non lu'), findsOneWidget);

    await _tap(tester, 'Continuer sans réussir');
    expect(find.text('Non compatible'), findsOneWidget);
  });

  testWidgets('lecture des stickers coupee : on le dit, sans alarmer',
      (tester) async {
    await _launch(tester, TestWorld(probe: const FakeProbe(reader: ReaderState.off)));
    await _enterName(tester);

    expect(find.text('Possible, mais coupée sur ce téléphone'), findsOneWidget);
  });

  testWidgets('Android trop ancien : verdict rouge sans autre test',
      (tester) async {
    await _launch(tester, TestWorld(probe: const FakeProbe(version: '7.1')));
    await _enterName(tester);

    expect(find.text('Non compatible'), findsOneWidget);
    expect(find.text('Envoyer mon résultat'), findsOneWidget);
  });

  testWidgets('la touche retour remonte d un ecran', (tester) async {
    final world = TestWorld();
    await _launch(tester, world);
    await _enterName(tester);
    await _tap(tester, 'Tester la caméra');

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Tests en cours'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Lancer les tests'), findsOneWidget);
    // Le nom saisi reste
    expect(find.text('Awa Koné'), findsOneWidget);
  });
}
