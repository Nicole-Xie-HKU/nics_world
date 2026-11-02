import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'couple_service.dart';

class DashboardService {
  final FirebaseFirestore _db =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  Future<Map<String, int>> getStats() async {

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

      return {
        'myAvailable': 0,
        'myRequested': 0,
        'myExpired': 0,
        'myUsed': 0,
        'partnerAvailable': 0,
        'partnerRequested': 0,
        'partnerExpired': 0,
        'partnerUsed': 0,
        'notifications': 0,
      };
    }

    final coupons =
    await _db
        .collection('coupons')
        .where(
      'coupleId',
      isEqualTo: coupleId,
    )
        .get();

    int myAvailable = 0;
    int myRequested = 0;
    int myExpired = 0;
    int myUsed = 0;

    int partnerAvailable = 0;
    int partnerRequested = 0;
    int partnerExpired = 0;
    int partnerUsed = 0;

    for (final doc in coupons.docs) {

      final coupon = doc.data();

      final mine =
          coupon['createdBy'] == user.uid;

      final status =
      coupon['status'];

      final expiry =
      coupon['expiryDate'];

      final expired =
          expiry != null &&
              expiry
                  .toDate()
                  .isBefore(
                DateTime.now(),
              );

      if (mine) {

        if (status == 'used') {
          myUsed++;
        } else if (status ==
            'requested') {
          myRequested++;
        } else if (expired) {
          myExpired++;
        } else {
          myAvailable++;
        }

      } else {

        if (status == 'used') {
          partnerUsed++;
        } else if (status ==
            'requested') {
          partnerRequested++;
        } else if (expired) {
          partnerExpired++;
        } else {
          partnerAvailable++;
        }

      }

    }

    final notifications =
    await _db
        .collection(
      'notifications',
    )
        .where(
      'userId',
      isEqualTo: user.uid,
    )
        .where(
      'read',
      isEqualTo: false,
    )
        .get();

    return {
      'myAvailable': myAvailable,
      'myRequested': myRequested,
      'myExpired': myExpired,
      'myUsed': myUsed,
      'partnerAvailable':
      partnerAvailable,
      'partnerRequested':
      partnerRequested,
      'partnerExpired':
      partnerExpired,
      'partnerUsed':
      partnerUsed,
      'notifications':
      notifications.docs.length,
    };
  }

  Future<List<QueryDocumentSnapshot>>
  getMyRequestedCoupons() async {

    final user =
    _auth.currentUser!;

    final snapshot =
    await _db
        .collection('coupons')
        .where(
      'createdBy',
      isEqualTo: user.uid,
    )
        .where(
      'status',
      isEqualTo: 'requested',
    )
        .get();

    return snapshot.docs;
  }

  Future<List<QueryDocumentSnapshot>>
  getPartnerAvailableCoupons() async {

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

      return [];
    }

    final snapshot =
    await _db
        .collection('coupons')
        .where(
      'coupleId',
      isEqualTo: coupleId,
    )
        .where(
      'status',
      isEqualTo: 'available',
    )
        .get();

    return snapshot.docs
        .where(
          (doc) =>
      doc['createdBy'] != user.uid,
    )
        .toList();
  }

  Future<String> getPartnerName() async {

    try {

      final info =
      await CoupleService()
          .getCoupleUsers();

      return info['partnerName'];

    } catch (_) {

      return 'Partner';

    }

  }

  Future<List<QueryDocumentSnapshot>> getExpiringSoonCoupons() async {

    final coupons =
    await getPartnerAvailableCoupons();

    final now = DateTime.now();

    final limit = now.add(
      const Duration(days: 7),
    );

    final expiringSoon = coupons.where((doc) {

      final coupon =
      doc.data()
      as Map<String, dynamic>;

      final expiry =
      coupon['expiryDate'];

      if (expiry == null) {
        return false;
      }

      final expiryDate =
      expiry.toDate();

      return expiryDate.isAfter(now) &&
          expiryDate.isBefore(limit);

    }).toList();

    expiringSoon.sort((a, b) {

      final couponA =
      a.data()
      as Map<String, dynamic>;

      final couponB =
      b.data()
      as Map<String, dynamic>;

      return couponA['expiryDate']
          .compareTo(
        couponB['expiryDate'],
      );

    });

    return expiringSoon;

  }
}