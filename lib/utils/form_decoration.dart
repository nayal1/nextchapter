import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

InputDecoration appInputDecoration(
  BuildContext context,
  String label,
  IconData icon, {
  Widget? suffix,
  String? hint,
}) {
  final c = AppColors.of(context);

  OutlineInputBorder border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color),
      );

  return InputDecoration(
    labelText: label,
    hintText: hint,
    labelStyle: TextStyle(color: c.muted),
    hintStyle: TextStyle(color: c.muted),
    prefixIcon: Icon(icon, color: c.muted),
    suffixIcon: suffix,
    filled: true,
    fillColor: c.chip,
    border: border(Colors.transparent),
    enabledBorder: border(Colors.transparent),
    focusedBorder: border(c.accent),
    errorBorder: border(c.heart),
    focusedErrorBorder: border(c.heart),
  );
}