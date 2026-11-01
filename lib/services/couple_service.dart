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

    final tagsRef =
    _db
        .collection('couples')
        .doc(doc.id)
        .collection('tags');

    await tagsRef.add({
      'name': 'Romantic 💕',
    });

    await tagsRef.add({
      'name': 'Food 🍴',
    });

    await tagsRef.add({
      'name': 'Activities 🎡',
    });

    await tagsRef.add({
      'name': 'Gifts 🎁',
    });

    await tagsRef.add({
      'name': 'Chores 🧹',
    });

    await tagsRef.add({
      'name': 'Surprise 🎉',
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

    if (data['user1'] != null &&
        data['user2'] != null) {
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

    if (data['user1'] == null) {
      await coupleDoc.reference.update({
        'user1': user.uid,
      });
    } else if (data['user2'] == null) {
      await coupleDoc.reference.update({
        'user2': user.uid,
      });
    }

    await _db.collection('users').doc(user.uid).update({
      'coupleId': coupleDoc.id,
    });
  }

  Future<Map<String, dynamic>> getCoupleInfo() async {
    final user = _auth.currentUser!;

    final currentUserDoc =
    await _db.collection('users').doc(user.uid).get();

    final coupleId = currentUserDoc.data()?['coupleId'];

    if (coupleId == null ||
        coupleId.toString().isEmpty) {
      throw Exception('No partner linked');
    }

    final coupleDoc =
    await _db.collection('couples').doc(coupleId).get();

    final data = coupleDoc.data()!;

    final user1 = data['user1'];
    final user2 = data['user2'];

    final partnerUid =
    user.uid == user1 ? user2 : user1;

    final partnerDoc =
    await _db.collection('users').doc(partnerUid).get();

    return {
      'myName': currentUserDoc['displayName'],
      'partnerName': partnerDoc['displayName'],
    };
  }

  Future<Map<String, dynamic>> getCoupleUsers() async {
    final user = _auth.currentUser!;

    final currentUserDoc =
    await _db.collection('users').doc(user.uid).get();

    final coupleId =
    currentUserDoc.data()?['coupleId'];

    if (coupleId == null ||
        coupleId.toString().isEmpty) {
      throw Exception('No partner linked');
    }

    final coupleDoc =
    await _db.collection('couples').doc(coupleId).get();

    final data = coupleDoc.data()!;

    final user1 = data['user1'];
    final user2 = data['user2'];

    final partnerUid =
    user.uid == user1 ? user2 : user1;

    final partnerDoc =
    await _db.collection('users').doc(partnerUid).get();

    return {
      'myUid': user.uid,
      'partnerUid': partnerUid,
      'myName': currentUserDoc['displayName'],
      'partnerName': partnerDoc['displayName'],
    };
  }

  Future<Map<String, dynamic>> getManageCoupleInfo() async {
    final user = _auth.currentUser!;

    final userDoc =
    await _db.collection('users').doc(user.uid).get();

    final coupleId = userDoc['coupleId'];

    if (coupleId == null ||
        coupleId.toString().isEmpty) {
      throw Exception('No couple linked');
    }

    final coupleDoc =
    await _db.collection('couples').doc(coupleId).get();

    final coupleData = coupleDoc.data()!;

    final user1 = coupleData['user1'];
    final user2 = coupleData['user2'];

    String? partnerUid;

    if (user.uid == user1) {
      partnerUid = user2;
    } else {
      partnerUid = user1;
    }

    String partnerName = 'No Partner Linked';

    if (partnerUid != null) {
      final partnerDoc =
      await _db
          .collection('users')
          .doc(partnerUid)
          .get();

      partnerName =
          partnerDoc.data()?['displayName'] ??
              'Unknown';
    }

    return {
      'partnerName': partnerName,
      'inviteCode': coupleData['inviteCode'],
      'coupleId': coupleId,
    };
  }

  Future<void> leaveCouple() async {
    final user = _auth.currentUser!;

    final userDoc =
    await _db.collection('users').doc(user.uid).get();

    final coupleId = userDoc.data()?['coupleId'];

    if (coupleId == null ||
        coupleId.toString().isEmpty) {
      return;
    }

    final coupleRef =
    _db.collection('couples').doc(coupleId);

    final coupleDoc = await coupleRef.get();

    if (!coupleDoc.exists) {
      return;
    }

    final data = coupleDoc.data()!;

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

    print('Resetting coupleId for ${user.uid}');

    final userRef =
    _db.collection('users').doc(user.uid);

    await userRef.update({
      'coupleId': '',
    });

    final updatedUser =
    await userRef.get();

    print(
      'Updated coupleId = '
          '${updatedUser.data()?['coupleId']}',
    );

    print('coupleId reset complete');

    await cleanupEmptyCouple(
      coupleId,
    );
  }

  Future<void> cleanupEmptyCouple(
      String coupleId,
      ) async {

    final coupleRef =
    _db.collection('couples').doc(coupleId);

    final coupleDoc =
    await coupleRef.get();

    if (!coupleDoc.exists) {
      return;
    }

    final data = coupleDoc.data()!;

    if (data['user1'] != null ||
        data['user2'] != null) {
      return;
    }

    // Delete tags
    final tags =
    await coupleRef
        .collection('tags')
        .get();

    for (final tag in tags.docs) {
      await tag.reference.delete();
    }

    // Delete coupons
    final coupons =
    await _db
        .collection('coupons')
        .where(
      'coupleId',
      isEqualTo: coupleId,
    )
        .get();

    for (final coupon
    in coupons.docs) {
      await coupon.reference.delete();
    }

    // Delete couple//
    await coupleRef.delete();
  }
}