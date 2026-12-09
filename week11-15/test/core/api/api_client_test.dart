import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:users_app/core/api/api_client.dart';
import 'package:users_app/core/api/api_exception.dart';
import 'package:users_app/core/storage/secure_store.dart';

void main() {
  testWidgets(
    'A pending request times out and is cancelled after ten seconds',
    (tester) async {
      final client = _PendingClient();
      final api = ApiClient(client, const _TestStore());
      addTearDown(api.close);

      final result = api.get(Uri.https(api.host, '/users'));
      var timedOut = false;
      final checked = expectLater(
        result,
        throwsA(isA<NoConnectionException>()),
      ).then((_) => timedOut = true);

      await tester.pump();
      expect(client.authorization, 'Bearer tok_test');
      await tester.pump(const Duration(milliseconds: 9999));
      expect(timedOut, isFalse);
      expect(client.cancelled.isCompleted, isFalse);

      await tester.pump(const Duration(milliseconds: 1));
      expect(timedOut, isTrue);
      expect(client.cancelled.isCompleted, isTrue);
      await checked;
    },
  );
}

class _TestStore extends SecureStore {
  const _TestStore();

  @override
  Future<String?> readToken() async => 'tok_test';
}

class _PendingClient extends http.BaseClient {
  final cancelled = Completer<void>();
  String? authorization;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    authorization = request.headers['Authorization'];
    await (request as http.AbortableRequest).abortTrigger;
    cancelled.complete();
    throw http.RequestAbortedException(request.url);
  }
}
