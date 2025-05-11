import 'package:flutter/material.dart';
import 'package:flutter/services.dart';


class ProfileManagementPage extends StatelessWidget {
  const ProfileManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: Text('My Account', style: theme.textTheme.titleLarge),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _ProfileHeader(),
          const SizedBox(height: 24),
          _SectionTitle('Account Information', theme),
          _AccountInfoCard(onEdit: _showEditDialog),
          const SizedBox(height: 24),
          _SectionTitle('Payment Methods', theme),
          _PaymentCard(onEdit: _showCardEditDialog),
          const SizedBox(height: 24),
          _SectionTitle('Help & Support', theme),
          _HelpCard(onCloseAccount: _startCloseAccountFlow),
          const SizedBox(height: 24),
          const _ActionButtons(),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, String field) {
    final controller = TextEditingController();
    final isPassword = field == 'Password';
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Edit $field', style: theme.textTheme.titleMedium),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        content: TextField(
          controller: controller,
          obscureText: isPassword,
          decoration: InputDecoration(
            hintText: 'Enter new $field',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: theme.colorScheme.surface,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.primary,
            ),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showCardEditDialog(BuildContext context) {
    final cardCtrl = TextEditingController();
    final expiryCtrl = TextEditingController();
    final cvvCtrl = TextEditingController();
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Edit Payment Method', style: theme.textTheme.titleMedium),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: cardCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(16),
              ],
              decoration: InputDecoration(
                labelText: 'Card Number',
                border: const OutlineInputBorder(),
                labelStyle: theme.textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: expiryCtrl,
                    decoration: InputDecoration(
                      labelText: 'Expiry',
                      hintText: 'MM/YY',
                      border: const OutlineInputBorder(),
                      labelStyle: theme.textTheme.bodyMedium,
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: cvvCtrl,
                    decoration: InputDecoration(
                      labelText: 'CVV',
                      hintText: '123',
                      border: const OutlineInputBorder(),
                      labelStyle: theme.textTheme.bodyMedium,
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [LengthLimitingTextInputFormatter(3)],
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.primary,
            ),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _startCloseAccountFlow(BuildContext context) {
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Close Account?', style: theme.textTheme.titleMedium),
        content: Text(
          'This action cannot be undone. All your data will be permanently removed.',
          style: theme.textTheme.bodyMedium,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.primary,
            ),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _confirmCloseAccount(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  void _confirmCloseAccount(BuildContext context) {
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Final Confirmation', style: theme.textTheme.titleMedium),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Please type "CLOSE" to confirm account closure.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            TextField(
              onChanged: (val) {
                if (val.toUpperCase() == 'CLOSE') {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Account closure in progress...'),
                      backgroundColor: theme.colorScheme.error,
                    ),
                  );
                }
              },
              decoration: InputDecoration(
                hintText: 'Type CLOSE here',
                border: const OutlineInputBorder(),
                hintStyle: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.primary,
            ),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        const CircleAvatar(
          radius: 45,
          backgroundImage: AssetImage('assets/profile.jpg'),
        ),
        const SizedBox(height: 12),
        Text(
          'NASSAR HAJ',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'nassar@email.com',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onBackground.withOpacity(0.6),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final ThemeData theme;

  const _SectionTitle(this.title, this.theme);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class _AccountInfoCard extends StatelessWidget {
  final Function(BuildContext, String) onEdit;
  const _AccountInfoCard({required this.onEdit});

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
            subtitle: Text('Nassar', style: theme.textTheme.bodyMedium),
            trailing: IconButton(
              icon: Icon(Icons.edit, color: theme.colorScheme.primary),
              onPressed: () => onEdit(context, 'Name'),
            ),
          ),
          Divider(height: 0, color: theme.colorScheme.outline.withOpacity(0.2)),
          ListTile(
            title: Text('Email', style: theme.textTheme.titleSmall),
            subtitle: Text('nassar@email.com', style: theme.textTheme.bodyMedium),
            trailing: Icon(
              Icons.lock_outline,
              color: theme.colorScheme.onSurface.withOpacity(0.4),
            ),
          ),
          Divider(height: 0, color: theme.colorScheme.outline.withOpacity(0.2)),
          ListTile(
            title: Text('Password', style: theme.textTheme.titleSmall),
            subtitle: Text('••••••••', style: theme.textTheme.bodyMedium),
            trailing: IconButton(
              icon: Icon(Icons.edit, color: theme.colorScheme.primary),
              onPressed: () => onEdit(context, 'Password'),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  final Function(BuildContext) onEdit;
  const _PaymentCard({required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    const virtualBalance = '\$1,000 ';

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 2,
      color: theme.colorScheme.surface,
      child: Column(
        children: [
          ListTile(
            title: Text('Visa **** 1234', style: theme.textTheme.titleSmall),
            subtitle: Text('Expires 12/24', style: theme.textTheme.bodyMedium),
            trailing: IconButton(
              icon: Icon(Icons.edit, color: theme.colorScheme.primary),
              onPressed: () => onEdit(context),
            ),
          ),
          const Divider(height: 0),
          ListTile(
            title: Text(' Account Balance', style: theme.textTheme.titleSmall),
            subtitle: Text(virtualBalance, style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            )),
          ),
        ],
      ),
    );
  }
}

class _HelpCard extends StatelessWidget {
  final Function(BuildContext) onCloseAccount;
  const _HelpCard({required this.onCloseAccount});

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
          ),
          Divider(height: 0, color: theme.colorScheme.outline.withOpacity(0.2)),
          ListTile(
            title: Text('Contact Support', style: theme.textTheme.titleSmall),
            trailing: Icon(
              Icons.arrow_forward_ios,
              size: 18,
              color: theme.colorScheme.primary,
            ),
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

class _ActionButtons extends StatelessWidget {
  const _ActionButtons();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton(
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Logged out'),
              backgroundColor: theme.colorScheme.secondary,
            ),
          ),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text('Logout'),
        ),
      ],
    );
  }
}
