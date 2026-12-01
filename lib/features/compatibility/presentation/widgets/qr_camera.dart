import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/theme/app_colors.dart';
import '../../application/test_results.dart';

/// Construit la vue camera. Les tests la remplacent : la camera n'existe
/// pas hors du telephone.
typedef QrCameraBuilder = Widget Function({
  required bool torchOn,
  required void Function({required String resolution, required bool torch})
      onStarted,
  required ValueChanged<CameraOutcome> onFailed,
  required ValueChanged<String> onCode,
  required VoidCallback onTorchOff,
});

final qrCameraBuilderProvider = Provider<QrCameraBuilder>(
  (ref) => ({
    required torchOn,
    required onStarted,
    required onFailed,
    required onCode,
    required onTorchOff,
  }) =>
      QrCamera(
        torchOn: torchOn,
        onStarted: onStarted,
        onFailed: onFailed,
        onCode: onCode,
        onTorchOff: onTorchOff,
      ),
);

/// Camera arriere qui lit les QR codes. Ouverte a l'affichage, fermee au
/// depart de l'ecran : chaque essai repart d'une camera neuve. Le
/// [StatefulWidget] ne possede que le controleur de la camera.
class QrCamera extends StatefulWidget {
  const QrCamera({
    super.key,
    required this.torchOn,
    required this.onStarted,
    required this.onFailed,
    required this.onCode,
    required this.onTorchOff,
  });

  final bool torchOn;

  /// La camera tourne : resolution, et presence d'une lampe
  final void Function({required String resolution, required bool torch})
      onStarted;
  final ValueChanged<CameraOutcome> onFailed;
  final ValueChanged<String> onCode;

  /// La lampe s'est eteinte, ou la camera n'en a pas
  final VoidCallback onTorchOff;

  @override
  State<QrCamera> createState() => _QrCameraState();
}

class _QrCameraState extends State<QrCamera> {
  final _camera = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );
  bool _reported = false;

  @override
  void initState() {
    super.initState();
    _camera.addListener(_onCameraChanged);
  }

  @override
  void didUpdateWidget(QrCamera old) {
    super.didUpdateWidget(old);
    if (widget.torchOn != old.torchOn) _syncTorch();
  }

  void _onCameraChanged() {
    final value = _camera.value;
    final error = value.error;
    if (!_reported && error != null) {
      _reported = true;
      widget.onFailed(switch (error.errorCode) {
        MobileScannerErrorCode.permissionDenied => CameraOutcome.denied,
        MobileScannerErrorCode.unsupported => CameraOutcome.missing,
        _ => CameraOutcome.failed,
      });
      return;
    }
    if (!_reported && value.isRunning && !value.size.isEmpty) {
      _reported = true;
      final size = value.size;
      widget.onStarted(
        resolution: '${size.longestSide.round()} × '
            '${size.shortestSide.round()}',
        torch: value.torchState != TorchState.unavailable,
      );
    }
    _syncTorch();
  }

  // Aligne la lampe sur le bouton de l'ecran
  void _syncTorch() {
    final value = _camera.value;
    if (!value.isRunning) return;
    if (value.torchState == TorchState.unavailable) {
      if (widget.torchOn) widget.onTorchOff();
      return;
    }
    final on = value.torchState == TorchState.on;
    if (on != widget.torchOn) unawaited(_camera.toggleTorch());
  }

  @override
  void dispose() {
    _camera.removeListener(_onCameraChanged);
    unawaited(_camera.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.nuit,
      child: MobileScanner(
        controller: _camera,
        onDetect: (capture) {
          for (final barcode in capture.barcodes) {
            final code = barcode.rawValue;
            if (code != null && code.trim().isNotEmpty) {
              widget.onCode(code);
              return;
            }
          }
        },
        // L'ecran du test dit lui-meme ce qui ne va pas
        errorBuilder: (context, error) =>
            const ColoredBox(color: AppColors.nuit),
        placeholderBuilder: (context) =>
            const ColoredBox(color: AppColors.nuit),
      ),
    );
  }
}

