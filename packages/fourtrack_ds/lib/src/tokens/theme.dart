import 'package:flutter/material.dart';
import 'colors.dart';

class FtTheme {
  const FtTheme._();

  static ThemeData get darkTheme => blueprintTheme;

  static ThemeData get blueprintTheme {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: FtColors.chassisBackground,
      colorScheme: const ColorScheme.light(
        surface: FtColors.chassisSurface,
        primary: FtColors.track1,
        secondary: FtColors.track2,
        error: FtColors.recActive,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: FtColors.chassisSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: FtColors.textPrimary,
          letterSpacing: 1.2,
        ),
      ),
      fontFamily: 'Courier',
    );
  }
}
