import 'dart:collection';

import 'package:flutter/material.dart';

enum WorkoutType {
  strength('Strength', Icons.fitness_center),
  cardio('Cardio', Icons.directions_run),
  yoga('Yoga', Icons.self_improvement),
  boxing('Boxing', Icons.sports_mma),
  swimming('Swimming', Icons.pool);

  const WorkoutType(this.label, this.icon);

  final String label;
  final IconData icon;

  Color color(ColorScheme scheme) => switch (this) {
    WorkoutType.strength => scheme.primary,
    WorkoutType.cardio => scheme.error,
    WorkoutType.yoga => scheme.tertiary,
    WorkoutType.boxing => scheme.secondary,
    WorkoutType.swimming => scheme.onSurfaceVariant,
  };
}

class Workout {
  const Workout({
    required this.id,
    required this.title,
    required this.type,
    required this.startsAt,
    required this.venue,
    required this.maxParticipants,
    List<String> participants = const [],
    this.online = false,
    this.notes,
    this.favourite = false,
  }) : _participants = participants;

  Workout.empty()
    : this(
        id: '',
        title: '',
        type: WorkoutType.strength,
        startsAt: DateTime.now(),
        venue: '',
        maxParticipants: 10,
      );

  static const length = Duration(minutes: 90);

  final String id;
  final String title;
  final WorkoutType type;
  final DateTime startsAt;

  final String venue;

  final int maxParticipants;
  final List<String> _participants;

  final bool online;
  final String? notes;
  final bool favourite;

  List<String> get participants => UnmodifiableListView(_participants);

  int get count => _participants.length;
  int get freePlaces => maxParticipants - count;
  bool get isFull => count >= maxParticipants;
  DateTime get endsAt => startsAt.add(length);
  bool get isPast => DateTime.now().isAfter(endsAt);
  bool contains(String name) => _participants.contains(name);

  ({int taken, int free}) get places => (taken: count, free: freePlaces);

  Workout withParticipant(String name) =>
      copyWith(participants: [..._participants, name]);

  Workout withoutParticipant(String name) =>
      copyWith(participants: _participants.where((p) => p != name).toList());

  Workout copyWith({
    String? id,
    String? title,
    WorkoutType? type,
    DateTime? startsAt,
    String? venue,
    int? maxParticipants,
    List<String>? participants,
    bool? online,
    String? notes,
    bool clearNotes = false,
    bool? favourite,
  }) {
    return Workout(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      startsAt: startsAt ?? this.startsAt,
      venue: venue ?? this.venue,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      participants: participants ?? _participants,
      online: online ?? this.online,
      notes: clearNotes ? null : (notes ?? this.notes),
      favourite: favourite ?? this.favourite,
    );
  }
}

sealed class Countdown {
  const Countdown();

  factory Countdown.of(Workout workout, DateTime now) {
    if (now.isBefore(workout.startsAt)) {
      return Upcoming(workout.startsAt.difference(now));
    }
    final elapsed = now.difference(workout.startsAt);
    if (elapsed < Workout.length) return Started(elapsed);
    return const Ended();
  }
}

final class Upcoming extends Countdown {
  const Upcoming(this.left);
  final Duration left;
}

final class Started extends Countdown {
  const Started(this.elapsed);
  final Duration elapsed;
}

final class Ended extends Countdown {
  const Ended();
}
