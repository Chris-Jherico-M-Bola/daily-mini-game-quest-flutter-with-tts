import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color background = Color(0xFFF8FAFC);
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color blue = Color(0xFF3B82F6);
  static const Color green = Color(0xFF22C55E);
  static const Color yellow = Color(0xFFFACC15);

  static ThemeData get theme {
    final base = ThemeData.light(useMaterial3: true);
    final textTheme = GoogleFonts.nunitoTextTheme(base.textTheme).copyWith(
      displayLarge: GoogleFonts.nunito(fontWeight: FontWeight.w900),
      displayMedium: GoogleFonts.nunito(fontWeight: FontWeight.w900),
      headlineLarge: GoogleFonts.nunito(fontWeight: FontWeight.w900),
      headlineMedium: GoogleFonts.nunito(fontWeight: FontWeight.w900),
      titleLarge: GoogleFonts.nunito(fontWeight: FontWeight.w800),
      bodyLarge: GoogleFonts.nunito(fontWeight: FontWeight.w700),
      bodyMedium: GoogleFonts.nunito(fontWeight: FontWeight.w700),
      labelLarge: GoogleFonts.nunito(fontWeight: FontWeight.w900),
    );

    return base.copyWith(
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      colorScheme: base.colorScheme.copyWith(
        primary: blue,
        secondary: green,
        surface: Colors.white,
      ),
    );
  }
}
