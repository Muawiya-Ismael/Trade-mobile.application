import 'package:flutter/foundation.dart';
import '../controllers/auth.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthController _authController = AuthController();

  bool _loading = false;
  bool _checkingAuth = true;
  String? _errorMessage;
  bool _obscurePassword = true;
  bool _isPasswordStrong = false;

  // Getters
  bool get loading => _loading;
  bool get checkingAuth => _checkingAuth;
  String? get errorMessage => _errorMessage;
  bool get obscurePassword => _obscurePassword;
  bool get isPasswordStrong => _isPasswordStrong;
  bool get isLoggedIn => _authController.isLoggedIn;
  bool get isAuthenticated => _authController.isLoggedIn;
  User? get currentUser => _authController.currentUser;

  AuthViewModel() {
    checkAuthentication();
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  // Set error message
  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Toggle password visibility
  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  // Validate password strength
  void validatePassword(String password) {
    bool hasMinLength = password.length > 5;
    bool hasUpperCase = RegExp(r'[A-Z]').hasMatch(password);
    bool hasSymbol = RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password);

    _isPasswordStrong = hasMinLength && hasUpperCase && hasSymbol;
    notifyListeners();
  }

  // Check authentication state
  Future<bool> checkAuthentication() async {
    _checkingAuth = true;
    notifyListeners();

    try {
      final isAuthenticated = await _authController.checkAuthState();
      _checkingAuth = false;
      notifyListeners();
      return isAuthenticated;
    } catch (e) {
      _checkingAuth = false;
      _setError(e.toString());
      return false;
    }
  }

  // Sign in with email and password
  Future<bool> signIn(String email, String password) async {
    _setLoading(true);
    clearError();

    try {
      final (user, error) = await _authController.signIn(email.trim(), password.trim());

      if (error != null) {
        _setError(error);
        _setLoading(false);
        return false;
      } else if (user != null && user.emailVerified) {
        _setLoading(false);
        return true;
      } else {
        _setError("Please verify your email before logging in.");
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    clearError();

    try {
      final (user, error) = await _authController.signInWithGoogle();

      if (error != null) {
        _setError(error);
        _setLoading(false);
        return false;
      } else if (user != null) {
        _setLoading(false);
        return true;
      } else {
        _setError("Google sign in failed");
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<SignUpResult> signUp(String email, String password) async {
    _setLoading(true);
    clearError();

    try {
      final (user, error) = await _authController.signUp(email.trim(), password.trim());

      if (user != null) {
        // Start checking for email verification
        final isVerified = await _waitForEmailVerification();
        _setLoading(false);

        if (isVerified) {
          return SignUpResult.verified;
        } else {
          return SignUpResult.timeout;
        }
      } else {
        _setError(error ?? "Unknown error occurred");
        _setLoading(false);
        return SignUpResult.failed;
      }
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return SignUpResult.failed;
    }
  }

  // Wait for email verification
  Future<bool> _waitForEmailVerification() async {
    bool isVerified = false;
    int attempts = 0;

    while (!isVerified && attempts < 30) {
      await Future.delayed(const Duration(seconds: 2));
      isVerified = await _authController.isEmailVerified();
      attempts++;
    }

    return isVerified;
  }

  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _authController.signOut();
      _setLoading(false);
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  Future<bool> isEmailVerified() async {
    return await _authController.isEmailVerified();
  }

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Invalid email format';
    }
    return null;
  }

  String? validatePassword2(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? validateStrongPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    if (!_isPasswordStrong) {
      return 'Password must meet strength requirements';
    }
    return null;
  }
}

enum SignUpResult {
  verified,
  timeout,
  failed,
}