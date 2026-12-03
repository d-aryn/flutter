import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../settings/settings_model.dart';
import 'profile_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _picker = ImagePicker();
  bool _busy = false;

  /// Gallery: the system photo picker needs no runtime permission.
  Future<void> _choosePhoto() => _pick(ImageSource.gallery);

  /// Camera: asked at the moment of the tap — never in initState —
  /// and every answer the OS can give is handled.
  Future<void> _takePhoto() async {
    final status = await Permission.camera.request();
    if (!mounted) return;
    switch (status) {
      case PermissionStatus.granted:
      case PermissionStatus.limited:
      case PermissionStatus.provisional:
        await _pick(ImageSource.camera);
      case PermissionStatus.denied:
        _snack(
          'Without the camera you can still choose a photo from the gallery.',
        );
      case PermissionStatus.restricted:
        _snack('The camera is restricted on this device.');
      case PermissionStatus.permanentlyDenied:
        await _showOpenSettingsDialog();
    }
  }

  Future<void> _pick(ImageSource source) async {
    setState(() => _busy = true);
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (picked == null) return; // Cancel: nothing to do, not an error
      if (!mounted) return;
      await context.read<ProfileModel>().setAvatar(picked.path);
    } on Exception {
      _snack('Could not get the photo.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showOpenSettingsDialog() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.no_photography),
        title: const Text('Camera is off for this app'),
        content: const Text(
          'You said No to the camera, so the system will not ask again. '
          'To take a profile photo, turn the camera on in Settings → '
          'Permissions. You can also just choose a photo from the gallery.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (open ?? false) {
      final opened = await openAppSettings();
      if (!opened) _snack('Could not open Settings.');
    }
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileModel>();
    final email = context.watch<SettingsModel>().email ?? '';
    final avatar = profile.avatar;
    final initial = email.isEmpty ? '?' : email[0].toUpperCase();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: CircleAvatar(
              radius: 64,
              foregroundImage: avatar == null ? null : FileImage(avatar),
              child: Text(initial, style: const TextStyle(fontSize: 48)),
            ),
          ),
          const SizedBox(height: 12),
          Text(email, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          if (_busy) const LinearProgressIndicator(),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _busy ? null : _takePhoto,
            icon: const Icon(Icons.photo_camera),
            label: const Text('Take photo'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _busy ? null : _choosePhoto,
            icon: const Icon(Icons.photo_library),
            label: const Text('Choose photo'),
          ),
          if (avatar != null) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _busy ? null : profile.removeAvatar,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Remove photo'),
            ),
          ],
        ],
      ),
    );
  }
}
