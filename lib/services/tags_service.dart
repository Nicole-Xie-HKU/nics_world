import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TagService {
  final FirebaseFirestore _db =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  Future<String> getCoupleId() async {
    final user = _auth.currentUser!;

    final userDoc =
    await _db
        .collection('users')
        .doc(user.uid)
        .get();

    return userDoc['coupleId'];
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getTags() async* {
    final coupleId = await getCoupleId();

    yield* _db
        .collection('couples')
        .doc(coupleId)
        .collection('tags')
        .snapshots();
  }

  Future<void> createTag(
      String name,
      ) async {
    final coupleId = await getCoupleId();

    await _db
        .collection('couples')
        .doc(coupleId)
        .collection('tags')
        .add({
      'name': name,
    });
  }

  Future<void> updateTag(
      String tagId,
      String newName,
      ) async {

    final coupleId = await getCoupleId();

    await _db
        .collection('couples')
        .doc(coupleId)
        .collection('tags')
        .doc(tagId)
        .update({
      'name': newName,
    });
  }

  Future<void> deleteTag(
      String tagId,
      ) async {
    final coupleId = await getCoupleId();

    await _db
        .collection('couples')
        .doc(coupleId)
        .collection('tags')
        .doc(tagId)
        .delete();
  }

  Future<int> countCouponsUsingTag(
      String tagName,
      ) async {

    final coupleId = await getCoupleId();

    final coupons =
    await _db
        .collection('coupons')
        .where(
      'coupleId',
      isEqualTo: coupleId,
    )
        .get();

    int count = 0;

    for (final doc in coupons.docs) {

      final data = doc.data();

      final tags =
      (data['tags'] ?? []) as List;

      if (tags.contains(tagName)) {
        count++;
      }
    }

    return count;
  }
}
