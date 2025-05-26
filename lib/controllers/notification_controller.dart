import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class FcmApi{
  final firebaseMessaging = FirebaseMessaging.instance;
  initNotifications() async{
    await firebaseMessaging.requestPermission();
    final fcmToken = await firebaseMessaging.getToken();
    print(fcmToken);
    FirebaseMessaging.onBackgroundMessage(handleBackgroundFcm);
  }
}

@pragma('vm:entry-point')
Future<void> handleBackgroundFcm(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("title: ${message.notification?.title}");
  print("body: ${message.notification?.body}");

  final user = FirebaseAuth.instance.currentUser;

  if (user != null) {
    await FirebaseFirestore.instance.collection("notifications").doc(user.uid).collection("user_notification").add({
      'title': message.notification?.title ?? '',
      'body': message.notification?.body ?? '',
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}