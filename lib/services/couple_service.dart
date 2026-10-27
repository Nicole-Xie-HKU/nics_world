import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CoupleService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String generateInviteCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ123456789';
    final random = Random();

    return List.generate(
      6,
          (index) => chars[random.nextInt(chars.length)],
    ).join();
  }

  Future<String> createCouple() async {
    final user = _auth.currentUser!;

    final userDoc =
    await _db.collection('users').doc(user.uid).get();

    final existingCoupleId = userDoc.data()?['coupleId'];

    if (existingCoupleId != null &&
        existingCoupleId.toString().isNotEmpty) {
      final existingCouple = await _db
          .collection('couples')
          .doc(existingCoupleId)
          .get();

      return existingCouple['inviteCode'];
    }

    final code = generateInviteCode();

    final doc = await _db.collection('couples').add({
      'inviteCode': code,
      'user1': user.uid,
      'user2': null,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await _db.collection('users').doc(user.uid).update({
      'coupleId': doc.id,
    });

    return code;
  }

  Future<void> joinCouple(String code) async {
    final user = _auth.currentUser!;

    final query = await _db
        .collection('couples')
        .where('inviteCode', isEqualTo: code)
        .limit(1)
        .get();

    if (query.docs.isEmpty) {
      throw Exception('Invite code not found');
    }

    final coupleDoc = query.docs.first;

    final data = coupleDoc.data();

    if (data['user1'] == user.uid) {
      throw Exception(
        'You cannot link your account to yourself.',
      );
    }

    if (data['user2'] != null) {
      throw Exception(
        'This invite code has already been used.',
      );
    }

    final userDoc =
    await _db.collection('users').doc(user.uid).get();

    if (userDoc.data()?['coupleId'] != null &&
        userDoc.data()?['coupleId'] != "") {
      throw Exception(
        'This account is already linked to a partner.',
      );
    }

    await coupleDoc.reference.update({
      'user2': user.uid,
    });

    await _db.collection('users').doc(user.uid).update({
      'coupleId': coupleDoc.id,
    });
  }
}