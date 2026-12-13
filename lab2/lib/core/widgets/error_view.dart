import 'package:flutter/material.dart';

import '../api/api_exception.dart';

/// State 2 of 4: an [ApiException] in words, with Retry.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  /// Exhaustive on purpose: no `default`. A new ApiException subclass is a
  /// compile error here until it has its own sentence.
  static ({IconData icon, String text}) describe(ApiException e) => switch (e) {
    NoConnectionException() => (
      icon: Icons.wifi_off,
      text: 'No connection or the server is too slow. Try again.',
    ),
    UnauthorizedException() => (
      icon: Icons.lock_outline,
      text: 'Your session has expired. Sign out and in again.',
    ),
    NotFoundException() => (
      icon: Icons.search_off,
      text: 'It is not there any more.',
    ),
    BadRequestException(:final status, :final message) => (
      icon: Icons.report_outlined,
      text: message ?? 'The server refused the request ($status).',
    ),
    ServerException(:final status) => (
      icon: Icons.cloud_off,
      text: 'The server is having trouble ($status). Try again later.',
    ),
    BadResponseException() => (
      icon: Icons.bug_report_outlined,
      text: 'The server sent something we could not read.',
    ),
  };

  @override
  Widget build(BuildContext context) {
    final d = describe(error);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(d.icon, size: 48),
            const SizedBox(height: 12),
            Text(d.text, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
