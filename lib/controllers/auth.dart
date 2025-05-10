import 'package:firebase_auth/firebase_auth.dart';
import '../models/user.dart';

class AuthController {
  final FirebaseAuth _auth = FirebaseAuth.instance;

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
}
