import 'package:flutter/material.dart';

import '../../profile/profile_screen.dart';
import '../../profile/widgets/profile_icon.dart';
import '../../settings/settings_screen.dart';

/// The header of the users screen: title, profile and settings.
class UsersAppBar extends StatelessWidget implements PreferredSizeWidget {
  const UsersAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  void _push(BuildContext context, Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('Users'),
      actions: [
        IconButton(
          tooltip: 'Profile',
          icon: const ProfileIcon(),
          onPressed: () => _push(context, const ProfileScreen()),
        ),
        IconButton(
          tooltip: 'Settings',
          icon: const Icon(Icons.settings),
          onPressed: () => _push(context, const SettingsScreen()),
        ),
      ],
    );
  }
}
