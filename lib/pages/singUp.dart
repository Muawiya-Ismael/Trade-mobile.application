import 'package:flutter/material.dart';
import 'package:another_flushbar/flushbar.dart';
import 'package:provider/provider.dart';

import '../view_models/auth_viewmodel.dart';


class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_onPasswordChanged);
  }

  @override
  void dispose() {
    _passwordController.removeListener(_onPasswordChanged);
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onPasswordChanged() {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    authViewModel.validatePassword(_passwordController.text);
  }

  void _showFlashMessage(String title, String message, Color color, IconData icon) {
    Flushbar(
      margin: const EdgeInsets.all(8),
      borderRadius: BorderRadius.circular(12),
      backgroundColor: color,
      flushbarPosition: FlushbarPosition.TOP,
      icon: Icon(icon, color: Colors.white),
      titleText: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      messageText: Text(message, style: const TextStyle(color: Colors.white)),
      duration: const Duration(seconds: 3),
    ).show(context);
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;

    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);

    _showFlashMessage(
      "Verification Required",
      "A verification link has been sent to your email. Please verify before proceeding.",
      Colors.orange,
      Icons.mail_outline,
    );

    final result = await authViewModel.signUp(
      _emailController.text,
      _passwordController.text,
    );

    switch (result) {
      case SignUpResult.verified:
        _showFlashMessage(
          "Success",
          "Email verified! Redirecting to login...",
          Colors.green,
          Icons.check_circle,
        );
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
        break;
      case SignUpResult.timeout:
        _showFlashMessage(
          "Verification Timeout",
          "Email not verified. Please try again.",
          Colors.red,
          Icons.error,
        );
        break;
      case SignUpResult.failed:
        _showFlashMessage(
          "Signup Failed",
          authViewModel.errorMessage ?? "Unknown error",
          Colors.red,
          Icons.error,
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Consumer<AuthViewModel>(
      builder: (context, authViewModel, child) {
        return Scaffold(
          backgroundColor: colorScheme.surface,
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset('assets/images/trade_panther_logo.png', height: 100),
                    const SizedBox(height: 24),
                    _buildEmailField(colorScheme, authViewModel),
                    const SizedBox(height: 16),
                    _buildPasswordField(colorScheme, authViewModel),
                    const SizedBox(height: 24),
                    _buildSignupButton(colorScheme, authViewModel),
                    const SizedBox(height: 16),
                    _buildBackButton(colorScheme),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmailField(ColorScheme colorScheme, AuthViewModel authViewModel) {
    return TextFormField(
      controller: _emailController,
      decoration: InputDecoration(
        hintText: 'Email',
        prefixIcon: const Icon(Icons.email_outlined),
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
      keyboardType: TextInputType.emailAddress,
      validator: authViewModel.validateEmail,
    );
  }

  Widget _buildPasswordField(ColorScheme colorScheme, AuthViewModel authViewModel) {
    return TextFormField(
      controller: _passwordController,
      obscureText: true,
      decoration: InputDecoration(
        hintText: 'Password',
        prefixIcon: const Icon(Icons.lock_outline),
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        helperText: 'Password must be at least 6 characters with an uppercase letter and a symbol',
        helperMaxLines: 2,
        errorText: _passwordController.text.isNotEmpty && !authViewModel.isPasswordStrong
            ? 'Password must meet strength requirements'
            : null,
        suffixIcon: _passwordController.text.isEmpty
            ? null
            : Icon(
          authViewModel.isPasswordStrong ? Icons.check_circle : Icons.error,
          color: authViewModel.isPasswordStrong ? Colors.green : Colors.red,
        ),
      ),
      validator: authViewModel.validateStrongPassword,
    );
  }

  Widget _buildSignupButton(ColorScheme colorScheme, AuthViewModel authViewModel) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: authViewModel.isPasswordStrong && !authViewModel.loading ? _handleSignup : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          disabledBackgroundColor: Colors.grey,
        ),
        child: authViewModel.loading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text('Create Account', style: TextStyle(fontSize: 16)),
      ),
    );
  }

  Widget _buildBackButton(ColorScheme colorScheme) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: () => Navigator.pop(context),
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          side: BorderSide(color: colorScheme.primary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: const Text('Back to Login', style: TextStyle(fontSize: 16)),
      ),
    );
  }
}