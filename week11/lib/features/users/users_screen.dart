import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'new_user_screen.dart';
import 'user_detail_screen.dart';
import 'users_model.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final city = context.watch<SettingsModel>().city;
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
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () async {
              await Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(cities: cities),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'New user',
        onPressed: () async {
          await Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider.value(
                value: model,
                child: const NewUserScreen(),
              ),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: switch (model.error) {
        null when model.loading && allUsers.isEmpty && !model.fromCache =>
          const Center(child: CircularProgressIndicator()),
        null => Column(
          children: [
            if (model.fromCache)
              MaterialBanner(
                content: const Text('Saved data · no connection'),
                leading: const Icon(Icons.cloud_off_outlined),
                actions: [
                  TextButton(
                    onPressed: model.loading ? null : model.load,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: model.load,
                child: users.isEmpty && city != null
                    ? ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text('No users in $city'),
                          ),
                        ],
                      )
                    : ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: users.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final user = users[index];
                          return ListTile(
                            title: Text(user.name),
                            subtitle: Text(
                              '${user.email}\n${user.address.city}',
                            ),
                            isThreeLine: true,
                            onTap: () async {
                              await Navigator.of(context).push<void>(
                                MaterialPageRoute(
                                  builder: (_) => UserDetailScreen(user: user),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
        NoConnectionException() => _ErrorView('Offline', onRetry: model.load),
        ServerException(:final status) => _ErrorView(
          'Server error ($status)',
          onRetry: model.load,
        ),
        NotFoundException() => const _ErrorView('Users not found'),
        UnauthorizedException() => const _ErrorView('Authorization required'),
        BadResponseException() => const _ErrorView(
          'Could not read the server response',
        ),
      },
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView(this.message, {this.onRetry});

  final String message;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message),
        if (onRetry != null)
          ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    ),
  );
}
