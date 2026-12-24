import 'package:flutter/material.dart';

/// Single-theme store locked to [ThemeMode.light] for the app-wide Claymorphism design system.
class ThemeStore extends ChangeNotifier {
  ThemeMode get mode => ThemeMode.light;
  bool get isDark => false;

  Future<void> init() async {}
  Future<void> setMode(ThemeMode next) async {}
  Future<void> toggle() async {}
}

/// StockFlow IMS Material 3 Claymorphism theme.
class AppTheme {
  AppTheme._();

  // Unified Claymorphism Palette
  // Canvas: #E7EDF6 -> #EDF1F8 -> #F3F0F7 · Surface: #F2F5FB · Primary: #5B6CF9
  static const Color brandPrimary = Color(0xFF5B6CF9); // Soft Indigo (Primary CTA, FAB, active tab)
  static const Color brandAccent = Color(0xFF0EA5E9); // Sky Blue (Secondary data accent)
  static const Color umberAccent = Color(0xFF334155); // Slate (Borders & depth)
  static const Color onBrandPrimary = Color(0xFFFFFFFF); // Crisp White ink on Indigo
  static const Color successGreen = Color(0xFF10B981); // Soft Emerald (semantic success)
  static const Color warningAmber = Color(0xFFF59E0B); // Warm Amber (pending / low stock)
  static const Color dangerRed = Color(0xFFF43F5E); // Coral Rose (semantic alert)
  static const Color pewterBorder = Color(0xFF64748B); // Readable Slate (card subtitles)
  static const Color slateText = Color(0xFF64748B); // Readable Slate metadata

  static const Color auraLime = Color(0xFF5B6CF9);
  static const Color auraSky = Color(0xFF0EA5E9);
  static const Color spotlightBg = Color(0xFF1E293B); // Deep Slate anchor
  static const Color spotlightBgDeep = Color(0xFF0F172A); // Deeper Slate anchor
  static const Color spotlightPill = Color(0xFF5B6CF9); // Soft Indigo active pill
  static const Color paperLight = Color(0xFFF2F5FB); // Soft Clay Card Surface
  static const Color canvasLight = Color(0xFFEDF1F8); // Soft Matte Clay Canvas
  static const Color paperDark = Color(0xFFF2F5FB); // Soft Clay Card Surface
  static const Color canvasDark = Color(0xFFEDF1F8); // Soft Matte Clay Canvas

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
      onSurface: const Color(0xFF1E293B),
      onSurfaceVariant: const Color(0xFF64748B),
      surfaceContainerLowest: const Color(0xFFFFFFFF),
      surfaceContainerLow: const Color(0xFFF2F5FB),
      surfaceContainer: const Color(0xFFEBF0F7),
      surfaceContainerHigh: const Color(0xFFE2E8F2),
      surfaceContainerHighest: const Color(0xFFD5DFEE),
      outline: const Color(0xFF94A3B8),
      outlineVariant: const Color(0xFFDAE2EE),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.transparent,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFFE9EFF8),
        foregroundColor: Color(0xFF1E293B),
        iconTheme: IconThemeData(color: Color(0xFF1E293B)),
        actionsIconTheme: IconThemeData(color: Color(0xFF1E293B)),
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: paperLight,
        elevation: 3.5,
        shadowColor: const Color(0xFFBCC8DC).withValues(alpha: 0.60),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(
            color: Colors.white.withValues(alpha: 0.85),
            width: 1.4,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: paperLight,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: brandPrimary.withValues(alpha: 0.14),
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
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: paperLight,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFFF6F8FD),
        selectedColor: brandPrimary.withValues(alpha: 0.14),
        side: BorderSide(
          color: Colors.white.withValues(alpha: 0.85),
          width: 1.2,
        ),
        shape: const StadiumBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF7F9FD),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: const Color(0xFFBCC8DC).withValues(alpha: 0.45),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: const Color(0xFFBCC8DC).withValues(alpha: 0.45),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: brandPrimary, width: 1.7),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: brandPrimary,
        foregroundColor: onBrandPrimary,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(
            color: Colors.white.withValues(alpha: 0.45),
            width: 1.2,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: brandPrimary,
          foregroundColor: onBrandPrimary,
          minimumSize: const Size(64, 48),
          elevation: 3,
          shadowColor: brandPrimary.withValues(alpha: 0.35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: spotlightBg,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF1E293B),
          backgroundColor: const Color(0xFFF6F8FD),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          side: BorderSide(
            color: const Color(0xFFBCC8DC).withValues(alpha: 0.55),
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
