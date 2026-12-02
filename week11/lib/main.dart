import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/settings/settings_model.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_cache.dart';
import 'features/users/users_model.dart';
import 'features/users/users_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool(SettingsModel.darkKey) ?? false;
  final savedCity = await prefs.getString(SettingsModel.cityKey) ?? '';
  const store = SecureStore();
  String? token;
  try {
    token = await store.readToken();
  } on PlatformException {
    // An unavailable Keychain or Keystore leaves the user signed out.
  }

  runApp(
    MultiProvider(
      providers: [
        Provider<SharedPreferencesAsync>.value(value: prefs),
        Provider<SecureStore>.value(value: store),
        Provider<ApiClient>(
          create: (_) => ApiClient.production(store),
          dispose: (_, api) => api.close(),
        ),
        ChangeNotifierProvider(
          create: (_) => SettingsModel(
            prefs,
            dark: dark,
            city: savedCity.isEmpty ? null : savedCity,
          ),
        ),
        ChangeNotifierProvider(create: (_) => AuthModel(store, token: token)),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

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
    home: const _AuthGate(),
  );
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    if (!context.watch<AuthModel>().signedIn) return const LoginScreen();
    return ChangeNotifierProvider(
      create: (context) {
        final repository = UserRepository(
          context.read<ApiClient>(),
          cache: kIsWeb ? null : UsersCache(),
        );
        final model = UsersModel(repository);
        unawaited(model.load());
        return model;
      },
      child: const UsersScreen(),
    );
  }
}
