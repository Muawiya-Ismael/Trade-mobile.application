import 'package:flutter/material.dart';

class ConfirmationDialog extends StatelessWidget {
  final VoidCallback onConfirmed;
  final String title;
  final String content;
  final String actionButtonName;
  final String cancelButtonName;

  const ConfirmationDialog({
    super.key,
    required this.onConfirmed,
    required this.actionButtonName,
    required this.title,
    required this.content,
    this.cancelButtonName = 'Cancel',
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(content),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(cancelButtonName),
        ),
        TextButton(
          onPressed: () {
            onConfirmed();
          },
          child: Text(actionButtonName),
        ),
      ],
    );
  }
}