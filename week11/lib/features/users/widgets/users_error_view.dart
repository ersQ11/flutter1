import 'package:flutter/material.dart';

class UsersErrorView extends StatelessWidget {
  const UsersErrorView(this.message, {super.key, this.onRetry});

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
