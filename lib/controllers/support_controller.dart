import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/support_model.dart';

class SupportController {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static final SupportController _instance = SupportController._internal();

  SupportController._internal();

  factory SupportController() => _instance;

  final CollectionReference _supportCollection =
  FirebaseFirestore.instance.collection('support_requests');

  String? get currentUserId => _auth.currentUser?.uid;
  String? get currentUserEmail => _auth.currentUser?.email;
  String? get currentUserName =>
      _auth.currentUser?.displayName ??
          _auth.currentUser?.email?.split('@')[0];

  Future<bool> submitSupportRequest({
    required String subject,
    required String message,
    String priority = 'medium',
  }) async {
    try {
      if (currentUserId == null || currentUserEmail == null) {
        throw Exception('User not authenticated');
      }

      final docRef = _supportCollection.doc();

      final supportRequest = SupportRequest(
        id: docRef.id,
        userId: currentUserId!,
        userEmail: currentUserEmail!,
        userName: currentUserName ?? 'Unknown User',
        subject: subject,
        message: message,
        createdAt: DateTime.now(),
        status: 'pending',
        priority: priority,
      );

      await docRef.set(supportRequest.toMap());

      print('Support request submitted successfully: ${docRef.id}');
      return true;
    } catch (e) {
      print('Error submitting support request: $e');
      return false;
    }
  }

  Future<List<SupportRequest>> getUserSupportRequests() async {
    try {
      if (currentUserId == null) return [];

      QuerySnapshot querySnapshot = await _supportCollection
          .where('userId', isEqualTo: currentUserId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => SupportRequest.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting user support requests: $e');
      return [];
    }
  }

  Stream<List<SupportRequest>> getUserSupportRequestsStream() {
    if (currentUserId == null) {
      return Stream.value([]);
    }

    return _supportCollection
        .where('userId', isEqualTo: currentUserId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => SupportRequest.fromMap(doc.data() as Map<String, dynamic>))
        .toList());
  }

  Future<SupportRequest?> getSupportRequestById(String requestId) async {
    try {
      DocumentSnapshot doc = await _supportCollection.doc(requestId).get();

      if (doc.exists) {
        return SupportRequest.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error getting support request: $e');
      return null;
    }
  }


  Future<int> getPendingSupportRequestsCount() async {
    try {
      if (currentUserId == null) return 0;

      QuerySnapshot querySnapshot = await _supportCollection
          .where('userId', isEqualTo: currentUserId)
          .where('status', isEqualTo: 'pending')
          .get();

      return querySnapshot.docs.length;
    } catch (e) {
      print('Error getting pending support requests count: $e');
      return 0;
    }
  }

  Future<bool> updateSupportRequestStatus(String requestId, String status) async {
    try {
      await _supportCollection.doc(requestId).update({
        'status': status,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      print('Error updating support request status: $e');
      return false;
    }
  }
}