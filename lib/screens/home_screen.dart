import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/dashboard_service.dart';
import '../services/coupon_service.dart';

import 'coupon_list_screen.dart';
import '../widgets/nics_chip.dart';

import '../main.dart';
import 'main_navigation_screen.dart';

class HomeScreen extends StatefulWidget {

  const HomeScreen({
    super.key,
    this.showAppBar = true,
  });

  final bool showAppBar;

  @override
  State<HomeScreen> createState() =>
      _HomeScreenState();
}

class _HomeScreenState
    extends State<HomeScreen> {

  final authService =
  AuthService();

  final dashboardService =
  DashboardService();

  final couponService =
  CouponService();

  Future<void> showCouponDialog({

    required String couponId,
    required Map<String, dynamic> coupon,

    bool canApprove = false,
    bool canRequest = false,

  }) async {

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
                  coupon['description'] ?? '',
                ),

                const SizedBox(
                  height: 12,
                ),

                if ((coupon['tags'] ?? [])
                    .isNotEmpty)

                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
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
                    const EdgeInsets.only(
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

            if (canRequest)

              TextButton(
                onPressed: () async {

                  await couponService
                      .requestCoupon(
                    couponId,
                  );

                  if (mounted) {
                    Navigator.pop(
                      dialogContext,
                    );

                    setState(() {});
                  }

                },
                child: const Text(
                  'Request',
                ),
              ),

            if (canApprove) ...[

              TextButton(
                onPressed: () async {

                  await couponService
                      .denyCoupon(
                    couponId,
                  );

                  if (mounted) {
                    Navigator.pop(
                      dialogContext,
                    );

                    setState(() {});
                  }

                },
                child: const Text(
                  'Deny',
                ),
              ),

              TextButton(
                onPressed: () async {

                  await couponService
                      .approveCoupon(
                    couponId,
                  );

                  if (mounted) {
                    Navigator.pop(
                      dialogContext,
                    );

                    setState(() {});
                  }

                },
                child: const Text(
                  'Approve',
                ),
              ),

            ],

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

  }

  Future<void> logout() async {

    themeNotifier.resetTheme();

    await authService.logout();

    if (!mounted) return;

    Navigator.pushReplacementNamed(
      context,
      '/login',
    );
  }

  @override
  Widget build(BuildContext context) {

    final user =
        authService.currentUser;

    return Scaffold(

      appBar:
      widget.showAppBar
          ? AppBar(
        title: const Text(
          '❤️ Nics World',
        ),
      )
          : null,

      body: FutureBuilder<
          Map<String, int>>(
        future:
        dashboardService.getStats(),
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

          final stats =
          snapshot.data!;

          return ListView(
            padding:
            const EdgeInsets.all(
              16,
            ),
            children: [

              Card(
                child: Padding(
                  padding:
                  const EdgeInsets.all(
                    16,
                  ),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                    children: [

                      FutureBuilder<String>(
                        future:
                        dashboardService
                            .getPartnerName(),
                        builder: (
                            context,
                            snapshot,
                            ) {

                          final partnerName =
                              snapshot.data ??
                                  'Partner';

                          return Text(
                            '${user?.displayName ?? "You"} ❤️ $partnerName',
                            style:
                            const TextStyle(
                              fontSize: 22,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          );

                        },
                      ),

                      const SizedBox(
                        height: 8,
                      ),

                      Text(
                        user?.email ??
                            'No user',
                      ),

                    ],
                  ),
                ),
              ),

              const SizedBox(
                height: 12,
              ),

              Card(

                color:
                Theme.of(context)
                    .colorScheme
                    .primary,

                child: ListTile(

                  leading: CircleAvatar(

                    backgroundColor:
                    Theme.of(context)
                        .colorScheme
                        .onPrimary,

                    child: Icon(

                      Icons.notifications,

                      color:
                      Theme.of(context)
                          .colorScheme
                          .primary,

                    ),

                  ),

                  title: Text(
                    'Notifications (${stats['notifications']})',

                    style: TextStyle(
                      color:
                      Theme.of(context)
                          .colorScheme
                          .onPrimary,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  trailing: Icon(
                    Icons.arrow_forward_ios,

                    color:
                    Theme.of(context)
                        .colorScheme
                        .onPrimary,
                  ),

                  onTap: () async {

                    Navigator.pushReplacement(

                      context,

                      MaterialPageRoute(

                        builder: (_) =>
                        const MainNavigationScreen(
                          initialIndex: 2,
                        ),

                      ),

                    );

                    setState(() {});

                  },

                ),

              ),

              const SizedBox(
                height: 20,
              ),

              FutureBuilder<String>(

                future:
                dashboardService
                    .getPartnerName(),

                builder: (
                    context,
                    snapshot,
                    ) {

                  final partnerName =
                      snapshot.data ??
                          'Partner';

                  return Text(

                    '⏰ $partnerName\'s Coupons Expiring Soon',

                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight:
                      FontWeight.bold,
                    ),

                  );

                },

              ),


              const SizedBox(
                height: 8,
              ),

              FutureBuilder(
                future:
                dashboardService
                    .getExpiringSoonCoupons(),
                builder: (
                    context,
                    snapshot,
                    ) {

                  if (!snapshot.hasData) {
                    return const SizedBox();
                  }

                  final coupons =
                  snapshot.data!;

                  if (coupons.isEmpty) {

                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'No coupons expiring soon ❤️',
                        ),
                      ),
                    );

                  }

                  return Column(

                    children:

                    coupons
                        .take(3)
                        .map((doc) {

                      final coupon =
                      doc.data()
                      as Map<String, dynamic>;

                      final expiry =
                      coupon['expiryDate']
                          .toDate();

                      final daysLeft =
                          expiry
                              .difference(
                            DateTime.now(),
                          )
                              .inDays;

                      return Card(

                        child: ListTile(

                          leading: const Icon(
                            Icons.schedule,
                            color: Colors.orange,
                          ),

                          title: Text(
                            coupon['title'] ?? '',
                          ),

                          subtitle: Text(

                            daysLeft <= 0
                                ? '⚠️ Expires today'
                                : daysLeft == 1
                                ? '⚠️ Expires tomorrow'
                                : '⚠️ Expires in $daysLeft days',

                          ),

                          trailing: ElevatedButton(

                            onPressed: () async {

                              await couponService.requestCoupon(
                                doc.id,
                              );

                              setState(() {});

                            },

                            child: const Text(
                              'Request',
                            ),

                          ),

                        ),

                      );

                    }).toList(),

                  );

                },
              ),

              const SizedBox(
                height: 20,
              ),

              const Text(
                '💌 Requests Waiting For Me',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              FutureBuilder(
                future:
                dashboardService
                    .getMyRequestedCoupons(),
                builder: (context, snapshot) {

                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }

                  final coupons =
                  snapshot.data!;

                  coupons.sort((a, b) {

                    final couponA =
                    a.data() as Map<String, dynamic>;

                    final couponB =
                    b.data() as Map<String, dynamic>;

                    final aExpiry =
                    couponA['expiryDate'];

                    final bExpiry =
                    couponB['expiryDate'];

                    if (aExpiry == null &&
                        bExpiry == null) {
                      return 0;
                    }

                    if (aExpiry == null) {
                      return 1;
                    }

                    if (bExpiry == null) {
                      return -1;
                    }

                    return aExpiry.compareTo(
                      bExpiry,
                    );

                  });

                  if (coupons.isEmpty) {

                    return Column(
                      children: [

                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'No requests waiting ❤️',
                            ),
                          ),
                        ),

                        Align(
                          alignment:
                          Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                  const CouponListScreen(
                                    showMyCoupons: true,
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              'View All My Coupons →',
                            ),
                          ),
                        ),

                      ],
                    );

                  }

                  return Column(
                    children: [

                      ...coupons.map((doc) {

                        final coupon =
                        doc.data()
                        as Map<String, dynamic>;

                        return Card(
                          child: ListTile(
                            onTap: () {

                              showCouponDialog(
                                couponId: doc.id,
                                coupon: coupon,
                                canApprove: true,
                              );

                            },
                            title: Text(
                              coupon['title'],
                            ),

                            subtitle: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [

                                const Text(
                                  'Pending approval',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                Text(
                                  coupon['description'] ?? '',
                                  maxLines: 2,
                                ),

                                const SizedBox(height: 6),

                                if ((coupon['tags'] ?? [])
                                    .isNotEmpty)

                                  Wrap(
                                    spacing: 4,
                                    runSpacing: 4,
                                    children:
                                    (coupon['tags'] as List)
                                        .map(
                                          (tag) => NicsChip(
                                        label: tag.toString(),
                                      ),
                                    )
                                        .toList(),
                                  ),

                                if (coupon['expiryDate'] != null)

                                  Padding(
                                    padding:
                                    const EdgeInsets.only(
                                      top: 6,
                                    ),
                                    child: Text(
                                      'Expires: '
                                          '${coupon['expiryDate'].toDate().day}/'
                                          '${coupon['expiryDate'].toDate().month}/'
                                          '${coupon['expiryDate'].toDate().year}',
                                      style: const TextStyle(
                                        color: Colors.red,
                                      ),
                                    ),
                                  ),

                              ],
                            ),

                            trailing: Row(
                              mainAxisSize:
                              MainAxisSize.min,
                              children: [

                                IconButton(
                                  icon: const Icon(
                                    Icons.close,
                                    color: Colors.red,
                                  ),
                                  onPressed:
                                      () async {

                                    await couponService
                                        .denyCoupon(
                                      doc.id,
                                    );

                                    setState(() {});

                                  },
                                ),

                                IconButton(
                                  icon: const Icon(
                                    Icons.check,
                                    color:
                                    Colors.green,
                                  ),
                                  onPressed:
                                      () async {

                                    await couponService
                                        .approveCoupon(
                                      doc.id,
                                    );

                                    setState(() {});

                                  },
                                ),

                              ],
                            ),
                          ),
                        );

                      }),

                      Align(
                        alignment:
                        Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                const CouponListScreen(
                                  showMyCoupons: true,
                                ),
                              ),
                            );
                          },
                          child: const Text(
                            'View All My Coupons →',
                          ),
                        ),
                      ),

                    ],
                  );
                },
              ),

              const SizedBox(height: 20),

              FutureBuilder<String>(
                future:
                dashboardService
                    .getPartnerName(),
                builder: (
                    context,
                    partnerSnapshot,
                    ) {

                  final partnerName =
                      partnerSnapshot.data ??
                          'Partner';

                  return Text(
                    '💕 $partnerName\'s Coupons For You',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  );
                },
              ),

              const SizedBox(height: 8),

              FutureBuilder(
                future:
                dashboardService
                    .getPartnerAvailableCoupons(),

                builder: (context, snapshot) {

                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }

                  final coupons =
                  snapshot.data!;

                  if (coupons.isEmpty) {

                    return Column(
                      children: [

                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text(
                              'No available coupons ❤️',
                            ),
                          ),
                        ),

                        Align(
                          alignment:
                          Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                  const CouponListScreen(
                                    showMyCoupons: false,
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              'View All Partner Coupons →',
                            ),
                          ),
                        ),

                      ],
                    );

                  }

                  return Column(
                    children: [

                      ...coupons.take(3).map((doc) {

                        final coupon =
                        doc.data()
                        as Map<String, dynamic>;

                        return Card(
                          child: ListTile(
                            onTap: () {

                              showCouponDialog(
                                couponId: doc.id,
                                coupon: coupon,
                                canRequest: true,
                              );

                            },
                            title: Text(
                              coupon['title'],
                            ),

                            subtitle: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [

                                Text(
                                  coupon['description'] ?? '',
                                  maxLines: 2,
                                ),

                                const SizedBox(height: 6),

                                if ((coupon['tags'] ?? [])
                                    .isNotEmpty)

                                  Wrap(
                                    spacing: 4,
                                    runSpacing: 4,
                                    children:
                                    (coupon['tags'] as List)
                                        .map(
                                          (tag) => NicsChip(
                                        label: tag.toString(),
                                      ),
                                    )
                                        .toList(),
                                  ),

                                if (coupon['expiryDate'] != null)

                                  Padding(
                                    padding:
                                    const EdgeInsets.only(
                                      top: 6,
                                    ),
                                    child: Text(
                                      'Expires: '
                                          '${coupon['expiryDate'].toDate().day}/'
                                          '${coupon['expiryDate'].toDate().month}/'
                                          '${coupon['expiryDate'].toDate().year}',
                                      style: const TextStyle(
                                        color: Colors.red,
                                      ),
                                    ),
                                  ),

                              ],
                            ),

                            trailing:
                            ElevatedButton(
                              onPressed:
                                  () async {

                                await couponService
                                    .requestCoupon(
                                  doc.id,
                                );

                                setState(() {});

                              },
                              child:
                              const Text(
                                'Request',
                              ),
                            ),
                          ),
                        );

                      }),

                      Align(
                        alignment:
                        Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                const CouponListScreen(
                                  showMyCoupons: false,
                                ),
                              ),
                            );
                          },
                          child: const Text(
                            'View All Partner\'s Coupons →',
                          ),
                        ),
                      ),

                    ],
                  );
                },
              ),

              const SizedBox(
                height: 20,
              ),

              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 8,
              ),

              actionCard(
                'Create Coupon',
                Icons.add,
                    () {
                  Navigator.pushNamed(
                    context,
                    '/createCoupon',
                  );
                },
              ),

              actionCard(
                'View Coupons',
                Icons.card_giftcard,
                    () {
                  Navigator.pushNamed(
                    context,
                    '/coupons',
                  );
                },
              ),

              actionCard(
                'Link Partner',
                Icons.favorite,
                    () {
                  Navigator.pushNamed(
                    context,
                    '/couple',
                  );
                },
              ),

              actionCard(
                'Manage Couple',
                Icons.people,
                    () {
                  Navigator.pushNamed(
                    context,
                    '/manageCouple',
                  );
                },
              ),

              actionCard(
                'Profile',
                Icons.person,
                    () {
                  Navigator.pushNamed(
                    context,
                    '/profile',
                  );
                },
              ),

              actionCard(
                'Logout',
                Icons.logout,
                logout,
              ),

            ],
          );
        },
      ),
    );
  }

  Widget actionCard(
      String title,
      IconData icon,
      VoidCallback onTap,
      ) {
    return Card(
      child: ListTile(
        leading: Icon(

          icon,

          color:
          Theme.of(context)
              .colorScheme
              .primary,

        ),
        title: Text(title),
        trailing: const Icon(
          Icons.arrow_forward_ios,
        ),
        onTap: onTap,
      ),
    );
  }
}