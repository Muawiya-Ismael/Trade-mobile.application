import 'package:flutter/material.dart';
import 'package:another_flushbar/flushbar.dart';
import '../controllers/auth.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _authController = AuthController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isPasswordStrong = false;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_validatePassword);
  }

  @override
  void dispose() {
    _passwordController.removeListener(_validatePassword);
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _validatePassword() {
    final password = _passwordController.text;

    // Password validation criteria
    bool hasMinLength = password.length > 5;
    bool hasUpperCase = RegExp(r'[A-Z]').hasMatch(password);
    bool hasSymbol = RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password);

    setState(() {
      _isPasswordStrong = hasMinLength && hasUpperCase && hasSymbol;
    });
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

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    final (user, error) = await _authController.signUp(email, password);
    if (user != null) {
      _showFlashMessage(
        "Verification Required",
        "A verification link has been sent to your email. Please verify before proceeding.",
        Colors.orange,
        Icons.mail_outline,
      );

      bool isVerified = false;
      int attempts = 0;

      // Check periodically if email is verified
      while (!isVerified && attempts < 30) {
        await Future.delayed(const Duration(seconds: 2));
        isVerified = await _authController.isEmailVerified();
        attempts++;
      }

      if (isVerified) {
        _showFlashMessage(
          "Success",
          "Email verified! Redirecting to login...",
          Colors.green,
          Icons.check_circle,
        );
        await Future.delayed(const Duration(seconds: 2));
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        _showFlashMessage(
          "Verification Timeout",
          "Email not verified. Please try again.",
          Colors.red,
          Icons.error,
        );
      }
    } else {
      _showFlashMessage("Signup Failed", error?? "Unknown error", Colors.red, Icons.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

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
                TextFormField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      hintText: 'Email',
                      prefixIcon: const Icon(Icons.email_outlined),
                      filled: true,
                      fillColor: colorScheme.surfaceContainerHighest,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value){
                      if (value == null || value.isEmpty) return 'Please enter your email';
                      if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) return 'Invalid email';
                      return null;
                    }
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    hintText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    filled: true,
                    fillColor: colorScheme.surfaceContainerHighest,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    helperText: 'Password must be at least 6 characters with an uppercase letter and a symbol',
                    errorText: _passwordController.text.isNotEmpty && !_isPasswordStrong ?
                    'Password must meet strength requirements' : null,
                    suffixIcon: _passwordController.text.isEmpty ? null :
                    Icon(
                      _isPasswordStrong ? Icons.check_circle : Icons.error,
                      color: _isPasswordStrong ? Colors.green : Colors.red,
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    if (!_isPasswordStrong) {
                      return 'Password must meet strength requirements';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isPasswordStrong ? _handleSignup : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      foregroundColor: colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      disabledBackgroundColor: Colors.grey,
                    ),
                    child: const Text('Create Account', style: TextStyle(fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}