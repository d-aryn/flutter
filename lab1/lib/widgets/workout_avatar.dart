import 'package:flutter/material.dart';

import '../models/workout.dart';

class WorkoutAvatar extends StatelessWidget {
  const WorkoutAvatar({super.key, required this.workout});

  final Workout workout;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (:taken, :free) = workout.places;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: scheme.surfaceContainerHighest,
            child: Icon(workout.type.icon, color: workout.type.color(scheme)),
          ),
          if (workout.isFull)
            const Positioned(bottom: -8, child: _Badge('FULL'))
          else if (free <= 5)
            Positioned(bottom: -8, child: _Badge('$free left')),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.error,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        child: Text(
          text,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onError,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
