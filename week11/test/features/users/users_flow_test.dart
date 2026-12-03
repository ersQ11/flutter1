import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:week11/core/api/api_client.dart';
import 'package:week11/core/storage/secure_store.dart';
import 'package:week11/features/settings/settings_model.dart';
import 'package:week11/features/users/user_repository.dart';
import 'package:week11/features/users/users_model.dart';
import 'package:week11/features/users/users_screen.dart';

void main() {
  testWidgets('Retry recovers and Save sends a single POST', (tester) async {
    var gets = 0;
    var posts = 0;
    final allowResponse = Completer<void>();
    final api = ApiClient(
      MockClient((request) async {
        if (request.method == 'POST') {
          posts++;
          final draft = jsonDecode(request.body) as Map<String, dynamic>;
          expect(request.url.path, '/users');
          expect(draft, isNot(contains('id')));
          await allowResponse.future;
          return http.Response(jsonEncode({...draft, 'id': 11}), 201);
        }
        if (++gets == 1) throw http.ClientException('Offline');
        return http.Response('[]', 200);
      }),
      const _SignedOutStore(),
    );
    addTearDown(api.close);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => SettingsModel(
              SharedPreferencesAsync(),
              dark: false,
              city: null,
            ),
          ),
          ChangeNotifierProvider(
            create: (_) {
              final model = UsersModel(HttpUserRepository(api, cache: null));
              unawaited(model.load());
              return model;
            },
          ),
        ],
        child: const MaterialApp(home: UsersScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Offline'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(gets, 2);
    expect(find.text('Offline'), findsNothing);

    await tester.tap(find.byTooltip('New user'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Test User');
    await tester.enterText(find.byType(TextFormField).at(1), 'practice11');
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'test@example.com',
    );
    await tester.tap(find.text('Save'));
    await tester.pump();
    final saving = find.widgetWithText(ElevatedButton, 'Saving…');
    expect(tester.widget<ElevatedButton>(saving).onPressed, isNull);
    await tester.tap(saving);
    await tester.pump();
    expect(posts, 1);

    allowResponse.complete();
    await tester.pumpAndSettle();
    expect(find.text('Test User'), findsOneWidget);
    await tester.tap(find.text('Test User'));
    await tester.pumpAndSettle();
    expect(find.text('ID: 11'), findsOneWidget);
  });
}

class _SignedOutStore extends SecureStore {
  const _SignedOutStore();

  @override
  Future<String?> readToken() async => null;
}
