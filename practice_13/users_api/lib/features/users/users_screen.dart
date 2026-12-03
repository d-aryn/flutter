import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../profile/profile_model.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'new_user_screen.dart';
import 'users_model.dart';
import 'widgets/offline_banner.dart';
import 'widgets/message_view.dart';
import 'widgets/loading_view.dart';
import 'widgets/offline_view.dart';
import 'widgets/server_error_view.dart';
import 'widgets/generic_error_view.dart';
import 'widgets/user_list.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const _ProfileIcon(),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const NewUserScreen())),
        icon: const Icon(Icons.person_add),
        label: const Text('New user'),
      ),
      body: const _UsersBody(),
    );
  }
}

class _UsersBody extends StatelessWidget {
  const _UsersBody();

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();
    if (m.loading && m.items.isEmpty) return const LoadingView();

    final city = context.watch<SettingsModel>().city;
    final shown = city == null
        ? m.items
        : m.items.where((u) => u.address.city == city).toList();

    // exhaustive: ApiException is sealed, so no default arm
    return switch (m.error) {
      null => Column(
        children: [
          if (m.fromCache) OfflineBanner(onRetry: m.load, busy: m.loading),
          if (city != null) _CityFilterChip(city),
          Expanded(
            child: RefreshIndicator(onRefresh: m.load, child: UserList(shown)),
          ),
        ],
      ),
      NoConnectionException() => OfflineView(onRetry: m.load),
      NotFoundException() || UnauthorizedException() => MessageView(
        icon: Icons.block,
        text: 'This list is not available.',
        onRetry: m.load,
      ),
      ServerException(:final status) => ServerErrorView(
        status,
        onRetry: m.load,
      ),
      BadResponseException() => const GenericErrorView(),
    };
  }
}

class _CityFilterChip extends StatelessWidget {
  const _CityFilterChip(this.city);

  final String city;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: InputChip(
          avatar: const Icon(Icons.location_city, size: 18),
          label: Text(city),
          onDeleted: () => context.read<SettingsModel>().setCity(null),
        ),
      ),
    );
  }
}

class _ProfileIcon extends StatelessWidget {
  const _ProfileIcon();

  @override
  Widget build(BuildContext context) {
    final avatar = context.watch<ProfileModel>().avatar;
    if (avatar == null) return const Icon(Icons.account_circle);
    return CircleAvatar(radius: 14, foregroundImage: FileImage(avatar));
  }
}
