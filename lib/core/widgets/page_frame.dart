import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Ecran du parcours : contenu en haut, actions en bas.
/// Le tout defile si l'ecran est trop petit ; sinon les actions restent
/// collees au bas de l'ecran.
class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.content,
    this.actions = const [],
    this.background = AppColors.craie,
  });

  /// Contenu, en haut de l'ecran
  final List<Widget> content;
  final List<Widget> actions;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.page),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 2 * AppSpacing.page,
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ..._spaced(content),
                    const Spacer(),
                    if (actions.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      ..._spaced(actions, gap: AppSpacing.sm),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static List<Widget> _spaced(
    List<Widget> widgets, {
    double gap = AppSpacing.lg,
  }) =>
      [
        for (var i = 0; i < widgets.length; i++) ...[
          if (i > 0) SizedBox(height: gap),
          widgets[i],
        ],
      ];
}
