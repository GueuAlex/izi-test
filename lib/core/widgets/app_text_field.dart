import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Champ de saisie : libelle au-dessus, mention « facultatif » si besoin,
/// message d'erreur en dessous.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.optional = false,
    this.hint,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.validator,
    this.onSubmitted,
    this.obscureText = false,
    this.autocorrect = true,
    this.autofocus = false,
    this.enabled = true,
    this.monospace = false,
  });

  final TextEditingController controller;
  final String label;
  final bool optional;
  final String? hint;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onSubmitted;

  /// Masque la saisie (mot de passe)
  final bool obscureText;
  final bool autocorrect;
  final bool autofocus;
  final bool enabled;

  /// Police a chasse fixe, pour une cle ou un code
  final bool monospace;

  static OutlineInputBorder _border(Color color, double width) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    final labelStyle = AppText.corps.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: AppColors.encre2,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            children: [
              if (optional)
                TextSpan(
                  text: ' · facultatif',
                  style: labelStyle.copyWith(
                    fontWeight: FontWeight.w400,
                    color: AppColors.encre3,
                  ),
                ),
            ],
          ),
          style: labelStyle,
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          textCapitalization: textCapitalization,
          autofillHints: autofillHints,
          validator: validator,
          onFieldSubmitted: onSubmitted,
          obscureText: obscureText,
          autocorrect: autocorrect && !obscureText,
          enableSuggestions: autocorrect && !obscureText,
          autofocus: autofocus,
          enabled: enabled,
          style: monospace
              ? AppText.code.copyWith(fontSize: 17, color: AppColors.encre)
              : AppText.corps.copyWith(fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppText.corps.copyWith(
              fontSize: 15,
              color: AppColors.encre3,
            ),
            filled: true,
            fillColor: AppColors.carte,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 15,
            ),
            enabledBorder: _border(AppColors.trait, 1.5),
            disabledBorder: _border(AppColors.trait, 1.5),
            focusedBorder: _border(AppColors.bordeaux700, 2),
            errorBorder: _border(AppColors.erreur, 1.5),
            focusedErrorBorder: _border(AppColors.erreur, 2),
            errorStyle: AppText.mention.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.erreur,
            ),
          ),
        ),
      ],
    );
  }
}
