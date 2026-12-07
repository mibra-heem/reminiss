import 'package:flutter/material.dart';

class Colours {
  Colours._();

  static const gradient = [
    Color(0xFFEDF8FF),
    Color(0xFFFDC1E8),
    Color(0xFFFFFFFF),
    Color(0xFFFDFAE1),
  ];

  static const List<Color> primaryGradient = [
    Color(0xFFFF6B9D),
    Color(0xFFFF8E8E),
  ];
  static const List<Color> secondaryGradient = [
    Color(0xFF667EEA),
    Color(0xFF764BA2),
  ];
  static const List<Color> tertiaryGradient = [
    Color(0xFF42E695),
    Color(0xFF3BB78F),
  ];

  // Main colors
  static const primary = Color(0xFFFF6B9D);
  static const primaryLight = Color(0xFFFF8E8E);
  static const primaryDark = Color(0xFFFF6B9D);

  // Accent colors
  static const secondary = Color(0xFF667EEA);
  static const secondaryLight = Color(0xFF667EEA);
  static const secondaryDark = Color(0xFF764BA2);

  static const tertiary = Color(0xFF3BB78F);
  static const tertiaryLight = Color(0xFF42E695);
  static const tertiaryDark = Color(0xFF3BB78F);

  // Neutral colors
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const red = Color(0xFFE74C3C);
  static const green = Color(0xFF34A33C);
  static const blue = Color(0xFF3498DB);
  static const yellow = Color(0xFFFFC107);
  static const grey = Color(0xFF9E9E9E);

  // Utility Colors
  static const success = green;
  static const info = blue;
  static const warning = yellow;
  static const danger = red;
  static const disable = grey600;

  // Shades
  static const grey100 = Color(0xFFF5F5F5);
  static const grey200 = Color(0xFFEEEEEE);
  static const grey300 = Color(0xFFE0E0E0);
  static const grey400 = Color(0xFFBDBDBD);
  static const grey500 = grey;
  static const grey600 = Color(0xFF757575);
  static const grey700 = Color(0xFF616161);
  static const grey800 = Color(0xFF424242);
  static const grey900 = Color(0xFF212121);

  // App Colours

  // Scaffold Background Colours
  static const surfaceLight = Color(0xFFFAFBFF);
  static const surfaceDark = Color(0xFF0F0F23);

  // Scaffold Background Bright Colour Shades
  static const surfaceBrightLight = white;
  static const surfaceBrightDark = Color(0xFF0F0F32);

  // Scaffold Background Dim Colour Shades
  static const surfaceDimLight = Color(0xFFDADADA);
  static const surfaceDimDark = Color(0xFF0F0F14);

  // Scaffold Foreground Colour i.e text colors
  static const onSurfaceLight = grey900;
  static const onSurfaceDark = grey100;

  // Container On Scaffold Colours i.e Card, Tiles
  static const surfaceContainerLight = white;
  static const surfaceContainerDark = grey900;

  // AppBar Colours
  static const appBarLight = primary;
  static const appBarDark = Color(0xFF1C1C1C);

  // Text Field Colours
  static const textFieldLight = surfaceBrightLight;
  static const textFieldDark = surfaceBrightDark;

  // Navigation Bar Colours
  static const navBarLight = Color(0xFFFAFAFA);
  static const navBarDark = Color(0xFF1A1A1A);

  // Selected Item Colours i.e Icon/Text in Navigation Bar
  static const selectedItemLight = primary;
  static const selectedItemDark = white;

  // Floating Action Button Colours
  static const floatingActionBtnLight = Colors.transparent;
  static const floatingActionBtnDark = Colors.transparent;

  // Badge Colours i.e on icons for showing counts
  static const badgeLight = primary;
  static const badgeDark = primary;
}
