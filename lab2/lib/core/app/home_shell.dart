import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/account/settings_screen.dart';
import '../../features/catalogue/catalogue_model.dart';
import '../../features/catalogue/catalogue_screen.dart';
import '../../features/shelf/shelf_count_badge.dart';
import '../../features/shelf/shelf_model.dart';
import '../../features/shelf/shelf_screen.dart';

/// The signed-in app: three tabs. Each tab keeps its state (IndexedStack).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    // The first loads after sign-in (or a restart signed in) — after the
    // first frame: load() notifies at once, and notifying listeners while
    // the tree is still being built is an error.
    final catalogue = context.read<CatalogueModel>();
    final shelf = context.read<ShelfModel>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(catalogue.load());
      unawaited(shelf.load());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: const [CatalogueScreen(), ShelfScreen(), SettingsScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.travel_explore),
            label: 'Catalogue',
          ),
          NavigationDestination(
            icon: ShelfCountBadge(icon: Icons.bookmarks_outlined),
            selectedIcon: ShelfCountBadge(icon: Icons.bookmarks),
            label: 'My shelf',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
