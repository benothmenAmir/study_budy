import 'package:flutter/material.dart';

import 'package:study_budy_exam/features/study_tools/domain/usecases/ensure_long_enough.dart';

/// Idle state of a tab: a Generate button, disabled for short notes (AC2).
class GeneratePrompt extends StatelessWidget {
  const GeneratePrompt({
    super.key,
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onGenerate,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(220, 52)),
              onPressed: enabled ? onGenerate : null,
              icon: const Icon(Icons.auto_awesome),
              label: Text(label),
            ),
            if (!enabled) ...[
              const SizedBox(height: 12),
              Text(
                shortNoteMessage,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AiLoadingView extends StatelessWidget {
  const AiLoadingView({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(message),
        ],
      ),
    );
  }
}

/// AC11: clear error with a Retry button.
class AiErrorView extends StatelessWidget {
  const AiErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(140, 48)),
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
