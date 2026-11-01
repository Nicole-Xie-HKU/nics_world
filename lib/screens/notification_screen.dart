import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/notification_service.dart';
import '../services/coupon_service.dart';

import 'coupon_list_screen.dart';

class NotificationScreen
    extends StatefulWidget {

  const NotificationScreen({
    super.key,
    this.showAppBar = true,
  });

  final bool showAppBar;

  @override
  State<NotificationScreen> createState() =>
      _NotificationScreenState();
}

class _NotificationScreenState
    extends State<NotificationScreen> {

  final notificationService =
  NotificationService();

  final couponService =
  CouponService();

  final Set<String>
  selectedNotifications = {};

  bool selectionMode = false;

  @override
  Widget build(BuildContext context) {

    final user =
    FirebaseAuth.instance.currentUser!;

    return Scaffold(
      appBar:
      widget.showAppBar
          ? AppBar(
        title: Text(
          selectionMode
              ? '${selectedNotifications.length} selected'
              : 'Notifications',
        ),

        actions: [

          if (selectionMode)

            IconButton(
              icon: const Icon(
                Icons.select_all,
              ),
              onPressed: () {
                setState(() {
                  selectedNotifications.clear();
                });
              },
            ),

          if (selectionMode)

            IconButton(
              icon: const Icon(
                Icons.mark_email_read,
              ),
              onPressed: () async {

                for (final id
                in selectedNotifications) {

                  await notificationService
                      .markAsRead(id);

                }

                setState(() {
                  selectedNotifications.clear();
                  selectionMode = false;
                });
              },
            ),

          if (selectionMode)

            IconButton(
              icon: const Icon(
                Icons.mark_email_unread,
              ),
              onPressed: () async {

                for (final id
                in selectedNotifications) {

                  await notificationService
                      .markAsUnread(id);

                }

                setState(() {
                  selectedNotifications.clear();
                  selectionMode = false;
                });
              },
            ),

          if (selectionMode)

            IconButton(
              icon: const Icon(
                Icons.delete,
              ),
              onPressed: () async {

                for (final id
                in selectedNotifications) {

                  await notificationService
                      .deleteNotification(id);

                }

                setState(() {
                  selectedNotifications.clear();
                  selectionMode = false;
                });
              },
            ),

          if (!selectionMode)

            IconButton(
              icon: const Icon(
                Icons.delete_sweep,
              ),
              onPressed: () async {

                final confirmed =
                await showDialog<bool>(
                  context: context,
                  builder: (context) {

                    return AlertDialog(
                      title: const Text(
                        'Clear Notifications?',
                      ),
                      content: const Text(
                        'Delete all notifications?',
                      ),
                      actions: [

                        TextButton(
                          onPressed: () {
                            Navigator.pop(
                              context,
                              false,
                            );
                          },
                          child: const Text(
                            'Cancel',
                          ),
                        ),

                        TextButton(
                          onPressed: () {
                            Navigator.pop(
                              context,
                              true,
                            );
                          },
                          child: const Text(
                            'Delete',
                          ),
                        ),

                      ],
                    );
                  },
                );

                if (confirmed != true) {
                  return;
                }

                final notifications =
                await FirebaseFirestore
                    .instance
                    .collection(
                  'notifications',
                )
                    .where(
                  'userId',
                  isEqualTo: user.uid,
                )
                    .get();

                for (final doc
                in notifications.docs) {

                  await doc.reference.delete();

                }

              },
            ),

        ],
      )
          : null,

      body: StreamBuilder<QuerySnapshot>(
        stream:
        notificationService
            .getNotifications(
          user.uid,
        ),
        builder: (
            context,
            snapshot,
            ) {

          if (!snapshot.hasData) {
            return const Center(
              child:
              CircularProgressIndicator(),
            );
          }

          final docs =
              snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                'No notifications yet 🔔',
              ),
            );
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (
                context,
                index,
                ) {

              final doc =
              docs[index];

              final data =
              doc.data()
              as Map<String, dynamic>;

              final read =
                  data['read'] ?? false;

              final selected =
              selectedNotifications
                  .contains(doc.id);

              return ListTile(

                leading: selectionMode
                    ? Checkbox(
                  value: selected,
                  onChanged: (_) {},
                )
                    : IconButton(
                  icon: Icon(
                    read
                        ? Icons.notifications_none
                        : Icons.notifications,
                    color: read
                        ? Colors.grey
                        : Colors.red,
                  ),
                  onPressed: () async {

                    if (read) {

                      await notificationService
                          .markAsUnread(
                        doc.id,
                      );

                    } else {

                      await notificationService
                          .markAsRead(
                        doc.id,
                      );

                    }

                  },
                ),

                title: Text(
                  data['title'] ?? '',
                ),

                subtitle: Text(
                  data['message'] ?? '',
                ),

                onLongPress: () {

                  setState(() {

                    selectionMode = true;

                    selectedNotifications
                        .add(doc.id);

                  });

                },

                onTap: () async {

                  if (selectionMode) {

                    setState(() {

                      if (selected) {

                        selectedNotifications
                            .remove(doc.id);

                      } else {

                        selectedNotifications
                            .add(doc.id);

                      }

                      if (selectedNotifications
                          .isEmpty) {

                        selectionMode = false;

                      }

                    });

                    return;
                  }

                  await notificationService
                      .markAsRead(
                    doc.id,
                  );

                  final couponId =
                  data['couponId'];

                  if (couponId == null) {
                    return;
                  }

                  final couponDoc =
                  await FirebaseFirestore
                      .instance
                      .collection('coupons')
                      .doc(couponId)
                      .get();

                  if (!couponDoc.exists) {
                    return;
                  }

                  final coupon =
                  couponDoc.data()!;

                  if (!mounted) return;

                  await showDialog(
                    context: context,
                    builder: (dialogContext) {

                      return AlertDialog(
                        title: Text(
                          coupon['title'] ?? '',
                        ),

                        content:
                        SingleChildScrollView(
                          child: Column(
                            mainAxisSize:
                            MainAxisSize.min,
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [

                              Text(
                                coupon['description']
                                    ?? '',
                              ),

                              const SizedBox(
                                height: 12,
                              ),

                              Text(
                                'Status: ${coupon['status']}',
                              ),

                              const SizedBox(
                                height: 12,
                              ),

                              if ((coupon['tags'] ?? [])
                                  .isNotEmpty)

                                Wrap(
                                  spacing: 6,
                                  children:
                                  (coupon['tags']
                                  as List)
                                      .map(
                                        (tag) => Chip(
                                      label: Text(
                                        tag.toString(),
                                      ),
                                    ),
                                  )
                                      .toList(),
                                ),

                              if (coupon['expiryDate']
                                  != null)

                                Padding(
                                  padding:
                                  const EdgeInsets
                                      .only(
                                    top: 12,
                                  ),
                                  child: Text(
                                    'Expires: '
                                        '${coupon['expiryDate'].toDate().day}/'
                                        '${coupon['expiryDate'].toDate().month}/'
                                        '${coupon['expiryDate'].toDate().year}',
                                  ),
                                ),

                            ],
                          ),
                        ),

                        actions: [

                          TextButton(
                            onPressed: () {

                              Navigator.pop(
                                dialogContext,
                              );

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                  const CouponListScreen(),
                                ),
                              );

                            },
                            child: const Text(
                              'See All Coupons',
                            ),
                          ),

                          if (data['type'] ==
                              'coupon_requested')

                            TextButton(
                              onPressed: () async {

                                await couponService
                                    .denyCoupon(
                                  couponId,
                                );

                                Navigator.pop(
                                  dialogContext,
                                );
                              },
                              child: const Text(
                                'Deny',
                              ),
                            ),

                          if (data['type'] ==
                              'coupon_requested')

                            TextButton(
                              onPressed: () async {

                                final requestedBy =
                                coupon['requestedBy'];

                                await couponService
                                    .approveCoupon(
                                  couponId,
                                );

                                Navigator.pop(
                                  dialogContext,
                                );
                              },
                              child: const Text(
                                'Approve',
                              ),
                            ),

                          TextButton(
                            onPressed: () {
                              Navigator.pop(
                                dialogContext,
                              );
                            },
                            child: const Text(
                              'Close',
                            ),
                          ),

                        ],
                      );
                    },
                  );

                },

              );
            },
          );
        },
      ),
    );
  }
}