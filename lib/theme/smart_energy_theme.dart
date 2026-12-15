import 'package:flutter/material.dart';

class SmartEnergyColors {
  static const Color bgDark = Color(0xFF050A18);
  static const Color surface = Color(0xFF0A1326);
  static const Color surfaceElevated = Color(0xFF101D38);
  static const Color border = Color(0xFF1C3158);
  static const Color borderGlow = Color(0xFF00A8FF);

  static const Color electricBlue = Color(0xFF00A8FF);
  static const Color cyanGlow = Color(0xFF38E4FF);
  static const Color cobalt = Color(0xFF0057FF);

  static const Color silver = Color(0xFFE6EDF7);
  static const Color steel = Color(0xFF8CA4C8);
  static const Color cardImageBg = Color(0xFFFFFFFF);
}

ThemeData buildSmartEnergyTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: SmartEnergyColors.bgDark,
    colorScheme: const ColorScheme.dark(
      primary: SmartEnergyColors.electricBlue,
      secondary: SmartEnergyColors.cyanGlow,
      surface: SmartEnergyColors.surface,
      onPrimary: Colors.white,
      onSurface: SmartEnergyColors.silver,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: SmartEnergyColors.surface,
      foregroundColor: SmartEnergyColors.silver,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: SmartEnergyColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: SmartEnergyColors.border),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: SmartEnergyColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: SmartEnergyColors.border),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: SmartEnergyColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: SmartEnergyColors.surfaceElevated,
      labelStyle: const TextStyle(color: SmartEnergyColors.steel),
      hintStyle: const TextStyle(color: SmartEnergyColors.steel),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: SmartEnergyColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: SmartEnergyColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
            const BorderSide(color: SmartEnergyColors.electricBlue, width: 1.5),
      ),
    ),
  );
}
