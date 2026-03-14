import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Paleta de colores orgánicos y cálidos
  static const Color primary = Color(0xFFE8845A);       // Terracota suave
  static const Color primaryLight = Color(0xFFF5A882);  // Durazno claro
  static const Color secondary = Color(0xFF7B9EA8);     // Azul grisáceo
  static const Color accent = Color(0xFFD4A5C9);        // Lavanda rosada
  static const Color backgroundTop = Color(0xFFFFF5EE); // Crema cálido
  static const Color backgroundBottom = Color(0xFFEDE8F5); // Lavanda muy suave
  static const Color textDark = Color(0xFF2D2A36);      // Casi negro cálido
  static const Color textMedium = Color(0xFF6B6478);    // Gris violáceo
  static const Color textLight = Color(0xFFA89FB0);     // Gris lavanda
  static const Color cardBg = Color(0xFFFFFBF8);        // Blanco crema
  static const Color success = Color(0xFF6BBF7E);       // Verde suave
  static const Color warning = Color(0xFFE8B84B);       // Ámbar
  static const Color error = Color(0xFFE87070);         // Rojo suave

  // Gradientes
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [backgroundTop, backgroundBottom],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, Color(0xFFD4607A)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFBF8), Color(0xFFF8F3FF)],
  );

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.nunitoTextTheme().copyWith(
          displayLarge: GoogleFonts.nunito(
            fontSize: 36,
            fontWeight: FontWeight.w800,
            color: textDark,
            letterSpacing: -0.5,
          ),
          displayMedium: GoogleFonts.nunito(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: textDark,
          ),
          headlineLarge: GoogleFonts.nunito(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: textDark,
          ),
          headlineMedium: GoogleFonts.nunito(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: textDark,
          ),
          bodyLarge: GoogleFonts.nunito(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: textMedium,
            height: 1.6,
          ),
          bodyMedium: GoogleFonts.nunito(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: textMedium,
            height: 1.5,
          ),
          labelLarge: GoogleFonts.nunito(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
        scaffoldBackgroundColor: backgroundTop,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: CupertinoPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
      );
}
