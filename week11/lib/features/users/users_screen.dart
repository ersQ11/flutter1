import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'new_user_screen.dart';
import 'user_detail_screen.dart';
import 'users_model.dart';
import 'widgets/users_error_view.dart';
import 'widgets/users_header.dart';
import 'widgets/users_list.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final city = context.watch<SettingsModel?>()?.city;
    final allUsers = model.items;
    final cities = {
      for (final user in allUsers)
        if (user.address.city.isNotEmpty) user.address.city,
    }.toList();
    final users = [
      for (final user in allUsers)
        if (city == null || user.address.city == city) user,
    ];

    return Scaffold(
      appBar: UsersHeader(
        onSettings: () => _open(context, SettingsScreen(cities: cities)),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'New user',
        onPressed: () => _open(
          context,
          ChangeNotifierProvider.value(
            value: model,
            child: const NewUserScreen(),
          ),
        ),
        child: const Icon(Icons.add),
      ),
      body: switch (model.error) {
        null when model.loading && allUsers.isEmpty && !model.fromCache =>
          const Center(child: CircularProgressIndicator()),
        null => UsersList(
          users: users,
          city: city,
          showOfflineBanner: model.fromCache,
          loading: model.loading,
          onRefresh: model.load,
          onOpenUser: (user) => _open(context, UserDetailScreen(user: user)),
        ),
        NoConnectionException() => UsersErrorView(
          'No connection',
          onRetry: model.load,
        ),
        ServerException(:final status) => UsersErrorView(
          'Server error ($status)',
          onRetry: model.load,
        ),
        NotFoundException() => const UsersErrorView('Users not found'),
        UnauthorizedException() => const UsersErrorView(
          'Authorization required',
        ),
        BadResponseException() => const UsersErrorView(
          'Could not read the server response',
        ),
      },
    );
  }

  Future<void> _open(BuildContext context, Widget screen) async {
    await Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (_) => screen));
  }
}
