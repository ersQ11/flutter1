import 'package:flutter_test/flutter_test.dart';
import 'package:users_app/features/users/user.dart';

import '../../fixtures/users_json.dart';

void main() {
  group('User.fromJson', () {
    test('parses user 1 including the city and latitude', () {
      final user = User.fromJson(userOne());

      expect(user.name, 'Leanne Graham');
      expect(user.address.city, 'Gwenborough');
      expect(user.address.geo.lat, isA<double>());
      expect(user.address.geo.lat, -37.3159);
    });

    test('rejects a string ID', () {
      final json = userOne()..['id'] = '1';

      expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
    });
  });
  test('Geo.fromJson rejects a numeric latitude', () {
    final user = userOneWithNumericLatitude();
    final address = user['address'] as Map<String, dynamic>;
    final geo = address['geo'] as Map<String, dynamic>;

    expect(() => Geo.fromJson(geo), throwsA(isA<TypeError>()));
  });
}
