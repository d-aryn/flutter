import 'package:flutter/material.dart';

/// State 1 of 4: the first load, nothing to show yet.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}
