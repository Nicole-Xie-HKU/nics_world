import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  final FirebaseFirestore _db =
      FirebaseFirestore.instance;

  Future<void> createNotification({
    required String userId,
    required String title,
    required String message,
    required String type,
    String? couponId
  }) async {
    await _db.collection('notifications').add({
      'userId': userId,
      'title': title,
      'message': message,
      'type': type,
      'couponId': couponId,
      'read': false,
      'pushSent': false,
      'createdAt':
      FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getNotifications(
      String userId,
      ) {

    return _db
        .collection('notifications')
        .where(
      'userId',
      isEqualTo: userId,
    )
        .orderBy(
      'createdAt',
      descending: true,
    )
        .snapshots();

  }

  Future<void> markAsRead(
      String notificationId,
      ) async {
    await _db
        .collection('notifications')
        .doc(notificationId)
        .update({
      'read': true,
    });
  }

  Future<void> markAsUnread(
      String notificationId,
      ) async {
    await _db
        .collection('notifications')
        .doc(notificationId)
        .update({
      'read': false,
    });
  }

  Future<void> deleteNotification(
      String notificationId,
      ) async {
    await _db
        .collection('notifications')
        .doc(notificationId)
        .delete();
  }
}