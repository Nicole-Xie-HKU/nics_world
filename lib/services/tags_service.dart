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

  Stream<QuerySnapshot> getTags() async* {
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
}
