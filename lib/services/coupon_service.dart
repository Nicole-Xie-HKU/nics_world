import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CouponService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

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
    await _db.collection('users').doc(user.uid).get();

    final coupleId = userDoc['coupleId'];

    if (coupleId == null ||
        coupleId.toString().isEmpty) {
      throw Exception(
        'You must link with a partner before creating coupons.',
      );
    }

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
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getCoupons() async* {
    final user = _auth.currentUser!;

    final userDoc =
    await _db.collection('users').doc(user.uid).get();

    final coupleId = userDoc['coupleId'];

    if (coupleId == null ||
        coupleId.toString().isEmpty) {
      yield* const Stream.empty();
      return;
    }

    yield* _db
        .collection('coupons')
        .where('coupleId', isEqualTo: coupleId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> requestCoupon(String couponId) async {
    final user = _auth.currentUser!;

    await _db.collection('coupons').doc(couponId).update({
      'status': 'requested',
      'requestedBy': user.uid,
      'requestedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> approveCoupon(String couponId) async {
    final couponRef =
    _db.collection('coupons').doc(couponId);

    final snapshot = await couponRef.get();

    final requestedBy =
    snapshot.data()?['requestedBy'];

    await couponRef.update({
      'status': 'used',
      'usedBy': requestedBy,
      'usedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> denyCoupon(String couponId) async {
    await _db
        .collection('coupons')
        .doc(couponId)
        .update({
      'status': 'available',
      'requestedBy': null,
      'requestedAt': null,
    });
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