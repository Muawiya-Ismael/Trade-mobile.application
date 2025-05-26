import 'package:flutter/material.dart';

class HelpCard extends StatelessWidget {
  final Function(BuildContext) onCloseAccount;

  const HelpCard({
    Key? key,
    required this.onCloseAccount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 2,
      color: theme.colorScheme.surface,
      child: Column(
        children: [
          ListTile(
            title: Text('FAQ', style: theme.textTheme.titleSmall),
            trailing: Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: theme.colorScheme.primary,
            ),
            onTap: () {
              Navigator.pushNamed(context, '/faq');
            },
          ),
          Divider(height: 0, color: theme.colorScheme.outline.withOpacity(0.2)),
          ListTile(
            title: Text('Contact Support', style: theme.textTheme.titleSmall),
            trailing: Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: theme.colorScheme.primary,
            ),
            onTap: () {
              Navigator.pushNamed(context, '/support');
            },
          ),
          Divider(height: 0, color: theme.colorScheme.outline.withOpacity(0.2)),
          ListTile(
            title: Text('My Support Requests', style: theme.textTheme.titleSmall),
            trailing: Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: theme.colorScheme.primary,
            ),
            onTap: () {
              Navigator.pushNamed(context, '/my-support-requests');
            },
          ),
          Divider(height: 0, color: theme.colorScheme.outline.withOpacity(0.2)),
          ListTile(
            title: Text('Close Account', style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.error,
            )),
            trailing: Icon(
              Icons.warning_amber_rounded,
              size: 18,
              color: theme.colorScheme.error,
            ),
            onTap: () => onCloseAccount(context),
          ),
        ],
      ),
    );
  }
}