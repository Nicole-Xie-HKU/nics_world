import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CouponService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> createCoupon({
    required String title,
    required String description,
  }) async {
    final user = _auth.currentUser!;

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
      'coupleId': coupleId,
      'createdBy': user.uid,
      'used': false,
      'usedBy': null,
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
}