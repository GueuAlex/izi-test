import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ouvre la fiche de l'application dans les reglages d'Android, pour
/// autoriser la camera apres un refus
final openAppSettingsProvider = Provider<Future<void> Function()>(
  (ref) => () => const AndroidIntent(
        action: 'android.settings.APPLICATION_DETAILS_SETTINGS',
        data: 'package:com.digifaz.izi_test',
      ).launch(),
);
