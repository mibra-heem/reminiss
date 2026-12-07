import 'package:flutter/material.dart';
import 'package:reminiss/core/extensions/context_extension.dart';

class MyField extends StatelessWidget {
  const MyField({
    required this.controller,
    this.matchField = '',
    this.validator,
    this.filled = true,
    this.fillColor,
    this.obscureText = false,
    this.validatePassword = false,
    this.keyboardType,
    this.readOnly = false,
    this.suffixIcon,
    this.prefixIcon,
    this.prefixIconData,
    this.hintText,
    this.hintStyle,
    this.overrideValidator = false,
    this.isTextArea = false,
    this.maxLines,
    this.counterText,
    this.maxLength,
    this.isFocusOnTapOutside = true,
    this.enableColor,
    this.focusColor,
    this.borderColor,
    this.enabled = true,
    this.required = true,
    this.onTap,
    this.onChanged,
    super.key,
  });

  final TextEditingController controller;
  final String matchField;
  final String? Function(String?)? validator;
  final bool filled;
  final Color? fillColor;
  final bool obscureText;
  final bool validatePassword;
  final bool readOnly;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final IconData? prefixIconData;
  final String? hintText;
  final TextInputType? keyboardType;
  final TextStyle? hintStyle;
  final bool overrideValidator;
  final int? maxLines;
  final bool isTextArea;
  final String? counterText;
  final int? maxLength;
  final bool isFocusOnTapOutside;
  final Color? borderColor;
  final Color? enableColor;
  final Color? focusColor;
  final bool enabled;
  final bool required;
  final VoidCallback? onTap;
  final void Function(String)? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: overrideValidator
          ? validator
          : (value) {
              if(!required) return null;
              if (value == null || value == '') {
                return 'This field is required.';
              }
              return validator?.call(value);
            },
      onTapOutside: isFocusOnTapOutside
          ? (_) => FocusScope.of(context).unfocus()
          : null,
      onTap: onTap,
      onChanged: onChanged,
      obscureText: obscureText,
      readOnly: readOnly,
      keyboardType: keyboardType,
      maxLines: isTextArea ? 4 : 1,
      maxLength: isTextArea ? maxLength : null,
      style: TextStyle(
        fontSize: 16,
        color: Theme.of(context).colorScheme.onSurface,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
        ),
        prefixIcon: prefixIcon ?? Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFF6B9D), Color(0xFFFF8E8E)],
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(prefixIconData, color: Colors.white, size: 20),
        ),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: context.isDark
            ? const Color(0xFF1A1A3E).withOpacity(0.8)
            : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: context.isDark
                ? Colors.white.withOpacity(0.1)
                : const Color(0xFFE8ECFF),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: context.isDark
                ? Colors.white.withOpacity(0.1)
                : const Color(0xFFE8ECFF),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFFF6B9D), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
    );
  }
}
