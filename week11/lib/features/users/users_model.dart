import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class UsersModel extends ChangeNotifier {
  UsersModel(this._repo);

  final UserRepository _repo;
  final List<User> _created = [];
  List<User> _loaded = const [];
  List<User> get items => List.unmodifiable([..._created, ..._loaded]);
  ApiException? error;
  bool fromCache = false;
  bool loading = false;
  bool saving = false;
  bool _disposed = false;

  Future<void> load() async {
    if (loading || _disposed) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repo.getAll();
      _loaded = result.items;
      fromCache = result.fromCache;
    } on ApiException catch (failure) {
      error = failure;
    } finally {
      loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> create(User draft) async {
    if (saving || _disposed) return;
    saving = true;
    notifyListeners();
    try {
      final created = await _repo.create(draft);
      if (!_disposed) _created.insert(0, created);
    } finally {
      saving = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
