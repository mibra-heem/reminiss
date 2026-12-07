import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:reminiss/config.dart';
import 'package:reminiss/core/app/providers/user_provider.dart';
import 'package:reminiss/core/app/themes/app_theme.dart';
import 'package:reminiss/core/services/dependency_injection.dart';
import 'package:reminiss/core/services/go_router.dart';
import 'package:reminiss/src/profile/features/theme/presentation/provider/theme_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await init();
  runApp(const AppRoot());
}

class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => sl<UserProvider>()),
        ChangeNotifierProvider(create: (_) => sl<ThemeProvider>()),
      ],
      child: const MainApp(),
    );
  }
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  @override
  Widget build(BuildContext context) {

    return MaterialApp.router(
      routerConfig: router,
      title: appName,
      darkTheme: AppTheme.dark,
      theme: AppTheme.light,
      themeMode: Provider.of<ThemeProvider>(context).themeMode,
      debugShowCheckedModeBanner: false,
    );
  }
}
