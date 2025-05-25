import '../models/notification_model.dart';
import '../models/trade_card_model.dart';

abstract class NotificationRepository {
  Future<List<NotificationModel>> getNotificationsById(String Id);
}