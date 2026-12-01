import 'package:flutter/material.dart';

/// Grand rond d'icone, en tete des ecrans d'etat et des verdicts
class Seal extends StatelessWidget {
  const Seal({
    super.key,
    required this.child,
    required this.background,
    this.border,
  });

  final Widget child;
  final Color background;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      height: 112,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: border == null ? null : Border.all(color: border!, width: 2),
      ),
      child: Center(child: child),
    );
  }
}
