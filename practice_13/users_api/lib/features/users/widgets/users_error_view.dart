import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import 'generic_error_view.dart';
import 'message_view.dart';
import 'offline_view.dart';
import 'server_error_view.dart';

/// One view per kind of failure. Exhaustive: ApiException is sealed, so a
/// new subclass is a compile error here, not a blank screen.
class UsersErrorView extends StatelessWidget {
  const UsersErrorView(this.error, {required this.onRetry, super.key});

  final ApiException error;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (error) {
      NoConnectionException() => OfflineView(onRetry: onRetry),
      NotFoundException() || UnauthorizedException() => MessageView(
        icon: Icons.block,
        text: 'This list is not available.',
        onRetry: onRetry,
      ),
      ServerException(:final status) => ServerErrorView(
        status,
        onRetry: onRetry,
      ),
      BadResponseException() => const GenericErrorView(),
    };
  }
}
