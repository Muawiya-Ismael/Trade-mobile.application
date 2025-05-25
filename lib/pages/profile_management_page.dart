import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/auth.dart';
import '../controllers/profile_data_controller.dart';
import '../models/user.dart';
import '../widgets/confirmation_messages/error_consfirmation_massage.dart';
import '../widgets/confirmation_messages/successful_confirmation_massage.dart';
import '../widgets/exceptions/account_deletion_exception.dart';
import '../widgets/exceptions/profile_update_exception.dart';
import '../widgets/profile_widgets/account_Info.dart';
import '../widgets/profile_widgets/action_buttons.dart';
import '../widgets/profile_widgets/card_expiry_input.dart';
import '../widgets/profile_widgets/header.dart';
import '../widgets/profile_widgets/help_card.dart';
import '../widgets/profile_widgets/payment_card.dart';




class ProfileConstants {
  static const int cardNumberMinLength = 13;
  static const int cardNumberMaxLength = 16;
  static const int cvvLength = 3;
  static const int expiryMaxLength = 5;
  static const String deleteConfirmationText = 'delete';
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
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final profile = await _profileController.getUserProfile();
      if (!mounted) return;

      setState(() {
        _userProfile = profile;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      final errorMessage = 'Failed to load profile: ${e.toString()}';
      setState(() {
        _isLoading = false;
        _errorMessage = errorMessage;
      });

      _showErrorSnackBar(errorMessage);
    }
  }

  Future<void> _handleLogout() async {
    try {
      await _authController.signOut();
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
    } catch (e) {
      _showErrorSnackBar('Logout failed: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: _buildAppBar(theme),
      body: _buildBody(theme),
    );
  }

  PreferredSizeWidget _buildAppBar(ThemeData theme) {
    return AppBar(
      title: Text('My Account', style: theme.textTheme.titleLarge),
      centerTitle: true,
      elevation: 0,
      backgroundColor: theme.colorScheme.surface,
      foregroundColor: theme.colorScheme.onSurface,
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_userProfile == null || _errorMessage != null) {
      return _buildErrorView(theme);
    }

    return _buildProfileView();
  }

  Widget _buildErrorView(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: theme.colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            _errorMessage ?? 'Failed to load profile',
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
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
    );
  }

  Widget _buildProfileView() {
    return RefreshIndicator(
      onRefresh: _loadUserProfile,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ProfileHeader(
              name: _userProfile!.name,
              email: _userProfile!.email
          ),
          const SizedBox(height: 24),
          _buildSection(
            'Account Information',
            AccountInfoCard(
              name: _userProfile!.name,
              email: _userProfile!.email,
              onEdit: _showEditDialog,
            ),
          ),
          const SizedBox(height: 24),
          _buildSection(
            'Payment Methods',
            PaymentCard(
              cardNumber: _userProfile!.cardNumber,
              cardExpiry: _userProfile!.cardExpiry,
              balance: _userProfile!.balance,
              onEdit: _showCardEditDialog,
            ),
          ),
          const SizedBox(height: 24),
          _buildSection(
            'Help & Support',
            HelpCard(onCloseAccount: _startCloseAccountFlow),
          ),
          const SizedBox(height: 24),
          ActionButtons(onLogout: (_) => _handleLogout()),
        ],
      ),
    );
  }

  Widget _buildSection(String title, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title),
        child,
      ],
    );
  }

  Future<void> _showEditDialog(BuildContext context, String field) async {
    if (field == 'Password') {
      Navigator.pushNamed(context, "/change_password");
      return;
    }

    final controller = TextEditingController(
      text: field == 'Name' ? _userProfile?.name : '',
    );

    final result = await showDialog<bool>(
      context: context,
      builder: (_) => _EditDialog(
        field: field,
        controller: controller,
      ),
    );

    if (result == true && field == 'Name' && controller.text.isNotEmpty) {
      await _updateUserName(controller.text);
    }
  }

  Future<void> _updateUserName(String newName) async {
    try {
      final success = await _profileController.updateUserName(newName);
      if (!success) {
        throw ProfileUpdateException('Server returned failure status');
      }

      await _loadUserProfile();
      _showSuccessSnackBar('Name updated successfully');
    } catch (e) {
      _showErrorSnackBar('Failed to update name: ${e.toString()}');
    }
  }

  Future<void> _showCardEditDialog(BuildContext context) async {
    final cardCtrl = TextEditingController();
    final expiryCtrl = TextEditingController(text: _userProfile?.cardExpiry);
    final cvvCtrl = TextEditingController();

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => _CardEditDialog(
        cardController: cardCtrl,
        expiryController: expiryCtrl,
        cvvController: cvvCtrl,
      ),
    );

    if (result != null) {
      await _updatePaymentMethod(result);
    }
  }

  Future<void> _updatePaymentMethod(Map<String, String> cardData) async {
    try {
      if (!_isValidCardData(cardData)) {
        throw ProfileUpdateException('Invalid card details provided');
      }

      final success = await _profileController.updatePaymentMethod(
        cardNumber: cardData['cardNumber']!,
        cardExpiry: cardData['expiry']!,
        cvv: cardData['cvv']!,
      );

      if (!success) {
        throw ProfileUpdateException('Server returned failure status');
      }

      await _loadUserProfile();
      _showSuccessSnackBar('Payment method updated successfully');
    } catch (e) {
      _showErrorSnackBar('Failed to update payment method: ${e.toString()}');
    }
  }

  bool _isValidCardData(Map<String, String> cardData) {
    final cardNumber = cardData['cardNumber'] ?? '';
    final expiry = cardData['expiry'] ?? '';
    final cvv = cardData['cvv'] ?? '';

    return cardNumber.length >= ProfileConstants.cardNumberMinLength &&
        cardNumber.length <= ProfileConstants.cardNumberMaxLength &&
        expiry.isNotEmpty &&
        cvv.length == ProfileConstants.cvvLength;
  }

  Future<void> _startCloseAccountFlow(BuildContext context) async {
    if (!_authController.isLoggedIn) {
      _showErrorSnackBar('You must be logged in to delete your account');
      return;
    }

    final confirmed = await _showDeleteConfirmationDialog();
    if (confirmed == true) {
      final finalConfirmed = await _showFinalConfirmationDialog();
      if (finalConfirmed == true) {
        await _processAccountDeletion();
      }
    }
  }

  Future<bool?> _showDeleteConfirmationDialog() {
    return showDialog<bool>(
      context: context,
      builder: (_) => const _DeleteConfirmationDialog(),
    );
  }

  Future<bool?> _showFinalConfirmationDialog() {
    return showDialog<bool>(
      context: context,
      builder: (_) => const _FinalConfirmationDialog(),
    );
  }

  Future<void> _processAccountDeletion() async {
    try {
      if (!_authController.isLoggedIn) {
        throw AccountDeletionException('User must be logged in');
      }

      _showInfoSnackBar('Account deletion in progress...');

      final success = await _profileController.deleteUserAccount();
      if (!success) {
        throw AccountDeletionException('Server returned failure status');
      }

      _showSuccessSnackBar('Account successfully deleted');

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
    } catch (e) {
      _showErrorSnackBar('Failed to delete account: ${e.toString()}');
    }
  }

  void _showSuccessSnackBar(String message) {
    if (!mounted) return;
    SuccessfulConfirmationMassage.show(context, message);
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ErrorConfirmationMassage.show(context, message);
  }


  void _showInfoSnackBar(String message) {

    SuccessfulConfirmationMassage.show(context, message);
  }


}



class _EditDialog extends StatelessWidget {
  final String field;
  final TextEditingController controller;

  const _EditDialog({
    required this.field,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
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
          onPressed: () => Navigator.pop(context, false),
          style: TextButton.styleFrom(
            foregroundColor: theme.colorScheme.primary,
          ),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _CardEditDialog extends StatelessWidget {
  final TextEditingController cardController;
  final TextEditingController expiryController;
  final TextEditingController cvvController;

  const _CardEditDialog({
    required this.cardController,
    required this.expiryController,
    required this.cvvController,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text('Edit Payment Method', style: theme.textTheme.titleMedium),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: cardController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(ProfileConstants.cardNumberMaxLength),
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
                  controller: expiryController,
                  decoration: InputDecoration(
                    labelText: 'Expiry',
                    hintText: 'MM/YY',
                    border: const OutlineInputBorder(),
                    labelStyle: theme.textTheme.bodyMedium,
                  ),
                  keyboardType: TextInputType.datetime,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9/]')),
                    LengthLimitingTextInputFormatter(ProfileConstants.expiryMaxLength),
                    CardExpiryInputFormatter(),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: cvvController,
                  decoration: InputDecoration(
                    labelText: 'CVV',
                    hintText: '123',
                    border: const OutlineInputBorder(),
                    labelStyle: theme.textTheme.bodyMedium,
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(ProfileConstants.cvvLength),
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
          onPressed: () {
            final cardData = {
              'cardNumber': cardController.text,
              'expiry': expiryController.text,
              'cvv': cvvController.text,
            };
            Navigator.pop(context, cardData);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _DeleteConfirmationDialog extends StatelessWidget {
  const _DeleteConfirmationDialog();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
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
          onPressed: () => Navigator.pop(context, false),
          style: TextButton.styleFrom(
            foregroundColor: theme.colorScheme.primary,
          ),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
          ),
          child: const Text('Continue'),
        ),
      ],
    );
  }
}

class _FinalConfirmationDialog extends StatefulWidget {
  const _FinalConfirmationDialog();

  @override
  State<_FinalConfirmationDialog> createState() => _FinalConfirmationDialogState();
}

class _FinalConfirmationDialogState extends State<_FinalConfirmationDialog> {
  final TextEditingController _controller = TextEditingController();
  bool _isConfirmEnabled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged(String value) {
    setState(() {
      _isConfirmEnabled = value.toLowerCase() == ProfileConstants.deleteConfirmationText;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text('Final Confirmation', style: theme.textTheme.titleMedium),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Please type "${ProfileConstants.deleteConfirmationText}" to confirm account deletion.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            onChanged: _onTextChanged,
            decoration: InputDecoration(
              hintText: 'Type ${ProfileConstants.deleteConfirmationText} here',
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
          onPressed: () => Navigator.pop(context, false),
          style: TextButton.styleFrom(
            foregroundColor: theme.colorScheme.primary,
          ),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isConfirmEnabled
              ? () => Navigator.pop(context, true)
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
}

