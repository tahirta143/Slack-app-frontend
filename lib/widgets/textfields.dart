import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final String hintText;
  final Icon perFixIcon;
  final IconButton? suFixIcon;
  final TextEditingController textController;
  final bool obscure;
  final String? Function(String?)? validator;

  // New optional styling params
  final Color? fillColor;
  final Color? borderColor;
  final TextStyle? hintStyle;

  const CustomTextField({
    super.key,
    required this.hintText,
    required this.perFixIcon,
    this.suFixIcon,
    required this.textController,
    this.obscure = false,
    this.validator,
    this.fillColor,
    this.borderColor,
    this.hintStyle,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return TextFormField(
      controller: textController,
      obscureText: obscure,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle:
            hintStyle ??
            TextStyle(
              fontSize: 15,
              color: colorScheme.onSurface.withOpacity(0.6),
            ),
        prefixIcon: perFixIcon,
        prefixIconColor: colorScheme.primary,
        suffixIcon: suFixIcon,
        suffixIconColor: colorScheme.primary,
        filled: true,
        fillColor: fillColor ?? colorScheme.surface,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: borderColor ?? Colors.transparent),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: borderColor ?? colorScheme.primary,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
      ),
      style: TextStyle(color: colorScheme.onSurface),
      validator: validator,
    );
  }
}
