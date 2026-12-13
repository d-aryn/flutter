import 'package:flutter/material.dart';

import '../models/workout.dart';
import 'workout_card.dart';

class WorkoutCollection extends StatelessWidget {
  const WorkoutCollection({
    super.key,
    required this.workouts,
    required this.onOpen,
    required this.onToggleFavourite,
  });

  static const gridBreakpoint = 600.0;

  final List<Workout> workouts;
  final ValueChanged<Workout> onOpen;
  final ValueChanged<Workout> onToggleFavourite;

  Widget _card(BuildContext context, int index) {
    final workout = workouts[index];
    return WorkoutCard(
      key: ValueKey(workout.id),
      workout: workout,
      onTap: () => onOpen(workout),
      onToggleFavourite: () => onToggleFavourite(workout),
    );
  }

  @override
  Widget build(BuildContext context) {
    const padding = EdgeInsets.fromLTRB(16, 8, 16, 88);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= gridBreakpoint) {
          return GridView.builder(
            padding: padding,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 360,
              mainAxisExtent: 132,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: workouts.length,
            itemBuilder: _card,
          );
        }
        return ListView.separated(
          padding: padding,
          itemCount: workouts.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: _card,
        );
      },
    );
  }
}
