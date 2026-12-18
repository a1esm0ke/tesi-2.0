import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/design_tokens.dart';

/// Helper/widget for PaperInput decoration consistent with inputDecorationTheme.
/// Adds optional suffix unit, numeric keyboard hint, helper/error.
class PaperInput extends StatelessWidget {
  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final String? suffixText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onEditingComplete;
  final FormFieldValidator<String>? validator;
  final bool enabled;
  final bool autofocus;
  final int? maxLines;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? prefixIcon;
  final Widget? suffixIcon;

  const PaperInput({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.suffixText,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
    this.onEditingComplete,
    this.validator,
    this.enabled = true,
    this.autofocus = false,
    this.maxLines = 1,
    this.maxLength,
    this.inputFormatters,
    this.prefixIcon,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AlbumColors>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TextFormField(
      controller: controller,
      enabled: enabled,
      autofocus: autofocus,
      maxLines: maxLines,
      maxLength: maxLength,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      onEditingComplete: onEditingComplete,
      validator: validator,
      style: TextStyle(
        fontFamily: DesignTokens.fontBody,
        fontSize: DesignTokens.fontSizeBodyL,
        fontWeight: FontWeight.w500,
        color: isDark ? colors!.notteText : colors!.ink,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helperText,
        errorText: errorText,
        suffixText: suffixText,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        counterText: '',
        filled: true,
        fillColor: isDark ? colors.notteRaised : colors.card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusS),
          borderSide: BorderSide(
            color: isDark ? colors.notteOutline : colors.inkSoft,
            width: 1.5,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusS),
          borderSide: BorderSide(
            color: isDark ? colors.notteOutline : colors.inkSoft,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusS),
          borderSide: BorderSide(
            color: isDark ? colors.azzurroLight : colors.azzurro,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusS),
          borderSide: BorderSide(
            color: isDark ? colors.rossoLight : colors.rossoDeep,
            width: 2,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusS),
          borderSide: BorderSide(
            color: isDark ? colors.rossoLight : colors.rossoDeep,
            width: 2,
          ),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusS),
          borderSide: BorderSide(
            color: (isDark ? colors.notteOutline : colors.inkSoft).withOpacity(0.4),
            width: 1.5,
          ),
        ),
        labelStyle: TextStyle(
          fontFamily: DesignTokens.fontBody,
          fontSize: DesignTokens.fontSizeBodyM,
          fontWeight: FontWeight.w500,
          color: isDark ? colors.notteTextSoft : colors.inkSoft,
        ),
        hintStyle: TextStyle(
          fontFamily: DesignTokens.fontBody,
          fontSize: DesignTokens.fontSizeBodyM,
          fontWeight: FontWeight.w500,
          color: (isDark ? colors.notteTextSoft : colors.inkSoft).withOpacity(0.6),
        ),
        helperStyle: TextStyle(
          fontFamily: DesignTokens.fontBody,
          fontSize: DesignTokens.fontSizeBodyM,
          fontWeight: FontWeight.w500,
          color: isDark ? colors.notteTextSoft : colors.inkSoft,
        ),
        errorStyle: TextStyle(
          fontFamily: DesignTokens.fontBody,
          fontSize: DesignTokens.fontSizeBodyM,
          fontWeight: FontWeight.w500,
          color: isDark ? colors.rossoLight : colors.rossoDeep,
        ),
        floatingLabelStyle: TextStyle(
          fontFamily: DesignTokens.fontBody,
          fontSize: DesignTokens.fontSizeBodyM,
          fontWeight: FontWeight.w700,
          color: isDark ? colors.azzurroLight : colors.azzurro,
        ),
        suffixIconColor: isDark ? colors.notteTextSoft : colors.inkSoft,
        prefixIconColor: isDark ? colors.notteTextSoft : colors.inkSoft,
      ),
    );
  }
}

/// Numeric PaperInput with unit suffix and proper keyboard.
class NumericPaperInput extends StatelessWidget {
  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final String unit;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  const NumericPaperInput({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    required this.unit,
    this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) => PaperInput(
        controller: controller,
        label: label,
        hint: hint,
        helperText: helperText,
        errorText: errorText,
        suffixText: unit,
        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: false),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
        ],
        onChanged: onChanged,
        enabled: enabled,
      );
}