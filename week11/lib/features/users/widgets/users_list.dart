import 'package:flutter/material.dart';

import '../user.dart';
import 'offline_banner.dart';
import 'user_tile.dart';
import 'users_empty_state.dart';

class UsersList extends StatelessWidget {
  const UsersList({
    super.key,
    required this.users,
    required this.city,
    required this.showOfflineBanner,
    required this.loading,
    required this.onRefresh,
    required this.onOpenUser,
  });

  final List<User> users;
  final String? city;
  final bool showOfflineBanner;
  final bool loading;
  final Future<void> Function() onRefresh;
  final ValueChanged<User> onOpenUser;

  @override
  Widget build(BuildContext context) {
    final selectedCity = city;
    return Column(
      children: [
        if (showOfflineBanner)
          OfflineBanner(onRetry: loading ? null : onRefresh),
        Expanded(
          child: RefreshIndicator(
            onRefresh: onRefresh,
            child: users.isEmpty && selectedCity != null
                ? UsersEmptyState(city: selectedCity)
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: users.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final user = users[index];
                      return UserTile(
                        user: user,
                        onTap: () => onOpenUser(user),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
