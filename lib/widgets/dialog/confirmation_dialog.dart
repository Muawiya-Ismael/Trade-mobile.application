import 'package:flutter/material.dart';

class ConfirmationDialog extends StatelessWidget {
  final VoidCallback onConfirmed;
  final String title;
  final String content;
  final String actionButtonName;
  final String massageAfterAction;

  const ConfirmationDialog({
    super.key,
    required this.onConfirmed,
    required this.actionButtonName,
    required this.title,
    required this.content,
    required this.massageAfterAction,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onConfirmed();
          },
          child: Text(actionButtonName),
        ),
      ],
    );
  }
}