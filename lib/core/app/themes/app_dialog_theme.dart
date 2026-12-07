import 'package:flutter/material.dart';
import 'package:reminiss/core/app/resources/colors.dart';

class AppDialogTheme {
  const AppDialogTheme._();

  static const light = DialogThemeData(
    insetPadding: EdgeInsets.zero,
    backgroundColor: Colours.surfaceBrightLight,
  );

  static const dark = DialogThemeData(
    insetPadding: EdgeInsets.zero,
    backgroundColor: Colours.surfaceBrightDark,
  );
}
