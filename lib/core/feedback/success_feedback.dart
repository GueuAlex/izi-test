import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Retour « entrée validée » du poste de controle d'IziAdmin : le meme son
/// et la meme vibration courte, pour tester ce que le benevole percevra.
class SuccessFeedback {
  Future<AudioPlayer>? _player;

  /// Joue le son et vibre, sans jamais bloquer le test
  Future<void> play() async {
    await Future.wait([_sound(), vibrate()]);
  }

  /// Vibration seule, comme a la lecture d'un billet
  Future<void> vibrate() => HapticFeedback.lightImpact();

  Future<void> _sound() async {
    try {
      final player = await (_player ??= _load());
      await player.stop();
      await player.resume();
    } on Object catch (error) {
      debugPrint('Son non joue : $error');
    }
  }

  Future<AudioPlayer> _load() async {
    final player = AudioPlayer();
    await player.setPlayerMode(PlayerMode.lowLatency);
    await player.setReleaseMode(ReleaseMode.stop);
    await player.setSource(AssetSource('sounds/valide.wav'));
    return player;
  }

  Future<void> dispose() async {
    final player = _player;
    _player = null;
    if (player == null) return;
    try {
      await (await player).dispose();
    } on Object {
      // Lecteur jamais charge : rien a liberer
    }
  }
}

final successFeedbackProvider = Provider<SuccessFeedback>((ref) {
  final feedback = SuccessFeedback();
  ref.onDispose(feedback.dispose);
  return feedback;
});
