import 'package:flutter_test/flutter_test.dart';
import 'package:validated_form/validation.dart';

void main() {
  test('email validation rejects missing and malformed addresses', () {
    expect(validateEmail(null), isNotNull);
    expect(validateEmail('demo@example'), isNotNull);
    expect(validateEmail(' demo@example.com '), isNull);
  });
}
