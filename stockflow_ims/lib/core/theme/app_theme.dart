import 'package:flutter/material.dart';

/// Single-theme store locked to [ThemeMode.light] for Palette 05 (Alabaster, Champagne & Espresso).
class ThemeStore extends ChangeNotifier {
  ThemeMode get mode => ThemeMode.light;
  bool get isDark => false;

  Future<void> init() async {}
  Future<void> setMode(ThemeMode next) async {}
  Future<void> toggle() async {}
}

/// StockFlow IMS Material 3 Light & Dark themes inspired by the web "Paper Card" design.
class AppTheme {
  AppTheme._();

  // Palette 06 — Financial Analysis Team Meeting (Balanced Authority & Warmth)
  // #EBECE8 · #BEB8B0 · #978978 · #6D5D46 · #2D2A2A · #07090F
  static const Color brandPrimary = Color(0xFF6D5D46); // Mexican Chocolate (Primary CTA, FAB, spline)
  static const Color brandAccent = Color(0xFF978978); // Curio Brown (Secondary accent & highlights)
  static const Color umberAccent = Color(0xFF2D2A2A); // Shoe Wax (Deep accents & muted text)
  static const Color onBrandPrimary = Color(0xFFEBECE8); // Dashing ink on Mexican Chocolate
  static const Color successGreen = Color(0xFF10B981); // Emerald (semantic success)
  static const Color warningAmber = Color(0xFF978978); // Curio Brown (pending / low stock)
  static const Color dangerRed = Color(0xFFE11D48); // Crimson Alert (semantic alert)
  static const Color pewterBorder = Color(0xFF978978); // Curio Brown borders
  static const Color slateText = Color(0xFF6D5D46); // Mexican Chocolate metadata

  static const Color auraLime = Color(0xFF978978); // Curio Brown aura
  static const Color auraSky = Color(0xFFEBECE8); // Dashing aura
  static const Color spotlightBg = Color(0xFF07090F); // Narwhal Grey (AppBar, Drawer, Hero)
  static const Color spotlightBgDeep = Color(0xFF2D2A2A); // Shoe Wax
  static const Color spotlightPill = Color(0xFF6D5D46); // Mexican Chocolate active pill
  static const Color paperLight = Color(0xFFEBECE8); // Dashing Card (zero white glare)
  static const Color canvasLight = Color(0xFFBEB8B0); // Silver Cloud Background (eye-friendly)
  static const Color paperDark = Color(0xFF2D2A2A); // Shoe Wax Card (fallback)
  static const Color canvasDark = Color(0xFF07090F); // Narwhal Grey (fallback)

  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  static const TextStyle tabularNumberStyle = TextStyle(
    fontFeatures: tabularFigures,
  );

  /// Tactile Paper Card decoration matching the web `.im-card` / `.mr-card` elevation.
  static BoxDecoration paperCardDecoration(
    BuildContext context, {
    double radius = 22,
    Color? borderColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: isDark ? paperDark : paperLight,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ??
            (isDark
                ? pewterBorder.withValues(alpha: 0.16)
                : pewterBorder.withValues(alpha: 0.45)),
      ),
      boxShadow: isDark
          ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.32),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ]
          : [
              BoxShadow(
                color: const Color(0xFF141822).withValues(alpha: 0.08),
                blurRadius: 24,
                spreadRadius: -8,
                offset: const Offset(0, 14),
              ),
              BoxShadow(
                color: const Color(0xFF141822).withValues(alpha: 0.03),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
    );
  }

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: brandPrimary,
      brightness: Brightness.light,
      surface: paperLight,
    ).copyWith(
      primary: brandPrimary,
      onPrimary: onBrandPrimary,
      secondary: brandAccent,
      onSecondary: onBrandPrimary,
      onSurface: spotlightBg,
      onSurfaceVariant: umberAccent,
      surfaceContainerLowest: paperLight,
      surfaceContainerLow: const Color(0xFFE2E0DB),
      surfaceContainer: const Color(0xFFD6D2CB),
      surfaceContainerHigh: canvasLight,
      surfaceContainerHighest: const Color(0xFFAFA79D),
      outline: brandAccent.withValues(alpha: 0.45),
      outlineVariant: brandPrimary.withValues(alpha: 0.35),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: canvasLight,
      appBarTheme: const AppBarTheme(
        backgroundColor: spotlightBg,
        foregroundColor: Colors.white,
        iconTheme: IconThemeData(color: Colors.white),
        actionsIconTheme: IconThemeData(color: Colors.white),
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: paperLight,
        elevation: 1.5,
        shadowColor: const Color(0xFF141822).withValues(alpha: 0.14),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: const Color(0xFF141416).withValues(alpha: 0.06),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: paperLight,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: brandPrimary.withValues(alpha: 0.12),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? brandPrimary : const Color(0xFF64748B),
          );
        }),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: paperLight,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: paperLight,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: brandPrimary.withValues(alpha: 0.12),
        side: BorderSide(
          color: const Color(0xFF141416).withValues(alpha: 0.08),
        ),
        shape: const StadiumBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFE2E0DB),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.10)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.10)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: brandPrimary, width: 1.6),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: brandPrimary,
        foregroundColor: onBrandPrimary,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: brandPrimary,
          foregroundColor: onBrandPrimary,
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: spotlightBg,
        contentTextStyle: TextStyle(
          color: paperLight,
          fontWeight: FontWeight.w600,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          side: BorderSide(
            color: const Color(0xFF141416).withValues(alpha: 0.12),
          ),
        ),
      ),
    );
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: brandPrimary,
      brightness: Brightness.dark,
      surface: paperDark,
    ).copyWith(
      primary: brandPrimary,
      onPrimary: onBrandPrimary,
      secondary: brandAccent,
      onSecondary: onBrandPrimary,
      onSurface: paperLight,
      onSurfaceVariant: pewterBorder,
      surfaceContainerLowest: spotlightBgDeep,
      surfaceContainerLow: spotlightBg,
      surfaceContainer: const Color(0xFF353233),
      surfaceContainerHigh: const Color(0xFF4D4847),
      surfaceContainerHighest: const Color(0xFF5C5A59),
      outline: const Color(0xFF6D6A6B),
      outlineVariant: pewterBorder.withValues(alpha: 0.22),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: canvasDark,
      iconTheme: const IconThemeData(color: paperLight),
      dividerTheme: DividerThemeData(
        color: pewterBorder.withValues(alpha: 0.22),
        thickness: 1,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: paperLight,
        contentTextStyle: TextStyle(
          color: spotlightBg,
          fontWeight: FontWeight.w600,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: spotlightBg,
        foregroundColor: Color(0xFFF8FAFC),
        iconTheme: IconThemeData(color: Color(0xFFF8FAFC)),
        actionsIconTheme: IconThemeData(color: Color(0xFFF8FAFC)),
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: paperDark,
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.45),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: umberAccent.withValues(alpha: 0.65),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: paperDark,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: brandPrimary.withValues(alpha: 0.22),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? brandAccent : pewterBorder,
          );
        }),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: paperDark,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: paperDark,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: spotlightBgDeep,
        selectedColor: brandPrimary.withValues(alpha: 0.24),
        labelStyle: const TextStyle(
          color: paperLight,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: const TextStyle(
          color: brandAccent,
          fontWeight: FontWeight.w700,
        ),
        side: BorderSide(
          color: pewterBorder.withValues(alpha: 0.22),
        ),
        shape: const StadiumBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: spotlightBgDeep,
        labelStyle: const TextStyle(color: pewterBorder),
        hintStyle: TextStyle(color: pewterBorder.withValues(alpha: 0.72)),
        prefixIconColor: pewterBorder,
        suffixIconColor: pewterBorder,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: pewterBorder.withValues(alpha: 0.24),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: pewterBorder.withValues(alpha: 0.24),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: brandPrimary, width: 1.6),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: brandPrimary,
        foregroundColor: onBrandPrimary,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: brandPrimary,
          foregroundColor: onBrandPrimary,
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: brandAccent,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: paperLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          side: BorderSide(
            color: pewterBorder.withValues(alpha: 0.35),
          ),
        ),
      ),
    );
  }
}
