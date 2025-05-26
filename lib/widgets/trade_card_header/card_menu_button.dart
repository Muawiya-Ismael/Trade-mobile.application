import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../dialog/confirmation_dialog.dart';

class CardMenuButton extends StatelessWidget {
  final VoidCallback onDelete;

  const CardMenuButton({
    super.key,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      onSelected: (value) {
        if (value == 'delete') {
          showDialog(
            context: context,
            builder: (context) => ConfirmationDialog(
              onConfirmed: () async{
                onDelete();
                Navigator.of(context).pop();
              },
              actionButtonName: 'Delete',
              title: 'Confirm Deletion',
              content: 'Are you sure you want to delete this trade?',
            ),
          );
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'delete',
          child: Text('Delete'),
        ),
      ],
    );
  }
}