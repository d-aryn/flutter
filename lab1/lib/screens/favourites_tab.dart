import 'package:flutter/material.dart';

import '../models/workout.dart';
import '../widgets/empty_state.dart';
import '../widgets/workout_collection.dart';
import 'list_tab.dart';

class FavouritesTab extends StatelessWidget {
  const FavouritesTab({
    super.key,
    required this.workouts,
    required this.onOpen,
    required this.onToggleFavourite,
    required this.onBrowse,
  });

  final List<Workout> workouts;
  final ValueChanged<Workout> onOpen;
  final ValueChanged<Workout> onToggleFavourite;

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    if (!workouts.any((w) => w.favourite)) {
      return EmptyState(
        icon: Icons.favorite_border,
        message:
            'No favourites yet.\nTap the heart on a workout to keep it here.',
        actionLabel: 'Browse workouts',
        onAction: onBrowse,
      );
    }
    final favourites = workouts.where((w) => w.favourite).toList()
      ..sort(compareWorkouts);
    return WorkoutCollection(
      workouts: favourites,
      onOpen: onOpen,
      onToggleFavourite: onToggleFavourite,
    );
  }
}
