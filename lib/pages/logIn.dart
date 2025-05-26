import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trade_app/pages/singUp.dart';

import '../view_models/auth_viewmodel.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _fadeIn;
  late final Animation<Offset> _slideIn;

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeIn = CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
    _slideIn = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic));

    // Check authentication and start animation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
      authViewModel.checkAuthentication().then((isAuthenticated) {
        if (isAuthenticated && mounted) {
          Navigator.pushReplacementNamed(context, '/home');
        } else if (mounted) {
          _animationController.forward();
        }
      });
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final success = await authViewModel.signIn(
      _emailController.text,
      _passwordController.text,
    );

    if (success) {
      _showFlushMessage("Login successful!");
      await Future.delayed(const Duration(milliseconds: 1800));
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      }
    } else {
      _showFlushMessage(authViewModel.errorMessage ?? "Login failed", isError: true);
    }
  }

  Future<void> _handleGoogleSignIn() async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final success = await authViewModel.signInWithGoogle();

    if (success) {
      _showFlushMessage("Google login successful!");
      await Future.delayed(const Duration(milliseconds: 1800));
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      }
    } else {
      _showFlushMessage(authViewModel.errorMessage ?? "Google login failed", isError: true);
    }
  }

  void _showFlushMessage(String message, {bool isError = false}) {
    Flushbar(
      message: message,
      duration: const Duration(seconds: 3),
      backgroundColor: isError ? Colors.red.shade400 : Colors.green.shade400,
      margin: const EdgeInsets.all(8),
      borderRadius: BorderRadius.circular(12),
      flushbarPosition: FlushbarPosition.TOP,
      icon: Icon(
        isError ? Icons.error_outline : Icons.check_circle_outline,
        color: Colors.white,
      ),
    ).show(context);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Consumer<AuthViewModel>(
      builder: (context, authViewModel, child) {
        // Show loading indicator while checking authentication
        if (authViewModel.checkingAuth) {
          return Scaffold(
            backgroundColor: colorScheme.surface,
            body: Center(
              child: CircularProgressIndicator(color: colorScheme.primary),
            ),
          );
        }

        return Scaffold(
          backgroundColor: colorScheme.surface,
          body: SafeArea(
            child: FadeTransition(
              opacity: _fadeIn,
              child: SlideTransition(
                position: _slideIn,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        Hero(
                          tag: 'app_logo',
                          child: Image.asset('assets/images/trade_panther_logo.png', height: 80),
                        ),
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.asset(
                            'assets/images/handshake.png',
                            height: 120,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text('Welcome Back',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            )),
                        const SizedBox(height: 4),
                        Text('Sign in to continue to your account',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            )),
                        const SizedBox(height: 16),
                        _buildEmailField(colorScheme, authViewModel),
                        const SizedBox(height: 14),
                        _buildPasswordField(colorScheme, authViewModel),
                        const SizedBox(height: 10),
                        _buildResetPassword(colorScheme),
                        const SizedBox(height: 14),
                        _buildLoginButton(colorScheme, authViewModel),
                        const SizedBox(height: 14),
                        _buildOrDivider(colorScheme),
                        const SizedBox(height: 14),
                        _buildGoogleButton(colorScheme, authViewModel),
                        const SizedBox(height: 14),
                        _buildSignupButton(colorScheme),
                        const SizedBox(height: 16),
                        _buildFooter(colorScheme),
                      ],
                    ),
                  ),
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
      decoration: _inputDecoration('Email', Icons.email_outlined, colorScheme),
      keyboardType: TextInputType.emailAddress,
      validator: authViewModel.validateEmail,
    );
  }

  Widget _buildPasswordField(ColorScheme colorScheme, AuthViewModel authViewModel) {
    return TextFormField(
      controller: _passwordController,
      obscureText: authViewModel.obscurePassword,
      decoration: _inputDecoration('Password', Icons.lock_outline, colorScheme).copyWith(
        suffixIcon: IconButton(
          icon: Icon(
            authViewModel.obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            color: colorScheme.onSurfaceVariant,
          ),
          onPressed: authViewModel.togglePasswordVisibility,
        ),
      ),
      validator: authViewModel.validatePassword2,
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon, ColorScheme colorScheme) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: colorScheme.primary),
      filled: true,
      fillColor: colorScheme.surfaceContainerLow,
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colorScheme.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colorScheme.primary, width: 2),
      ),
    );
  }

  Widget _buildResetPassword(ColorScheme colorScheme) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () {
          Navigator.pushNamed(context, '/forgot-password');
        },
        style: TextButton.styleFrom(foregroundColor: colorScheme.tertiary),
        child: const Text('Reset Password', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildLoginButton(ColorScheme colorScheme, AuthViewModel authViewModel) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: authViewModel.loading ? null : _handleLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: authViewModel.loading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text('Log In', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildOrDivider(ColorScheme colorScheme) {
    return Row(
      children: [
        Expanded(child: Divider(color: colorScheme.outlineVariant)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text('OR', style: TextStyle(color: colorScheme.onSurfaceVariant)),
        ),
        Expanded(child: Divider(color: colorScheme.outlineVariant)),
      ],
    );
  }

  Widget _buildGoogleButton(ColorScheme colorScheme, AuthViewModel authViewModel) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: authViewModel.loading ? null : _handleGoogleSignIn,
        icon: Image.asset('assets/images/google_icon.png', height: 24),
        label: const Text('Continue with Google', style: TextStyle(fontWeight: FontWeight.w600)),
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.secondaryContainer,
          foregroundColor: colorScheme.onSecondaryContainer,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  Widget _buildSignupButton(ColorScheme colorScheme) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SignupPage()),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: colorScheme.tertiary, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          foregroundColor: colorScheme.tertiary,
        ),
        child: const Text('Sign Up', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildFooter(ColorScheme colorScheme) {
    return Text(
      'By signing in, you agree to our Terms and Privacy Policy',
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 11, color: colorScheme.onSurfaceVariant),
    );
  }
}