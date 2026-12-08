part of 'settings_screen.dart';

class _SettingsScreenState extends State<SettingsScreen> {
  bool _signingOut = false;

  Future<void> _saveSetting(Future<void> write) async {
    try {
      await write;
    } on PlatformException {
      if (!mounted) return;
      _showMessage('Could not save the setting. Try again.');
    }
  }

  Future<void> _signOut() async {
    setState(() => _signingOut = true);
    try {
      await context.read<AuthModel>().logout();
      if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
    } on PlatformException {
      if (!mounted) return;
      _showMessage('Could not sign out. Try again.');
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  Future<void> _editHost(SettingsModel settings) async {
    final form = GlobalKey<FormState>();
    String? host;
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Developer: API host'),
        content: Form(
          key: form,
          child: TextFormField(
            initialValue: settings.hostOverride,
            autofocus: true,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'HTTPS host',
              hintText: Env.host,
              helperText: 'Leave blank to use the build host.',
            ),
            validator: (value) {
              final input = value?.trim() ?? '';
              if (input.isEmpty) {
                host = null;
                return null;
              }
              final uri = Uri.tryParse('https://$input');
              if (uri == null ||
                  uri.host.isEmpty ||
                  uri.userInfo.isNotEmpty ||
                  uri.path.isNotEmpty ||
                  uri.hasQuery ||
                  uri.hasFragment ||
                  uri.port < 1 ||
                  uri.port > 65535 ||
                  RegExp(r'[\s@]').hasMatch(input)) {
                return 'Enter a hostname with an optional port.';
              }
              host = uri.authority;
              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState?.validate() ?? false) {
                Navigator.of(context).pop(true);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved != true || !mounted) return;
    await _saveSetting(settings.setHostOverride(host));
  }

  void _showMessage(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final cities = {...widget.cities, ?settings.city}.toList()..sort();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.dark,
            onChanged: (value) => _saveSetting(settings.setDark(value)),
          ),
          CityFilterRow(
            cities: cities,
            selectedCity: settings.city,
            onChanged: (value) => _saveSetting(settings.setCity(value)),
          ),
          ListTile(
            leading: const Icon(Icons.account_circle_outlined),
            title: const Text('Profile'),
            onTap: () async {
              await Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const AboutScreen()),
            ),
          ),
          if (kDebugMode)
            ListTile(
              title: const Text('Developer: API host'),
              subtitle: Text(settings.hostOverride ?? Env.host),
              onTap: () => _editHost(settings),
            ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: Text(_signingOut ? 'Signing out…' : 'Sign out'),
            enabled: !_signingOut,
            onTap: _signingOut ? null : _signOut,
          ),
        ],
      ),
    );
  }
}
