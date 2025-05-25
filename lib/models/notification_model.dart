import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

@JsonSerializable()
class NotificationModel {
  final String title;
  final String body;
  final DateTime? timestamp;

  NotificationModel({
    required this.title,
    required this.body,
    required this.timestamp,
  });

  Map<String, dynamic> toJson(NotificationModel instance) {
    return
    <String, dynamic>{
    'title': instance.title,
    'body': instance.body,
    'timestamp': instance.timestamp?.toIso8601String(),
    };
  }


  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
          title: json['title'] as String,
          body: json['body'] as String,
          timestamp: json['timestamp'] is Timestamp
              ? (json['timestamp'] as Timestamp).toDate()
              : json['timestamp'] is String
              ? DateTime.tryParse(json['timestamp'])
              : null,
        );
  }
}
