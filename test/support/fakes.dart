import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:izi_test/core/device/app_settings.dart';
import 'package:izi_test/core/device/device_probe.dart';
import 'package:izi_test/core/feedback/success_feedback.dart';
import 'package:izi_test/core/time/clock.dart';
import 'package:izi_test/features/compatibility/application/test_flow_controller.dart';
import 'package:izi_test/features/compatibility/application/test_results.dart';
import 'package:izi_test/features/compatibility/data/result_sender.dart';
import 'package:izi_test/features/compatibility/presentation/widgets/qr_camera.dart';

/// Telephone simule
class FakeProbe extends DeviceProbe {
  const FakeProbe({
    this.version = '14',
    this.model = 'Samsung SM-A165F',
    this.reader = ReaderState.ok,
  });

  final String version;
  final String model;
  final ReaderState reader;

  @override
  Future<DeviceFacts> facts() async => (
        version: version,
        major: int.tryParse(version.split('.').first),
        model: model,
      );

  @override
  Future<ReaderState> stickerReader() async => reader;
}

/// Son et vibration comptes, jamais joues
class RecordingFeedback extends SuccessFeedback {
  int played = 0;
  int vibrated = 0;

  @override
  Future<void> play() async => played++;

  @override
  Future<void> vibrate() async => vibrated++;
}

/// Envoi simule : WhatsApp s'ouvre ou non
class FakeSender extends ResultSender {
  FakeSender({this.opens = true});

  final bool opens;
  final sent = <String>[];

  @override
  Future<bool> send(Uri link, String message) async {
    sent.add(message);
    return opens;
  }
}

/// Camera simulee : le test declenche lui-meme ses evenements
class FakeCamera {
  void Function({required String resolution, required bool torch})? onStarted;
  ValueChanged<CameraOutcome>? onFailed;
  ValueChanged<String>? onCode;
  bool torchOn = false;

  void start({bool torch = true}) =>
      onStarted!(resolution: '1920 × 1080', torch: torch);

  Widget build({
    required bool torchOn,
    required void Function({required String resolution, required bool torch})
        onStarted,
    required ValueChanged<CameraOutcome> onFailed,
    required ValueChanged<String> onCode,
    required VoidCallback onTorchOff,
  }) {
    this.onStarted = onStarted;
    this.onFailed = onFailed;
    this.onCode = onCode;
    this.torchOn = torchOn;
    return const ColoredBox(color: Colors.black);
  }
}

/// Horloge que le test avance
class FakeClock {
  DateTime now = DateTime(2026, 12, 13, 18);

  void advance(Duration duration) => now = now.add(duration);
}

/// Toutes les dependances du parcours remplacees
class TestWorld {
  TestWorld({
    this.probe = const FakeProbe(),
    bool whatsappOpens = true,
  }) : sender = FakeSender(opens: whatsappOpens);

  final FakeProbe probe;
  final FakeSender sender;
  final feedback = RecordingFeedback();
  final camera = FakeCamera();
  final clock = FakeClock();
  int settingsOpened = 0;

  List<Override> get overrides => [
        deviceProbeProvider.overrideWithValue(probe),
        successFeedbackProvider.overrideWithValue(feedback),
        resultSenderProvider.overrideWithValue(sender),
        qrCameraBuilderProvider.overrideWithValue(camera.build),
        clockProvider.overrideWithValue(() => clock.now),
        referenceRandomProvider.overrideWithValue(Random(7)),
        openAppSettingsProvider.overrideWithValue(() async => settingsOpened++),
      ];
}
