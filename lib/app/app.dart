import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/system_bars.dart';
import '../features/compatibility/presentation/screens/test_flow_screen.dart';

/// Application du test de compatibilite
class IziTestApp extends StatelessWidget {
  const IziTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Test IziAdmin',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const SystemBarsStyle(child: TestFlowScreen()),
    );
  }
}
