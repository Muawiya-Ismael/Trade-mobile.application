import 'package:flutter/material.dart';
import 'package:trade_app/widgets/contact_us/support_utils.dart';
import '../../models/support_model.dart';


class SupportRequestCard extends StatelessWidget {
  final SupportRequest request;
  final VoidCallback onTap;

  const SupportRequestCard({
    super.key,
    required this.request,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 2,
      color: theme.colorScheme.surface,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CardHeader(request: request),
              const SizedBox(height: 8),
              _CardMessage(message: request.message),
              const SizedBox(height: 12),
              _CardFooter(request: request),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardHeader extends StatelessWidget {
  final SupportRequest request;

  const _CardHeader({required this.request});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            request.subject,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        _StatusChip(status: request.status),
      ],
    );
  }
}

class _CardMessage extends StatelessWidget {
  final String message;

  const _CardMessage({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      message,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurface.withOpacity(0.7),
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _CardFooter extends StatelessWidget {
  final SupportRequest request;

  const _CardFooter({required this.request});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          Icons.schedule,
          size: 16,
          color: theme.colorScheme.onSurface.withOpacity(0.5),
        ),
        const SizedBox(width: 4),
        Text(
          SupportUtils.formatDateTime(request.createdAt),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.5),
          ),
        ),
        const Spacer(),
        _PriorityIndicator(priority: request.priority),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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

  const _PriorityIndicator({required this.priority});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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