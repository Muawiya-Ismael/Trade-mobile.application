import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryCardController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future <List<Map<String, dynamic>>> getAll() async {
    final snapshot = await _firestore.collection("Categories").get();
    return snapshot.docs.map((doc) => doc.data()).toList();
  }
}