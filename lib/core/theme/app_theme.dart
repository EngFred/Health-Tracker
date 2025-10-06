import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App-wide theme configuration. Supports light/dark modes.
class AppTheme {
  // Custom color palette (health-focused: greens for progress, blues for calm)
  static const Color primaryGreen = Color(0xFF4CAF50);
  static const Color accentBlue = Color(0xFF2196F3);
  static const Color errorRed = Color(0xFFE57373);
  static const Color surfaceWhite = Color(0xFFFAFAFA);

  // Light theme
  static final ThemeData lightTheme = _buildTheme(Brightness.light);

  // Dark theme
  static final ThemeData darkTheme = _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final primaryColor = primaryGreen;
    final scaffoldBackground = isDark ? const Color(0xFF121212) : surfaceWhite;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      primarySwatch: _createMaterialColor(primaryGreen),
      scaffoldBackgroundColor: scaffoldBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryColor, width: 2),
        ),
      ),
      textTheme:
          GoogleFonts.poppinsTextTheme(
            ThemeData(brightness: brightness).textTheme,
          ).copyWith(
            bodyLarge: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
            headlineSmall: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
    );
  }

  /// Helper to create MaterialColor from hex for swatches.
  static MaterialColor _createMaterialColor(Color color) {
    List strengths = <double>[.05];
    Map<int, Color> swatch = {};
    final int r = color.red, g = color.green, b = color.blue;

    for (int i = 1; i < 10; i++) {
      strengths.add(0.1 * i);
    }
    for (var strength in strengths) {
      final double ds = 0.5 - strength;
      swatch[(strength * 1000).round()] = Color.fromRGBO(
        r + ((ds < 0 ? r : 255 - r) * ds).round(),
        g + ((ds < 0 ? g : 255 - g) * ds).round(),
        b + ((ds < 0 ? b : 255 - b) * ds).round(),
        1,
      );
    }
    return MaterialColor(color.value, swatch);
  }
}
