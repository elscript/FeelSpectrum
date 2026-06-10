import 'package:flutter/material.dart';

class AppTheme {
  static const Color bg = Color(0xFF0D0B14);
  static const Color surface = Color(0xFF141020);
  static const Color surface2 = Color(0xFF1C1730);
  static const Color accent = Color(0xFF7C5CBF);
  static const Color accent2 = Color(0xFFA87ADF);
  static const Color textPrimary = Color(0xFFE8E2F5);
  static const Color textMuted = Color(0xFF9588B8);
  static const Color textDim = Color(0xFF5A5077);
  static const Color border = Color(0x2E8C6EDC);

  // Emotion colors
  static const Color sadBlue = Color(0xFF4A90D9);
  static const Color fearPurple = Color(0xFF9B59B6);
  static const Color angryRed = Color(0xFFD9624A);
  static const Color joyYellow = Color(0xFFF5C842);
  static const Color calmGreen = Color(0xFF4AC9A0);
  static const Color shamePink = Color(0xFFE07A9B);

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: accent,
          secondary: accent2,
          surface: surface,
          onSurface: textPrimary,
        ),
        fontFamily: 'SF Pro Display',
        textTheme: const TextTheme(
          displayMedium: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w500,
            color: textPrimary,
            letterSpacing: 0.3,
          ),
          headlineSmall: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: textPrimary,
          ),
          bodyLarge: TextStyle(fontSize: 16, color: textPrimary, height: 1.6),
          bodyMedium: TextStyle(fontSize: 14, color: textMuted, height: 1.6),
          labelSmall: TextStyle(
            fontSize: 11,
            color: textDim,
            letterSpacing: 1.5,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surface2,
          hintStyle: const TextStyle(color: textDim, fontSize: 14),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: border, width: 0.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: border, width: 0.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: accent, width: 1),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 50),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
            textStyle: const TextStyle(
                fontSize: 15, fontWeight: FontWeight.w500),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: textMuted,
            minimumSize: const Size(double.infinity, 46),
            side: const BorderSide(color: border, width: 0.5),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
            textStyle: const TextStyle(fontSize: 13),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: bg,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w500,
          ),
          iconTheme: IconThemeData(color: textMuted),
        ),
        dividerTheme:
            const DividerThemeData(color: border, thickness: 0.5, space: 0),
      );
}
