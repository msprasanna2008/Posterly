import 'package:material_ui/material_ui.dart';

import '../themes/app_spacing.dart';

/// Shown at the top of the shell when local persistence fails.
class StorageErrorBanner extends StatelessWidget {
  const StorageErrorBanner({
    super.key,
    required this.message,
    required this.onRetry,
    required this.onDismiss,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      key: const Key('storage-error-banner'),
      color: scheme.errorContainer,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.sm,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.sd_card_alert_outlined,
                  color: scheme.onErrorContainer,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    message,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onErrorContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              TextButton(
                key: const Key('storage-retry-button'),
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  foregroundColor: scheme.onErrorContainer,
                ),
                child: const Text('Retry'),
              ),
              IconButton(
                key: const Key('storage-dismiss-button'),
                tooltip: 'Dismiss storage warning',
                onPressed: onDismiss,
                icon: Icon(Icons.close_rounded, color: scheme.onErrorContainer),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
