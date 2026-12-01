import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Accorde les barres du systeme a l'ecran affiche.
///
/// En bord a bord, l'application dessine sous la barre d'etat et sous la
/// barre de navigation du telephone : c'est donc elle qui decide de ce qu'on
/// voit derriere. Restent a sa charge la transparence des barres et la
/// luminosite de leurs icones.
///
/// Le detail qui compte est `systemNavigationBarContrastEnforced` a false :
/// sans lui, Android glisse un voile gris derriere la barre de navigation
/// des qu'il doute du contraste.
///
/// Pose une fois autour de toute l'application (fond clair), puis autour des
/// ecrans pleine couleur avec [onDarkBackground] selon leur fond. Les styles
/// tout faits `SystemUiOverlayStyle.light` et `.dark` ne conviennent pas :
/// ils peignent la barre de navigation en noir.
class SystemBarsStyle extends StatelessWidget {
  const SystemBarsStyle({
    super.key,
    required this.child,
    this.onDarkBackground = false,
  });

  final Widget child;

  /// Vrai sur un fond fonce : les icones des barres passent en clair
  final bool onDarkBackground;

  /// Style des barres pour un fond clair ou fonce
  static SystemUiOverlayStyle styleFor({required bool onDarkBackground}) {
    final icons = onDarkBackground ? Brightness.light : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      // Android lit la luminosite des icones...
      statusBarIconBrightness: icons,
      // ... iOS celle du fond
      statusBarBrightness:
          onDarkBackground ? Brightness.dark : Brightness.light,
      // Couleur et contraste ne valent que jusqu'a Android 14 : ensuite le
      // bord a bord est impose. L'application descend a Android 8, les deux
      // sont donc declares.
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: icons,
      systemNavigationBarContrastEnforced: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: styleFor(onDarkBackground: onDarkBackground),
      child: child,
    );
  }
}
