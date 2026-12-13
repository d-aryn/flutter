import 'package:flutter/material.dart';

import '../models/workout.dart';
import '../widgets/empty_state.dart';
import '../widgets/workout_collection.dart';

int compareWorkouts(Workout a, Workout b) {
  if (a.isPast != b.isPast) return a.isPast ? 1 : -1;
  return a.startsAt.compareTo(b.startsAt);
}

class ListTab extends StatefulWidget {
  const ListTab({
    super.key,
    required this.workouts,
    required this.onOpen,
    required this.onToggleFavourite,
  });

  final List<Workout> workouts;
  final ValueChanged<Workout> onOpen;
  final ValueChanged<Workout> onToggleFavourite;

  @override
  State<ListTab> createState() => _ListTabState();
}

class _ListTabState extends State<ListTab> {
  final _search = TextEditingController();
  WorkoutType? _type;
  bool _showPast = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearSearch() => setState(() => _search.clear());

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final visible =
        widget.workouts
            .where((w) => _showPast || !w.isPast)
            .where((w) => _type == null || w.type == _type)
            .where((w) => w.title.toLowerCase().contains(query))
            .toList()
          ..sort(compareWorkouts);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search workouts',
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      icon: const Icon(Icons.clear),
                      onPressed: _clearSearch,
                    ),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: _type == null,
                onSelected: (_) => setState(() => _type = null),
              ),
              for (final type in WorkoutType.values)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: ChoiceChip(
                    avatar: Icon(type.icon),
                    label: Text(type.label),
                    selected: _type == type,
                    onSelected: (_) => setState(() => _type = type),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              FilterChip(
                label: const Text('Show past'),
                selected: _showPast,
                onSelected: (value) => setState(() => _showPast = value),
              ),
              const Spacer(),
              Text('${visible.length} shown'),
            ],
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? EmptyState(
                  icon: Icons.search_off,
                  message: 'No workouts match',
                  actionLabel: query.isEmpty ? null : 'Clear search',
                  onAction: _clearSearch,
                )
              : WorkoutCollection(
                  workouts: visible,
                  onOpen: widget.onOpen,
                  onToggleFavourite: widget.onToggleFavourite,
                ),
        ),
      ],
    );
  }
}
