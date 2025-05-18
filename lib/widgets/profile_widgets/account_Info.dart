import 'package:flutter/material.dart';


class AccountInfoCard extends StatelessWidget {
  final String name;
  final String email;
  final Function(BuildContext, String) onEdit;

  const AccountInfoCard({
    Key? key,
    required this.name,
    required this.email,
    required this.onEdit,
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
            title: Text('Name', style: theme.textTheme.titleSmall),
            subtitle: Text(name, style: theme.textTheme.bodyMedium),
            trailing: IconButton(
              icon: Icon(Icons.edit, color: theme.colorScheme.primary),
              onPressed: () => onEdit(context, 'Name'),
            ),
          ),
          Divider(height: 0, color: theme.colorScheme.outline.withOpacity(0.2)),
          ListTile(
            title: Text('Email', style: theme.textTheme.titleSmall),
            subtitle: Text(email, style: theme.textTheme.bodyMedium),
            trailing: Icon(
              Icons.lock_outline,
              color: theme.colorScheme.onSurface.withOpacity(0.4),
            ),
          ),
          Divider(height: 0, color: theme.colorScheme.outline.withOpacity(0.2)),
          ListTile(
            title: Text('Password', style: theme.textTheme.titleSmall),
            subtitle: Text('●●●●●●●●', style: theme.textTheme.bodyMedium),
            trailing: IconButton(
              icon: Icon(
                Icons.arrow_forward_ios,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              onPressed: () => onEdit(context, 'Password'),
            ),
          ),
        ],
      ),
    );
  }
}
