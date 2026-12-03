import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../settings/settings_model.dart';
import '../users_model.dart';
import 'city_filter_chip.dart';
import 'loading_view.dart';
import 'offline_banner.dart';
import 'user_list.dart';
import 'users_empty_view.dart';
import 'users_error_view.dart';

class UsersBody extends StatelessWidget {
  const UsersBody({super.key});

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
