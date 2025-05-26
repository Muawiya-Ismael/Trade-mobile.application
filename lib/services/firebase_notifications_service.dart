import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:trade_app/repositories/notification_repository.dart';
import '../models/notification_model.dart';

class NotificationService implements NotificationRepository{
  @override
  Future<List<NotificationModel>> getNotificationsById(String id)  async {
    final snapshot = await FirebaseFirestore.instance
        .collection('notifications')
        .doc(id)
        .collection('user_notification')
        .orderBy('timestamp', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => NotificationModel.fromJson(doc.data()))
        .toList();
  }

}