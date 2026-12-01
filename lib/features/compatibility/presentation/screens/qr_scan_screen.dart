import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/system_bars.dart';
import '../../../../core/widgets/link_text_button.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../application/test_flow_controller.dart';
import '../widgets/qr_camera.dart';
import '../widgets/round_control.dart';
import '../widgets/viewfinder.dart';

/// Camera ouverte : le benevole vise le QR code de test.
/// Le [StatefulWidget] ne possede que l'ecoute du cycle de vie : quitter
/// l'application ferme la camera et ramene a la liste des tests.
class QrScanScreen extends ConsumerStatefulWidget {
  const QrScanScreen({super.key});

  @override
  ConsumerState<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends ConsumerState<QrScanScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => ref.read(testFlowProvider.notifier).leaveScan(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scan = ref.watch(testFlowProvider.select((s) => s.scan));
    final torch = ref.watch(testFlowProvider.select((s) => s.camera.torch));
    final controller = ref.read(testFlowProvider.notifier);
    final camera = ref.watch(qrCameraBuilderProvider);
    final muted = AppText.corps.copyWith(
      color: Colors.white.withValues(alpha: 0.72),
    );

    return SystemBarsStyle(
      onDarkBackground: true,
      child: Scaffold(
        backgroundColor: AppColors.nuit,
        body: Stack(
          fit: StackFit.expand,
          children: [
            camera(
              torchOn: scan.torchOn,
              onStarted: controller.cameraStarted,
              onFailed: controller.cameraFailed,
              onCode: controller.codeRead,
              onTorchOff: controller.torchOff,
            ),
            // Voile pour garder les textes lisibles sur l'image
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.voile, Colors.transparent, AppColors.voile],
                  stops: [0, 0.45, 1],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.page),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const StatusChip(
                          label: 'Test du QR code',
                          icon: FluentIcons.qr_code_24_regular,
                        ),
                        const Spacer(),
                        Text(
                          _countdown(scan.remaining),
                          style: AppText.code.copyWith(
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Viewfinder(),
                          const SizedBox(height: AppSpacing.xl),
                          Text(
                            'Visez le QR code de test',
                            textAlign: TextAlign.center,
                            style: AppText.d3.copyWith(color: Colors.white),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Sur l’affiche, ou sur un autre écran',
                            textAlign: TextAlign.center,
                            style: muted,
                          ),
                          if (scan.otherCode) ...[
                            const SizedBox(height: AppSpacing.lg),
                            Semantics(
                              liveRegion: true,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.alerte,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.pill),
                                ),
                                child: Text(
                                  'Ce QR code n’est pas celui du test.',
                                  style: AppText.secondaire.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.encre,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (torch) ...[
                      RoundControl(
                        icon: FluentIcons.flashlight_24_regular,
                        label: 'Lampe',
                        selected: scan.torchOn,
                        onPressed: controller.toggleTorch,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    LinkTextButton(
                      label: 'Je n’ai pas d’autre écran',
                      color: Colors.white,
                      onPressed: controller.skipQr,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// « 0:45 », arrondi a la seconde superieure
  static String _countdown(Duration remaining) {
    final ms = remaining.inMilliseconds.clamp(0, 1 << 31);
    final seconds = (ms / 1000).ceil();
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }
}
