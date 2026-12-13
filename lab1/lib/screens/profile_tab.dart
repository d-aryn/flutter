import 'package:flutter/material.dart';

import '../models/profile.dart';
import '../models/workout.dart';
import '../widgets/workout_card.dart';
import 'list_tab.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({
    super.key,
    required this.profile,
    required this.workouts,
    required this.themeMode,
    required this.onProfileChanged,
    required this.onThemeModeChanged,
    required this.onOpen,
    required this.onToggleFavourite,
  });

  final Profile profile;
  final List<Workout> workouts;
  final ThemeMode themeMode;
  final ValueChanged<Profile> onProfileChanged;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final ValueChanged<Workout> onOpen;
  final ValueChanged<Workout> onToggleFavourite;

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  static final _groupPattern = RegExp(r'^[A-Z]{2,4}-\d{4}$');

  final _nameKey = GlobalKey<FormFieldState<String>>();
  final _groupKey = GlobalKey<FormFieldState<String>>();
  late final TextEditingController _name;
  late final TextEditingController _group;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.profile.name);
    _group = TextEditingController(text: widget.profile.group);
  }

  @override
  void didUpdateWidget(ProfileTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profile.name != widget.profile.name) {
      _name.text = widget.profile.name;
    }
    if (oldWidget.profile.group != widget.profile.group) {
      _group.text = widget.profile.group;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _group.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final name = (value ?? '').trim();
    if (name.length < 2) return 'At least 2 characters';
    return null;
  }

  String? _validateGroup(String? value) {
    if (!_groupPattern.hasMatch((value ?? '').trim())) {
      return 'Format: SE-2401';
    }
    return null;
  }

  void _saveName() {
    if (!(_nameKey.currentState?.validate() ?? false)) return;
    widget.onProfileChanged(widget.profile.copyWith(name: _name.text.trim()));
    _saved();
  }

  void _saveGroup() {
    if (!(_groupKey.currentState?.validate() ?? false)) return;
    widget.onProfileChanged(widget.profile.copyWith(group: _group.text.trim()));
    _saved();
  }

  void _saveAll() {
    final nameOk = _nameKey.currentState?.validate() ?? false;
    final groupOk = _groupKey.currentState?.validate() ?? false;
    if (!nameOk || !groupOk) return;
    widget.onProfileChanged(
      Profile(name: _name.text.trim(), group: _group.text.trim()),
    );
    FocusManager.instance.primaryFocus?.unfocus();
    _saved();
  }

  void _saved() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Profile saved')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = widget.profile.name;
    final lists = widget.workouts.fold(
      0,
      (n, s) => name.isNotEmpty && s.contains(name) ? n + 1 : n,
    );
    final mine =
        widget.workouts
            .where((w) => name.isNotEmpty && w.contains(name))
            .toList()
          ..sort(compareWorkouts);
    const modes = [
      (ThemeMode.system, 'System'),
      (ThemeMode.light, 'Light'),
      (ThemeMode.dark, 'Dark'),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextFormField(
          key: _nameKey,
          controller: _name,
          validator: _validateName,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          textInputAction: TextInputAction.next,
          keyboardType: TextInputType.name,
          textCapitalization: TextCapitalization.words,
          onFieldSubmitted: (_) => _saveName(),
          onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          decoration: const InputDecoration(
            labelText: 'Name',
            helperText: 'Press Enter to save',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          key: _groupKey,
          controller: _group,
          validator: _validateGroup,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.characters,
          onFieldSubmitted: (_) => _saveGroup(),
          onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          decoration: const InputDecoration(
            labelText: 'Group',
            hintText: 'SE-2401',
            helperText: 'Press Enter to save',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _saveAll,
          icon: const Icon(Icons.save_outlined),
          label: const Text('Save'),
        ),
        const SizedBox(height: 24),
        Text(
          'You are on $lists ${lists == 1 ? 'list' : 'lists'}',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text('My workouts', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        if (mine.isEmpty)
          Text(
            name.isEmpty
                ? 'Save your name, then join a workout — it will appear here.'
                : 'Join a workout and it will appear here.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
        else
          for (final workout in mine)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: WorkoutCard(
                key: ValueKey(workout.id),
                workout: workout,
                onTap: () => widget.onOpen(workout),
                onToggleFavourite: () => widget.onToggleFavourite(workout),
              ),
            ),
        const SizedBox(height: 24),
        Text('Theme', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final (mode, label) in modes)
              ChoiceChip(
                label: Text(label),
                selected: widget.themeMode == mode,
                onSelected: (_) => widget.onThemeModeChanged(mode),
              ),
          ],
        ),
      ],
    );
  }
}
