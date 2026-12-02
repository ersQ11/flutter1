import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  static const avatarKey = 'avatarPath';

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _picker = ImagePicker();
  FileImage? _avatar;
  bool _working = false;

  bool get _supportsPhoto =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();
    if (_supportsPhoto) {
      // There is no permission request until the user taps Take photo.
      unawaited(_restorePhoto());
    }
  }

  Future<void> _restorePhoto() async {
    final prefs = context.read<SharedPreferencesAsync>();
    try {
      final path = await prefs.getString(ProfileScreen.avatarKey) ?? '';
      if (path.isEmpty) return;
      final file = File(path);
      if (await file.exists() && mounted && _avatar == null) {
        setState(() => _avatar = FileImage(file));
      }
    } on PlatformException {
      if (mounted) _showMessage('Could not load your profile photo.');
    } on FileSystemException {
      if (mounted) _showMessage('Could not load your profile photo.');
    }
  }

  Future<void> _choosePhoto(ImageSource source) async {
    if (_working) return;
    final prefs = context.read<SharedPreferencesAsync>();
    setState(() => _working = true);
    try {
      if (source == ImageSource.camera && !await _requestCamera()) return;
      if (!mounted) return;
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      if (picked == null || !mounted) return;

      final documents = await getApplicationDocumentsDirectory();
      final pending = await File(picked.path)
          .copy('${documents.path}/avatar.pending');
      final file = await pending.rename('${documents.path}/avatar.jpg');
      await prefs.setString(ProfileScreen.avatarKey, file.path);
      final avatar = FileImage(file);
      await avatar.evict();
      if (!mounted) return;
      setState(() => _avatar = avatar);
    } on PlatformException {
      if (mounted) _showMessage('Could not access the photo. Try again.');
    } on FileSystemException {
      if (mounted) _showMessage('Could not save the photo. Try again.');
    } on MissingPlatformDirectoryException {
      if (mounted) _showMessage('Could not find the Documents folder.');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<bool> _requestCamera() async {
    final status = await Permission.camera.request();
    if (!mounted) return false;
    switch (status) {
      case PermissionStatus.granted:
        return true;
      case PermissionStatus.denied:
        _showMessage('Camera access is needed to take a profile photo.');
      case PermissionStatus.permanentlyDenied:
        final openSettings = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Camera permission blocked'),
            content: const Text(
              'Allow camera access in your device settings to take a '
              'profile photo. You can still choose a photo from the gallery.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Open settings'),
              ),
            ],
          ),
        );
        if (openSettings == true && mounted && !await openAppSettings()) {
          if (mounted) _showMessage('Could not open device settings.');
        }
      case PermissionStatus.restricted:
        _showMessage('Camera access is restricted by your device.');
      case PermissionStatus.limited:
      case PermissionStatus.provisional:
        _showMessage('Full camera access is needed to take a photo.');
    }
    return false;
  }

  void _showMessage(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Profile')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: CircleAvatar(
            radius: 56,
            foregroundImage: _avatar,
            child: const Text('U', style: TextStyle(fontSize: 40)),
          ),
        ),
        const SizedBox(height: 24),
        if (_supportsPhoto) ...[
          OutlinedButton.icon(
            onPressed: _working
                ? null
                : () => _choosePhoto(ImageSource.gallery),
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Choose photo'),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _working ? null : () => _choosePhoto(ImageSource.camera),
            icon: const Icon(Icons.photo_camera_outlined),
            label: const Text('Take photo'),
          ),
        ],
      ],
    ),
  );
}
