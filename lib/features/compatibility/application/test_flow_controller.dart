import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/test_config.dart';
import '../../../core/device/device_probe.dart';
import '../../../core/feedback/success_feedback.dart';
import '../../../core/time/clock.dart';
import '../data/result_sender.dart';
import 'result_message.dart';
import 'test_flow_state.dart';
import 'test_results.dart';
import 'verdict.dart';

/// Tirage de la reference ; les tests le fixent
final referenceRandomProvider = Provider<Random?>((ref) => null);

/// Parcours du test : systeme et lecteur de stickers lus d'emblee, puis
/// camera et QR code, son et vibration, verdict et envoi.
class TestFlowController extends Notifier<TestFlowState> {
  static const _tick = Duration(milliseconds: 250);

  Timer? _countdown;
  DateTime? _scanStartedAt;
  Future<void>? _probing;

  @override
  TestFlowState build() {
    ref.onDispose(_stopCountdown);
    _probing = Future.microtask(_probe);
    return TestFlowState(
      reference: createReference(ref.read(referenceRandomProvider)),
    );
  }

  DateTime _now() => ref.read(clockProvider)();

  // Systeme et lecteur de stickers, sans rien demander au benevole
  Future<void> _probe() async {
    final probe = ref.read(deviceProbeProvider);
    final facts = await probe.facts();
    state = state.copyWith(
      system: DeviceSystem(
        version: facts.version,
        major: facts.major,
        model: facts.model,
      ),
    );
    await _probeReader();
  }

  Future<void> _probeReader() async {
    final reader = await ref.read(deviceProbeProvider).stickerReader();
    state = state.copyWith(
      stickers: switch (reader) {
        ReaderState.ok => StickerReader.ok,
        ReaderState.off => StickerReader.off,
        ReaderState.absent => StickerReader.absent,
        ReaderState.unknown => StickerReader.unknown,
      },
    );
  }

  /// « Lancer les tests »
  Future<void> start(String rawName) async {
    final name = rawName.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (name.length < 2) {
      state = state.copyWith(name: name, nameError: true);
      return;
    }
    state = state.copyWith(name: name, nameError: false);
    await _probing;
    // Un systeme trop ancien suffit au verdict
    final compatible = state.system?.compatible ?? true;
    _show(compatible ? TestScreen.steps : TestScreen.verdict);
  }

  // ------------------------------------------------------ Camera et QR

  /// « Tester la caméra », « Lire le QR code de test », « Réessayer »
  void openCamera() {
    _stopCountdown();
    _scanStartedAt = null;
    state = state.copyWith(screen: TestScreen.qrScan, scan: const ScanState());
  }

  /// La camera tourne : le chronometre du QR code part
  void cameraStarted({required String resolution, required bool torch}) {
    if (state.screen != TestScreen.qrScan || _scanStartedAt != null) return;
    _scanStartedAt = _now();
    state = state.copyWith(
      camera: CameraResult(
        outcome: CameraOutcome.ok,
        resolution: resolution,
        torch: torch,
      ),
      cameraDone: true,
    );
    _countdown = Timer.periodic(_tick, (_) => _onTick());
  }

  void _onTick() {
    final startedAt = _scanStartedAt;
    if (startedAt == null || state.screen != TestScreen.qrScan) return;
    final remaining = TestConfig.qrTimeout - _now().difference(startedAt);
    if (remaining <= Duration.zero) {
      _stopCountdown();
      _show(TestScreen.qrNotRead);
      return;
    }
    state = state.copyWith(scan: state.scan.copyWith(remaining: remaining));
  }

  /// La camera n'a pas pu s'ouvrir
  void cameraFailed(CameraOutcome outcome) {
    if (state.screen != TestScreen.qrScan) return;
    _stopCountdown();
    state = state.copyWith(
      camera: CameraResult(outcome: outcome),
      screen: TestScreen.cameraProblem,
    );
  }

  /// QR code vu par la camera
  void codeRead(String code) {
    final startedAt = _scanStartedAt;
    if (state.screen != TestScreen.qrScan || startedAt == null) return;
    if (code.trim() != TestConfig.qrContent) {
      if (!state.scan.otherCode) {
        state = state.copyWith(scan: state.scan.copyWith(otherCode: true));
      }
      return;
    }
    _stopCountdown();
    unawaited(ref.read(successFeedbackProvider).vibrate());
    state = state.copyWith(
      qr: QrResult(
        outcome: QrOutcome.read,
        elapsed: _now().difference(startedAt),
      ),
      qrDone: true,
      screen: TestScreen.steps,
    );
  }

  void toggleTorch() => state = state.copyWith(
        scan: state.scan.copyWith(torchOn: !state.scan.torchOn),
      );

  /// La camera a eteint la lampe, ou n'en a pas
  void torchOff() {
    if (state.scan.torchOn) {
      state = state.copyWith(scan: state.scan.copyWith(torchOn: false));
    }
  }

  /// « Passer a l'etape suivante » : le QR sera verifie sur place
  void skipQr() {
    _stopCountdown();
    state = state.copyWith(
      cameraDone: true,
      qr: const QrResult(),
      qrDone: true,
      screen: TestScreen.steps,
    );
  }

  /// « Continuer sans caméra »
  void skipCamera() {
    state = state.copyWith(
      cameraDone: true,
      qr: const QrResult(),
      qrDone: true,
      screen: TestScreen.verdict,
    );
  }

  /// « Continuer sans réussir » apres le delai depasse
  void giveUpQr() {
    state = state.copyWith(
      qr: const QrResult(outcome: QrOutcome.failed),
      qrDone: true,
      screen: TestScreen.verdict,
    );
  }

  /// Le benevole quitte la camera (retour, autre application)
  void leaveScan() {
    if (state.screen != TestScreen.qrScan) return;
    _stopCountdown();
    _show(TestScreen.steps);
  }

  void _stopCountdown() {
    _countdown?.cancel();
    _countdown = null;
  }

  // ------------------------------------------------------ Son et vibration

  /// « Tester le son et la vibration »
  Future<void> testFeedback() async {
    _show(TestScreen.feedback);
    await ref.read(successFeedbackProvider).play();
  }

  /// « Rejouer »
  Future<void> replayFeedback() => ref.read(successFeedbackProvider).play();

  void answerSound({required bool heard}) =>
      state = state.copyWith(sound: heard);

  void answerVibration({required bool felt}) =>
      state = state.copyWith(vibration: felt);

  // ------------------------------------------------------ Verdict

  /// « Voir le résultat »
  void showVerdict() {
    if (state.screen == TestScreen.feedback) {
      if (!state.feedbackAnswered) return;
      state = state.copyWith(feedbackDone: true);
    }
    if (state.next == NextStep.done) _show(TestScreen.verdict);
  }

  Verdict get verdict => computeVerdict(state.results);

  /// Message WhatsApp du resultat
  String get message => composeMessage(
        name: state.name,
        reference: state.reference,
        verdict: verdict,
        results: state.results,
      );

  /// « Envoyer mon résultat ». Faux si WhatsApp ne s'est pas ouvert : le
  /// message est alors copie.
  Future<bool> sendResult() {
    final text = message;
    return ref.read(resultSenderProvider).send(whatsappLink(text), text);
  }

  /// « Refaire le test » : le nom et le telephone restent, le reste repart
  Future<void> restart() async {
    _stopCountdown();
    _scanStartedAt = null;
    state = TestFlowState(
      reference: createReference(ref.read(referenceRandomProvider)),
      name: state.name,
      system: state.system,
    );
    await _probeReader();
  }

  /// Touche retour d'Android. Faux quand l'application peut se fermer.
  bool back() {
    switch (state.screen) {
      case TestScreen.welcome:
        return false;
      case TestScreen.qrScan:
        leaveScan();
      case TestScreen.cameraProblem ||
            TestScreen.qrNotRead ||
            TestScreen.feedback:
        _show(TestScreen.steps);
      case TestScreen.steps:
        _show(TestScreen.welcome);
      case TestScreen.verdict:
        final compatible = state.system?.compatible ?? true;
        _show(compatible ? TestScreen.steps : TestScreen.welcome);
    }
    return true;
  }

  void _show(TestScreen screen) => state = state.copyWith(screen: screen);
}

final testFlowProvider = NotifierProvider<TestFlowController, TestFlowState>(
  TestFlowController.new,
);
