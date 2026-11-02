import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/notification_service.dart';
import '../services/coupon_service.dart';

import 'coupon_list_screen.dart';

import '../widgets/nics_card.dart';

import '../widgets/nics_chip.dart';
import '../widgets/nics_filter_chip.dart';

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

  String formatNotificationTime(
      dynamic timestamp,
      ) {

    if (timestamp == null) {
      return '';
    }

    final date =
    timestamp.toDate();

    final difference =
    DateTime.now()
        .difference(date);

    if (difference.inMinutes < 1) {
      return 'now';
    }

    if (difference.inHours < 1) {
      return '${difference.inMinutes}m';
    }

    if (difference.inDays < 1) {
      return '${difference.inHours}h';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays}d';
    }

    return '${date.day}/${date.month}';
  }

  final notificationService =
  NotificationService();

  final couponService =
  CouponService();

  final Set<String>
  selectedNotifications = {};

  bool selectionMode = false;

  List<QueryDocumentSnapshot> currentDocs = [];

  @override
  Widget build(BuildContext context) {

    final user =
    FirebaseAuth.instance.currentUser!;

    return Scaffold(
      appBar:
      widget.showAppBar
          ? AppBar(

        leading: IconButton(

          icon: const Icon(
            Icons.arrow_back,
          ),

          onPressed: () {

            Navigator.pushNamedAndRemoveUntil(
              context,
              '/home',
                  (route) => false,
            );

          },

        ),

        title: Text(
          selectionMode
              ? '${selectedNotifications.length} selected'
              : 'Notifications',
        ),

        actions: [

          if (selectionMode)
            IconButton(
              icon: const Icon(
                Icons.close,
              ),
              onPressed: () {

                setState(() {

                  selectedNotifications.clear();
                  selectionMode = false;

                });

              },
            ),

          if (selectionMode)

            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'selectAll') {

                  setState(() {

                    if (
                    selectedNotifications.length ==
                        currentDocs.length
                    ) {

                      selectedNotifications.clear();

                    } else {

                      selectedNotifications.clear();

                      selectedNotifications.addAll(
                        currentDocs.map(
                              (e) => e.id,
                        ),
                      );

                    }

                  });

                }

                if (value == 'read') {

                  for (final id
                  in selectedNotifications.toList()) {

                    await notificationService
                        .markAsRead(id);

                  }

                  setState(() {
                    selectedNotifications.clear();
                    selectionMode = false;
                  });

                }

                if (value == 'unread') {

                  for (final id
                  in selectedNotifications.toList()) {

                    await notificationService
                        .markAsUnread(id);

                  }

                  setState(() {
                    selectedNotifications.clear();
                    selectionMode = false;
                  });

                }

                if (value == 'delete') {

                  for (final id
                  in selectedNotifications.toList()) {

                    await notificationService
                        .deleteNotification(id);

                  }

                  setState(() {
                    selectedNotifications.clear();
                    selectionMode = false;
                  });

                }

              },

              itemBuilder: (context) => [

                PopupMenuItem(
                  value: 'selectAll',
                  child: Text(
                    selectedNotifications.length ==
                        currentDocs.length
                        ? 'Deselect All'
                        : 'Select All',
                  ),
                ),

                const PopupMenuItem(
                  value: 'read',
                  child: Text(
                    'Mark Read',
                  ),
                ),

                const PopupMenuItem(
                  value: 'unread',
                  child: Text(
                    'Mark Unread',
                  ),
                ),

                const PopupMenuItem(
                  value: 'delete',
                  child: Text(
                    'Delete',
                  ),
                ),

              ],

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

          if (snapshot.hasError) {

            print(
              'NOTIFICATION ERROR: ${snapshot.error}',
            );

            return Center(
              child: Text(
                'Error: ${snapshot.error}',
              ),
            );

          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final docs =
              snapshot.data!.docs;

          currentDocs = docs;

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

              final timestamp =
              data['createdAt'];

              final read =
                  data['read'] ?? false;

              final selected =
              selectedNotifications
                  .contains(doc.id);

              final deletedData =
              Map<String, dynamic>.from(data);

              final deletedId =
                  doc.id;

              return Dismissible(
                  key: Key(doc.id),

                  background: Container(
                    color: Colors.green,
                    alignment: Alignment.centerLeft,
                    padding:
                    const EdgeInsets.symmetric(
                      horizontal: 20,
                    ),
                    child: Icon(
                      read
                          ? Icons.mark_email_unread
                          : Icons.mark_email_read,
                      color: Colors.white,
                    ),
                  ),

                  secondaryBackground: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding:
                    const EdgeInsets.symmetric(
                      horizontal: 20,
                    ),
                    child: const Icon(
                      Icons.delete,
                      color: Colors.white,
                    ),
                  ),

                  confirmDismiss:
                      (direction) async {

                    if (selectionMode) {
                      return false;
                    }

                    if (direction ==
                        DismissDirection
                            .startToEnd) {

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

                      return false;
                    }

                    if (direction ==
                        DismissDirection
                            .endToStart) {

                      await notificationService
                          .deleteNotification(
                        doc.id,
                      );

                      if (mounted) {

                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(

                          SnackBar(

                            content: const Text(
                              '🗑️ Notification deleted',
                            ),

                            duration:
                            const Duration(
                              seconds: 4,
                            ),

                            action: SnackBarAction(

                              label: 'UNDO',

                              onPressed: () async {

                                await FirebaseFirestore
                                    .instance
                                    .collection(
                                  'notifications',
                                )
                                    .doc(
                                  deletedId,
                                )

                                    .set(
                                  deletedData,
                                );

                              },

                            ),

                          ),

                        );

                      }

                      return true;
                    }

                    return false;
                  },

                  child: Card(

                    elevation: 2,

                    margin:
                    const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),

                    shape:
                    RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(18),
                    ),

                    color: read

                        ? Colors.white

                        : Theme.of(context)
                        .colorScheme
                        .primary,

                    child: ListTile(

                leading: selectionMode
                    ? Checkbox(
                  value: selected,
                  onChanged: (_) {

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

                  },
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

                title: Row(
                  children: [

                    Expanded(
                      child: Text(
                        data['title'] ?? '',
                      ),
                    ),

                    Text(
                      formatNotificationTime(
                        timestamp,
                      ),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black,
                      ),
                    ),

                  ],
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
                                        (tag) => NicsChip(
                                      label: tag.toString(),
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
                  ),
                  ),
              );
            },
          );
        },
      ),
    );
  }
}