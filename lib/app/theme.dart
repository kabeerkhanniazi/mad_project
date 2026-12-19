/// The app's look, built from the approved mockups: grouped cards on a grey
/// (light) or black (dark) background, Inter, and one blue tint.
library;

import 'package:material_ui/material_ui.dart';

import 'palette.dart';

ThemeData _buildTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? AppPalette.dark : AppPalette.light;
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(seedColor: p.tint, brightness: brightness)
      .copyWith(
        primary: p.tintFill,
        onPrimary: Colors.white,
        primaryContainer: p.tintSoft,
        onPrimaryContainer: p.tint,
        secondaryContainer: p.tintSoft,
        onSecondaryContainer: p.label,
        surface: p.card,
        onSurface: p.label,
        onSurfaceVariant: p.secondaryLabel,
        surfaceContainerLowest: p.card,
        surfaceContainerLow: p.card,
        surfaceContainer: p.card,
        surfaceContainerHigh: p.fill,
        surfaceContainerHighest: p.fill,
        outline: p.separator,
        outlineVariant: p.separator,
        error: dark ? const Color(0xFFFF6961) : const Color(0xFFD70015),
        onError: dark ? Colors.black : Colors.white,
      );
  // Button and tab styles replace the text theme, so each names Inter.
  TextStyle s(double size, FontWeight weight, Color color) => TextStyle(
    fontFamily: 'Inter',
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: 0,
  );
  final text = TextTheme(
    displaySmall: s(34, FontWeight.w700, p.label),
    headlineLarge: s(32, FontWeight.w700, p.label),
    headlineMedium: s(28, FontWeight.w700, p.label),
    headlineSmall: s(24, FontWeight.w700, p.label),
    titleLarge: s(20, FontWeight.w700, p.label),
    titleMedium: s(17, FontWeight.w600, p.label),
    titleSmall: s(15, FontWeight.w600, p.label),
    bodyLarge: s(17, FontWeight.w400, p.label),
    bodyMedium: s(15, FontWeight.w400, p.label),
    bodySmall: s(13, FontWeight.w400, p.secondaryLabel),
    labelLarge: s(15, FontWeight.w600, p.label),
    labelMedium: s(13, FontWeight.w600, p.label),
    labelSmall: s(11, FontWeight.w600, p.secondaryLabel),
  );
  final rounded = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    visualDensity: VisualDensity.standard,
    fontFamily: 'Inter',
    colorScheme: scheme,
    textTheme: text,
    scaffoldBackgroundColor: p.background,
    canvasColor: p.background,
    dividerColor: p.separator,
    extensions: [p],
    appBarTheme: AppBarTheme(
      centerTitle: false,
      backgroundColor: p.background,
      foregroundColor: p.label,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      titleTextStyle: text.titleLarge,
      iconTheme: IconThemeData(color: p.tint),
      actionsIconTheme: IconThemeData(color: p.tint),
    ),
    cardTheme: CardThemeData(
      color: p.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    dividerTheme: DividerThemeData(color: p.separator, thickness: 0.5),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.fill,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: p.tint, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: scheme.error),
      ),
      labelStyle: TextStyle(color: p.secondaryLabel),
      floatingLabelStyle: TextStyle(color: p.tint),
    ),
    // 48 is the minimum comfortable tap height, not a layout size.
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 50),
        backgroundColor: p.tintFill,
        foregroundColor: Colors.white,
        textStyle: s(17, FontWeight.w600, Colors.white),
        shape: rounded,
      ),
    ),
    // Apple style: a tinted fill instead of an outline.
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 50),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        backgroundColor: p.tintSoft,
        foregroundColor: p.tint,
        side: BorderSide.none,
        textStyle: s(17, FontWeight.w600, p.tint),
        shape: rounded,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: p.tint,
        textStyle: s(17, FontWeight.w400, p.tint),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        side: const WidgetStatePropertyAll(BorderSide.none),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? p.selectedSegment
              : p.fill,
        ),
        foregroundColor: WidgetStatePropertyAll(p.label),
        textStyle: WidgetStatePropertyAll(s(13, FontWeight.w600, p.label)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.tabBar,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 64,
      indicatorColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => s(
          11,
          FontWeight.w600,
          states.contains(WidgetState.selected) ? p.tint : p.secondaryLabel,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 26,
          color: states.contains(WidgetState.selected)
              ? p.tint
              : p.secondaryLabel,
        ),
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: p.tint,
      textColor: p.label,
      subtitleTextStyle: text.bodySmall,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
}

final appTheme = _buildTheme(Brightness.light);

final appDarkTheme = _buildTheme(Brightness.dark);
