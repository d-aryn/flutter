import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../settings/settings_model.dart';
import 'new_user_screen.dart';
import 'users_model.dart';
import 'widgets/offline_banner.dart';
import 'widgets/loading_view.dart';
import 'widgets/user_list.dart';
import 'widgets/users_app_bar.dart';
import 'widgets/users_empty_view.dart';
import 'widgets/users_error_view.dart';
import 'widgets/city_filter_chip.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const UsersAppBar(),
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

    final error = m.error;
    if (error != null) return UsersErrorView(error, onRetry: m.load);

    return Column(
      children: [
        if (m.fromCache) OfflineBanner(onRetry: m.load, busy: m.loading),
        if (city != null) CityFilterChip(city),
        Expanded(
          child: RefreshIndicator(
            onRefresh: m.load,
            child: shown.isEmpty ? UsersEmptyView(city: city) : UserList(shown),
          ),
        ),
      ],
    );
  }
}
