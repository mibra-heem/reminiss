import 'package:flutter/material.dart';
import 'package:reminiss/core/app/resources/colors.dart';

class AppFloatingActionButtonTheme {
  const AppFloatingActionButtonTheme._();

  static const light = FloatingActionButtonThemeData(
    backgroundColor: Colours.floatingActionBtnLight,
    foregroundColor: Colours.white,
  );

  static const dark = FloatingActionButtonThemeData(
    backgroundColor: Colours.floatingActionBtnDark,
    foregroundColor: Colours.white,
  );
}
