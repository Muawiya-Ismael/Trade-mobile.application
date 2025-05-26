import 'package:flutter/material.dart';

class SupportLoadingState extends StatelessWidget {
  const SupportLoadingState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }
}

// lib/widgets/support_error_state.dart
class SupportErrorState extends StatelessWidget {
  final String? errorMessage;

  const SupportErrorState({
    super.key,
    this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: theme.colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Error loading support requests',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            errorMessage ?? 'Please try again later',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// lib/widgets/support_empty_state.dart
class SupportEmptyState extends StatelessWidget {
  final VoidCallback onCreateRequest;

  const SupportEmptyState({
    super.key,
    required this.onCreateRequest,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _EmptyStateIcon(theme: theme),
            const SizedBox(height: 16),
            _EmptyStateTitle(theme: theme),
            const SizedBox(height: 8),
            _EmptyStateDescription(theme: theme),
            const SizedBox(height: 24),
            _CreateRequestButton(
              onPressed: onCreateRequest,
              theme: theme,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyStateIcon extends StatelessWidget {
  final ThemeData theme;

  const _EmptyStateIcon({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.support_agent_outlined,
      size: 64,
      color: theme.colorScheme.onSurface.withOpacity(0.4),
    );
  }
}

class _EmptyStateTitle extends StatelessWidget {
  final ThemeData theme;

  const _EmptyStateTitle({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Text(
      'No Support Requests',
      style: theme.textTheme.titleMedium,
    );
  }
}

class _EmptyStateDescription extends StatelessWidget {
  final ThemeData theme;

  const _EmptyStateDescription({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Text(
      'You haven\'t submitted any support requests yet.',
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurface.withOpacity(0.6),
      ),
      textAlign: TextAlign.center,
    );
  }
}

class _CreateRequestButton extends StatelessWidget {
  final VoidCallback onPressed;
  final ThemeData theme;

  const _CreateRequestButton({
    required this.onPressed,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add),
      label: const Text('Create Support Request'),
      style: ElevatedButton.styleFrom(
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 12,
        ),
      ),
    );
  }
}