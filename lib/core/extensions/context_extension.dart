import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:reminiss/core/app/providers/user_provider.dart';
import 'package:reminiss/src/auth/domain/entities/local_user.dart';
import 'package:reminiss/src/profile/features/theme/presentation/provider/theme_provider.dart';

extension ContextExtension on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get color => theme.colorScheme;
  TextTheme get text => theme.textTheme;

  bool get isDarkMode => read<ThemeProvider>().themeMode == ThemeMode.dark;
  bool get isDark => theme.brightness == Brightness.dark;

  MediaQueryData get mediaQuery => MediaQuery.of(this);
  Size get size => mediaQuery.size;
  double get height => size.height;
  double get width => size.width;

  UserProvider get userProvider => read<UserProvider>();
  LocalUser? get currentUser => userProvider.user;
}
