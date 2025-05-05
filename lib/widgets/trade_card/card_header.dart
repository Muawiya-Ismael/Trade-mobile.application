
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../dialog/confirmation_dialog.dart';

class CardHeader extends StatelessWidget {
  final bool showMenu;
  final String name;
  final String profileImage;
  final String date;

  const CardHeader({super.key, this.showMenu = false, required this.name, required this.profileImage, required this.date});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          children: [
            profileImage.isNotEmpty
                ? ClipOval(
              child: Image.asset(
                profileImage,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.surfaceBright,
                    ),
                    child: Icon(Icons.person, size: 24),
                  );
                },
              ),
            )
                : Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.surfaceBright,
              ),
              child: Icon(Icons.person, size: 24),
            ),
            const SizedBox(width: 12),
            Text(
              name,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(date, style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.secondary,
            ),),
            if (showMenu) ...[
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) {
                  if (value == 'delete') {
                    showDialog(
                      context: context,
                      builder: (context) =>
                          ConfirmationDialog(
                            onConfirmed: () {
                              // TODO: Your delete logic
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Trade deleted')),
                              );
                            },
                            actionButtonName: 'Delete',
                            title: 'Confirm Deletion',
                            content: 'Are you sure you want to delete this trade?',
                            massageAfterAction: 'Trade deleted',
                          ),
                    );
                  }
                },
                itemBuilder: (context) =>
                [
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete'),
                  ),
                ],
              ),
            ]
          ],
        ),
      ],
    );
  }
}
