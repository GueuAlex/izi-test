import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Etat brut du lecteur de stickers, tel que le telephone le donne
enum ReaderState { ok, off, absent, unknown }

/// Fiche du telephone, lue sans rien demander au benevole
typedef DeviceFacts = ({String version, int? major, String model});

/// Interroge le telephone. Ne connait aucune feature.
class DeviceProbe {
  const DeviceProbe();

  static const _channel = MethodChannel('izi_test/device');

  /// Version d'Android, marque et modele
  Future<DeviceFacts> facts() async {
    final info = await DeviceInfoPlugin().androidInfo;
    final version = info.version.release.trim();
    final major = int.tryParse(version.split('.').first);
    return (version: version, major: major, model: modelName(info.manufacturer, info.model));
  }

  /// Le lecteur de stickers est-il la, et active ? Ne l'ouvre jamais :
  /// aucune fenetre du systeme ne s'affiche (voir MainActivity.kt).
  Future<ReaderState> stickerReader() async {
    try {
      final state = await _channel.invokeMethod<String>('stickerReader');
      return switch (state) {
        'ok' => ReaderState.ok,
        'off' => ReaderState.off,
        'absent' => ReaderState.absent,
        _ => ReaderState.unknown,
      };
    } on Object {
      return ReaderState.unknown;
    }
  }
}

/// « Samsung SM-A165F » ; la marque n'est pas repetee si le modele la porte
String modelName(String manufacturer, String model) {
  final brand = manufacturer.trim();
  final name = model.trim();
  if (brand.isEmpty) return name;
  if (name.toLowerCase().startsWith(brand.toLowerCase())) return name;
  final pretty = brand[0].toUpperCase() + brand.substring(1);
  return name.isEmpty ? pretty : '$pretty $name';
}

final deviceProbeProvider = Provider<DeviceProbe>((ref) => const DeviceProbe());
