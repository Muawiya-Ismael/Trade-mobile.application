import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/auth.dart';
import '../controllers/profile_data_controller.dart';
import '../models/user.dart';

//widgets
import '../widgets/profile_widgets/account_Info.dart';
import '../widgets/profile_widgets/action_buttons.dart';
import '../widgets/profile_widgets/card_expiry_input.dart';
import '../widgets/profile_widgets/header.dart';
import '../widgets/profile_widgets/help_card.dart';
import '../widgets/profile_widgets/payment_card.dart';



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
  final AuthController _authController = AuthController();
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
            ProfileHeader(name: _userProfile!.name, email: _userProfile!.email),
            const SizedBox(height: 24),
            SectionTitle('Account Information'),
            AccountInfoCard(
              name: _userProfile!.name,
              email: _userProfile!.email,
              onEdit: _showEditDialog,
            ),
            const SizedBox(height: 24),
            SectionTitle('Payment Methods'),
            PaymentCard(
              cardNumber: _userProfile!.cardNumber,
              cardExpiry: _userProfile!.cardExpiry,
              balance: _userProfile!.balance,
              onEdit: _showCardEditDialog,
            ),
            const SizedBox(height: 24),
            SectionTitle('Help & Support'),
            HelpCard(onCloseAccount: _startCloseAccountFlow),
            const SizedBox(height: 24),
            ActionButtons(onLogout: (context) => _handleLogout(context)),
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
      //Navigator.pushNamed(context, '/reset-password');
      Navigator.pushNamed(context, "/change_password");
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
                      CardExpiryInputFormatter(),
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
            ), child: null,
          ),
        ],
      ),
    );
  }

  void _startCloseAccountFlow(BuildContext context) {
    final theme = Theme.of(context);

    // First check if user is logged in
    if (!_authController.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You must be logged in to delete your account'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete Account?', style: theme.textTheme.titleMedium),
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
    bool confirmButtonEnabled = false;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Final Confirmation', style: theme.textTheme.titleMedium),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Please type "delete" to confirm account deletion.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    onChanged: (val) {
                      setState(() {
                        confirmButtonEnabled = val.toLowerCase() == 'delete';
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Type delete here',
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
                ElevatedButton(
                  onPressed: confirmButtonEnabled
                      ? () => _processAccountDeletion(context)
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.error,
                    foregroundColor: theme.colorScheme.onError,
                    disabledBackgroundColor: theme.colorScheme.error.withOpacity(0.5),
                    disabledForegroundColor: theme.colorScheme.onError.withOpacity(0.5),
                  ),
                  child: const Text('Confirm Deletion'),
                ),
              ],
            );
          }
      ),
    );
  }

  void _processAccountDeletion(BuildContext context) async {
    final theme = Theme.of(context);

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Account deletion in progress...'),
        backgroundColor: theme.colorScheme.error,
      ),
    );

    try {
      if (!_authController.isLoggedIn) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('You must be logged in to delete your account'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final result = await _profileController.deleteUserAccount();

      if (result) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account successfully deleted'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pushReplacementNamed(context, '/login');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to delete account. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}