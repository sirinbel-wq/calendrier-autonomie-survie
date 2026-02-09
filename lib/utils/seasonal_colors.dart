import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum Season { printemps, ete, automne, hiver }

Season getSeason(DateTime date) {
  if (date.month >= 3 && date.month <= 5) {
    return Season.printemps;
  } else if (date.month >= 6 && date.month <= 8) {
    return Season.ete;
  } else if (date.month >= 9 && date.month <= 11) {
    return Season.automne;
  } else {
    return Season.hiver;
  }
}

// Gradients par saison
final Map<Season, LinearGradient> seasonalGradients = {
  Season.printemps: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [const Color(0xFF2D5016), const Color(0xFF6B8E23)],
  ),
  Season.ete: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [const Color(0xFFFFB830), const Color(0xFFFFA500)],
  ),
  Season.automne: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [const Color(0xFFD2691E), const Color(0xFFFF8C00)],
  ),
  Season.hiver: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [const Color(0xFF4A90E2), const Color(0xFF87CEEB)],
  ),
};

// Couleurs secondaires
final Map<Season, Color> seasonalAccent = {
  Season.printemps: const Color(0xFF90EE90),
  Season.ete: const Color(0xFFFFD700),
  Season.automne: const Color(0xFFF4A460),
  Season.hiver: const Color(0xFFB0C4DE),
};

// Thèmes premium avec Material 3
final Map<Season, ThemeData> seasonalThemes = {
  Season.printemps: _buildTheme(
    seedColor: const Color(0xFF6B8E23),
    accentColor: const Color(0xFF90EE90),
  ),
  Season.ete: _buildTheme(
    seedColor: const Color(0xFFFFD700),
    accentColor: const Color(0xFFFFA500),
  ),
  Season.automne: _buildTheme(
    seedColor: const Color(0xFFD2691E),
    accentColor: const Color(0xFFF4A460),
  ),
  Season.hiver: _buildTheme(
    seedColor: const Color(0xFF87CEEB),
    accentColor: const Color(0xFFB0C4DE),
  ),
};

ThemeData _buildTheme({
  required Color seedColor,
  required Color accentColor,
}) {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.light,
    ),
    textTheme: GoogleFonts.poppinsTextTheme().copyWith(
      displayLarge: GoogleFonts.cormorantGaramond(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: const Color(0xFF2C3E50),
      ),
      displayMedium: GoogleFonts.cormorantGaramond(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF34495E),
      ),
      headlineSmall: GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF2C3E50),
      ),
      bodyLarge: GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF34495E),
      ),
      bodyMedium: GoogleFonts.poppins(
        fontSize: 14,
        color: const Color(0xFF7F8C8D),
      ),
    ),
    appBarTheme: AppBarTheme(
      elevation: 0,
      backgroundColor: Colors.transparent,
      titleTextStyle: GoogleFonts.cormorantGaramond(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: seedColor,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 8,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    ),
    cardTheme: CardThemeData( // FIX: Changed to CardThemeData
      elevation: 8,
      shadowColor: seedColor.withOpacity(0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),
  );
}
