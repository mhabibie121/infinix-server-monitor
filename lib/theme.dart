import 'package:flutter/material.dart';

class AppColors {
  static const bgObsidian = Color(0xFF090D16);
  static const cardDark = Color(0xFF111827);
  static const cardDeep = Color(0xFF05080F);
  static const borderSlate = Color(0xFF1E293B);
  static const cyan = Color(0xFF22D3EE);
  static const blue = Color(0xFF3B82F6);
  static const emerald = Color(0xFF34D399);
  static const amber = Color(0xFFFBBF24);
  static const violet = Color(0xFFA78BFA);
  static const rose = Color(0xFFFB7185);
  static const textPrimary = Color(0xFFF1F5F9);
  static const textMuted = Color(0xFF94A3B8);
  static const textDim = Color(0xFF64748B);
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.bgObsidian,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.cyan,
      secondary: AppColors.emerald,
      surface: AppColors.cardDark,
    ),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w700,
        fontFamily: 'monospace',
      ),
      titleMedium: TextStyle(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
        fontFamily: 'monospace',
      ),
      bodyMedium: TextStyle(color: AppColors.textPrimary),
      bodySmall: TextStyle(color: AppColors.textMuted),
    ),
  );
}
