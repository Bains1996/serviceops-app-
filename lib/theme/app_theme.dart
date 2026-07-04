import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ═══ Google Antigravity Light Palette ═══
  static const Color grey0 = Color(0xFFFFFFFF);
  static const Color grey10 = Color(0xFFF8F9FC);
  static const Color grey15 = Color(0xFFF0F1F5);
  static const Color grey20 = Color(0xFFEFF2F7);
  static const Color grey50 = Color(0xFFE6EAF0);
  static const Color grey100 = Color(0xFFE1E6EC);
  static const Color grey200 = Color(0xFFCDD4DC);
  static const Color grey300 = Color(0xFFB2BBC5);
  static const Color grey800 = Color(0xFF45474D);
  static const Color grey1000 = Color(0xFF212226);
  static const Color grey1200 = Color(0xFF121317);

  // Accent
  static const Color blue = Color(0xFF1A73E8);
  static const Color blueHover = Color(0xFF1557B0);
  static const Color blueSoft = Color(0xFFE8F0FE);
  static const Color green = Color(0xFF34A853);
  static const Color red = Color(0xFFEA4335);
  static const Color yellow = Color(0xFFFBBC04);

  // Semantic
  static const Color bg = grey10;
  static const Color surface = grey0;
  static const Color border = grey100;
  static const Color text = grey1000;
  static const Color textSecondary = grey800;
  static const Color textMuted = Color(0xFFAAB1CC);

  // ═══ Backwards-compatible aliases (old dark theme names) ═══
  static const Color accentCyan = blue;
  static const Color accentPurple = Color(0xFF7C3AED);
  static const Color accentAmber = yellow;
  static const Color accentEmerald = green;
  static const Color primaryDark = grey10;
  static const Color primaryMid = grey20;
  static const Color primaryLight = grey50;
  static const Color surfaceDark = grey10;
  static const Color surfaceCard = grey0;
  static const Color surfaceElevated = grey0;
  static const Color surfaceGlass = Color(0x0A000000);
  static const Color surfaceGlassBorder = grey100;
  static const Color textPrimary = grey1000;
  static const Color textTertiary = grey300;
  static const Color success = green;
  static const Color warning = yellow;
  static const Color error = red;
  static const Color info = blue;

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [blue, Color(0xFF7C3AED)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [yellow, Color(0xFFFF6B35)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [grey10, grey20],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0x0A000000), Color(0x05000000)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ═══ Text Styles ═══
  static TextStyle get displayLarge => GoogleFonts.inter(
    fontSize: 40,
    fontWeight: FontWeight.w400,
    color: text,
    letterSpacing: -1.5,
    height: 1.0,
  );

  static TextStyle get displayMedium => GoogleFonts.inter(
    fontSize: 32,
    fontWeight: FontWeight.w400,
    color: text,
    letterSpacing: -0.7,
    height: 1.04,
  );

  static TextStyle get displaySmall => GoogleFonts.inter(
    fontSize: 24,
    fontWeight: FontWeight.w400,
    color: text,
    letterSpacing: -0.1,
    height: 1.08,
  );

  static TextStyle get headlineLarge => GoogleFonts.inter(
    fontSize: 20,
    fontWeight: FontWeight.w400,
    color: text,
    letterSpacing: -0.05,
    height: 1.3,
  );

  static TextStyle get headlineMedium => GoogleFonts.inter(
    fontSize: 17,
    fontWeight: FontWeight.w500,
    color: text,
    letterSpacing: 0.18,
  );

  static TextStyle get titleLarge => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: text,
  );

  static TextStyle get titleMedium => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: text,
  );

  static TextStyle get bodyLarge => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: textSecondary,
    height: 1.45,
    letterSpacing: 0.18,
  );

  static TextStyle get bodyMedium => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: textSecondary,
    height: 1.47,
    letterSpacing: 0.16,
  );

  static TextStyle get bodySmall => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: textMuted,
  );

  static TextStyle get labelLarge => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: text,
  );

  static TextStyle get labelSmall => GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: textMuted,
    letterSpacing: 0.5,
  );

  // ═══ Light Theme ═══
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: blue,
      secondary: green,
      surface: surface,
      error: red,
      onPrimary: grey0,
      onSecondary: grey0,
      onSurface: text,
    ),
    scaffoldBackgroundColor: bg,
    textTheme: TextTheme(
      displayLarge: displayLarge,
      displayMedium: displayMedium,
      displaySmall: displaySmall,
      headlineLarge: headlineLarge,
      headlineMedium: headlineMedium,
      titleLarge: titleLarge,
      titleMedium: titleMedium,
      bodyLarge: bodyLarge,
      bodyMedium: bodyMedium,
      bodySmall: bodySmall,
      labelLarge: labelLarge,
      labelSmall: labelSmall,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: text,
      ),
      iconTheme: const IconThemeData(color: text),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: border, width: 1),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: blue,
        foregroundColor: grey0,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(100),
        ),
        textStyle: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: text,
        side: const BorderSide(color: border, width: 1),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(100),
        ),
        textStyle: GoogleFonts.inter(
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: blue,
        textStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: grey0,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: blue, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: red),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: GoogleFonts.inter(color: textMuted),
      labelStyle: GoogleFonts.inter(color: textSecondary),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: grey10,
      selectedColor: blueSoft,
      side: const BorderSide(color: border),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(100),
      ),
      labelStyle: GoogleFonts.inter(color: textSecondary, fontSize: 12),
    ),
    dividerTheme: const DividerThemeData(
      color: border,
      thickness: 1,
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: grey0,
      selectedItemColor: blue,
      unselectedItemColor: textMuted,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: grey1200,
      contentTextStyle: GoogleFonts.inter(color: grey0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      behavior: SnackBarBehavior.floating,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: border),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
  );
}

// ═══ Backwards-compatible utility functions ═══

BoxDecoration glassDecoration({
  double borderRadius = 16,
  double borderOpacity = 0.1,
  double backgroundOpacity = 0.03,
}) {
  return BoxDecoration(
    color: const Color(0xFF212226).withValues(alpha: backgroundOpacity),
    borderRadius: BorderRadius.circular(borderRadius),
    border: Border.all(
      color: const Color(0xFF212226).withValues(alpha: borderOpacity),
      width: 1,
    ),
  );
}

BoxDecoration gradientBorderDecoration({
  required Gradient gradient,
  double borderRadius = 16,
  double borderWidth = 2,
}) {
  return BoxDecoration(
    gradient: gradient,
    borderRadius: BorderRadius.circular(borderRadius),
  );
}

List<BoxShadow> glowShadow({
  required Color color,
  double blurRadius = 20,
  double spreadRadius = 0,
}) {
  return [
    BoxShadow(
      color: color.withValues(alpha: 0.12),
      blurRadius: blurRadius,
      spreadRadius: spreadRadius,
    ),
  ];
}
