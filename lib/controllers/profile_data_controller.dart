import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user.dart';

class ProfileDataController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;


  final CollectionReference _usersCollection = FirebaseFirestore.instance.collection('users');


  String get currentUserId => _auth.currentUser!.uid;

  String get currentUserName => _auth.currentUser!.displayName ?? _auth.currentUser!.email!;

  String get currentUserEmail => _auth.currentUser!.email!;

  Future<void> initializeUserProfile(String uid, String email) async {
    try {

      String firstName = email.split('@')[0];
      firstName = firstName.replaceAll(RegExp(r'[0-9_.-]'), ' ').trim();

      firstName = firstName.split(' ').map((word) =>
      word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : ''
      ).join(' ');

      if (firstName.isEmpty) firstName = "User";

      final UserModel newUser = UserModel(
        uid: uid,
        email: email,
        name: firstName,
        balance: 1000.0, // Default starting balance
        cardNumber: '',
        cardExpiry: '',
        paymentMethods: [],
      );

      await _usersCollection.doc(uid).set(newUser.toMap());
    } catch (e) {
      print('Error initializing user profile: $e');
      rethrow;
    }
  }

  // Get user profile data
  Future<UserModel?> getUserProfile() async {
    try {
      if (currentUserId == null) return null;

      DocumentSnapshot doc = await _usersCollection.doc(currentUserId).get();

      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      } else {
        if (currentUserEmail != null) {
          await initializeUserProfile(currentUserId!, currentUserEmail!);
          doc = await _usersCollection.doc(currentUserId).get();
          return UserModel.fromMap(doc.data() as Map<String, dynamic>);
        }
        return null;
      }
    } catch (e) {
      print('Error getting user profile: $e');
      return null;
    }
  }


  Future<bool> updateUserName(String newName) async {
    try {
      if (currentUserId == null) return false;

      await _usersCollection.doc(currentUserId).update({
        'name': newName,
      });

      return true;
    } catch (e) {
      print('Error updating user name: $e');
      return false;
    }
  }



  Future<bool> updatePaymentMethod({
    required String cardNumber,
    required String cardExpiry,
    required String cvv,
  }) async {
    try {
      if (currentUserId == null) return false;


      String lastFour = cardNumber.substring(cardNumber.length - 4);
      String maskedCard = '**** **** **** $lastFour';

      await _usersCollection.doc(currentUserId).update({
        'cardNumber': maskedCard,
        'cardExpiry': cardExpiry,
      });

      return true;
    } catch (e) {
      print('Error updating payment method: $e');
      return false;
    }
  }


  Future<bool> updateBalance(double newBalance) async {
    try {
      if (currentUserId == null) return false;

      await _usersCollection.doc(currentUserId).update({
        'balance': newBalance,
      });

      return true;
    } catch (e) {
      print('Error updating balance: $e');
      return false;
    }
  }


  Future<bool> adjustBalance(double amount) async {
    try {
      if (currentUserId == null) return false;


      UserModel? user = await getUserProfile();
      if (user == null) return false;

      double newBalance = user.balance + amount;

      if (newBalance < 0) return false;

      return await updateBalance(newBalance);
    } catch (e) {
      print('Error adjusting balance: $e');
      return false;
    }
  }



  Future<bool> deleteUserAccount() async {
    try {
      if (currentUserId == null) return false;


      await _usersCollection.doc(currentUserId).delete();


      await _auth.currentUser?.delete();

      return true;
    } catch (e) {
      print('Error deleting account: $e');
      return false;
    }
  }
}