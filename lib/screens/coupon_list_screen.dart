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
  bool showingMyCoupons = true;
  bool availableExpanded = true;
  bool requestedExpanded = false;
  bool usedExpanded = false;
  bool expiredExpanded = false;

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

  Widget buildOwnerTabs() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [

          Expanded(
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  showingMyCoupons = true;
                });
              },
              child: Text(
                myName,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  showingMyCoupons = false;
                });
              },
              child: Text(
                partnerName,
              ),
            ),
          ),

        ],
      ),
    );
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

    final expiryDate =
    coupon['expiryDate'];

    final isExpired =
        expiryDate != null &&
            coupon['status'] == 'available' &&
            expiryDate.toDate().isBefore(
              DateTime.now(),
            );

    final isOwner =
        coupon['createdBy'] == myUid;

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      child: ListTile(
        title: Row(
          children: [

            if (isExpired)
              const Padding(
                padding: EdgeInsets.only(
                  right: 6,
                ),
                child: Text('⌛'),
              ),

            Expanded(
              child: Text(
                coupon['title'] ?? '',
              ),
            ),

          ],
        ),

        subtitle: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [

            Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [

                Text(
                  coupon['description'] ?? '',
                ),

                if ((coupon['tags'] ?? []).isNotEmpty)

                  Padding(
                    padding: const EdgeInsets.only(
                      top: 6,
                    ),
                    child: Wrap(
                      spacing: 6,
                      children: (coupon['tags'] as List)
                          .map(
                            (tag) => Chip(
                          label: Text(tag.toString()),
                        ),
                      )
                          .toList(),
                    ),
                  ),

                if (coupon['expiryDate'] != null)
                  Text(
                    'Expires: ${coupon['expiryDate'].toDate().day}/'
                        '${coupon['expiryDate'].toDate().month}/'
                        '${coupon['expiryDate'].toDate().year}',
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                    ),
                  ),

              ],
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
                                couponId: couponId,
                                title: coupon['title'],
                                description: coupon['description'],
                                expiryDate:
                                  coupon['expiryDate']?.toDate(),
                                tags: coupon['tags'] ?? [],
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

  Widget buildCouponGroup(
      String title,
      List<QueryDocumentSnapshot> coupons,
      bool expanded,
      VoidCallback onToggle,
      ) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [

        ListTile(
          leading: Icon(
            expanded
                ? Icons.expand_less
                : Icons.expand_more,
          ),
          title: Text(
            '$title (${coupons.length})',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          onTap: onToggle,
        ),

        if (expanded) ...[

          if (coupons.isEmpty)
            Padding(
              padding: const EdgeInsets.only(
                left: 16,
                bottom: 12,
              ),
              child: Text(
                'No coupons yet ❤️',
                style: TextStyle(
                  color: Colors.grey[600],
                ),
              ),
            ),

          ...coupons.map(
                (doc) => buildCouponCard(doc),
          ),

        ],

      ],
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

          final myAvailable = docs.where((doc) {
            final coupon =
            doc.data() as Map<String, dynamic>;

            final expiryDate =
            coupon['expiryDate'];

            final isExpired =
                expiryDate != null &&
                    expiryDate.toDate().isBefore(
                      DateTime.now(),
                    );

            return coupon['createdBy'] == myUid &&
                coupon['status'] == 'available' &&
                !isExpired;
          }).toList();

          final myExpired = docs.where((doc) {
            final coupon =
            doc.data() as Map<String, dynamic>;

            final expiryDate =
            coupon['expiryDate'];

            final isExpired =
                expiryDate != null &&
                    expiryDate.toDate().isBefore(
                      DateTime.now(),
                    );

            return coupon['createdBy'] == myUid &&
                coupon['status'] == 'available' &&
                isExpired;
          }).toList();

          final myRequested = docs.where((doc) {
            final coupon =
            doc.data() as Map<String, dynamic>;

            return coupon['createdBy'] == myUid &&
                coupon['status'] == 'requested';
          }).toList();

          final myUsed = docs.where((doc) {
            final coupon =
            doc.data() as Map<String, dynamic>;

            return coupon['createdBy'] == myUid &&
                coupon['status'] == 'used';
          }).toList();

          final partnerAvailable = docs.where((doc) {
            final coupon =
            doc.data() as Map<String, dynamic>;

            final expiryDate =
            coupon['expiryDate'];

            final isExpired =
                expiryDate != null &&
                    expiryDate.toDate().isBefore(
                      DateTime.now(),
                    );

            return coupon['createdBy'] == partnerUid &&
                coupon['status'] == 'available' &&
                !isExpired;
          }).toList();

          final partnerExpired = docs.where((doc) {
            final coupon =
            doc.data() as Map<String, dynamic>;

            final expiryDate =
            coupon['expiryDate'];

            final isExpired =
                expiryDate != null &&
                    expiryDate.toDate().isBefore(
                      DateTime.now(),
                    );

            return coupon['createdBy'] == partnerUid &&
                coupon['status'] == 'available' &&
                isExpired;
          }).toList();

          final partnerRequested = docs.where((doc) {
            final coupon =
            doc.data() as Map<String, dynamic>;

            return coupon['createdBy'] == partnerUid &&
                coupon['status'] == 'requested';
          }).toList();

          final partnerUsed = docs.where((doc) {
            final coupon =
            doc.data() as Map<String, dynamic>;

            return coupon['createdBy'] == partnerUid &&
                coupon['status'] == 'used';
          }).toList();

          return ListView(
            children: [

              buildOwnerTabs(),

              if (showingMyCoupons) ...[

                buildSectionHeader(
                  "$myName's Coupons",
                ),

                buildCouponGroup(
                  'Available',
                  myAvailable,
                  availableExpanded,
                      () {
                    setState(() {
                      availableExpanded =
                      !availableExpanded;
                    });
                  },
                ),

                buildCouponGroup(
                  'Requested',
                  myRequested,
                  requestedExpanded,
                      () {
                    setState(() {
                      requestedExpanded =
                      !requestedExpanded;
                    });
                  },
                ),

                buildCouponGroup(
                  'Used',
                  myUsed,
                  usedExpanded,
                      () {
                    setState(() {
                      usedExpanded =
                      !usedExpanded;
                    });
                  },
                ),

                buildCouponGroup(
                  'Expired',
                  myExpired,
                  expiredExpanded,
                      () {
                    setState(() {
                      expiredExpanded =
                      !expiredExpanded;
                    });
                  },
                ),

              ] else ...[

                buildSectionHeader(
                  "$partnerName's Coupons",
                ),

                buildCouponGroup(
                  'Available',
                  partnerAvailable,
                  availableExpanded,
                      () {
                    setState(() {
                      availableExpanded =
                      !availableExpanded;
                    });
                  },
                ),

                buildCouponGroup(
                  'Requested',
                  partnerRequested,
                  requestedExpanded,
                      () {
                    setState(() {
                      requestedExpanded =
                      !requestedExpanded;
                    });
                  },
                ),

                buildCouponGroup(
                  'Used',
                  partnerUsed,
                  usedExpanded,
                      () {
                    setState(() {
                      usedExpanded =
                      !usedExpanded;
                    });
                  },
                ),

                buildCouponGroup(
                  'Expired',
                  partnerExpired,
                  expiredExpanded,
                      () {
                    setState(() {
                      expiredExpanded =
                      !expiredExpanded;
                    });
                  },
                ),

              ],

            ],
          );
        },
      ),
    );
  }
}
