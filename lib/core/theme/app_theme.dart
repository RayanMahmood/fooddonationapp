import 'package:flutter/material.dart';
import '../tokens/app_tokens.dart';

abstract class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppTokens.background,
      colorScheme: const ColorScheme.light(
        primary: AppTokens.primary,
        surface: AppTokens.surface,
        onSurface: AppTokens.text,
        onPrimary: Colors.white,
        error: AppTokens.error,
      ),
      cardTheme: const CardThemeData(
        color: AppTokens.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppTokens.cardRadius)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppTokens.inputBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.inputRadius),
          borderSide: const BorderSide(color: AppTokens.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.inputRadius),
          borderSide: const BorderSide(color: AppTokens.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.inputRadius),
          borderSide: const BorderSide(color: AppTokens.primary, width: 2),
        ),
        hintStyle: const TextStyle(color: AppTokens.mutedText),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTokens.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.buttonRadius),
          ),
          textStyle: const TextStyle(
            fontWeight: AppTokens.buttonWeight,
            fontSize: 16,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTokens.primary,
          side: const BorderSide(color: AppTokens.primary, width: 1.5),
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.buttonRadius),
          ),
          textStyle: const TextStyle(
            fontWeight: AppTokens.buttonWeight,
            fontSize: 16,
          ),
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: AppTokens.text,
          fontWeight: AppTokens.headingWeight,
          fontSize: 28,
        ),
        headlineMedium: TextStyle(
          color: AppTokens.text,
          fontWeight: AppTokens.headingWeight,
          fontSize: 22,
        ),
        titleLarge: TextStyle(
          color: AppTokens.text,
          fontWeight: AppTokens.headingWeight,
          fontSize: 18,
        ),
        bodyLarge: TextStyle(
          color: AppTokens.text,
          fontSize: 16,
        ),
        bodyMedium: TextStyle(
          color: AppTokens.mutedText,
          fontSize: 14,
        ),
      ),
    );
  }
}
