import 'package:material_ui/material_ui.dart';

/// The app's green, the same seed colour as the main project.
const _seed = Color(0xFF146452);

ThemeData _buildTheme(Brightness brightness) => ThemeData(
  useMaterial3: true,
  visualDensity: VisualDensity.standard,
  fontFamily: "Roboto",
  colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: brightness),
  inputDecorationTheme: const InputDecorationTheme(
    border: OutlineInputBorder(),
  ),
  // 48 is the minimum comfortable tap height, not a layout size.
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(0, 48),
      padding: const EdgeInsets.symmetric(horizontal: 8),
    ),
  ),
  appBarTheme: const AppBarTheme(centerTitle: false, scrolledUnderElevation: 1),
  materialTapTargetSize: MaterialTapTargetSize.padded,
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
  ),
  cardTheme: const CardThemeData(
    elevation: 0,
    margin: EdgeInsets.only(bottom: 8),
  ),
);

final appTheme = _buildTheme(Brightness.light);

/// Stretch goal: dark theme.
final appDarkTheme = _buildTheme(Brightness.dark);
