import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:trade_app/controllers/profile_data_controller.dart';
import 'package:trade_app/models/notification_model.dart';
import 'package:trade_app/repositories/notification_repository.dart';
import 'package:trade_app/services/firebase_notifications_service.dart';

class Notifications extends StatefulWidget {
  @override
  State<Notifications> createState() => _NotificationsState();
}

class _NotificationsState extends State<Notifications> {
  final profileDataController = ProfileDataController();
  final NotificationRepository notify = NotificationService();

  NotificationModel notifyModel = new NotificationModel(
    title: "title",
    body: "body",
    timestamp: DateTime.timestamp(),
  );

  List<NotificationModel> notifications = [];

  getNotifications() async {
    final temp = await notify.getNotificationsById(
      profileDataController.currentUserId,
    );
    print(temp);
    setState(() {
      notifications = temp;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text('Notifications', style: TextStyle(color: Colors.white)),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: ListView.separated(
        padding: EdgeInsets.all(12),
        itemCount: notifications.length,
        separatorBuilder: (context, index) => Divider(),
        itemBuilder: (context, index) {
          final notification = notifications[index];
          return Container(
            padding: EdgeInsets.all(8),
            child: ListTile(
              leading: CircleAvatar(
                radius: 24,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(
                  Icons.notifications,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
              ),
              title: Text(
                notification.title,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                notification.body,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              trailing: Text(
                DateFormat('HH:mm/dd/MM').format(
                  notification.timestamp ?? DateTime.now(),
                ),
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
          );
        },
      ),
    );
  }
}