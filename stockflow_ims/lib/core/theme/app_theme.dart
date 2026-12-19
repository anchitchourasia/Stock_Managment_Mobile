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

  // Curated Signature — Calm Midnight Mint & Glacier (synthesized from COLOR_PALETTES.md)
  // #091417 · #2D2E2B · #50605A · #B9CABE · #9BB3BE · #D5BE99 · #EBF1ED
  // High-Contrast Black & Crisp White Cards
  static const Color brandPrimary = Color(0xFF2563EB); // Crisp Royal Blue (Primary CTA, FAB, active tab)
  static const Color brandAccent = Color(0xFF0284C7); // Ocean Blue (Secondary data accent)
  static const Color umberAccent = Color(0xFF334155); // Slate (Borders & depth)
  static const Color onBrandPrimary = Color(0xFFFFFFFF); // Crisp White ink on Blue
  static const Color successGreen = Color(0xFF059669); // Rich Emerald (semantic success)
  static const Color warningAmber = Color(0xFFD97706); // Rich Amber (pending / low stock)
  static const Color dangerRed = Color(0xFFDC2626); // Rich Red (semantic alert)
  static const Color pewterBorder = Color(0xFF475569); // Readable Slate (card subtitles)
  static const Color slateText = Color(0xFF475569); // Readable Slate metadata

  static const Color auraLime = Color(0xFF2563EB);
  static const Color auraSky = Color(0xFF0284C7);
  static const Color spotlightBg = Color(0xFF0A0A0C); // Pure Near-Black Header & Drawer
  static const Color spotlightBgDeep = Color(0xFF141418); // Charcoal Dock
  static const Color spotlightPill = Color(0xFF2563EB); // Royal Blue active pill
  static const Color paperLight = Color(0xFFFFFFFF); // Crisp Pure White Card
  static const Color canvasLight = Color(0xFF25232A); // Octet Serious/Professional (#25232A Soft Slate-Charcoal)
  static const Color paperDark = Color(0xFFFFFFFF); // Crisp Pure White Card
  static const Color canvasDark = Color(0xFF25232A); // Soft Slate-Charcoal Background

  // Curated Domain Accents (Calm Sand, Glacier, Pine & Mist)
  static const Color steelBlue = Color(0xFF9BB3BE); // Glacier Steel Blue
  static const Color steelSlate = Color(0xFF81938A); // Muted Sage
  static const Color industrialStone = Color(0xFFA7B1B3); // Mirror Mirror
  static const Color industrialAmber = Color(0xFFD5BE99); // Champagne Sand
  static const Color industrialBronze = Color(0xFFA5967C); // Warm Sand
  static const Color industrialEspresso = Color(0xFF50605A); // Deep Pine Slate

  static const Color workplacePlatinum = Color(0xFFEBF1ED); // Frosted Ice White
  static const Color workplaceSilver = Color(0xFFD4D5D2); // Mist Silver
  static const Color workplacePewter = Color(0xFFA7B1B3); // Mirror Mirror
  static const Color workplaceTaupe = Color(0xFF81938A); // Muted Sage
  static const Color workplaceUmber = Color(0xFF50605A); // Deep Pine Slate
  static const Color workplaceCharcoal = Color(0xFF161513); // Charcoal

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
      onSurface: const Color(0xFF0F172A),
      onSurfaceVariant: const Color(0xFF475569),
      surfaceContainerLowest: paperLight,
      surfaceContainerLow: const Color(0xFFF8FAFC),
      surfaceContainer: const Color(0xFFF1F5F9),
      surfaceContainerHigh: const Color(0xFFE2E8F0),
      surfaceContainerHighest: const Color(0xFFCBD5E1),
      outline: const Color(0xFF94A3B8),
      outlineVariant: const Color(0xFFE2E8F0),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.transparent,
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
        fillColor: const Color(0xFFF8FAFC),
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
      surfaceContainer: const Color(0xFF1C2638),
      surfaceContainerHigh: const Color(0xFF243047),
      surfaceContainerHighest: const Color(0xFF334155),
      outline: const Color(0xFF475569),
      outlineVariant: Colors.white.withValues(alpha: 0.14),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: canvasDark,
      iconTheme: const IconThemeData(color: paperLight),
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: paperLight),
        titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: paperLight),
        titleSmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: paperLight),
        bodyLarge: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w500, color: paperLight),
        bodyMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: paperLight),
        bodySmall: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: pewterBorder),
        labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: paperLight),
        labelMedium: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: pewterBorder),
        labelSmall: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: pewterBorder),
      ),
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
        color: paperDark.withValues(alpha: 0.90),
        elevation: 0,
        shadowColor: Colors.black.withValues(alpha: 0.45),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: Colors.white.withValues(alpha: 0.16),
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
