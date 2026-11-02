import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class PushNotificationService {

  bool _listenerInitialized = false;

  final FirebaseMessaging _messaging =
      FirebaseMessaging.instance;

  final FlutterLocalNotificationsPlugin
  _localNotifications =
  FlutterLocalNotificationsPlugin();

  Future<void> initializeLocalNotifications()
  async {

    const androidSettings =
    AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const settings =
    InitializationSettings(
      android: androidSettings,
    );

    await _localNotifications.initialize(
      settings,
    );

  }

  Future<void> showNotification({
    required String title,
    required String body,
  }) async {

    const androidDetails =
    AndroidNotificationDetails(
      'nics_world_channel',
      'Nics World Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );

    const notificationDetails =
    NotificationDetails(
      android: androidDetails,
    );

    await _localNotifications.show(
      DateTime.now()
          .millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      notificationDetails,
    );

  }

  void startNotificationListener() {

    final user =
        FirebaseAuth.instance.currentUser;

    if (user == null) {
      return;
    }

    FirebaseFirestore.instance
        .collection('notifications')
        .where(
      'userId',
      isEqualTo: user.uid,
    )
        .snapshots()
        .listen((snapshot) {

      if (!_listenerInitialized) {

        _listenerInitialized = true;
        return;

      }

      for (final change
      in snapshot.docChanges) {

        if (change.type !=
            DocumentChangeType.added) {
          continue;
        }

        final data =
        change.doc.data();

        if (data == null) {
          continue;
        }

        final createdAt =
        data['createdAt'];

        if (createdAt == null) {
          continue;
        }

        final pushSent =
            data['pushSent'] ?? false;

        if (pushSent) {
          continue;
        }

        showNotification(

          title:
          data['title'] ??
              'Nics World',

          body:
          data['message'] ??
              '',

        );

        change.doc.reference.update({
          'pushSent': true,
        });

      }

    });

  }

  Future<void> initialize() async {

    try {

      await initializeLocalNotifications();

      startNotificationListener();

      await _messaging.requestPermission();

      final token =
      await _messaging.getToken();

      print(
        'FCM TOKEN: $token',
      );

      final user =
          FirebaseAuth
              .instance
              .currentUser;

      if (
      user != null &&
          token != null
      ) {

        final query =
        await FirebaseFirestore
            .instance
            .collection('users')
            .where(
          'uid',
          isEqualTo: user.uid,
        )
            .limit(1)
            .get();

        if (query.docs.isNotEmpty) {

          await query.docs.first.reference
              .update({
            'fcmToken': token,
          });

        }

      }

      FirebaseMessaging.onMessage.listen(

            (RemoteMessage message) {

          showNotification(

            title:
            message.notification?.title ??
                'Nics World',

            body:
            message.notification?.body ??
                '',

          );

        },

      );

    } catch (e) {

      print(
        'Push notification setup skipped: $e',
      );

    }

  }
}