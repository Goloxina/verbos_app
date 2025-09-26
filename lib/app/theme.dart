import 'package:flutter/material.dart';
import '../core/state/app_state.dart'; // AppTheme, kThemeSeeds

// Recibe el seed como int (0xFFxxxxxx) y lo convierte a Color internamente.
ThemeData _buildBase(int seed, {required bool dark}) {
  final scheme = ColorScheme.fromSeed(
    seedColor: Color(seed),
    brightness: dark ? Brightness.dark : Brightness.light,
  );

  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    visualDensity: VisualDensity.adaptivePlatformDensity,

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    ),
    cardTheme: const CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
  );
}

int _seedFor(AppTheme t) => kThemeSeeds[t] ?? kThemeSeeds[AppTheme.neutral]!;

class AppThemes {
  static ThemeData light(AppTheme t) => _buildBase(_seedFor(t), dark: false);
  static ThemeData dark(AppTheme t)  => _buildBase(_seedFor(t), dark: true);
}
