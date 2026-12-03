import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/settings/settings_model.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.buildSignedIn});

  final WidgetBuilder buildSignedIn;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Users API',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
    ),
    darkTheme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.deepPurple,
        brightness: Brightness.dark,
      ),
    ),
    themeMode: context.watch<SettingsModel>().dark
        ? ThemeMode.dark
        : ThemeMode.light,
    home: _AuthGate(buildSignedIn: buildSignedIn),
  );
}

class _AuthGate extends StatelessWidget {
  const _AuthGate({required this.buildSignedIn});

  final WidgetBuilder buildSignedIn;

  @override
  Widget build(BuildContext context) {
    if (!context.watch<AuthModel>().signedIn) return const LoginScreen();
    return buildSignedIn(context);
  }
}
