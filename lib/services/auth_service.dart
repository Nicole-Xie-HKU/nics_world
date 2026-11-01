import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'couple_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final CoupleService _coupleService = CoupleService();

  Future<UserCredential> register({
    required String email,
    required String password,
  }) async {
    return await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<void> deleteAccount() async {

    final user = _auth.currentUser!;

    final userDoc =
    await _db
        .collection('users')
        .doc(user.uid)
        .get();

    final coupleId =
    userDoc.data()?['coupleId'];

    //
    // Unlink from couple
    //
    if (coupleId != null &&
        coupleId.toString().isNotEmpty) {

      final coupleRef =
      _db
          .collection('couples')
          .doc(coupleId);

      final coupleDoc =
      await coupleRef.get();

      if (coupleDoc.exists) {

        final data =
        coupleDoc.data()!;

        if (data['user1'] == user.uid) {

          await coupleRef.update({
            'user1': null,
          });

        }

        if (data['user2'] == user.uid) {

          await coupleRef.update({
            'user2': null,
          });
        }
      }

      await _coupleService
          .cleanupEmptyCouple(
        coupleId,
      );
    }

    //
    // Delete coupons created by this user
    //
    final ownedCoupons =
    await _db
        .collection('coupons')
        .where(
      'createdBy',
      isEqualTo: user.uid,
    )
        .get();

    for (final doc in ownedCoupons.docs) {
      await doc.reference.delete();
    }

    //
    // Reset coupon requests
    // requested by this user
    //
    final requestedCoupons =
    await _db
        .collection('coupons')
        .where(
      'requestedBy',
      isEqualTo: user.uid,
    )
        .get();

    for (final doc in requestedCoupons.docs) {

      await doc.reference.update({
        'status': 'available',
        'requestedBy': null,
        'requestedAt': null,
      });

    }

    //
    // Delete Firestore user
    //
    await _db
        .collection('users')
        .doc(user.uid)
        .delete();

    //
    // Delete Firebase Auth account
    //
    await user.delete();
  }

  User? get currentUser => _auth.currentUser;
}