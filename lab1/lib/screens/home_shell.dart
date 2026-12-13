import 'package:flutter/material.dart';

import '../data/seed.dart';
import '../models/profile.dart';
import '../models/workout.dart';
import '../routes.dart';
import '../widgets/confirm_dialog.dart';
import 'favourites_tab.dart';
import 'list_tab.dart';
import 'profile_tab.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _titles = ['Workout plans', 'Favourites', 'Profile'];
  static const _profileTab = 2;

  List<Workout> _workouts = seedWorkouts();
  Profile _profile = const Profile.empty();
  int _tab = 0;

  void _selectTab(int index) => setState(() => _tab = index);

  void _replace(Workout updated) {
    setState(() {
      _workouts = [for (final w in _workouts) w.id == updated.id ? updated : w];
    });
  }

  void _delete(String id) {
    setState(() => _workouts = _workouts.where((w) => w.id != id).toList());
  }

  void _toggleFavourite(Workout workout) =>
      _replace(workout.copyWith(favourite: !workout.favourite));

  void _setProfile(Profile profile) => setState(() => _profile = profile);

  void _open(Workout workout) {
    Navigator.pushNamed(
      context,
      Routes.detail,
      arguments: DetailArgs(
        workout: workout,
        profile: _profile,
        onChanged: _replace,
        onDelete: _delete,
        onGoToProfile: () => _selectTab(_profileTab),
      ),
    );
  }

  Future<void> _add() async {
    final created = await Navigator.pushNamed<Workout>(
      context,
      Routes.form,
      arguments: const FormArgs(),
    );
    if (created == null || !mounted) return;
    setState(() => _workouts = [..._workouts, created]);
  }

  void _showAbout() {
    Navigator.pop(context);
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Workout plans'),
        content: const Text(
          'Find a group workout, join it and keep your favourites.\n\n'
          'Lab 1 · Mobile development · version 1.0.0',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _reset() async {
    Navigator.pop(context);
    final ok = await confirm(
      context,
      title: 'Reset data?',
      message: 'All workouts go back to the seed and your profile is cleared.',
      action: 'Reset',
    );
    if (!ok || !mounted) return;
    setState(() {
      _workouts = seedWorkouts();
      _profile = const Profile.empty();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_tab])),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: scheme.primaryContainer),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  'Workout plans',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
            ListTile(
              title: const Text('About'),
              trailing: const Icon(Icons.info_outline),
              onTap: _showAbout,
            ),
            ListTile(
              title: const Text('Reset data'),
              trailing: const Icon(Icons.restore),
              onTap: _reset,
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _tab,
        children: [
          ListTab(
            workouts: _workouts,
            onOpen: _open,
            onToggleFavourite: _toggleFavourite,
          ),
          FavouritesTab(
            workouts: _workouts,
            onOpen: _open,
            onToggleFavourite: _toggleFavourite,
            onBrowse: () => _selectTab(0),
          ),
          ProfileTab(
            profile: _profile,
            workouts: _workouts,
            themeMode: widget.themeMode,
            onProfileChanged: _setProfile,
            onThemeModeChanged: widget.onThemeModeChanged,
            onOpen: _open,
            onToggleFavourite: _toggleFavourite,
          ),
        ],
      ),
      floatingActionButton: _tab == 0
          ? FloatingActionButton(
              tooltip: 'New workout',
              onPressed: _add,
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center),
            label: 'Workouts',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favourites',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
