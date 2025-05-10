import 'package:firebase_auth/firebase_auth.dart';
import '../models/user.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();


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
      return (credential.user, null);
    } on FirebaseAuthException catch (e) {
      return (null, e.message);
    }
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

  static Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    await GoogleSignIn().signOut();
  }
}
