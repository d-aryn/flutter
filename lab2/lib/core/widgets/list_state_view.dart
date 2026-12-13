import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import 'empty_view.dart';
import 'error_view.dart';
import 'loading_view.dart';

/// The four states of every list, decided in one place:
/// loading (nothing yet) · error with Retry · empty · data.
/// While reloading over existing data the data stays on screen.
class ListStateView extends StatelessWidget {
  const ListStateView({
    super.key,
    required this.loading,
    required this.error,
    required this.isEmpty,
    required this.onRetry,
    required this.empty,
    required this.data,
  });

  final bool loading;
  final ApiException? error;
  final bool isEmpty;
  final VoidCallback onRetry;
  final EmptyView empty;
  final WidgetBuilder data;

  @override
  Widget build(BuildContext context) {
    final e = error;
    if (loading && isEmpty) return const LoadingView();
    if (e != null && isEmpty) return ErrorView(error: e, onRetry: onRetry);
    if (isEmpty) return empty;
    return data(context);
  }
}
