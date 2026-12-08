import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/env.dart';
import 'user.dart';

class UsersCache {
  UsersCache({
    Future<Directory> Function()? documentsDirectory,
    String host = Env.defaultHost,
  }) : _documentsDirectory =
           documentsDirectory ?? getApplicationDocumentsDirectory,
       _fileName = host == Env.defaultHost
           ? 'users.json'
           : 'users-${base64UrlEncode(utf8.encode(host))}.json';

  final Future<Directory> Function() _documentsDirectory;
  final String _fileName;

  Future<void> save(List<User> users) async {
    final documents = await _documentsDirectory();
    final pending = await documents.createTemp('users-');
    try {
      final file = File('${pending.path}/users.json');
      await file.writeAsString(
        jsonEncode([for (final user in users) user.toJson()]),
        flush: true,
      );
      await file.rename('${documents.path}/$_fileName');
    } finally {
      await pending.delete(recursive: true);
    }
  }

  Future<List<User>?> load() async {
    final documents = await _documentsDirectory();
    final file = File('${documents.path}/$_fileName');
    if (!await file.exists()) return null;
    final json = jsonDecode(await file.readAsString()) as List<dynamic>;
    return [
      for (final entry in json) User.fromJson(entry as Map<String, dynamic>),
    ];
  }
}
