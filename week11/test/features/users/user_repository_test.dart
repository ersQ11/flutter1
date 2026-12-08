import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_app/core/api/api_client.dart';
import 'package:users_app/core/api/api_exception.dart';
import 'package:users_app/features/users/user_repository.dart';

import '../../fakes/signed_out_store.dart';
import '../../fixtures/users_json.dart';

HttpUserRepository repositoryWith(MockClientHandler handler) {
  final api = ApiClient(MockClient(handler), const SignedOutStore());
  addTearDown(api.close);
  return HttpUserRepository(api, cache: null);
}

void main() {
  group('HttpUserRepository.getById', () {
    test('maps 404 to NotFoundException', () async {
      final repo = repositoryWith((request) async {
        expect(request.url.path, '/users/99');
        return http.Response('{"error":"gone"}', 404);
      });

      await expectLater(repo.getById(99), throwsA(isA<NotFoundException>()));
    });

    test('maps 500 to ServerException with the status', () async {
      final repo = repositoryWith((_) async => http.Response('', 500));

      await expectLater(
        repo.getById(99),
        throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
      );
    });

    test('maps SocketException to NoConnectionException', () async {
      final repo = repositoryWith(
        (_) async => throw const SocketException('down'),
      );

      await expectLater(
        repo.getById(99),
        throwsA(isA<NoConnectionException>()),
      );
    });
  });
  test('maps numeric latitude to a specific BadResponseException', () async {
    final body = jsonEncode([userOneWithNumericLatitude()]);
    final repo = repositoryWith((_) async => http.Response(body, 200));

    await expectLater(
      repo.getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (error) => error.detail,
          'detail',
          'users: lat is not a String',
        ),
      ),
    );
  });
}
