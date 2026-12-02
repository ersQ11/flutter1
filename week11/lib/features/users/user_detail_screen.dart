import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/storage/secure_store.dart';
import 'user.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});

  final User user;

  Future<void> _open(BuildContext context, Uri? uri) async {
    try {
      if (uri != null &&
          await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        return;
      }
    } on PlatformException {
      // An unavailable handler can fail through the platform channel too.
    }
    if (context.mounted) _showMessage(context, 'No app can open this');
  }

  Future<void> _copyToken(BuildContext context) async {
    try {
      final token = await context.read<SecureStore>().readToken();
      if (!context.mounted) return;
      if (token == null) {
        _showMessage(context, 'No session token');
        return;
      }
      await Clipboard.setData(ClipboardData(text: token));
      if (context.mounted) _showMessage(context, 'Token copied');
    } on PlatformException {
      if (context.mounted) _showMessage(context, 'Could not copy token');
    }
  }

  void _showMessage(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final address = user.address;
    final site = user.website?.trim() ?? '';
    final siteUri = Uri.tryParse(
      'https://${site.replaceFirst(RegExp(r'^https?://', caseSensitive: false), '')}',
    );
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('ID: ${user.id}'),
          Text('Username: ${user.username}'),
          if (user.email.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.email_outlined),
              title: Text(user.email),
              onTap: () =>
                  _open(context, Uri(scheme: 'mailto', path: user.email)),
            ),
          if (user.phoneDigits.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.phone_outlined),
              title: Text(user.phone),
              onTap: () =>
                  _open(context, Uri(scheme: 'tel', path: user.phoneDigits)),
            ),
          if (site.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(site),
              onTap: () => _open(
                context,
                siteUri?.host.isNotEmpty == true ? siteUri : null,
              ),
            ),
          Text('Street: ${address.street}'),
          Text('Suite: ${address.suite}'),
          Text('City: ${address.city}'),
          Text('Zipcode: ${address.zipcode}'),
          Text('Coordinates: ${address.geo.lat}, ${address.geo.lng}'),
          Text('Company: ${user.company.name}'),
          Text('Catch phrase: ${user.company.catchPhrase}'),
          if (kDebugMode)
            OutlinedButton(
              onPressed: () => _copyToken(context),
              child: const Text('Copy token to clipboard'),
            ),
        ],
      ),
    );
  }
}
