import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  const AppColors({
    required this.background,
    required this.surface,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.chip,
    required this.border,
    required this.ink,
    required this.muted,
    required this.heart,
    required this.star,
    required this.shadow,
  });

  final Color background;
  final Color surface;
  final Color primary;
  final Color onPrimary;
  final Color accent;
  final Color chip;
  final Color border;
  final Color ink;
  final Color muted;
  final Color heart;
  final Color star;
  final Color shadow;

  static const light = AppColors(
    background: Color(0xFFFAF7F2),
    surface: Colors.white,
    primary: Color(0xFF6F5B49),
    onPrimary: Colors.white,
    accent: Color(0xFFC8A27A),
    chip: Color(0xFFF0EBE4),
    border: Color(0xFFE2D9CE),
    ink: Color(0xFF2B2420),
    muted: Color(0xFF8A7D72),
    heart: Color(0xFFB5523B),
    star: Color(0xFFD9A441),
    shadow: Color(0x1F000000),
  );

  static const dark = AppColors(
    background: Color(0xFF1C1713),
    surface: Color(0xFF2A231D),
    primary: Color(0xFFC8A27A),
    onPrimary: Color(0xFF1C1713),
    accent: Color(0xFF8B6B4A),
    chip: Color(0xFF3A3129),
    border: Color(0xFF4A3F35),
    ink: Color(0xFFF3EBE1),
    muted: Color(0xFFB5A898),
    heart: Color(0xFFE07A5F),
    star: Color(0xFFE0B04F),
    shadow: Color(0x66000000),
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

class AppTheme {
  AppTheme._();

  static const cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(16)),
  );

  static ThemeData get light => _build(AppColors.light, Brightness.light);
  static ThemeData get dark => _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors c, Brightness brightness) {
    final base = ThemeData(brightness: brightness).textTheme;

    final textTheme = base.copyWith(
      headlineMedium: GoogleFonts.lora(
        fontSize: 26,
        fontWeight: FontWeight.w600,
        color: c.ink,
      ),
      titleLarge: GoogleFonts.lora(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: c.ink,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: c.ink,
      ),
      bodyMedium: GoogleFonts.inter(fontSize: 14, height: 1.5, color: c.ink),
      bodySmall: GoogleFonts.inter(fontSize: 12, height: 1.4, color: c.muted),
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: c.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: c.primary,
        brightness: brightness,
      ).copyWith(
        primary: c.primary,
        onPrimary: c.onPrimary,
        secondary: c.accent,
        surface: c.background,
        onSurface: c.ink,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: GoogleFonts.lora(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: c.ink,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.ink,
          side: BorderSide(color: c.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: c.chip,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.inter(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? c.primary : c.muted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? c.primary : c.muted);
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.primary,
        behavior: SnackBarBehavior.floating,
        actionTextColor: c.onPrimary,
        contentTextStyle: TextStyle(color: c.onPrimary),
      ),
    );
  }
}