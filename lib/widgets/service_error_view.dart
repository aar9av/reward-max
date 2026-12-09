import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/reward_max_models.dart';

/// Calm, minimalist dark error card for network/server failures so raw
/// HTTP/Dio developer messages are never shown to end users.
class ServiceErrorView extends StatelessWidget {
  final Object error;
  final VoidCallback? onRetry;
  final String? titleOverride;

  const ServiceErrorView({
    super.key,
    required this.error,
    this.onRetry,
    this.titleOverride,
  });

  @override
  Widget build(BuildContext context) {
    final apiError = error is ApiException ? error as ApiException : null;
    final kind = apiError?.kind ?? ApiErrorKind.serverUnavailable;

    final IconData icon;
    final Color tint;
    final String title;
    final String subtitle;

    switch (kind) {
      case ApiErrorKind.serverUnavailable:
        icon = Icons.cloud_off_rounded;
        tint = AppTheme.accentAmber;
        title = titleOverride ?? 'Unable to connect to server';
        subtitle = apiError?.message ??
            'The Reward Max service appears to be offline. Please try again in a moment.';
      case ApiErrorKind.unauthorized:
        icon = Icons.lock_outline_rounded;
        tint = AppTheme.accentIndigo;
        title = titleOverride ?? 'Session expired';
        subtitle = apiError?.message ?? 'Please sign out and sign back in.';
      case ApiErrorKind.rateLimited:
        icon = Icons.hourglass_top_rounded;
        tint = AppTheme.accentAmber;
        title = titleOverride ?? 'Slow down a moment';
        subtitle = apiError?.message ??
            'Too many requests. Please wait a minute before trying again.';
      case ApiErrorKind.conflict:
      case ApiErrorKind.badRequest:
      case ApiErrorKind.unknown:
        icon = Icons.error_outline_rounded;
        tint = AppTheme.textSecondary;
        title = titleOverride ?? 'Something went wrong';
        subtitle = apiError?.message ??
            'We could not load this right now. Please try again.';
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: tint.withOpacity(0.14),
                    shape: BoxShape.circle,
                    border: Border.all(color: tint.withOpacity(0.35)),
                  ),
                  child: Icon(icon, size: 28, color: tint),
                ),
                const SizedBox(height: 18),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    color: AppTheme.textSecondary,
                  ),
                ),
                if (onRetry != null) ...[
                  const SizedBox(height: 22),
                  OutlinedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded, size: 17),
                    label: const Text('Try Again'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
