part of 'user_repository.dart';

class HttpUserRepository implements UserRepository {
  // Keep construction sites distinct from the declaration in the layer grep.
  // ignore: unnecessary_constructor_name
  HttpUserRepository.new(this._api, {required this._cache});

  final ApiClient _api;
  final UsersCache? _cache;
  static const _usersPath = '/users';

  @override
  Future<UsersResult> getAll() async {
    final List<User> fresh;
    try {
      fresh = await _fetch();
    } on NoConnectionException {
      final saved = await _loadCache();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }

    try {
      await _cache?.save(fresh);
    } on FileSystemException {
      // A disk write failure should not hide a valid network response.
    } on MissingPlatformDirectoryException {
      // The network response is still usable without local storage.
    }
    return (items: fresh, fromCache: false);
  }

  Future<List<User>?> _loadCache() async {
    try {
      return await _cache?.load();
    } on FileSystemException {
      return null;
    } on MissingPlatformDirectoryException {
      return null;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<List<User>> _fetch() => _read(
    _usersPath,
    _api.get(Uri.https(_api.host, _usersPath)),
    200,
    (json) => (json as List<Object?>).map(_parseUser).toList(),
  );

  @override
  Future<User> getById(int id) {
    final path = '$_usersPath/$id';
    return _read(path, _api.get(Uri.https(_api.host, path)), 200, _parseUser);
  }

  @override
  Future<User> create(User draft) {
    final body = draft.toJson()..remove('id');
    return _read(
      _usersPath,
      _api.post(Uri.https(_api.host, _usersPath), body: jsonEncode(body)),
      201,
      _parseUser,
    );
  }

  User _parseUser(Object? json) {
    final user = json as Map<String, dynamic>;
    if (user case {'address': {'geo': {'lat': final latitude}}}
        when latitude is! String) {
      throw const BadResponseException('users: lat is not a String');
    }
    return User.fromJson(user);
  }

  Future<T> _read<T>(
    String path,
    Future<http.Response> pending,
    int expectedStatus,
    T Function(Object?) parse,
  ) async {
    final response = await pending;
    final json = _api.decodeResponse(response, expectedStatus: expectedStatus);
    try {
      return parse(json);
    } on TypeError catch (error) {
      throw BadResponseException('$path: $error');
    } on FormatException catch (error) {
      throw BadResponseException('$path: $error');
    }
  }
}
