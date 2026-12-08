import 'package:flutter/material.dart';

/// Dark-first palette for the trading UI.
abstract final class AppColors {
  static const Color background = Color(0xFF0A1020);
  static const Color surface = Color(0xFF111A2E);
  static const Color surfaceHigh = Color(0xFF18233A);
  static const Color border = Color(0xFF233049);
  static const Color textPrimary = Color(0xFFE7ECF5);
  static const Color textSecondary = Color(0xFF8D98AE);
  static const Color textMuted = Color(0xFF5F6B82);
  static const Color accent = Color(0xFF4C8DFF);
  static const Color positive = Color(0xFF22C55E);
  static const Color negative = Color(0xFFF0505A);
  static const Color warning = Color(0xFFF5A524);

  /// Color for a signed value: green above zero, red below, grey at zero.
  static Color forSign(int sign) => switch (sign) {
    > 0 => positive,
    < 0 => negative,
    _ => textSecondary,
  };
}
