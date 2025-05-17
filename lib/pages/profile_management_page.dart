import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/auth.dart';
import '../controllers/profile_data_controller.dart';
import '../models/user.dart';

Future<void> _handleLogout(BuildContext context) async {
  final authController = AuthController();
  await authController.signOut();

  Navigator.pushReplacementNamed(context, '/login');
}

class ProfileManagementPage extends StatefulWidget {
  const ProfileManagementPage({super.key});

  @override
  State<ProfileManagementPage> createState() => _ProfileManagementPageState();
}

class _ProfileManagementPageState extends State<ProfileManagementPage> {
  final ProfileDataController _profileController = ProfileDataController();
  UserModel? _userProfile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final profile = await _profileController.getUserProfile();
      setState(() {
        _userProfile = profile;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to load profile. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: theme.colorScheme.background,
        appBar: AppBar(
          title: Text('My Account', style: theme.textTheme.titleLarge),
          centerTitle: true,
          elevation: 0,
          backgroundColor: theme.colorScheme.surface,
          foregroundColor: theme.colorScheme.onSurface,
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_userProfile == null) {
      return Scaffold(
        backgroundColor: theme.colorScheme.background,
        appBar: AppBar(
          title: Text('My Account', style: theme.textTheme.titleLarge),
          centerTitle: true,
          elevation: 0,
          backgroundColor: theme.colorScheme.surface,
          foregroundColor: theme.colorScheme.onSurface,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Failed to load profile',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadUserProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: Text('My Account', style: theme.textTheme.titleLarge),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
      ),
      body: RefreshIndicator(
        onRefresh: _loadUserProfile,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _ProfileHeader(name: _userProfile!.name, email: _userProfile!.email),
            const SizedBox(height: 24),
            _SectionTitle('Account Information', theme),
            _AccountInfoCard(
              name: _userProfile!.name,
              email: _userProfile!.email,
              onEdit: _showEditDialog,
            ),
            const SizedBox(height: 24),
            _SectionTitle('Payment Methods', theme),
            _PaymentCard(
              cardNumber: _userProfile!.cardNumber,
              cardExpiry: _userProfile!.cardExpiry,
              balance: _userProfile!.balance,
              onEdit: _showCardEditDialog,
            ),
            const SizedBox(height: 24),
            _SectionTitle('Help & Support', theme),
            _HelpCard(onCloseAccount: _startCloseAccountFlow),
            const SizedBox(height: 24),
            _ActionButtons(),
          ],
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, String field) async {
    final controller = TextEditingController(
      text: field == 'Name' ? _userProfile?.name : '',
    );
    final theme = Theme.of(context);

    if (field == 'Password') {

      Navigator.pushNamed(context, '/reset-password');
      return;
    }

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Edit $field', style: theme.textTheme.titleMedium),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        content: TextField(
          controller: controller,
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
            onPressed: () async {
              if (field == 'Name' && controller.text.isNotEmpty) {
                final result = await _profileController.updateUserName(controller.text);
                if (result) {
                  _loadUserProfile();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Name updated successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Failed to update name'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
              Navigator.pop(context);
            },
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

  void _showCardEditDialog(BuildContext context) async {
    final cardCtrl = TextEditingController();
    final expiryCtrl = TextEditingController(text: _userProfile?.cardExpiry);
    final cvvCtrl = TextEditingController();
    final theme = Theme.of(context);

    await showDialog(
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
                    keyboardType: TextInputType.datetime,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9/]')),
                      LengthLimitingTextInputFormatter(5),
                      _CardExpiryInputFormatter(),
                    ],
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
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(3),
                    ],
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
            onPressed: () async {
              if (cardCtrl.text.length >= 13 &&
                  expiryCtrl.text.isNotEmpty &&
                  cvvCtrl.text.length == 3) {
                final result = await _profileController.updatePaymentMethod(
                  cardNumber: cardCtrl.text,
                  cardExpiry: expiryCtrl.text,
                  cvv: cvvCtrl.text,
                );

                if (result) {
                  _loadUserProfile();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Payment method updated successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Failed to update payment method'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter valid card details'),
                    backgroundColor: Colors.orange,
                  ),
                );
              }
              Navigator.pop(context);
            },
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
    final controller = TextEditingController();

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
              controller: controller,
              onChanged: (val) async {
                if (val.toUpperCase() == 'CLOSE') {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Account closure in progress...'),
                      backgroundColor: theme.colorScheme.error,
                    ),
                  );


                  final result = await _profileController.deleteUserAccount();
                  if (result) {


                    Navigator.pushReplacementNamed(context, '/login');
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Failed to delete account. Please try again.'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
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
  final String name;
  final String email;

  const _ProfileHeader({required this.name, required this.email});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        CircleAvatar(
          radius: 45,
          backgroundImage: const AssetImage('assets/profile.jpg'),
          child: name.isEmpty
              ? Icon(Icons.person, size: 45, color: theme.colorScheme.onPrimary)
              : null,
        ),
        const SizedBox(height: 12),
        Text(
          name.toUpperCase(),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          email,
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
  final String name;
  final String email;
  final Function(BuildContext, String) onEdit;

  const _AccountInfoCard({
    required this.name,
    required this.email,
    required this.onEdit,
  });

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

class _PaymentCard extends StatelessWidget {
  final String cardNumber;
  final String cardExpiry;
  final double balance;
  final Function(BuildContext) onEdit;

  const _PaymentCard({
    required this.cardNumber,
    required this.cardExpiry,
    required this.balance,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Format balance with two decimal places
    final formattedBalance = '\$${balance.toStringAsFixed(2)}';

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 2,
      color: theme.colorScheme.surface,
      child: Column(
        children: [
          ListTile(
            title: Text(
                cardNumber.isEmpty ? 'No card added' : cardNumber,
                style: theme.textTheme.titleSmall
            ),
            subtitle: Text(
                cardExpiry.isEmpty ? 'Add a payment method' : 'Expires $cardExpiry',
                style: theme.textTheme.bodyMedium
            ),
            trailing: IconButton(
              icon: Icon(Icons.edit, color: theme.colorScheme.primary),
              onPressed: () => onEdit(context),
            ),
          ),
          const Divider(height: 0),
          ListTile(
            title: Text('Account Balance', style: theme.textTheme.titleSmall),
            subtitle: Text(
                formattedBalance,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                )
            ),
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
        ElevatedButton.icon(
          onPressed: () => _handleLogout(context),
          icon: const Icon(Icons.logout),
          label: const Text('Logout'),
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ],
    );
  }
}


class _CardExpiryInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    final newText = newValue.text;

    if (newText.isEmpty) {
      return newValue;
    }


    String digitsOnly = newText.replaceAll(RegExp(r'\D'), '');


    if (digitsOnly.length > 4) {
      digitsOnly = digitsOnly.substring(0, 4);
    }


    String formatted = '';


    if (digitsOnly.isNotEmpty) {

      formatted += digitsOnly[0];


      if (digitsOnly.length > 1) {
        formatted += digitsOnly[1];


        formatted += '/';


        if (digitsOnly.length > 2) {
          formatted += digitsOnly[2];

          if (digitsOnly.length > 3) {
            formatted += digitsOnly[3];
          }
        }
      }
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}