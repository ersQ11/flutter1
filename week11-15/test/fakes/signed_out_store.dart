import 'package:users_app/core/storage/secure_store.dart';

class SignedOutStore extends SecureStore {
  const SignedOutStore();

  @override
  Future<String?> readToken() async => null;
}
