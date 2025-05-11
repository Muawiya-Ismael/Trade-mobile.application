import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  static const String _userLoggedInKey = 'user_logged_in';

  // Get the currently logged in user (or null if no user is logged in)
  User? get currentUser => _auth.currentUser;

  // Check if a user is logged in
  bool get isLoggedIn => _auth.currentUser != null;

  // Check authentication state on app start
  Future<bool> checkAuthState() async {
    // First, check if there's a current user from Firebase
    if (isLoggedIn) {
      // Then verify email if needed
      if (await isEmailVerified()) {
        return true;
      }
    }
    return false;
  }

  Future<(UserModel?, String?)> signUp(String email, String password) async {
    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await credential.user?.sendEmailVerification();
      return (
      UserModel(
        uid: credential.user?.uid ?? '',
        email: email,
        password: password,
      ),
      null
      );
    } on FirebaseAuthException catch (e) {
      return (null, e.message);
    }
  }

  Future<(User?, String?)> signIn(String email, String password) async {
    try {
      UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // If login is successful, store the login state
      if (credential.user != null) {
        await _setLoggedIn(true);
      }

      return (credential.user, null);
    } on FirebaseAuthException catch (e) {
      return (null, e.message);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await GoogleSignIn().signOut();
    await _setLoggedIn(false);
  }

  Future<bool> isEmailVerified() async {
    await _auth.currentUser?.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  Future<(User?, String?)> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return (null, 'Sign in cancelled');

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      return (userCredential.user, null);
    } on FirebaseAuthException catch (e) {
      return (null, e.message ?? 'Google sign in failed');
    } catch (e) {
      return (null, e.toString());
    }
  }

  // Private helper to store login state in SharedPreferences
  Future<void> _setLoggedIn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_userLoggedInKey, value);
  }

  // Check if user was previously logged in
  Future<bool> wasLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_userLoggedInKey) ?? false;
  }
}