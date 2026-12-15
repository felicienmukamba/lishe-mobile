import 'package:flutter/material.dart';

/// Thème clair et contrasté, lisible en plein soleil, aux cibles tactiles
/// d'au moins 52 px.
abstract final class AppColors {
  static const primary = Color(0xFF0B5D3B);
  static const ink = Color(0xFF15201B);
  static const muted = Color(0xFF52605A);
  static const background = Color(0xFFF3F6F4);
  static const outline = Color(0xFFB9C4BE);

  static const draft = Color(0xFF52605A);
  static const ready = Color(0xFF1456A0);
  static const syncing = Color(0xFF8A5200);
  static const synced = Color(0xFF0B6B3A);
  static const error = Color(0xFFB3261E);
}

abstract final class AppTheme {
  static const touchTarget = 52.0;

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      surface: Colors.white,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.muted,
      error: AppColors.error,
      outline: AppColors.outline,
    );
    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    const buttonText = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: rounded.copyWith(
          side: const BorderSide(color: Color(0xFFDCE3DF)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.outline, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, touchTarget),
          shape: rounded,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, touchTarget),
          shape: rounded,
          textStyle: buttonText,
          side: const BorderSide(color: AppColors.outline, width: 1.5),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
