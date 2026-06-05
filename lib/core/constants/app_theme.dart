import 'package:flutter/material.dart';

// AppTheme — Design system constants derived from SRS GUI screenshots
// SRS Figures 3.1.4, 3.1.5, 3.1.6, 3.3.6 show dark navy + teal accent
class AppTheme {
  AppTheme._();

  // Colours from SRS screenshots
  static const Color backgroundPrimary   = Color(0xFF0D1B2A);
  static const Color backgroundSecondary = Color(0xFF152236);
  static const Color backgroundTertiary  = Color(0xFF1C2E42);
  static const Color accentTeal          = Color(0xFF00BFA5);
  static const Color accentBlue          = Color(0xFF1565C0);
  static const Color textPrimary         = Color(0xFFFFFFFF);
  static const Color textSecondary       = Color(0xFFB0BEC5);
  static const Color textHint            = Color(0xFF607D8B);
  static const Color errorRed            = Color(0xFFEF5350);
  static const Color successGreen        = Color(0xFF4CAF50);
  static const Color warningAmber        = Color(0xFFFF8F00);
  static const Color borderColor         = Color(0xFF263547);

  // Text styles
  static const TextStyle heading1 = TextStyle(
      fontSize: 24, fontWeight: FontWeight.bold, color: textPrimary);
  static const TextStyle heading2 = TextStyle(
      fontSize: 18, fontWeight: FontWeight.w600, color: textPrimary);
  static const TextStyle heading3 = TextStyle(
      fontSize: 16, fontWeight: FontWeight.w500, color: textPrimary);
  static const TextStyle bodyPrimary = TextStyle(
      fontSize: 14, color: textPrimary);
  static const TextStyle bodySecondary = TextStyle(
      fontSize: 14, color: textSecondary);
  static const TextStyle caption = TextStyle(
      fontSize: 12, color: textHint);
  static const TextStyle labelButton = TextStyle(
      fontSize: 15, fontWeight: FontWeight.w600, color: textPrimary,
      letterSpacing: 0.5);

  // Decoration helpers
  static InputDecoration inputDecoration(String label, {String? hint}) =>
      InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: textSecondary),
        hintStyle: const TextStyle(color: textHint),
        filled: true,
        fillColor: backgroundTertiary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: accentTeal, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: errorRed),
        ),
      );

  static ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: accentTeal,
    foregroundColor: textPrimary,
    minimumSize: const Size(double.infinity, 50),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    textStyle: labelButton,
  );

  static ButtonStyle secondaryButtonStyle = OutlinedButton.styleFrom(
    foregroundColor: accentTeal,
    minimumSize: const Size(double.infinity, 50),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    side: const BorderSide(color: accentTeal),
    textStyle: labelButton,
  );

  static ThemeData get themeData => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: backgroundPrimary,
    colorScheme: const ColorScheme.dark(
      primary: accentTeal,
      secondary: accentBlue,
      surface: backgroundSecondary,
      error: errorRed,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: backgroundSecondary,
      elevation: 0,
      titleTextStyle: heading2,
      iconTheme: IconThemeData(color: textPrimary),
    ),
    cardTheme: CardTheme(
      color: backgroundSecondary,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: borderColor, width: 0.5),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(style: primaryButtonStyle),
  );
}
