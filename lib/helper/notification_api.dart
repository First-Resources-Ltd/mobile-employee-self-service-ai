import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:rxdart/rxdart.dart';

class NotificationApI {
  static final _notification = FlutterLocalNotificationsPlugin();
  static final onNotification = BehaviorSubject<String>();
  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  static String channelID = 'ch101';
  static String channelName = 'Channel 1';
  static String channelDesc = 'channel Desc';

  // static String groupKey = 'groupkey101';

  static Future init() async {
    var android = const AndroidInitializationSettings('app_icon');
    var ioS = const IOSInitializationSettings();
    var settings = InitializationSettings(android: android, iOS: ioS);

    _notification.initialize(settings, onSelectNotification: (payload) async {
      onNotification.add(payload);
    });
  }

  static Future _notificationDetails(String body) async {
    var bigTextStyleInformation = BigTextStyleInformation(body);
    return NotificationDetails(
        android: AndroidNotificationDetails('id', 'channel ', 'description',
            importance: Importance.max,
            priority: Priority.high,
            styleInformation: bigTextStyleInformation,
            color: const Color(0xFF5AA735),
            // groupKey: groupKey,
            playSound: true),
        iOS: const IOSNotificationDetails());
  }

  static Future showNotification(
      {int id = 0,
      String title = '',
      String body = '',
      String payload = ''}) async {
    _notification.show(id, title, body, await _notificationDetails(body));
  }

  static Future cancelNotification() async {
    _notification.cancel(0);
  }
}
