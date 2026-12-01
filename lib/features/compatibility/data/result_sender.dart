import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Envoie le resultat : ouvre WhatsApp sur le message pret a partir.
/// Si WhatsApp ne s'ouvre pas, le message est copie pour etre colle.
class ResultSender {
  const ResultSender();

  /// Vrai si WhatsApp (ou le navigateur) s'est ouvert
  Future<bool> send(Uri link, String message) async {
    try {
      if (await launchUrl(link, mode: LaunchMode.externalApplication)) {
        return true;
      }
    } on Object {
      // Pas d'application pour ce lien : copie ci-dessous
    }
    await Clipboard.setData(ClipboardData(text: message));
    return false;
  }
}

final resultSenderProvider =
    Provider<ResultSender>((ref) => const ResultSender());
