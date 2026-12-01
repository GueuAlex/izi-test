import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/test_flow_controller.dart';
import '../../application/test_flow_state.dart';
import 'camera_problem_screen.dart';
import 'feedback_screen.dart';
import 'qr_not_read_screen.dart';
import 'qr_scan_screen.dart';
import 'steps_screen.dart';
import 'verdict_screen.dart';
import 'welcome_screen.dart';

/// Affiche l'ecran du parcours. La touche retour d'Android remonte d'un
/// ecran ; depuis l'accueil, elle ferme l'application.
///
/// Pas d'animation entre les ecrans : la camera d'un ecran qui part doit
/// etre fermee avant que la suivante s'ouvre.
class TestFlowScreen extends ConsumerWidget {
  const TestFlowScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screen = ref.watch(testFlowProvider.select((s) => s.screen));

    return PopScope(
      canPop: screen == TestScreen.welcome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) ref.read(testFlowProvider.notifier).back();
      },
      child: switch (screen) {
        TestScreen.welcome => const WelcomeScreen(),
        TestScreen.steps => const StepsScreen(),
        TestScreen.cameraProblem => const CameraProblemScreen(),
        TestScreen.qrScan => const QrScanScreen(),
        TestScreen.qrNotRead => const QrNotReadScreen(),
        TestScreen.feedback => const FeedbackScreen(),
        TestScreen.verdict => const VerdictScreen(),
      },
    );
  }
}
