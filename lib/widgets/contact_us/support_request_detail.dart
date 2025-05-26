import 'package:flutter/material.dart';
import 'package:trade_app/widgets/contact_us/support_utils.dart';
import '../../models/support_model.dart';


class SupportRequestDetailDialog extends StatelessWidget {
  final SupportRequest request;

  const SupportRequestDetailDialog({
    super.key,
    required this.request,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(
        request.subject,
        style: theme.textTheme.titleMedium,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _DetailHeader(request: request),
            const SizedBox(height: 16),
            _DetailTimestamp(createdAt: request.createdAt),
            const SizedBox(height: 12),
            _DetailMessage(message: request.message),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(
            foregroundColor: theme.colorScheme.primary,
          ),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

class _DetailHeader extends StatelessWidget {
  final SupportRequest request;

  const _DetailHeader({required this.request});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        _StatusChip(
          status: request.status,
          theme: theme,
        ),
        const SizedBox(width: 8),
        _PriorityIndicator(
          priority: request.priority,
          theme: theme,
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  final ThemeData theme;

  const _StatusChip({
    required this.status,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = SupportUtils.getStatusColor(status, theme.colorScheme);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: statusColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _PriorityIndicator extends StatelessWidget {
  final String priority;
  final ThemeData theme;

  const _PriorityIndicator({
    required this.priority,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final priorityColor = SupportUtils.getPriorityColor(priority);
    final priorityIcon = SupportUtils.getPriorityIcon(priority);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          priorityIcon,
          color: priorityColor,
          size: 16,
        ),
        const SizedBox(width: 4),
        Text(
          priority.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            color: priorityColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _DetailTimestamp extends StatelessWidget {
  final DateTime createdAt;

  const _DetailTimestamp({required this.createdAt});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      'Created: ${SupportUtils.formatDateTime(createdAt)}',
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurface.withOpacity(0.6),
      ),
    );
  }
}

class _DetailMessage extends StatelessWidget {
  final String message;

  const _DetailMessage({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Message:',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: theme.colorScheme.outline.withOpacity(0.2),
            ),
          ),
          child: Text(
            message,
            style: theme.textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}