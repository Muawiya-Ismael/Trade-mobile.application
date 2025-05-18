import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';
import '../controllers/auth.dart';
import 'package:trade_app/pages/singUp.dart';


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
  final _authController = AuthController();

  bool _obscurePassword = true;
  bool _loading = false;
  bool _checkingAuth = true;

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

    // Check authentication state before showing login page
    _checkAuthentication().then((_) {
      if (mounted) {
        setState(() => _checkingAuth = false);
        _animationController.forward();
      }
    });
  }

  Future<void> _checkAuthentication() async {
    // Check if user is already logged in
    final isAuthenticated = await _authController.checkAuthState();

    if (isAuthenticated && mounted) {
      // User is already logged in and verified, navigate to home
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/home');
      });
    }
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

    setState(() => _loading = true);

    final (user, error) = await _authController.signIn(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );

    if (error != null) {
      _showFlushMessage(error, isError: true);
    } else if (user != null && user.emailVerified) {
      _showFlushMessage("Login successful!");

      // Delay navigation to allow the flush message to show
      await Future.delayed(const Duration(milliseconds: 1800));
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/home',(route) => false);
      }
    } else {
      _showFlushMessage("Please verify your email before logging in.", isError: true);
    }

    setState(() => _loading = false);
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _loading = true);

    final (user, error) = await _authController.signInWithGoogle();

    if (error != null) {
      _showFlushMessage(error, isError: true);
    } else if (user != null) {
      _showFlushMessage("Google login successful!");

      await Future.delayed(const Duration(milliseconds: 1800));
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/home',(route) => false);
      }
    }

    setState(() => _loading = false);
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

    // Show loading indicator while checking authentication
    if (_checkingAuth) {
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
                    _buildEmailField(colorScheme),
                    const SizedBox(height: 14),
                    _buildPasswordField(colorScheme),
                    const SizedBox(height: 10),
                    _buildResetPassword(colorScheme),
                    const SizedBox(height: 14),
                    _buildLoginButton(colorScheme),
                    const SizedBox(height: 14),
                    _buildOrDivider(colorScheme),
                    const SizedBox(height: 14),
                    _buildGoogleButton(colorScheme),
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
  }

  Widget _buildEmailField(ColorScheme colorScheme) {
    return TextFormField(
      controller: _emailController,
      decoration: _inputDecoration('Email', Icons.email_outlined, colorScheme),
      keyboardType: TextInputType.emailAddress,
      validator: (value) {
        if (value == null || value.isEmpty) return 'Please enter your email';
        if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) return 'Invalid email';
        return null;
      },
    );
  }

  Widget _buildPasswordField(ColorScheme colorScheme) {
    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      decoration: _inputDecoration('Password', Icons.lock_outline, colorScheme).copyWith(
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            color: colorScheme.onSurfaceVariant,
          ),
          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Please enter your password';
        if (value.length < 6) return 'Password must be at least 6 characters';
        return null;
      },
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
          // Navigate to reset password page
          Navigator.pushNamed(context, '/forgot-password');
        }, // Add reset password logic
        style: TextButton.styleFrom(foregroundColor: colorScheme.tertiary),
        child: const Text('Reset Password', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildLoginButton(ColorScheme colorScheme) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _loading ? null : _handleLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: _loading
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

  Widget _buildGoogleButton(ColorScheme colorScheme) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _handleGoogleSignIn, // @Muawiya  Add Google sign-in logic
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