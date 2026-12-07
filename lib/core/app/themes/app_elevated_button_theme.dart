import 'package:flutter/material.dart';
import 'package:reminiss/core/app/resources/colors.dart';

class AppElevatedButtonTheme {
  const AppElevatedButtonTheme._();

  static const light = ElevatedButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(Colours.primaryDark),
      foregroundColor: WidgetStatePropertyAll(Colours.white),
    ),
  );

  static const dark = ElevatedButtonThemeData(
    style: ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(Colours.primaryDark),
      foregroundColor: WidgetStatePropertyAll(Colours.white),
    ),
  );
}
