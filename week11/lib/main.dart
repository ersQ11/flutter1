import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'app.dart';
import 'features/settings/settings_model.dart';
// import 'features/users/demo/fake_user_repository.dart';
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
      child: const MyApp(buildSignedIn: _buildUsers),
    ),
  );
}

Widget _buildUsers(BuildContext context) => ChangeNotifierProvider(
  create: (context) {
    // final UserRepository repo = FakeUserRepository();
    final UserRepository repo = HttpUserRepository(
      context.read<ApiClient>(),
      cache: kIsWeb ? null : UsersCache(),
    );
    final model = UsersModel(repo);
    unawaited(model.load());
    return model;
  },
  child: const UsersScreen(),
);
