import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app/routes.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../catalogue/book_subject.dart';
import '../shelf/shelf_model.dart';
import 'auth_model.dart';
import 'photo_flow.dart';
import 'profile_model.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final sure = await confirm(context, title: 'Sign out?', yes: 'Sign out');
    if (!sure || !context.mounted) return;
    context.read<ShelfModel>().clear();
    await context.read<AuthModel>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const _ProfileHeader(),
          SwitchListTile(
            title: const Text('Dark mode'),
            secondary: const Icon(Icons.dark_mode_outlined),
            value: settings.dark,
            onChanged: (v) => context.read<SettingsModel>().setDark(v),
          ),
          ListTile(
            leading: const Icon(Icons.filter_alt_outlined),
            title: const Text('Default subject'),
            trailing: DropdownButton<BookSubject>(
              value: settings.subject,
              items: [
                for (final s in BookSubject.values)
                  DropdownMenuItem(value: s, child: Text(s.label)),
              ],
              onChanged: (s) {
                if (s != null) context.read<SettingsModel>().setSubject(s);
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.pushNamed(context, Routes.about),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            onTap: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  Future<void> _change(BuildContext context) async {
    final profile = context.read<ProfileModel>();
    final path = await takeProfilePhoto(context);
    if (path == null) return;
    await profile.setAvatar(path);
  }

  @override
  Widget build(BuildContext context) {
    final File? avatar = context.watch<ProfileModel>().avatar;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          CircleAvatar(
            radius: 48,
            backgroundImage: avatar == null ? null : FileImage(avatar),
            child: avatar == null ? const Icon(Icons.person, size: 48) : null,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _change(context),
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Take photo'),
              ),
              if (avatar != null)
                TextButton(
                  onPressed: () => context.read<ProfileModel>().removeAvatar(),
                  child: const Text('Remove'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
