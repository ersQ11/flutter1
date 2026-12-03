import 'package:flutter/material.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, this.onRetry});

  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) => MaterialBanner(
    content: const Text('Saved data · no connection'),
    leading: const Icon(Icons.cloud_off_outlined),
    actions: [TextButton(onPressed: onRetry, child: const Text('Retry'))],
  );
}
