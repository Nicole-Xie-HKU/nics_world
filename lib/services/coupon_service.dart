import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'notification_service.dart';

class CouponService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final NotificationService _notificationService = NotificationService();

  Future<void> createCoupon({
    required String title,
    required String description,
    required List<String> tags,
    DateTime? expiryDate,
  }) async {

    final user = _auth.currentUser!;

    if (title.trim().isEmpty) {
      throw Exception(
        'Coupon title cannot be empty.',
      );
    }

    final userDoc =
    await _db
        .collection('users')
        .doc(user.uid)
        .get();

    final coupleId =
    userDoc['coupleId'];

    if (coupleId == null ||
        coupleId.toString().isEmpty) {
      throw Exception(
        'You must link with a partner before creating coupons.',
      );
    }

    String? partnerUid;

    final coupleDoc =
    await _db
        .collection('couples')
        .doc(coupleId)
        .get();

    final coupleData =
    coupleDoc.data();

    if (coupleData != null) {

      if (coupleData['user1'] ==
          user.uid) {

        partnerUid =
        coupleData['user2'];

      } else {

        partnerUid =
        coupleData['user1'];

      }

    }

    final couponDoc =
    await _db.collection('coupons').add({
      'title': title,
      'description': description,
      'tags': tags,
      'coupleId': coupleId,
      'createdBy': user.uid,
      'status': 'available',
      'requestedBy': null,
      'usedBy': null,
      'expiryDate': expiryDate,
      'createdAt':
      FieldValue.serverTimestamp(),
    });

    if (partnerUid != null) {

      await _notificationService
          .createNotification(
        couponId: couponDoc.id,
        userId: partnerUid!,
        title: 'New Coupon',
        message:
        'Your partner created "$title" ❤️',
        type: 'new_coupon',
      );

    }
  }

  Stream<QuerySnapshot> getCoupons() async* {

    final user =
    _auth.currentUser!;

    final userDoc =
    await _db
        .collection('users')
        .doc(user.uid)
        .get();

    final coupleId =
    userDoc['coupleId'];

    if (coupleId == null ||
        coupleId.toString().isEmpty) {

      yield* const Stream.empty();
      return;

    }

    yield* _db
        .collection('coupons')
        .where(
      'coupleId',
      isEqualTo: coupleId,
    )
        .orderBy(
      'createdAt',
      descending: true,
    )
        .snapshots();
  }

  Future<void> requestCoupon(
      String couponId,
      ) async {

    final user =
    _auth.currentUser!;

    final couponRef =
    _db
        .collection('coupons')
        .doc(couponId);

    final snapshot =
    await couponRef.get();

    final coupon =
    snapshot.data()!;

    await couponRef.update({
      'status': 'requested',
      'requestedBy': user.uid,
      'requestedAt':
      FieldValue.serverTimestamp(),
    });

    final ownerUid =
    coupon['createdBy'];

    await _notificationService
        .createNotification(
      userId: ownerUid,
      title: 'Coupon Requested',
      message:
      '${coupon['title']} has been requested ❤️',
      type: 'coupon_requested',
      couponId: couponId,
    );
  }

  Future<void> approveCoupon(
      String couponId,
      ) async {

    final couponRef =
    _db
        .collection('coupons')
        .doc(couponId);

    final snapshot =
    await couponRef.get();

    final coupon =
    snapshot.data()!;

    final requestedBy =
    coupon['requestedBy'];

    await couponRef.update({
      'status': 'used',
      'usedBy': requestedBy,
      'usedAt':
      FieldValue.serverTimestamp(),
    });

    if (requestedBy != null) {

      await _notificationService
          .createNotification(
        userId: requestedBy,
        title: 'Coupon Approved',
        message:
        '${coupon['title']} has been approved ❤️',
        type: 'coupon_approved',
        couponId: couponId,
      );

    }
  }

  Future<void> denyCoupon(
      String couponId,
      ) async {

    final couponRef =
    _db
        .collection('coupons')
        .doc(couponId);

    final snapshot =
    await couponRef.get();

    final coupon =
    snapshot.data()!;

    final requestedBy =
    coupon['requestedBy'];

    await couponRef.update({
      'status': 'available',
      'requestedBy': null,
      'requestedAt': null,
    });

    if (requestedBy != null) {

      await _notificationService
          .createNotification(
        userId: requestedBy,
        title: 'Coupon Denied',
        message:
        '${coupon['title']} has been denied',
        type: 'coupon_denied',
        couponId: couponId,
      );

    }
  }

  Future<void> deleteCoupon(
      String couponId,
      ) async {
    await _db
        .collection('coupons')
        .doc(couponId)
        .delete();
  }

  Future<void> updateCoupon({
    required String couponId,
    required String title,
    required String description,
    required List<String> tags,
    DateTime? expiryDate,
  }) async {
    await _db
        .collection('coupons')
        .doc(couponId)
        .update({
      'title': title,
      'description': description,
      'tags': tags,
      'expiryDate': expiryDate,
    });
  }
}