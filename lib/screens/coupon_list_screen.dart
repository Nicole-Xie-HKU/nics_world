import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/coupon_service.dart';
import '../services/couple_service.dart';

import 'edit_coupon_screen.dart';

class CouponListScreen extends StatefulWidget {
  const CouponListScreen({super.key});

  @override
  State<CouponListScreen> createState() =>
      _CouponListScreenState();
}

class _CouponListScreenState
    extends State<CouponListScreen> {

  final couponService = CouponService();
  final coupleService = CoupleService();
  final currentUser = FirebaseAuth.instance.currentUser;

  String myName = '';
  String partnerName = '';
  String myUid = '';
  String partnerUid = '';

  @override
  void initState() {
    super.initState();
    loadNames();
  }

  Future<void> loadNames() async {
    try {
      final info =
      await coupleService.getCoupleUsers();

      setState(() {
        myName = info['myName'];
        partnerName = info['partnerName'];

        myUid = info['myUid'];
        partnerUid = info['partnerUid'];
      });
    } catch (_) {}
  }

  Widget buildSectionHeader(
      String title,
      ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        16,
        24,
        16,
        8,
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget buildCouponCard(
      QueryDocumentSnapshot doc,
      ) {
    final coupon =
    doc.data() as Map<String, dynamic>;

    final couponId = doc.id;

    final isOwner =
        coupon['createdBy'] == myUid;

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      child: ListTile(
        title: Text(
          coupon['title'] ?? '',
        ),

        subtitle: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [

            Text(
              coupon['description'] ?? '',
            ),

            if (isOwner)
              Row(
                children: [

                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              EditCouponScreen(
                                couponId:
                                couponId,
                                title:
                                coupon['title'],
                                description:
                                coupon['description'],
                              ),
                        ),
                      );
                    },
                    child: const Text(
                      'Edit',
                    ),
                  ),

                  TextButton(
                    onPressed: () async {
                      await couponService
                          .deleteCoupon(
                        couponId,
                      );
                    },
                    child: const Text(
                      'Delete',
                    ),
                  ),

                ],
              ),

          ],
        ),

        trailing: buildCouponAction(
          couponId,
          coupon,
        ),
      ),
    );
  }

  Widget buildCouponAction(
      String couponId,
      Map<String, dynamic> coupon,
      ) {
    final status =
        coupon['status'] ?? 'available';

    final createdBy =
    coupon['createdBy'];

    final requestedBy =
    coupon['requestedBy'];

    final myUid =
        currentUser?.uid;

    if (status == 'available') {

      if (createdBy == myUid) {
        return const Text(
          'Owned By You',
          style: TextStyle(
            color: Colors.blue,
            fontWeight: FontWeight.bold,
          ),
        );
      }

      return ElevatedButton(
        onPressed: () async {
          await couponService.requestCoupon(
            couponId,
          );
        },
        child: const Text(
          'Request',
        ),
      );
    }

    if (status == 'requested') {

      if (createdBy == myUid) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: () async {
                await couponService.approveCoupon(
                  couponId,
                );
              },
              child: const Text(
                'Approve',
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () async {
                await couponService.denyCoupon(
                  couponId,
                );
              },
              child: const Text(
                'Deny',
              ),
            ),
          ],
        );
      }

      if (requestedBy == myUid) {
        return const Text(
          'Pending Approval',
          style: TextStyle(
            color: Colors.orange,
            fontWeight: FontWeight.bold,
          ),
        );
      }

      return const Text(
        'Requested',
      );
    }

    return const Icon(
      Icons.check_circle,
      color: Colors.green,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          partnerName.isEmpty
              ? 'Coupons'
              : '$myName ❤️ $partnerName',
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: couponService.getCoupons(),
        builder: (context, snapshot) {

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
              ),
            );
          }

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text(
                'Link a partner to view shared coupons ❤️',
              ),
            );
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'No coupons yet ❤️',
              ),
            );
          }

          final myCoupons = docs.where((doc) {
            final coupon =
            doc.data() as Map<String, dynamic>;

            return coupon['createdBy'] == myUid;
          }).toList();

          final partnerCoupons = docs.where((doc) {
            final coupon =
            doc.data() as Map<String, dynamic>;

            return coupon['createdBy'] == partnerUid;
          }).toList();

          return ListView(
            children: [

              buildSectionHeader(
                '$myName\'s Coupons',
              ),

              ...myCoupons.map(
                    (doc) => buildCouponCard(doc),
              ),

              buildSectionHeader(
                '$partnerName\'s Coupons',
              ),

              ...partnerCoupons.map(
                    (doc) => buildCouponCard(doc),
              ),

            ],
          );
        },
      ),
    );
  }
}
