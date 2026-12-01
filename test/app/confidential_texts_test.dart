import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// La direction garde confidentiel le nom de la technologie des stickers :
/// aucun texte de l'application ne la nomme.
///
final _forbidden = RegExp('nfc|ntag|ndef', caseSensitive: false);

void main() {
  test('aucun texte de l\'application ne nomme la technologie des stickers',
      () {
    final found = <String>[];
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));
    for (final file in files) {
      for (final text in stringLiterals(file.readAsStringSync())) {
        if (_forbidden.hasMatch(text)) found.add('${file.path} : $text');
      }
    }
    expect(found, isEmpty);
  });

  test('le nom de l\'application et ses textes Android non plus', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    final labels = RegExp(r'android:label="([^"]*)"')
        .allMatches(manifest)
        .map((match) => match.group(1)!);
    expect(labels, isNotEmpty);
    expect(labels.where(_forbidden.hasMatch), isEmpty);
    // Aucune autorisation a nommer : le lecteur est interroge sans elle
    expect(manifest, isNot(contains('android.permission.NFC')));
  });

  test('le lecteur de textes ignore imports et commentaires', () {
    const source = '''
import 'package:x/nfc_session.dart';
// l'ecran du NFC n'est pas un texte
/* bloc 'NFC' */
final a = 'Lecture des stickers';
final b = "l'app \\"NFC\\"";
final c = \'\'\'
sur deux lignes NTAG\'\'\';
''';
    expect(stringLiterals(source), [
      'Lecture des stickers',
      'l\'app \\"NFC\\"',
      '\nsur deux lignes NTAG',
    ]);
  });
}

/// Textes entre guillemets d'un fichier Dart, hors imports et commentaires
List<String> stringLiterals(String source) {
  final texts = <String>[];
  final lines = source
      .split('\n')
      .where((line) => !RegExp(r'^\s*(import|export|part)\b').hasMatch(line))
      .join('\n');
  var i = 0;
  while (i < lines.length) {
    final rest = lines.substring(i);
    if (rest.startsWith('//')) {
      final end = lines.indexOf('\n', i);
      i = end < 0 ? lines.length : end + 1;
    } else if (rest.startsWith('/*')) {
      final end = lines.indexOf('*/', i + 2);
      i = end < 0 ? lines.length : end + 2;
    } else if (rest.startsWith("'''") || rest.startsWith('"""')) {
      final quote = rest.substring(0, 3);
      final end = lines.indexOf(quote, i + 3);
      final stop = end < 0 ? lines.length : end;
      texts.add(lines.substring(i + 3, stop));
      i = stop + 3;
    } else if (rest.startsWith("'") || rest.startsWith('"')) {
      final quote = rest[0];
      var j = i + 1;
      while (j < lines.length && lines[j] != quote && lines[j] != '\n') {
        j += lines[j] == r'\' ? 2 : 1;
      }
      texts.add(lines.substring(i + 1, j.clamp(i + 1, lines.length)));
      i = j + 1;
    } else {
      i++;
    }
  }
  return texts;
}
