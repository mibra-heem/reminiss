import 'package:flutter/material.dart';
import 'package:reminiss/core/app/resources/colors.dart';

class AppColorScheme {
  const AppColorScheme._();

  static const light = ColorScheme.light(
    primary: Colours.primary,
    onPrimary: Color(0xFF222222),
    primaryContainer: Colours.primaryLight,
    onPrimaryContainer: Colours.black,
    secondary: Colours.secondary,
    onSecondary: Color(0xFF6B6B6B),
    secondaryContainer: Colours.secondaryLight,
    onSecondaryContainer: Colours.grey100,
    tertiary: Colours.white,
    onTertiary: Colours.black,
    tertiaryContainer: Colours.grey300,
    onTertiaryContainer: Colours.grey700,
    surface: Colours.surfaceLight,
    surfaceContainer: Colours.white,
    surfaceDim: Colours.surfaceDimLight,
    surfaceBright: Colours.surfaceBrightLight,
  );

  static const dark = ColorScheme.dark(
    primary: Colours.primary,
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Colours.primaryDark,
    onPrimaryContainer: Colours.white,
    secondary: Colours.secondary,
    onSecondary: Color(0xFFAAAAAA),
    secondaryContainer: Colours.secondaryDark,
    onSecondaryContainer: Colours.grey100,
    tertiary: Colours.grey900,
    onTertiary: Colours.white,
    tertiaryContainer: Colours.grey900,
    onTertiaryContainer: Colours.grey500,
    surfaceContainer: Colours.grey900,
    surfaceDim: Colours.surfaceDimDark,
    surfaceBright: Colours.surfaceBrightDark,

  );
}
