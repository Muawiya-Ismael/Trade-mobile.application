import 'package:flutter/material.dart';

class SupportUtils {
  SupportUtils._();

  static Color getStatusColor(String status, ColorScheme colorScheme) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'in_progress':
        return Colors.blue;
      case 'resolved':
        return Colors.green;
      case 'closed':
        return Colors.grey;
      default:
        return colorScheme.onSurface;
    }
  }

  static IconData getPriorityIcon(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return Icons.priority_high;
      case 'medium':
        return Icons.remove;
      case 'low':
        return Icons.keyboard_arrow_down;
      default:
        return Icons.remove;
    }
  }

  static Color getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  static String formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} at ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  static String getStatusDescription(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Waiting for review';
      case 'in_progress':
        return 'Being worked on';
      case 'resolved':
        return 'Issue resolved';
      case 'closed':
        return 'Request closed';
      default:
        return 'Unknown status';
    }
  }

  static String getPriorityDescription(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return 'Urgent - needs immediate attention';
      case 'medium':
        return 'Normal priority';
      case 'low':
        return 'Low priority - general inquiry';
      default:
        return 'Unknown priority';
    }
  }

  static String getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
    } else {
      return 'Just now';
    }
  }

  static bool isValidStatus(String status) {
    const validStatuses = ['pending', 'in_progress', 'resolved', 'closed'];
    return validStatuses.contains(status.toLowerCase());
  }

  static bool isValidPriority(String priority) {
    const validPriorities = ['low', 'medium', 'high'];
    return validPriorities.contains(priority.toLowerCase());
  }
}