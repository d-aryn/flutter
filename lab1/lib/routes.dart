import 'package:flutter/material.dart';

import 'models/profile.dart';
import 'models/workout.dart';
import 'screens/detail_screen.dart';
import 'screens/form_screen.dart';

class Routes {
  static const home = '/';
  static const detail = '/detail';
  static const form = '/form';
}

class DetailArgs {
  const DetailArgs({
    required this.workout,
    required this.profile,
    required this.onChanged,
    required this.onDelete,
    required this.onGoToProfile,
  });

  final Workout workout;
  final Profile profile;
  final ValueChanged<Workout> onChanged;
  final ValueChanged<String> onDelete;
  final VoidCallback onGoToProfile;
}

class FormArgs {
  const FormArgs({this.initial});

  final Workout? initial;
}

Route<dynamic>? onGenerateRoute(RouteSettings settings) {
  return switch ((settings.name, settings.arguments)) {
    (Routes.detail, DetailArgs args) => MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => DetailScreen(args: args),
    ),
    (Routes.form, FormArgs args) => MaterialPageRoute<Workout>(
      settings: settings,
      builder: (_) => FormScreen(initial: args.initial),
    ),
    _ => null,
  };
}

Route<dynamic> onUnknownRoute(RouteSettings settings) {
  return MaterialPageRoute<void>(
    settings: settings,
    builder: (_) => Scaffold(
      appBar: AppBar(title: const Text('Not found')),
      body: const Center(child: Text('Not found')),
    ),
  );
}
