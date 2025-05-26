import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user.dart';

class ProfileDataController {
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
        balance: 1000.0,
        cardNumber: '',
        cardExpiry: '',
        paymentMethods: [],
      );

      await _usersCollection.doc(uid).set(newUser.toMap());
    } catch (e) {
      throw Exception('Error initializing user profile: $e');
    }
  }


  static final ProfileDataController _instance = ProfileDataController._internal();

  ProfileDataController._internal();

  factory ProfileDataController() => _instance;


  Future<UserModel?> getUserProfile() async {
    try {
      DocumentSnapshot doc = await _usersCollection.doc(currentUserId).get();

      if (doc.exists) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      } else {
        await initializeUserProfile(currentUserId, currentUserEmail);
        doc = await _usersCollection.doc(currentUserId).get();
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
    } catch (e) {
      throw Exception('Error getting user profile: $e');
    }
  }


  Future<bool> updateUserName(String newName) async {
    try {
      await _usersCollection.doc(currentUserId).update({
        'name': newName,
      });

      return true;
    } catch (e) {
      throw Exception('Error updating user name: $e');
  
    }
  }



  Future<bool> updatePaymentMethod({
    required String cardNumber,
    required String cardExpiry,
    required String cvv,
  }) async {
    try {
      String lastFour = cardNumber.substring(cardNumber.length - 4);
      String maskedCard = '**** **** **** $lastFour';

      await _usersCollection.doc(currentUserId).update({
        'cardNumber': maskedCard,
        'cardExpiry': cardExpiry,
      });

      return true;
    } catch (e) {
      throw Exception('Error updating payment method: $e');

    }
  }


  Future<bool> updateBalance(double newBalance) async {
    try {
      await _usersCollection.doc(currentUserId).update({
        'balance': newBalance,
      });

      return true;
    } catch (e) {
      throw Exception('Error updating balance: $e');
    }
  }


  Future<bool> adjustBalance(double amount) async {
    try {
      UserModel? user = await getUserProfile();
      if (user == null) return false;

      double newBalance = user.balance + amount;

      if (newBalance < 0) return false;

      return await updateBalance(newBalance);
    } catch (e) {
      throw Exception('Error adjusting balance: $e');

    }
  }

  Future<num> getBalance()async{
    try{
      UserModel? user = await getUserProfile();
      if (user == null) throw Exception('there is no user profile while getting trade balance');
      num balance = user.balance ;
      return balance;
    }catch(e){
      throw Exception('Error while getting trade balance: $e');
    }
  }



  Future<bool> deleteUserAccount() async {
    try {
      await _usersCollection.doc(currentUserId).delete();


      await _auth.currentUser?.delete();

      return true;
    } catch (e) {
      throw Exception('Error deleting account: $e');

    }
  }
}