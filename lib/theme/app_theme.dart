import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Brand
  static const primary = Color(0xFF6C63FF);
  static const primaryLight = Color(0xFF9D97FF);
  static const primaryDark = Color(0xFF4B44CC);
  static const secondary = Color(0xFF00D4AA);
  static const secondaryLight = Color(0xFF4DFFDA);

  // Semantic
  static const success = Color(0xFF00C896);
  static const warning = Color(0xFFFFB347);
  static const error = Color(0xFFFF5C6E);
  static const info = Color(0xFF4AA8FF);

  // Neutrals – Dark
  static const darkBg = Color(0xFF0F0F1A);
  static const darkSurface = Color(0xFF1A1A2E);
  static const darkCard = Color(0xFF232338);
  static const darkBorder = Color(0xFF2E2E4A);
  static const darkText = Color(0xFFF0F0FF);
  static const darkTextSecondary = Color(0xFF9898BE);
  static const darkTextMuted = Color(0xFF5A5A80);

  // Neutrals – Light
  static const lightBg = Color(0xFFF5F5FB);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightBorder = Color(0xFFE8E8F4);
  static const lightText = Color(0xFF111128);
  static const lightTextSecondary = Color(0xFF4A4A72);
  static const lightTextMuted = Color(0xFF8888AA);

  // Category colours
  static const catFood = Color(0xFFFF6B6B);
  static const catTransport = Color(0xFF4AA8FF);
  static const catShopping = Color(0xFFFFB347);
  static const catEntertainment = Color(0xFF9B5DE5);
  static const catHealth = Color(0xFF00C896);
  static const catBills = Color(0xFFFF5C6E);
  static const catSavings = Color(0xFF6C63FF);
  static const catOther = Color(0xFF9898BE);

  // Gradient sets
  static const gradientPrimary = [Color(0xFF6C63FF), Color(0xFF9D5CFF)];
  static const gradientSuccess = [Color(0xFF00D4AA), Color(0xFF00C896)];
  static const gradientWarning = [Color(0xFFFFB347), Color(0xFFFF8C42)];
  static const gradientError = [Color(0xFFFF5C6E), Color(0xFFFF2D55)];
  static const gradientGold = [Color(0xFFFFD700), Color(0xFFFFB347)];
}

class AppTheme {
  static ThemeData dark() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.darkSurface,
        error: AppColors.error,
      ),
      textTheme: _textTheme(AppColors.darkText, AppColors.darkTextSecondary),
      appBarTheme: _appBarTheme(AppColors.darkBg, AppColors.darkText),
      cardTheme: _cardTheme(AppColors.darkCard, AppColors.darkBorder),
      navigationBarTheme: _navBarThemeDark(),
      inputDecorationTheme: _inputTheme(AppColors.darkCard, AppColors.darkBorder, AppColors.darkTextMuted),
      elevatedButtonTheme: _elevatedButtonTheme(),
      filledButtonTheme: _filledButtonTheme(),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.darkSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.darkBorder, thickness: 1),
    );
  }

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBg,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.lightSurface,
        error: AppColors.error,
      ),
      textTheme: _textTheme(AppColors.lightText, AppColors.lightTextSecondary),
      appBarTheme: _appBarTheme(AppColors.lightBg, AppColors.lightText),
      cardTheme: _cardTheme(AppColors.lightCard, AppColors.lightBorder),
      navigationBarTheme: _navBarThemeLight(),
      inputDecorationTheme: _inputTheme(AppColors.lightCard, AppColors.lightBorder, AppColors.lightTextMuted),
      elevatedButtonTheme: _elevatedButtonTheme(),
      filledButtonTheme: _filledButtonTheme(),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.lightSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.lightBorder, thickness: 1),
    );
  }

  static TextTheme _textTheme(Color primary, Color secondary) {
    final base = GoogleFonts.dmSansTextTheme();
    return base.copyWith(
      displayLarge:   GoogleFonts.dmSans(fontSize: 32, fontWeight: FontWeight.w800, color: primary, letterSpacing: -1.0),
      displayMedium:  GoogleFonts.dmSans(fontSize: 28, fontWeight: FontWeight.w700, color: primary, letterSpacing: -0.8),
      displaySmall:   GoogleFonts.dmSans(fontSize: 24, fontWeight: FontWeight.w700, color: primary, letterSpacing: -0.5),
      headlineLarge:  GoogleFonts.dmSans(fontSize: 22, fontWeight: FontWeight.w700, color: primary),
      headlineMedium: GoogleFonts.dmSans(fontSize: 20, fontWeight: FontWeight.w600, color: primary),
      headlineSmall:  GoogleFonts.dmSans(fontSize: 18, fontWeight: FontWeight.w600, color: primary),
      titleLarge:     GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w600, color: primary),
      titleMedium:    GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: primary),
      titleSmall:     GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w600, color: secondary),
      bodyLarge:      GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w400, color: primary),
      bodyMedium:     GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w400, color: secondary),
      bodySmall:      GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w400, color: secondary),
      labelLarge:     GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600, color: primary),
      labelMedium:    GoogleFonts.dmSans(fontSize: 12, fontWeight: FontWeight.w500, color: secondary),
      labelSmall:     GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.5, color: secondary),
    );
  }

  static AppBarTheme _appBarTheme(Color bg, Color fg) => AppBarTheme(
    backgroundColor: bg,
    foregroundColor: fg,
    elevation: 0,
    scrolledUnderElevation: 0,
    systemOverlayStyle: SystemUiOverlayStyle.light,
    centerTitle: false,
    titleTextStyle: GoogleFonts.dmSans(fontSize: 20, fontWeight: FontWeight.w700, color: fg),
  );

  // ── FIX: CardTheme → CardThemeData ──────────────────────────────────────────
  static CardThemeData _cardTheme(Color color, Color border) => CardThemeData(
    color: color,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: BorderSide(color: border, width: 1),
    ),
    margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
  );

  static NavigationBarThemeData _navBarThemeDark() => NavigationBarThemeData(
    backgroundColor: AppColors.darkSurface,
    // ── FIX: withOpacity → withValues ─────────────────────────────────────────
    indicatorColor: AppColors.primary.withValues(alpha: 0.18),
    labelTextStyle: WidgetStateProperty.all(
      GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600),
    ),
    iconTheme: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return const IconThemeData(color: AppColors.primary, size: 24);
      }
      return const IconThemeData(color: AppColors.darkTextMuted, size: 22);
    }),
  );

  static NavigationBarThemeData _navBarThemeLight() => NavigationBarThemeData(
    backgroundColor: AppColors.lightSurface,
    // ── FIX: withOpacity → withValues ─────────────────────────────────────────
    indicatorColor: AppColors.primary.withValues(alpha: 0.12),
    labelTextStyle: WidgetStateProperty.all(
      GoogleFonts.dmSans(fontSize: 11, fontWeight: FontWeight.w600),
    ),
    iconTheme: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return const IconThemeData(color: AppColors.primary, size: 24);
      }
      return const IconThemeData(color: AppColors.lightTextMuted, size: 22);
    }),
  );

  static InputDecorationTheme _inputTheme(Color fill, Color border, Color hint) => InputDecorationTheme(
    filled: true,
    fillColor: fill,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.error),
    ),
    hintStyle: GoogleFonts.dmSans(color: hint, fontSize: 14),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  );

  static ElevatedButtonThemeData _elevatedButtonTheme() => ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      textStyle: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600),
    ),
  );

  static FilledButtonThemeData _filledButtonTheme() => FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      textStyle: GoogleFonts.dmSans(fontSize: 15, fontWeight: FontWeight.w600),
    ),
  );
}
